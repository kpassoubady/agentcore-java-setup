# Building Production-Ready Agents with Amazon Bedrock AgentCore

**Duration:** 2 days, 8 hours per day, including breaks and lunch

**Audience:** Software Developers, ML Engineers, Platform Engineers

**Skill level:** Intermediate

**Delivery:** Sequential, instructor-led, single cohort

**Prerequisites:** Java 21 and AI agent experience, a Java agent framework such as Spring AI or LangChain4j, AWS fundamentals, and REST APIs with OAuth 2.0.

**How to use this outline:** The Session Breakdown tables show the shape of each day, not a fixed schedule. Learners arrive late, step out, or leave early, so the instructor adjusts pace and depth to the room.

## Course Overview

Each team takes one enterprise AI agent, a care-team scheduling assistant for an outpatient practice, and evolves it across both days into a production-ready system on Amazon Bedrock AgentCore. Each lab extends the same agent, a Java 21 application built on Spring Boot 4.2 and Spring AI 2.1, using the community-maintained `spring-ai-agentcore` SDK (runtime starter and Memory module, version-pinned in the starter project) rather than hand-written controllers. Where the labs call AWS directly, they use the AWS SDK for Java 2.x: `BedrockAgentCoreControlClient` for resource management (creating and updating runtimes, gateways, and Memory) and `BedrockAgentCoreClient`, the data-plane client, for invocation and runtime operations.

By the end of Day 2, every team has an agent that runs on AgentCore Runtime, calls a live scheduling service through Gateway, runs under a least-privilege identity, remembers each staff member's context within a conversation, produces traces the team can diagnose from, carries an evaluation dataset with a saved regression baseline, and carries documented production controls. AgentCore evaluation itself is demonstrated by the instructor, because evaluation runs on the instructor account; learners author the dataset and rerun the scenario pack against it.

## Learning Outcomes

- Explain the role of Amazon Bedrock AgentCore in the AWS AI agent ecosystem.
- Build and run AI agents using AgentCore Runtime and Gateway.
- Secure agent execution using AgentCore Identity and AWS IAM.
- Implement stateful agent behavior using AgentCore Memory.
- Operate and troubleshoot agents using AgentCore Observability, and design evaluations whose results they can interpret.

## Day 1: AgentCore Architecture, Runtime, Gateway, and Identity

### 1. Introduction to Amazon Bedrock AgentCore

- Lecture: AgentCore's role alongside Amazon Bedrock, the request path from caller to agent and tools, and the six capabilities covered in the course.
- Lecture: which production controls AgentCore manages and which stay with the application team.
- Engagement: predict which controls in a sample scheduling request belong to AgentCore, then check the predictions against the starter agent's behavior in Lab 1.1.

### Lab 1.1: Run the Starter Agent and Map Production Gaps

**Goal:** Run the scheduling agent locally, trace how it handles a request, and list the production gaps that later labs close.

- Send staff questions to the agent and trace the request path.
- Review each AgentCore capability against the agent's current behavior.
- Produce the team's gap backlog as a saved table with the columns gap, AgentCore capability, risk, the lab that closes it, and the check that will prove it closed. Lab 7.1 reconciles against that table.

### 2. AgentCore Runtime

- Lecture: serverless execution, session management and isolation, and how Runtime sessions differ from application-level authorization.
- Lecture: the Runtime HTTP contract, container packaging, deployment, invocation, and version promotion.
- Lecture: platform version versus configuration versions. They are two different things with colliding names. The platform version (V1 or V2; new runtimes default to V2, so set `platformVersion` explicitly and read it back) controls how Runtime starts the agent. Configuration versions are the immutable snapshots created on every update. The first is version 1, and each image, protocol, or network change creates the next. The `DEFAULT` endpoint follows the latest, and pinned endpoints stay put. "Platform V2" is not "configuration version 2."
- Engagement: vote, defend, and revote on whether a session identifier alone isolates one clinic's data.

### Lab 2.1: Host the Scheduling Agent on AgentCore Runtime

**Goal:** Deploy the agent to AgentCore Runtime and release a second version.

