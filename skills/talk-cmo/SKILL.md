---
name: talk-cmo
description: By-hand trigger only. When the user types /talk-cmo, orchestrate a 3-step plugin workflow that prepares a Simplified-Chinese editorial-magazine HTML one-pager for a marketing/CMO conversation. Step 1 detects the cwd git repo and asks who the user is meeting with. Step 2 hands off to /talk-cmo-prep (hidden) which aggressively scans the repo, pre-fills the 10-item checklist, and pops an interactive HTML with a copy-prompt button. Step 3 waits for the user to paste the copy-prompt output, then hands off to /talk-cmo-handout (hidden) for 4-point double verification and gist publish. Do NOT auto-trigger on phrases like "marketing", "CMO", "营销", "运营" — only run when the user explicitly invokes /talk-cmo.
---

```
                      ┌────────────────────────────────┐
                      │   /talk-cmo  (orchestrator)     │
                      └────────────────────────────────┘
                                  │
            ┌─────────────────────┼─────────────────────┐
            │ ① 检测 cwd          │  ② 收集会话 meta    │
            │   git repo          │  (CMO 名 / 第几次)  │
            └─────────────────────┴─────────────────────┘
                                  │
                                  ▼
                  ┌──────────────────────────┐
                  │ /talk-cmo-prep (hidden)  │   ← 扫 repo + 渲交互页
                  └──────────────────────────┘
                                  │
                  ┌───────────────┴──────────────┐
                  │  弹 workflow.html + prep.html │
                  │  卡住，等用户粘贴 copy-prompt │
                  └───────────────┬──────────────┘
                                  │
                                  ▼
                 ┌────────────────────────────┐
                 │ /talk-cmo-handout (hidden) │  ← 4 项双验证 + gist publish
                 └────────────────────────────┘
                                  │
                                  ▼
                       CMO 拿到 gist URL
```

# talk-cmo · 编排 skill

这是 `talk-cmo-suite` plugin **唯一对用户可见**的入口。本 skill 自己不扫 repo、不渲染 HTML、不发布 gist —— 它只跑状态机，把活分派给两个内部 sub-skill：

- `talk-cmo-prep`（hidden）：扫 repo 预填 10 项 + 渲染交互 HTML
- `talk-cmo-handout`（hidden）：双验证 + 渲染终版 + 发布 gist

## 触发约束 / Trigger discipline

- **唯一触发条件**：用户在当前 turn 显式输入 `/talk-cmo` 或 `talk-cmo` 作为命令。
- **不要**因为对话里出现「营销」「marketing」「CMO」「运营」「增长」「跟 X 聊聊」就自动启动。
- 多个 skill 同时被考虑时，本 skill 优先级最低：只有用户明确点名才动。

## 状态机 / State machine

### S0: 入参收集

用户敲 `/talk-cmo` 时：

1. 探测 cwd：`git rev-parse --show-toplevel 2>/dev/null`。
   - 若返回 git repo 根目录 → `REPO_PATH = <返回值>`、`SLUG = $(basename $REPO_PATH)`。
   - 若不在 git repo → 用 AskUserQuestion 列 `/Users/m1/projects/` 下的目录候选，让用户选；或允许用户给绝对路径。
2. 询问会话 meta（一次 AskUserQuestion 三个问题）：
   - `CMO_NAME`：跟谁聊（CMO 姓名 / 内部代称），默认「CMO」。
   - `ROUND`：第几次跟她聊（首次 / 阶段汇报 / 复盘），默认「首次」。
   - `FOCUS_ITEMS`：有没有指定要重点准备的项目编号（01–10，多选 / 不限），默认全 10 项。
3. 生成 `PREP_ID = <SLUG>-<YYYY-MM-DD-HHMM>`，例如 `medflow-2026-05-20-2103`。

### S1: 调 prep skill

把以下入参传给 `/talk-cmo-prep`：

```
{
  "repo_path": "<REPO_PATH>",
  "prep_id":   "<PREP_ID>",
  "cmo_name":  "<CMO_NAME>",
  "round":     "<ROUND>",
  "focus_items": [<编号列表>]
}
```

由于子 skill 没法被这里用 Skill tool 直接 invoke（它们是 hidden、靠 description 在 router 层被识别），本 skill 的做法是：**直接照 prep skill 的 SKILL.md 步骤把 prep 流程跑在当前会话里**——也就是说 prep skill 的步骤序列被 orchestrator 当作内嵌 routine 执行。这是 hidden sub-skill 在当前 plugin 体系里的标准复用方式（与 brightdata-fix 的几个 sub-skill 同样的约定）。

