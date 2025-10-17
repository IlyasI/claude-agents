# Installation Guide

Complete setup instructions for the Claude Agents system.

## Prerequisites

### Required
- **Claude Code** v2.0.20 or higher
- **Bash** 4.0+
- **jq** (JSON processor)
- **Git**

### Optional
- **Vercel CLI** (for deployments)
- **Discord Webhook** (for notifications)
- **Node.js** (for npm packages)

## Step-by-Step Installation

### 1. Install Prerequisites

**On Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install jq git curl
```

**On macOS:**
```bash
brew install jq git
```

**Install Vercel CLI (optional but recommended):**
```bash
npm install -g vercel
vercel login
```

### 2. Clone Repository

```bash
cd ~
git clone https://github.com/YOUR_USERNAME/claude-agents.git
cd claude-agents
```

### 3. Install Agents

```bash
# Create Claude Code directories if they don't exist
mkdir -p ~/.claude/commands
mkdir -p ~/.claude/coordination/pipeline

# Copy all agents
cp agents/* ~/.claude/commands/

# Copy scripts
cp scripts/* ~/.claude/
chmod +x ~/.claude/*.sh

# Copy configuration
cp config/config.example.json ~/.claude/coordination/pipeline/config.json

# Copy documentation
cp -r docs/ ~/.claude/
```

### 4. Set Up Coordination Infrastructure

```bash
# Create all required directories
mkdir -p ~/.claude/coordination/pipeline/{site-specs,sites,runs,deployments,pending-approvals,approved,rejected,completed-approvals,locks,tasks,history,reviews,archive}

# Initialize state files
cat > ~/.claude/coordination/pipeline/state.json <<EOF
{
  "status": "paused",
  "lastRun": null,
  "nextRun": null,
  "totalRuns": 0,
  "successfulRuns": 0,
  "failedRuns": 0
}
EOF

cat > ~/.claude/coordination/pipeline/deployments/deployments.json <<EOF
{
  "deployments": []
}
EOF

cat > ~/.claude/coordination/pipeline/locks/files.json <<EOF
{
  "locks": {}
}
EOF

cat > ~/.claude/coordination/pipeline/tasks/queue.json <<EOF
{
  "queue": []
}
EOF

cat > ~/.claude/coordination/sessions.json <<EOF
{
  "sessions": {}
}
EOF

cat > ~/.claude/coordination/messages.json <<EOF
{
  "messages": []
}
EOF
```

### 5. Configure Pipeline (Optional)

```bash
# Edit configuration
vim ~/.claude/coordination/pipeline/config.json

# Key settings:
# - interval: How often to generate sites (default: 1800 seconds = 30 min)
# - generationMode: "creative", "template", or "themed"
# - requireApproval: true (recommended) or false
# - maxDailyDeployments: Safety limit (default: 20)
```

### 6. Set Up Discord Notifications (Optional)

```bash
# Get webhook URL from Discord:
# Server Settings → Integrations → Webhooks → New Webhook

# Set environment variable
export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/YOUR_WEBHOOK_URL"

# Make it permanent
echo 'export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/YOUR_WEBHOOK_URL"' >> ~/.bashrc
source ~/.bashrc
```

### 7. Set Up Vercel Token (Optional)

```bash
# For autonomous deployments, set token
export VERCEL_TOKEN="your-vercel-token"

# Make it permanent
echo 'export VERCEL_TOKEN="your-token"' >> ~/.bashrc
source ~/.bashrc

# Or just use interactive login
vercel login
```

### 8. Update Agent Registry

```bash
# Update agents.md to reflect installed agents
cat >> ~/.claude/agents.md <<EOF

### Autonomous Pipeline Agents (Installed $(date +%Y-%m-%d))

- Site Generator: /site-generator
- Deployment Agent: /deployment-agent
- Pipeline Orchestrator: /pipeline-orchestrator
- Security Reviewer: /security-reviewer

### Development Agents

- Code Reviewer: /code-reviewer
- PR Manager: /pr-manager
- Session Coordinator: /session-coordinator
EOF
```

## Verification

### Test Installation

```bash
# 1. Verify scripts are executable
ls -l ~/.claude/*.sh

# 2. Test security scanner
~/.claude/security-scan.sh /tmp

# 3. Test approval tool
~/.claude/approve-deployment.sh list

# 4. Check pipeline status
~/.claude/autonomous-pipeline.sh status

# 5. Verify agents are accessible
ls ~/.claude/commands/
```

### Run Test Cycle

```bash
# Run one pipeline cycle (doesn't auto-repeat)
~/.claude/autonomous-pipeline.sh run-once

# Check logs
tail -20 ~/.claude/coordination/pipeline/pipeline.log

# Check if site was generated
ls ~/.claude/coordination/pipeline/sites/
```

## Start Using

### Option 1: Start Autonomous Pipeline

```bash
# Start the pipeline (runs continuously)
~/.claude/autonomous-pipeline.sh start

# Monitor logs
~/.claude/autonomous-pipeline.sh logs
```

### Option 2: Use Agents Manually

```bash
# In Claude Code, invoke agents:
/site-generator
/code-reviewer 123
/pr-manager create
```

## Troubleshooting

### "Command not found"

```bash
# Make sure scripts are executable
chmod +x ~/.claude/*.sh

# Check PATH includes scripts
echo $PATH
```

### "jq: command not found"

```bash
# Install jq
sudo apt install jq  # Ubuntu/Debian
brew install jq      # macOS
```

### "Pipeline won't start"

```bash
# Check for stale PID file
rm ~/.claude/coordination/pipeline/pipeline.pid

# Check logs
cat ~/.claude/coordination/pipeline/pipeline.log

# Verify config is valid JSON
jq '.' ~/.claude/coordination/pipeline/config.json
```

### "Discord notifications not working"

```bash
# Verify webhook URL is set
echo $DISCORD_WEBHOOK_URL

# Test manually
~/.claude/send-discord-notification.sh \
  "test-run" "Test Site" "Testing" "http://test.com" "100%"
```

### "Vercel deployments failing"

```bash
# Check Vercel CLI is installed
vercel --version

# Re-authenticate
vercel login

# Check token
echo $VERCEL_TOKEN
```

## Uninstallation

```bash
# Stop pipeline if running
~/.claude/autonomous-pipeline.sh stop

# Remove installed files
rm -rf ~/.claude/commands/{site-generator,deployment-agent,pipeline-orchestrator,security-reviewer,code-reviewer,pr-manager,session-coordinator}.md
rm ~/.claude/{autonomous-pipeline,approve-deployment,security-scan,send-discord-notification}.sh
rm -rf ~/.claude/coordination/pipeline

# Remove from agents.md (manual edit)
vim ~/.claude/agents.md
```

## Next Steps

1. **Read Documentation**: Check `docs/` for detailed guides
2. **Start Pipeline**: Run `~/.claude/autonomous-pipeline.sh start`
3. **Monitor**: Watch logs and approve deployments
4. **Customize**: Edit agents and config to your needs

## Support

For issues:
- Check `docs/` directory
- Review logs in `~/.claude/coordination/pipeline/pipeline.log`
- Test components individually
- Verify prerequisites are installed

---

**Installation complete! Start generating sites:**

```bash
~/.claude/autonomous-pipeline.sh start
```
