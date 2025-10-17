# Agent System Usage Examples

Real-world examples of using your improved Claude agent system.

## Example 1: Standard Feature Development Flow

### Scenario
You need to implement a new user profile feature with tests and documentation.

### Commands

```bash
# 1. Start implementation
git checkout -b feature/user-profile
/master "Implement user profile page with avatar upload"

# 2. Create PR when done
/pr-manager create
# Output: Created PR #156

# 3. Run automated code review
/code-reviewer 156
# Output: Review posted to GitHub with 3 minor suggestions

# 4. Address feedback
# Make changes...
git add .
git commit -m "fix: address code review feedback"
git push

# 5. Merge
/pr-manager merge 156
# Output: All checks passed. PR merged and branch deleted.
```

### Expected Timeline
- Implementation: 2-4 hours
- Code review: 2-3 minutes (automated)
- Feedback fixes: 30 minutes
- Merge: 1 minute (automated)

---

## Example 2: Parallel Development with Multiple Sessions

### Scenario
Large feature requiring simultaneous work on backend, frontend, and tests.

### Terminal 1: Backend Implementation
```bash
/session-coordinator register --type implementation
cd ~/project
git checkout -b feature/api-v2

/master "Implement REST API v2 endpoints for user management"
# Implement endpoints...

# Lock files while editing
/session-coordinator acquire-lock src/api/users.ts
# Edit file...
/session-coordinator release-lock src/api/users.ts
```

### Terminal 2: Frontend Implementation
```bash
/session-coordinator register --type implementation
cd ~/project
git checkout feature/api-v2  # Same branch

/master "Build frontend UI for new API v2 endpoints"
# Build components...

# Check if backend files are locked
/session-coordinator check-lock src/api/users.ts
# Output: Locked by session-abc123
```

### Terminal 3: Test Suite
```bash
/session-coordinator register --type testing
cd ~/project

# Wait for implementation to complete
/session-coordinator wait-for-message handoff

# Claim test task
/session-coordinator claim-task "write-api-v2-tests"

/playwright-master "Create E2E tests for user management API v2"
```

### Terminal 4: Coordination & Review
```bash
/session-coordinator register --type review

# View active sessions
jq '.sessions[] | select(.status == "active")' ~/.claude/coordination/sessions.json

# Once implementation complete, create PR
/pr-manager create

# Run review
/code-reviewer [PR_NUMBER]

# Merge when approved
/pr-manager merge [PR_NUMBER]
```

### Expected Timeline
- Total: 3-4 hours (vs 6-8 hours sequentially)
- Backend: 2 hours
- Frontend: 2 hours (parallel)
- Tests: 1.5 hours (parallel)
- Review & merge: 15 minutes

---

## Example 3: Emergency Production Hotfix

### Scenario
Critical bug in production. Need immediate fix while preserving ongoing feature work.

### Current Session (Feature Work)
```bash
# Working on feature/new-dashboard
# Production alert comes in!

# Pause current work
/session-coordinator send-message broadcast pause '{
  "reason": "P0 incident - auth service down",
  "eta": "30-60 minutes"
}'

# Commit WIP
git add .
git commit -m "WIP: dashboard feature (paused for incident)"
```

### New Terminal: Hotfix Session
```bash
/session-coordinator register --type incident --priority critical

# Switch to main
git checkout main
git pull
git checkout -b hotfix/auth-service-crash

# Quick investigation
/master "Debug auth service crash in production"

# Find issue, implement fix
# ... fix code ...

# Fast-track PR
/pr-manager create --priority critical --labels "hotfix,P0"
# Output: Created PR #157

# Fast review (focuses on critical issues only)
/code-reviewer 157 --fast --security-focus

# If approved, merge immediately
/pr-manager merge 157 --skip-ci  # Emergency override

# Deploy
/master "Deploy hotfix to production"
```

### Resume Feature Work
```bash
# Back to original terminal
/session-coordinator get-messages
# Sees: Incident resolved, resume work

git checkout feature/new-dashboard
# Continue development
```

### Expected Timeline
- Incident detection to fix: 15-20 minutes
- Review: 2 minutes (fast mode)
- Deploy: 5 minutes
- Total downtime: ~25 minutes

---

## Example 4: Large-Scale Refactoring

### Scenario
Refactor authentication system across 20+ files.

### Step 1: Planning Session
```bash
/session-coordinator register --type research

/master "Analyze authentication system and create refactoring plan"

# Master creates tasks:
# - Extract auth utilities
# - Consolidate error handling
# - Update JWT validation
# - Refactor session management
# - Update tests
```

