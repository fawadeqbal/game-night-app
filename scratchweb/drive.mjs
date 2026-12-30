import puppeteer from 'puppeteer-core';
const [,, base, out] = process.argv;
const b = await puppeteer.launch({executablePath:'/usr/bin/google-chrome', headless:true,
  args:['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const W=412,H=880, nap=ms=>new Promise(r=>setTimeout(r,ms));
const games = (process.env.GAMES||'ludo snakes double_six kat carrom').split(' ');
await Promise.all(games.map(async g=>{
  const c = await b.createBrowserContext(); const p = await c.newPage();
  p.on('console',m=>{ if(['error','warn'].includes(m.type())) console.log(g,m.type(),m.text().slice(0,300)); });
  p.on('pageerror',e=>console.log(g,'pageerror',String(e).slice(0,300)));
  await p.setViewport({width:W,height:H,deviceScaleFactor:1.5});
  let n=0; const shot=async s=>{ await p.bringToFront(); await p.screenshot({path:`${out}/${g}-${n++}-${s}.jpg`,type:'jpeg',quality:80}); };
  await p.goto(`${base}/#/${g==='probe'?'':'offline/'+g}`); 
  if(g==='probe'){ await nap(8000); await shot('probe'); return; }
  await nap(25000); await shot('setup');
  await p.mouse.click(W/2,H-45); await nap(6000); await shot('start');
  if(g==='carrom'){ await nap(6000); await shot('later'); return; }
  for(let i=0;i<4;i++){ await p.mouse.click(W/2,H-52); await nap(700); await shot('rolling'); await nap(5000); await shot('after'); }
}));
await b.close();
