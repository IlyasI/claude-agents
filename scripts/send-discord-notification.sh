#!/bin/bash

# Send Discord notification for deployment approval

DISCORD_WEBHOOK_URL="${DISCORD_WEBHOOK_URL:-}"

send_notification() {
  local run_id=$1
  local site_name=$2
  local description=$3
  local preview_url=$4
  local test_results=$5

  if [ -z "$DISCORD_WEBHOOK_URL" ]; then
    echo "⚠️  DISCORD_WEBHOOK_URL not set - skipping notification"
    echo "   Set it with: export DISCORD_WEBHOOK_URL='your-webhook-url'"
    return 1
  fi

  # Create Discord embed
  local payload=$(cat <<EOF
{
  "embeds": [{
    "title": "🚀 New Site Ready for Deployment",
    "description": "A new site is ready and waiting for your approval!",
    "color": 3447003,
    "fields": [
      {
        "name": "Site Name",
        "value": "$site_name",
        "inline": true
      },
      {
        "name": "Run ID",
        "value": "\`$run_id\`",
        "inline": true
      },
      {
        "name": "Test Results",
        "value": "$test_results",
        "inline": true
      },
      {
        "name": "Description",
        "value": "$description",
        "inline": false
      },
      {
        "name": "Preview",
        "value": "${preview_url:-Not available}",
        "inline": false
      },
      {
        "name": "Action Required",
        "value": "Review and approve/reject this deployment:\n\`\`\`bash\n~/.claude/approve-deployment.sh view $run_id\n~/.claude/approve-deployment.sh approve $run_id\n~/.claude/approve-deployment.sh reject $run_id\n\`\`\`",
        "inline": false
      }
    ],
    "footer": {
      "text": "RealNameStudio Autonomous Pipeline"
    },
    "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  }]
}
EOF
)

  # Send to Discord
  response=$(curl -s -w "%{http_code}" -o /tmp/discord-response.txt \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$DISCORD_WEBHOOK_URL")

  if [ "$response" = "204" ]; then
    echo "✅ Discord notification sent successfully"
    return 0
  else
    echo "❌ Failed to send Discord notification (HTTP $response)"
    cat /tmp/discord-response.txt
    return 1
  fi
}

# Allow calling as a script
if [ "$#" -ge 5 ]; then
  send_notification "$1" "$2" "$3" "$4" "$5"
fi
