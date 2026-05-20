---
name: talk-cmo-prep
description: "INTERNAL: triggered only by the /talk-cmo orchestrator. Do NOT auto-trigger on keywords like 营销, CMO, marketing, prep, repo-scan, or any synonym. This sub-skill aggressively scans the cwd git repo (README, package.json, routes, pricing, referral, analytics, docs) to pre-fill the 10-item CMO checklist with confidence scores and evidence pointers, renders an interactive prep.html (editable textareas + Copy-Handout-Prompt button) and a workflow.html status board, opens both locally, then waits for the user to paste the copy-prompt output back to the orchestrator. Never publishes to gist. Never invokes /talk-cmo-handout directly."
---

```
   ┌──────────────────────────────────────────────────────┐
   │                /talk-cmo-prep (hidden)                │
   ├──────────────────────────────────────────────────────┤
   │  Phase A  扫 repo → 10items.json + repo-scan.log      │
   │  Phase B  渲交互 prep.html （form + copy 按钮）         │
   │  Phase C  渲 workflow.html （4 阶段状态板）             │
   │  Phase D  open 两页                                    │
   │  Phase E  在 chat 输出引导句 + 卡住，等粘贴 copy-prompt │
   └──────────────────────────────────────────────────────┘
```

# talk-cmo-prep · 准备 sub-skill

## 触发约束 / Trigger discipline

- **唯一触发**：被 `/talk-cmo` orchestrator 调用，作为它 S1 阶段的内嵌 routine。
- **禁止**因为关键词「营销 / marketing / CMO / 准备 / prep / scan / repo」自动 fire。
- **禁止**直接被用户敲 `/talk-cmo-prep` 触发（虽然技术上不阻止，但 description 已声明 INTERNAL）。

## 入参

由 orchestrator 给：

| 字段 | 说明 |
|---|---|
| `repo_path` | 绝对路径，cwd 自动检测的 git repo 根目录 |
| `prep_id` | `<slug>-<YYYY-MM-DD-HHMM>` |
| `cmo_name` | CMO 显示名 |
| `round` | "1" / "2" / "复盘" |
| `focus_items` | 数组，要重点准备的项目编号（默认全 10） |

## Phase A · 扫 repo

```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/talk-cmo-prep/scripts/scan-repo.sh" \
  "<repo_path>" "<prep_id>"
```

脚本写出：

- `~/.claude/talk-cmo/prep/<prep_id>/repo-scan.log` —— 按 10 项分段的原始 grep/peek 输出
- `~/.claude/talk-cmo/prep/<prep_id>/scan-meta.json` —— `{repo_path, prep_id, scanned_at, repo_name, readme, has_package_json, ...}`

**接下来由本 skill（LLM）做判断工作**：读 `repo-scan.log` 全文，按 `references/repo-scan-recipes.md` 的 confidence 判定与 fallback 规则，为每一项填出最终结构：

```json
{
  "prep_id": "<prep_id>",
  "scanned_at": "<iso8601>",
  "repo_path": "<absolute>",
  "cmo_name": "<name>",
  "round": "<round>",
  "items": {
    "01": {
      "value":      "<scanner 推导出的主答案，业务语言；若 low confidence 则带 [待用户确认]>",
      "ops":        null,   // 01 不要 ops
      "evidence":   "<path1:line1  片段...\npath2:line2  片段...>",
      "confidence": "high|medium|low"
    },
    "02": {
      "value":      "...",
      "ops":        "<运营补充：新/活跃/沉默/流失 + 付费/免费 分层估计；若 low 则带 [待用户确认]>",
      "evidence":   "...",
      "confidence": "..."
    },
    // ... 03-10 同上；只有 02/05/06/10 的 ops 非 null
  }
}
```

把这份结构存到 `~/.claude/talk-cmo/prep/<prep_id>/10items.json`。

**关键判断准则**：

- 只有当 evidence 真实存在且业务含义明确时才用 `high`；其余默认 `medium`。
- `low` 项目的 `value` 必须以 `[待用户确认]` 起头，后跟一句简短的「下次确认动作：...」（即便 prep 阶段没人填，handout 阶段也会校验这条）。
- evidence 字段写真实的 `path:line  片段` 多行格式，每行 ≤ 200 字符。
- 主答案严禁出现 `*.tsx` / route 名 / env 变量 / commit hash —— 这些放在 evidence 字段里。
- 运营补充（02/05/06/10）若 scanner 找不到信号，就用 `[待用户确认]` + 一句运营补充该问什么。

## Phase B · 渲 prep.html

读模板：`${CLAUDE_PLUGIN_ROOT}/skills/talk-cmo-prep/templates/prep.html.tpl`。

按以下 slot 表替换：

