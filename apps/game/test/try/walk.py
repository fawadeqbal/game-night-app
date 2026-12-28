"""Walks through the trial as a phone does, and notes what didn't load."""
import functools, http.server, json, pathlib, sys, threading, urllib.request
from playwright.sync_api import sync_playwright

root, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
CSP = ("default-src 'none'; script-src 'self' 'unsafe-inline' 'unsafe-eval' blob:; style-src 'self' 'unsafe-inline'; "
       "connect-src 'self' data: blob:; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' data: blob:; worker-src 'self' blob:")

class Server(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Content-Security-Policy", CSP)
        super().end_headers()
    def log_message(self, *a): pass

server = http.server.ThreadingHTTPServer(("127.0.0.1", 8123), functools.partial(Server, directory=str(root)))
threading.Thread(target=server.serve_forever, daemon=True).start()
log = []
with sync_playwright() as p:
    browser = p.chromium.launch(channel="chrome", args=["--use-gl=swiftshader", "--enable-unsafe-swiftshader"])
    page = browser.new_context(viewport={"width": 390, "height": 760}, device_scale_factor=2, has_touch=True, is_mobile=True).new_page()
    page.on("console", lambda m: log.append(f"console {m.type}: {m.text[:300]}"))
    page.on("pageerror", lambda e: log.append(f"error: {str(e)[:600]}"))
    missing = set()
    page.on("response", lambda r: r.status >= 400 and missing.add(r.url.split("8123/")[-1]))
    page.goto("http://127.0.0.1:8123/index.html")
    page.wait_for_function("!document.getElementById('next').disabled", timeout=60000)
    n = 0
    def shot(name, wait=2500):
        global n
        page.wait_for_timeout(wait); n += 1
        page.screenshot(path=str(out / f"{n:02}_{name}.png"))
    top = page.evaluate("document.querySelector('main').getBoundingClientRect().top")
    tap = lambda x, y: page.touchscreen.tap(x, y)
    W, H = 390, 760
    shot("home", 4000)
    tap(335, top + 190); shot("page")
    page.mouse.move(195, 500); page.mouse.wheel(0, 700); shot("board")
    page.mouse.wheel(0, 1500); shot("end")
    tap(195, H - 40); shot("play", 3500)
    # Monday's shot, as a finger plays it: place, aim, pull and let go.
    board = lambda x, y: (9 + (x + 58) / 3, top + 196 + (y + 58) / 3)
    tap(*board(680, 860)); page.wait_for_timeout(400)
    tap(*board(753.8, 569.2)); page.wait_for_timeout(400); shot("aimed", 300)
    page.mouse.move(371, top + 270); page.mouse.down()
    for step in range(1, 9): page.mouse.move(371, top + 270 + 21 * step); page.wait_for_timeout(40)
    page.mouse.up(); shot("shot", 2500); shot("solved", 4500)
    tap(195, H - 40); shot("ranked", 3000)
    tap(290, 547); shot("whatsapp", 1500)
    if page.is_visible("#close"): page.click("#close")
    page.click("#next"); shot("tuesday", 3500)
    page.click("#friend"); shot("friend", 3500)
    browser.close()
(out / "missing.json").write_text(json.dumps(sorted(missing), indent=1))
(out / "log.txt").write_text("\n".join(log))
get = 0
for path in missing:
    if path.startswith("fallback/"):
        to = root / path; to.parent.mkdir(parents=True, exist_ok=True)
        to.write_bytes(urllib.request.urlopen("https://fonts.gstatic.com/s/" + path[9:]).read()); get += 1
print(len(missing), "missing,", get, "fonts brought")
