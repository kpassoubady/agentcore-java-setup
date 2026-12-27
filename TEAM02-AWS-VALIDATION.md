# Team02 AWS Sandbox Validation Guide

This guide is for the **single client representative** validating live AWS access from a corporate laptop and network before the course begins. All other participants only need to complete [Welcome-and-Setup-Guide-AgentCore-Java.md](Welcome-and-Setup-Guide-AgentCore-Java.md) locally.

- **Audience:** Senior engineer using a client laptop and network
- **Estimated time:** 30–45 minutes
- **Target sandbox:** `Team02` (`LabAgent-Java-Team02`)
- **Target region:** `us-east-1`

> **Security notice:** Never paste AWS access keys, secret keys, session tokens, account IDs, or the contents of `team-02.env` into chat, email, tickets, or git commits.

## 1. Prerequisites

Complete these checks before starting AWS validation:

1. Finish all required steps in [Welcome-and-Setup-Guide-AgentCore-Java.md](Welcome-and-Setup-Guide-AgentCore-Java.md).
2. Confirm AWS CLI v2 is installed:

   ```bash
   aws --version
   ```

   Expected output starts with `aws-cli/2.`.
3. Confirm the local workstation verifier passes with `SUMMARY: PASS` (`./verify/verify.sh` on macOS/Linux, or `powershell -ExecutionPolicy Bypass -File .\verify\verify.ps1` on Windows).
4. Confirm you are testing from the same laptop, network, VPN, and proxy configuration you expect participants to use during class.

## 2. Get Credentials

The instructor will share `team-02.env` through a restricted Google Drive folder:

- **Restricted Drive folder:** `[DRIVE_LINK_PLACEHOLDER — insert before sending, never commit real link or credentials]`

Download `team-02.env` to a temporary local folder outside any git repository (for example, `~/Downloads/team-02.env` on macOS/Linux or `$HOME\Downloads\team-02.env` on Windows).

**Handling rules:**

- Do **not** forward the file or the Drive link to other participants.
- Do **not** move the file into a git repository or commit it anywhere.
- Delete the local copy immediately after completing Step 6.

## 3. Load Credentials

Always clear any previously exported AWS keys or session tokens first so existing shell variables cannot conflict with `team-02.env`.

### macOS / Linux (`bash` or `zsh`)

```bash
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
set -a
source ~/Downloads/team-02.env
set +a
```

Confirm the region and target variables loaded (this prints only non-secret values):

```bash
printf 'AWS_REGION=%s\nGATEWAY_ID=%s\nMEMORY_ID=%s\nCODEBUILD_PROJECT=%s\nECR_REPO=%s\n' \
  "$AWS_REGION" "$GATEWAY_ID" "$MEMORY_ID" "$CODEBUILD_PROJECT" "$ECR_REPO"
```

### macOS / Linux (`fish`)

`team-02.env` uses POSIX `export KEY=value` syntax. Load it in `fish` after clearing existing variables:

```fish
set -e AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
for line in (cat ~/Downloads/team-02.env)
    set line (string trim $line)
    if test -z "$line"; or string match -q '#*' "$line"
        continue
    end
    set kv (string replace -r '^export\s+' '' "$line")
    set parts (string split -m 1 '=' "$kv")
    if test (count $parts) -eq 2
        set -gx $parts[1] (string trim -c "\"'" $parts[2])
    end
end
```

Confirm the non-secret variables loaded:

```fish
printf 'AWS_REGION=%s\nGATEWAY_ID=%s\nMEMORY_ID=%s\nCODEBUILD_PROJECT=%s\nECR_REPO=%s\n' \
  $AWS_REGION $GATEWAY_ID $MEMORY_ID $CODEBUILD_PROJECT $ECR_REPO
```

### Windows (PowerShell)

```powershell
Remove-Item Env:AWS_ACCESS_KEY_ID, Env:AWS_SECRET_ACCESS_KEY, Env:AWS_SESSION_TOKEN, Env:AWS_PROFILE -ErrorAction SilentlyContinue
Get-Content "$HOME\Downloads\team-02.env" | ForEach-Object {
    $line = $_.Trim()
    if (-not $line -or $line.StartsWith('#')) { return }
    $kv = $line -replace '^export\s+', ''
    $parts = $kv -split '=', 2
    if ($parts.Length -eq 2) {
        [Environment]::SetEnvironmentVariable($parts[0], $parts[1].Trim('"', "'"), 'Process')
    }
}
```

