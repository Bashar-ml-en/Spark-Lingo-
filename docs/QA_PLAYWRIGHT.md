# Playwright CLI QA snippets

Used by the `spark-lingo-qa` skill (`.claude/skills/spark-lingo-qa/SKILL.md`).
`P` is `npx --no-install playwright-cli -s=spark`.

## Stress lesson (double taps, every exercise type)

Seed a learner (see the skill), `P reload`, then:

```js
P eval "(async () => {
 const sleep=ms=>new Promise(r=>setTimeout(r,ms));
 document.querySelector('.hero .btn.primary').click(); await sleep(300);
 const foot=()=>document.querySelector('.session-foot button.btn:not(:disabled)');
 let steps=0, moving=0; const seen=new Set();
 while (document.querySelector('.session') && steps++ < 400){
   const k=document.querySelector('.session-top .kind')?.textContent; seen.add(k);
   if(k==='Build it' && document.querySelector('.tiles .tile:not(.used):not(:disabled)')) document.querySelector('.tiles .tile:not(.used)').click();
   else if(k==='Write it' && !document.querySelector('.type-input').disabled){ const t=document.querySelector('.type-input'); t.value='x'; t.dispatchEvent(new Event('input')); }
   else if(document.querySelector('.option:not(:disabled)') && !document.querySelector('.option[aria-pressed=true]')) document.querySelector('.option').click();
   await sleep(25);
   for (const a of document.getAnimations()) { const kf=a.effect?.getKeyframes?.()||[]; if(kf.some(f=>f.transform && f.transform!=='none')) moving++; }
   foot()?.click(); foot()?.click(); await sleep(70);
 }
 const st=JSON.parse(localStorage.getItem('sparklingo:v2'));
 return JSON.stringify({reducedMotion: matchMedia('(prefers-reduced-motion: reduce)').matches, closed: !document.querySelector('.session'), lessonsDone: st.courses[st.lang].lessonsDone.length, kinds:[...seen].filter(Boolean), movingAnims: moving});
})()"
```

**Pass:**
- `closed: true` and `lessonsDone` went up by 1, in both motion modes.
- `movingAnims` is 0 with `set-reduced-motion reduce` and above 0 without it.

## Sparky flow (with the local stub)

```text
node scripts/mock_sparky.mjs 54321
SPARKY_SUPABASE_URL=http://localhost:54321 SPARKY_SUPABASE_ANON_KEY=local-test-anon-key-000000 npm run build
P open http://localhost:4173/ --config=<config with "--use-fake-device-for-media-stream", "--use-fake-ui-for-media-stream" and the microphone permission>
```
Check: sign-in (code 123456), consent screen, typed turn, hold-to-talk turn (and a quick tap → "Hold the button"), save a correction to reviews, report a reply (sent, already reported, `MOCK_REPORT_LIMIT=2`, offline), pronunciation drill label, daily limit (`MOCK_LIMIT=1`), Arabic RTL + dialects, dark mode, reduced motion (no breathing), only the app and Sparky origins in the network log, and an unconfigured build showing "not available".

## Results log

| Date | Change | Full motion | Reduced motion |
|---|---|---|---|
| 2026-11-30 | Vocabulary, letters, separate skill practice, phone display fixes | pass (15 courses: every available skill with Mix, one word session, and letters in es/ar/hi/th/ko/ja/zh, judged by saved results; sentence cards never change; 240 screens at 320/360 with 21 px text/390/1280 without overflow; answer panel 37% at 360x640 with 21 px text; offline word list; test letters hidden in the public build; tl has no voice here; 0 page errors) | not rerun |
| 2026-11-30 | Report control on Sparky replies (local stub) | pass (sent, duplicate, limit, offline, 404, 401, triple tap sends once, Escape keeps the button; es light, ar/ja dark, 390 px: no overflow; only app and stub origins; console shows only the induced 404/401/offline) | pass (0 moving animations when the dialog opens) |
| 2026-11-30 | Letters (ko ru ja zh + 8 Latin courses; ar hi th on as a labelled test version) | pass (sessions finished in ko ru ja zh ar hi th es; 320/390/1280 px and 200% text; dark, RTL; trace, memory, compare; due reviews; offline; 0 console errors) | not re-run (no new animations) |
| 2026-11-30 | Practice tab: four skills, letter keys, per-skill counts | pass (4 skills finished in es/ar/zh/th; 320/390/1280 px and 200% text without overflow; Arabic RTL, dark; denied mic, mic released on quit, no-voice course, new learner, offline reload; 0 console errors; lesson stress 303 moving animations) | pass (lesson stress 0 moving animations) |
| 2026-11-30 | Script-writing moment + language sheet reveal/sweep | pass (outline traces es/ar/ja/hi in light and dark, then settles to the 0.12 watermark; ñ no longer clipped; sweep fills the picked card; 0 console errors) | pass (no outline tracing, fill fades in only) |
| 2026-11-30 | Design review fixes (docs/DESIGN_REVIEW_2026-11-30.md) | pass (all 6 exercise types, 309 moving animations, header label never ahead of content; 390/320 px and 200% text: no horizontal overflow; same-origin only, 0 console errors) | pass (0 moving animations) |
| 2026-11-29 | Sparky client against local stub | pass (sign-in, consent, text + voice turn, save to reviews, drill, daily limit; fixed mic release race) | pass (breathing off, RTL, dark) |
| 2026-11-29 | Script-first redesign + transition queue fix | pass (all 6 exercise types, 336 moving animations) | pass (0 moving animations) |

## Capturing a moment mid-animation

playwright-cli calls take about a second each, so animations finish before a screenshot. Pause them in the page instead (this also stretches `animate()` safety timers so nothing is cancelled):

```js
P eval "(async()=>{ const st=window.setTimeout; window.setTimeout=(f,ms,...a)=>st(f,(ms>=300&&ms<=1000)?60000:ms,...a);
  /* trigger the change here */
  for(let i=0;i<100;i++){ await new Promise(r=>st(r,20)); const s=document.querySelector('.hero-ink.writing .ink-stroke');
    if(s&&s.getAnimations().length){ document.querySelectorAll('.hero-ink *').forEach(e=>e.getAnimations().forEach(a=>{a.pause();a.currentTime=300})); return 'paused'; } } })()"
P screenshot --filename=.playwright-cli/write-300.png
```
