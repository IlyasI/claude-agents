# Deployment Approval System Guide

The autonomous pipeline now includes a manual approval gate before deploying sites to Vercel. This prevents unexpected deployments and gives you full control.

## How It Works

```
Pipeline generates & tests site
         ↓
   Creates approval request
         ↓
   Sends Discord notification (optional)
         ↓
   ⏸️  WAITS for your approval
         ↓
   You review and approve/reject
         ↓
   Pipeline deploys (if approved)
```

## Setup

### 1. Enable Approval Gate (Already Enabled)

The approval system is enabled by default in `config.json`:

```json
{
  "deployment": {
    "requireApproval": true
  }
}
```

### 2. Optional: Set Up Discord Notifications

Get notified in Discord when sites need approval:

```bash
# Get a Discord webhook URL:
# 1. Go to your Discord server
# 2. Server Settings → Integrations → Webhooks
# 3. Create webhook, copy URL

# Set the webhook URL
export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/your-webhook-url"

# Make it permanent (add to ~/.bashrc or ~/.zshrc)
echo 'export DISCORD_WEBHOOK_URL="https://discord.com/api/webhooks/your-webhook-url"' >> ~/.bashrc
```

## Usage

### When Pipeline Creates a Site

You'll see in logs:
```
[2025-10-17 18:30:45] ⏸️  Stage 4/5: Requesting deployment approval...
[2025-10-17 18:30:45] 📬 Approval request created: run-1729188645
[2025-10-17 18:30:45]    Site: wellness-timer
[2025-10-17 18:30:45]    Review: ~/.claude/approve-deployment.sh view run-1729188645
[2025-10-17 18:30:45] 📱 Sending Discord notification...
[2025-10-17 18:30:45] ✅ Discord notification sent successfully
```

**If Discord is configured**, you'll receive a notification with:
- Site name
- Description
- Test results
- Preview link
- Commands to approve/reject

### Review Pending Approvals

```bash
# List all pending approvals
~/.claude/approve-deployment.sh list
```

Output:
```
╔════════════════════════════════════════════╗
║    Pending Deployment Approvals            ║
╚════════════════════════════════════════════╝

═══════════════════════════════════════════
Run ID: run-1729188645
Site: wellness-timer
Created: 2025-10-17T18:30:45Z
Test Pass Rate: 95% passed

Preview:
  URL: file:///home/ilyas/.claude/coordination/pipeline/sites/wellness-timer/public/index.html
  Description: Pomodoro timer with breathing exercises

Commands:
  Approve: ~/.claude/approve-deployment.sh approve run-1729188645
  Reject:  ~/.claude/approve-deployment.sh reject run-1729188645
  View:    ~/.claude/approve-deployment.sh view run-1729188645
```

### View Site Details

```bash
# Get full details about a pending site
~/.claude/approve-deployment.sh view run-1729188645
```

### Preview the Site

```bash
# Open in browser (from details output)
firefox file:///home/ilyas/.claude/coordination/pipeline/sites/wellness-timer/public/index.html

# Or start local server
cd ~/.claude/coordination/pipeline/sites/wellness-timer
python3 -m http.server 8080
# Then visit http://localhost:8080/public/
```

### Approve Deployment

```bash
# Approve the site
~/.claude/approve-deployment.sh approve run-1729188645
```

Output:
```
✓ Approving deployment for run-1729188645
✅ Deployment approved!
The pipeline will deploy this site on next check
```

**What happens next:**
- Pipeline checks for approved sites every cycle
- Finds your approval
- Deploys to Vercel
- Sends success notification to Discord (if configured)

### Reject Deployment

```bash
# Reject the site (won't deploy)
~/.claude/approve-deployment.sh reject run-1729188645
```

Output:
```
Rejecting deployment for run-1729188645
❌ Deployment rejected
The site will not be deployed
```

## Discord Notifications

### When Site Needs Approval

You'll receive a rich embed with:
- 🚀 Title: "New Site Ready for Deployment"
- Site name and run ID
- Test results
- Description
- Commands to review/approve/reject

