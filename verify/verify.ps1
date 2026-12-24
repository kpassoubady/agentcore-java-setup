$ErrorActionPreference = "Continue"
$failed = $false
$failures = New-Object System.Collections.Generic.List[string]

Write-Output "Course setup verification (PowerShell)"

function Add-Pass([string]$name) {
  Write-Output "PASS | $name"
}

function Add-Fail([string]$name, [string]$fix) {
  Write-Output "FAIL | $name | fix: $fix"
  $script:failed = $true
  $script:failures.Add($name)
}

try {
  $javaOutput = (& java -XshowSettings:properties -version 2>&1 | Out-String)
  if ($javaOutput -match "java.specification.version\s*=\s*21") {
    Add-Pass "JDK 21"
  } else {
    Add-Fail "JDK 21" "Install guide section 1"
  }
} catch {
  Add-Fail "JDK 21" "Install guide section 1"
}

try {
  $mavenOutput = (& mvn -version 2>&1 | Out-String)
  if ($mavenOutput -match "Apache Maven\s+(\d+)\.(\d+)\.(\d+)") {
    $major = [int]$Matches[1]
    $minor = [int]$Matches[2]
    $patch = [int]$Matches[3]
    if ($major -gt 3 -or ($major -eq 3 -and $minor -gt 9) -or ($major -eq 3 -and $minor -eq 9 -and $patch -ge 9)) {
      Add-Pass "Maven $($Matches[1]).$($Matches[2]).$($Matches[3]) (minimum 3.9.9)"
    } else {
      Add-Fail "Maven $($Matches[1]).$($Matches[2]).$($Matches[3]) (minimum 3.9.9)" "Install guide section 2"
    }
  } else {
    Add-Fail "Maven" "Install guide section 2"
  }
} catch {
  Add-Fail "Maven" "Install guide section 2"
}

if ((Get-Command code -ErrorAction SilentlyContinue) -or (Get-Command idea -ErrorAction SilentlyContinue)) {
  Add-Pass "IDE command available (VS Code or IntelliJ)"
} else {
  Add-Fail "IDE command available" "Install guide section 3"
}

if (Get-Command git -ErrorAction SilentlyContinue) {
  Add-Pass "Git"
} else {
  Add-Fail "Git" "Install guide section 4"
}

if (Get-Command aws -ErrorAction SilentlyContinue) {
  Add-Pass "AWS CLI v2"
  $identityOutput = (& aws sts get-caller-identity 2>&1 | Out-String)
  if ($LASTEXITCODE -eq 0) {
    Add-Pass "AWS sandbox identity"
  } else {
    Add-Fail "AWS sandbox identity" "Install guide section 5"
  }
} else {
  Add-Fail "AWS CLI v2" "Install guide section 5"
}

if (Get-Command docker -ErrorAction SilentlyContinue -or Get-Command podman -ErrorAction SilentlyContinue) {
  Add-Pass "Docker/Podman (optional local container check)"
} else {
  Write-Output "SKIP | Docker/Podman | not required for Lab 2.1 remote-build path"
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$smokeOutput = Join-Path $repoRoot ".maven-smoke.tmp"
Push-Location (Join-Path $repoRoot "quickstart-project")
$mavenOutput = (& mvn clean test 2>&1 | Out-String)
$mavenExit = $LASTEXITCODE
Set-Content -Path $smokeOutput -Value $mavenOutput
Pop-Location
if ($mavenExit -eq 0 -and $mavenOutput -match "BUILD SUCCESS" -and $mavenOutput -match "AGENTCORE_PIN_SMOKE_BUILD_READY") {
  Add-Pass "Maven dependency pin smoke build"
} else {
  Add-Fail "Maven dependency pin smoke build" "Install guide section 7"
}
Write-Output ($mavenOutput -split "`r?`n" | Select-Object -Last 25)
Remove-Item -Path $smokeOutput -ErrorAction SilentlyContinue

if (-not $failed) {
  Write-Output "SUMMARY: PASS | All required checks passed"
  exit 0
} else {
  Write-Output "SUMMARY: FAIL | Failed checks: $($failures -join ', ')"
  exit 1
}
