#!/bin/bash

# Security Scanner for Generated Sites
# Scans for malicious code, vulnerabilities, and dangerous patterns

PROJECT_DIR="${1:-.}"
SECURITY_REPORT="/tmp/security-report-$(date +%s).json"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

CRITICAL_ISSUES=()
HIGH_ISSUES=()
WARNINGS=()

log_critical() {
  echo -e "${RED}[CRITICAL] $1${NC}"
  CRITICAL_ISSUES+=("$1")
}

log_high() {
  echo -e "${YELLOW}[HIGH] $1${NC}"
  HIGH_ISSUES+=("$1")
}

log_warning() {
  echo -e "${YELLOW}[WARNING] $1${NC}"
  WARNINGS+=("$1")
}

log_ok() {
  echo -e "${GREEN}[OK] $1${NC}"
}

echo "🔒 Security Scan Starting..."
echo "Project: $PROJECT_DIR"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Check 1: eval() usage
echo -n "Checking for eval()... "
if grep -r "eval\(" "$PROJECT_DIR" --include="*.js" --include="*.html" > /dev/null 2>&1; then
  log_critical "eval() detected - Remote code execution risk"
else
  log_ok "No eval() found"
fi

# Check 2: Function constructor
echo -n "Checking for Function constructor... "
if grep -r "new Function\(" "$PROJECT_DIR" --include="*.js" > /dev/null 2>&1; then
  log_critical "Function() constructor detected - Code injection risk"
else
  log_ok "No Function() constructor"
fi

# Check 3: Hardcoded secrets
echo -n "Checking for hardcoded secrets... "
secret_patterns="(api[_-]?key|password|secret|token|private[_-]?key)\s*[:=]\s*['\"]"
if grep -rE "$secret_patterns" "$PROJECT_DIR" --include="*.js" --include="*.json" --include="*.html" > /dev/null 2>&1; then
  matches=$(grep -rE "$secret_patterns" "$PROJECT_DIR" --include="*.js" --include="*.json" --include="*.html" | head -5)
  log_critical "Hardcoded secrets detected:\n$matches"
else
  log_ok "No hardcoded secrets"
fi

# Check 4: innerHTML with variables
echo -n "Checking for XSS via innerHTML... "
if grep -r "innerHTML\s*=" "$PROJECT_DIR" --include="*.js" | grep -v "\.innerHTML\s*=\s*['\"]" > /dev/null 2>&1; then
  log_high "innerHTML with variables - XSS risk"
else
  log_ok "No dangerous innerHTML usage"
fi

# Check 5: document.write()
echo -n "Checking for document.write()... "
if grep -r "document\.write\(" "$PROJECT_DIR" --include="*.js" --include="*.html" > /dev/null 2>&1; then
  log_high "document.write() detected - XSS risk"
else
  log_ok "No document.write()"
fi

# Check 6: External scripts
echo -n "Checking external scripts... "
known_cdns="(cdn\.jsdelivr\.net|unpkg\.com|cdnjs\.cloudflare\.com|www\.googletagmanager\.com)"
external_scripts=$(grep -rh "<script[^>]*src=" "$PROJECT_DIR" --include="*.html" | \
  grep -v "$known_cdns" | \
  grep -oP 'src=["'"'"'][^"'"'"']+["'"'"']' || true)

if [ -n "$external_scripts" ]; then
  log_warning "Unknown external scripts:\n$external_scripts"
else
  log_ok "Only known CDNs or local scripts"
fi

# Check 7: Hidden iframes
echo -n "Checking for hidden iframes... "
if grep -rE "<iframe[^>]*(display:\s*none|visibility:\s*hidden)" "$PROJECT_DIR" --include="*.html" --include="*.css" > /dev/null 2>&1; then
  log_critical "Hidden iframe detected - Possible clickjacking/malware"
else
  log_ok "No hidden iframes"
fi

# Check 8: Keyloggers
echo -n "Checking for keylogging... "
if grep -rE "addEventListener\(['\"]key(press|down|up)" "$PROJECT_DIR" --include="*.js" | grep -i "fetch\|xhr\|post" > /dev/null 2>&1; then
  log_critical "Keylogger pattern detected - Captures user input"
