# Autonomous Site Generation Pipeline - Complete Guide

This guide explains how to use the autonomous pipeline that continuously generates, tests, and deploys RealNameStudio sites.

## Overview

The autonomous pipeline runs in the background, automatically:
1. **Generating** creative website concepts
2. **Building** sites with dusen dusen aesthetic
3. **Testing** with Playwright for quality assurance
4. **Deploying** to Vercel for production hosting
5. **Monitoring** success rates and performance

## Quick Start

### 1. Prerequisites

```bash
# Install Vercel CLI (for deployments)
npm install -g vercel

# Login to Vercel (one-time setup)
vercel login

# Set Vercel token (optional, for autonomous operation)
export VERCEL_TOKEN="your-token-here"
```

### 2. Start the Pipeline

```bash
# Start autonomous pipeline in background
~/.claude/autonomous-pipeline.sh start

# View status
~/.claude/autonomous-pipeline.sh status

# Watch logs in real-time
~/.claude/autonomous-pipeline.sh logs
```

### 3. Stop the Pipeline

```bash
# Stop the pipeline
~/.claude/autonomous-pipeline.sh stop
```

## Pipeline Architecture

```
┌──────────────────────────────────────────────────────────┐
│                   Pipeline Orchestrator                  │
│         Coordinates all agents and manages flow          │
└────────────────────┬─────────────────────────────────────┘
                     │
        ┌────────────┼────────────┬───────────┐
        ▼            ▼            ▼           ▼
   ┌─────────┐  ┌────────┐  ┌─────────┐  ┌──────────┐
   │  Site   │  │  RNS   │  │Playwright│  │Deployment│
   │Generator│  │Builder │  │ Master  │  │  Agent   │
   └─────────┘  └────────┘  └─────────┘  └──────────┘
        │            │           │            │
        └────────────┴───────────┴────────────┘
                     │
              Vercel Production
                ↓
         🌐 Live Websites
```

## Agents

### 1. Site Generator (`/site-generator`)

**Purpose**: Generate creative website concepts

**What it does**:
- Brainstorms unique site ideas (landing pages, tools, apps)
- Creates detailed specifications with dusen dusen aesthetic
- Defines components, features, and interactions
- Outputs JSON specs for RNS Builder

**Example generation**:
- Wellness Timer (pomodoro + breathing exercises)
- Color Spark (palette generator)
- Task Tiles (geometric to-do list)

### 2. RNS Builder (`/rns-builder`)

**Purpose**: Build sites from specifications

**What it does**:
- Implements sites using RealNameStudio framework
- Applies dusen dusen geometric aesthetic (tilted squares, pastels)
- Creates responsive, accessible components
- Generates production-ready code

### 3. Playwright Master (`/playwright-master`)

**Purpose**: Comprehensive testing

**What it does**:
- Tests all functionality and interactions
- Validates responsive design (mobile, tablet, desktop)
- Checks accessibility (WCAG AA)
- Captures screenshots for documentation
- Ensures 90%+ test pass rate before deployment

### 4. Deployment Agent (`/deployment-agent`)

**Purpose**: Deploy to Vercel

**What it does**:
- Verifies build and tests pass
- Deploys to Vercel using CLI
- Monitors deployment health
- Records deployment URLs and metrics
- Handles errors and rollbacks

### 5. Pipeline Orchestrator (`/pipeline-orchestrator`)

**Purpose**: Coordinate the entire flow

**What it does**:
- Manages pipeline state (running/paused)
- Coordinates agent workflow
- Tracks metrics (success rate, duration)
- Handles errors and retries
- Schedules next generation

## Pipeline Flow

### Complete Cycle

```
1. IDLE
   ↓
2. GENERATE SPEC (Site Generator)
   - Creates website concept
   - Outputs specification JSON
   ↓
3. BUILD SITE (RNS Builder)
   - Implements from spec
   - Creates HTML/CSS/JS
   - Applies dusen dusen style
   ↓
4. RUN TESTS (Playwright Master)
   - Tests all functionality
   - Validates responsiveness
   - Checks accessibility
   - Must pass 90%+ to continue
   ↓
5. DEPLOY (Deployment Agent)
   - Deploys to Vercel
   - Verifies deployment
   - Records URL
   ↓
6. RECORD METRICS
   - Logs success/failure
   - Updates statistics
   ↓
7. SLEEP (30 min default)
   ↓
8. REPEAT from step 2
```

### Timing

- **Generation**: ~2-5 minutes
- **Build**: ~3-10 minutes
- **Tests**: ~2-5 minutes
- **Deployment**: ~1-3 minutes
- **Total cycle**: ~10-25 minutes
- **Sleep interval**: 30 minutes (configurable)

## Configuration

### Config File

Location: `~/.claude/coordination/pipeline/config.json`

