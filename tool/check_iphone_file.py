#!/usr/bin/env python3
"""check_iphone_file.py <file.ipa> <build number> [version]

Stops a release whose iPhone file could not be installed: the app in its place,
its name and version, a release build for iPhones and no build settings inside.
"""

import plistlib
import struct
import sys
import zipfile

APP = "Payload/Runner.app/"
# The start of a 64-bit program, and the number for arm64 behind it.
PROGRAM = 0xFEEDFACF
ARM64 = 0x0100000C


def main(path, number, version=None):
    with zipfile.ZipFile(path) as ipa:
        names = set(ipa.namelist())
        info = plistlib.loads(ipa.read(APP + "Info.plist"))
        expect("bundle id", info["CFBundleIdentifier"], "dev.fawadiqbal.gameNight")
        expect("build number", info["CFBundleVersion"], number)
        if version:
            expect("version", info["CFBundleShortVersionString"], version)
        # A debug build has no Dart program, and only opens from a computer.
        for program in ("Runner", "Frameworks/App.framework/App"):
            with ipa.open(APP + program) as file:
                expect(program, struct.unpack("<II", file.read(8)), (PROGRAM, ARM64))
        if APP + "Frameworks/App.framework/flutter_assets/kernel_blob.bin" in names:
            sys.exit("This is a debug build.")
        settings = [n for n in names if n.endswith(("prod.json", ".env", ".p12"))]
        if settings:
            sys.exit(f"Build settings inside: {settings}")
    print(f"{path}: good, {info['CFBundleShortVersionString']} ({number})")


def expect(what, found, wanted):
    if found != wanted:
        sys.exit(f"{what} is {found}, not {wanted}.")


if __name__ == "__main__":
    main(*(argument for argument in sys.argv[1:] if argument))
