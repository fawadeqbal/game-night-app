#!/usr/bin/env python3
"""Builds the app for the browser, ready to put on a website.

    python3 tool/web_build.py [--env env/prod.json] [--skip-build]

The result is in apps/game/build/web. Each build gets a folder of its own
(`v/<build>/`), so browsers may keep its files for good and never mix two
builds. The engine has its own folder too, because it only changes with
Flutter. `vercel.json` beside them sets the headers.
"""

import argparse
import hashlib
import json
import pathlib
import re
import shutil
import subprocess

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "apps/game"
OUT = APP / "build/web"

# `web_fonts.dart` loads it: first thing when the language is Urdu, and once the
# app is open otherwise. Flutter would hold the app back for every font here.
LATER = "NotoNastaliqUrdu"


def build(env: str) -> None:
    subprocess.run(
        ["flutter", "build", "web", "--release", "--wasm", "--no-web-resources-cdn",
         f"--dart-define-from-file={(ROOT / env).resolve()}"],
        cwd=APP, check=True,
    )


def fingerprint(files: list[pathlib.Path]) -> str:
    digest = hashlib.sha256()
    for file in files:
        digest.update(str(file.relative_to(OUT)).encode())
        digest.update(file.read_bytes())
    return digest.hexdigest()[:12]


def arrange(env: str) -> None:
    # Only for people who read stack traces of the engine, and the service
    # worker of Flutter that ours takes the place of.
    for extra in [*OUT.glob("canvaskit/**/*.symbols"), OUT / "flutter.js.map",
                  OUT / "flutter_service_worker.js", OUT / "flutter_bootstrap.js", OUT / "flutter.js"]:
        extra.unlink(missing_ok=True)

    fonts = OUT / "assets/FontManifest.json"
    families = json.loads(fonts.read_text())
    first = [family for family in families if not family["family"].endswith(LATER)]
    assert len(first) == len(families) - 1, f"{LATER} is not in {fonts}"
    # Flutter gets a font of that name for itself where the app has none.
    body = next(family for family in first if family["family"].endswith("/Nunito"))
    fonts.write_text(json.dumps([*first, {"family": "Roboto", "fonts": body["fonts"][:1]}]))

    page = OUT / "index.html"
    engine_id = re.search(r'"engineRevision":"([0-9a-f]+)"', page.read_text())
    assert engine_id, "index.html has no engine revision"
    engine = f"engine/{engine_id[1][:12]}/"
    worker = OUT / "assets/carrom_worker.js"
    subprocess.run(["dart", "compile", "js", "-O2", "--no-source-maps", "-o", worker,
                    "lib/web_worker/carrom.dart"], cwd=APP, check=True)
    worker.with_name("carrom_worker.js.deps").unlink(missing_ok=True)
    ours = sorted(f for f in [*OUT.glob("main.dart.*"), *OUT.glob("assets/**/*")] if f.is_file())
    files = f"v/{fingerprint(ours)}/"
    (OUT / files).mkdir(parents=True)
    (OUT / "engine").mkdir()
    shutil.move(OUT / "canvaskit", OUT / engine)
    shutil.move(OUT / "assets", OUT / files / "assets")
    for main in OUT.glob("main.dart.*"):
        shutil.move(main, OUT / files / main.name)

    warm = [f"{files}assets/FontManifest.json", f"{files}assets/AssetManifest.bin.json"]
    warm += [f"{files}assets/{font['asset']}" for family in first for font in family["fonts"]
             if "gn_design_system" in font["asset"]]
    warm += [str(f.relative_to(OUT)) for f in sorted(OUT.glob("db/*"))]
    for name in warm:
        assert (OUT / name).is_file(), f"{name} is missing"
    # What the page downloads before the game starts: every picture and sound, and
    # what thinks for the computer in carrom.
    heavy = [f for f in sorted((OUT / files / "assets").rglob("*"))
             if f.suffix in {".webp", ".png", ".jpg", ".mp3", ".wav", ".ogg", ".m4a"} or f.name == worker.name]
    assert any("/looks/" in str(f) for f in heavy) and any("/sounds/" in str(f) for f in heavy)
    pack = OUT / files / "heavy.bin"
    pack.write_bytes(b"".join(f.read_bytes() for f in heavy))
    heavy = [[str(f.relative_to(OUT)), f.stat().st_size, hashlib.sha256(f.read_bytes()).hexdigest()[:12]]
             for f in heavy]
    # The next build's worker downloads only what isn't the same in it.
    prints = {str(f.relative_to(OUT / files)): hashlib.sha256(f.read_bytes()).hexdigest()[:12]
              for f in sorted((OUT / files).rglob("*")) if f.is_file() and f != pack}
    needed = [name.removeprefix(files) for name in [*warm, *(file for file, _, _ in heavy)] if name.startswith(files)]
    server = json.loads((ROOT / env).read_text())["SUPABASE_URL"]
    for target in [page, OUT / "sw.js"]:
        text = target.read_text()
        text = text.replace("__FILES__", files).replace("__ENGINE__", engine).replace("__SERVER__", server)
        text = text.replace("__WARM__", json.dumps(warm)).replace("__HEAVY__", json.dumps(heavy))
        text = text.replace("__PRINTS__", json.dumps(prints)).replace("__NEEDED__", json.dumps(needed))
        text = text.replace("__PACK__", str(pack.relative_to(OUT)))
        target.write_text(text)
    print(f"{OUT.relative_to(ROOT)}: build {files}")


if __name__ == "__main__":
    options = argparse.ArgumentParser(description=__doc__)
    options.add_argument("--env", default="env/prod.json")
    options.add_argument("--skip-build", action="store_true", help="arrange what `flutter build web` made")
    chosen = options.parse_args()
    if not chosen.skip_build:
        shutil.rmtree(OUT, ignore_errors=True)
        build(chosen.env)
    arrange(chosen.env)
