# Building Production-Ready Agents with Amazon Bedrock AgentCore

This is the standalone pre-class setup repository for the two-day Java course. It contains the installation instructions and workstation verification needed before class.

## Start Here

Follow [Welcome-and-Setup-Guide-AgentCore-Java.md](Welcome-and-Setup-Guide-AgentCore-Java.md).

## Course Outline

Read [catalog/v8-outline-Building-Production-Ready-Agents-with-Amazon-Bedrock-AgentCore.md](catalog/v8-outline-Building-Production-Ready-Agents-with-Amazon-Bedrock-AgentCore.md).

## Installation Guides

- [Installation overview](install/install.md)
- [macOS](install/install-mac.md)
- [Windows](install/install-win.md)
- [Linux](install/install-linux.md)

## Verify Your Setup

Run [quickstart-project/README.md](quickstart-project/README.md), then run `verify/verify.sh` on macOS/Linux or `powershell -ExecutionPolicy Bypass -File .\verify\verify.ps1` on Windows.

The quickstart smoke build succeeds only when it prints both `BUILD SUCCESS` and `AGENTCORE_PIN_SMOKE_BUILD_READY`. The workstation verifier is a separate check: success is printed as `SUMMARY: PASS`.
