import puppeteer from 'puppeteer-core';
const out=process.argv[2], base='http://localhost:8099';
const b = await puppeteer.launch({executablePath:'/usr/bin/google-chrome', headless:true, protocolTimeout:120000, args:['--no-sandbox','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const nap=ms=>new Promise(r=>setTimeout(r,ms));
const jobs=[['snakes',393,800,9],['double',393,800,9],['ludo',393,800,9],['kat',393,800,9],['carrom',393,800,9],['four',393,800,9],['double',320,568,4],['snakes',360,640,4],['ludo',320,568,9],['kat',360,640,9],['carrom',320,568,4],['carrom',873,393,9]];
const [k,n]=process.env.SHARE.split('/').map(Number);
for (const [g,w,h,t] of jobs.filter((_,i)=>i%n==k)) {
  const c=await b.createBrowserContext(); const p=await c.newPage();
  p.on('pageerror',e=>console.log(g,String(e).slice(0,400))); p.on('console',m=>{if(m.type()=='error')console.log(g,m.text().slice(0,300))});
  await p.setViewport({width:w,height:h,deviceScaleFactor:1.5});
  await p.emulateMediaFeatures([{name:'prefers-reduced-motion',value:'reduce'}]);
  await p.goto(`${base}/?g=${g}&t=${t}`); await nap(16000); await p.bringToFront(); await nap(1500);
  await p.screenshot({path:`${out}/${g}-${w}x${h}-${t}.png`}); await c.close();
}
await b.close();
