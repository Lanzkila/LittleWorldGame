# Android APK build and signing

Little World uses Godot's Android export templates. The GitHub Actions workflow follows the same high-level release sequence used by KirinDL: prepare the toolchain, validate, prepare signing, build, verify, calculate checksums, upload the APK artifact and publish the versioned GitHub Release.

## Version source

The single version source is `builtsrc/version.kt`.

```kotlin
object LittleWorldVersion {
    const val MAJOR = 0
    const val MINOR = 1
    const val PATCH = 0
    const val CHANNEL = "dev"
    const val BUILD = 11
}
```

Supported channels are `dev`, `beta`, `rc` and `stable`. A non-stable channel uses a positive build number. A stable release uses `CHANNEL = "stable"` and `BUILD = 0`.

Before every APK build:

1. Create `release notes/<version>.md` with the exact heading `# Little World — <version>`.
2. Update `builtsrc/version.kt`.
3. Run `ruby scripts/build/version.rb --sync` to synchronize `project.godot`, `export_presets.cfg` and README.
4. Run `ruby scripts/build/version.rb --check`.
5. Commit the release notes, version source and synchronized files before triggering the workflow.

The Ruby script deliberately fails when the matching release notes do not exist. It does not auto-increment versions, so an APK build cannot silently move to a different version.

## GitHub signing secrets

Configure exactly these two repository Actions secrets under **Settings → Secrets and variables → Actions**:

| Secret | Value |
|---|---|
| `LITTLEWORLD_KEYSTORE_BASE64` | The release keystore file encoded as one Base64 string |
| `LITTLEWORLD_KEYSTORE_PASSWORD` | The keystore password |

There are no separate alias or key-password secrets. The workflow discovers the first `PrivateKeyEntry` alias from the keystore using `keytool`. Godot currently requires the key password and keystore password to be identical, so use a keystore where both passwords match.

Create the Base64 value locally. Do not commit the keystore or Base64 output into the repository.

**PowerShell (Windows):**

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes(".\littleworld-release.keystore"))
```

**Linux/macOS:**

```bash
base64 -w 0 littleworld-release.keystore
```

Paste the resulting single-line output into `LITTLEWORLD_KEYSTORE_BASE64`; put the matching password in `LITTLEWORLD_KEYSTORE_PASSWORD`.

The workflow temporarily decodes the keystore in the runner's temporary directory, passes its path, discovered alias and password to Godot through the documented Android export environment variables, and deletes the file at the end of the job. It never stores signing material in Git.

## Run an APK build

There are two ways to start the same workflow:

- Open **Actions → Little World Android Build → Run workflow**. The manual run form has three inputs:
  - **Publish Release** — when disabled, the workflow still builds, verifies and uploads the signed APK artifact to Actions, but skips creating/updating the GitHub Release.
  - **Release Channel** — choose **Stable** or **Pre-release**. The choice must match `builtsrc/version.kt`: Stable requires `CHANNEL = "stable"` and `BUILD = 0`; Pre-release requires `CHANNEL = "dev"`, `"beta"` or `"rc"`. A mismatch stops the run before keystore preparation and APK build.
  - **Run Title** — optional custom title shown in the GitHub Actions run list only.
- Change `.github/triggers/android-build.trigger` and push that commit to `main`. Push-triggered runs follow the Kotlin version channel and publish the matching GitHub Release automatically.

The workflow installs Godot 4.7.2 stable and matching Android export templates, configures the Android SDK, installs the pinned Ruby/Fastlane bundle, checks the already-committed synchronized version, validates the Godot project, exports a signed APK, verifies package/version/signature and creates SHA-256 checksums. It does not silently rewrite repository version files during a build.

The current export preset builds one APK containing **ARM64-v8a and ARMv7** support. Its package ID is `com.lanzkila.littleworld`. Keep this package ID and the release keystore stable after distributing a public APK; changing either can prevent in-place updates.

Successful runs upload a 30-day GitHub Actions artifact. When **Publish Release** is enabled (or the trigger is a push), the workflow also creates/updates the matching versioned GitHub Release. Versions with `CHANNEL = "dev"`, `"beta"` or `"rc"` are marked as pre-releases; `"stable"` becomes the latest release.

## Fastlane

Install and run the local lanes with Ruby and Bundler:

```bash
bundle install
bundle exec fastlane android validate
bundle exec fastlane android build
bundle exec fastlane android verify
# Or run all three in sequence:
bundle exec fastlane android release
```

The Fastlane lanes validate version/release notes, import the Godot project, build the signed APK, verify package ID and version, check the signature and print its SHA-256 checksum. Google Play metadata drafts are in `fastlane/metadata/android/`; no Play Store upload or Play API credential is configured by this workflow.

## Build environment and limits

- Godot: 4.7.2 stable, with the matching Android export templates.
- JDK: 17.
- Android SDK: Platform 36, Build Tools 36.1.0, NDK 29.0.14206865 and CMake 3.22.1.
- Ruby: 3.4.7.
- Fastlane: 2.242.0, pinned in `Gemfile`.

The repository contains the workflow configuration, but a successful Actions run, APK signature check and physical-device test must still be completed before treating Android release preparation as validated.