```json
{
  "enabled": true,
  "interval": 1800,
  "description": "Run every 30 minutes (1800 seconds)",

  "generationMode": "creative",
  "options": ["creative", "template", "themed"],

  "qualityGates": {
    "minTestPassRate": 90,
    "requireAccessibility": true,
    "requireResponsive": true
  },

  "deployment": {
    "autoDeploy": true,
    "environment": "production"
  },

  "limits": {
    "maxConcurrentRuns": 1,
    "maxDailyDeployments": 20,
    "maxRetries": 3
  }
}
```

### Changing Settings

```bash
# Edit config file
vim ~/.claude/coordination/pipeline/config.json

# Change interval (in seconds)
# 1800 = 30 min
# 3600 = 1 hour
# 900 = 15 min

# Change generation mode
# "creative" - completely new ideas
# "template" - variations of proven concepts
# "themed" - sites around specific themes
```

## Commands

### Pipeline Control

```bash
# Start pipeline (runs continuously in background)
~/.claude/autonomous-pipeline.sh start

# Stop pipeline
~/.claude/autonomous-pipeline.sh stop

# Restart pipeline
~/.claude/autonomous-pipeline.sh restart

# Run single cycle (for testing)
~/.claude/autonomous-pipeline.sh run-once

# View status and metrics
~/.claude/autonomous-pipeline.sh status

# Watch logs in real-time
~/.claude/autonomous-pipeline.sh logs
```

### Agent Commands

```bash
# Generate a site manually
/site-generator

# Build a site from spec
/rns-builder --spec="path/to/spec.json"

# Run tests on a site
/playwright-master

# Deploy a site
/deployment-agent deploy /path/to/site

# Orchestrate full pipeline
/pipeline-orchestrator run-once
```

## Monitoring

### View Pipeline Status

```bash
~/.claude/autonomous-pipeline.sh status
```

Output:
```
╔════════════════════════════════════════════════════════╗
║    RealNameStudio Autonomous Pipeline Status          ║
╚════════════════════════════════════════════════════════╝

Status: Running (PID: 12345)

Metrics:
  Total Runs: 24
  Successful: 21
  Failed: 3
  Last Run: 2025-10-17T18:45:00Z

Configuration:
  Interval: 30 minutes
  Mode: creative
  Auto-deploy: true

Recent Deployments:
  - 2025-10-17T18:45:00Z | wellness-timer | https://...vercel.app
  - 2025-10-17T18:15:00Z | color-spark | https://...vercel.app
```

### View Logs

```bash
# Tail logs
~/.claude/autonomous-pipeline.sh logs

# View log file directly
cat ~/.claude/coordination/pipeline/pipeline.log
```

### Check Deployments

```bash
# View deployment history
cat ~/.claude/coordination/pipeline/deployments/deployments.json | jq '.deployments[]'

# Count successful deployments
cat ~/.claude/coordination/pipeline/deployments/deployments.json | \
  jq '.deployments | length'

# Get latest deployment URL
cat ~/.claude/coordination/pipeline/deployments/deployments.json | \
  jq -r '.deployments[-1].url'
```

## Troubleshooting

### Pipeline Won't Start

**Issue**: Pipeline fails to start

**Solutions**:
```bash
# Check if already running
~/.claude/autonomous-pipeline.sh status

# Check PID file
cat ~/.claude/coordination/pipeline/pipeline.pid

# Remove stale PID file
rm ~/.claude/coordination/pipeline/pipeline.pid

# Try starting again
~/.claude/autonomous-pipeline.sh start
```

### Deployments Failing

**Issue**: Sites build and test but deployment fails

**Solutions**:
```bash
# Check Vercel CLI is installed
vercel --version

# If not installed
npm install -g vercel

# Login to Vercel
vercel login

# Set token for autonomous operation
export VERCEL_TOKEN="your-token"
# Add to ~/.bashrc or ~/.zshrc for persistence
```

### Tests Failing

**Issue**: Tests consistently below 90% threshold

**Solutions**:
- Lower quality threshold temporarily in config.json
- Check Playwright is installed: `npx playwright --version`
- Install Playwright browsers: `npx playwright install`
- Review test failures in logs

### High Failure Rate

**Issue**: Many pipeline runs failing

**Solutions**:
```bash
# Check error logs
grep "❌" ~/.claude/coordination/pipeline/pipeline.log

# Review failed runs
ls ~/.claude/coordination/pipeline/runs/ | \
  xargs -I {} sh -c 'jq ". | select(.status == \"failed\")" ~/.claude/coordination/pipeline/runs/{}'

# Temporarily pause pipeline
~/.claude/autonomous-pipeline.sh stop

# Fix issues, then restart
~/.claude/autonomous-pipeline.sh start
```

## Advanced Usage

### Running as System Service

Create systemd service:

