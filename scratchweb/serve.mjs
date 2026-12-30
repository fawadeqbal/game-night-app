import http from 'http'; import fs from 'fs'; import path from 'path';
const [,, root, port] = process.argv;
const T={'.html':'text/html','.js':'text/javascript','.mjs':'text/javascript','.wasm':'application/wasm','.json':'application/json'};
http.createServer((q,r)=>{ let f=path.join(root,decodeURIComponent(new URL(q.url,'http://x').pathname)); if(f.endsWith('/'))f+='index.html';
 const h={'Cross-Origin-Opener-Policy':'same-origin','Cross-Origin-Embedder-Policy':'require-corp'};
 fs.readFile(f,(e,d)=>{ if(e){r.writeHead(404,h);r.end();return;} r.writeHead(200,{...h,'Content-Type':T[path.extname(f)]||'application/octet-stream'}); r.end(d); });
}).listen(+port);
