#!/usr/bin/env bash
# scan-repo.sh — produce a 10items.json skeleton + repo-scan.log by greping for the
# patterns documented in references/repo-scan-recipes.md.
#
# This script does the MECHANICAL evidence collection only. The talk-cmo-prep
# SKILL.md takes the raw output here, makes judgement calls on confidence, fills
# in the human-readable `value` field per item, and writes the final 10items.json
# that the prep.html template renders against.
#
# usage: scan-repo.sh <repo-path> <prep-id>
#   <repo-path>: absolute path to a git repo
#   <prep-id>:   the orchestrator-generated id, e.g. medflow-2026-05-20-2103
#
# output:
#   ~/.claude/talk-cmo/prep/<prep-id>/repo-scan.log    raw evidence grouped by item
#   ~/.claude/talk-cmo/prep/<prep-id>/scan-meta.json   {repo_path, prep_id, scanned_at, repo_summary}
#
# exit codes:
#   0   ok
#   64  usage error
#   66  repo path not a directory / not a git repo
#   1   any other failure

set -euo pipefail

REPO="${1:-}"
PREP_ID="${2:-}"
[[ -n "$REPO" && -n "$PREP_ID" ]] || { echo "usage: $0 <repo-path> <prep-id>" >&2; exit 64; }
[[ -d "$REPO" ]] || { echo "not a directory: $REPO" >&2; exit 66; }

# Don't require a strict git repo — allow scanning project dirs that happen
# to not be initialised. But warn so caller sees it.
if ! (cd "$REPO" && git rev-parse --show-toplevel >/dev/null 2>&1); then
  echo "warn: $REPO is not a git repo — scan will still run but git-specific signals (recent commits, issues) skipped" >&2
fi

OUT_DIR="$HOME/.claude/talk-cmo/prep/$PREP_ID"
mkdir -p "$OUT_DIR"
LOG="$OUT_DIR/repo-scan.log"
META="$OUT_DIR/scan-meta.json"
: > "$LOG"

# ---- helpers ----------------------------------------------------------------

# section header in the log
section() {
  {
    echo
    echo "=================================================================="
    echo "== $1"
    echo "=================================================================="
  } >> "$LOG"
}

# grep recursively in REPO with BSD-friendly flags, limiting hits per pattern
grep_repo() {
  local pattern="$1"; shift
  local includes=()
  for ext in "$@"; do
    includes+=(--include="$ext")
  done
  ( cd "$REPO" && grep -rEinH --color=never "${includes[@]}" "$pattern" \
      --exclude-dir=node_modules \
      --exclude-dir=.next \
      --exclude-dir=dist \
      --exclude-dir=build \
      --exclude-dir=.git \
      --exclude-dir=vendor \
      --exclude-dir=__pycache__ \
      . 2>/dev/null | head -n 8 ) || true
}

# read a file's first N lines (safe if missing)
peek() {
  local f="$1" n="${2:-40}"
  [[ -f "$REPO/$f" ]] || return 0
  echo "--- $f (head $n) ---"
  sed -n "1,${n}p" "$REPO/$f"
}

# list files matching a glob, capped at N
list_files() {
  local glob="$1" n="${2:-20}"
  ( cd "$REPO" && find . -type f -name "$glob" \
      -not -path '*/node_modules/*' \
      -not -path '*/.next/*' \
      -not -path '*/dist/*' \
      -not -path '*/build/*' \
      -not -path '*/.git/*' \
      2>/dev/null | head -n "$n" ) || true
}

# ---- repo summary ----------------------------------------------------------

REPO_NAME="$(basename "$REPO")"
README_FILE="$(ls "$REPO"/README* 2>/dev/null | head -n 1 || true)"
HAS_PACKAGE_JSON="$([[ -f "$REPO/package.json" ]] && echo yes || echo no)"
HAS_PYPROJECT="$([[ -f "$REPO/pyproject.toml" ]] && echo yes || echo no)"

section "REPO SUMMARY"
{
  echo "repo_name: $REPO_NAME"
  echo "repo_path: $REPO"
  echo "readme: ${README_FILE:-<none>}"
  echo "package.json: $HAS_PACKAGE_JSON"
  echo "pyproject.toml: $HAS_PYPROJECT"
  echo "scanned_at: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
} >> "$LOG"

