// Draws what lies flat on the premium Ludo boards: the frames and the yards.
// render.py wraps them round the board.
//
//   node tools/art/ludo/textures.js
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const out = path.join(__dirname, 'build');
const jobs = {
  onyx_frame: "frame('onyx')",
  mughal_frame: "frame('mughal')",
  truck_frame: "frame('truck')",
};
for (const look of ['mughal', 'truck']) {
  for (let corner = 0; corner < 4; corner++) {
    jobs[`${look}_yard${corner}`] = `yard('${look}', ${corner})`;
  }
}

(async () => {
  fs.mkdirSync(out, { recursive: true });
  const browser = await chromium.launch();
  const page = await browser.newPage();
  page.on('pageerror', (error) => {
    throw error;
  });
  await page.goto(`file://${path.join(__dirname, 'textures.html')}`);
  for (const [name, job] of Object.entries(jobs)) {
    const url = await page.evaluate(`${job}.toDataURL()`);
    fs.writeFileSync(
      path.join(out, `${name}.png`),
      Buffer.from(url.split(',')[1], 'base64'),
    );
  }
  await browser.close();
})();
