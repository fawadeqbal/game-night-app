// Draws the grain of the carrom board as the web app has it (two SVG noise
// filters in js/games/carrom.js), because Flutter has no such filter.
//
//   node tools/art/carrom_grain.js > /tmp/grain.png
//   (then as webp: packages/game_render/assets/carrom_grain.webp)
//
// The colours of the board itself are painted in Dart, so they stay sharp.
const { chromium } = require('playwright');

const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1116" height="1116" viewBox="-58 -58 1116 1116">
  <defs>
    <filter id="grain" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".003 .06" numOctaves="4" seed="7"/><feColorMatrix values="0 0 0 0 .45  0 0 0 0 .27  0 0 0 0 .1  0 0 0 1.2 -.5"/><feComposite in2="SourceGraphic" operator="in"/></filter>
    <filter id="frame" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".09 .004" numOctaves="3" seed="3"/><feColorMatrix values="0 0 0 0 .1  0 0 0 0 .03  0 0 0 0 0  0 0 0 1.3 -.55"/><feComposite in2="SourceGraphic" operator="in"/></filter>
    <mask id="edge"><rect x="-58" y="-58" width="1116" height="1116" rx="38" fill="#fff"/><rect x="-8" y="-8" width="1016" height="1016" rx="4" fill="#000"/></mask>
  </defs>
  <g mask="url(#edge)"><rect x="-58" y="-58" width="1116" height="1116" fill="#000" filter="url(#frame)" opacity=".8"/></g>
  <rect width="1000" height="1000" fill="#000" filter="url(#grain)" opacity=".9"/>
</svg>`;

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1116, height: 1116 } });
  await page.setContent(`<style>body{margin:0;background:transparent}</style>${svg}`);
  process.stdout.write(await page.screenshot({ omitBackground: true }));
  await browser.close();
})();