Confirm the non-secret variables loaded:

```powershell
"AWS_REGION=$env:AWS_REGION"
"GATEWAY_ID=$env:GATEWAY_ID"
"MEMORY_ID=$env:MEMORY_ID"
"CODEBUILD_PROJECT=$env:CODEBUILD_PROJECT"
"ECR_REPO=$env:ECR_REPO"
```

## 4. Verify Identity

Run the identity check:

- **`bash` / `zsh` / `fish` / PowerShell:**

  ```bash
  aws sts get-caller-identity
  ```

- Confirm the active region is `us-east-1`:
  - **`bash` / `zsh` / `fish`:** `echo "$AWS_REGION"`
  - **PowerShell:** `$env:AWS_REGION`

**Expected output shape (account ID redacted):**

```json
{
    "UserId": "AIDAXXXXXXXXXXXXXXXXX",
    "Account": "<REDACTED_ACCOUNT_ID>",
    "Arn": "arn:aws:iam::<REDACTED_ACCOUNT_ID>:user/LabAgent-Java-Team02"
}
```

Verify that:

- `Arn` ends with `:user/LabAgent-Java-Team02`.
- `AWS_REGION` is `us-east-1`.

**If this fails:** Do not proceed to the smoke checks. Report the step number, the AWS error code or message (for example, `InvalidClientTokenId`, `ExpiredToken`, `RequestTimeTooSkewed`, or TLS/proxy timeout), your OS, and your network type. Never include access keys or full ARNs containing an unredacted account ID.

## 5. Smoke Checks

These checks are **read-only** and validate both network reachability to AWS endpoints and the Team02 sandbox permissions. On Windows PowerShell, replace `"$VAR"` with `"$env:VAR"` in each command below.

### 5.1 AgentCore Gateway (control plane)

- **Command:**

  ```bash
  aws bedrock-agentcore-control list-gateways --region "$AWS_REGION"
  aws bedrock-agentcore-control get-gateway --gateway-identifier "$GATEWAY_ID" --region "$AWS_REGION"
  ```

- **Expected result:** `list-gateways` succeeds without an access error, and `get-gateway` returns the Team02 gateway with `"status": "READY"`.
- **If it fails, report:** Step `5.1`, error code (for example, `AccessDeniedException`, `ResourceNotFoundException`, or proxy/SSL error), and HTTP status if shown. Never report credentials.

### 5.2 AgentCore Memory (control plane)

- **Command:**

  ```bash
  aws bedrock-agentcore-control list-memories --region "$AWS_REGION"
  aws bedrock-agentcore-control get-memory --memory-id "$MEMORY_ID" --region "$AWS_REGION"
  ```

- **Expected result:** `list-memories` succeeds without an access error, and `get-memory` returns the Team02 memory resource with `"status": "ACTIVE"`.
- **If it fails, report:** Step `5.2`, error code, and whether `list-memories` or `get-memory` failed. Never report credentials.

### 5.3 CodeBuild Project

- **Command:**

  ```bash
  aws codebuild batch-get-projects --names "$CODEBUILD_PROJECT" --region "$AWS_REGION"
  ```

- **Expected result:** Returns one project matching `CODEBUILD_PROJECT`, with `environment.type` set to `"ARM_CONTAINER"` and `environment.privilegedMode` set to `true`.
- **If it fails, report:** Step `5.3`, error code (for example, `AccessDeniedException` or network timeout), and whether `projectsNotFound` was non-empty. Never report credentials.

### 5.4 ECR Repository

- **Command:**

  ```bash
  aws ecr describe-repositories --repository-names "$ECR_REPO" --region "$AWS_REGION"
  ```

- **Expected result:** Returns one repository matching `ECR_REPO` in region `us-east-1`.
- **If it fails, report:** Step `5.4`, error code (for example, `RepositoryNotFoundException`, `AccessDeniedException`, or proxy/SSL error). Never report credentials.

### 5.5 AgentCore Memory Data-Plane Read (learner permissions)

This call hits the `bedrock-agentcore` data-plane endpoint directly (distinct from `bedrock-agentcore-control`) to verify learner read access and confirm corporate proxies allow data-plane traffic.

