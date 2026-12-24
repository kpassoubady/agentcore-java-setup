# AgentCore pin smoke build

This Maven project is the version-pin build validation preflight for the course. It checks that the exact course pins resolve and compile together.
It also starts a Spring 4.2.1 application context and runs `SetupApplicationTests.contextLoads()`, so the runtime starter and AgentCore Memory dependencies participate in a real application-context startup rather than only dependency resolution.

Pins:

- Spring Boot parent: 4.2.1
- Spring AI BOM: 2.1.1
- AWS SDK BOM: 2.61.6
- AgentCore BOM: 2.4.1
- `spring-ai-agentcore-runtime-starter`: 2.4.1
- `spring-ai-agentcore-memory`: 2.4.1

Run it before class, not during class:

```bash
mvn clean test
```

The first Maven run can take several minutes and requires access to Maven Central or an approved corporate mirror.

Required success evidence:

- Maven prints `BUILD SUCCESS`.
- The output includes `AGENTCORE_PIN_SMOKE_BUILD_READY`.

Do not report the pin preflight as passed until a real run prints both markers.

These smoke-build markers are separate from the workstation verifier result. The verifier reports success only as `SUMMARY: PASS`.
