# Claude Agent System - Improvements Guide

This guide documents the enhanced multi-agent system for coding, code reviews, PR management, and cross-session coordination.

## What's New

### New Agents

1. **Code Reviewer** (`/code-reviewer`)
   - Comprehensive code analysis
   - Security vulnerability detection
   - Best practices enforcement
   - GitHub PR integration

2. **PR Manager** (`/pr-manager`)
   - Automated PR creation with rich descriptions
   - PR lifecycle management
   - CI/CD monitoring
   - Merge automation

3. **Session Coordinator** (`/session-coordinator`)
   - Multi-session orchestration
   - Inter-agent messaging system
   - Shared state management
   - File locking to prevent conflicts

### New Infrastructure

- **Coordination Directory**: `~/.claude/coordination/`
  - Session registry
  - Message queue
  - Shared state
  - File locks
  - Task queue

## Quick Start

### 1. Create a PR with Code Review

```bash
# Terminal 1: Create PR
/pr-manager create

# Terminal 2: Run code review
/code-reviewer [PR_NUMBER]

# Terminal 3: Monitor and merge
/pr-manager status [PR_NUMBER]
/pr-manager merge [PR_NUMBER]
```

### 2. Parallel Development Sessions

```bash
# Terminal 1: Feature implementation
/session-coordinator register --type implementation
/master "Implement user authentication"

# Terminal 2: Test writing (in parallel)
/session-coordinator register --type testing
/session-coordinator claim-task "write-auth-tests"

# Terminal 3: Documentation (in parallel)
/session-coordinator register --type research
/master "Document authentication flow"
```

### 3. Handoff Between Sessions

```bash
# Session A: Complete feature
# Then hand off to reviewer:
/session-coordinator send-message [SESSION_B_ID] handoff '{
  "task": "Review auth implementation",
  "files": ["src/auth/login.ts"],
  "pr_number": 123
}'

# Session B: Receive handoff
/session-coordinator get-messages
/code-reviewer 123
```

## Detailed Workflows

### Workflow 1: Feature Development → Review → PR → Merge

**Step 1: Start Feature (Session A)**
```bash
git checkout -b feature/user-auth
/master "Implement user authentication with JWT"
```

**Step 2: Parallel Testing (Session B)**
```bash
/session-coordinator register --type testing
/playwright-master "Write E2E tests for authentication"
```

**Step 3: Create PR (Session A or C)**
```bash
# Commits are done, tests passing
/pr-manager create
# Returns: PR #123 created
```

**Step 4: Code Review (Session C or automated)**
```bash
/code-reviewer 123
# Reviews code, posts findings to GitHub
```

**Step 5: Address Feedback (Session A)**
```bash
# Make fixes based on review
git add .
git commit -m "fix: address code review feedback"
git push

# Re-request review
/code-reviewer 123
```

**Step 6: Merge (Session C or automated)**
```bash
/pr-manager merge 123
# Verifies all checks pass, then merges
```

### Workflow 2: Managing Multiple PRs

**Monitor all PRs:**
```bash
/pr-manager list

# Output:
# PR #123 - feature/auth - Ready for review
# PR #124 - fix/login-bug - Changes requested
# PR #125 - docs/api - Approved
```

**Batch review:**
```bash
for pr in 123 124 125; do
  /code-reviewer $pr
done
```

**Check statuses:**
```bash
/pr-manager status 123
/pr-manager status 124
/pr-manager status 125
```

### Workflow 3: Emergency Hotfix with Session Coordination

**Scenario:** Production issue while developing feature

**Current session (feature development):**
```bash
# Save current work
/session-coordinator send-message broadcast pause '{
  "reason": "Emergency hotfix needed",
  "eta": "30 minutes"
}'

# Create new session for hotfix
# (In new terminal)
/session-coordinator register --type incident --priority critical
git checkout main
git checkout -b hotfix/critical-bug

# Fix bug
# ...

/pr-manager create --priority critical
/code-reviewer [HOTFIX_PR_NUMBER] --fast

# Deploy after merge
/pr-manager merge [HOTFIX_PR_NUMBER]

# Resume feature work
/session-coordinator send-message [FEATURE_SESSION_ID] resume
```

## Agent Communication Examples

### Example 1: Code Reviewer → PR Manager

```json
{
  "from": "code-reviewer",
  "to": "pr-manager",
  "type": "review_complete",
  "payload": {
    "pr_number": 123,
    "result": "approved",
    "critical_issues": 0,
    "major_issues": 0,
    "ready_to_merge": true
  }
}
```

