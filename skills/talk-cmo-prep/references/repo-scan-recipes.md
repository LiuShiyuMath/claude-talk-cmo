# repo-scan-recipes · 10 项扫描配方

```
   repo/                            ┌─ 01 痛点
   ├── README*                ─────┤  04 价值主张
   ├── package.json / pyproject     │  07 差异化
   ├── app/ pages/ routes/    ─────┼─ 05 功能
   ├── docs/personas.md       ─────┤  06 路径
   ├── docs/competitive.md         │
   ├── docs/market.md         ─────┤  02 用户
   ├── pricing/ stripe/       ─────┤  08 市场
   ├── components/share/refer ─────┤  09 商业模式
   └── analytics/utm/         ─────┘  10 增长
```

scan-repo.sh 按这份配方扫每一项，每项输出 `{value, confidence, evidence: [{path, line, snippet}]}`。

**confidence 三档**：
- `high`：有结构化证据（如 pricing route + 价格常量 + Stripe SDK 调用）→ 直接预填，不标 `[待用户确认]`
- `medium`：关键词命中但要人解释（如 README 提到 "for restaurant managers" 没拆分层）→ 预填 + 提示「请确认」
- `low`：完全没找到 → 留空 + 标 `[待用户确认]`

下面每一项给出：**扫描目标**、**grep / 文件位置**、**confidence 判定**、**默认 fallback 值**。

---

## 01 · 问题 / 痛点

- **扫描目标**：用户痛点叙述 + 现状凑合方案
- **位置 / 命令**：
  - `README.md` / `README*` 首段（`head -n 80`）匹配 `Why|Problem|问题|痛点|背景|为什么|挑战|Challenge`
  - landing `app/page.tsx` 或 `pages/index.tsx` 或 `index.html` 的 hero copy
  - GitHub issue label 含 `pain` / `user-research` 的最近 5 条
  - `docs/CONTEXT.md` 若存在
- **confidence**：
  - `high`：找到完整段落（>100 字）含 "before/after" 对比叙述
  - `medium`：找到一句话痛点描述
  - `low`：只找到产品名 + slogan，没有痛点表述
- **fallback**：`[待用户确认] 用户在什么场景下遇到什么麻烦，现在是怎么凑合解决的？`

## 02 · 目标用户

- **扫描目标**：具体身份、行为、付费能力 + 运营分层（新/活跃/沉默/流失 · 付费/免费）
- **位置 / 命令**：
  - `README*` 段落含 `for whom|who is this for|目标用户|适用|面向|target user`
  - `docs/personas.md` / `docs/users.md` / `docs/audience.md`
  - landing 受众段（`<section.*audience` / `<section.*for-`）
  - `package.json` 的 `keywords` 字段也可侧面看
  - **运营分层数据**：grep `analytics|funnel|cohort|retention|churn|MAU|DAU|ARR|MRR|conversion`
- **confidence**：
  - `high`：找到 `docs/personas.md` 列出 ≥2 个具体 persona（含年龄/职位/痛点）
  - `medium`：只有 README 一两句宽泛描述
  - `low`：只能从 `package.json` keywords 推断
- **fallback**：`[待用户确认] 三个真实用户的名字 / 公司 / 部门 + 预算审批人 + 预算池子`
- **运营 fallback**：`[待用户确认] 新/活跃/沉默/流失 + 付费/免费分层比例与现成数据来源`

## 03 · 使用场景

- **扫描目标**：时间 / 环境 / 设备 / 协作链
- **位置 / 命令**：
  - `README*` screenshots / GIF / demo 链接 → 看截图里展示的设备形态
  - 路由树是否区分 `mobile` / `desktop` / `responsive`
  - `next.config.js` / `tailwind.config.js` 看 mobile breakpoint 是否被特殊处理
  - PWA manifest 看 `display` / `orientation`
  - Code 中的 `useMediaQuery|window.matchMedia|viewport` 用法
