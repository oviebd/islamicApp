#!/bin/bash
# Runs the phone test. Tries again only when the emulator dropped the app before
# any test began; a test that fails is never tried again.
for try in 1 2 3; do
  adb shell wm dismiss-keyguard; sleep 15
  flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart -d emulator-5554 2>&1 | tee out/drive.txt
  grep -q "All tests passed" out/drive.txt && exit 0
  grep -q "Some tests failed\|end of failure" out/drive.txt && exit 1
done
exit 1
