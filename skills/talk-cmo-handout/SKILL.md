---
name: talk-cmo-handout
description: "INTERNAL: triggered only by the user pasting a /talk-cmo-handout prep-id=... payload-b64=... line that was copied from the talk-cmo-prep interactive HTML. Do NOT auto-trigger on any keyword. This sub-skill decodes the base64 payload, runs 4-point double verification (evidence path still exists; CMO-view answers contain no developer jargon; every [待 CMO 补充] chip has a 下次确认动作; ops supplements for items 02/05/06/10 are non-empty), renders the CMO-clean editorial handout.html, publishes to GitHub gist via publish.sh, appends to ~/.claude/talk-cmo/index.jsonl, opens the rendered URL, and rewrites the workflow.html status board to ✅."
---

```
   ┌──────────────────────────────────────────────────────┐
   │              /talk-cmo-handout (hidden)               │
   ├──────────────────────────────────────────────────────┤
   │  Phase A  解析 /talk-cmo-handout prompt → base64 → JSON│
   │  Phase B  4 项 double-verification                    │
   │           ├ (1) 证据 path:line 仍存在                 │
   │           ├ (2) CMO 主答案无 jargon                   │
   │           ├ (3) [待 CMO 补充] 后接「下次确认动作」    │
   │           └ (4) 02 / 05 / 06 / 10 运营补充非空        │
   │  Phase C  渲 handout.html （CMO-clean 终版）           │
   │  Phase D  bash publish.sh → gist URL → index.jsonl     │
   │  Phase E  open rendered URL + 回写 workflow.html      │
   └──────────────────────────────────────────────────────┘
```

# talk-cmo-handout · 发布 sub-skill

## 触发约束 / Trigger discipline

- **唯一触发**：用户当前 turn 的输入以 `/talk-cmo-handout ` 开头，并带有 `prep-id=...` 与 `payload-b64=...` 两个 key=value。
- **禁止**任何关键词自动触发。
- 若 `prep-id` 对应的 `~/.claude/talk-cmo/prep/<prep_id>/` 目录不存在，立刻报错并提示用户走 `/talk-cmo`。

## Phase A · 解码

从用户粘贴的整行（可能换行）里抓两个字段：

```
prep-id=<勾选 token,允许 [-_0-9a-zA-Z]+>
payload-b64=<base64 字符 [-_=A-Za-z0-9+/]+>
```

base64 decode payload-b64 → UTF-8 JSON → 结构：

```json
{
  "prep_id": "<同上>",
  "items": {
    "01": { "main": "...", "ops": null, "evidence": "..." },
    "02": { "main": "...", "ops": "...", "evidence": "..." },
    ...
  }
}
```

读取 `~/.claude/talk-cmo/prep/<prep_id>/10items.json` 作为 **scanner 原始扫描结果**（用于做证据校验）。读取 `~/.claude/talk-cmo/prep/<prep_id>/scan-meta.json` 取 `repo_path`, `cmo_name`, `round` 等元信息。

若 prep-id 目录不存在 → 报：「找不到 prep 目录 `~/.claude/talk-cmo/prep/<prep_id>/`。请先 `/talk-cmo` 走一遍 prep 阶段。」停止。

## Phase B · 4 项 double-verification

按下表对**用户最终编辑后的** items（来自 payload）逐项检查；任一失败就**停止整个流程**，不渲染、不发布，把失败细节告诉用户让她回 prep.html 改完重新 copy。

### 检查 (1) · 证据路径仍存在

对 `scanner 原始 10items.json` 里每一项 evidence 中出现的 `path:line` 引用：

```bash
test -f "<repo_path>/<path>" && \
  test "$(wc -l < <repo_path>/<path>)" -ge "<line>"
```

任一引用对不上：

- 取 evidence 字符串里的全部 `path:line` token（用 regex `([A-Za-z0-9_./-]+):(\d+)`）
- 逐个验证
- 若失效：报「证据失效：<item_id> 的 `<path>:<line>` 已经不在 repo 里（被删 / rename / 行号偏移）」
- 给用户两条路：
  - (a) 回 `/talk-cmo` 重跑 prep（scanner 会取最新 evidence）
  - (b) 在 prep.html 把这条 evidence 删除或改写后再 copy

### 检查 (2) · CMO 主答案无 jargon

对每一项 `items.XX.main`，正则扫禁止字符串：

```
\.tsx?\b              // .ts / .tsx
\.jsx?\b              // .js / .jsx
\.py\b
\.vue\b
\.go\b
\bapp/                // route 前缀
\bpages/
\bsrc/
\broutes?/
\bcomponents?/
\benv:\w+             // env:FOO
\bENV_                // ENV_FOO
\b[A-Z][A-Z0-9_]{4,}  // 全大写常量（PRICE_ID / API_KEY 等）
^[0-9a-f]{7,40}$      // commit hash（短或长）
```

