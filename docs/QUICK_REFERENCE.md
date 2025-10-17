# Claude Agents - Quick Reference Card

## Common Workflows

### Create & Merge a PR
```bash
/pr-manager create              # Create PR from current branch
/code-reviewer [PR_NUMBER]      # Review the PR
/pr-manager merge [PR_NUMBER]   # Merge if approved
```

### Parallel Development
```bash
# Terminal 1: Implementation
/session-coordinator register --type implementation
/master "Build user dashboard"

# Terminal 2: Testing
/session-coordinator register --type testing
/playwright-master "Test dashboard components"

# Terminal 3: Review
/session-coordinator register --type review
```

### Emergency Hotfix
```bash
/session-coordinator register --type incident --priority critical
git checkout -b hotfix/critical-bug
# Fix bug...
/pr-manager create --priority critical
/code-reviewer [PR] --fast
/pr-manager merge [PR]
```

## Agent Commands

| Agent | Command | Use Case |
|-------|---------|----------|
| Master | `/master "task"` | Orchestrate complex tasks |
| Code Reviewer | `/code-reviewer [PR]` | Review code quality |
| PR Manager | `/pr-manager create` | Create/manage PRs |
| Session Coordinator | `/session-coordinator register` | Multi-session work |
| Agent Writer | `/agent-writer "description"` | Create new agents |
| Playwright Master | `/playwright-master "test spec"` | E2E testing |
| RNS Builder | `/rns-builder` | Build frontend components |
| Dusen Design | `/dusen-design` | Geometric UI design |

## Session Coordination

### Register Session
```bash
/session-coordinator register --type [implementation|testing|review|incident]
```

### Send Message
```bash
/session-coordinator send-message [SESSION_ID] [TYPE] '{...}'
```

### Acquire File Lock
```bash
/session-coordinator acquire-lock [FILE_PATH]
# Edit file...
/session-coordinator release-lock [FILE_PATH]
```

### Task Queue
```bash
/session-coordinator add-task "Task description" [high|normal|low]
/session-coordinator claim-task [TASK_ID]
/session-coordinator complete-task [TASK_ID]
```

## PR Management

### Create PR
```bash
/pr-manager create
# Auto-generates title, description, labels
```

### Check PR Status
```bash
/pr-manager status [PR_NUMBER]
/pr-manager list
```

### Merge PR
```bash
/pr-manager merge [PR_NUMBER]
# Verifies checks, reviews, conflicts
```

## Code Review

### Full Review
```bash
/code-reviewer [PR_NUMBER]
# Posts detailed review to GitHub
```

### Fast Review (hotfix)
```bash
/code-reviewer [PR_NUMBER] --fast
```

### Security Audit
```bash
/code-reviewer [PR_NUMBER] --security-focus
```

## Coordination Files

```
~/.claude/coordination/
├── sessions.json          # Active sessions
├── messages.json          # Inter-session messages
├── state.json            # Shared state
├── locks/files.json      # File locks
└── tasks/queue.json      # Task queue
```

## Quick Checks

### View Active Sessions
```bash
jq '.sessions[] | select(.status == "active")' ~/.claude/coordination/sessions.json
```

### View Message Queue
```bash
jq '.messages[] | select(.status == "unread")' ~/.claude/coordination/messages.json
```

### View Task Queue
```bash
jq '.queue[] | select(.status == "pending")' ~/.claude/coordination/tasks/queue.json
```

### Check File Locks
```bash
jq '.locks' ~/.claude/coordination/locks/files.json
```

## GitHub CLI Integration

### PR Operations
```bash
gh pr create --title "..." --body "..."
gh pr view [PR_NUMBER]
gh pr checks [PR_NUMBER]
gh pr review [PR_NUMBER] --approve
gh pr merge [PR_NUMBER] --squash --delete-branch
```

### Review Comments
```bash
gh pr review [PR_NUMBER] --comment --body "..."
gh pr comment [PR_NUMBER] --body "..."
```

## Troubleshooting

### Session Not Communicating
```bash
cat ~/.claude/coordination/sessions.json
cat ~/.claude/coordination/messages.json
```

### File Lock Stuck
```bash
# View locks
cat ~/.claude/coordination/locks/files.json

# Force release (if session crashed)
jq 'del(.locks["FILE_PATH"])' ~/.claude/coordination/locks/files.json > /tmp/locks.json
mv /tmp/locks.json ~/.claude/coordination/locks/files.json
```

### Code Review Not Posting
```bash
# Check gh auth
gh auth status

# Re-authenticate
gh auth login
```

## Best Practices

1. **Always register sessions**: `/session-coordinator register`
2. **Use file locks for edits**: Prevent conflicts
3. **Run code review before merge**: `/code-reviewer [PR]`
4. **Let PR Manager generate descriptions**: More comprehensive
5. **Check messages regularly**: Stay coordinated
6. **Clean up on exit**: `/session-coordinator unregister`

## Example: Full Feature Flow

```bash
# 1. Start feature (Terminal 1)
git checkout -b feature/new-api
/session-coordinator register --type implementation
/master "Implement REST API for user management"

# 2. Start tests (Terminal 2)
/session-coordinator register --type testing
/session-coordinator claim-task "write-api-tests"

# 3. Create PR (Terminal 1 after implementation)
/pr-manager create
# Returns: PR #123 created

# 4. Review (Terminal 3 or Terminal 1)
/code-reviewer 123

# 5. Address feedback (Terminal 1)
# Make fixes...
git push

# 6. Re-review (Terminal 3)
/code-reviewer 123

# 7. Merge (Terminal 3 or Terminal 1)
/pr-manager merge 123

# 8. Clean up (All terminals)
/session-coordinator unregister
```

---

**Full Documentation**: `~/.claude/AGENT_IMPROVEMENTS_GUIDE.md`
**Agent Registry**: `~/.claude/agents.md`
**Agent Definitions**: `~/.claude/commands/`
