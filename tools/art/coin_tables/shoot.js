// Takes a picture of every page in a folder:
// node shoot.js <folder> <width> <height> <what the pictures' names begin with>
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

(async () => {
  const folder = path.resolve(process.argv[2]);
  const [width, height] = process.argv.slice(3, 5).map(Number);
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 3 });
  for (const file of fs.readdirSync(folder).filter((f) => f.endsWith('.html'))) {
    await page.goto(`file://${folder}/${file}`);
    await page.screenshot({ path: `${process.argv[5]}${file.slice(0, -5)}.png` });
  }
  await browser.close();
})();