# ---- item 01: 痛点 ---------------------------------------------------------

section "01 · 问题 / 痛点"
{
  [[ -n "$README_FILE" ]] && peek "$(basename "$README_FILE")" 80
  echo "--- grep痛点关键词 ---"
} >> "$LOG"
grep_repo '(Why|Problem|问题|痛点|背景|为什么|挑战|Challenge)' '*.md' '*.mdx' '*.tsx' '*.html' >> "$LOG" || true

# ---- item 02: 目标用户 -----------------------------------------------------

section "02 · 目标用户"
{
  peek "docs/personas.md" 60
  peek "docs/users.md" 60
  peek "docs/audience.md" 60
  echo "--- grep 用户关键词 ---"
} >> "$LOG"
grep_repo '(for whom|who is this for|目标用户|适用|面向|target user|target customer|persona)' '*.md' '*.mdx' '*.tsx' >> "$LOG" || true
{
  echo "--- grep 运营分层信号 ---"
} >> "$LOG"
grep_repo '(analytics|funnel|cohort|retention|churn|MAU|DAU|ARR|MRR|conversion)' '*.ts' '*.tsx' '*.js' '*.py' >> "$LOG" || true

# ---- item 03: 使用场景 -----------------------------------------------------

section "03 · 使用场景"
{
  echo "--- screenshots / demos ---"
  list_files '*.gif' 10
  list_files 'demo*' 10
  list_files 'screenshot*' 10
  echo "--- 设备 / responsive 信号 ---"
} >> "$LOG"
grep_repo '(useMediaQuery|window\.matchMedia|viewport|mobile|desktop|tablet)' '*.ts' '*.tsx' '*.css' '*.scss' >> "$LOG" || true

# ---- item 04: 价值主张 -----------------------------------------------------

section "04 · 价值主张"
{
  echo "--- README 首行 + meta description ---"
  [[ -n "$README_FILE" ]] && head -n 5 "$README_FILE"
  if [[ -f "$REPO/package.json" ]]; then
    echo "--- package.json description ---"
    grep -E '"description"' "$REPO/package.json" | head -n 1
  fi
  if [[ -f "$REPO/pyproject.toml" ]]; then
    echo "--- pyproject.toml description ---"
    grep -E '^description' "$REPO/pyproject.toml" | head -n 1
  fi
  echo "--- HTML meta description / OG ---"
} >> "$LOG"
grep_repo '(<meta name="description"|og:description|twitter:description)' '*.html' '*.tsx' '*.astro' >> "$LOG" || true

# ---- item 05: 主要 / 次要功能 ----------------------------------------------

section "05 · 主要 / 次要功能"
{
  echo "--- 路由树（page.tsx / index.tsx / *.route.ts） ---"
  list_files 'page.tsx' 30
  list_files 'index.tsx' 30
  list_files '*.route.ts' 30
  list_files 'routes.ts' 10
  echo "--- 导航组件 ---"
} >> "$LOG"
grep_repo '(<nav|<Nav|Sidebar|MainMenu|TopNav)' '*.tsx' '*.jsx' '*.vue' >> "$LOG" || true
{
  echo "--- feature flags ---"
} >> "$LOG"
grep_repo '(FEATURE_|FLAG_|LaunchDarkly|GrowthBook|posthog\.isFeatureEnabled)' '*.ts' '*.tsx' '*.js' >> "$LOG" || true
{
  echo "--- Aha 信号 ---"
} >> "$LOG"
grep_repo '(aha|first.*success|onboarding.*complete|tutorial.*done|user.*activated)' '*.ts' '*.tsx' '*.js' >> "$LOG" || true

# ---- item 06: 核心使用路径 --------------------------------------------------

section "06 · 核心使用路径"
{
  echo "--- onboarding routes ---"
} >> "$LOG"
grep_repo '(onboard|setup|welcome|getting-started)' '*.tsx' '*.ts' '*.jsx' '*.py' >> "$LOG" || true
{
  echo "--- analytics events ---"
} >> "$LOG"
grep_repo '(track\(|analytics\.|posthog\.|mixpanel\.|amplitude\.|gtag\()' '*.ts' '*.tsx' '*.js' >> "$LOG" || true
{
  echo "--- funnel/step 常量 ---"
} >> "$LOG"
grep_repo '(FUNNEL_|STEP_|STAGE_|FunnelStep)' '*.ts' '*.tsx' '*.js' '*.py' >> "$LOG" || true

