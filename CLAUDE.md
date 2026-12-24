# AgentCore Java setup repository

This is the standalone pre-class setup repository for **Building Production-Ready Agents with Amazon Bedrock AgentCore**.

## Repository layout

- `catalog/`: byte-for-byte copy of the authoritative course outline.
- `install/`: installation overview and macOS, Windows, and Linux guides.
- `quickstart-project/`: Maven preflight project for exact course dependency pins.
- `verify/`: bash and PowerShell workstation verification scripts.
- `Welcome-and-Setup-Guide-AgentCore-Java.md`: student-facing setup entry point.
- `README.md`: repository entry point.

## Key verification commands

```bash
java -version
mvn -version
aws sts get-caller-identity
cd quickstart-project && mvn clean test
cd .. && ./verify/verify.sh
```

On Windows, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\verify\verify.ps1
```

The smoke build must print `BUILD SUCCESS` and `AGENTCORE_PIN_SMOKE_BUILD_READY`. A final verification script summary must be `SUMMARY: PASS` for the complete environment.

## Standalone-content convention

Keep setup content self-contained. Link only to files or folders in this repository. Do not copy labs, secrets, credentials, environment files, internal notes, or machine-specific paths here. Do not mention sibling repositories or add a Related Repositories section.
