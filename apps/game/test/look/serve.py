import http.server, os, sys
os.chdir(sys.argv[1])
LOG = sys.argv[2] if len(sys.argv) > 2 else '/tmp/drive.log'
class H(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, '.wasm': 'application/wasm', '.js': 'text/javascript', '.mjs': 'text/javascript'}
    def do_POST(self):
        said = self.rfile.read(int(self.headers.get('content-length', 0)))
        with open(LOG, 'ab') as f: f.write(said + b'\n')
        self.send_response(204); self.end_headers()
    def send_head(self):
        if not os.path.exists(self.translate_path(self.path)): self.path = '/index.html'
        return super().send_head()
    def end_headers(self):
        self.send_header('Cross-Origin-Opener-Policy', 'same-origin'); self.send_header('Cross-Origin-Embedder-Policy', 'require-corp'); super().end_headers()
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('', 8123), H).serve_forever()