- **Command:**

  ```bash
  aws bedrock-agentcore list-sessions \
    --memory-id "$MEMORY_ID" \
    --actor-id validation-check \
    --region "$AWS_REGION"
  ```

- **Expected result:** Succeeds with HTTP 200 and returns JSON containing `"sessionSummaries": []` (an empty list is expected on a fresh sandbox).
- **If it fails, report:** Step `5.5`, exact error code (for example, `AccessDeniedException`, `SSLError`, or connection reset), and note whether Steps `5.1`–`5.4` succeeded while `5.5` failed (which often indicates a firewall rule blocking the data-plane host). Never report credentials.

## 6. Cleanup

Run cleanup immediately after finishing Step 5, even if one of the checks failed.

### Unset environment variables

- **`bash` / `zsh`:**

  ```bash
  unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_ACCOUNT_ID AWS_REGION AWS_DEFAULT_REGION CODEBUILD_SOURCE_BUCKET ECR_REPO CODEBUILD_PROJECT AGENTCORE_RUNTIME_ROLE_ARN GATEWAY_ID GATEWAY_TARGET_NAME AGENTCORE_GATEWAY_TARGET_NAME AGENTCORE_GATEWAY_MCP_URL MEMORY_ID AGENTCORE_MEMORY_ID LOG_GROUP
  ```

- **`fish`:**

  ```fish
  set -e AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_ACCOUNT_ID AWS_REGION AWS_DEFAULT_REGION CODEBUILD_SOURCE_BUCKET ECR_REPO CODEBUILD_PROJECT AGENTCORE_RUNTIME_ROLE_ARN GATEWAY_ID GATEWAY_TARGET_NAME AGENTCORE_GATEWAY_TARGET_NAME AGENTCORE_GATEWAY_MCP_URL MEMORY_ID AGENTCORE_MEMORY_ID LOG_GROUP
  ```

- **PowerShell:**

  ```powershell
  Remove-Item Env:AWS_ACCESS_KEY_ID, Env:AWS_SECRET_ACCESS_KEY, Env:AWS_SESSION_TOKEN, Env:AWS_ACCOUNT_ID, Env:AWS_REGION, Env:AWS_DEFAULT_REGION, Env:CODEBUILD_SOURCE_BUCKET, Env:ECR_REPO, Env:CODEBUILD_PROJECT, Env:AGENTCORE_RUNTIME_ROLE_ARN, Env:GATEWAY_ID, Env:GATEWAY_TARGET_NAME, Env:AGENTCORE_GATEWAY_TARGET_NAME, Env:AGENTCORE_GATEWAY_MCP_URL, Env:MEMORY_ID, Env:AGENTCORE_MEMORY_ID, Env:LOG_GROUP -ErrorAction SilentlyContinue
  ```

### Delete the local credentials file

- **macOS / Linux:**

  ```bash
  rm -f ~/Downloads/team-02.env
  ```

- **Windows PowerShell:**

  ```powershell
  Remove-Item -Force "$HOME\Downloads\team-02.env"
  ```

Also empty your OS Trash / Recycle Bin if the file was moved there instead of permanently deleted.

### Key rotation

Notify the instructor when cleanup is complete. The instructor will deactivate or rotate the `LabAgent-Java-Team02` access key after validation.

## 7. Report-Back Checklist

Copy this checklist into your message to the instructor and fill in each line (do **not** paste credentials, account IDs, or raw env files):

- [ ] Identity check (`aws sts get-caller-identity` shows `LabAgent-Java-Team02` in `us-east-1`): PASS / FAIL
- [ ] Step 5.1 AgentCore Gateway (`list-gateways`, `get-gateway`): PASS / FAIL
- [ ] Step 5.2 AgentCore Memory (`list-memories`, `get-memory`): PASS / FAIL
- [ ] Step 5.3 CodeBuild project (`batch-get-projects`): PASS / FAIL
- [ ] Step 5.4 ECR repository (`describe-repositories`): PASS / FAIL
- [ ] Step 5.5 AgentCore Memory data-plane read (`list-sessions`): PASS / FAIL
- [ ] Local `team-02.env` deleted and shell variables unset: YES / NO
- **Laptop OS and version:** (for example, macOS 15, Windows 11, Ubuntu 24.04)
- **AWS CLI version:** (from `aws --version`)
- **Network used:** Office / Corporate VPN / Home / Other
- **Proxy, SSL, or firewall errors observed:** None / describe error code and step only
