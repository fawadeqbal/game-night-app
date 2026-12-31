import puppeteer from 'puppeteer-core';
const [,, base, out] = process.argv;
const b = await puppeteer.launch({executablePath:'/usr/bin/google-chrome', headless:true,
  args:['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const W=412,H=880, nap=ms=>new Promise(r=>setTimeout(r,ms));
const p = await b.newPage();
p.on('pageerror',e=>console.log('pageerror',String(e).slice(0,300)));
let n=0; const shot=async s=>{ await p.screenshot({path:`${out}/${n++}-${s}.jpg`,type:'jpeg',quality:85}); console.log(s); };
const drag=async(x,y,to,name)=>{ await p.mouse.move(x,y); await p.mouse.down(); for(let i=1;i<=10;i++){ await p.mouse.move(x,y+(to-y)*i/10); await nap(40);} await nap(500); if(name) await shot(name); await p.mouse.up(); };
await p.setViewport({width:W,height:H,deviceScaleFactor:1.5});
await p.goto(`${base}/#/offline/carrom`);
await nap(20000); await shot('setup');
await p.mouse.click(W/2,H-45); await nap(9000); await shot('start');
await drag(16,480,560); await nap(500); await shot('wheel');
await p.setViewport({width:873,height:393,deviceScaleFactor:1.5}); await nap(2500); await shot('sideways');
await p.setViewport({width:W,height:H,deviceScaleFactor:1.5}); await nap(2500);
await drag(W-16,420,570,'pulled'); await nap(1200); await shot('shot'); await nap(9000); await shot('after');
await b.close();
