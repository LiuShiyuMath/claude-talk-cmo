<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{{product_name}} · 与 {{cmo_name}} 的准备稿 · {{date}}</title>
<!-- talk-cmo-meta {{meta_json}} -->
<!--
  ============================================================
  talk-cmo-handout · final CMO-clean editorial template
  ============================================================
  This is the FINAL HANDOUT — readonly, CMO-facing, gist-published.
  Differences vs prep.html.tpl:
  - NO textareas, NO copy button
  - Drop-cap on item 01 (editorial章法暗示)
  - Print-friendly @media print rules
  - meta comment uses `talk-cmo-meta` (backward-compatible with old publish.sh)

  Per-page slots:
    {{product_name}}     product display name in zh-CN
    {{cmo_name}}         the marketing teammate's name / alias
    {{date}}             YYYY-MM-DD
    {{round}}            "1" for first conversation, "2" for follow-up, ...
    {{meta_json}}        single-line JSON for publish.sh/recall.sh

    {{deck_paragraph}}   masthead deck (1-2 sentences, CMO-readable)

  Per-section slots (XX = 01..10):
    {{item_XX_main}}         main answer — business language only
    {{item_XX_ops}}          operations supplement (only 02 / 05 / 06 / 10)
    {{item_XX_evidence}}     collapsed details — repo paths, grep, line numbers

  Hard rules:
  - Main answer paragraph MUST be in business language only.
    NO file paths, NO route names, NO env vars, NO commit hashes.
  - Every [待 CMO 补充] chip MUST be followed by a concrete
    "下次确认动作：..." sentence (rendered as .nextStep block).
  - For items 02, 05, 06, 10 the .ops block is required;
    for the other 6 items it must NOT render.
  - The handout skill has already verified the above 4 invariants
    via 4-point double verification. If any slot would violate them,
    the handout skill should have failed earlier — not silently shipped.
  ============================================================