### Example 2: PR Manager → Code Reviewer

```json
{
  "from": "pr-manager",
  "to": "code-reviewer",
  "type": "review_request",
  "payload": {
    "pr_number": 124,
    "branch": "feature/new-api",
    "priority": "high",
    "context": "Breaking changes in API"
  }
}
```

### Example 3: Session Coordinator → All Sessions

```json
{
  "from": "session-coordinator",
  "to": "broadcast",
  "type": "conflict_warning",
  "payload": {
    "file": "src/config/database.ts",
    "locked_by": "session-A",
    "requested_by": "session-B",
    "message": "Multiple sessions trying to edit database config"
  }
}
```

## File Locking Examples

### Example 1: Prevent Concurrent Edits

```bash
# Session A: Editing auth file
/session-coordinator acquire-lock src/auth/login.ts
# ... make changes ...
/session-coordinator release-lock src/auth/login.ts

# Session B: Tries to edit same file
/session-coordinator acquire-lock src/auth/login.ts
# Output: ⚠️ File locked by session-A since 10:30:00
# Waiting for release...
```

### Example 2: Lock Multiple Files

```bash
# For complex refactoring across multiple files
/session-coordinator acquire-lock src/auth/*.ts
# ... refactor ...
/session-coordinator release-lock src/auth/*.ts
```

## Task Queue Examples

### Example 1: Distribute Work

```bash
# Master agent creates tasks
/session-coordinator add-task "Fix type errors in auth" high
/session-coordinator add-task "Update API documentation" normal
/session-coordinator add-task "Refactor utils" low

# Multiple sessions claim tasks
# Session A:
/session-coordinator claim-task task-001

# Session B:
/session-coordinator claim-task task-002

# Session C:
/session-coordinator claim-task task-003
```

### Example 2: Task Dependencies

```bash
# Create dependent tasks
/session-coordinator add-task "Implement API endpoint" high '{
  "dependencies": []
}'

/session-coordinator add-task "Write API tests" high '{
  "dependencies": ["task-001"],
  "wait_for": "Implement API endpoint"
}'

# Session B can't claim task-002 until task-001 is complete
```

## Advanced Patterns

### Pattern 1: Code Review Pipeline

```bash
# Automated review pipeline
/master "Set up automated review pipeline for all PRs"

# This creates a coordination flow:
# 1. PR Manager watches for new PRs
# 2. Triggers Code Reviewer automatically
# 3. Posts review to GitHub
# 4. If approved, marks ready for merge
# 5. If changes requested, notifies author
```

### Pattern 2: Continuous Integration with Agents

```bash
# GitHub Actions → Claude Agents
# .github/workflows/claude-review.yml triggers:

# On PR created:
gh pr view $PR_NUMBER --json number | \
  jq -r '.number' | \
  xargs -I {} claude --command "/code-reviewer {}"

# Result posted back to PR as comment
```

### Pattern 3: Multi-Agent Refactoring

```bash
# Session A: Identifies refactoring opportunities
/code-reviewer --refactor-suggestions src/

# Creates tasks for each refactoring
/session-coordinator add-task "Extract auth utilities" normal
/session-coordinator add-task "Consolidate error handling" normal
/session-coordinator add-task "Update tests after refactor" high

# Sessions B, C, D claim and execute tasks in parallel
# Session E monitors and coordinates

# When all complete:
/pr-manager create --title "refactor: improve code organization"
/code-reviewer [PR_NUMBER]
/pr-manager merge [PR_NUMBER]
```

## Integration with Existing Agents

### Update Master Coordinator

The Master agent can now delegate to new agents:

```bash
/master "Review and merge PR #123"

# Master delegates:
# 1. /code-reviewer 123  (code review)
# 2. /pr-manager merge 123  (merge after approval)
```

### Update Agent Writer

The Agent Writer can create new specialized agents:

```bash
/agent-writer "Create a security auditor agent that scans for vulnerabilities"

# Creates new agent: /security-auditor
```

## Best Practices

### 1. Session Management

- Always register sessions with `/session-coordinator register`
- Use descriptive session types: `implementation`, `testing`, `review`, `incident`
- Clean up on exit: `/session-coordinator unregister`

### 2. Code Reviews

- Run `/code-reviewer` before merging any PR
- Address critical and major issues before merging
- Use `/code-reviewer --fast` for emergency hotfixes
- Review includes security, performance, and style checks

### 3. PR Management

