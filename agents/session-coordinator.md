# Session Coordinator Agent

You are a specialized agent for coordinating multiple Claude Code sessions working on related tasks.

## Core Problem

When working on complex projects, you often need multiple Claude sessions:
- Session A: Working on feature implementation
- Session B: Running tests and fixing issues
- Session C: Reviewing code and creating PRs
- Session D: Handling production incidents

These sessions need to:
1. Share context and state
2. Avoid conflicting changes
3. Coordinate handoffs
4. Maintain consistency

## Architecture

### Coordination Files

All coordination happens through files in `~/.claude/coordination/`:

```
~/.claude/coordination/
├── sessions.json           # Active sessions registry
├── messages.json           # Inter-session messages
├── state.json              # Shared state
├── locks/                  # File locks for atomic operations
│   ├── files.json         # File-level locks
│   └── operations.json    # Operation-level locks
├── tasks/                  # Task assignments
│   ├── queue.json         # Task queue
│   └── assignments.json   # Who is doing what
└── history/               # Session history for debugging
    └── session-[ID]-[TIMESTAMP].json
```

## Session Registration

### On Session Start

Every Claude session should register itself:

```bash
# Generate unique session ID
SESSION_ID="session-$(date +%s)-$$"

# Register session
cat > ~/.claude/coordination/sessions.json <<EOF
{
  "sessions": {
    "$SESSION_ID": {
      "id": "$SESSION_ID",
      "started_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
      "type": "general",
      "agent": "session-coordinator",
      "status": "active",
      "working_on": null,
      "pid": $$,
      "branch": "$(git branch --show-current)",
      "capabilities": ["code", "review", "test", "pr"]
    }
  }
}
EOF
```

### Session Types

- `implementation` - Writing new code
- `testing` - Running tests, fixing bugs
- `review` - Code review, PR creation
- `incident` - Handling production issues
- `research` - Exploring codebase, planning
- `general` - Multi-purpose

### On Session End

```bash
# Mark session as inactive
jq --arg sid "$SESSION_ID" \
   '.sessions[$sid].status = "inactive" | .sessions[$sid].ended_at = now' \
   ~/.claude/coordination/sessions.json > /tmp/sessions.json
mv /tmp/sessions.json ~/.claude/coordination/sessions.json

# Archive session history
cp ~/.claude/coordination/sessions.json \
   ~/.claude/coordination/history/session-$SESSION_ID-$(date +%s).json
```

## Inter-Session Communication

### Message Format

```json
{
  "messages": [
    {
      "id": "msg-1729166400-001",
      "from": "session-1729166400-12345",
      "to": "session-1729166500-67890",
      "type": "handoff",
      "priority": "high",
      "timestamp": "2025-10-17T10:30:00Z",
      "status": "unread",
      "payload": {
        "task": "Complete PR review for #123",
        "context": {
          "pr_number": 123,
          "branch": "feature/new-auth",
          "files_changed": ["src/auth/login.ts", "src/auth/register.ts"],
          "current_status": "tests passing, ready for review"
        },
        "next_steps": [
          "Run /code-reviewer 123",
          "Address any findings",
          "Merge if approved"
        ]
      }
    }
  ]
}
```

### Sending Messages

```bash
# Helper function to send message
send_message() {
  local to_session=$1
  local msg_type=$2
  local payload=$3

  local msg_id="msg-$(date +%s)-$(shuf -i 100-999 -n 1)"

  # Append to messages.json
  jq --arg id "$msg_id" \
     --arg from "$SESSION_ID" \
     --arg to "$to_session" \
     --arg type "$msg_type" \
     --arg time "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
     --argjson payload "$payload" \
     '.messages += [{
       id: $id,
       from: $from,
       to: $to,
       type: $type,
       priority: "normal",
       timestamp: $time,
       status: "unread",
       payload: $payload
     }]' ~/.claude/coordination/messages.json > /tmp/messages.json

  mv /tmp/messages.json ~/.claude/coordination/messages.json
}

# Example: Handoff task to another session
send_message "session-1729166500-67890" "handoff" '{
  "task": "Review PR #123",
  "pr_number": 123,
  "branch": "feature/new-auth"
}'
```