-->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,400;9..144,500;9..144,600;9..144,700&family=Newsreader:opsz,wght@6..72,400;6..72,500&family=Noto+Serif+SC:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
<style>
  :root {
    --paper:    #f4efe3;
    --ink:      #1a1a1a;
    --muted:    #6f6a5d;
    --rule:     #d9d3c2;
    --accent:   #3d4f24;
    --pending:  #b04a1f;
    --pending-bg: #fbe9dc;
    --ops:      #2c4b73;
    --ops-bg:   #e8eef8;
    --serif:    "Fraunces", "Noto Serif SC", ui-serif, Georgia, "Hiragino Mincho ProN", "Source Han Serif SC", serif;
    --body:     "Newsreader", "Noto Serif SC", ui-serif, Georgia, "Hiragino Mincho ProN", serif;
    --mono:     "JetBrains Mono", ui-monospace, "SFMono-Regular", Menlo, monospace;
  }
  *, *::before, *::after { box-sizing: border-box; }
  html, body {
    margin: 0; padding: 0;
    background: var(--paper); color: var(--ink);
    font-family: var(--body); font-size: 17px; line-height: 1.72;
    font-feature-settings: "ss01", "ss02", "kern", "liga";
    -webkit-font-smoothing: antialiased; text-rendering: optimizeLegibility;
  }
  body::before {
    content: ""; position: fixed; inset: 0; pointer-events: none; z-index: 0; opacity: 0.04;
    background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='160' height='160'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%25' height='100%25' filter='url(%23n)'/></svg>");
  }
  main { position: relative; z-index: 1; max-width: 880px; margin: 0 auto; padding: 64px 32px 96px; }

  .masthead { border-bottom: 1px solid var(--ink); padding-bottom: 22px; margin-bottom: 44px; }
  .masthead .kicker { font-family: var(--mono); font-size: 11px; letter-spacing: 0.18em; text-transform: uppercase; color: var(--muted); margin-bottom: 14px; }
  .masthead .kicker .dot { display: inline-block; width: 6px; height: 6px; background: var(--accent); border-radius: 50%; vertical-align: middle; margin: 0 8px 2px 0; }
  .masthead h1 { font-family: var(--serif); font-weight: 500; font-size: clamp(32px, 5vw, 46px); line-height: 1.08; margin: 0 0 18px 0; letter-spacing: -0.012em; }
  .masthead h1 em { font-style: italic; color: var(--accent); font-weight: 400; }
  .masthead .deck { font-family: var(--body); font-size: 18px; line-height: 1.55; color: var(--ink); max-width: 640px; margin: 0; }
  .masthead .byline { margin-top: 16px; font-family: var(--mono); font-size: 11.5px; color: var(--muted); letter-spacing: 0.04em; }

  .howto { margin: 36px 0 48px; padding: 18px 22px; border: 1px solid var(--rule); background: rgba(255,253,246,0.5); border-radius: 4px; font-size: 14.5px; line-height: 1.6; }
  .howto .label { font-family: var(--mono); font-size: 11px; letter-spacing: 0.14em; text-transform: uppercase; color: var(--accent); margin-bottom: 6px; }
  .howto strong { font-weight: 600; }
  .howto .chipDemo { display: inline-block; background: var(--pending-bg); color: var(--pending); border: 1px solid var(--pending); border-radius: 3px; font-size: 11px; padding: 1px 7px; letter-spacing: 0.02em; vertical-align: 1px; }

  .item { display: grid; grid-template-columns: 96px 1fr; column-gap: 24px; border-top: 1px solid var(--rule); padding: 32px 0; opacity: 0; transform: translateY(8px); animation: rise 0.5s ease-out forwards; }
  .item:nth-child(1) { animation-delay: 0.05s; }
  .item:nth-child(2) { animation-delay: 0.13s; }
  .item:nth-child(3) { animation-delay: 0.21s; }
  .item:nth-child(4) { animation-delay: 0.29s; }
  .item:nth-child(5) { animation-delay: 0.37s; }
  .item:nth-child(6) { animation-delay: 0.45s; }
  .item:nth-child(7) { animation-delay: 0.53s; }
  .item:nth-child(8) { animation-delay: 0.61s; }
  .item:nth-child(9) { animation-delay: 0.69s; }
  .item:nth-child(10) { animation-delay: 0.77s; }
  @keyframes rise { to { opacity: 1; transform: translateY(0); } }
  @media (prefers-reduced-motion: reduce) { .item { animation: none; opacity: 1; transform: none; } }

  .item .num { font-family: var(--serif); font-weight: 500; font-size: 58px; line-height: 1; color: var(--accent); letter-spacing: -0.03em; font-feature-settings: "lnum", "tnum"; }
  .item .num::after { content: ""; display: block; width: 28px; height: 1px; background: var(--accent); margin-top: 14px; }
  .item .body { min-width: 0; }
  .item .title { font-family: var(--serif); font-weight: 600; font-size: 24px; line-height: 1.2; margin: 0 0 4px 0; letter-spacing: -0.005em; }
  .item .core { font-family: var(--body); font-style: italic; font-size: 14.5px; color: var(--muted); margin: 0 0 18px 0; line-height: 1.5; }
  .item .answer { font-size: 17px; line-height: 1.72; color: var(--ink); margin: 0 0 14px 0; white-space: pre-wrap; }
  .item .answer p { margin: 0 0 12px 0; }
  .item .answer p:last-child { margin-bottom: 0; }
  .item.first .answer > p:first-child::first-letter { font-family: var(--serif); font-size: 56px; line-height: 0.9; float: left; color: var(--accent); padding: 4px 10px 0 0; margin-top: 4px; font-weight: 500; }

  .pending { display: inline-block; background: var(--pending-bg); color: var(--pending); border: 1px solid var(--pending); border-radius: 3px; font-family: var(--body); font-size: 12px; padding: 1px 8px; letter-spacing: 0.02em; margin: 0 3px; vertical-align: 1px; font-weight: 500; }
  .nextStep { font-size: 14.5px; color: var(--ink); margin: 8px 0 0 0; padding: 10px 14px; background: var(--pending-bg); border-left: 3px solid var(--pending); border-radius: 2px; line-height: 1.55; }
  .nextStep::before { content: "下次确认动作 · "; font-family: var(--mono); font-size: 11px; color: var(--pending); letter-spacing: 0.05em; font-weight: 500; }

  .ops { margin: 16px 0 0 0; padding: 14px 18px; background: var(--ops-bg); border-left: 3px solid var(--ops); border-radius: 2px; font-size: 15px; line-height: 1.62; }
  .ops .opsLabel { font-family: var(--mono); font-size: 11px; letter-spacing: 0.12em; text-transform: uppercase; color: var(--ops); margin-bottom: 4px; }
  .ops .opsLabel .focus { font-family: var(--body); text-transform: none; letter-spacing: 0.01em; color: var(--ink); font-size: 13.5px; font-style: italic; margin-left: 6px; }

  details.evidence { margin: 16px 0 0 0; padding: 6px 0 0 0; border-top: 1px dashed var(--rule); }
  details.evidence > summary { cursor: pointer; list-style: none; font-family: var(--mono); font-size: 11px; letter-spacing: 0.12em; text-transform: uppercase; color: var(--muted); padding: 8px 0; }
  details.evidence > summary::-webkit-details-marker { display: none; }
  details.evidence > summary::before { content: "▸ "; display: inline-block; transition: transform 0.15s ease; margin-right: 6px; }
  details.evidence[open] > summary::before { transform: rotate(90deg); }
  details.evidence[open] > summary { color: var(--ink); }
  details.evidence .evidenceBody { font-family: var(--mono); font-size: 13px; line-height: 1.6; color: var(--muted); padding: 8px 12px 4px; background: rgba(217, 211, 194, 0.18); border-radius: 3px; overflow-x: auto; white-space: pre-wrap; word-break: break-word; }
  details.evidence .evidenceBody code { background: rgba(0,0,0,0.04); padding: 1px 5px; border-radius: 2px; font-size: 12.5px; }

  footer.colophon { margin-top: 56px; padding-top: 18px; border-top: 1px solid var(--ink); font-family: var(--mono); font-size: 11.5px; color: var(--muted); letter-spacing: 0.05em; text-align: center; }
  footer.colophon .line { margin: 4px 0; }
  footer.colophon em { font-style: italic; color: var(--ink); }

  @media (max-width: 540px) {
    main { padding: 40px 20px 80px; }
    .item { grid-template-columns: 1fr; row-gap: 12px; }
    .item .num { font-size: 42px; }
    .item .num::after { width: 24px; }
    .item .title { font-size: 21px; }
    .masthead h1 { font-size: 30px; }
    .item.first .answer > p:first-child::first-letter { font-size: 44px; }
  }
  @media print {
    body { background: white; }
    body::before { display: none; }
    main { padding: 16mm 16mm 20mm; max-width: 100%; }
    .item { page-break-inside: avoid; break-inside: avoid; opacity: 1; animation: none; }
    details.evidence { border-top: 1px dashed #999; }
    details.evidence > summary { display: none; }
    details.evidence .evidenceBody { background: #f5f5f5; color: #333; }
    .howto { display: none; }
    footer.colophon { color: #444; }
  }
</style>
</head>
<body>
<main>

<header class="masthead">
  <div class="kicker"><span class="dot"></span>Marketing Prep Brief · 第 {{round}} 次沟通 · {{date}}</div>
  <h1>{{product_name}}<br><em>与 {{cmo_name}} 的</em> 准备稿</h1>
  <p class="deck">{{deck_paragraph}}</p>
  <div class="byline">一页准备稿 · 不是结论 · 等 {{cmo_name}} 反馈后再迭代</div>
</header>

<aside class="howto">
  <div class="label">怎么读这一页</div>
  <strong>{{cmo_name}}</strong> 看左边大字编号 + 主答案段落；遇到 <span class="chipDemo">待 CMO 补充</span> 的地方就是需要你回填或反驳的点，下方紧跟「下次确认动作」。如果想看每条结论的出处（哪段 README、哪个代码路径），点开末尾的「证据出处 ▸」即可。
</aside>

<!-- 01 ============================== -->
<section class="item first">
  <div class="num">01</div>
  <div class="body">
    <h2 class="title">问题 / 痛点</h2>
    <p class="core">用户在什么场景下遇到什么麻烦，现在是怎么凑合解决的</p>
    <div class="answer">{{item_01_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_01_evidence}}</div>
    </details>
  </div>
</section>

<!-- 02 ============================== -->
<section class="item">
  <div class="num">02</div>
  <div class="body">
    <h2 class="title">目标用户</h2>
    <p class="core">不是宽泛画像，而是具体身份、行为、付费能力</p>
    <div class="answer">{{item_02_main}}</div>
    <div class="ops">
      <div class="opsLabel">运营补充<span class="focus">用户分层 · 新 / 活跃 / 沉默 / 流失 · 付费 / 免费</span></div>
      {{item_02_ops}}
    </div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_02_evidence}}</div>
    </details>
  </div>
</section>

<!-- 03 ============================== -->
<section class="item">
  <div class="num">03</div>
  <div class="body">
    <h2 class="title">使用场景</h2>
    <p class="core">什么时间、什么环境、什么设备、和谁一起用</p>
    <div class="answer">{{item_03_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_03_evidence}}</div>
    </details>
  </div>
</section>

<!-- 04 ============================== -->
<section class="item">
  <div class="num">04</div>
  <div class="body">
    <h2 class="title">价值主张</h2>
    <p class="core">一句话说清用户得到什么，区别于功能本身</p>
    <div class="answer">{{item_04_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_04_evidence}}</div>
    </details>
  </div>
</section>

<!-- 05 ============================== -->
<section class="item">
  <div class="num">05</div>
  <div class="body">
    <h2 class="title">主要 / 次要功能</h2>
    <p class="core">主功能撑起价值主张，次功能补全体验闭环</p>
    <div class="answer">{{item_05_main}}</div>
    <div class="ops">
      <div class="opsLabel">运营补充<span class="focus">Aha Moment · 用户「get 到」价值的那一刻</span></div>
      {{item_05_ops}}
    </div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_05_evidence}}</div>
    </details>
  </div>
