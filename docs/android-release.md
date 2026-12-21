# Signed Android APK

The `Android release APK` workflow builds a release APK signed with the app's own key.

## Get an APK

- **Any time:** [Actions → Android release APK](https://github.com/fawadeqbal/game-night-app/actions/workflows/android-release.yml) → **Run workflow**. When it finishes, open the run and download `game-night-apk` under Artifacts (a zip with the APK inside).
- **As a release:** push a version tag. The APK is attached to a GitHub Release, which is a direct download on a phone.

  ```sh
  git tag v0.1.0 && git push origin v0.1.0
  ```

The version name comes from the tag, or from `apps/game/pubspec.yaml` on a manual run. The version code is the workflow's run number, so a newer APK installs over an older one.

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