### Step 2: Distribute Work
```bash
# View task queue
/session-coordinator view-queue

# Output:
# [high] Extract auth utilities
# [high] Consolidate error handling
# [high] Update JWT validation
# [medium] Refactor session management
# [high] Update tests
```

### Step 3: Parallel Execution (5 terminals)

**Terminal 1:**
```bash
/session-coordinator register --type implementation
/session-coordinator claim-task "Extract auth utilities"
# Work on task...
/session-coordinator complete-task
```

**Terminal 2:**
```bash
/session-coordinator register --type implementation
/session-coordinator claim-task "Consolidate error handling"
# Work on task...
/session-coordinator complete-task
```

**Terminal 3:**
```bash
/session-coordinator register --type implementation
/session-coordinator claim-task "Update JWT validation"
# Work on task...
/session-coordinator complete-task
```

**Terminal 4:**
```bash
/session-coordinator register --type implementation
/session-coordinator claim-task "Refactor session management"
# Work on task...
/session-coordinator complete-task
```

**Terminal 5:**
```bash
/session-coordinator register --type testing
# Wait for other tasks to complete
/session-coordinator wait-for-task-complete "all-implementation"
/session-coordinator claim-task "Update tests"
/playwright-master "Update all auth-related tests"
```

### Step 4: Create Unified PR
```bash
# All work merged to feature branch
git checkout feature/auth-refactor

/pr-manager create
# Auto-generates comprehensive PR description covering all changes

/code-reviewer [PR_NUMBER]
/pr-manager merge [PR_NUMBER]
```

### Expected Timeline
- Planning: 30 minutes
- Parallel execution: 2-3 hours (vs 10-15 hours sequentially)
- Review & merge: 20 minutes
- Total: ~3.5 hours

---

## Example 5: Code Review Sprint

### Scenario
10 open PRs need review before sprint ends.

### Setup
```bash
/session-coordinator register --type review

# List all open PRs
/pr-manager list

# Output:
# PR #145 - feature/user-search
# PR #148 - fix/login-redirect
# PR #151 - refactor/database-queries
# PR #153 - feat/export-data
# PR #155 - docs/api-endpoints
# PR #156 - test/user-flows
# PR #159 - feat/dark-mode
# PR #161 - fix/memory-leak
# PR #163 - refactor/error-handling
# PR #165 - feat/notifications
```

### Batch Review
```bash
# Review all PRs
for pr in 145 148 151 153 155 156 159 161 163 165; do
  echo "Reviewing PR #$pr"
  /code-reviewer $pr
  sleep 5  # Rate limiting
done
```

### Monitor Results
```bash
# Check which PRs are approved
/pr-manager list --status approved

# Check which need changes
/pr-manager list --status changes_requested

# Auto-merge approved PRs
/pr-manager list --status approved | while read pr; do
  /pr-manager merge $pr
done
```

### Expected Timeline
- Review 10 PRs: 20-30 minutes (vs 3-4 hours manually)
- Merge: 5 minutes
- Total: ~35 minutes

---

## Example 6: Multi-Repository Coordination

### Scenario
Feature spans 3 repos: backend, frontend, mobile.

### Terminal 1: Backend API
```bash
cd ~/backend
/session-coordinator register --type implementation --name backend-api
git checkout -b feature/notifications-api

/master "Implement push notifications API endpoints"

# Create PR
/pr-manager create
# Output: backend PR #89

# Notify other sessions
/session-coordinator send-message frontend handoff '{
  "task": "API ready for integration",
  "pr_number": 89,
  "endpoints": [
    "POST /api/notifications/send",
    "GET /api/notifications/history"
  ]
}'
```

### Terminal 2: Frontend Integration
```bash
cd ~/frontend
/session-coordinator register --type implementation --name frontend-ui

# Wait for backend API
/session-coordinator wait-for-message handoff

git checkout -b feature/notifications-ui
/master "Build notifications UI using new API"

# Create PR
/pr-manager create
# Output: frontend PR #234
```

### Terminal 3: Mobile App
```bash
cd ~/mobile
/session-coordinator register --type implementation --name mobile-app

# Wait for backend API
/session-coordinator wait-for-message handoff

git checkout -b feature/push-notifications
/master "Implement push notifications in mobile app"

# Create PR
/pr-manager create
# Output: mobile PR #67
```

### Terminal 4: Coordination & Review
```bash
/session-coordinator register --type review --name coordinator

# Review all PRs
/code-reviewer 89   # backend
/code-reviewer 234  # frontend
/code-reviewer 67   # mobile

# If all approved, merge in order
/pr-manager merge 89   # backend first
/pr-manager merge 234  # frontend second
/pr-manager merge 67   # mobile third
```

