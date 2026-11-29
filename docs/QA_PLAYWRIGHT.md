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
   const k=document.querySelector('.stage .kind')?.textContent; seen.add(k);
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

## Results log

| Date | Change | Full motion | Reduced motion |
|---|---|---|---|
| 2026-11-29 | Script-first redesign + transition queue fix | pass (all 6 exercise types, 336 moving animations) | pass (0 moving animations) |
