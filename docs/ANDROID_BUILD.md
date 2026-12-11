# Android APK build and signing

Little World uses Godot's Android export templates. The GitHub Actions workflow follows the same high-level release sequence used by KirinDL: prepare the toolchain, validate, prepare signing, build, verify and calculate checksums. A release build attaches the APK and checksum directly to the GitHub Release; a non-release test build uploads an Actions artifact instead.

## Version source

The single version source is `builtsrc/version.kt`.

```kotlin
object LittleWorldVersion {
    const val MAJOR = 0
    const val MINOR = 1
    const val PATCH = 0
    const val CHANNEL = "dev"
    const val BUILD = 19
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

### Prepared Little World release key

A dedicated release keystore has been generated for this app and verified locally. It uses PKCS#12, alias `littleworld-release`, RSA 3072 with SHA256withRSA, and is valid through **17 April 2054**. Certificate SHA-256 fingerprint:

`40:75:1D:1D:B8:84:38:00:4D:0A:51:CA:7C:36:4C:9C:2F:80:48:15:64:64:67:9B:FE:E9:75:4C:64:5E:E4:47`

The private keystore and its Base64 copy are intentionally not committed to Git. Keep an offline backup of the original `.keystore` file; every future APK update must use this exact same key. Do not regenerate or replace it after the first public APK is signed.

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
  - **Publish Release** — when enabled, the workflow attaches the signed APK and checksum to the GitHub Release and skips Actions artifact upload. When disabled, the build is retained as an Actions artifact for internal testing and no GitHub Release is created/updated.
  - **Release Channel** — choose **Stable** or **Pre-release**. The choice must match `builtsrc/version.kt`: Stable requires `CHANNEL = "stable"` and `BUILD = 0`; Pre-release requires `CHANNEL = "dev"`, `"beta"` or `"rc"`. A mismatch stops the run before keystore preparation and APK build.
  - **Run Title** — optional custom title shown in the GitHub Actions run list only.
- Commit one of the build trigger files to `main`:
  - `.github/triggers/prerelease.trigger` — use for `CHANNEL = "dev"`, `"beta"` or `"rc"` with a positive `BUILD`.
  - `.github/triggers/release.trigger` — use only for `CHANNEL = "stable"` and `BUILD = 0`.
  - `.github/triggers/android-build.trigger` — generic release trigger that follows the channel already declared in `builtsrc/version.kt`.
  - `.github/triggers/android-test.trigger` — artifact-only test trigger. It builds, signs and verifies the current version, uploads the APK to Actions artifacts, and deliberately skips GitHub Release publishing. Use this for the first APK/runtime test.
  
  Stable, Pre-release and generic release trigger commits automatically publish the matching GitHub Release after a successful build. The artifact-only test trigger sets publishing to false and includes a workflow guard that fails the job if a future edit accidentally enables release publishing. Do not change multiple trigger files in the same push. The selected release trigger must match the version source or the run stops before keystore preparation.

The workflow installs Godot 4.7.2 stable and matching Android export templates, configures the Android SDK, installs the pinned Ruby/Fastlane bundle, checks the already-committed synchronized version, validates the Godot project, exports a signed APK, verifies package/version/signature and creates SHA-256 checksums. It does not silently rewrite repository version files during a build.

## Automatic changelog

The separate [Little World Auto Changelog workflow](../.github/workflows/auto-changelog.yml) refreshes the recent commit history in the root [CHANGELOG.md](../CHANGELOG.md) after project changes are pushed to `main`. It groups recent commits by Malaysia date/time and records each commit's changed files. Changelog-only commits and build-trigger-only commits are ignored, and this workflow does not build or publish APKs.

The current export preset builds one APK containing **ARM64-v8a and ARMv7** support. Its package ID is `com.lanzkila.littleworld`. Keep this package ID and the release keystore stable after distributing a public APK; changing either can prevent in-place updates.

The Godot project enables `rendering/textures/vram_compression/import_etc2_astc` so Android imports ETC2/ASTC texture formats. Keep this enabled for Android export; changing it requires re-importing textures in a clean Godot project cache.

Successful release runs attach the APK and `SHA256SUMS.txt` directly to the versioned GitHub Release and do not create a duplicate Actions artifact. Actions artifacts are retained only for builds where publishing is disabled, including `android-test.trigger` runs. Explicit release triggers (`release.trigger`, `prerelease.trigger` or `android-build.trigger`) publish after all checks succeed; the artifact-only test trigger skips GitHub Release publishing. Versions with `CHANNEL = "dev"`, `"beta"` or `"rc"` are marked as pre-releases; `"stable"` becomes the latest release.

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

The Fastlane validation lane checks the version/release notes, runs the fixture tests for the OSM converter, downloads and clips the current Geofabrik extract with osmium-tool, creates the Sandakan city JSON and validates its geometry and ODbL attribution. Godot then imports the project, compiles the GDScript resources and runs the Sandakan city-world smoke test. The build lane exports the signed APK; the verification lane checks package ID and version, verifies the signature and prints its SHA-256 checksum. Google Play metadata drafts are in fastlane/metadata/android/; no Play Store upload or Play API credential is configured by this workflow.

## Build environment and limits

- Godot: 4.7.2 stable, with the matching Android export templates.
- JDK: 17.
- Android SDK: Platform 36, Build Tools 36.1.0, NDK 29.0.14206865 and CMake 3.22.1.
- Ruby: 3.4.13 (pinned in `.ruby-version` and available on the current Ubuntu 26.04 Actions runner).
- Fastlane: 2.242.0, pinned in `Gemfile`.

Version 0.1.0-dev.18 is the previous signed prerelease. Version 0.1.0-dev.19 begins the Sandakan city-world transition; its new OSM/scene validation and Android build must pass before a new APK is published. Physical-device installation and runtime testing remain mandatory.


## Sandakan map data (dev.19 onward)

The workflow installs osmium-tool and retrieves the Geofabrik Malaysia/Singapore/Brunei PBF extract. It clips the bounded Sandakan starter area, converts it to OSM XML and generates data/world/sandakan_city.json before Godot import. The generated JSON is build output and is intentionally Git-ignored; the Android export includes it because it exists in the project when Godot packages resources.

Local preparation on Ubuntu/Debian:

    sudo apt-get update
    sudo apt-get install --yes osmium-tool python3
    bash scripts/assets/fetch_sandakan_osm.sh

The output is an offline map-data snapshot. It does not provide live traffic, live satellite imagery, live road closures or automatic runtime map updates. OpenStreetMap-derived data remains subject to ODbL 1.0 and must retain the © OpenStreetMap contributors attribution.


## Sandakan map data (dev.19 onward)

The workflow installs osmium-tool and retrieves the Geofabrik Malaysia/Singapore/Brunei PBF extract. It clips the bounded Sandakan starter area, converts it to OSM XML and generates data/world/sandakan_city.json before Godot import. The generated JSON is build output and is intentionally Git-ignored; the Android export includes it because it exists in the project when Godot packages resources.

Local preparation on Ubuntu/Debian:

    sudo apt-get update
    sudo apt-get install --yes osmium-tool python3
    bash scripts/assets/fetch_sandakan_osm.sh

The output is an offline map-data snapshot. It does not provide live traffic, live satellite imagery, live road closures or automatic runtime map updates. OpenStreetMap-derived data remains subject to ODbL 1.0 and must retain the © OpenStreetMap contributors attribution.

Pull requests run the same validation/build sequence with release publishing disabled. The signed APK is uploaded as an Actions artifact for testing; merging a PR alone does not create a GitHub Release.


The Fastlane validation also exports a temporary WGS84 GeoJSON inspection file from the generated city data. This keeps the converter and the QGIS inspection path checked together without requiring QGIS to be installed on the Android CI runner.
