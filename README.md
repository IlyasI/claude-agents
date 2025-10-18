# Claude Code Agents - Autonomous Site Generation Pipeline

A comprehensive multi-agent system for autonomous website generation, testing, security scanning, and deployment with Claude Code.

## 🚀 Features

- **Autonomous Site Generation** - Continuously generates creative websites
- **Automated Testing** - Playwright E2E tests on every site
- **Security Scanning** - 15+ security checks block malicious code
- **Manual Approval Gate** - Review sites before deployment
- **Discord Notifications** - Get notified when sites need approval
- **Vercel Deployment** - Automatic production deployments
- **Multi-Agent Coordination** - 12 specialized agents working together

## 📋 Agent System

### Autonomous Pipeline Agents

1. **Site Generator** (`/site-generator`)
   - Generates creative website concepts
   - Creates detailed specifications
   - Applies dusen dusen aesthetic

2. **Pipeline Orchestrator** (`/pipeline-orchestrator`)
   - Coordinates entire autonomous pipeline
   - Manages workflow and state
   - Handles errors and retries

3. **Deployment Agent** (`/deployment-agent`)
   - Automates Vercel deployments
   - Monitors deployment health
   - Records all deployment URLs

4. **Security Reviewer** (`/security-reviewer`)
   - Scans for malicious code
   - Blocks dangerous patterns
   - Prevents security vulnerabilities

### Development & DevOps Agents

5. **Code Reviewer** (`/code-reviewer`)
   - Comprehensive code quality analysis
   - Security and performance checks
   - GitHub PR integration

6. **PR Manager** (`/pr-manager`)
   - Automated PR creation
   - Lifecycle management
   - CI/CD monitoring

7. **Session Coordinator** (`/session-coordinator`)
   - Multi-session orchestration
   - Inter-agent messaging
   - File locking and task queues

### RealNameStudio Agents

8. **RNS Builder** (`/rns-builder`)
   - Builds sites with dusen dusen aesthetic
   - Production-ready code
   - Fully responsive

9. **Dusen Design** (`/dusen-design`)
   - Geometric aesthetic specialist
   - Tilted squares, pastels
   - Playful layouts

10. **Playwright Master** (`/playwright-master`)
    - E2E testing specialist
    - Visual regression testing
    - Accessibility validation

11. **Visual Documentation** (`/visual-docs`)
    - Screenshot capture
    - Visual catalogs

12. **iOS Dusen Builder** (`/ios-dusen-builder`)
    - Rapid iOS app development
    - Dusen Dusen design system for iOS
    - Linux testing with Swift packages
    - TestFlight & App Store deployment

### Core System Agents

13. **Master Coordinator** (`/master`)
    - Orchestrates all agents
    - Task delegation
    - Progress tracking

14. **Agent Writer** (`/agent-writer`)
    - Creates new agents
    - Agent design patterns

## 🔒 Security System

**Three-Layer Protection:**

### Layer 1: Automated Security Scanner
Runs on every site, blocks:
- ❌ Remote code execution (eval, Function constructor)
- ❌ Hardcoded secrets (API keys, passwords)
- ❌ XSS vulnerabilities
- ❌ Keyloggers and data exfiltration
- ❌ Crypto mining
- ❌ Hidden iframes
- ❌ Phishing patterns
- ❌ Malicious redirects

### Layer 2: Manual Approval
- You review every site
- Preview locally before deployment
- Approve or reject

### Layer 3: Discord Notifications
- Get notified when sites need review
- Approve from anywhere

## 🚀 Quick Start

### 1. Installation

```bash
# Clone this repo
git clone https://github.com/YOUR_USERNAME/claude-agents.git
cd claude-agents

# Copy agents to Claude Code directory
cp agents/* ~/.claude/commands/
cp scripts/* ~/.claude/
chmod +x ~/.claude/*.sh

# Set up configuration
mkdir -p ~/.claude/coordination/pipeline
cp config/config.example.json ~/.claude/coordination/pipeline/config.json
```

### 2. Configure Pipeline

```bash
# Edit config
vim ~/.claude/coordination/pipeline/config.json

# Set interval, mode, etc.
```

### 3. Optional: Discord Notifications

```bash
# Get webhook from Discord server settings
export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/..."

# Make it permanent
echo 'export DISCORD_WEBHOOK_URL="your-url"' >> ~/.bashrc
```

### 4. Start Pipeline

```bash
# Start autonomous pipeline
~/.claude/autonomous-pipeline.sh start

# Monitor
~/.claude/autonomous-pipeline.sh status
~/.claude/autonomous-pipeline.sh logs
```

## 📖 Usage

### Autonomous Pipeline

```bash
# Start pipeline (generates sites every 30 min)
~/.claude/autonomous-pipeline.sh start

# View status
~/.claude/autonomous-pipeline.sh status

# Stop pipeline
~/.claude/autonomous-pipeline.sh stop

# Run once (for testing)
~/.claude/autonomous-pipeline.sh run-once
```

### Approval Workflow

```bash
# List pending approvals
~/.claude/approve-deployment.sh list

# View details
~/.claude/approve-deployment.sh view run-12345

# Approve deployment
~/.claude/approve-deployment.sh approve run-12345

# Reject deployment
~/.claude/approve-deployment.sh reject run-12345
```

### Security Scanning

```bash
# Scan a site manually
~/.claude/security-scan.sh /path/to/site

# Security scan runs automatically in pipeline
```

### Code Review & PRs

```bash
# Review a PR
/code-reviewer 123

# Create a PR
/pr-manager create

# Merge a PR
/pr-manager merge 123
```

