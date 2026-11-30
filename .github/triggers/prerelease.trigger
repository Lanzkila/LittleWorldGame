Little World Pre-release Android build trigger.

Update this file only when the committed builtsrc/version.kt has CHANNEL = "dev", "beta" or "rc" and BUILD is greater than zero.

This commit asks GitHub Actions to validate the dev18 rigged character and animal art pass in Godot 4.7.2: verify all eight pinned Gobkit CC0 GLB SHA-256 hashes; import FarmOwner, FarmHand, Corgi, Doe, Fox, Hare, Chick and Squirrel; confirm idle/walk animation clips; compile every gameplay/UI GDScript; and check main-island MultiMesh batching and terrain collision. Then export, sign and verify the Android APK and publish it with SHA256SUMS.txt directly on the matching GitHub Pre-release.
When publishing a GitHub Release, the workflow must not upload an Actions artifact. Actions artifacts are reserved for internal test builds.
Do not edit this trigger just to test the workflow; use Actions → Little World Android Build → Run workflow for manual builds.