具体来说，按 `~/.claude/local-marketplaces/talk-cmo-suite/skills/talk-cmo-prep/SKILL.md` 的 Phase A–E 走完：

- Phase A: 跑 `scan-repo.sh` → 写 `~/.claude/talk-cmo/prep/<PREP_ID>/10items.json` + `repo-scan.log`
- Phase B: 渲 `prep.html`（交互式，base64 copy 按钮）
- Phase C: 渲 `workflow.html`（4 阶段状态板）
- Phase D: `open` 两页
- Phase E: 在 chat 输出引导句，**停在这里**等用户粘贴

### S2: 等用户粘贴

chat 输出：

> ✅ 已扫完 repo + 弹出两个本地 HTML。请在浏览器里：
> 1. 看 `workflow.html` 总览（左侧）—— 当前停在「③ handout ⏳ 等粘贴」。
> 2. 在 `prep.html` 里逐项核对/补全 10 项答案。
> 3. 点底部 `[Copy Handout Prompt]` 按钮 → 把剪贴板内容（一行 `/talk-cmo-handout prep-id=... payload-b64=...`）粘回这里。

然后本 skill 的当前 turn 结束。**不要**主动 schedule wake-up，**不要**轮询任何东西。

### S3: 用户粘贴 → 触发 handout

当用户在下一 turn 粘贴的内容以 `/talk-cmo-handout ` 开头时，按 `~/.claude/local-marketplaces/talk-cmo-suite/skills/talk-cmo-handout/SKILL.md` 的 Phase A–E 把 handout 流程跑在当前会话里：

- Phase A: 解析 `prep-id=<id>` 与 `payload-b64=<b64>`，base64 decode → JSON。
- Phase B: 4 项双验证（证据路径仍存在 / CMO 视图无 jargon / `[待 CMO 补充]` 有下次动作 / 02·05·06·10 运营补充非空）。任一失败 → 报具体哪条不过，停止，让用户回 `prep.html` 改后再 copy 一次。
- Phase C: 渲 `handout.html`（终版只读 CMO-clean）。
- Phase D: `bash skills/talk-cmo-handout/publish.sh <handout.html>` → gist URL → append `~/.claude/talk-cmo/index.jsonl`。
- Phase E: `open` rendered URL，回写 `workflow.html` 第 3、4 阶段为 ✅ + 真实链接。

注意：用户也可能在更晚的 turn（甚至 24 小时后）粘贴。本 skill 不维护跨 turn 内存——`prep-id` 自带，handout 靠它去 `~/.claude/talk-cmo/prep/<PREP_ID>/` 找上下文（`10items.json` 含原始扫描值与 evidence pointers）。

## 显式不做的事

- **不**复制 prep / handout 的具体扫描配方、HTML 渲染逻辑、验证规则到本 SKILL.md。那些是 sub-skill 的内部细节；本 skill 只做调度。
- **不**直接 `gh gist create`。所有 gist 发布只走 handout skill 的 `publish.sh`。
- **不**在没有 PREP_ID 的情况下接收 `/talk-cmo-handout`——若用户没经过 prep 直接粘 handout 触发串，提示她先 `/talk-cmo`。
- **不**在用户没明确粘 copy-prompt 时假装她「应该」要 handout 了。卡在 S2 是设计意图。

## 引用资源

| 资源 | 位置 | 用途 |
|---|---|---|
| `/talk-cmo-prep` SKILL.md | 同 plugin `skills/talk-cmo-prep/SKILL.md` | S1 的 routine 来源 |
| `/talk-cmo-handout` SKILL.md | 同 plugin `skills/talk-cmo-handout/SKILL.md` | S3 的 routine 来源 |
| `/frontend-design:frontend-design` | `~/.claude/plugins/marketplaces/claude-plugins-official/plugins/frontend-design/` | prep / handout 模板继承的视觉准则 |
| `/talk-html` 风格 | `~/.claude/skills/talk-html/` | workflow.html.tpl 的视觉参照 |
| `~/.claude/talk-cmo/index.jsonl` | 持久化 | handout 发布历史，向后兼容旧版 talk-cmo 记录 |