- **confidence**：
  - `high`：找到 demo 视频/图文同时显示 device + 场景
  - `medium`：只能从 responsive design 推断设备
  - `low`：找不到使用场景的描述
- **fallback**：`[待用户确认] 周一上午 10 点 / 区域经理 / 门店巡查 / 手机端 / WiFi 不稳 ... 这种具体描述`

## 04 · 价值主张

- **扫描目标**：一句话价值（区别于功能本身）
- **位置 / 命令**：
  - `README.md` 第一行 `# <name>` 下的第一句话（通常是 tagline）
  - `package.json` `description` 字段
  - landing hero `<h1>` / `<h2>` 一级标题文案
  - `<meta name="description">` 与 OpenGraph `og:description`
- **confidence**：
  - `high`：README + meta description + landing hero **三者一致** 且不含「赋能/降本」空词
  - `medium`：三者不一致或含一个空词
  - `low`：完全空 / 全是空词
- **fallback**：`[待用户确认] 一句话价值（不要功能名词，不要赋能/一站式）`

## 05 · 主要 / 次要功能

- **扫描目标**：路由树 + 导航 + feature flags → 主功能 / 次功能 / Aha
- **位置 / 命令**：
  - 路由：`find app pages src/routes -name 'page.tsx' -o -name 'index.tsx' -o -name '*.route.ts' 2>/dev/null | head -50`
  - 导航组件：grep `<nav|<Nav|Sidebar|MainMenu` → 看条目顺序（第一条多半是主功能）
  - feature flags：grep `FEATURE_|FLAG_|enabled\(.*flag` 或 LaunchDarkly / GrowthBook SDK 调用
  - **Aha 信号**：grep `aha|first.*success|onboarding.*complete|tutorial.*done|user.*activated`
- **confidence**：
  - `high`：路由 ≤ 8 条且导航顺序明显，可推断主/次
  - `medium`：路由 8–20 条但仍可分主
  - `low`：路由 >20 条且看不出层级，或全是 admin/internal route
- **fallback**：`[待用户确认] 主功能 1 个 + 次功能 2-3 个，每个标注是拉新/留存/变现`
- **运营 fallback**：`[待用户确认] Aha Moment 发生在哪一步 + 当前到达率`

## 06 · 核心使用路径

- **扫描目标**：onboarding → 首次完成核心动作 的最短链路
- **位置 / 命令**：
  - onboarding 路由：`grep -r "onboard\|setup\|welcome\|getting-started" app/ pages/ src/ 2>/dev/null --include='*.tsx' --include='*.ts' -l | head -10`
  - 首屏 CTA：landing hero 的 button text + href
  - analytics events：grep `track\(|analytics\.\|posthog\.\|mixpanel\.\|amplitude\.\|gtag\(` 找出 funnel 事件名
  - 漏斗常量：grep `FUNNEL_|STEP_|STAGE_`
- **confidence**：
  - `high`：能从 analytics events 推出 ≥3 级漏斗事件
  - `medium`：只有 onboarding 路由顺序
  - `low`：找不到任何 funnel 痕迹
- **fallback**：`[待用户确认] 从首次启动到第一次完成核心动作最少几步`
- **运营 fallback**：`[待用户确认] 3 级以上转化漏斗每级转化率 + 用户生命周期值钱/流失节点`

## 07 · 差异化与竞品

- **扫描目标**：竞品列表 + 根本差异
- **位置 / 命令**：
  - `README*` 段落含 `vs |compared to|alternatives|对比|相比|区别|不同`
  - `docs/competitive.md` / `docs/competitors.md` / `docs/alternatives.md`
  - landing 对比表（`<table>` 含其他产品名）
  - GitHub topics 与 keywords 反查 awesome lists
- **confidence**：
  - `high`：找到 `docs/competitive.md` 列出 ≥3 竞品并标差异
  - `medium`：README 提到 1–2 竞品但没差异化分析
  - `low`：找不到任何竞品引用
