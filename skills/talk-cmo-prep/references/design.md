# talk-cmo · 视觉与文本准则

```
   ┌────────────────────┐  ┌────────────────────┐
   │  /frontend-design  │  │     /talk-cmo      │
   │  抽象设计哲学       │──→  落地到本 skill 的  │
   │  (Editorial / Bold)│  │  具体细则与配色     │
   └────────────────────┘  └────────────────────┘
                              │
                              ▼
                         CMO 主体视图 + 开发者可折叠证据
```

本文件把 `/frontend-design:frontend-design` 的抽象准则落到 talk-cmo 一页准备稿的具体决策。每次渲染都按这里的细则走，不要回到「Inter + 中性灰 + 紫色渐变」的 AI SaaS 默认。

## 1. 美学方向（必选一种 · 默认 Editorial Magazine）

`/frontend-design` 强调「commit to a BOLD aesthetic direction」。talk-cmo 的内容是工作 brief，最贴近的极端是：

- **Editorial / 编辑部 brief**（**默认**）：杂志风、纸感背景、深墨衬线标题、左侧编号侧栏、文字密度可控、可打印。CMO 拿到链接像翻一份 internal memo；开发者读起来像看技术评审 brief。
- 可选切换：当用户明确要求其他方向（minimalist、retro-futuristic、playful）时再换；默认不换。

## 2. 字体（绝不用 Inter / Roboto / Arial / system-ui）

| 角色 | 字体 | 用途 |
|---|---|---|
| 显示标题 | **Fraunces**（display-cut，opsz≥48） | h1 / 大编号 / pull quote |
| 西文正文 | **Newsreader** 或 **Fraunces**（opsz 14） | 西文段落、英文术语 |
| 中文正文 | **Noto Serif SC**（500 weight 正文，700 标题） | 所有中文段落（这是 load-bearing — Noto Serif SC 必须真的承载正文，不要 fallback 到系统宋体） |
| 等宽 | **JetBrains Mono** 或 **IBM Plex Mono** | 折叠证据里的路径、命令、grep 输出 |

引入方式：Google Fonts `<link>` 一次性引入；`font-display: swap` 避免 FOIT。

## 3. 配色（warm paper + 深墨 + 一抹锐色）

```
  --paper        #f4efe3   纸色背景（暖米黄，避免冷蓝白）
  --ink          #1a1a1a   主墨色（不要纯黑 #000）
  --muted        #6f6a5d   副墨色（注释、元信息）
  --rule         #d9d3c2   分隔横线、卡片描边
  --accent       #3d4f24   橄榄绿主导色（标题点缀、首字下沉、链接）
  --pending      #b04a1f   待 CMO 补充 chip 的烧橙红（必须在纸色背景上对比鲜明）
  --pending-bg   #fbe9dc   chip 的浅色背景
  --ops          #2c4b73   运营补充段的靛蓝（与橄榄绿冷热对比）
  --ops-bg       #e8eef8   运营补充浅蓝底
```

「dominant colors with sharp accents」原则：纸色 + 深墨占 80% 视觉，橄榄绿和烧橙红只用在标题数字、`[待 CMO 补充]` chip、首字下沉等关键节点。**禁止全页用紫色渐变、青绿色渐变、彩虹 CTA**。

## 4. 版式（编辑部 brief · 左栏编号 + 右栏正文）

```
+--------+-----------------------------------------+
|        |                                         |
|   01   |   问题 / 痛点                            |
|        |   核心检查问题（小字斜体灰）               |
|        |                                         |
|        |   主答案段落（黑墨，CMO 读这一段）         |
|        |                                         |
|        |   [待 CMO 补充] chip 在此处明显出现       |
|        |                                         |
|        |   [运营补充] 蓝底块（02/05/06/10 才有）   |
|        |                                         |
|        |   > 证据出处（可折叠）                    |
|        |                                         |
+--------+-----------------------------------------+
```

- 左栏宽度 ~80–100px，仅显示大编号（Fraunces 60px）
- 右栏宽度 max 580px，正文 16-17px 行距 1.7
- 分章用细横线（1px solid var(--rule)），不要厚色块
- 整页 max-width 760px，居中
- mobile (≤480px)：左栏编号上移到正文上方，单列堆叠