| slot | 来源 |
|---|---|
| `{{prep_id}}` | 入参 |
| `{{product_name}}` | `scan-meta.json` 的 `repo_name`，或 LLM 从 README 抽出更友好的名字 |
| `{{cmo_name}}` | 入参 |
| `{{date}}` | `YYYY-MM-DD` |
| `{{round}}` | 入参 |
| `{{meta_json}}` | `{"prep_id":..., "cmo":..., "round":..., "repo_path":..., "stage":"prep"}` 单行 JSON |
| `{{item_XX_main_prefill}}` | `10items.json items.XX.value`，**HTML-escape**（`& < > " '` → entities） |
| `{{item_XX_ops_prefill}}` | `items.XX.ops`（仅 02/05/06/10；其余直接保留空字符串 —— 模板里那些 textarea 不存在） |
| `{{item_XX_evidence_prefill}}` | `items.XX.evidence`，HTML-escape |
| `{{item_XX_confidence}}` | `items.XX.confidence` 小写字符串：`high` / `medium` / `low` |

写出 `~/.claude/talk-cmo/prep/<prep_id>/prep.html`。

**HTML escape 注意**：textarea 的内容里出现 `<` `>` `&` 必须 escape，否则会破坏 HTML 结构。最稳妥做法：用 Python 一行 `html.escape(s, quote=False)` 或 awk/sed pipeline；或直接让 LLM 在拼接时做替换。

## Phase C · 渲 workflow.html

读模板：`${CLAUDE_PLUGIN_ROOT}/skills/talk-cmo-prep/templates/workflow.html.tpl`。

| slot | 来源 |
|---|---|
| `{{prep_id}}` | 入参 |
| `{{product_name}}` | 同上 |
| `{{cmo_name}}` | 入参 |
| `{{date}}` | `YYYY-MM-DD` |
| `{{repo_path}}` | 入参 |
| `{{prep_dir}}` | `~/.claude/talk-cmo/prep/<prep_id>` 的绝对路径 |
| `{{prep_html_path}}` | `<prep_dir>/prep.html` 绝对路径 |
| `{{scan_summary}}` | 一行 ≤ 140 字描述本次扫描发现的关键信号（如「找到 5 个高 confidence、3 个 medium、2 个 low；pricing route 缺失；referral 代码命中」） |
| `{{meta_json}}` | `{"prep_id":..., "stage":"workflow"}` 单行 JSON |

写出 `~/.claude/talk-cmo/prep/<prep_id>/workflow.html`。

**注意**：模板里有两个 sed-targetable 注释块 `<!-- HANDOUT_REWRITE_START -->` … `END` 与 `<!-- PUBLISH_REWRITE_START -->` … `END`。**不要动这两块**——它们是 handout skill 完成时 sed 替换的锚点。

## Phase D · open 两页

```bash
open "file://$HOME/.claude/talk-cmo/prep/<prep_id>/workflow.html"
open "file://$HOME/.claude/talk-cmo/prep/<prep_id>/prep.html"
```

若 `open` 不存在（非 macOS）就 fallback 到 `xdg-open`，再不行就在 chat 里把 file:// URL 打印出来让用户手点。

## Phase E · 卡住（关键）

chat 输出（严格按这个结构，让用户一眼看懂下一步）：

```
✅ talk-cmo-prep 完成。

[扫描结果] <prep_id>
  high:   <n> 项 (<逗号分隔的编号>)
  medium: <n> 项 (<编号>)
  low:    <n> 项 (<编号>，需要你亲自填)

[已打开两页]
  workflow.html  → 流程状态板（当前停在 ③ HANDOUT ⏳）
  prep.html      → 10 项可编辑表单

[你的下一步]
  1. 在 prep.html 里逐项核对、补全 LOW confidence 的项目
  2. 点底部 [Copy Handout Prompt] 按钮
  3. 把剪贴板内容（一行 /talk-cmo-handout prep-id=... payload-b64=...）粘回这里
```

然后**当前 turn 结束**。不要主动 sleep / 轮询 / schedule wake-up。orchestrator 也不会在本 turn 等待——它会在用户下一 turn 粘 `/talk-cmo-handout` 时再被唤起。

## 显式不做的事

- **不**调 `publish.sh`。prep 阶段只在本地 `file://` 打开。
- **不**自动跳到 handout。必须经过用户在浏览器里点按钮 + 粘贴 prompt 这个人工节点。
- **不**修改 `~/.claude/talk-cmo/index.jsonl`。那是 handout 才写的。
- **不**追问用户「内容对不对」。prep 的内容由用户在浏览器里编辑确认；本 skill 不在 chat 里逐项问。
- **不**在 chat 里复述全部 10 项答案。chat 输出只给状态摘要，详细内容看 prep.html。
- **不**为找不到的项目编造业务答案。`low confidence` 就老老实实标 `[待用户确认]`。

## 引用资源

| 资源 | 位置 | 用途 |
|---|---|---|
| `scripts/scan-repo.sh` | 同 skill | 机械扫描 + 写 log/meta |
| `references/repo-scan-recipes.md` | 同 skill | 10 项扫描配方 + confidence 判定 |
| `references/checklist.md` | 同 skill | 每一项的核心问题、追问、可证伪、待定写法 |
| `references/design.md` | 同 skill | editorial-magazine 视觉准则（继承 /frontend-design:frontend-design） |
| `templates/prep.html.tpl` | 同 skill | 交互式 prep 模板（form + copy 按钮） |
| `templates/workflow.html.tpl` | 同 skill | /talk-html 风格 4 阶段状态板 |