else
  log_ok "No keylogger patterns"
fi

# Check 9: Data exfiltration
echo -n "Checking for data exfiltration... "
suspicious_domains=$(grep -rE "fetch\(|\.ajax\(|XMLHttpRequest" "$PROJECT_DIR" --include="*.js" | \
  grep -oE "https?://[^/'\")]*" | \
  grep -v "localhost\|127\.0\.0\.1\|\.vercel\.app" || true)

if [ -n "$suspicious_domains" ]; then
  unique_domains=$(echo "$suspicious_domains" | sort -u)
  log_high "External API calls detected:\n$unique_domains"
fi

# Check 10: Crypto mining
echo -n "Checking for crypto mining... "
mining_patterns="(CoinHive|coinhive|cryptonight|monero|XMR)"
if grep -rE "$mining_patterns" "$PROJECT_DIR" --include="*.js" --include="*.wasm" > /dev/null 2>&1; then
  log_critical "Crypto mining patterns detected"
else
  log_ok "No crypto mining detected"
fi

# Check 11: Auto-downloads
echo -n "Checking for auto-downloads... "
if grep -rE "download\s*=|\.download\(" "$PROJECT_DIR" --include="*.js" --include="*.html" > /dev/null 2>&1; then
  log_warning "Auto-download functionality detected"
else
  log_ok "No auto-downloads"
fi

# Check 12: Suspicious file access
echo -n "Checking for file system access... "
if grep -rE "(require\(|import.*fs|readFile|writeFile)" "$PROJECT_DIR" --include="*.js" > /dev/null 2>&1; then
  log_critical "File system access detected - Not allowed in browser apps"
else
  log_ok "No file system access"
fi

# Check 13: Local storage exfiltration
echo -n "Checking localStorage usage... "
ls_usage=$(grep -r "localStorage\|sessionStorage" "$PROJECT_DIR" --include="*.js" || true)
if echo "$ls_usage" | grep -E "fetch\(|xhr" > /dev/null 2>&1; then
  log_high "localStorage data being sent externally"
else
  log_ok "Safe localStorage usage"
fi

# Check 14: Phishing patterns
echo -n "Checking for phishing patterns... "
phishing_terms="(enter.*password|verify.*account|confirm.*identity|urgent.*action|account.*suspended)"
if grep -riE "$phishing_terms" "$PROJECT_DIR" --include="*.html" --include="*.js" > /dev/null 2>&1; then
  log_high "Phishing-like language detected"
else
  log_ok "No phishing patterns"
fi

# Check 15: Malicious redirects
echo -n "Checking for redirects... "
if grep -rE "window\.location\s*=|location\.href\s*=|location\.replace" "$PROJECT_DIR" --include="*.js" | \
  grep -vE "(#|same-origin)" > /dev/null 2>&1; then
  log_warning "External redirects detected"
else
  log_ok "No suspicious redirects"
fi

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Security Scan Complete"
echo

# Generate report
critical_count=${#CRITICAL_ISSUES[@]}
high_count=${#HIGH_ISSUES[@]}
warning_count=${#WARNINGS[@]}

if [ $critical_count -gt 0 ]; then
  echo -e "${RED}❌ BLOCKED: $critical_count critical issues found${NC}"
  echo "Critical Issues:"
  printf '%s\n' "${CRITICAL_ISSUES[@]}"
  echo
  exit 1
elif [ $high_count -gt 0 ]; then
  echo -e "${YELLOW}⚠️  NEEDS REVIEW: $high_count high-severity issues${NC}"
  echo "High Issues:"
  printf '%s\n' "${HIGH_ISSUES[@]}"
  echo
  exit 2
elif [ $warning_count -gt 0 ]; then
  echo -e "${YELLOW}⚠️  APPROVED WITH WARNINGS: $warning_count warnings${NC}"
  echo "Warnings:"
  printf '%s\n' "${WARNINGS[@]}"
  echo
  exit 0
else
  echo -e "${GREEN}✅ APPROVED: No security issues detected${NC}"
  exit 0
fi
