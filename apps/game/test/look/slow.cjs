// The same page in Chrome, as an iPhone runs it (no ImageDecoder: then it is CanvasKit on one thread), slowed down.
const puppeteer = require('puppeteer-core'), fs = require('fs');
const [,, out, slow, query] = process.argv;
(async () => {
  const b = await puppeteer.launch({executablePath: '/usr/bin/google-chrome', headless: 'new', args: ['--no-sandbox', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']});
  const p = await b.newPage();
  await p.setViewport({width: 390, height: 844, deviceScaleFactor: +(process.env.DPR || 1), hasTouch: true, isMobile: true});
  await p.evaluateOnNewDocument(() => { delete window.ImageDecoder; });
  p.on('console', m => console.log('console', m.text().slice(0, 300)));
  p.on('pageerror', e => console.log('error', String(e).slice(0, 300)));
  const c = await p.createCDPSession();
  await c.send('Emulation.setCPUThrottlingRate', {rate: +slow});
  await c.send('Profiler.enable'); await c.send('Profiler.setSamplingInterval', {interval: 1000});
  await p.goto('http://localhost:8123/' + query, {waitUntil: 'load'});
  let seen = 0, profiling = false;
  for (let i = 0; i < 900; i++) {
    await new Promise(r => setTimeout(r, 200));
    const lines = (fs.existsSync('/tmp/drive.log') ? fs.readFileSync('/tmp/drive.log', 'utf8') : '').trim().split('\n').filter(Boolean);
    for (; seen < lines.length; seen++) {
      const m = JSON.parse(lines[seen]);
      if (m.mark && !process.env.PROF) await p.screenshot({path: `${out}/${seen}_${m.mark}.png`});
      if (m.mark === (process.env.PROF ? 'ready' : 'board')) { await c.send('Profiler.start'); profiling = true; }
      if (m.mark === 'landed' && profiling) { profiling = false; const {profile} = await c.send('Profiler.stop');
        const self = {}, name = new Map(profile.nodes.map(n => [n.id, n]));
        profile.samples.forEach((s, i) => { const n = name.get(s).callFrame; const k = `${n.functionName || '?'} ${n.url.split('/').pop()}:${n.lineNumber}:${n.columnNumber}`; self[k] = (self[k] || 0) + profile.timeDeltas[i]; });
        if (process.env.PROF) {
          // Everything that held the page up for 80 ms or more, with what it was doing.
          const up = new Map(); profile.nodes.forEach(n => (n.children || []).forEach(k => up.set(k, n.id)));
          const label = (id) => { const f = name.get(id).callFrame; return (f.functionName || '?') + (f.url.includes('canvaskit') ? '[ck]' : ''); };
          const stack = (id) => { const o = []; for (let k = id; k; k = up.get(k)) o.push(label(k)); return o.reverse().slice(1); };
          let t = profile.startTime, run = null; const runs = [];
          profile.samples.forEach((id, i) => { t += profile.timeDeltas[i]; const l = label(id);
            if (l === '(idle)' || l === '(program)') { if (run && t - run.last > 15000) { if (run.last - run.from > 80000) runs.push(run); run = null; } return; }
            if (!run) run = {from: t, last: t, n: {}, self: {}}; run.last = t;
            const d = profile.timeDeltas[i]; new Set(stack(id)).forEach(f => { run.n[f] = (run.n[f] || 0) + d; }); run.self[l] = (run.self[l] || 0) + d; });
          const top = (o, k) => Object.entries(o).sort((a, b) => b[1] - a[1]).slice(0, k).map(([f, v]) => `${Math.round(v / 1000)} ${f}`).join(' | ');
          fs.writeFileSync(`${out}/runs.txt`, runs.map(r => `@${Math.round((r.from - profile.startTime) / 1000)} took ${Math.round((r.last - r.from) / 1000)}\n  SELF ${top(r.self, 12)}\n  ALL ${top(r.n, 45)}`).join('\n'));
        }
        fs.writeFileSync(`${out}/profile.txt`, Object.entries(self).sort((a, b) => b[1] - a[1]).slice(0, 60).map(([k, v]) => `${(v / 1000).toFixed(0)} ms  ${k}`).join('\n')); }
      if (m.mark === 'end') { const u = await p.evaluate(() => performance.memory && performance.memory.usedJSHeapSize); console.log('heap', u); await b.close(); return; }
    }
  }
  await p.screenshot({path: `${out}/late.png`}); await b.close();
})().catch(e => { console.log('failed', e); process.exit(1); });
