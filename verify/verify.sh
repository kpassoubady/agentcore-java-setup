#!/usr/bin/env bash

set -u

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
failed=0
failures=""

pass() { printf 'PASS | %s\n' "$1"; }
fail() {
  printf 'FAIL | %s | fix: %s\n' "$1" "$2"
  failed=1
  failures="${failures}${failures:+, }$1"
}

printf 'Course setup verification (bash)\n'

if java -version >/dev/null 2>&1; then
  java_major="$(java -XshowSettings:properties -version 2>&1 | awk -F'= ' '/java.specification.version/{print $2}' | head -n 1)"
  if [ "$java_major" = "21" ]; then
    pass "JDK 21"
  else
    fail "JDK 21 (found ${java_major:-unknown})" "Install guide section 1"
  fi
else
  fail "JDK 21" "Install guide section 1"
fi

if mvn -version >/dev/null 2>&1; then
  mvn_version="$(mvn -version | awk '/^Apache Maven/{print $3}' | head -n 1)"
  mvn_ok="$(awk -v v="${mvn_version:-0}" 'BEGIN {split(v,a,"."); if (a[1]>3 || (a[1]==3 && a[2]>9) || (a[1]==3 && a[2]==9 && a[3]>=9)) print "yes"; else print "no"}')"
  if [ "$mvn_ok" = "yes" ]; then
    pass "Maven $mvn_version (minimum 3.9.9)"
  else
    fail "Maven $mvn_version (minimum 3.9.9)" "Install guide section 2"
  fi
else
  fail "Maven" "Install guide section 2"
fi

if command -v code >/dev/null 2>&1 || command -v idea >/dev/null 2>&1; then
  pass "IDE command available (VS Code or IntelliJ)"
else
  fail "IDE command available" "Install guide section 3"
fi

if git --version >/dev/null 2>&1; then
  pass "Git"
else
  fail "Git" "Install guide section 4"
fi

if aws --version >/dev/null 2>&1; then
  pass "AWS CLI v2"
  if aws sts get-caller-identity >"$repo_root/.aws-identity-check.tmp" 2>&1; then
    pass "AWS sandbox identity"
  else
    fail "AWS sandbox identity" "Install guide section 5"
  fi
  rm -f "$repo_root/.aws-identity-check.tmp"
else
  fail "AWS CLI v2" "Install guide section 5"
fi

if command -v docker >/dev/null 2>&1 || command -v podman >/dev/null 2>&1; then
  pass "Docker/Podman (optional local container check)"
else
  printf 'SKIP | Docker/Podman | not required for Lab 2.1 remote-build path\n'
fi

if (cd "$repo_root/quickstart-project" && mvn clean test) >"$repo_root/.maven-smoke.tmp" 2>&1; then
  if grep -q 'BUILD SUCCESS' "$repo_root/.maven-smoke.tmp" && grep -q 'AGENTCORE_PIN_SMOKE_BUILD_READY' "$repo_root/.maven-smoke.tmp"; then
    pass "Maven dependency pin smoke build"
  else
    fail "Maven dependency pin smoke build" "Install guide section 7"
  fi
else
  fail "Maven dependency pin smoke build" "Install guide section 7"
fi
tail -n 25 "$repo_root/.maven-smoke.tmp"
rm -f "$repo_root/.maven-smoke.tmp"

if [ "$failed" -eq 0 ]; then
  printf 'SUMMARY: PASS | All required checks passed\n'
  exit 0
else
  printf 'SUMMARY: FAIL | Failed checks: %s\n' "$failures"
  exit 1
fi
