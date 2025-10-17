# Autonomous Pipeline - Quick Start

Get your autonomous site generation pipeline running in 5 minutes!

## Step 1: Install Vercel CLI (Optional but Recommended)

```bash
npm install -g vercel
vercel login
```

## Step 2: Start the Pipeline

```bash
~/.claude/autonomous-pipeline.sh start
```

That's it! The pipeline is now running in the background.

## Step 3: Monitor Progress

```bash
# View status and metrics
~/.claude/autonomous-pipeline.sh status

# Watch logs in real-time
~/.claude/autonomous-pipeline.sh logs
```

## What Happens Now?

Every 30 minutes, the pipeline automatically:

1. ✨ **Generates** a new site concept (wellness timer, color tool, etc.)
2. 🔨 **Builds** the site with dusen dusen aesthetic
3. 🧪 **Tests** with Playwright (must pass 90%+)
4. 🚀 **Deploys** to Vercel (if tests pass)
5. 📊 **Records** metrics and URL

## Quick Commands

```bash
# Start pipeline
~/.claude/autonomous-pipeline.sh start

# Stop pipeline
~/.claude/autonomous-pipeline.sh stop

# View status
~/.claude/autonomous-pipeline.sh status

# Run one cycle (test mode)
~/.claude/autonomous-pipeline.sh run-once

# Watch logs
~/.claude/autonomous-pipeline.sh logs
```

## First Run

The first run will:
- Generate a site spec
- Build a simple site
- Run basic tests
- Deploy (if Vercel is configured)
- Take ~10-15 minutes total

Subsequent runs will be faster.

## Verifying It Works

After 30 minutes, check:

```bash
# View deployments
cat ~/.claude/coordination/pipeline/deployments/deployments.json | jq '.deployments[]'

# Check recent runs
ls -lt ~/.claude/coordination/pipeline/runs/ | head -5

# View logs
tail -50 ~/.claude/coordination/pipeline/pipeline.log
```

## Configuration

Default settings (in `~/.claude/coordination/pipeline/config.json`):
- **Interval**: 30 minutes
- **Mode**: Creative (generates unique ideas)
- **Quality Threshold**: 90% test pass rate
- **Auto-deploy**: Enabled

## Stopping the Pipeline

```bash
~/.claude/autonomous-pipeline.sh stop
```

## Troubleshooting

### "Deployment skipped"
- Vercel CLI not installed or VERCEL_TOKEN not set
- Install: `npm install -g vercel && vercel login`

### "Pipeline already running"
- Check status: `~/.claude/autonomous-pipeline.sh status`
- If stuck, remove PID: `rm ~/.claude/coordination/pipeline/pipeline.pid`

### Tests failing
- Check Playwright installed: `npx playwright install`
- Lower threshold temporarily in config.json

## What Gets Generated?

Example sites the pipeline might create:
- **Wellness Timer** - Pomodoro with breathing exercises
- **Color Spark** - Random color palette generator
- **Task Tiles** - Geometric to-do list
- **Quote Board** - Daily inspiration with dusen dusen design
- **Tip Split** - Beautiful tip calculator
- **Breathe Easy** - Guided breathing tool
- **Word Count Pro** - Writing statistics
- **Unit Flip** - Playful unit converter

All with:
- ✅ Dusen dusen geometric aesthetic (tilted squares, pastels)
- ✅ Fully responsive design
- ✅ Accessibility compliance (WCAG AA)
- ✅ Comprehensive tests
- ✅ Production deployment

## Next Steps

1. **Let it run** - Check back in a few hours
2. **Review sites** - Visit the deployed URLs
3. **Adjust interval** - Edit config.json if needed
4. **Monitor metrics** - Track success rate
5. **Customize** - Edit agents to change generation behavior

## File Locations

```
~/.claude/autonomous-pipeline.sh                    # Main script
~/.claude/coordination/pipeline/config.json         # Configuration
~/.claude/coordination/pipeline/state.json          # Current state
~/.claude/coordination/pipeline/pipeline.log        # Logs
~/.claude/coordination/pipeline/deployments/        # Deployed URLs
~/.claude/AUTONOMOUS_PIPELINE_GUIDE.md             # Full guide
```

## Full Documentation

For complete details, see:
- **Full Guide**: `~/.claude/AUTONOMOUS_PIPELINE_GUIDE.md`
- **Agent Docs**: `~/.claude/commands/site-generator.md` (and others)
- **Agent Registry**: `~/.claude/agents.md`

---

**Happy autonomous generating! 🚀**
