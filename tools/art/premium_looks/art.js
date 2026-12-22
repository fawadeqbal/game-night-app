// Draws the three premium looks: Royal Onyx, Mughal Garden and Truck Art.
// Run by render.js, in a browser page.
const TAU = Math.PI * 2;
function rng(s) {
  return () => {
    s |= 0;
    s = (s + 0x6d2b79f5) | 0;
    let t = Math.imul(s ^ (s >>> 15), 1 | s);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const P = new Uint8Array(512);
{
  const r = rng(7),
    a = [...Array(256).keys()];
  for (let i = 255; i; i--) {
    const j = (r() * (i + 1)) | 0;
    [a[i], a[j]] = [a[j], a[i]];
  }
  for (let i = 0; i < 512; i++) P[i] = a[i & 255];
}
const G = [...Array(16)].map((_, i) => [Math.cos((i * TAU) / 16), Math.sin((i * TAU) / 16)]);
function noise(x, y) {
  const X = Math.floor(x),
    Y = Math.floor(y),
    fx = x - X,
    fy = y - Y,
    u = fx * fx * fx * (fx * (fx * 6 - 15) + 10),
    v = fy * fy * fy * (fy * (fy * 6 - 15) + 10);
  const g = (i, j) => {
    const h = G[P[(P[(X + i) & 255] + Y + j) & 255] & 15];
    return h[0] * (fx - i) + h[1] * (fy - j);
  };
  const a = g(0, 0),
    b = g(1, 0),
    c = g(0, 1),
    d = g(1, 1);
  return (a + (b - a) * u + (c + (d - c) * u - (a + (b - a) * u)) * v) * 1.5;
}
function fbm(x, y, o) {
  let s = 0,
    a = 0.5;
  for (let i = 0; i < o; i++) {
    s += a * noise(x, y);
    x = x * 2.03 + 17;
    y = y * 2.03 + 9;
    a *= 0.5;
  }
  return s;
}
const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
function C(w, h) {
  const c = document.createElement('canvas');
  c.width = w;
  c.height = h;
  return c;
}
// stone: base clouds between two colours, then thin veins
function stone(w, h, unit, { a, b, veins, seed = 0 }) {
  const c = C(w, h),
    x = c.getContext('2d'),
    im = x.createImageData(w, h),
    d = im.data;
  a = hex(a);
  b = hex(b);
  veins = veins.map((v) => ({ ...v, c: hex(v.color) }));
  for (let j = 0, k = 0; j < h; j++)
    for (let i = 0; i < w; i++, k += 4) {
      const px = i / unit + seed,
        py = j / unit + seed * 1.7;
      const wx = fbm(px * 1.3, py * 1.3, 4),
        wy = fbm(px * 1.3 + 40, py * 1.3 + 11, 4);
      let t = Math.min(1, Math.max(0, 0.5 + fbm(px * 1.1 + wx, py * 1.1 + wy, 4) * 1.1));
      let r = a[0] + (b[0] - a[0]) * t,
        g = a[1] + (b[1] - a[1]) * t,
        bb = a[2] + (b[2] - a[2]) * t;
      for (const v of veins) {
        const n = Math.abs(
          noise((px + py * 0.55) * v.f + wx * v.warp + v.s, (py - px * 0.35) * v.f * 0.6 + wy * v.warp + v.s),
        );
        const m = Math.max(0, Math.min(1, 0.55 + noise(px * 0.9 + v.s * 3, py * 0.9) * 1.6));
        const W = v.w * (0.35 + m);
        let q = n < W ? 1 - n / W : 0;
        q = q * q * (3 - 2 * q) * v.o * m;
        r += (v.c[0] - r) * q;
        g += (v.c[1] - g) * q;
        bb += (v.c[2] - bb) * q;
      }
      d[k] = r;
      d[k + 1] = g;
      d[k + 2] = bb;
      d[k + 3] = 255;
    }
  x.putImageData(im, 0, 0);
  return c;
}
const STONE = {
  onyx: (w, h, u, s) =>
    stone(w, h, u, {
      a: '#08080b',
      b: '#24222a',
      seed: s,
      veins: [
        { color: '#8d8a96', f: 1.2, w: 0.03, o: 0.34, warp: 0.75, s: 3 },
        { color: '#e2b354', f: 1.3, w: 0.022, o: 1, warp: 0.8, s: 21 },
        { color: '#c9963b', f: 2.4, w: 0.022, o: 0.5, warp: 0.7, s: 55 },
      ],
    }),
  champagne: (w, h, u, s) =>
    stone(w, h, u, {
      a: '#cdbb9c',
      b: '#e6d9c1',
      seed: s,
      veins: [
        { color: '#8c7758', f: 1.2, w: 0.035, o: 0.42, warp: 0.8, s: 9 },
        { color: '#b98a35', f: 1.2, w: 0.018, o: 0.7, warp: 0.8, s: 31 },
      ],
    }),
  makrana: (w, h, u, s) =>
    stone(w, h, u, {
      a: '#e6e2d9',
      b: '#fffdf8',
      seed: s,
      veins: [
        { color: '#aaa69f', f: 1.1, w: 0.05, o: 0.4, warp: 1.7, s: 5 },
        { color: '#c9c2b2', f: 2, w: 0.05, o: 0.4, warp: 1.4, s: 44 },
      ],
    }),
  sandstone: (w, h, u, s) =>
    stone(w, h, u, {
      a: '#dca888',
      b: '#ecc6a8',
      seed: s,
      veins: [{ color: '#bd7f5e', f: 1.4, w: 0.09, o: 0.32, warp: 1, s: 5 }],
    }),
};
function rr(x, X, Y, W, H, R) {
  const p = new Path2D();
  p.roundRect(X, Y, W, H, R);
  return p;
}
function lin(x, x0, y0, x1, y1, cs) {
  const g = x.createLinearGradient(x0, y0, x1, y1);
  cs.forEach((c, i) =>
    Array.isArray(c) ? g.addColorStop(c[0], c[1]) : g.addColorStop(i / (cs.length - 1), c),
  );
  return g;
}
function rad(x, cx, cy, r, cs, fx = cx, fy = cy) {
  const g = x.createRadialGradient(fx, fy, 0, cx, cy, r);
  cs.forEach((c, i) =>
    Array.isArray(c) ? g.addColorStop(c[0], c[1]) : g.addColorStop(i / (cs.length - 1), c),
  );
  return g;
}
const GOLD = ['#fff2bf', '#dcaa45', '#9a6a1c', '#f6dc92', '#c08d2e', '#7c5214'];
const gold = (x, a, b, c, d) => lin(x, a, b, c, d, GOLD);
function goldLine(x, path, w, box) {
  x.save();
  x.lineJoin = 'round';
  x.lineCap = 'round';
  x.strokeStyle = 'rgba(0,0,0,.45)';
  x.lineWidth = w;
  x.translate(w * 0.35, w * 0.5);
  x.stroke(path);
  x.translate(-w * 0.35, -w * 0.5);
  x.strokeStyle = gold(x, ...box);
  x.stroke(path);
  x.restore();
}
function inset(x, path, blur, color, dx = 0, dy = 0) {
  x.save();
  x.clip(path);
  x.shadowColor = color;
  x.shadowBlur = blur;
  x.shadowOffsetX = dx;
  x.shadowOffsetY = dy;
  const p = new Path2D();
  p.rect(-4000, -4000, 9000, 9000);
  p.addPath(path);
  x.fillStyle = '#000';
  x.fill(p, 'evenodd');
  x.restore();
}
function perim(X, Y, W, H, R, n) {
  const s = [],
    L = [W - 2 * R, H - 2 * R],
    q = (Math.PI * R) / 2,
    T = 2 * L[0] + 2 * L[1] + 4 * q;
  for (let i = 0; i < n; i++) {
    let d = (i / n) * T;
    const seg = [
      [L[0], 0],
      [q, 1],
      [L[1], 2],
      [q, 3],
      [L[0], 4],
      [q, 5],
      [L[1], 6],
      [q, 7],
    ];
    let k = 0;
    while (d > seg[k][0]) {
      d -= seg[k][0];
      k++;
    }
    const c = [
      [X + W - R, Y + R, -Math.PI / 2],
      [X + W - R, Y + H - R, 0],
      [X + R, Y + H - R, Math.PI / 2],
      [X + R, Y + R, Math.PI],
    ];
    if (k % 2) {
      const [a, b, t] = c[(k - 1) / 2],
        th = t + d / R;
      s.push({ x: a + R * Math.cos(th), y: b + R * Math.sin(th), a: th });
    } else
      s.push(
        [
          { x: X + R + d, y: Y, a: -Math.PI / 2 },
          { x: X + W, y: Y + R + d, a: 0 },
          { x: X + W - R - d, y: Y + H, a: Math.PI / 2 },
          { x: X, y: Y + H - R - d, a: Math.PI },
        ][k / 2],
      );
  }
  return s;
}
// a petal pointing up, length 1
function petal(w = 0.42, tip = 0.0) {
  const p = new Path2D();
  p.moveTo(0, 0);
  p.bezierCurveTo(-w, -0.25, -w, -0.8, -tip, -1);
  if (tip) p.quadraticCurveTo(0, -0.86, tip, -1);
  p.bezierCurveTo(w, -0.8, w, -0.25, 0, 0);
  return p;
}
function flower(x, X, Y, R, o) {
  const { n = 6, cols, mid = '#f0c24b', line, rot = 0, w = 0.42, tip = 0, lw = 0.05 } = o;
  x.save();
  x.translate(X, Y);
  x.rotate(rot);
  for (let L = 0; L < (o.layers || 1); L++) {
    const S = R * (1 - L * 0.34),
      p = petal(w, tip);
    for (let i = 0; i < n; i++) {
      x.save();
      x.rotate(((i + L * 0.5) * TAU) / n);
      x.scale(S, S);
      x.fillStyle = rad(x, 0, 0, 1, cols[L % cols.length]);
      x.fill(p);
      if (line) {
        x.strokeStyle = line;
        x.lineWidth = lw;
        x.stroke(p);
      }
      if (o.stroke) {
        x.strokeStyle = o.stroke;
        x.lineWidth = 0.07;
        x.lineCap = 'round';
        x.beginPath();
        x.moveTo(0, -0.42);
        x.lineTo(0, -0.78);
        x.stroke();
      }
      x.restore();
    }
  }
  x.beginPath();
  x.arc(0, 0, R * 0.2, 0, TAU);
  x.fillStyle = mid;
  x.fill();
  if (line) {
    x.strokeStyle = line;
    x.lineWidth = R * lw;
    x.stroke();
  }
  x.restore();
}
function leaf(x, X, Y, len, ang, cols, line, w = 0.3) {
  x.save();
  x.translate(X, Y);
  x.rotate(ang);
  x.scale(len, len);
  const p = petal(w);
  x.fillStyle = lin(x, -w, 0, w, 0, cols);
  x.fill(p);
  if (line) {
    x.strokeStyle = line;
    x.lineWidth = 0.06;
    x.stroke(p);
  }
  x.restore();
}
const RED = ['#7f1016', '#c5262a', '#e8604a'],
  LAPIS = ['#12256b', '#2447ad', '#5f86dd'],
  JADE = ['#1f6b46', '#3f9a68'],
  LINE = '#b98a35';
const mfl = (x, X, Y, R, k, rot = 0) =>
  flower(x, X, Y, R, {
    n: k ? 5 : 8,
    cols: [k ? LAPIS : RED, k ? ['#dfe7ff', '#a8bff0'] : ['#ffd9a8', '#f0a35c']],
    layers: 2,
    line: LINE,
    rot,
    w: k ? 0.5 : 0.3,
    mid: '#edc255',
  });
// inlaid vine along a straight run
function star8(r) {
  const p = new Path2D();
  for (let i = 0; i < 16; i++) {
    const q = i % 2 ? r * 0.765 : r,
      a = (i * TAU) / 16;
    i ? p.lineTo(q * Math.cos(a), q * Math.sin(a)) : p.moveTo(q, 0);
  }
  p.closePath();
  return p;
}
const TC = {
  y: '#ffc81e',
  r: '#e01f2d',
  g: '#12924a',
  b: '#0f63b8',
  p: '#f0408a',
  o: '#ff7a1a',
  w: '#fff8e6',
  t: '#0a7f8c',
};
const rose = (x, X, Y, R, c = 'p') => {
  const q = {
    p: [
      ['#b3124f', '#f0408a', '#ff9cc4'],
      ['#ffd3e4', '#f0408a'],
    ],
    r: [
      ['#8e0b18', '#e01f2d', '#ff7a5a'],
      ['#ffd0b0', '#e8412f'],
    ],
    o: [
      ['#c4420a', '#ff7a1a', '#ffc060'],
      ['#fff0b8', '#ffa51f'],
    ],
  }[c];
  for (let i = 0; i < 5; i++)
    leaf(x, X, Y, R * 1.5, (i * TAU) / 5 + 0.5, ['#0b6b34', '#35b765'], '#073f20', 0.3);
  flower(x, X, Y, R, {
    n: 6,
    cols: q,
    layers: 2,
    line: '#fff8e6',
    w: 0.55,
    mid: TC.y,
    lw: 0.05,
    stroke: 'rgba(255,248,230,.75)',
  });
};
function peacock(x, X, Y, S, flip) {
  x.save();
  x.translate(X, Y);
  x.scale(flip ? -S : S, S);
  const F = [];
  for (let r = 0; r < 3; r++)
    for (let i = 0; i < 7 - r; i++) F.push([Math.PI * (0.62 + (0.62 * i) / (6 - r)), 150 - r * 38]);
  for (const [a, l] of F) {
    const ex = -10 + Math.sin(a + Math.PI * 0.0) * 0 + Math.cos(a) * l,
      ey = 20 + Math.sin(a) * l * 0.72;
    x.strokeStyle = '#0c7a45';
    x.lineWidth = 5;
    x.beginPath();
    x.moveTo(-10, 14);
    x.quadraticCurveTo(-10 + Math.cos(a) * l * 0.5, 20 + Math.sin(a) * l * 0.2, ex, ey);
    x.stroke();
    x.save();
    x.translate(ex, ey);
    x.rotate(a);
    for (const [p, q, c] of [
      [21, 14, '#12924a'],
      [16, 10.5, '#ffc81e'],
      [11, 7.5, '#ff7a1a'],
      [7, 5, '#0f3f9a'],
    ]) {
      x.beginPath();
      x.ellipse(0, 0, p, q, 0, 0, TAU);
      x.fillStyle = c;
      x.fill();
    }
    x.restore();
  }
  x.fillStyle = lin(x, -30, -10, 40, 40, ['#0fa3c4', '#0f4fa8']);
  x.beginPath();
  x.moveTo(-42, 22);
  x.bezierCurveTo(-30, -22, 18, -14, 24, -34);
  x.bezierCurveTo(28, -54, 22, -70, 34, -78);
  x.bezierCurveTo(50, -84, 56, -66, 48, -54);
  x.bezierCurveTo(42, -30, 58, 8, 34, 34);
  x.bezierCurveTo(14, 54, -24, 50, -42, 22);
  x.fill();
  x.strokeStyle = '#fff8e6';
  x.lineWidth = 2.5;
  x.stroke();
  x.fillStyle = '#e01f2d';
  x.beginPath();
  x.moveTo(-34, 20);
  x.quadraticCurveTo(-4, -10, 20, 12);
  x.quadraticCurveTo(0, 40, -34, 20);
  x.fill();
  x.strokeStyle = TC.y;
  x.lineWidth = 2.5;
  x.stroke();
  for (let i = 0; i < 3; i++) {
    x.fillStyle = TC.w;
    x.beginPath();
    x.arc(-14 + i * 11, 15, 3, 0, TAU);
    x.fill();
  }
  x.fillStyle = TC.y;
  x.beginPath();
  x.moveTo(51, -70);
  x.lineTo(68, -63);
  x.lineTo(50, -60);
  x.fill();
  x.fillStyle = '#fff';
  x.beginPath();
  x.arc(42, -68, 4.5, 0, TAU);
  x.fill();
  x.fillStyle = '#111';
  x.beginPath();
  x.arc(43, -68, 2.3, 0, TAU);
  x.fill();
  for (const [a, b] of [
    [22, -100],
    [34, -105],
    [46, -101],
  ]) {
    x.strokeStyle = '#0fa3c4';
    x.lineWidth = 2;
    x.beginPath();
    x.moveTo(37, -79);
    x.lineTo(a, b);
    x.stroke();
    x.fillStyle = TC.y;
    x.beginPath();
    x.arc(a, b, 4, 0, TAU);
    x.fill();
  }
  x.strokeStyle = TC.o;
  x.lineWidth = 4;
  for (const l of [2, 16]) {
    x.beginPath();
    x.moveTo(l, 44);
    x.lineTo(l + 3, 64);
    x.lineTo(l + 12, 66);
    x.stroke();
  }
  x.restore();
}
const PIPS = { 1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8], 6: [0, 2, 3, 5, 6, 8] };
const DT = {};
function dieBase(set, s) {
  const k = set + s;
  if (DT[k]) return DT[k];
  const c = C(s, s),
    x = c.getContext('2d');
  if (set == 'onyx') x.drawImage(STONE.onyx(s, s, s * 0.62, 2.3), 0, 0);
  if (set == 'mughal') x.drawImage(STONE.makrana(s, s, s * 0.6, 4.1), 0, 0);
  if (set == 'truck') {
    x.fillStyle = rad(x, s * 0.4, s * 0.35, s * 0.9, ['#ffe05a', '#ffc415', '#f7a400']);
    x.fillRect(0, 0, s, s);
  }
  return (DT[k] = c);
}
function face(set, v, s) {
  const c = C(s, s),
    x = c.getContext('2d'),
    box = rr(x, 0, 0, s, s, s * 0.18);
  x.save();
  x.clip(box);
  x.save();
  x.translate(s / 2, s / 2);
  x.rotate(((v % 4) * Math.PI) / 2);
  x.drawImage(dieBase(set, s), -s / 2, -s / 2);
  x.restore();
  if (set == 'truck') {
    // painted border of triangles and dots
    x.lineWidth = s * 0.075;
    x.strokeStyle = TC.r;
    x.stroke(rr(x, s * 0.0375, s * 0.0375, s * 0.925, s * 0.925, s * 0.15));
    const pts = perim(s * 0.075, s * 0.075, s * 0.85, s * 0.85, s * 0.115, 36);
    for (const p of pts) {
      x.save();
      x.translate(p.x, p.y);
      x.rotate(p.a);
      x.fillStyle = TC.g;
      x.beginPath();
      x.moveTo(0, -s * 0.04);
      x.lineTo(-s * 0.042, 0);
      x.lineTo(0, s * 0.04);
      x.fill();
      x.restore();
    }
    for (const p of perim(s * 0.037, s * 0.037, s * 0.926, s * 0.926, s * 0.15, 36)) {
      x.fillStyle = TC.w;
      x.beginPath();
      x.arc(p.x, p.y, s * 0.012, 0, TAU);
      x.fill();
    }
  }
  x.restore();
  inset(x, box, s * 0.13, set == 'onyx' ? 'rgba(0,0,0,.7)' : 'rgba(70,40,10,.32)', 0, -s * 0.065);
  inset(x, box, s * 0.06, set == 'onyx' ? 'rgba(255,255,255,.3)' : 'rgba(255,255,255,.8)', 0, s * 0.035);
  if (set == 'onyx')
    goldLine(x, rr(x, s * 0.055, s * 0.055, s * 0.89, s * 0.89, s * 0.13), s * 0.014, [0, 0, s, s]);
  if (set == 'mughal')
    goldLine(x, rr(x, s * 0.055, s * 0.055, s * 0.89, s * 0.89, s * 0.13), s * 0.011, [0, 0, s, s]);
  const pad = s * (set == 'truck' ? 0.16 : 0.14),
    cell = (s - 2 * pad) / 3;
  for (const k of PIPS[v]) {
    const X = pad + cell * ((k % 3) + 0.5),
      Y = pad + cell * (((k / 3) | 0) + 0.5),
      r = (cell * (v == 1 ? 0.98 : set == 'onyx' ? 0.74 : 0.84)) / 2;
    if (set == 'onyx') {
      x.save();
      x.shadowColor = 'rgba(0,0,0,.8)';
      x.shadowBlur = r * 0.4;
      x.shadowOffsetY = r * 0.12;
      x.fillStyle = gold(x, X - r, Y - r, X + r, Y + r);
      x.beginPath();
      x.arc(X, Y, r, 0, TAU);
      x.fill();
      x.restore();
      x.fillStyle = rad(x, X, Y, r * 0.85, ['#fff6d0', '#f0c865', '#b9842a'], X - r * 0.3, Y - r * 0.35);
      x.beginPath();
      x.arc(X, Y, r * 0.8, 0, TAU);
      x.fill();
      if (v == 1) {
        const p = star8(r * 0.55);
        x.save();
        x.translate(X, Y);
        x.fillStyle = 'rgba(90,55,8,.75)';
        x.fill(p);
        x.restore();
      }
    }
    if (set == 'mughal') {
      const big = v == 1;
      if (big) {
        for (let i = 0; i < 8; i++) leaf(x, X, Y, r * 1.75, (i * TAU) / 8 + TAU / 16, JADE, LINE, 0.2);
        mfl(x, X, Y, r * 1.35, 0);
      } else {
        x.fillStyle = 'rgba(60,40,10,.22)';
        x.beginPath();
        x.arc(X, Y + r * 0.08, r * 1.06, 0, TAU);
        x.fill();
        const lap = v % 2 == 0;
        x.fillStyle = lap ? rad(x, X, Y, r, ['#2f55c4', '#142a7c']) : rad(x, X, Y, r, ['#d8342f', '#8e1118']);
        x.beginPath();
        x.arc(X, Y, r, 0, TAU);
        x.fill();
        x.strokeStyle = '#d9ab4a';
        x.lineWidth = r * 0.12;
        x.stroke();
        flower(x, X, Y, r * 0.72, { n: 6, cols: [['#fff4d8', '#f3dca2']], w: 0.34, mid: '#d9a43a' });
      }
    }
    if (set == 'truck') {
      if (v == 1) {
        rose(x, X, Y, r * 1.5, 'r');
      } else {
        x.fillStyle = TC.w;
        x.beginPath();
        x.arc(X, Y, r * 1.12, 0, TAU);
        x.fill();
        x.fillStyle = v % 2 ? '#0f4f9e' : '#c8142a';
        x.beginPath();
        x.arc(X, Y, r * 0.98, 0, TAU);
        x.fill();
        flower(x, X, Y, r * 0.72, {
          n: 5,
          cols: [['#ffe48a', '#ffffff']],
          w: 0.5,
          mid: v % 2 ? '#c8142a' : '#0f63b8',
        });
      }
    }
  }
  // polish
  x.save();
  x.clip(box);
  x.fillStyle = lin(x, 0, 0, s * 0.8, s, [
    [0, 'rgba(255,255,255,' + (set == 'onyx' ? 0.2 : 0.28) + ')'],
    [0.32, 'rgba(255,255,255,.04)'],
    [0.33, 'rgba(255,255,255,0)'],
    [1, 'rgba(255,255,255,0)'],
  ]);
  x.fillRect(0, 0, s, s);
  x.restore();
  return c;
}
function strikerArt(x, set, X, Y, r) {
  x.save();
  x.translate(X, Y);
  const s = r / 100;
  x.scale(s, s);
  x.fillStyle = rad(x, 12, 20, 112, [
    [0, 'rgba(20,10,4,.65)'],
    [0.8, 'rgba(20,10,4,.5)'],
    [1, 'rgba(20,10,4,0)'],
  ]);
  x.beginPath();
  x.arc(12, 20, 112, 0, TAU);
  x.fill();
  const ci = (q) => {
    const p = new Path2D();
    p.arc(0, 0, q, 0, TAU);
    return p;
  };
  x.save();
  x.clip(ci(100));
  if (set == 'onyx') x.drawImage(STONE.onyx(300, 300, 170, 3.4), -100, -100, 200, 200);
  if (set == 'mughal') x.drawImage(STONE.makrana(300, 300, 170, 3.4), -100, -100, 200, 200);
  if (set == 'truck') {
    x.fillStyle = TC.r;
    x.fillRect(-100, -100, 200, 200);
  }
  x.restore();
  const B = [-100, -100, 100, 100];
  if (set == 'onyx') {
    goldLine(x, ci(95), 9, B);
    goldLine(x, ci(72), 4, B);
    for (let i = 0; i < 24; i++) {
      x.save();
      x.rotate((i * TAU) / 24);
      x.fillStyle = '#e7bb5c';
      x.beginPath();
      x.arc(0, -83, i % 2 ? 2 : 3.4, 0, TAU);
      x.fill();
      x.restore();
    }
    const p = new Path2D();
    for (let i = 0; i < 16; i++) {
      const q = i % 2 ? 16 : i % 4 ? 38 : 60,
        a = (i * TAU) / 16 - Math.PI / 2;
      i ? p.lineTo(q * Math.cos(a), q * Math.sin(a)) : p.moveTo(q * Math.cos(a), q * Math.sin(a));
    }
    p.closePath();
    x.fillStyle = gold(x, -50, -50, 50, 50);
    x.fill(p);
    x.fillStyle = '#17151b';
    x.fill(ci(9));
  }
  if (set == 'mughal') {
    goldLine(x, ci(96), 6, B);
    goldLine(x, ci(76), 2.6, B);
    for (let i = 0; i < 12; i++) {
      x.save();
      x.rotate((i * TAU) / 12);
      i % 2 ? leaf(x, 0, -79, 14, 0, JADE, LINE, 0.35) : mfl(x, 0, -86, 8, (i / 2) % 2);
      x.restore();
    }
    for (let i = 0; i < 8; i++) leaf(x, 0, 0, 68, (i * TAU) / 8 + TAU / 16, JADE, LINE, 0.17);
    mfl(x, 0, 0, 54, 0);
  }
  if (set == 'truck') {
    x.fillStyle = TC.y;
    x.fill(ci(94));
    for (let i = 0; i < 20; i++) {
      x.save();
      x.rotate((i * TAU) / 20);
      x.fillStyle = i % 2 ? TC.g : TC.b;
      x.beginPath();
      x.moveTo(-13, -92);
      x.lineTo(13, -92);
      x.lineTo(0, -70);
      x.fill();
      x.restore();
    }
    x.fillStyle = TC.w;
    x.fill(ci(69));
    x.fillStyle = TC.t;
    x.fill(ci(64));
    for (let i = 0; i < 20; i++) {
      x.save();
      x.rotate((i * TAU) / 20);
      x.fillStyle = TC.y;
      x.beginPath();
      x.arc(0, -58, 2.6, 0, TAU);
      x.fill();
      x.restore();
    }
    rose(x, 0, 0, 36, 'p');
  }
  x.globalAlpha = 0.9;
  x.fillStyle = rad(x, 0, 0, 100, [
    [0, 'rgba(255,255,255,0)'],
    [0.8, 'rgba(0,0,0,0)'],
    [1, 'rgba(0,0,0,.35)'],
  ]);
  x.fill(ci(100));
  x.strokeStyle = 'rgba(255,255,255,.75)';
  x.lineCap = 'round';
  x.lineWidth = 5;
  x.beginPath();
  x.arc(0, 0, 87, 3.6, 4.5);
  x.stroke();
  x.restore();
}
function carrom(set) {
  const F = 58,
    W = 1000 + 2 * F,
    c = C(W, W),
    x = c.getContext('2d');
  carromFrame(x, set, W, F);
  x.save();
  x.translate(F, F);
  const bed = rr(x, 0, 0, 1000, 1000, 6);
  x.save();
  x.clip(bed);
  if (set == 'onyx') x.drawImage(STONE.champagne(500, 500, 170, 3), 0, 0, 1000, 1000);
  if (set == 'mughal') x.drawImage(STONE.sandstone(500, 500, 150, 3), 0, 0, 1000, 1000);
  if (set == 'truck') {
    x.fillStyle = rad(x, 500, 500, 760, ['#ffeeb4', '#fbdc88', '#efc05a']);
    x.fillRect(0, 0, 1000, 1000);
  }
  const L = { onyx: '#3a2a10', mughal: '#5b1f16', truck: '#8c1430' }[set],
    D = { onyx: '#17151b', mughal: '#a8161d', truck: '#e01f2d' }[set];
  const ln = (w, a = 1) => {
    x.strokeStyle = L;
    x.lineWidth = w;
    x.globalAlpha = a;
  };
  for (let s = 0; s < 4; s++) {
    x.save();
    x.translate(500, 500);
    x.rotate((s * Math.PI) / 2);
    x.translate(-500, -500);
    for (const [y, w] of [
      [830, 3.4],
      [890, 3.4],
      [836, 1.2],
      [884, 1.2],
    ]) {
      ln(w);
      x.beginPath();
      x.moveTo(200, y);
      x.lineTo(800, y);
      x.stroke();
    }
    for (const a of [200, 800]) {
      x.fillStyle = { onyx: '#dfd0b4', mughal: '#f4d9c2', truck: '#fff3c8' }[set];
      x.beginPath();
      x.arc(a, 860, 30, 0, TAU);
      x.fill();
      ln(3);
      x.stroke();
      if (set == 'onyx') {
        x.fillStyle = D;
        x.beginPath();
        x.arc(a, 860, 22, 0, TAU);
        x.fill();
        x.strokeStyle = '#d6a648';
        x.lineWidth = 3;
        x.beginPath();
        x.arc(a, 860, 17, 0, TAU);
        x.stroke();
      }
      if (set == 'mughal') mfl(x, a, 860, 24, a > 500);
      if (set == 'truck')
        flower(x, a, 860, 24, { n: 6, cols: [['#8e0b18', '#e01f2d']], w: 0.55, mid: TC.y, line: '#fff8e6' });
    }
    if (set == 'mughal') {
      for (let i = 0; i < 7; i++) {
        const X = 290 + i * 70;
        leaf(x, X, 860, 20, Math.PI / 2 - 0.6, JADE, LINE, 0.3);
        leaf(x, X, 860, 20, -Math.PI / 2 + 0.6, JADE, LINE, 0.3);
        x.fillStyle = i % 2 ? '#c5262a' : '#2447ad';
        x.beginPath();
        x.arc(X, 860, 6, 0, TAU);
        x.fill();
      }
    }
    if (set == 'truck') {
      for (let i = 0; i < 13; i++) {
        const X = 248 + i * 42;
        x.fillStyle = [TC.g, TC.p, TC.b, TC.o][i % 4];
        x.beginPath();
        x.moveTo(X - 13, 875);
        x.lineTo(X, 847);
        x.lineTo(X + 13, 875);
        x.fill();
      }
    }
    if (set == 'onyx') {
      x.fillStyle = '#b98a35';
      for (let i = 0; i < 9; i++) {
        x.save();
        x.translate(260 + i * 60, 860);
        x.rotate(Math.PI / 4);
        const q = i % 2 ? 5 : 8;
        x.fillRect(-q, -q, 2 * q, 2 * q);
        x.restore();
      }
    }
    ln(3);
    x.lineCap = 'round';
    x.beginPath();
    x.moveTo(128, 872);
    x.lineTo(318, 682);
    x.moveTo(135, 845);
    x.lineTo(128, 872);
    x.lineTo(155, 865);
    x.stroke();
    x.beginPath();
    x.arc(318, 682, 26, 2.36 + 0.7, 2.36 - 0.7 + TAU);
    x.stroke();
    x.restore();
  }
  ln(3.4);
  x.beginPath();
  x.arc(500, 500, 172, 0, TAU);
  x.stroke();
  ln(1.3);
  x.beginPath();
  x.arc(500, 500, 164, 0, TAU);
  x.stroke();
  if (set == 'onyx') {
    for (let i = 0; i < 16; i++) {
      x.save();
      x.translate(500, 500);
      x.rotate((i * TAU) / 16);
      const l = i % 2 ? 100 : 154;
      x.beginPath();
      x.moveTo(0, 0);
      x.lineTo(-20, -46);
      x.lineTo(0, -l);
      x.closePath();
      x.fillStyle = i % 2 ? '#b98a35' : '#1b191f';
      x.fill();
      x.beginPath();
      x.moveTo(0, 0);
      x.lineTo(20, -46);
      x.lineTo(0, -l);
      x.closePath();
      x.fillStyle = i % 2 ? '#e3bd6c' : '#4a4550';
      x.fill();
      x.restore();
    }
  }
  if (set == 'mughal') {
    for (let i = 0; i < 12; i++) leaf(x, 500, 500, 156, (i * TAU) / 12 + TAU / 24, JADE, LINE, 0.14);
    for (let i = 0; i < 12; i++)
      mfl(x, 500 + 138 * Math.cos((i * TAU) / 12), 500 + 138 * Math.sin((i * TAU) / 12), 19, i % 2, i);
    mfl(x, 500, 500, 112, 0);
  }
  if (set == 'truck') {
    for (let i = 0; i < 24; i++) {
      x.save();
      x.translate(500, 500);
      x.rotate((i * TAU) / 24);
      x.fillStyle = i % 2 ? TC.g : TC.b;
      x.beginPath();
      x.moveTo(-20, -160);
      x.lineTo(20, -160);
      x.lineTo(0, -124);
      x.fill();
      x.restore();
    }
    rose(x, 500, 500, 92, 'p');
  }
  if (set == 'truck')
    for (const [a, b, cc] of [
      [500, 240, 'o'],
      [500, 760, 'o'],
      [240, 500, 'r'],
      [760, 500, 'r'],
    ])
      rose(x, a, b, 30, cc);
  for (const [a, b] of [
    [44, 44],
    [956, 44],
    [44, 956],
    [956, 956],
  ]) {
    x.fillStyle = { onyx: '#d6a648', mughal: '#fffaf0', truck: TC.y }[set];
    x.beginPath();
    x.arc(a, b, 54, 0, TAU);
    x.fill();
    if (set == 'mughal') {
      x.strokeStyle = '#b98a35';
      x.lineWidth = 3;
      x.stroke();
    }
    x.fillStyle = rad(x, a + 4, b + 8, 50, ['#000', '#0d0705', '#2a1a10']);
    x.beginPath();
    x.arc(a, b, 45, 0, TAU);
    x.fill();
  }
  inset(x, bed, 34, 'rgba(30,12,4,.6)');
  x.fillStyle = rad(x, 300, 220, 1000, [
    [0, 'rgba(255,248,226,.3)'],
    [0.5, 'rgba(255,248,226,0)'],
    [1, 'rgba(50,24,6,.28)'],
  ]);
  x.fillRect(0, 0, 1000, 1000);
  x.restore();
  x.restore();
  return c;
}
function frame(set) {
  const c = C(520, 520),
    x = c.getContext('2d');
  x.translate(260, 260); // hole radius 170
  const ci = (q, r = 0) => {
      const p = new Path2D();
      p.arc(0, 0, q, 0, TAU);
      if (r) p.arc(0, 0, r, 0, TAU, true);
      return p;
    },
    B = [-230, -230, 230, 230];
  x.save();
  x.shadowColor = 'rgba(0,0,0,.55)';
  x.shadowBlur = 20;
  x.shadowOffsetY = 8;
  if (set == 'onyx') {
    x.fillStyle = '#141217';
    x.fill(ci(226, 172), 'evenodd');
    x.restore();
    x.save();
    x.clip(ci(226, 172), 'evenodd');
    x.drawImage(STONE.onyx(460, 460, 150, 6), -230, -230);
    x.restore();
    goldLine(x, ci(224), 9, B);
    goldLine(x, ci(175), 8, B);
    goldLine(x, ci(199), 1.8, B);
    for (let i = 0; i < 8; i++) {
      x.save();
      x.rotate((i * TAU) / 8);
      const b = i % 2 ? 13 : 24;
      x.translate(0, -(i % 2 ? 199 : 206));
      x.rotate(Math.PI / 4);
      x.shadowColor = 'rgba(0,0,0,.6)';
      x.shadowBlur = 8;
      x.fillStyle = gold(x, -b, -b, b, b);
      x.fillRect(-b, -b, 2 * b, 2 * b);
      x.shadowBlur = 0;
      x.fillStyle = i % 2 ? '#17151b' : lin(x, -b, -b, b, b, ['#fff', '#d8d2ea', '#8a83a8']);
      x.fillRect(-b * 0.6, -b * 0.6, b * 1.2, b * 1.2);
      x.restore();
    }
  }
  if (set == 'mughal') {
    const p = new Path2D(),
      n = 16;
    for (let i = 0; i <= n; i++) {
      const a = (i * TAU) / n,
        b = ((i - 0.5) * TAU) / n;
      i
        ? p.quadraticCurveTo(250 * Math.cos(b), 250 * Math.sin(b), 222 * Math.cos(a), 222 * Math.sin(a))
        : p.moveTo(222, 0);
    }
    p.closePath();
    p.moveTo(172, 0);
    p.arc(0, 0, 172, 0, TAU, true);
    x.fillStyle = '#fff';
    x.fill(p, 'evenodd');
    x.restore();
    x.save();
    x.clip(p, 'evenodd');
    x.drawImage(STONE.makrana(500, 500, 150, 6), -250, -250);
    x.restore();
    inset(x, p, 12, 'rgba(90,60,20,.4)');
    goldLine(x, p, 4.5, B);
    goldLine(x, ci(174), 7, B);
    for (let i = 0; i < 16; i++) {
      x.save();
      x.rotate((i * TAU) / 16);
      if (i % 2) {
        leaf(x, 0, -190, 24, Math.PI / 2 - 0.7, JADE, LINE, 0.32);
        leaf(x, 0, -190, 24, -Math.PI / 2 + 0.7, JADE, LINE, 0.32);
        x.fillStyle = '#d9a43a';
        x.beginPath();
        x.arc(0, -192, 5, 0, TAU);
        x.fill();
      } else mfl(x, 0, -203, i % 4 ? 19 : 23, (i / 2) % 2);
      x.restore();
    }
  }
  if (set == 'truck') {
    x.fillStyle = TC.w;
    for (let i = 0; i < 24; i++) {
      x.beginPath();
      x.arc(218 * Math.cos((i * TAU) / 24), 218 * Math.sin((i * TAU) / 24), 29, 0, TAU);
      x.fill();
    }
    x.restore();
    for (let i = 0; i < 24; i++) {
      const X = 218 * Math.cos((i * TAU) / 24),
        Y = 218 * Math.sin((i * TAU) / 24);
      for (const [r, q] of [
        [25, [TC.p, TC.g, TC.o, TC.b][i % 4]],
        [13, TC.y],
        [6, TC.r],
      ]) {
        x.fillStyle = q;
        x.beginPath();
        x.arc(X, Y, r, 0, TAU);
        x.fill();
      }
    }
    x.save();
    x.clip(ci(216, 172), 'evenodd');
    x.fillStyle = TC.r;
    x.fillRect(-250, -250, 500, 500);
    x.restore();
    for (let i = 0; i < 48; i++) {
      x.save();
      x.rotate((i * TAU) / 48);
      x.fillStyle = i % 2 ? TC.y : TC.w;
      x.beginPath();
      x.moveTo(-10, -212);
      x.lineTo(10, -212);
      x.lineTo(0, -188);
      x.fill();
      x.restore();
    }
    x.strokeStyle = TC.y;
    x.lineWidth = 9;
    x.stroke(ci(176));
    rose(x, 0, 208, 30, 'p');
    for (const s of [-1, 1]) rose(x, s * 52, 196, 20, 'o');
    for (const s of [-1, 1]) rose(x, s * 208 * Math.cos(0.7), -208 * Math.sin(0.7), 22, s > 0 ? 'p' : 'o');
  }
  return c;
}
function striker(set) {
  const c = C(520, 520),
    x = c.getContext('2d');
  strikerArt(x, set, 248, 242, 210);
  return c;
}

// ---------- the frame round the carrom board ----------
function vine(x, X, Y, n, amp, st, R) {
  x.save();
  x.translate(X, Y);
  x.beginPath();
  for (let i = 0; i <= n * st; i += 0.5) {
    const y = Math.sin((i / st) * Math.PI) * amp;
    i ? x.lineTo(i, y) : x.moveTo(i, y);
  }
  x.strokeStyle = '#2f7d53';
  x.lineWidth = R * 0.17;
  x.stroke();
  for (let i = 0; i < n; i++) {
    const c = (i + 0.5) * st,
      s = i % 2 ? -1 : 1;
    leaf(x, c - st * 0.38, s * amp * 0.3, R, Math.PI / 2 + s * 0.9, JADE, LINE);
    leaf(x, c + st * 0.38, s * amp * 0.3, R, -Math.PI / 2 - s * 0.9, JADE, LINE);
    mfl(x, c, -s * amp * 0.15, R, i % 2, i);
  }
  x.restore();
}
const goldBand = (x, p, w) => {
  x.save();
  x.lineJoin = 'round';
  x.strokeStyle = 'rgba(0,0,0,.4)';
  x.lineWidth = w * 1.5;
  x.translate(0, w * 0.3);
  x.stroke(p);
  x.translate(0, -w * 0.3);
  x.strokeStyle = '#b98532';
  x.lineWidth = w;
  x.stroke(p);
  x.strokeStyle = '#f3d88e';
  x.lineWidth = w * 0.42;
  x.stroke(p);
  x.restore();
};
const transposed = (x, f) => {
  f();
  x.save();
  x.transform(0, 1, 1, 0, 0, 0);
  f();
  x.restore();
};
const allSides = (x, W, f) => {
  for (const m of [
    [1, 0, 0, 1, 0, 0],
    [1, 0, 0, -1, 0, W],
  ]) {
    x.save();
    x.transform(...m);
    f();
    x.restore();
  }
  for (const m of [
    [0, 1, 1, 0, 0, 0],
    [0, 1, -1, 0, W, 0],
  ]) {
    x.save();
    x.transform(...m);
    f();
    x.restore();
  }
};
// Rows that go round, spaced the same on every side. gap: between two, on a straight part.
function ring(i, W, R, gap) {
  const L = W - 2 * R,
    n = Math.round(L / gap),
    r = Math.max(0.1, R - i),
    o = [],
    m = Math.max(1, Math.round((Math.PI * r) / 2 / gap));
  const c = [
    [W - R, R, -Math.PI / 2],
    [W - R, W - R, 0],
    [R, W - R, Math.PI / 2],
    [R, R, Math.PI],
  ];
  const s = [
    (d) => [R + d, i, -Math.PI / 2],
    (d) => [W - i, R + d, 0],
    (d) => [W - R - d, W - i, Math.PI / 2],
    (d) => [i, W - R - d, Math.PI],
  ];
  for (let q = 0; q < 4; q++) {
    for (let j = 0; j <= n; j++) {
      const [x, y, a] = s[q](j * gap);
      o.push({ x, y, a, j });
    }
    for (let j = 1; j < m; j++) {
      const a = c[q][2] + ((j / m) * Math.PI) / 2;
      o.push({ x: c[q][0] + r * Math.cos(a), y: c[q][1] + r * Math.sin(a), a, j });
    }
  }
  return o;
}
function painted(x, W, t, R, u) {
  const box = (i) => rr(x, i, i, W - 2 * i, W - 2 * i, Math.max(1, R - i)),
    dots = (i, gap, r, c) => {
      for (const p of ring(i, W, R, gap)) {
        x.fillStyle = c;
        x.beginPath();
        x.arc(p.x, p.y, r, 0, TAU);
        x.fill();
      }
    },
    band = (i, w, c) => {
      x.strokeStyle = c;
      x.lineWidth = w;
      x.stroke(box(i));
    };
  x.save();
  x.clip(rr(x, 0, 0, W, W, R));
  x.save();
  const hole = new Path2D();
  hole.rect(0, 0, W, W);
  hole.addPath(box(t));
  x.clip(hole, 'evenodd');
  x.fillStyle = TC.r;
  x.fillRect(0, 0, W, W);
  band(t * 0.09, t * 0.18, TC.y);
  dots(t * 0.09, u * 8, t * 0.045, TC.r);
  for (const p of ring(t * 0.5, W, R, u * 12)) {
    x.save();
    x.translate(p.x, p.y);
    x.rotate(p.a + Math.PI / 2);
    const h = t * 0.3,
      w = u * 5.4;
    x.fillStyle = p.j % 2 ? TC.g : TC.b;
    x.beginPath();
    x.moveTo(-w, h);
    x.lineTo(0, -h);
    x.lineTo(w, h);
    x.fill();
    x.fillStyle = TC.y;
    x.beginPath();
    x.moveTo(-w * 0.55, h);
    x.lineTo(0, -h * 0.15);
    x.lineTo(w * 0.55, h);
    x.fill();
    x.restore();
  }
  band(t * 0.9, t * 0.2, TC.w);
  dots(t * 0.9, u * 8, t * 0.05, TC.p);
  x.restore();
  x.restore();
}
function carromFrame(x, set, W, F) {
  const R = 40,
    out = rr(x, 0, 0, W, W, R),
    inn = rr(x, F - 2, F - 2, W - 2 * F + 4, W - 2 * F + 4, 8);
  if (set == 'onyx') {
    x.save();
    x.clip(out);
    x.drawImage(STONE.onyx(W >> 1, W >> 1, W * 0.16, 5), 0, 0, W, W);
    x.restore();
    goldBand(x, rr(x, 4, 4, W - 8, W - 8, R - 4), 6);
    goldBand(x, inn, 6);
    const d = (X, Y, r) => {
      x.save();
      x.translate(X, Y);
      x.rotate(Math.PI / 4);
      x.fillStyle = gold(x, -r, -r, r, r);
      x.fillRect(-r, -r, 2 * r, 2 * r);
      x.fillStyle = '#17151b';
      x.fillRect(-r * 0.5, -r * 0.5, r, r);
      x.restore();
    };
    allSides(x, W, () => {
      d(W / 2, F / 2, 14);
      d(W / 2 - 58, F / 2, 7);
      d(W / 2 + 58, F / 2, 7);
    });
  }
  if (set == 'mughal') {
    x.save();
    x.clip(out);
    x.drawImage(STONE.makrana(W >> 1, W >> 1, W * 0.2, 5), 0, 0, W, W);
    x.restore();
    const L = 74,
      n = 17;
    allSides(x, W, () => vine(x, L, F / 2, n, F * 0.17, (W - 2 * L) / n, F * 0.25));
    goldBand(x, rr(x, 3, 3, W - 6, W - 6, R - 3), 5);
    goldBand(x, inn, 6);
  }
  if (set == 'truck') painted(x, W, F, R, (W - 2 * R) / 360);
  for (const [a, b, c] of [
    [0, 0, 'p'],
    [1, 0, 'o'],
    [1, 1, 'p'],
    [0, 1, 'o'],
  ]) {
    const e = F * 0.5 + 6,
      X = a ? W - e : e,
      Y = b ? W - e : e;
    if (set == 'mughal') {
      for (let j = 0; j < 8; j++) leaf(x, X, Y, F * 0.5, (j * TAU) / 8 + 0.39, JADE, LINE, 0.22);
      mfl(x, X, Y, F * 0.36, a ^ b);
    }
    if (set == 'truck') rose(x, X, Y, F * 0.5, c);
  }
}

// ---------- a dice table of any size: a corner, a piece of edge that repeats, and what lies on the cloth ----------
// In points, as packages/design_system/lib/src/looks/table_look.dart has them.
const RIM = 20,
  CORNER = 50,
  PERIOD = 48,
  RADIUS = 26,
  SIDE = 2 * RADIUS + PERIOD * 6;
function tableRim(set, k) {
  const c = C(SIDE * k, SIDE * k),
    x = c.getContext('2d');
  x.scale(k, k);
  const W = SIDE,
    box = (i, r) => rr(x, i, i, W - 2 * i, W - 2 * i, r);
  if (set == 'onyx') {
    goldBand(x, box(1.2, RADIUS - 1.2), 2);
    goldBand(x, box(RIM - 1, RADIUS - RIM + 1), 1.8);
    const steps = (i, q) => {
      const p = new Path2D(),
        a = [
          [i, W / 2],
          [i, i + 2 * q],
          [i + q, i + 2 * q],
          [i + q, i + q],
          [i + 2 * q, i + q],
          [i + 2 * q, i],
          [W / 2, i],
        ];
      a.forEach(([X, Y], j) => (j ? p.lineTo(X, Y) : p.moveTo(X, Y)));
      return p;
    };
    goldBand(x, steps(29, 8.2), 1.2);
    x.globalAlpha = 0.7;
    goldBand(x, steps(33, 8.2), 0.6);
    x.globalAlpha = 1;
  }
  if (set == 'mughal') {
    const a = RIM + 8,
      r = 22,
      p = new Path2D();
    p.moveTo(a, W);
    p.lineTo(a, a + r);
    const at = (t) => [a + r - r * Math.cos(t), a + r - r * Math.sin(t)],
      N = 3;
    for (let i = 0; i < N; i++) {
      const t = (((i + 0.5) / N) * Math.PI) / 2,
        b = at((((i + 1) / N) * Math.PI) / 2);
      p.quadraticCurveTo(a + r - r * 1.42 * Math.cos(t), a + r - r * 1.42 * Math.sin(t), b[0], b[1]);
    }
    p.lineTo(W, a);
    const dark = new Path2D(p);
    dark.lineTo(W, 0);
    dark.lineTo(0, 0);
    dark.lineTo(0, W);
    dark.closePath();
    x.fillStyle = 'rgba(4,38,28,.6)';
    x.fill(dark);
    goldBand(x, p, 1.4);
    const ringP = new Path2D(box(0, RADIUS));
    ringP.addPath(box(RIM, RADIUS - RIM));
    x.save();
    x.shadowColor = 'rgba(0,0,0,.5)';
    x.shadowBlur = 5 * k;
    x.shadowOffsetY = 1 * k;
    x.fillStyle = '#f3efe6';
    x.fill(ringP, 'evenodd');
    x.restore();
    transposed(x, () => vine(x, RADIUS, RIM / 2, 8, 3.6, 24, 5.2));
    for (let j = 0; j < 8; j++) leaf(x, 14, 14, 11, (j * TAU) / 8 + 0.39, JADE, LINE, 0.22);
    mfl(x, 14, 14, 8, 0);
    goldBand(x, box(1, RADIUS - 1), 1.5);
    goldBand(x, box(RIM - 0.6, RADIUS - RIM + 0.6), 1.6);
  }
  if (set == 'truck') {
    x.save();
    x.beginPath();
    const cl = box(RIM - 1, RADIUS - RIM + 1);
    x.clip(cl);
    for (const p of ring(RIM, W, RADIUS, 24))
      for (const [r, q] of [
        [12.6, TC.w],
        [11, p.j % 2 ? TC.o : TC.p],
        [6, TC.y],
      ]) {
        x.fillStyle = q;
        x.beginPath();
        x.arc(p.x, p.y, r, 0, TAU);
        x.fill();
      }
    x.restore();
    painted(x, W, RIM, RADIUS, 1);
    rose(x, 15, 15, 11, 'p');
  }
  return c;
}
function crop(c, X, Y, W, H) {
  const o = C(W, H);
  o.getContext('2d').drawImage(c, -X, -Y);
  return o;
}
const tableCorner = (set, k = 3) => crop(tableRim(set, k), 0, 0, CORNER * k, CORNER * k);
const tableEdge = (set, k = 3) => crop(tableRim(set, k), CORNER * k, 0, PERIOD * k, CORNER * k);
// What fills the cloth: onyx is one picture, the garden's lattice repeats.
function tableCloth(set) {
  if (set == 'onyx') return STONE.onyx(560, 840, 250, 1);
  const g = 46 * 3,
    c = C(g, g),
    x = c.getContext('2d');
  x.strokeStyle = 'rgba(246,214,132,.2)';
  x.lineWidth = 3.3;
  x.translate(g / 2, g / 2);
  x.stroke(star8(g / 2));
  x.beginPath();
  x.arc(0, 0, g * 0.12, 0, TAU);
  x.stroke();
  return c;
}
// Lies in the middle, under the dice.
function tableMiddle(set) {
  const k = 2,
    c = C(340 * k, 340 * k),
    x = c.getContext('2d');
  x.scale(k, k);
  x.translate(170, 170);
  if (set == 'onyx') {
    for (let i = 0; i < 48; i++) {
      x.rotate(TAU / 48);
      const l = i % 2 ? 142 : 166;
      x.strokeStyle = lin(x, 0, -108, 0, -l, ['rgba(230,185,95,.6)', 'rgba(230,185,95,0)']);
      x.lineWidth = 1;
      x.beginPath();
      x.moveTo(0, -108);
      x.lineTo(0, -l);
      x.stroke();
    }
    const p = new Path2D();
    p.arc(0, 0, 106, 0, TAU);
    goldBand(x, p, 1);
  } else {
    x.globalAlpha = 0.3;
    flower(x, 0, 0, 150, {
      n: 12,
      cols: [
        ['#0b6f86', '#35c4cf'],
        ['#0b6f86', '#2bb6c4'],
      ],
      layers: 2,
      line: '#8fe6ec',
      lw: 0.012,
      w: 0.24,
      mid: '#0b6f86',
    });
  }
  return c;
}
// Stands under the dice (flowers) or over them (peacocks).
function tableMotif(set) {
  const k = 3;
  if (set == 'mughal') {
    const c = C(250 * k, 84 * k),
      x = c.getContext('2d');
    x.scale(k, k);
    for (const s of [-1, 0, 1]) {
      const X = 125 + s * 92,
        Y = 82,
        h = s ? 50 : 66;
      x.strokeStyle = '#7fc79a';
      x.lineWidth = 1.8;
      const st = (d, h) => {
        x.beginPath();
        x.moveTo(X, Y);
        x.quadraticCurveTo(X + d * 0.1, Y - h * 0.6, X + d, Y - h);
        x.stroke();
      };
      st(0, h);
      st(-20, h * 0.68);
      st(20, h * 0.68);
      for (const q of [-1, 1])
        for (let j = 0; j < 3; j++)
          leaf(x, X + q, Y - j * 8, 22 - j * 4, q * (1.25 - j * 0.28), ['#3f9a68', '#8fd3a6'], LINE, 0.2);
      mfl(x, X, Y - h, 12, s != 0);
      mfl(x, X - 20, Y - h * 0.68, 8.2, s == 0, 0.3);
      mfl(x, X + 20, Y - h * 0.68, 8.2, s == 0, 0.3);
    }
    return c;
  }
  const c = C(300 * k, 96 * k),
    x = c.getContext('2d');
  x.scale(k, k);
  peacock(x, 98, 54, 0.46, false);
  peacock(x, 202, 54, 0.46, true);
  rose(x, 150, 66, 15, 'r');
  rose(x, 126, 82, 8, 'o');
  rose(x, 174, 82, 8, 'o');
  return c;
}
// The light round a die that shows a six.
function shine(set) {
  const c = C(400, 400),
    x = c.getContext('2d'),
    col = { onyx: '255,205,105', mughal: '255,236,190', truck: '255,220,60' }[set];
  x.fillStyle = rad(x, 200, 200, 196, [
    [0, `rgba(${col},.75)`],
    [0.6, `rgba(${col},.42)`],
    [1, `rgba(${col},0)`],
  ]);
  x.fillRect(0, 0, 400, 400);
  const r = rng(12);
  for (let i = 0; i < 16; i++) {
    const a = ((i + r() * 0.7) * TAU) / 16,
      d = 148 + r() * 36,
      s = 6 + r() * 10;
    x.save();
    x.translate(200 + Math.cos(a) * d, 200 + Math.sin(a) * d);
    if (set == 'onyx') {
      x.fillStyle = '#ffe9ae';
      x.beginPath();
      for (let j = 0; j < 8; j++) {
        const q = j % 2 ? s * 0.18 : s;
        x.lineTo(q * Math.cos((j * TAU) / 8), q * Math.sin((j * TAU) / 8));
      }
      x.fill();
    } else if (set == 'mughal') {
      x.rotate(a);
      x.scale(s * 1.2, s * 1.2);
      x.fillStyle = i % 3 ? '#f2a9a0' : '#fff2e4';
      x.fill(petal(0.4));
    } else
      flower(x, 0, 0, s, {
        n: 5,
        cols: [[i % 2 ? '#ffd0e0' : '#fff', i % 2 ? '#f0408a' : '#ffd23a']],
        w: 0.5,
        mid: '#e01f2d',
      });
    x.restore();
  }
  return c;
}
function diceSheet(set, n = 300) {
  const c = C(n * 6, n),
    x = c.getContext('2d');
  for (let v = 1; v < 7; v++) x.drawImage(face(set, v, n), (v - 1) * n, 0);
  return c;
}
function sized(c, w) {
  const o = C(w, Math.round((c.height * w) / c.width)),
    x = o.getContext('2d');
  x.imageSmoothingQuality = 'high';
  x.drawImage(c, 0, 0, o.width, o.height);
  return o;
}