### When Site is Deployed

After approval, you'll receive:
- ✅ Title: "Site Deployed Successfully"
- Site name
- Live URL (clickable link)

## Workflow Examples

### Example 1: Simple Approval

```bash
# 1. Pipeline creates site, you see log or Discord notification
# 2. List pending
~/.claude/approve-deployment.sh list

# 3. Preview site locally
cd ~/.claude/coordination/pipeline/sites/wellness-timer
python3 -m http.server 8080

# 4. Looks good! Approve
~/.claude/approve-deployment.sh approve run-1729188645

# 5. Wait for next pipeline cycle (~30 sec to 30 min)
# 6. Site gets deployed automatically
# 7. Discord notification with live URL
```

### Example 2: Quick Review from Discord

```
[Discord notification arrives]
→ See description and preview
→ Run command from Discord message:
   ~/.claude/approve-deployment.sh approve run-1729188645
→ Done! Site will deploy
```

### Example 3: Batch Review

```bash
# Multiple sites pending
~/.claude/approve-deployment.sh list

# Review each
for run_id in run-123 run-456 run-789; do
  ~/.claude/approve-deployment.sh view $run_id
  # Preview...
  # Decision...
  ~/.claude/approve-deployment.sh approve $run_id
  # or reject
done
```

## Disable Approval (Auto-Deploy)

If you want to go back to automatic deployments:

```bash
# Edit config
vim ~/.claude/coordination/pipeline/config.json

# Change requireApproval to false
{
  "deployment": {
    "requireApproval": false
  }
}

# Restart pipeline
~/.claude/autonomous-pipeline.sh restart
```

## File Locations

```
~/.claude/
├── approve-deployment.sh                  # Approval CLI tool
├── send-discord-notification.sh           # Discord notifications
└── coordination/pipeline/
    ├── pending-approvals/                 # Waiting for approval
    │   └── run-*.json
    ├── approved/                          # Approved, waiting deploy
    │   └── run-*.json
    ├── rejected/                          # Rejected, won't deploy
    │   └── run-*.json
    └── completed-approvals/               # Deployed
        └── run-*.json
```

## Troubleshooting

### Discord Notifications Not Sending

```bash
# Check if webhook URL is set
echo $DISCORD_WEBHOOK_URL

# Test notification
~/.claude/send-discord-notification.sh \
  "test-run" \
  "Test Site" \
  "Testing Discord notifications" \
  "https://example.com" \
  "100% passed"

# If fails, verify webhook URL in Discord
```

### Approved Site Not Deploying

```bash
# Check if approval file exists
ls ~/.claude/coordination/pipeline/approved/

# Check pipeline is running
~/.claude/autonomous-pipeline.sh status

# Check logs for deployment errors
~/.claude/autonomous-pipeline.sh logs | grep -A 10 "approved"
```

### Can't Find Pending Approvals

```bash
# List pending directory
ls -la ~/.claude/coordination/pipeline/pending-approvals/

# Check pipeline logs
tail -50 ~/.claude/coordination/pipeline/pipeline.log | grep "approval"
```

## Tips

1. **Set up Discord** - Makes approval much more convenient
2. **Preview before approving** - Always check what you're deploying
3. **Reject bad sites** - Keeps your deployment history clean
4. **Batch approve** - If multiple good sites, approve them all
5. **Check logs** - Monitor what's being generated
6. **Adjust interval** - More frequent = more approvals needed

## Commands Summary

```bash
# List pending approvals
~/.claude/approve-deployment.sh list

# View details
~/.claude/approve-deployment.sh view <run-id>

# Approve
~/.claude/approve-deployment.sh approve <run-id>

# Reject
~/.claude/approve-deployment.sh reject <run-id>

# Set Discord webhook
export DISCORD_WEBHOOK_URL="your-webhook-url"

# Disable approval requirement
vim ~/.claude/coordination/pipeline/config.json
# Set requireApproval: false
```

---

**Now you have complete control over what gets deployed! 🎯**