任一命中：报「<item_id> 的主答案出现 `<token>` —— 这是开发者 jargon。请挪到「证据出处」区，主答案改成业务语言。」

**例外**：项目名 / 产品名本身若全大写允许，需在 prep 阶段已用 `产品名: ...` 形式声明在 `10items.json` 顶层（未来加 whitelist 字段，本版先不处理，碰到误报让用户改一下措辞）。

### 检查 (3) · `[待 CMO 补充]` 必带「下次确认动作」

对每一项 `items.XX.main` + `items.XX.ops`：

- regex 找出所有 `[待 CMO 补充]` 或 `[待用户确认]` 标记。
- 对每个标记，检查同一字段后续 ≤ 80 字符内是否含 `下次确认动作` 字样。
- 若 token 存在但没接「下次确认动作」：报「<item_id> 标了 `[待 CMO 补充]` 但没写一行「下次确认动作：……」，请在 prep.html 补齐。」

### 检查 (4) · 02 / 05 / 06 / 10 运营补充非空

对 `items.02.ops`、`items.05.ops`、`items.06.ops`、`items.10.ops`：

- 若 `null` 或 `""` 或仅 whitespace → 报「<item_id> 的运营补充段是空的。02 看用户分层，05 看 Aha，06 看漏斗，10 看供需 —— prep.html 蓝色区必须填。」
- 例外：10（增长杠杆）允许只写 `N/A · 单边产品`，视为已填。

### 全部通过 → 进入 Phase C

否则在 chat 输出**所有**失败点（不要只报第一条，让用户一次性看到要改的全部），停止。

## Phase C · 渲 handout.html

读模板：`${CLAUDE_PLUGIN_ROOT}/skills/talk-cmo-handout/templates/handout.html.tpl`。

按以下 slot 替换：

| slot | 来源 |
|---|---|
| `{{product_name}}` | `scan-meta.json.repo_name` 或更友好的产品名（同 prep 阶段） |
| `{{cmo_name}}` | `scan-meta.json.cmo_name` |
| `{{date}}` | `YYYY-MM-DD`（今天，UTC+8） |
| `{{round}}` | `scan-meta.json.round` |
| `{{meta_json}}` | `{"slug":..., "cmo":..., "round":..., "prompt_summary":..., "prep_id":...}` 单行 JSON，**保持向后兼容**字段名 |
| `{{deck_paragraph}}` | LLM 写一两句 CMO-readable 的介绍 |
| `{{item_XX_main}}` | `payload.items.XX.main`，HTML escape；其中 `[待 CMO 补充]` 与 `[待用户确认]` 全部替换为 `<span class="pending">待 CMO 补充</span>`；「下次确认动作：...」段落后置为独立 `<p class="nextStep">...</p>`（去掉前缀） |
| `{{item_XX_ops}}` | `payload.items.XX.ops`（仅 02/05/06/10），HTML escape，**包裹在一个 `<p>` 标签里**，保持换行；同样处理 `[待 CMO 补充]` chip |
| `{{item_XX_evidence}}` | `payload.items.XX.evidence`（用户在 prep 阶段可能编辑过），HTML escape；保留路径 / 行号 / grep 命令；这一段才是 jargon 允许出现的地方 |

文件命名：`talk-cmo-<slug>-r<round>-<YYYY-MM-DD>-<HHMM>.html`，例如 `talk-cmo-medflow-r1-2026-05-20-2118.html`。

slug 取 `prep_id` 去掉时间戳后缀。

写出：`~/.claude/talk-cmo/pages/<file>.html`。

## Phase D · 发布 gist

```bash
bash "${CLAUDE_PLUGIN_ROOT}/skills/talk-cmo-handout/publish.sh" \
  "$HOME/.claude/talk-cmo/pages/<file>.html"
```

`publish.sh` 自身会：

1. 校验 `gh` 已登录（否则保留本地文件、报错退出）
2. `gh gist create --secret`（默认私密）+ 最多 3 次重试
3. 解析 gist URL + rendered URL（`htmlpreview.github.io`）
4. 从 HTML 的 `<!-- talk-cmo-meta {...} -->` 注释抽 meta，append `~/.claude/talk-cmo/index.jsonl` 一条 JSON

捕获 publish.sh 输出的 `rendered: <URL>` 行。

若 publish.sh 退出非 0：报具体哪步失败（gh 未登录 / 网络 / 5xx）、保留本地 HTML 路径，停止；workflow.html 不回写。

## Phase E · 闭环