## 5. 双视图的实现（CMO 默认看到 / Developer 展开看到）

每一项的 `<section>` 由 4 块组成：

1. **业务标题 + 核心检查问题**（必显）
2. **主答案段落 · 业务语言**（必显）—— 这是 CMO 阅读的主体
3. **运营补充 / `[待 CMO 补充]` chip + 下次确认动作**（按项目而定）
4. **`<details><summary>证据出处</summary>...</details>`**（必显，默认折叠）—— CMO 不点开；开发者点开能看到 `README.md:L3`、`app/api/agents/route.ts`、grep 命令、commit hash

折叠区里允许使用等宽字体和路径。**主答案段落严禁出现 `*.tsx` / `/path` / env 变量** —— 这些必须挪到折叠区。

## 6. `[待 CMO 补充]` chip 设计（载重元素）

这是 CMO 一眼看到「这里需要她回答」的视觉锚。规范：

- 文字：`待 CMO 补充`（固定 6 字）
- 形态：圆角矩形 chip，烧橙红描边 + 浅橙底 + 烧橙红文字
- 字号：12px、letter-spacing 0.05em
- 位置：紧跟在导致该状态的句子末尾，inline
- 必须跟着一行**「下次确认动作：……」**，否则 chip 无意义

## 7. 动效（克制 · 一次性页面加载）

`/frontend-design` 鼓励「one well-orchestrated page load with staggered reveals」。本 skill 的页面加载动画规则：

- 顶部 masthead + 第一项 section 立即出现
- 后续 9 项按 80ms 间隔依次淡入 + 上移 6px
- 总动画时长 ≤ 800ms
- **必须**满足 `@media (prefers-reduced-motion: reduce) { * { animation: none !important } }`
- 不做任何 hover / scroll-triggered 效果（这是工作稿，不是 landing page）

## 8. 背景与装饰

- 主背景：`--paper` 纯色 + 一层**极淡的 SVG noise**（opacity 0.04）做纸感
- 不要使用：gradient mesh、几何彩色装饰、动态形状、CSS noise generator hack
- 卡片：1px solid `--rule` 描边 + `#fffdf6` 白纸内底
- 首字下沉（drop cap）在 01 项使用一次作为编辑部章法暗示，其他项目不要

## 9. 打印 & 截屏友好

CMO 可能会：
- 在浏览器里读完链接
- Cmd+P 打印当面讨论
- 截图发到内部群

为此：

```css
@media print {
  body { background: white; }
  section.item { break-inside: avoid; page-break-inside: avoid; }
  details { display: block; }
  details > summary { display: none; }
  /* 打印时证据出处展开 */
}
```

## 10. 反面教材（绝不出现）

- ❌ Inter / Roboto / system-ui / SF Pro / 苹方 / 微软雅黑作为主字体
- ❌ 紫色或青绿色渐变背景
- ❌ 居中 hero 大图 + CTA 按钮
- ❌ Emoji（除非用户明确要求）
- ❌ 阴影 / Glassmorphism / Neumorphism / 卡片浮起效果
- ❌ 「赋能」「降本增效」「一站式」「闭环」「Smart」「Pro」「AI-powered」等空词
- ❌ 把代码路径、commit hash、env 变量名放在主答案段落
- ❌ 没有「下次确认动作」的 `[待 CMO 补充]` chip

## 11. 参考资料 / 致谢

- `/frontend-design:frontend-design` skill —— 提供基础设计哲学
- `~/.claude/plugins/marketplaces/claude-plugins-official/plugins/frontend-design/skills/frontend-design/SKILL.md`
- 灵感参照（不要直接抄）：Aesop 产品页、Frieze magazine 内文、N+1 magazine、Are.na profile pages

> **致开发者**：渲染时**读这份 design.md + templates/prep.html.tpl**，理解结构与配色，但**为具体产品 / CMO 重写一份 HTML**，不要套壳。编辑部 brief 的精髓是「每份都为这个内容专门排版」。
