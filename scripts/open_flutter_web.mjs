#!/usr/bin/env node
// Opens the built web app in a real browser as a new learner: Welcome, the
// course, then the first lesson must show its choices from the shipped course,
// the browser's Back must work, and no request may leave our own site. Uses
// the Chrome already on the machine.
//   CHROME=/path/to/chrome node scripts/open_flutter_web.mjs [build dir]
import { spawn } from 'node:child_process';
import { createReadStream, existsSync, mkdtempSync, rmSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { tmpdir } from 'node:os';
import { extname, join, normalize, resolve } from 'node:path';

const root = resolve(process.argv[2] ?? 'build/flutter_web');
const chrome = process.env.CHROME ?? '/usr/bin/google-chrome';
const types = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.woff2': 'font/woff2',
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// The host rewrites app paths to index.html, as the real one must.
const server = createServer((req, res) => {
  const path = normalize(decodeURIComponent(new URL(req.url, 'http://x').pathname));
  let file = join(root, path);
  if (!existsSync(file) || statSync(file).isDirectory()) {
    if (extname(path)) return res.writeHead(404).end();
    file = join(root, 'index.html');
  }
  res.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream' });
  createReadStream(file).pipe(res);
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const site = `http://127.0.0.1:${server.address().port}`;

const profile = mkdtempSync(join(tmpdir(), 'spark-web-'));
const browser = spawn(chrome, [
  '--headless=new', '--no-sandbox', '--no-first-run', '--disable-background-networking', '--lang=en-US',
  '--window-size=420,1400', '--remote-debugging-port=0', `--user-data-dir=${profile}`, 'about:blank',
]);
let failed;
try {
  const endpoint = await new Promise((ok, no) => {
    let out = '';
    browser.stderr.on('data', (d) => {
      out += d;
      const m = out.match(/DevTools listening on (ws:\S+)/);
      if (m) ok(m[1]);
    });
    browser.on('error', no);
    setTimeout(() => no(new Error(`the browser did not start: ${out}`)), 30000).unref();
  });
  const targets = await (await fetch(`http://${new URL(endpoint).host}/json`)).json();
  const socket = new WebSocket(targets.find((t) => t.type === 'page').webSocketDebuggerUrl);
  await new Promise((r) => (socket.onopen = r));
  let n = 0;
  const waiting = new Map();
  const outside = new Set();
  const errors = [];
  socket.onmessage = ({ data }) => {
    const m = JSON.parse(data);
    if (m.id) return waiting.get(m.id)?.(m);
    if (m.method === 'Network.requestWillBeSent') {
      const { url } = m.params.request;
      if (/^(https?|wss?):/.test(url) && !url.startsWith(site)) outside.add(url);
    }
    if (m.method === 'Runtime.exceptionThrown') errors.push(m.params.exceptionDetails.exception?.description ?? m.params.exceptionDetails.text);
    if (m.method === 'Runtime.consoleAPICalled' && m.params.type === 'error') errors.push(m.params.args.map((a) => a.value ?? a.description).join(' '));
  };
  const send = (method, params = {}) => new Promise((r) => {
    waiting.set(++n, r);
    socket.send(JSON.stringify({ id: n, method, params }));
  });
  // No answer while the browser is between two pages.
  const run = async (expression) => (await send('Runtime.evaluate', { expression, returnByValue: true })).result?.result?.value;
  const until = async (what, expression) => {
    for (let i = 0; i < 240; i++) {
      if (await run(expression)) return;
      await sleep(250);
    }
    const page = await run('document.body.innerText + " | " + [...document.querySelectorAll("flt-semantics")].map((e) => e.getAttribute("aria-label") ?? "").join(" / ")');
    throw new Error(`${what}: not within 60 s.\nOn the page: ${page}\nErrors: ${errors.join('\n') || 'none'}`);
  };
  const at = (id) => `document.querySelector('[flt-semantics-identifier="${id}"]')`;
  /** A real click in the middle of the element. */
  const click = async (id) => {
    await until(id, `!!${at(id)}`);
    await sleep(500);
    const [x, y] = await run(`(() => { const r = ${at(id)}.getBoundingClientRect(); return [r.x + r.width / 2, r.y + r.height / 2]; })()`);
    for (const type of ['mousePressed', 'mouseReleased']) await send('Input.dispatchMouseEvent', { type, x, y, button: 'left', clickCount: 1 });
  };

  await send('Network.enable');
  await send('Runtime.enable');
  await send('Page.enable');
  if (process.env.SLOW) await send('Emulation.setCPUThrottlingRate', { rate: Number(process.env.SLOW) });
  await send('Page.navigate', { url: `${site}/` });
  // Flutter builds the readable page once a screen reader asks for it.
  await until('the app starts', '!!document.querySelector("flt-semantics-placeholder")');
  await run('document.querySelector("flt-semantics-placeholder").click()');
  await click('welcome-start');
  await click('course-continue');
  await until('a lesson shows its first sentence', `!!${at('choice-3')}`);
  // The browser's own Back button leads to Today, never to Welcome again.
  await run('history.back()');
  await until('Back returns to Today', `!!${at('today-start-lesson')} && !${at('choice-3')}`);
  await click('today-start-lesson');
  await until('a lesson opens again after Back', `!!${at('choice-3')}`);
  // Back from Today leaves the app: the first run is not in the history.
  await run('history.back()');
  await until('Back returns to Today again', `!!${at('today-start-lesson')} && !${at('choice-3')}`);
  await run('history.back()');
  await until('Back from Today leaves the app', `location.href === 'about:blank'`);
  if (outside.size) throw new Error(`requests left our site:\n${[...outside].join('\n')}`);
  if (errors.length) throw new Error(`errors in the browser:\n${errors.join('\n')}`);
  console.log('The web app opened on Welcome, took a course, started its first lesson, went back to Today, started it again, and Back left the app; no request left the site.');
} catch (e) {
  failed = e;
}
const gone = new Promise((r) => browser.once('exit', r));
browser.kill();
await Promise.race([gone, sleep(5000)]);
server.close();
rmSync(profile, { recursive: true, force: true, maxRetries: 5 });
if (failed) {
  console.error(failed.message);
  // GitHub's logs need a sign-in; this line shows on the run's page.
  if (process.env.GITHUB_ACTIONS) console.log(`::error::${failed.message.slice(0, 3000).replace(/%/g, '%25').replace(/\r?\n/g, '%0A')}`);
  process.exit(1);
}
process.exit(0);
