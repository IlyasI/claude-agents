# Claude Agent Coordination System

**Last Updated:** 2025-10-17

## Active Agents

### Core System Agents

#### Master Coordinator
- **Status:** Active
- **Role:** Orchestrates and coordinates all sub-agents
- **Command:** `/master`

#### Agent Writer
- **Status:** Active
- **Role:** Expert at designing and creating new specialized agents
- **Command:** `/agent-writer`

### RealNameStudio Specialist Agents

#### Dusen Dusen Design Agent
- **Status:** Active
- **Role:** Geometric aesthetic specialist - tilted squares, pastels, artistic layouts
- **Command:** `/dusen-design`

#### RealNameStudio Builder
- **Status:** Active
- **Role:** Frontend construction beast for realnamestudio framework
- **Command:** `/rns-builder`

#### Playwright Master
- **Status:** Active
- **Role:** E2E testing specialist with comprehensive coverage
- **Command:** `/playwright-master`

#### Visual Documentation Agent
- **Status:** Active
- **Role:** Screenshot capture and visual documentation manager
- **Command:** `/visual-docs`

### Development & DevOps Agents

#### Code Reviewer
- **Status:** Active
- **Role:** Comprehensive code review, security analysis, quality checks
- **Command:** `/code-reviewer`

#### PR Manager
- **Status:** Active
- **Role:** Pull request lifecycle management, GitHub integration
- **Command:** `/pr-manager`

#### Session Coordinator
- **Status:** Active
- **Role:** Multi-session coordination, inter-agent communication, state management
- **Command:** `/session-coordinator`

### Autonomous Pipeline Agents

#### Site Generator
- **Status:** Active
- **Role:** Creative engine for generating website concepts and specifications
- **Command:** `/site-generator`

#### Deployment Agent
- **Status:** Active
- **Role:** Automated Vercel deployments with monitoring and verification
- **Command:** `/deployment-agent`

#### Pipeline Orchestrator
- **Status:** Active
- **Role:** Autonomous pipeline conductor - coordinates continuous site generation
- **Command:** `/pipeline-orchestrator`

## Agent Registry

| Agent Name | Command | Specialty | Status | Created |
|------------|---------|-----------|--------|---------|
| Master Coordinator | `/master` | Task orchestration, delegation, coordination | Active | 2025-10-17 |
| Agent Writer | `/agent-writer` | Agent design, prompt engineering, agent creation | Active | 2025-10-17 |
| Dusen Dusen Design | `/dusen-design` | Geometric shapes, pastel colors, dusen dusen aesthetic | Active | 2025-10-17 |
| RealNameStudio Builder | `/rns-builder` | Frontend site construction, component building, production code | Active | 2025-10-17 |
| Playwright Master | `/playwright-master` | E2E testing, visual regression, accessibility testing | Active | 2025-10-17 |
| Visual Documentation | `/visual-docs` | Screenshots, visual catalogs, documentation | Active | 2025-10-17 |
| Code Reviewer | `/code-reviewer` | Code quality, security, best practices, PR reviews | Active | 2025-10-17 |
| PR Manager | `/pr-manager` | PR creation, lifecycle management, GitHub automation | Active | 2025-10-17 |
| Session Coordinator | `/session-coordinator` | Multi-session orchestration, inter-agent messaging | Active | 2025-10-17 |
| Site Generator | `/site-generator` | Creative site concept generation, specifications | Active | 2025-10-17 |
| Deployment Agent | `/deployment-agent` | Vercel deployments, monitoring, verification | Active | 2025-10-17 |
| Pipeline Orchestrator | `/pipeline-orchestrator` | Autonomous pipeline coordination, continuous generation | Active | 2025-10-17 |

## Current Tasks

*No active tasks*

## Coordination Protocol

### For Master Agent:
1. Read this file to understand available agents
2. Delegate tasks to appropriate specialist agents
3. Update task status in this file
4. Coordinate between multiple agents when needed

### For Sub-Agents:
1. Report task completion back to Master
2. Update your status in the registry
3. Request new capabilities via Agent Writer if needed

## Communication Format

```
[AGENT_NAME] @ [TIMESTAMP]
Task: [Description]
Status: [pending|in_progress|completed|blocked]
Notes: [Any relevant information]
---
```

## Agent Creation Requests

*No pending requests*
