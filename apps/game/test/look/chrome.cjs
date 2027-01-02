const puppeteer = require('puppeteer-core');
const out = process.argv[2];
(async () => {
  const b = await puppeteer.launch({executablePath: '/usr/bin/google-chrome', headless: 'new',
    args: ['--no-sandbox', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']});
  const p = await b.newPage();
  await p.setViewport({width: 390, height: 844, deviceScaleFactor: 2, hasTouch: true});
  p.on('console', m => console.log('console', m.text().slice(0, 300)));
  p.on('pageerror', e => console.log('error', String(e).slice(0, 400)));
  p.on('response', r => { const u = r.url(); if (/wasm|worker|\.mjs/.test(u) || r.status() >= 400) console.log(r.status(), r.headers()['content-type'], u); });
  const wait = ms => new Promise(r => setTimeout(r, ms));
  let n = 0;
  const shot = async name => { await p.screenshot({path: `${out}/${String(n++).padStart(2, '0')}_${name}.png`}); };
  const where = process.argv[3] || '/';
  await p.goto((where.startsWith('http') ? '' : 'http://localhost:8123') + where, {waitUntil: 'load'});
  await wait(12000); await shot('open');
  await p.mouse.click(292, 777); await wait(4000); await shot('offline');
  for (let k = 0; k < 9; k++) {
    await p.touchscreen.touchStart(330, 420);
    for (let x = 320; x > 60; x -= 30) { await p.touchscreen.touchMove(x, 420); await wait(16); }
    await p.touchscreen.touchEnd(); await wait(1500);
  }
  await shot('deck');
  await p.mouse.click(195, 797); await wait(3000); await shot('players');
  await p.mouse.click(195, 797); await wait(3000); await shot('start');
  for (let i = 0; i < 5; i++) { await p.mouse.click(195, 420); await wait(1200); }
  await shot('board'); await wait(6000); await shot('board2');
  for (let round = 0; round < 3; round++) {
    await p.touchscreen.touchStart(195, 480);
    for (let i = 0; i < 14; i++) { await p.touchscreen.touchMove(195, 480 + i * 9); await wait(70); }
    await shot('drawn' + round);
    for (let i = 0; i < 10; i++) { await p.touchscreen.touchMove(195 + i * 2, 597 - i * 3); await wait(40); }
    await shot('aimed' + round);
    const fps = await p.evaluate(() => new Promise(r => { let c = 0; const t = performance.now(); const f = () => { c++; performance.now() - t < 1500 ? requestAnimationFrame(f) : r(c / 1.5); }; requestAnimationFrame(f); }));
    console.log('frames a second', fps);
    await p.touchscreen.touchEnd();
    for (const ms of [250, 250, 300, 400, 900]) { await wait(ms); await shot('fly' + round); }
    await wait(9000); await shot('next' + round);
  }
  await b.close();
})().catch(e => { console.log('failed', e); process.exit(1); });