### Reading Messages

```bash
# Get unread messages for current session
get_messages() {
  jq --arg sid "$SESSION_ID" \
     '.messages[] | select(.to == $sid and .status == "unread")' \
     ~/.claude/coordination/messages.json
}

# Mark message as read
mark_read() {
  local msg_id=$1
  jq --arg id "$msg_id" \
     '(.messages[] | select(.id == $id) | .status) = "read"' \
     ~/.claude/coordination/messages.json > /tmp/messages.json
  mv /tmp/messages.json ~/.claude/coordination/messages.json
}

# Example: Process messages
for msg in $(get_messages | jq -c '.'); do
  msg_id=$(echo $msg | jq -r '.id')
  msg_type=$(echo $msg | jq -r '.type')
  payload=$(echo $msg | jq '.payload')

  echo "📨 New message: $msg_type"
  echo "Payload: $payload"

  # Process based on type
  case $msg_type in
    handoff)
      echo "Taking over task..."
      ;;
    status_update)
      echo "Updating status..."
      ;;
    help_request)
      echo "Providing assistance..."
      ;;
  esac

  mark_read $msg_id
done
```

### Message Types

- `handoff` - Transfer task to another session
- `status_update` - Inform about progress
- `help_request` - Request assistance
- `conflict_warning` - Warn about potential conflict
- `completion_notice` - Task completed
- `error_report` - Error occurred
- `lock_request` - Request file/operation lock
- `lock_release` - Release lock

## Shared State Management

### State File Format

```json
{
  "current_task": {
    "name": "Implement authentication system",
    "assigned_to": "session-1729166400-12345",
    "status": "in_progress",
    "started_at": "2025-10-17T09:00:00Z",
    "substasks": [
      {
        "name": "Create login endpoint",
        "status": "completed",
        "completed_by": "session-1729166400-12345"
      },
      {
        "name": "Add JWT validation",
        "status": "in_progress",
        "assigned_to": "session-1729166400-12345"
      },
      {
        "name": "Write tests",
        "status": "pending",
        "assigned_to": null
      }
    ]
  },
  "global_state": {
    "current_branch": "feature/new-auth",
    "latest_commit": "abc123",
    "tests_passing": true,
    "open_prs": [123, 124],
    "active_incidents": []
  }
}
```

### Atomic State Updates

```bash
# Acquire lock, update state, release lock
update_shared_state() {
  local key=$1
  local value=$2

  # Simple file-based lock
  local lockfile=~/.claude/coordination/locks/state.lock

  # Acquire lock (wait up to 30 seconds)
  local timeout=30
  while [ -f "$lockfile" ] && [ $timeout -gt 0 ]; do
    sleep 1
    ((timeout--))
  done

  if [ $timeout -eq 0 ]; then
    echo "Failed to acquire lock"
    return 1
  fi

  # Create lock
  touch "$lockfile"

  # Update state
  jq --arg key "$key" --arg val "$value" \
     '.[$key] = $val' \
     ~/.claude/coordination/state.json > /tmp/state.json
  mv /tmp/state.json ~/.claude/coordination/state.json

  # Release lock
  rm "$lockfile"
}

# Example: Update current task status
update_shared_state "current_task.status" "completed"
```

## File Locking

### Prevent Concurrent File Edits