### E1. open rendered URL

```bash
open "<rendered_url>"
```

(fallback: `xdg-open` 或仅 chat 打印 URL)

### E2. 回写 workflow.html

读 `~/.claude/talk-cmo/prep/<prep_id>/workflow.html`，用 sed 替换两个块：

```bash
# 把 HANDOUT 块从 pending 改 done
sed -i.bak \
  -e '/<!-- HANDOUT_REWRITE_START -->/,/<!-- HANDOUT_REWRITE_END -->/ c\
  <!-- HANDOUT_REWRITE_START -->\
  <div class="phase done" id="phase-handout">\
    <div class="num">③</div>\
    <div class="body">\
      <h3 class="title">HANDOUT · 已通过 4 项验证</h3>\
      <p class="desc">用户在 <PASTED_AT> 粘贴 copy-prompt；handout 阶段通过证据 / jargon / 待补动作 / 运营补充四项校验。</p>\
    </div>\
    <div class="status">✅ done</div>\
  </div>\
  <!-- HANDOUT_REWRITE_END -->' \
  -e '/<!-- PUBLISH_REWRITE_START -->/,/<!-- PUBLISH_REWRITE_END -->/ c\
  <!-- PUBLISH_REWRITE_START -->\
  <div class="phase done" id="phase-publish">\
    <div class="num">④</div>\
    <div class="body">\
      <h3 class="title">PUBLISH · 已推 gist · CMO 链接</h3>\
      <p class="desc">handout 已上 GitHub gist (secret link-only)。把下面 URL 给 <CMO_NAME>。</p>\
      <div class="link"><a href="<RENDERED_URL>"><RENDERED_URL></a></div>\
    </div>\
    <div class="status">✅ done</div>\
  </div>\
  <!-- PUBLISH_REWRITE_END -->' \
  "$HOME/.claude/talk-cmo/prep/<prep_id>/workflow.html"
```

由于 sed-replace 模板里有 BSD/GNU 差异，**实操**直接让 LLM 读 workflow.html 全文，按上述结构 in-place 替换两个 sentinel 之间的内容，再用 Write 工具写回。这样避免 sed escape hell。

`.bak` 文件可以删除：`rm "$HOME/.claude/talk-cmo/prep/<prep_id>/workflow.html.bak" 2>/dev/null || true`

### E3. 在 chat 输出总结

```
✅ talk-cmo-handout 完成。

[双验证] 全部 4 项通过
[本地 HTML]  ~/.claude/talk-cmo/pages/<file>.html
[gist]       <gist_url>
[CMO 链接]   <rendered_url>  ← 把这个发给 <cmo_name>

[workflow.html 已更新]
  ③ HANDOUT ✅
  ④ PUBLISH ✅ → <rendered_url>

[历史]
  追加 1 条到 ~/.claude/talk-cmo/index.jsonl
  之后 recall: bash skills/talk-cmo-handout/recall.sh
```

然后 turn 结束。

## 显式不做的事

- **不**绕过任何 4 项验证。哪怕用户说「就这样发」，也必须走完。
- **不**自己造 gist URL。所有 URL 必须从 publish.sh 输出抓。
- **不**在 4 项验证失败时只报第一条 —— 一次性把所有问题列出，让用户少跑几个循环。
- **不**修改 `~/.claude/talk-cmo/index.jsonl` schema。继续用 publish.sh 已有的字段（slug / local / gist_id / gist_url / raw_url / rendered_url / created_at / meta）。
- **不**删除 prep 目录。`~/.claude/talk-cmo/prep/<prep_id>/` 保留，供 recall / 复用 / debug。
- **不**调 `/talk-cmo-prep` 或 `/talk-cmo`。本 skill 是终点。

## 引用资源

| 资源 | 位置 | 用途 |
|---|---|---|
| `publish.sh` | 同 skill | 上 GitHub gist，向后兼容旧 talk-cmo 记录 |
| `recall.sh` | 同 skill | 列 / 模糊搜历史 handout 稿 |
| `templates/handout.html.tpl` | 同 skill | CMO-clean 终版模板（无交互、无 copy 按钮） |
| `~/.claude/talk-cmo/prep/<prep_id>/10items.json` | prep 阶段产出 | scanner 原始扫描结果（用于 evidence 校验） |
| `~/.claude/talk-cmo/prep/<prep_id>/scan-meta.json` | prep 阶段产出 | repo_path / cmo_name / round |
| `~/.claude/talk-cmo/prep/<prep_id>/workflow.html` | prep 阶段产出 | 回写 ③ ④ 阶段为 ✅ |
| `~/.claude/talk-cmo/index.jsonl` | publish.sh 写 | handout 发布历史 |
