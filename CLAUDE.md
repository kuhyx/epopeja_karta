## Commands

- run: `flutter run`
- test: `flutter test --reporter=failures-only`
- nightly: `scripts/nightly.sh`
- test-changed: `scripts/test_changed.sh`
- lint: n/a: dropped (kuhy, 2026-11-27)
- coverage: `flutter test --coverage --reporter=failures-only`
- coverage-gaps: `coverage-gaps coverage/lcov.info`
- deploy: `git -C ~/src/epopeja_karta pull --ff-only && GRADLE_OPTS='-Dorg.gradle.jvmargs="-Xmx1536m -XX:MaxMetaspaceSize=512m -XX:ReservedCodeCacheSize=128m" -Dorg.gradle.parallel=false -Dorg.gradle.workers.max=1' PHONE_LEASE_OWNER="${PHONE_LEASE_OWNER:-deploy:epopeja_karta}" ANDROID_HOME="${ANDROID_HOME:-$HOME/sdk/foss-android-sdk}" bash ~/.claude/scripts/phone_deploy.sh ~/src/epopeja_karta --release` (release build + `adb install -r` onto the Pixel, never uninstalls; non-zero unless the device, whitelist, signing, install and launch checks pass; needs the gitignored `android/key.properties` in ~/src/epopeja_karta; one lease owner for the run, else phone_vd sees the deploy's own lease as foreign when no claude process is the parent; GRADLE_OPTS because ~/.gradle/gradle.properties (-Xmx5120m, parallel) overrides android/gradle.properties and OOM'd the release build in the runner's 4 GiB deploy slice, 2026-11-21)