</section>

<!-- 06 ============================== -->
<section class="item">
  <div class="num">06</div>
  <div class="body">
    <h2 class="title">核心使用路径</h2>
    <p class="core">用户从进入到完成核心动作的链路</p>
    <div class="answer">{{item_06_main}}</div>
    <div class="ops">
      <div class="opsLabel">运营补充<span class="focus">关键转化漏斗 + 用户生命周期节点</span></div>
      {{item_06_ops}}
    </div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_06_evidence}}</div>
    </details>
  </div>
</section>

<!-- 07 ============================== -->
<section class="item">
  <div class="num">07</div>
  <div class="body">
    <h2 class="title">差异化与竞品</h2>
    <p class="core">市面替代方案、根本区别在哪</p>
    <div class="answer">{{item_07_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_07_evidence}}</div>
    </details>
  </div>
</section>

<!-- 08 ============================== -->
<section class="item">
  <div class="num">08</div>
  <div class="body">
    <h2 class="title">市场</h2>
    <p class="core">盘子多大、增速、所处阶段</p>
    <div class="answer">{{item_08_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_08_evidence}}</div>
    </details>
  </div>
</section>

<!-- 09 ============================== -->
<section class="item">
  <div class="num">09</div>
  <div class="body">
    <h2 class="title">商业模式</h2>
    <p class="core">谁付费、付什么、付多少、为什么持续付</p>
    <div class="answer">{{item_09_main}}</div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_09_evidence}}</div>
    </details>
  </div>
</section>

<!-- 10 ============================== -->
<section class="item">
  <div class="num">10</div>
  <div class="body">
    <h2 class="title">增长杠杆</h2>
    <p class="core">内容、社交、激励、还是供给侧</p>
    <div class="answer">{{item_10_main}}</div>
    <div class="ops">
      <div class="opsLabel">运营补充<span class="focus">双边产品要看供需关系</span></div>
      {{item_10_ops}}
    </div>
    <details class="evidence"><summary>证据出处</summary>
      <div class="evidenceBody">{{item_10_evidence}}</div>
    </details>
  </div>
</section>

<footer class="colophon">
  <div class="line">{{product_name}} · 与 <em>{{cmo_name}}</em> 的准备稿</div>
  <div class="line">编辑式 brief · /frontend-design · /talk-cmo · {{date}}</div>
</footer>

</main>
</body>
</html>
