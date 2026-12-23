// The three boards, fanned out like cards, with nothing behind them.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const work = process.argv[2];
const picture = (name, type = 'png') =>
  `data:image/${type === 'svg' ? 'svg+xml' : type};base64,` +
  fs.readFileSync(path.join(work, `${name}.${type}`)).toString('base64');

// Shares of the picture's width: how wide, and where the middle is.
const boards = [
  { url: picture('snakes'), size: 0.4, x: 0.262, y: 0.31, turn: -13 },
  { url: picture('carrom'), size: 0.4, x: 0.738, y: 0.31, turn: 13 },
  { url: picture('ludo', 'svg'), size: 0.47, x: 0.5, y: 0.268, turn: -3 },
];

(async () => {
  const [width, height] = [1500, 870];
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width, height } });
  await page.setContent(
    `<style>body{margin:0}img{position:absolute;border-radius:16px;filter:drop-shadow(0 26px 26px rgba(0,0,0,.5))}</style>` +
      boards
        .map(({ url, size, x, y, turn }) => {
          const side = size * width;
          return `<img src="${url}" style="width:${side}px;height:${side}px;left:${x * width - side / 2}px;top:${y * width - side / 2}px;transform:rotate(${turn}deg)">`;
        })
        .join(''),
  );
  await page.evaluate(() => Promise.all([...document.images].map((i) => i.decode())));
  await page.screenshot({ path: path.join(work, 'boards.png'), omitBackground: true });
  await browser.close();
})();