# ---- item 07: 差异化与竞品 --------------------------------------------------

section "07 · 差异化与竞品"
{
  peek "docs/competitive.md" 80
  peek "docs/competitors.md" 80
  peek "docs/alternatives.md" 80
  echo "--- README 竞品段 ---"
} >> "$LOG"
grep_repo '(vs |compared to|alternatives|对比|相比|区别|不同)' '*.md' '*.mdx' >> "$LOG" || true

# ---- item 08: 市场 ----------------------------------------------------------

section "08 · 市场"
{
  peek "docs/market.md" 80
  peek "docs/biz.md" 80
  echo "--- README 市场段 ---"
} >> "$LOG"
grep_repo '(market|TAM|SAM|SOM|industry|行业|市场|赛道)' '*.md' '*.mdx' >> "$LOG" || true
{
  echo "--- pitch / deck 文件 ---"
  list_files 'pitch*' 5
  list_files 'deck*' 5
  list_files '*.pdf' 5
} >> "$LOG"

# ---- item 09: 商业模式 -----------------------------------------------------

section "09 · 商业模式"
{
  echo "--- pricing 路由 ---"
} >> "$LOG"
grep_repo '(pricing|price|plan|billing|subscribe)' '*.tsx' '*.ts' '*.jsx' >> "$LOG" || true
{
  echo "--- 支付 SDK ---"
} >> "$LOG"
grep_repo '(stripe|paddle|lemonsqueezy|alipay|wechatpay|@stripe)' '*.ts' '*.tsx' '*.js' '*.json' >> "$LOG" || true
{
  echo "--- 环境变量价格 ID ---"
  if compgen -G "$REPO/.env*" >/dev/null; then
    grep -hE '(PRICE_ID|PLAN_ID|TIER_ID)' "$REPO"/.env* 2>/dev/null | head -n 10 || true
  fi
} >> "$LOG"

# ---- item 10: 增长杠杆 -----------------------------------------------------

section "10 · 增长杠杆"
{
  echo "--- referral / invite 代码 ---"
} >> "$LOG"
grep_repo '(refer|invite|invitation|share-link)' '*.tsx' '*.ts' '*.jsx' >> "$LOG" || true
{
  echo "--- UTM 处理 ---"
} >> "$LOG"
grep_repo '(utm_source|utm_campaign|utm_medium)' '*.ts' '*.tsx' '*.js' '*.html' >> "$LOG" || true
{
  echo "--- 社交分享 ---"
} >> "$LOG"
grep_repo '(twitter|x\.com|linkedin|weibo|wechat.*share)' '*.tsx' '*.ts' '*.html' >> "$LOG" || true
{
  echo "--- SEO sitemap ---"
  list_files 'sitemap*' 5
  list_files 'robots.txt' 3
  echo "--- 双边判断 ---"
} >> "$LOG"
grep_repo '(supplier|buyer|seller|merchant|matching|两边|双边|marketplace)' '*.ts' '*.tsx' '*.md' >> "$LOG" || true

# ---- write scan-meta.json --------------------------------------------------

jq -nc \
  --arg repo_path "$REPO" \
  --arg prep_id "$PREP_ID" \
  --arg scanned_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  --arg repo_name "$REPO_NAME" \
  --arg readme "${README_FILE:-}" \
  --arg has_pkg "$HAS_PACKAGE_JSON" \
  --arg has_pypj "$HAS_PYPROJECT" \
  --arg log_path "$LOG" \
  '{repo_path:$repo_path, prep_id:$prep_id, scanned_at:$scanned_at, repo_name:$repo_name, readme:$readme, has_package_json:$has_pkg, has_pyproject_toml:$has_pypj, log_path:$log_path}' \
  > "$META"

# ---- summary to stdout (so caller can show user) ---------------------------

echo "scan complete:"
echo "  log:  $LOG"
echo "  meta: $META"
echo "  size: $(wc -l < "$LOG" | tr -d ' ') lines"
