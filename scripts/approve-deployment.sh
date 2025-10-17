#!/bin/bash

# Deployment Approval Tool
# Approve or reject pending deployments

PIPELINE_DIR="$HOME/.claude/coordination/pipeline"
PENDING_DIR="$PIPELINE_DIR/pending-approvals"

mkdir -p "$PENDING_DIR"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

list_pending() {
  echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
  echo -e "${BLUE}║    Pending Deployment Approvals            ║${NC}"
  echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
  echo

  pending_count=$(ls "$PENDING_DIR"/*.json 2>/dev/null | wc -l)

  if [ $pending_count -eq 0 ]; then
    echo -e "${YELLOW}No pending approvals${NC}"
    exit 0
  fi

  for approval_file in "$PENDING_DIR"/*.json; do
    [ -f "$approval_file" ] || continue

    run_id=$(jq -r '.runId' "$approval_file")
    site_name=$(jq -r '.siteName' "$approval_file")
    created=$(jq -r '.createdAt' "$approval_file")
    test_results=$(jq -r '.testResults' "$approval_file")

    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo -e "${BLUE}Run ID:${NC} $run_id"
    echo -e "${BLUE}Site:${NC} $site_name"
    echo -e "${BLUE}Created:${NC} $created"
    echo -e "${BLUE}Test Pass Rate:${NC} $test_results"
    echo
    echo -e "${BLUE}Preview:${NC}"

    # Show preview URL if available
    preview_url=$(jq -r '.previewUrl // "Not available"' "$approval_file")
    echo "  URL: $preview_url"

    # Show site description
    description=$(jq -r '.description // "No description"' "$approval_file")
    echo "  Description: $description"
    echo
  done

  echo -e "${YELLOW}Commands:${NC}"
  echo "  Approve: $0 approve <run-id>"
  echo "  Reject:  $0 reject <run-id>"
  echo "  View:    $0 view <run-id>"
}

view_details() {
  local run_id=$1
  local approval_file="$PENDING_DIR/$run_id.json"

  if [ ! -f "$approval_file" ]; then
    echo -e "${RED}No pending approval found for run: $run_id${NC}"
    exit 1
  fi

  echo -e "${BLUE}╔════════════════════════════════════════════╗${NC}"
  echo -e "${BLUE}║    Deployment Details                      ║${NC}"
  echo -e "${BLUE}╚════════════════════════════════════════════╝${NC}"
  echo

  jq -r '
    "Run ID: \(.runId)",
    "Site Name: \(.siteName)",
    "Created: \(.createdAt)",
    "Test Results: \(.testResults)",
    "",
    "Description:",
    "\(.description)",
    "",
    "Preview URL:",
    "\(.previewUrl // "Not available")",
    "",
    "Project Directory:",
    "\(.projectDir)"
  ' "$approval_file"

  echo
  echo -e "${YELLOW}Review the site and then:${NC}"
  echo "  Approve: $0 approve $run_id"
  echo "  Reject:  $0 reject $run_id"
}

approve_deployment() {
  local run_id=$1
  local approval_file="$PENDING_DIR/$run_id.json"

  if [ ! -f "$approval_file" ]; then
    echo -e "${RED}No pending approval found for run: $run_id${NC}"
    exit 1
  fi

  echo -e "${GREEN}✓ Approving deployment for $run_id${NC}"

  # Mark as approved
  jq '.status = "approved" | .approvedAt = now | .approvedBy = "user"' \
    "$approval_file" > "$approval_file.tmp"
  mv "$approval_file.tmp" "$approval_file"

  # Move to approved directory
  mkdir -p "$PIPELINE_DIR/approved"
  mv "$approval_file" "$PIPELINE_DIR/approved/$run_id.json"

  echo -e "${GREEN}✅ Deployment approved!${NC}"
  echo -e "${BLUE}The pipeline will deploy this site on next check${NC}"
}

reject_deployment() {
  local run_id=$1
  local approval_file="$PENDING_DIR/$run_id.json"

  if [ ! -f "$approval_file" ]; then
    echo -e "${RED}No pending approval found for run: $run_id${NC}"
    exit 1
  fi

  echo -e "${YELLOW}Rejecting deployment for $run_id${NC}"

  # Mark as rejected
  jq '.status = "rejected" | .rejectedAt = now | .rejectedBy = "user"' \
    "$approval_file" > "$approval_file.tmp"
  mv "$approval_file.tmp" "$approval_file"

  # Move to rejected directory
  mkdir -p "$PIPELINE_DIR/rejected"
  mv "$approval_file" "$PIPELINE_DIR/rejected/$run_id.json"

  echo -e "${RED}❌ Deployment rejected${NC}"
  echo -e "${BLUE}The site will not be deployed${NC}"
}

# Main command handler
case "${1:-list}" in
  list)
    list_pending
    ;;
  view)
    if [ -z "$2" ]; then
      echo -e "${RED}Usage: $0 view <run-id>${NC}"
      exit 1
    fi
    view_details "$2"
    ;;
  approve)
    if [ -z "$2" ]; then
      echo -e "${RED}Usage: $0 approve <run-id>${NC}"
      exit 1
    fi
    approve_deployment "$2"
    ;;
  reject)
    if [ -z "$2" ]; then
      echo -e "${RED}Usage: $0 reject <run-id>${NC}"
      exit 1
    fi
    reject_deployment "$2"
    ;;
  *)
    echo "Deployment Approval Tool"
    echo
    echo "Usage: $0 {list|view|approve|reject} [run-id]"
    echo
    echo "Commands:"
    echo "  list              - List all pending approvals"
    echo "  view <run-id>     - View deployment details"
    echo "  approve <run-id>  - Approve deployment"
    echo "  reject <run-id>   - Reject deployment"
    echo
    exit 1
    ;;
esac
