# Release: signed Android APK

The `Release APK and iPhone file` workflow builds a release APK signed with the app's own key, and an unsigned iPhone file (see [iphone-file.md](iphone-file.md)).

## Get an APK

- **As a release:** [Actions → Release APK and iPhone file](https://github.com/fawadeqbal/game-night-app/actions/workflows/android-release.yml) → **Run workflow**, with the next version, such as `1.0.1`. About 10 minutes later the workflow has built and signed the APK, tagged the commit and published a GitHub Release with the APK on it, which is a direct download on a phone. The same from a terminal:

  ```sh
  gh workflow run android-release.yml -f version=1.0.1 -f notes="What is new"
  ```

- **Only to try:** run it without a version. When it finishes, open the run and download `game-night-apk` under Artifacts (a zip with the APK inside).

Nothing is published when the build or the signature check fails, or when the version is already out. Without notes, the release lists the merged pull requests. Pushing a tag such as `v1.0.1` does the same as running with that version.

The version name comes from the version or tag, or from `apps/game/pubspec.yaml` without one. The version code is the workflow's run number, so a newer APK installs over an older one.

This repository is public, so anyone can download a release, and anyone signed in to GitHub can download an artifact.

## Secrets (one time)

Add these under [Settings → Secrets and variables → Actions](https://github.com/fawadeqbal/game-night-app/settings/secrets/actions):

| Secret | What |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | The keystore file, base64 encoded. |
| `ANDROID_KEYSTORE_PASSWORD` | The keystore password (the key uses the same one). |
| `PROD_ENV_JSON` | Optional for now: the contents of a filled-in `env/prod.json` (see `env/README.md`). Without it the APK builds, but with placeholder backend settings. |

To make a new keystore (the alias must be `game-night`):

```sh
keytool -genkeypair -keystore release.p12 -storetype PKCS12 -alias game-night \
  -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Game Night"
base64 -w0 release.p12   # macOS: base64 -i release.p12
```

**Keep a backup of the keystore and its password outside GitHub.** Secrets cannot be read back, and Android refuses to update an installed app with an APK signed by a different key.

## Sign on your own machine

Create `apps/game/android/key.properties` (git-ignored). Without it, release builds are signed with the debug key.

```properties
storeFile=/absolute/path/to/release.p12
storePassword=<password>
keyAlias=game-night
keyPassword=<password>
```