- **fallback**：`[待 CMO 补充] 3 个真实替代方案 + 根本差异 + 用户感知差异 + 切换成本`

## 08 · 市场

- **扫描目标**：TAM / SAM / SOM + 增速 + 阶段
- **位置 / 命令**：
  - `docs/market.md` / `docs/biz.md`
  - README 段落含 `market|TAM|SAM|industry|行业|市场|赛道`
  - 招股书 / pitch deck 若在 repo（`*.pdf` / `pitch*` / `deck*`）
  - 数据来源引用（艾瑞 / IDC / Gartner / 36kr / 行业报告 URL）
- **confidence**：
  - `high`：找到结构化 TAM/SAM 估算 + 数据源
  - `medium`：只有一句「市场规模 X 亿」
  - `low`：完全找不到
- **fallback**：`[待 CMO 补充] 用 TAM/SAM/SOM 粗算；建议来源：行业协会报告 / 公开招投标数据 / 友商财报`

## 09 · 商业模式

- **扫描目标**：付费方 + 计价模式 + 客单价 + 续费理由
- **位置 / 命令**：
  - pricing 路由：`grep -rE "pricing|price|plan|billing|subscribe" app/ pages/ --include='*.tsx' -l | head -10`
  - Stripe / Paddle / Lemon Squeezy SDK 调用：grep `stripe|paddle|lemonsqueezy|alipay|wechatpay`
  - env：grep `PRICE_ID|PLAN_ID|TIER_ID` `.env*` `.env.example` `wrangler.toml`
  - `package.json` 的 `dependencies` 含 `@stripe/stripe-js` 等
- **confidence**：
  - `high`：找到 pricing route + price constants + Stripe SDK 调用
  - `medium`：找到 pricing route 但没价格常量
  - `low`：找不到任何付费痕迹（可能是开源 / 内部工具）
- **fallback**：`[待用户确认] 付费方 = 使用方？计价模式（席位/用量/一次性/抽佣）+ 客单价区间`

## 10 · 增长杠杆

- **扫描目标**：内容 / 社交 / 激励 / 供给侧 + 双边产品的供需关系
- **位置 / 命令**：
  - referral / invite 代码：`grep -rE "refer|invite|invitation|share" app/ src/ pages/ components/ --include='*.tsx' -l | head -10`
  - UTM 处理：grep `utm_source|utm_campaign|utm_medium`
  - 社交分享按钮：grep `twitter\|x\.com|linkedin\|weibo\|wechat.*share`
  - SEO / sitemap：`sitemap.xml` / `app/sitemap.ts` / `next-sitemap.config.js`
  - **双边判断**：grep `supplier|buyer|seller|merchant|matching|两边|双边|marketplace`
- **confidence**：
  - `high`：找到 ≥2 类杠杆代码痕迹（如 referral + UTM）
  - `medium`：只找到 1 类
  - `low`：完全找不到增长机制
- **fallback**：`[待 CMO 补充] 实际跑出来的获客渠道前 3 + ROI + 哪个杠杆 CMO 最容易接管`
- **运营 fallback**：`[N/A 若单边产品 / 否则待用户确认] 供给紧 vs 需求紧 + 先做大哪一边`

---

## 通用扫描准则

- **不要假装找到了**：grep 没命中就标 `low confidence + [待用户确认]`，不要让 LLM 编。
- **evidence 必须真实**：每条 evidence 的 `path` 必须 `test -f` 通过，`line` 必须能 `sed -n "${line}p"` 出对应文本。
- **片段截短**：snippet 最多 200 字符，超长用 `...` 截。
- **路径相对 REPO_PATH**：写入 10items.json 时所有 path 都是相对路径，便于 handout 阶段 re-grep 验证。
- **跨平台**：用 BSD-compatible grep / find（避免 GNU-only `-P` PCRE）；macOS 默认 BSD。
