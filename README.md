```
   ┌──────────────────────────────────────────────────────────────────┐
   │                     talk-cmo-suite (v0.2.0)                       │
   │                                                                   │
   │   3 talk-cmo skills  +  9 vendored marketing skills               │
   │   ──────────────────    ─────────────────────────                 │
   │   talk-cmo (visible)    competitive-brief                         │
   │   talk-cmo-prep         campaign-plan                             │
   │   talk-cmo-handout      content-creation                          │
   │                         draft-content                             │
   │                         email-sequence                            │
   │                         brand-review                              │
   │                         performance-report                        │
   │                         seo-audit                                 │
   │                         start                                     │
   │                                                                   │
   │   + .mcp.json (Slack / Canva / Figma / HubSpot / Amplitude /     │
   │                Notion / Ahrefs / Similarweb / Klaviyo /          │
   │                Supermetrics)                                     │
   └──────────────────────────────────────────────────────────────────┘
```

# talk-cmo-suite

End-to-end CMO conversation toolkit.

## 内容 / What's inside

### A. talk-cmo 3-skill workflow（自研）

| skill | 可见 | 职责 |
|---|---|---|
| `talk-cmo` | ✅ | 编排器。检测 cwd repo → 调 prep → 等用户粘 copy-prompt → 调 handout |
| `talk-cmo-prep` | ❌ (`INTERNAL:` 前缀) | 扫 cwd git repo → 预填 10 项 + confidence + 证据 → 渲交互 prep.html（含 Copy Handout Prompt 按钮）+ workflow.html（4 阶段状态板，/talk-html 风格）→ open 两页 → 卡住等粘贴 |
| `talk-cmo-handout` | ❌ | 解码 base64 payload → 4 项 double-verification（证据路径仍存在 / CMO 视图无开发者 jargon / `[待 CMO 补充]` 有下次确认动作 / 02·05·06·10 运营补充非空）→ 渲 handout.html（CMO-clean 终版）→ publish gist → 回写 workflow.html ✅ |

详细 SKILL.md 见各子目录。状态机入口：`/talk-cmo`。

### B. Marketing 工具集（vendored from anthropics/knowledge-work-plugins）

直接从 `~/.claude/plugins/marketplaces/knowledge-work-plugins/marketing/skills/` 拷过来，没有改动：

| skill | 触发场景（节选） |
|---|---|
| `competitive-brief` | 销售 battlecard / 竞品定位差距 / 竞品动作影响评估 |
| `campaign-plan` | 营销活动企划 |
| `content-creation` | 内容生产编排 |
| `draft-content` | 博客 / 社媒 / 邮件 / landing / press release / 案例 |
| `email-sequence` | 邮件 sequence |
| `brand-review` | 品牌一致性审查 |
| `performance-report` | 营销效果汇报 |
| `seo-audit` | SEO 全维度审计 |
| `start` | 一条命令跑全套竞品分析（编排，输出 talk-html hub） |

Vendored 资源：
- `skills/{9 个}` — 上游 SKILL.md 原样
- `.mcp.json` — 11 个 HTTP MCP server（Slack / Canva / Figma / HubSpot / Amplitude / Amplitude-EU / Notion / Ahrefs / Similarweb / Klaviyo / Supermetrics）
- `CONNECTORS.md` — 上游对各连接器的说明
- `MARKETING-LICENSE` — 上游 LICENSE 副本（避免与 talk-cmo-suite 自己的 LICENSE 混）

来源 commit：当前 user 安装的 `~/.claude/plugins/marketplaces/knowledge-work-plugins/marketing/`（2026-05-14 拉取的版本）。

## 与上游 marketing plugin 的关系 / Coexistence

如果用户**同时启用** `knowledge-work-plugins:marketing` 与 `talk-cmo-suite`：

- skill 不冲突：Claude Code 用 plugin 命名空间区分，会同时存在 `marketing:competitive-brief` 与 `talk-cmo-suite:competitive-brief`。
- MCP 服务器**会重复注册**同一 URL。这通常没问题（指向同一远端），但 OAuth callback port `3118`（Slack）在两次注册时可能冲突。若遇到 OAuth 失败，禁用其中一个 plugin 的 `.mcp.json` 即可。
- 推荐：**只 enable 一边**。如果你主要用 talk-cmo 工作流，enable talk-cmo-suite 一个就够；如果用 knowledge-work 完整套件，就走上游。

## 状态文件 / Stateful directories

```
~/.claude/talk-cmo/                     # 沿用旧 talk-cmo 路径，向后兼容
├── index.jsonl                          # handout 发布历史（每行一条 JSON）
├── pages/                               # handout HTML 本地副本
└── prep/<prep-id>/                      # 每次 /talk-cmo 会话的工作目录
    ├── repo-scan.log                    # scan-repo.sh 原始 grep 输出
    ├── scan-meta.json                   # repo_path / cmo_name / round 等
    ├── 10items.json                     # scanner 结构化结果（含 confidence + evidence）
    ├── prep.html                        # 交互式可编辑表单
    └── workflow.html                    # 4 阶段状态板（handout 会回写）
```

## 端到端流程 / End-to-end

```
$ cd /Users/m1/projects/<某 repo>
$ /talk-cmo                              # 在 Claude Code 里敲
   ↓
talk-cmo 询问 CMO 姓名 / 第几次 / 重点项目
   ↓
talk-cmo-prep 扫 repo → 弹两页（workflow.html + prep.html）→ 卡住
   ↓
用户在 prep.html 里编辑 10 项 → 点 [Copy Handout Prompt]
   ↓
用户粘 /talk-cmo-handout prep-id=... payload-b64=... 回 chat
   ↓
talk-cmo-handout 4 项校验 → 渲终版 → publish gist → open URL
   ↓
workflow.html 第 3、4 阶段从 ⏳ 变 ✅ + 真实 gist 链接
   ↓
把 gist URL 发给 CMO
```

之后若要做更深的营销动作（竞品研究 / 写 email / SEO 审计 / 看 Amplitude 数据），直接调本 plugin 的：
- `/talk-cmo-suite:competitive-brief <竞品>`
- `/talk-cmo-suite:campaign-plan`
- `/talk-cmo-suite:draft-content`
- `/talk-cmo-suite:seo-audit`
- `/talk-cmo-suite:performance-report`
- ...

## 回滚 / Rollback

- 整个 plugin：`rm -rf ~/.claude/local-marketplaces/talk-cmo-suite/`
- 只回滚 marketing 部分：删 `skills/{brand-review,campaign-plan,competitive-brief,content-creation,draft-content,email-sequence,performance-report,seo-audit,start}/` + `.mcp.json` + `CONNECTORS.md` + `MARKETING-LICENSE`，回到 v0.1.0 manifest。
- 老 talk-cmo skill 还在 `~/.claude/skills/talk-cmo/`（renamed `name: talk-cmo-legacy` + DEPRECATED），SKILL.md.bak.20260520 是上一版。
