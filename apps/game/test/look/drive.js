// Plays two arrows by itself and tells the server how smooth it was.
(() => {
  const say = (o) => fetch('/log', {method: 'POST', body: JSON.stringify(o)}).catch(() => {});
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  const bits = {n: 0, main: 0, tex: 0, texMs: 0};
  if (location.search.includes('main=1')) URL.createObjectURL = () => { throw new Error('no'); };
  const real = window.createImageBitmap;
  if (real) window.createImageBitmap = (...a) => { const f = performance.now(); bits.n++; const p = real.apply(window, a); bits.main += performance.now() - f; return p; };
  for (const c of [window.WebGL2RenderingContext, window.WebGLRenderingContext]) if (c) for (const k of ['texImage2D', 'texSubImage2D']) {
    const was = c.prototype[k]; c.prototype[k] = function (...a) { const f = performance.now(); const o = was.apply(this, a); bits.tex++; bits.texMs += performance.now() - f; const g = a[a.length - 1]; const w = g && g.width || (k === 'texImage2D' ? a[3] : a[4]), h = g && g.height || (k === 'texImage2D' ? a[4] : a[5]); if (w * h > 150000) mark('TEX' + (g && g.width ? '!' : '') + w + 'x' + h); return o; };
  }
  let busy = [], marks = [], start = 0, tick = performance.now();
  setInterval(() => { const now = performance.now(); if (now - tick > 90) busy.push([Math.round(now - start), Math.round(now - tick)]); tick = now; }, 10);
  const mark = (m) => marks.push(m + '@' + Math.round(performance.now() - start));
  const wrap = (o, k, name) => { if (!o || !o[k]) return; const was = o[k]; o[k] = function (...a) { const f = performance.now(); const out = was.apply(this, a); const ms = performance.now() - f; if (ms > 5 || name[0] !== '-') mark(name + ':' + Math.round(ms)); return out; }; };
  wrap(window.AudioBufferSourceNode && AudioBufferSourceNode.prototype, 'start', 'sound');
  wrap(window.AudioScheduledSourceNode && AudioScheduledSourceNode.prototype, 'start', 'sound2');
  wrap(window.HTMLMediaElement && HTMLMediaElement.prototype, 'play', 'play');
  wrap(window.HTMLElement && HTMLElement.prototype, 'click', 'click');
  wrap(window.BaseAudioContext && BaseAudioContext.prototype, 'decodeAudioData', 'decode');
  wrap(window.AudioContext && AudioContext.prototype, 'resume', 'resume');
  wrap(window, 'fetch', 'fetch');
  wrap(window.Worker && Worker.prototype, 'postMessage', '-post');
  wrap(window.WebAssembly, 'instantiate', 'wasm');
  wrap(window.Storage && Storage.prototype, 'setItem', 'store');
  if (location.search.includes('quiet=1')) window.AudioContext = class { constructor() { throw new Error('quiet'); } };
  const shaders = {n: 0, ms: 0};
  for (const c of [window.WebGL2RenderingContext, window.WebGLRenderingContext]) if (c) for (const k of ['getShaderParameter', 'getProgramParameter']) {
    const was = c.prototype[k]; c.prototype[k] = function (...a) { const f = performance.now(); const o = was.apply(this, a); if (k[3] === 'S') shaders.n++; shaders.ms += performance.now() - f; return o; };
  }
  for (const c of [window.WebGL2RenderingContext, window.WebGLRenderingContext]) if (c) { const was = c.prototype.shaderSource;
    c.prototype.shaderSource = function (sh, text) { const names = [...String(text).matchAll(/\/\/ Stage \d+, ([^\n]+)/g)].map((m) => m[1]).join('+'); if (/gl_FragCo|sk_FragColor|out/.test(text)) mark('SH[' + (names || String(text).replace(/\s+/g, ' ').slice(-260)) + ']'); return was.apply(this, arguments); }; }
  for (const c of [window.WebGL2RenderingContext, window.WebGLRenderingContext]) if (c) for (const k of ['generateMipmap', 'renderbufferStorage', 'renderbufferStorageMultisample', 'readPixels', 'finish']) {
    const was = c.prototype[k]; if (was) c.prototype[k] = function (...a) { mark(k + (k[0] === 'r' ? a.slice(-2).join('x') : '')); return was.apply(this, a); };
  }
  const old = new URLSearchParams(location.search).get('old');
  let at = null, x = 0, y = 0;
  addEventListener('error', (e) => say({error: String(e.message)}));
  const send = (type, px, py) => {
    const view = document.querySelector('flutter-view') || document.body;
    const to = view;
    to.dispatchEvent(new PointerEvent(type, {clientX: px, clientY: py, pointerId: 7, pointerType: 'touch', isPrimary: true,
      bubbles: true, cancelable: true, composed: true, button: type === 'pointermove' ? -1 : 0, buttons: type === 'pointerup' ? 0 : 1, pressure: .5, width: 20, height: 20}));
  };
  const tap = async (px, py) => { send('pointerdown', px, py); await wait(60); send('pointerup', px, py); };
  let gaps = null, last = 0, long = [];
  const loop = (now) => { if (gaps) { gaps.push(now - last); if (now - last > 100) long.push([Math.round(gaps.reduce((a, b) => a + b, 0)), Math.round(now - last)]); } last = now; requestAnimationFrame(loop); };
  requestAnimationFrame(loop);
  const measure = async (name, work) => {
    await wait(30); gaps = []; last = performance.now(); long = []; busy = []; marks = []; start = last; shaders.n = shaders.ms = 0; const from = last; Object.assign(bits, {n: 0, main: 0, tex: 0, texMs: 0});
    await work();
    const all = gaps.slice().sort((a, b) => a - b); gaps = null; const took = performance.now() - from;
    const q = (p) => +(all[Math.floor(all.length * p)] || 0).toFixed(1);
    await say({name, fps: +(all.length / took * 1000).toFixed(1), median: q(.5), p95: q(.95), worst: +all.at(-1).toFixed(1), over50: all.filter((g) => g > 50).length, long, busy, shaders: shaders.n + ' in ' + Math.round(shaders.ms), marks: marks.slice(0, name[0] === 'o' ? 5 : 30).join(' '), bits: Object.values(bits).map(Math.round).join()});
  };
  const glide = async (x0, y0, x1, y1, ms) => {
    const n = Math.round(ms / 16); const from = performance.now();
    for (;;) { const t = Math.min(1, (performance.now() - from) / ms); send('pointermove', x0 + (x1 - x0) * t, y0 + (y1 - y0) * t); if (t >= 1) break; await wait(16); }
  };
  (async () => {
    while (!document.querySelector('flutter-view')) await wait(100);
    const w = innerWidth, h = innerHeight;
    await say({agent: navigator.userAgent, w, h, dpr: devicePixelRatio, coi: crossOriginIsolated, open: Math.round(performance.now()), dart: !!window._flutter && Object.keys(window._flutter).join()});
    await wait(9000);
    const safe = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--sab')) || 0;
    await say({mark: 'ready'}); await wait(1500);
    await measure('opening archery', async () => { await tap(w / 2, h - 47 - safe); await wait(5000); });
    await say({mark: 'board'}); await wait(1500);
    for (let k = 0; k < 4; k++) {
      await measure('waiting', () => wait(2500));
      if (old) {
        send('pointerdown', w / 2, h * .57);
        await measure('drawing', async () => { await glide(w / 2, h * .57, w / 2, h * .57 + 130, 1100); });
        await measure('aiming', async () => { await glide(w / 2, h * .57 + 130, w / 2 + 25, h * .57 + 95, 2200); });
        if (!k) await (say({mark: 'aimed'}), wait(2500));
        await measure('flying', async () => { send('pointerup', w / 2 + 25, h * .57 + 95); await wait(1700); });
      } else {
        send('pointerdown', w / 2, h * .5);
        await measure('aiming', async () => { await glide(w / 2, h * .5, w / 2 + 40, h * .5 - 20, 2200); });
        send('pointerup', w / 2 + 40, h * .5 - 20);
        if (!k) await (say({mark: 'aimed'}), wait(2500));
        const bx = w - 50, by = h * .425;
        send('pointerdown', bx, by);
        await measure('drawing', async () => { await glide(bx, by, bx, by + 190, 1100); await wait(700); });
        if (!k) await (say({mark: 'drawn'}), wait(2500));
        if (k) { say({mark: 'again' + k}); await wait(1200); }
        await measure('flying', async () => { send('pointerup', bx, by + 190); await wait(1700); });
      }
      await measure('landed', () => wait(2200));
      if (!k) await (say({mark: 'landed'}), wait(2500));
      await wait(2500); await tap(w / 2, h * .5); await wait(1500);
    }
    await say({mark: 'end'});
  })();
})();