The starter project supplies the `Dockerfile` (ARM64, Java 21) and a remote-build path, so no learner needs local ARM64 Docker.

- Expose the agent through the Runtime HTTP contract (`/invocations` and `/ping`, auto-configured by the `spring-ai-agentcore` runtime starter) and deploy it as an ARM64 container image, creating the runtime with `BedrockAgentCoreControlClient` and setting `platformVersion` explicitly.
- Invoke the deployed agent with a scheduling question using the data-plane `BedrockAgentCoreClient`, and record the platform version, configuration version, and endpoint qualifier in the team's deployment log.
- Change the agent's behavior, rebuild through the remote-build path, redeploy, and confirm from the deployment log that a new immutable configuration version is live on the endpoint.

### 3. AgentCore Gateway

- Lecture: API-based and event-based access patterns, and how Gateway standardizes tool access.
- Lecture: request flow between agent, Gateway, and target, plus throttling, versioning, and deployment strategies.
- Engagement: chat waterfall where learners match each direct agent-to-API risk to the Gateway control that mitigates it.

### Lab 3.1: Connect the Agent to the Live Scheduling Service

**Goal:** Connect the agent to the scheduling service through AgentCore Gateway and make service failures safe for staff.

- Call the scheduling target through Gateway and check the response shape.
- Ask an availability question and confirm the answer comes from live service data.
- Handle service failures with bounded retries and a clear staff-facing fallback.

### 4. AgentCore Identity

- Lecture: the agent identity directory and credential management.
- Lecture: separating the human caller, the Runtime execution role, and the downstream service identity, plus least-privilege IAM for agents.
- Engagement: flawed policy review where pairs spot an over-broad permission and a caller-versus-workload identity mix-up.

### Lab 4.1: Lock Down the Scheduling Agent's Identity and Permissions

**Goal:** Narrow the agent's permissions to least privilege and take the staff identity from the authenticated request.

- Identify which permissions the agent actually uses.
- Replace the broad permissions with a scoped policy and redeploy.
- Show one allowed action and one denied action, and take the staff identifier from request context instead of prompt text.

### Day 1 Session Breakdown

| Topic | Duration |
| ----------------------------------------------------------- | ----------: |
| Welcome & Course Intro | 15 mins |
| 1. Introduction to Amazon Bedrock AgentCore: lecture and engagement | 25 mins |
| Lab 1.1: Run the Starter Agent and Map Production Gaps | 40 mins |
| Morning Break | 15 mins |
| 2. AgentCore Runtime: lecture and engagement | 30 mins |
| Lab 2.1: Host the Scheduling Agent on AgentCore Runtime | 70 mins |
| Knowledge Check 1 | 10 mins |
| Lunch | 60 mins |
| 3. AgentCore Gateway: lecture and engagement | 30 mins |
| Lab 3.1: Connect the Agent to the Live Scheduling Service | 60 mins |
| 4. AgentCore Identity: lecture and engagement | 30 mins |
| Afternoon Break | 15 mins |
| Lab 4.1: Lock Down the Scheduling Agent's Identity and Permissions | 50 mins |
| Lab Debrief | 10 mins |
| Knowledge Check 2 | 10 mins |
| Day 1 Wrap up and Q & A | 10 mins |
| **Total** | **8 hours** |

## Day 2: Memory, Observability, Evaluation, and Production Readiness

### 5. AgentCore Memory

- Lecture: types of Memory, session-scoped context versus persistent memory, and long-term extraction strategies. The lab that follows uses short-term Memory only: it does not provision a long-term strategy and does not test long-term extraction.
- Lecture: memory scoping, retention, and treating Memory as context rather than the system of record for appointments.
- Engagement: predict what context carries into a new session with short-term Memory alone versus a long-term strategy.
- Demonstration: a short-term interaction contrasted with a strategy-backed long-term example, instructor-run; the long-term half shows what the lab deliberately does not build.

### Lab 5.1: Give the Scheduling Agent Short-Term Memory Per Staff Member

**Goal:** Give the agent short-term memory that continues each staff member's conversation without leaking context between staff.

