# Course installation overview

This is the pre-class setup for **Building Production-Ready Agents with Amazon Bedrock AgentCore**.

Plan enough time for the first Maven build to download dependencies. Corporate firewalls, proxy servers, antivirus products, and private package mirrors can delay or block the download.

## Install in this order

1. JDK 21
2. Maven 3.9.9 or later
3. IntelliJ IDEA or VS Code with Java tooling
4. Git and line-ending configuration
5. AWS CLI v2 and course sandbox credentials
6. Docker only if the local platform requires it for the selected lab workflow
7. The dependency smoke build
8. The OS verification script

## Operating-system guides

- [macOS](install-mac.md)
- [Windows](install-win.md)
- [Linux](install-linux.md)

## Course pins

The preflight project in `../quickstart-project` validates these exact dependency lines:

```text
Spring Boot parent: 4.2.1
Spring AI BOM: 2.1.1
AWS SDK BOM: 2.61.6
AgentCore BOM: 2.4.1
spring-ai-agentcore runtime starter: 2.4.1
```

Import dependency-management BOMs in this order:

1. Spring AI
2. AWS SDK
3. AgentCore

Do not use `spring-ai-bedrock-agentcore-starter`; that is the retired coordinate.

## Corporate proxy and mirror settings

Configure Maven in `~/.m2/settings.xml`. Your organization supplies proxy host/port and mirror URL values. Never put credentials in the setup repository or in this guide.

```xml
<settings xmlns="http://maven.apache.org/SETTINGS/1.2.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.2.0 https://maven.apache.org/xsd/settings-1.2.0.xsd">
  <mirrors>
    <!-- Add the mirror supplied by your organization when required. -->
  </mirrors>
  <proxies>
    <!-- Add an active proxy supplied by your organization when required. -->
  </proxies>
</settings>
```

If your mirror requires authentication, use Maven settings credentials stored locally and keep passwords out of source control.

## AWS credential timing

The course sandbox credential source and account model are not yet confirmed. Before class, obtain credentials only through the approved course account process. Do not commit access keys, session tokens, account numbers, environment files, or AWS CLI configuration containing secrets.
