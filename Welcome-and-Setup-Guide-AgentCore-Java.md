# Welcome to Building Production-Ready Agents with Amazon Bedrock AgentCore!

To ensure a smooth and productive learning experience, please complete the setup before class.

## 📋 Course Overview

- [Course catalog and outline](https://github.com/kpassoubady/agentcore-java-setup/blob/main/catalog/v8-outline-Building-Production-Ready-Agents-with-Amazon-Bedrock-AgentCore.md)

This two-day, sequential instructor-led course is delivered in 16 hours of instruction, including breaks and lunch. The Java 21 toolchain uses Spring Boot 4.2.1, Spring AI 2.1.1, the AWS SDK for Java 2.61.6, and Spring AI AgentCore 2.4.1.

## 🛠️ Pre-Class Setup (Required)

Complete the installation guide and run the verification script before class.

| Tool or dependency | Required version or condition | Verification |
|---|---|---|
| Eclipse Temurin JDK | JDK 21 LTS | `java -version`, `javac -version`, `JAVA_HOME` |
| Apache Maven | 3.9.9 or later | `mvn -version` |
| IntelliJ IDEA or VS Code | Java tooling enabled | Import the Maven project |
| Git | Current supported release | `git --version` |
| AWS CLI | AWS CLI v2 | `aws --version`, `aws sts get-caller-identity` |
| Docker | Not required by default for Lab 2.1 | Remote-build path only |
| Course pin smoke build | Exact pins must resolve and compile | `mvn clean test` |

Use the [installation overview](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install.md), [macOS guide](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-mac.md), [Windows guide](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-win.md), or [Linux guide](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-linux.md).

The [smoke build](https://github.com/kpassoubady/agentcore-java-setup/tree/main/quickstart-project) validates:

- Spring Boot parent `4.2.1`
- Spring AI BOM `2.1.1`
- AWS SDK BOM `2.61.6`
- AgentCore BOM `2.4.1`
- `spring-ai-agentcore-runtime-starter` `2.4.1`
- `spring-ai-agentcore-memory` `2.4.1`

The Maven import order is Spring AI, AWS SDK, then AgentCore. Do not use `spring-ai-bedrock-agentcore-starter`.

> The first Maven run downloads dependencies and can take several minutes. Run it before class. Corporate firewalls, proxies, private mirrors, and antivirus products can block downloads.

### Pin preflight result

The pins pass preflight only when the smoke build prints `BUILD SUCCESS` and `AGENTCORE_PIN_SMOKE_BUILD_READY`. This project produced those markers during the customer setup preflight. The learner must still run it locally before class because dependency access and corporate proxy policy differ by workstation.

### AWS and Day-of-Class services

Obtain the course sandbox credentials only through the approved course process. Set the region supplied for the class. A credential-dependent identity check is required:

```bash
aws sts get-caller-identity
```

The sandbox account model, region, instructor-provided service endpoints, live trace access, and instructor evaluation account are open preflight items. Do not assume trace access or an instructor evaluation account. Lab 6.1 provides fallback trace and log evidence. AgentCore evaluation is instructor-routed and is not a learner-provisioned service.

No long-term Memory provisioning is required or performed in this setup. Lab 5.1 uses short-term Memory only.

### Docker

Lab 2.1 supplies an ARM64 Dockerfile and remote-build path, so do not install Docker Desktop by default. Docker or a local container runtime is only needed when a later lab explicitly requires a local container workflow.

## ✅ Checklist Before Class

- [ ] Install JDK 21 and set `JAVA_HOME`.
- [ ] Install Maven 3.9.9 or later and verify `mvn -version`.
- [ ] Configure Maven proxy/mirror settings when required by your organization.
- [ ] Install IntelliJ IDEA or VS Code and Java tooling; import the setup Maven project.
- [ ] Install Git and configure line endings (`core.autocrlf`).
- [ ] Install AWS CLI v2 and obtain course sandbox credentials through the approved process.
- [ ] Set the course AWS region.
- [ ] Run `aws sts get-caller-identity` and confirm the sandbox ARN.
- [ ] Run `cd quickstart-project && mvn clean test` before class; expect `BUILD SUCCESS` and `AGENTCORE_PIN_SMOKE_BUILD_READY`.
- [ ] Run `./verify/verify.sh` on macOS/Linux or `.\verify\verify.ps1` on Windows.
- [ ] Confirm the final single summary is `SUMMARY: PASS` and paste it to the instructor if requested.

## 📚 Quick Links

| Resource | Link |
|---|---|
| Course Catalog | [v8 outline](https://github.com/kpassoubady/agentcore-java-setup/blob/main/catalog/v8-outline-Building-Production-Ready-Agents-with-Amazon-Bedrock-AgentCore.md) |
| Installation Overview | [install/install.md](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install.md) |
| macOS Guide | [install/install-mac.md](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-mac.md) |
| Windows Guide | [install/install-win.md](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-win.md) |
| Linux Guide | [install/install-linux.md](https://github.com/kpassoubady/agentcore-java-setup/blob/main/install/install-linux.md) |
| Smoke Build | [quickstart-project](https://github.com/kpassoubady/agentcore-java-setup/tree/main/quickstart-project) |
| macOS/Linux Verifier | [verify/verify.sh](https://github.com/kpassoubady/agentcore-java-setup/blob/main/verify/verify.sh) |
| Windows Verifier | [verify/verify.ps1](https://github.com/kpassoubady/agentcore-java-setup/blob/main/verify/verify.ps1) |

## Troubleshooting

| Symptom | Fix |
|---|---|
| `java -version` reports another JDK or no JDK 21 | Set `JAVA_HOME` to JDK 21 and move `$JAVA_HOME/bin` or `%JAVA_HOME%\bin` first in `PATH`; close and reopen the IDE and terminal. |
| Multiple JDKs or IDE runtime differs from terminal | Configure Project SDK and Gradle/Maven JVM to JDK 21 in the IDE. |
| Maven proxy or mirror failure | Configure the organization-provided proxy or mirror in `~/.m2/settings.xml` or `%USERPROFILE%\.m2\settings.xml`; keep credentials local. |
| AWS credentials expired or invalid | Re-run the approved sandbox credential process, verify the named profile, and re-run `aws sts get-caller-identity`. |
| AWS region mismatch | Set `AWS_REGION` or `AWS_DEFAULT_REGION` to the region supplied by the course, and verify account resources in that region only. |
| Windows path too long | Enable Git `core.longpaths`, enable Windows long paths if permitted, move the setup folder closer to the drive root, and reopen the terminal. |
| Windows line endings differ | Run `git config --global core.autocrlf true` and verify shell scripts only when your Git configuration intentionally exposes them as LF. |
| macOS/Linux line endings differ | Run `git config --global core.autocrlf input`. |
| Antivirus blocks Maven downloads | Ask the organization administrator to allow Maven, the Java toolchain, `.m2/repository`, and the approved Maven mirror or Central endpoint. |

## Ready for class

| Course check | Required lab |
|---|---|
| No installation preflight required | Lab 1.1 gap backlog |
| Smoke build passes and AWS identity returns a sandbox ARN | Lab 2.1 Runtime deployment |
| Sandbox services and credentials are available | Later labs, including Gateway, Identity, Memory, and Operations work |
| Live trace access, if available | Lab 6.1; otherwise use the supplied redacted trace export and logs |
| Evaluation account, if configured | Instructor demonstration only; learner evaluation setup is not part of this course |

## 🆘 Need Help?

If you encounter any issues during setup, please don't hesitate to reach out before the training day.

Looking forward to seeing you in class! 🚀