```bash
# Create service file
sudo vim /etc/systemd/system/claude-pipeline.service
```

```ini
[Unit]
Description=Claude Autonomous Pipeline
After=network.target

[Service]
Type=simple
User=your-username
Environment="VERCEL_TOKEN=your-token"
ExecStart=/home/your-username/.claude/autonomous-pipeline.sh start
ExecStop=/home/your-username/.claude/autonomous-pipeline.sh stop
Restart=always

[Install]
WantedBy=multi-user.target
```

```bash
# Enable and start
sudo systemctl enable claude-pipeline
sudo systemctl start claude-pipeline

# Check status
sudo systemctl status claude-pipeline

# View logs
sudo journalctl -u claude-pipeline -f
```

### Custom Site Types

Create custom generation templates:

```bash
# Edit site generator to add new types
vim ~/.claude/commands/site-generator.md

# Add new site type to generation logic
# Example: "e-commerce-template", "blog-template", "portfolio-template"
```

### Deployment Hooks

Add post-deployment actions:

```bash
# Edit deployment agent
vim ~/.claude/commands/deployment-agent.md

# Add custom post-deployment steps:
# - Send notifications (Slack, Discord, email)
# - Update external services
# - Trigger additional workflows
```

### Metrics and Analytics

Track pipeline performance:

```bash
# Calculate success rate
total=$(jq '.totalRuns' ~/.claude/coordination/pipeline/state.json)
success=$(jq '.successfulRuns' ~/.claude/coordination/pipeline/state.json)
rate=$(echo "scale=2; $success / $total * 100" | bc)
echo "Success Rate: ${rate}%"

# Average deployments per day
days=$(( ($(date +%s) - $(date -d "7 days ago" +%s)) / 86400 ))
deploys=$(jq '.deployments | length' ~/.claude/coordination/pipeline/deployments/deployments.json)
avg=$(echo "scale=2; $deploys / $days" | bc)
echo "Avg Deployments/Day: $avg"
```

## File Locations

```
~/.claude/
├── autonomous-pipeline.sh          # Main pipeline runner script
├── commands/
│   ├── site-generator.md           # Site Generator agent
│   ├── deployment-agent.md         # Deployment Agent
│   └── pipeline-orchestrator.md    # Pipeline Orchestrator
└── coordination/
    └── pipeline/
        ├── config.json              # Pipeline configuration
        ├── state.json               # Current state & metrics
        ├── pipeline.log             # Execution logs
        ├── site-specs/              # Generated specifications
        ├── sites/                   # Built sites
        ├── runs/                    # Run records
        └── deployments/
            └── deployments.json     # Deployment history
```

## Best Practices

1. **Monitor Regularly** - Check logs and metrics daily
2. **Respect Quotas** - Be mindful of Vercel deployment limits
3. **Tune Interval** - Adjust based on your needs (30min default is safe)
4. **Review Failures** - Learn from failed runs to improve
5. **Backup Configs** - Keep your config.json backed up
6. **Set Vercel Token** - For unattended operation
7. **Log Rotation** - Periodically clean old logs

## FAQ

**Q: How many sites will be deployed per day?**
A: With default 30min interval and ~90% success rate: ~43 sites/day (max 20 configured)

**Q: Can I run multiple pipelines?**
A: No, the system enforces one pipeline at a time

**Q: Do I need to babysit it?**
A: No! It runs autonomously. Just check in occasionally to monitor.

**Q: What if Vercel quota is exceeded?**
A: Pipeline automatically pauses and logs a warning

**Q: Can I customize site types?**
A: Yes! Edit the Site Generator agent to add custom templates

**Q: Are the sites production-ready?**
A: Yes! All sites pass quality gates before deployment

**Q: How do I stop wasting Vercel quota?**
A: Adjust interval or set maxDailyDeployments in config.json

## Examples

### Generate One Site Manually

```bash
# Just run one cycle
~/.claude/autonomous-pipeline.sh run-once
```

### Change to Hourly Generation

```bash
# Edit config
vim ~/.claude/coordination/pipeline/config.json

# Change interval to 3600 (1 hour)
{
  "interval": 3600,
  ...
}

# Restart pipeline
~/.claude/autonomous-pipeline.sh restart
```

### Pause for Maintenance

```bash
# Stop pipeline
~/.claude/autonomous-pipeline.sh stop

# Do maintenance...

# Resume
~/.claude/autonomous-pipeline.sh start
```

---

## Support

For issues:
1. Check logs: `~/.claude/autonomous-pipeline.sh logs`
2. Review failed runs: `ls ~/.claude/coordination/pipeline/runs/`
3. Check agent definitions: `~/.claude/commands/`
4. Verify Vercel CLI: `vercel --version`

**Status**: ✅ Ready to generate sites autonomously 24/7!