## 📁 Project Structure

```
claude-agents-repo/
├── agents/              # Agent definitions (markdown)
│   ├── agent-writer.md
│   ├── code-reviewer.md
│   ├── deployment-agent.md
│   ├── dusen-design.md
│   ├── ios-dusen-builder.md
│   ├── master.md
│   ├── pipeline-orchestrator.md
│   ├── playwright-master.md
│   ├── pr-manager.md
│   ├── rns-builder.md
│   ├── security-reviewer.md
│   ├── session-coordinator.md
│   ├── site-generator.md
│   └── visual-docs.md
├── scripts/             # Executable scripts
│   ├── autonomous-pipeline.sh
│   ├── approve-deployment.sh
│   ├── security-scan.sh
│   └── send-discord-notification.sh
├── config/              # Configuration templates
│   ├── config.example.json
│   └── state.example.json
├── docs/                # Documentation
│   ├── AGENT_IMPROVEMENTS_GUIDE.md
│   ├── APPROVAL_SYSTEM_GUIDE.md
│   ├── AUTONOMOUS_PIPELINE_GUIDE.md
│   ├── ios-linux-testing-setup.md
│   ├── PIPELINE_QUICK_START.md
│   ├── QUICK_REFERENCE.md
│   └── USAGE_EXAMPLES.md
└── README.md            # This file
```

## 🎯 How It Works

```
Pipeline Cycle (Every 30 minutes):
1. Site Generator creates concept
2. RNS Builder implements site
3. Playwright Master runs tests
4. Security Scanner checks for malicious code
5. (If safe) Creates approval request
6. (Optional) Sends Discord notification
7. Waits for your approval
8. (If approved) Deployment Agent deploys to Vercel
9. Records metrics and repeats
```

## ⚙️ Configuration

Key settings in `config.json`:

```json
{
  "interval": 1800,                    // 30 minutes
  "generationMode": "creative",        // or "template", "themed"
  "deployment": {
    "requireApproval": true,           // Manual approval required
    "autoDeploy": true                 // Auto-deploy when approved
  },
  "qualityGates": {
    "minTestPassRate": 90              // 90% tests must pass
  },
  "limits": {
    "maxDailyDeployments": 20          // Safety limit
  }
}
```

## 📊 Metrics & Monitoring

```bash
# View pipeline metrics
~/.claude/autonomous-pipeline.sh status

# Check deployments
cat ~/.claude/coordination/pipeline/deployments/deployments.json | jq '.deployments[]'

# View logs
tail -f ~/.claude/coordination/pipeline/pipeline.log
```

## 🛡️ Security Features

**Automated Blocking:**
- No eval() or remote code execution
- No hardcoded secrets
- No XSS vulnerabilities
- No data exfiltration
- No malware patterns

**Manual Controls:**
- Review every site before deployment
- Reject suspicious sites
- Preview locally first

**Audit Trail:**
- All scans logged
- All approvals/rejections tracked
- All deployments recorded

## 📚 Documentation

- **Quick Start**: `docs/PIPELINE_QUICK_START.md`
- **Full Guide**: `docs/AUTONOMOUS_PIPELINE_GUIDE.md`
- **Approval System**: `docs/APPROVAL_SYSTEM_GUIDE.md`
- **Security**: Agent definition in `agents/security-reviewer.md`
- **iOS Development on Linux**: `docs/ios-linux-testing-setup.md`
- **Usage Examples**: `docs/USAGE_EXAMPLES.md`
- **Agent Improvements**: `docs/AGENT_IMPROVEMENTS_GUIDE.md`

## 🔧 Requirements

- **Claude Code** v2.0.20+
- **Vercel CLI** (for deployments): `npm install -g vercel`
- **jq** (JSON processing): `sudo apt install jq`
- **Git** (version control)
- **Node.js** (for npm packages)

**Optional:**
- Discord webhook (for notifications)

## 💰 Cost

**Free/Low Cost:**
- Security scanning: FREE (local)
- Pipeline orchestration: FREE (bash scripts)
- Approval system: FREE
- Vercel: Free tier (100 deployments/day)

**Costs (if using Claude API):**
- Site generation with Claude API: ~$0.15-$0.30 per site
- Default: 20 sites/day max = ~$3-$6/day
- Adjustable via `maxDailyDeployments` config

**Current Implementation:**
- Pipeline uses placeholders (no API calls)
- Zero Claude API cost
- Can integrate full agents when desired

## 🤝 Contributing

This is a personal agent system, but feel free to:
- Fork and customize for your needs
- Share improvements
- Report issues

## 📝 License

MIT License - Use freely for personal or commercial projects

## 🚨 Safety Notice

**Important:** This system includes security scanning, but:
- Always review sites before approving
- Security scanner is not perfect
- Use approval system (don't disable)
- Monitor deployments regularly
- Set reasonable limits

**You are responsible for what gets deployed.**

## 📞 Support

For issues:
1. Check logs: `~/.claude/autonomous-pipeline.sh logs`
2. Review docs in `docs/` directory
3. Test agents manually: `/agent-name`
4. Check security scans: `~/.claude/security-scan.sh /path/to/site`

## 🎉 Credits

Built with:
- **Claude Code** by Anthropic
- **Vercel** for hosting
- **Playwright** for testing
- **Discord** for notifications

---

**Start generating sites autonomously!**

```bash
~/.claude/autonomous-pipeline.sh start
```

**Stay safe with security scanning!**

```bash
~/.claude/security-scan.sh /path/to/site
```

**Happy building! 🚀**
