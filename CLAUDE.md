## Commands

- run: `flutter run`
- test: `flutter test --reporter=failures-only`
- test-changed: `scripts/test_changed.sh`
- lint: `flutter analyze --fatal-infos`
- coverage: `flutter test --coverage --reporter=failures-only`
- coverage-gaps: `coverage-gaps coverage/lcov.info`
- deploy: `git -C ~/src/epopeja_karta pull --ff-only && ANDROID_HOME="${ANDROID_HOME:-$HOME/sdk/foss-android-sdk}" bash ~/.claude/scripts/phone_deploy.sh ~/src/epopeja_karta --release` (release build + `adb install -r` onto the Pixel, never uninstalls; non-zero unless the device, whitelist, signing, install and launch checks pass; needs the gitignored `android/key.properties` in ~/src/epopeja_karta)
