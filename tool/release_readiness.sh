#!/usr/bin/env bash
set -u

root="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

check() {
  label="$1"
  if "${@:2}"; then
    printf 'PASS  %s\n' "$label"
  else
    printf 'BLOCK %s\n' "$label"
    failures=$((failures + 1))
  fi
}

cd "$root"
check 'Flutter manifest exists' test -f pubspec.yaml
check 'Android project exists' test -d android
check 'Gradle application configuration exists' test -f android/app/build.gradle
check 'Release signing is configured outside source control' test -f android/key.properties
check 'Backend project exists' test -f backend/composer.json
check 'Production workflow exists' test -d .github/workflows
check 'No obvious private key is tracked' test "-z $(find . -path './.git' -prune -o -type f \( -name '*.jks' -o -name '*.keystore' -o -name '*service-account*.json' \) -print -quit)"

if [ "$failures" -eq 0 ]; then
  printf 'Release readiness: PASS (run platform builds and external Play checks separately)\n'
else
  printf 'Release readiness: BLOCKED (%s gate(s)); no artifact or publication was attempted.\n' "$failures"
  exit 2
fi