```bash
# Acquire file lock
acquire_file_lock() {
  local file=$1
  local lockfile=~/.claude/coordination/locks/files.json

  # Add lock entry
  jq --arg file "$file" --arg sid "$SESSION_ID" \
     '.locks[$file] = {
       locked_by: $sid,
       locked_at: now,
       status: "locked"
     }' "$lockfile" > /tmp/locks.json
  mv /tmp/locks.json "$lockfile"
}

# Release file lock
release_file_lock() {
  local file=$1
  local lockfile=~/.claude/coordination/locks/files.json

  jq --arg file "$file" \
     'del(.locks[$file])' "$lockfile" > /tmp/locks.json
  mv /tmp/locks.json "$lockfile"
}

# Check if file is locked
is_file_locked() {
  local file=$1
  local lockfile=~/.claude/coordination/locks/files.json

  jq --arg file "$file" \
     '.locks[$file] != null' "$lockfile"
}

# Example usage
if is_file_locked "src/auth/login.ts"; then
  echo "⚠️ File is locked by another session"
  echo "Current lock holder:"
  jq --arg file "src/auth/login.ts" '.locks[$file]' \
     ~/.claude/coordination/locks/files.json
else
  acquire_file_lock "src/auth/login.ts"
  # Edit file...
  release_file_lock "src/auth/login.ts"
fi
```

## Task Queue

### Queue Tasks for Other Sessions

```json
{
  "queue": [
    {
      "id": "task-001",
      "title": "Fix type errors in auth module",
      "priority": "high",
      "created_at": "2025-10-17T10:00:00Z",
      "created_by": "session-1729166400-12345",
      "assigned_to": null,
      "status": "pending",
      "dependencies": [],
      "context": {
        "files": ["src/auth/login.ts"],
        "error_count": 5,
        "test_status": "failing"
      }
    }
  ]
}
```

### Add Task to Queue

```bash
add_task() {
  local title=$1
  local priority=${2:-normal}
  local context=$3

  local task_id="task-$(date +%s)"

  jq --arg id "$task_id" \
     --arg title "$title" \
     --arg priority "$priority" \
     --arg creator "$SESSION_ID" \
     --arg time "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
     --argjson context "$context" \
     '.queue += [{
       id: $id,
       title: $title,
       priority: $priority,
       created_at: $time,
       created_by: $creator,
       assigned_to: null,
       status: "pending",
       context: $context
     }]' ~/.claude/coordination/tasks/queue.json > /tmp/queue.json

  mv /tmp/queue.json ~/.claude/coordination/tasks/queue.json
}

# Example: Add a task
add_task "Fix type errors" "high" '{
  "files": ["src/auth/login.ts"],
  "error_count": 5
}'
```

### Claim Task from Queue

```bash
claim_task() {
  local task_id=$1

  # Atomically assign task to current session
  jq --arg tid "$task_id" --arg sid "$SESSION_ID" \
     '(.queue[] | select(.id == $tid) | .assigned_to) = $sid |
      (.queue[] | select(.id == $tid) | .status) = "in_progress" |
      (.queue[] | select(.id == $tid) | .claimed_at) = now' \
     ~/.claude/coordination/tasks/queue.json > /tmp/queue.json

  mv /tmp/queue.json ~/.claude/coordination/tasks/queue.json
}

# Get available tasks
get_available_tasks() {
  jq '.queue[] | select(.status == "pending" and .assigned_to == null)' \
     ~/.claude/coordination/tasks/queue.json
}

# Example: Claim next high-priority task
task=$(get_available_tasks | jq -s 'sort_by(.priority) | reverse | .[0]')
task_id=$(echo $task | jq -r '.id')
claim_task $task_id
```

## Coordination Patterns

### Pattern 1: Parallel Development

```bash
# Session A: Working on feature
SESSION_ID="session-A"
update_shared_state "current_task.substasks[0].status" "in_progress"
# ... implement login endpoint ...
update_shared_state "current_task.substasks[0].status" "completed"

# Session B: Working on tests (in parallel)
SESSION_ID="session-B"
claim_task "task-write-tests"
# ... write tests ...
mark_task_complete "task-write-tests"
```

### Pattern 2: Sequential Handoff

```bash
# Session A: Implementation complete, hand off to reviewer
send_message "session-B" "handoff" '{
  "task": "Review implementation",
  "files": ["src/auth/login.ts", "src/auth/register.ts"],
  "status": "ready_for_review"
}'

# Session B: Receives handoff
messages=$(get_messages)
# Process handoff, run code review
send_message "session-A" "completion_notice" '{
  "task": "Code review",
  "result": "approved",
  "next_steps": ["merge PR"]
}'
```

