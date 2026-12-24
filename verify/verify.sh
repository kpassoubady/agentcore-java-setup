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
skip() { printf 'SKIP | %s | %s\n' "$1" "$2"; }

printf 'Course setup verification (bash)\n'

java_major=""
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

if command -v javac >/dev/null 2>&1; then
  javac_major="$(javac -version 2>&1 | awk '{print $2}' | cut -d. -f1)"
  if [ "$javac_major" = "21" ]; then
    pass "javac 21"
  else
    fail "javac 21 (found ${javac_major:-unknown})" "Install guide section 1"
  fi
else
  fail "javac" "Install guide section 1"
fi

if [ -n "${JAVA_HOME:-}" ] && [ -x "$JAVA_HOME/bin/java" ] && [ -x "$JAVA_HOME/bin/javac" ]; then
  java_home_major="$("$JAVA_HOME/bin/java" -XshowSettings:properties -version 2>&1 | awk -F'= ' '/java.specification.version/{print $2}' | head -n 1)"
  if [ "$java_home_major" = "21" ]; then
    pass "JAVA_HOME points to JDK 21"
  else
    fail "JAVA_HOME JDK (found ${java_home_major:-unknown})" "Set JAVA_HOME to the JDK 21 installation"
  fi
else
  fail "JAVA_HOME" "Set JAVA_HOME to the JDK 21 installation"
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
  skip "IDE command available" "No code/idea CLI found; open the setup project manually in VS Code or IntelliJ"
fi

if git --version >/dev/null 2>&1; then
  pass "Git"
  git_line_endings="$(git config --global --get core.autocrlf 2>/dev/null || true)"
  if [ "$git_line_endings" = "input" ] || [ "$git_line_endings" = "true" ]; then
    pass "Git line endings (core.autocrlf=$git_line_endings)"
  else
    fail "Git line endings" "Install guide section 4"
  fi
else
  fail "Git" "Install guide section 4"
fi

if aws --version >/dev/null 2>&1; then
  aws_version="$(aws --version 2>&1)"
  if printf '%s' "$aws_version" | grep -Eq 'aws-cli/2([.]|$)'; then
    pass "AWS CLI v2"
  else
    fail "AWS CLI v2" "Install guide section 5"
  fi
else
  fail "AWS CLI v2" "Install guide section 5"
fi

if [ -n "${AWS_REGION:-${AWS_DEFAULT_REGION:-}}" ] && [ -n "${AWS_PROFILE:-}" ]; then
  pass "AWS day-of-class region and profile"
elif [ -n "${AWS_REGION:-${AWS_DEFAULT_REGION:-}}" ]; then
  pass "AWS day-of-class region"
  skip "AWS named profile" "Set AWS_PROFILE if the supplied course process uses a named profile"
elif [ -n "${AWS_PROFILE:-}" ]; then
  pass "AWS day-of-class profile"
  skip "AWS region" "Set AWS_REGION or AWS_DEFAULT_REGION to the region supplied for class"
else
  skip "AWS region/profile" "Credentials and region are provided before class"
fi

if aws sts get-caller-identity >"$repo_root/.aws-identity-check.tmp" 2>&1; then
  pass "AWS identity"
  skip "AWS sandbox identity" "Identity check validates the caller, not which sandbox account was supplied"
else
  skip "AWS sandbox identity" "Credential-dependent day-of-class check"
fi
rm -f "$repo_root/.aws-identity-check.tmp"

if command -v docker >/dev/null 2>&1 || command -v podman >/dev/null 2>&1; then
  pass "Docker/Podman (optional local container check)"
else
  skip "Docker/Podman" "not required for Lab 2.1 remote-build path"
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