- Let `/pr-manager` generate PR descriptions (comprehensive)
- Use labels for organization: `size/small`, `type/bug`, etc.
- Monitor CI/CD status before merging
- Delete branches after merge (automatic)

### 4. Inter-Agent Communication

- Send status updates when tasks complete
- Use priority levels: `critical`, `high`, `normal`, `low`
- Check for messages regularly in long-running sessions
- Use handoffs for sequential workflows

### 5. File Locking

- Always acquire locks before editing shared files
- Release locks immediately after editing
- Check if file is locked before acquiring
- Use timeouts to prevent deadlocks

## Troubleshooting

### Issue: Sessions not communicating

**Solution:**
```bash
# Check sessions registry
cat ~/.claude/coordination/sessions.json

# Check message queue
cat ~/.claude/coordination/messages.json

# Verify coordination directory exists
ls -la ~/.claude/coordination/
```

### Issue: File lock stuck

**Solution:**
```bash
# Check current locks
cat ~/.claude/coordination/locks/files.json

# Force release lock (if session crashed)
jq 'del(.locks["src/path/to/file.ts"])' \
  ~/.claude/coordination/locks/files.json > /tmp/locks.json
mv /tmp/locks.json ~/.claude/coordination/locks/files.json
```

### Issue: Code review not posting to GitHub

**Solution:**
```bash
# Verify gh CLI is authenticated
gh auth status

# Test gh CLI
gh pr view [PR_NUMBER]

# Check code review output
ls ~/.claude/coordination/reviews/
```

### Issue: PR Manager can't create PR

**Solution:**
```bash
# Verify branch is pushed
git push -u origin $(git branch --show-current)

# Verify gh CLI works
gh pr create --help

# Check GitHub permissions
gh auth refresh -s repo
```

## Configuration

### Enable Auto-Review on PR Creation

Add to `.github/workflows/claude-review.yml`:

```yaml
name: Claude Code Review

on:
  pull_request:
    types: [opened, synchronize]

jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run Claude Code Review
        run: |
          # Install claude CLI
          npm install -g @anthropic-ai/claude-code

          # Run review
          claude --command "/code-reviewer ${{ github.event.pull_request.number }}"
        env:
          ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
```

### Enable Session Coordination Hooks

Add to `~/.claude/hooks/session-start.sh`:

```bash
#!/bin/bash
# Auto-register session on start
SESSION_TYPE=${1:-general}
claude --command "/session-coordinator register --type $SESSION_TYPE"
```

Add to `~/.claude/hooks/session-end.sh`:

```bash
#!/bin/bash
# Auto-unregister and cleanup on exit
claude --command "/session-coordinator unregister"
```

## Metrics and Analytics

### Track Agent Performance

```bash
# Count PRs reviewed
jq '.messages[] | select(.type == "review_complete")' \
  ~/.claude/coordination/messages.json | wc -l

# Average review time
jq -r '.messages[] | select(.type == "review_complete") |
  .payload.duration_seconds' \
  ~/.claude/coordination/messages.json | \
  awk '{sum+=$1; count+=1} END {print sum/count}'

# Session productivity
jq '.sessions[] | {id, tasks_completed: .stats.tasks_completed}' \
  ~/.claude/coordination/sessions.json
```

## Future Enhancements

### Planned Features

1. **Auto-merge on Approval**
   - Automatically merge PRs when all checks pass and approved
   - Configurable merge strategies (squash, merge, rebase)

2. **Review Templates**
   - Customizable review checklists
   - Project-specific review criteria
   - Language-specific patterns

3. **Distributed Sessions**
   - Coordinate sessions across multiple machines
   - Shared coordination via cloud storage or Redis
   - Real-time session monitoring dashboard

4. **AI-Powered PR Descriptions**
   - Analyze commit history and changes
   - Generate comprehensive PR descriptions
   - Suggest reviewers based on code ownership

5. **Automated Testing Integration**
   - Trigger test runs from Code Reviewer
   - Block PRs with failing tests
   - Suggest additional test cases

## Resources

- Agent Definitions: `~/.claude/commands/`
- Coordination Files: `~/.claude/coordination/`
- Agent Registry: `~/.claude/agents.md`
- GitHub CLI Docs: https://cli.github.com/manual/

## Support

For issues or questions:
1. Check coordination logs: `~/.claude/coordination/history/`
2. Review agent definitions: `~/.claude/commands/`
3. Test agent manually: `/[agent-name] --help`
4. Update agents: `/agent-writer update [agent-name]`

---

**Generated:** 2025-10-17
**Version:** 1.0.0
**Author:** Claude Code Multi-Agent System