- Add Memory writes and reads through Spring AI's session memory support (the `spring-ai-agentcore` Memory module) and scope them to the authenticated staff member as the actor.
- Continue the same conversation (same actor and same Memory session identifier) in a new Runtime invocation, and confirm earlier turns are recalled from short-term Memory.
- Start a new Memory session identifier for the same staff member and confirm the earlier turns are not recalled: cross-session recall needs a long-term strategy, which this lab does not provision.
- Confirm that a second staff member reusing the same session identifier sees none of the first member's context.

### 6. AgentCore Observability and Evaluation

- Lecture: logs, metrics, and traces for agent systems, and how to read an end-to-end agent trace.
- Lecture: on-demand, online, and batch evaluation, plus LLM-as-a-judge and trajectory checks, including what an evaluation needs (evaluator configuration and dataset) and why evaluation runs on the instructor account rather than in learner labs.
- Engagement: predict which trace span and evaluation signal will expose an unexpected tool path.

### Lab 6.1: Trace, Debug, and Build the Evaluation Dataset

**Goal:** Diagnose a failing scenario from traces and turn the team's scenarios into a validated evaluation dataset with a saved regression baseline.

The lab opens with a five-minute instructor walkthrough of one end-to-end trace and one saved evaluation score from the instructor account, so learners see a real score and expected tool trajectory. Trace work is fallback-supported throughout: teams diagnose from a supplied redacted trace export and logs, using live trace access where the account grants it.

- Run normal and failing scenarios against the deployed agent and capture the outputs and logs for each.
- Diagnose the failing stage from the trace export and record the evidence (span, tool call, and error) in the team's diagnosis note.
- Write evaluation cases covering a response, a tool path, a Memory exchange, and a failure as a dataset file in the project repository, validate it locally against the dataset schema, and save the captured scenario outputs as the regression baseline Lab 7.1 reruns against.

### 7. Best Practices and Production Readiness

- Lecture: separating managed execution, tool access, identity, state, and operations in scalable agent architectures.
- Lecture: cost controls, failure modes and resilience, and when to choose AgentCore versus a custom framework.
- Lecture: production controls that remain application-owned, such as clinic-level authorization, data governance, evaluation, and incident response.
- Engagement: structured tradeoff discussion where pairs commit to AgentCore or a custom framework for a constrained workload and defend the deciding factor, recorded as a one-page decision log per team.

### Lab 7.1: Harden and Release the Scheduling Agent

**Goal:** Fix the highest-risk gaps, confirm nothing regressed, and write a release note.

- Score the agent against the production-readiness checklist, citing observable evidence for each item (test output, policy diff, deployment-log version, dataset validation result), and reconcile the scored checklist with the Lab 1.1 backlog table.
- Fix the two highest-risk open gaps and redeploy.
- Rerun the Lab 6.1 scenario pack against the saved baseline, produce the output diff as the regression evidence, and write a release note that separates AgentCore-managed controls from application-owned ones. Where the instructor account has evaluation configured, the instructor reruns the evaluation on the same dataset so teams can compare the score with their diff.

### Day 2 Session Breakdown

| Topic | Duration |
| -------------------------------------------------------- | ----------: |
| Recap and Questions on Day 1 | 15 mins |
| 5. AgentCore Memory: lecture and engagement | 25 mins |
| 5. AgentCore Memory: demonstration | 10 mins |
| Lab 5.1: Give the Scheduling Agent Short-Term Memory Per Staff Member | 50 mins |
| Morning Break | 15 mins |
| 6. AgentCore Observability and Evaluation: lecture and engagement | 30 mins |
| Lab 6.1: Trace, Debug, and Build the Evaluation Dataset | 70 mins |
| Knowledge Check 3 | 10 mins |
| Lunch | 60 mins |
| 7. Best Practices and Production Readiness: lecture | 30 mins |
| 7. Best Practices and Production Readiness: tradeoff discussion | 25 mins |
| Afternoon Break | 15 mins |
| Lab 7.1: Harden and Release the Scheduling Agent | 75 mins |
| Lab Debrief and Release Review | 30 mins |
| Knowledge Check 4 | 10 mins |
| Course Wrap up and Q & A | 10 mins |
| **Total** | **8 hours** |
