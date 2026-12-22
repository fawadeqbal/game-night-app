// Draws the pictures of the premium looks into packages/design_system/assets/looks.
//
//   node tools/art/premium_looks/render.js
//
// They are pictures and not painted in Dart, because stone, inlaid flowers and
// painted borders are hundreds of shapes each: too much for a phone to work
// through while a die rolls.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const out = path.join(__dirname, '../../../packages/design_system/assets/looks');

// What each look has, and how good the picture has to be.
const pictures = (set) => ({
  dice: [`diceSheet('${set}')`, 0.86],
  frame: [`sized(frame('${set}'), 330)`, 0.88],
  striker: [`sized(striker('${set}'), 240)`, 0.88],
  carrom: [`carrom('${set}')`, 0.78],
  corner: [`tableCorner('${set}')`, 0.92],
  edge: [`tableEdge('${set}')`, 0.92],
  shine: [`shine('${set}')`, 0.6],
  ...(set !== 'truck' && { cloth: [`tableCloth('${set}')`, 0.8] }),
  ...(set !== 'mughal' && { middle: [`tableMiddle('${set}')`, 0.5] }),
  ...(set !== 'onyx' && { motif: [`tableMotif('${set}')`, 0.88] }),
});

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  page.on('pageerror', (e) => {
    throw e;
  });
  await page.addScriptTag({ path: path.join(__dirname, 'art.js') });
  fs.mkdirSync(out, { recursive: true });
  for (const set of ['onyx', 'mughal', 'truck']) {
    for (const [name, [draw, quality]] of Object.entries(pictures(set))) {
      const url = await page.evaluate(`${draw}.toDataURL('image/webp', ${quality})`);
      fs.writeFileSync(path.join(out, `${set}_${name}.webp`), Buffer.from(url.split(',')[1], 'base64'));
    }
  }
  await browser.close();
})();