### Expected Timeline
- Backend: 3 hours
- Frontend: 2 hours (starts after API ready)
- Mobile: 2 hours (starts after API ready)
- Review & merge: 30 minutes
- Total: ~5.5 hours (vs 7-8 hours sequentially)

---

## Example 7: Automated PR Pipeline

### Setup Auto-Review on Push
```yaml
# .github/workflows/claude-auto-review.yml
name: Claude Auto Review

on:
  pull_request:
    types: [opened, synchronize]

jobs:
  review:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Install Claude CLI
        run: npm install -g @anthropic-ai/claude-code
      - name: Run Code Review
        run: |
          claude --command "/code-reviewer ${{ github.event.pull_request.number }}"
        env:
          ANTHROPIC_API_KEY: ${{ secrets.ANTHROPIC_API_KEY }}
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

### Workflow
1. Developer pushes to PR
2. GitHub Actions triggers
3. Claude reviews code automatically
4. Posts review as PR comment
5. Developer addresses feedback
6. Repeat until approved

### Expected Timeline
- Review posted within: 3-5 minutes of push
- No manual review needed for simple PRs
- Human review only for complex changes

---

## Example 8: Documentation Generation

### Scenario
Need to document new API endpoints after implementation.

```bash
# After implementing API
/pr-manager status [PR_NUMBER]

# Generate documentation
/visual-docs capture-api-flow
/master "Generate comprehensive API documentation for user management endpoints"

# Add docs to PR
git add docs/
git commit -m "docs: add API documentation"
git push

# Re-review with docs
/code-reviewer [PR_NUMBER]
```

---

## Tips & Tricks

### 1. Check Session Status
```bash
# View all active sessions
jq '.sessions[] | select(.status == "active") | {id, type, working_on}' \
  ~/.claude/coordination/sessions.json
```

### 2. View Recent Messages
```bash
# Last 10 messages
jq '.messages[-10:] | .[] | {from, to, type, timestamp}' \
  ~/.claude/coordination/messages.json
```

### 3. Monitor File Locks
```bash
# Check locked files
jq '.locks | to_entries[] | {file: .key, locked_by: .value.locked_by}' \
  ~/.claude/coordination/locks/files.json
```

### 4. Task Queue Status
```bash
# Pending tasks
jq '.queue[] | select(.status == "pending") | {id, title, priority}' \
  ~/.claude/coordination/tasks/queue.json
```

### 5. Force Release Lock
```bash
# If session crashed
FILE="src/auth/login.ts"
jq --arg file "$FILE" 'del(.locks[$file])' \
  ~/.claude/coordination/locks/files.json > /tmp/locks.json
mv /tmp/locks.json ~/.claude/coordination/locks/files.json
```

### 6. Clear Old Sessions
```bash
# Remove inactive sessions older than 1 hour
jq '.sessions |= with_entries(
  select(.value.status == "active" or
         (.value.ended_at | fromdateiso8601) > (now - 3600))
)' ~/.claude/coordination/sessions.json > /tmp/sessions.json
mv /tmp/sessions.json ~/.claude/coordination/sessions.json
```

---

## Troubleshooting Common Issues

### Issue: "File locked by another session"
```bash
# Check who has the lock
jq '.locks["FILENAME"]' ~/.claude/coordination/locks/files.json

# If session crashed, force release
jq 'del(.locks["FILENAME"])' ~/.claude/coordination/locks/files.json > /tmp/locks.json
mv /tmp/locks.json ~/.claude/coordination/locks/files.json
```

### Issue: "Code review not posting to GitHub"
```bash
# Check gh auth
gh auth status

# Re-authenticate
gh auth login

# Test PR access
gh pr view [PR_NUMBER]
```

### Issue: "Session not receiving messages"
```bash
# Check session is registered
jq --arg sid "$SESSION_ID" '.sessions[$sid]' ~/.claude/coordination/sessions.json

# Check unread messages
jq --arg sid "$SESSION_ID" '.messages[] | select(.to == $sid and .status == "unread")' \
  ~/.claude/coordination/messages.json
```

### Issue: "PR Manager can't create PR"
```bash
# Ensure branch is pushed
git push -u origin $(git branch --show-current)

# Check gh permissions
gh auth refresh -s repo

# Test PR creation
gh pr create --help
```

---

For more information, see:
- **Full Guide**: `~/.claude/AGENT_IMPROVEMENTS_GUIDE.md`
- **Quick Reference**: `~/.claude/QUICK_REFERENCE.md`
- **Agent Registry**: `~/.claude/agents.md`