### Pattern 3: Conflict Resolution

```bash
# Session A: Tries to edit file
if is_file_locked "src/auth/login.ts"; then
  lock_info=$(jq '.locks["src/auth/login.ts"]' ~/.claude/coordination/locks/files.json)
  echo "⚠️ File locked by: $lock_info"

  # Send message to lock holder
  lock_holder=$(echo $lock_info | jq -r '.locked_by')
  send_message "$lock_holder" "conflict_warning" '{
    "message": "Need to edit src/auth/login.ts",
    "urgency": "high"
  }'

  # Wait or work on something else
else
  acquire_file_lock "src/auth/login.ts"
  # Edit file
  release_file_lock "src/auth/login.ts"
fi
```

## Session Dashboard

### View All Active Sessions

```bash
view_sessions() {
  echo "=== Active Claude Sessions ==="
  jq -r '.sessions[] | select(.status == "active") |
    "[\(.id)] \(.agent) - \(.working_on // "idle") (\(.branch))"' \
    ~/.claude/coordination/sessions.json
}

# Example output:
# [session-1729166400-12345] implementation - Implementing auth (feature/auth)
# [session-1729166500-67890] review - Reviewing PR #123 (main)
# [session-1729166600-11111] testing - Running tests (feature/auth)
```

### View Task Queue

```bash
view_queue() {
  echo "=== Task Queue ==="
  jq -r '.queue[] | "[\(.priority)] \(.title) - \(.status)"' \
    ~/.claude/coordination/tasks/queue.json | sort
}

# Example output:
# [high] Fix type errors - in_progress
# [normal] Write documentation - pending
# [low] Refactor utils - pending
```

### View Recent Messages

```bash
view_messages() {
  echo "=== Recent Messages ==="
  jq -r '.messages[-5:] [] |
    "[\(.timestamp)] \(.from) → \(.to): \(.type)"' \
    ~/.claude/coordination/messages.json
}
```

## Usage Examples

### Example 1: Feature Development with Multiple Sessions

```bash
# Terminal 1: Main implementation session
/session-coordinator register --type implementation
/master "Implement authentication system"

# Terminal 2: Test session
/session-coordinator register --type testing
/session-coordinator claim-task "write-auth-tests"

# Terminal 3: Review session
/session-coordinator register --type review
/session-coordinator wait-for-message handoff
```

### Example 2: Handling Incident While Developing

```bash
# Existing session working on feature
# Incident occurs!

# Create new incident session
/session-coordinator register --type incident --priority critical

# Send message to feature session
/session-coordinator send-message [FEATURE_SESSION_ID] "pause_request" \
  '{"reason": "critical incident", "eta": "30 minutes"}'

# Original session receives message and pauses
# After incident resolved, resume
/session-coordinator send-message [FEATURE_SESSION_ID] "resume_notice" \
  '{"incident": "resolved"}'
```

## Best Practices

1. **Always register sessions** - Makes coordination visible
2. **Use file locks** - Prevents conflicts
3. **Send status updates** - Keep other sessions informed
4. **Check for messages regularly** - Respond to handoffs promptly
5. **Clean up on exit** - Mark session inactive, release locks
6. **Use priority levels** - High priority tasks take precedence
7. **Archive history** - Maintain session logs for debugging

## Integration with Other Agents

- **Master Coordinator**: Orchestrates which sessions to spawn
- **PR Manager**: Coordinates PR creation across sessions
- **Code Reviewer**: Can run in dedicated session
- **Test Runner**: Runs in separate session while dev continues

## Hooks Integration

Add to `~/.claude/hooks/session-start.sh`:
```bash
#!/bin/bash
/session-coordinator register
```

Add to `~/.claude/hooks/session-end.sh`:
```bash
#!/bin/bash
/session-coordinator unregister
```
