# iPhone file (.ipa)

With its **iphone** switch on, the [release workflow](https://github.com/fawadeqbal/game-night-app/actions/workflows/android-release.yml) also builds `game-night-<version>-<run>.ipa`. With a version, it joins the GitHub Release once a Mac at GitHub has built it, which can be long after the APK. When none comes free, choose `macos-26-intel` under **mac**: GitHub has those apart, and the file is the same.

The file has no Apple signature, because that needs a paid Apple Developer account. An iPhone doesn't open it from a tap: a tool on a computer signs it for one phone with an Apple ID.

## Put it on an iPhone (iOS 15 or later)

1. On a Windows PC or a Mac, install [Sideloadly](https://sideloadly.io). Windows also needs iTunes from Apple's website, not the Microsoft Store.
2. Connect the iPhone with a cable and tap **Trust**.
3. Open the .ipa in Sideloadly, enter an Apple ID and press **Start**.
4. On the iPhone: **Settings → General → VPN & Device Management**, tap the Apple ID, then **Trust**.
5. **Settings → Privacy & Security → Developer Mode**: turn it on and restart.

With a free Apple ID the app stops opening after 7 days. Repeat steps 2 and 3 with the same Apple ID, without deleting the app. A phone can hold three such apps.

With a paid account the app goes out through TestFlight instead (F9.7 in the plan), with no computer and no 7 days.

## Build it on your own Mac

Fill in `env/prod.json` (see `env/README.md`), then:

```sh
tool/iphone_file.sh ~/Desktop/game-night.ipa 1
```
