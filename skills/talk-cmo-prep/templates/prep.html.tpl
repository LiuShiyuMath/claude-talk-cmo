<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{{product_name}} · 与 {{cmo_name}} 准备稿 (prep) · {{date}}</title>
<!-- talk-cmo-prep-meta {{meta_json}} -->
<!--
  ============================================================
  talk-cmo-prep · interactive prep template
  ============================================================
  This file is the INTERACTIVE PREP STAGE template. The renderer (an LLM)
  reads it to learn the visual language + form slot mapping, then writes
  a fresh prep.html for the specific repo + CMO.

  Differences vs handout.html.tpl:
  - Each item has an editable <textarea> for main / ops / evidence
  - A confidence chip indicates scanner certainty
  - A "Copy Handout Prompt" button at the bottom base64-encodes all
    textareas and writes /talk-cmo-handout invocation to clipboard

  Per-page slots:
    {{prep_id}}              the orchestrator-generated id, e.g. medflow-2026-05-20-2103
    {{product_name}}         product display name (zh-CN)
    {{cmo_name}}             CMO display name
    {{date}}                 YYYY-MM-DD
    {{round}}                "1" first conversation, "2" follow-up, ...
    {{meta_json}}            single-line JSON for downstream tools

  Per-item slots (XX = 01..10):
    {{item_XX_main_prefill}}      scanner-derived main answer (may be empty)
    {{item_XX_ops_prefill}}       scanner-derived ops supplement (02/05/06/10 only)
    {{item_XX_evidence_prefill}}  evidence pointers (path:line snippets)
    {{item_XX_confidence}}        "high" | "medium" | "low"

  Hard rules (same as handout):
  - The renderer should pre-fill textareas with scanner output verbatim.
    Items with confidence=low should be left mostly empty with [待用户确认].
  - The Copy button must collect ALL textareas and emit a single base64
    payload — see the JS at the bottom.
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
    --conf-high-bg: #d8e6c8;
    --conf-high-fg: #3d4f24;
    --conf-med-bg:  #ece4cf;
    --conf-med-fg:  #7a6730;
    --conf-low-bg:  #fbe9dc;
    --conf-low-fg:  #b04a1f;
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
  main { position: relative; z-index: 1; max-width: 920px; margin: 0 auto; padding: 56px 32px 160px; }

  /* MASTHEAD */
  .masthead { border-bottom: 1px solid var(--ink); padding-bottom: 22px; margin-bottom: 36px; }
  .masthead .kicker { font-family: var(--mono); font-size: 11px; letter-spacing: 0.18em; text-transform: uppercase; color: var(--muted); margin-bottom: 14px; }
  .masthead .kicker .dot { display: inline-block; width: 6px; height: 6px; background: var(--accent); border-radius: 50%; vertical-align: middle; margin: 0 8px 2px 0; }
  .masthead .stage-pill { display: inline-block; margin-left: 10px; padding: 2px 8px; border: 1px solid var(--accent); color: var(--accent); border-radius: 3px; font-size: 10px; letter-spacing: 0.12em; }
  .masthead h1 { font-family: var(--serif); font-weight: 500; font-size: clamp(30px, 4.5vw, 42px); line-height: 1.08; margin: 0 0 14px 0; letter-spacing: -0.012em; }
  .masthead h1 em { font-style: italic; color: var(--accent); font-weight: 400; }
  .masthead .deck { font-family: var(--body); font-size: 17px; line-height: 1.55; color: var(--ink); max-width: 640px; margin: 0; }
  .masthead .byline { margin-top: 16px; font-family: var(--mono); font-size: 11.5px; color: var(--muted); letter-spacing: 0.04em; }

  /* HOW-TO-PREP */
  .howto { margin: 32px 0 40px; padding: 18px 22px; border: 1px solid var(--rule); background: rgba(255,253,246,0.5); border-radius: 4px; font-size: 14.5px; line-height: 1.65; }
  .howto .label { font-family: var(--mono); font-size: 11px; letter-spacing: 0.14em; text-transform: uppercase; color: var(--accent); margin-bottom: 6px; }
  .howto ol { margin: 6px 0 0 0; padding-left: 20px; }
  .howto li { margin: 4px 0; }
  .howto strong { font-weight: 600; }

  /* ITEMS */
  .item { display: grid; grid-template-columns: 96px 1fr; column-gap: 24px; border-top: 1px solid var(--rule); padding: 28px 0; }
  .item .num { font-family: var(--serif); font-weight: 500; font-size: 54px; line-height: 1; color: var(--accent); letter-spacing: -0.03em; font-feature-settings: "lnum", "tnum"; }
  .item .num::after { content: ""; display: block; width: 28px; height: 1px; background: var(--accent); margin-top: 14px; }
  .item .body { min-width: 0; }
  .item .title-row { display: flex; align-items: baseline; gap: 12px; flex-wrap: wrap; margin: 0 0 4px 0; }
  .item .title { font-family: var(--serif); font-weight: 600; font-size: 22px; line-height: 1.2; margin: 0; letter-spacing: -0.005em; }
  .item .core { font-family: var(--body); font-style: italic; font-size: 14px; color: var(--muted); margin: 0 0 16px 0; line-height: 1.5; }

  /* confidence chip */
  .conf { display: inline-block; padding: 2px 9px; border-radius: 10px; font-family: var(--mono); font-size: 10.5px; letter-spacing: 0.06em; text-transform: uppercase; font-weight: 500; vertical-align: 2px; }
  .conf.high { background: var(--conf-high-bg); color: var(--conf-high-fg); border: 1px solid var(--conf-high-fg); }
  .conf.medium { background: var(--conf-med-bg); color: var(--conf-med-fg); border: 1px solid var(--conf-med-fg); }
  .conf.low { background: var(--conf-low-bg); color: var(--conf-low-fg); border: 1px solid var(--conf-low-fg); }

  /* form fields */
  .field { margin: 12px 0 0 0; }
  .field-label { display: block; font-family: var(--mono); font-size: 11px; letter-spacing: 0.12em; text-transform: uppercase; color: var(--muted); margin-bottom: 4px; }
  .field-label .hint { font-family: var(--body); text-transform: none; font-size: 12px; font-style: italic; color: var(--muted); margin-left: 8px; letter-spacing: 0.01em; }
  textarea {
    width: 100%; min-height: 84px; padding: 12px 14px;
    font-family: var(--body); font-size: 16px; line-height: 1.6; color: var(--ink);
    background: rgba(255,253,246,0.8); border: 1px solid var(--rule); border-radius: 4px;
    resize: vertical; outline: none;
    font-feature-settings: "ss01", "kern", "liga";
  }
  textarea:focus { border-color: var(--accent); background: #fffdf6; box-shadow: 0 0 0 2px rgba(61,79,36,0.12); }
  textarea.ops-field { background: var(--ops-bg); border-color: var(--ops); }
  textarea.ops-field:focus { border-color: var(--ops); box-shadow: 0 0 0 2px rgba(44,75,115,0.15); }
  textarea.evidence-field { font-family: var(--mono); font-size: 13px; min-height: 64px; color: var(--muted); background: rgba(217,211,194,0.18); }
  textarea.evidence-field:focus { color: var(--ink); background: #fffdf6; }

  /* ops & evidence sections */
  .ops-block { margin-top: 14px; padding: 14px 16px; background: var(--ops-bg); border-left: 3px solid var(--ops); border-radius: 2px; }
  .ops-block .field-label { color: var(--ops); }
  .ops-block .field { margin: 0; }
  details.evidence { margin-top: 14px; padding-top: 8px; border-top: 1px dashed var(--rule); }
  details.evidence > summary { cursor: pointer; list-style: none; font-family: var(--mono); font-size: 11px; letter-spacing: 0.12em; text-transform: uppercase; color: var(--muted); padding: 6px 0; }
  details.evidence > summary::-webkit-details-marker { display: none; }
  details.evidence > summary::before { content: "▸ "; display: inline-block; transition: transform 0.15s ease; margin-right: 6px; }
  details.evidence[open] > summary::before { transform: rotate(90deg); }
  details.evidence[open] > summary { color: var(--ink); }

  /* sticky copy bar at the bottom */
  .copy-bar {
    position: fixed; left: 0; right: 0; bottom: 0; z-index: 10;
    background: rgba(244,239,227,0.96); border-top: 1px solid var(--ink);
    padding: 16px 24px; display: flex; gap: 14px; align-items: center; justify-content: center;
    backdrop-filter: blur(4px); -webkit-backdrop-filter: blur(4px);
  }
  .copy-btn {
    font-family: var(--serif); font-weight: 600; font-size: 17px;
    padding: 12px 28px; cursor: pointer;
    background: var(--ink); color: var(--paper); border: none; border-radius: 3px;
    letter-spacing: 0.02em; transition: background 0.2s ease;
  }
  .copy-btn:hover { background: var(--accent); }
  .copy-btn.copied { background: var(--conf-high-fg); color: white; }
  .copy-hint { font-family: var(--mono); font-size: 11.5px; color: var(--muted); letter-spacing: 0.04em; }
  textarea#copy-fallback {
    display: none; width: 100%; max-width: 720px; margin-top: 8px;
    font-family: var(--mono); font-size: 12px;
    border: 1px solid var(--pending); background: var(--pending-bg); color: var(--pending);
  }

  footer.colophon {
    margin-top: 48px; padding-top: 18px; border-top: 1px solid var(--ink);
    font-family: var(--mono); font-size: 11.5px; color: var(--muted); letter-spacing: 0.05em; text-align: center;
  }
  footer.colophon em { font-style: italic; color: var(--ink); }

  @media (max-width: 600px) {
    main { padding: 36px 18px 200px; }
    .item { grid-template-columns: 1fr; row-gap: 8px; }
    .item .num { font-size: 38px; }
    .copy-bar { flex-direction: column; gap: 8px; padding: 12px 16px; }
  }
</style>
</head>
<body>
<main>

<header class="masthead">
  <div class="kicker"><span class="dot"></span>Marketing Prep · 第 {{round}} 次沟通 · {{date}}<span class="stage-pill">PREP STAGE · 编辑中</span></div>
  <h1>{{product_name}}<br><em>与 {{cmo_name}} 的</em> 准备稿（草案）</h1>
  <p class="deck">这是 scanner 从 repo 自动预填的初稿。请逐项核对、补全 <code style="font-family:var(--mono);font-size:13px;background:var(--pending-bg);color:var(--pending);padding:1px 5px;border-radius:2px;">[待用户确认]</code> 的内容，确认完后点底部 <strong>[Copy Handout Prompt]</strong>，把剪贴板内容粘回 Claude Code 触发 handout 阶段。</p>
  <div class="byline">prep_id: {{prep_id}} · 这一页不会被发布给 CMO，只有手动触发 handout 后才会渲染终版 + gist 公开</div>
</header>

<aside class="howto">
  <div class="label">怎么用这一页</div>
  <ol>
    <li>每一项右上角有 <span class="conf high">CONF · HIGH</span> / <span class="conf medium">MEDIUM</span> / <span class="conf low">LOW</span> 标签。LOW 的多半要你亲自填。</li>
    <li>主答案用<strong>业务语言</strong>。CMO 看主答案，所以不要把 <code style="font-family:var(--mono);font-size:13px;">app/setup/page.tsx</code> / env / commit hash 塞进主答案——这些放到「证据出处」里。</li>
    <li>02 · 05 · 06 · 10 有<strong>运营补充</strong>蓝色区，必须填（handout 阶段会校验非空）。</li>
    <li><strong>[待 CMO 补充]</strong> 的项目必须在下一行写一句「下次确认动作：……」，否则 handout 阶段会被打回。</li>
    <li>填完点底部 <strong>[Copy Handout Prompt]</strong>，剪贴板里会拿到一行 <code style="font-family:var(--mono);font-size:13px;">/talk-cmo-handout prep-id=... payload-b64=...</code>，粘回 Claude Code 即可。</li>
  </ol>
</aside>

<!-- 01 ============================== -->
<section class="item">
  <div class="num">01</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">问题 / 痛点</h2>
      <span class="conf {{item_01_confidence}}">CONF · {{item_01_confidence}}</span>
    </div>
    <p class="core">用户在什么场景下遇到什么麻烦，现在是怎么凑合解决的</p>
    <div class="field">
      <label class="field-label" for="item_01_main">主答案（业务语言） <span class="hint">禁止赋能 / 一站式 / 闭环 等空词</span></label>
      <textarea id="item_01_main" data-item="01" data-slot="main">{{item_01_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处 (开发者可见)</summary>
      <div class="field">
        <label class="field-label" for="item_01_evidence">repo 路径 / grep / commit / 行号</label>
        <textarea id="item_01_evidence" data-item="01" data-slot="evidence" class="evidence-field">{{item_01_evidence_prefill}}</textarea>
      </div>
    </details>
  </div>
</section>

<!-- 02 ============================== -->
<section class="item">
  <div class="num">02</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">目标用户</h2>
      <span class="conf {{item_02_confidence}}">CONF · {{item_02_confidence}}</span>
    </div>
    <p class="core">不是宽泛画像，而是具体身份、行为、付费能力</p>
    <div class="field">
      <label class="field-label" for="item_02_main">主答案</label>
      <textarea id="item_02_main" data-item="02" data-slot="main">{{item_02_main_prefill}}</textarea>
    </div>
    <div class="ops-block">
      <div class="field">
        <label class="field-label" for="item_02_ops">运营补充<span class="hint">用户分层 · 新 / 活跃 / 沉默 / 流失 · 付费 / 免费</span></label>
        <textarea id="item_02_ops" data-item="02" data-slot="ops" class="ops-field">{{item_02_ops_prefill}}</textarea>
      </div>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_02_evidence" data-item="02" data-slot="evidence" class="evidence-field">{{item_02_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 03 ============================== -->
<section class="item">
  <div class="num">03</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">使用场景</h2>
      <span class="conf {{item_03_confidence}}">CONF · {{item_03_confidence}}</span>
    </div>
    <p class="core">什么时间、什么环境、什么设备、和谁一起用</p>
    <div class="field">
      <label class="field-label" for="item_03_main">主答案</label>
      <textarea id="item_03_main" data-item="03" data-slot="main">{{item_03_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_03_evidence" data-item="03" data-slot="evidence" class="evidence-field">{{item_03_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 04 ============================== -->
<section class="item">
  <div class="num">04</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">价值主张</h2>
      <span class="conf {{item_04_confidence}}">CONF · {{item_04_confidence}}</span>
    </div>
    <p class="core">一句话说清用户得到什么，区别于功能本身</p>
    <div class="field">
      <label class="field-label" for="item_04_main">主答案</label>
      <textarea id="item_04_main" data-item="04" data-slot="main">{{item_04_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_04_evidence" data-item="04" data-slot="evidence" class="evidence-field">{{item_04_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 05 ============================== -->
<section class="item">
  <div class="num">05</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">主要 / 次要功能</h2>
      <span class="conf {{item_05_confidence}}">CONF · {{item_05_confidence}}</span>
    </div>
    <p class="core">主功能撑起价值主张，次功能补全体验闭环</p>
    <div class="field">
      <label class="field-label" for="item_05_main">主答案</label>
      <textarea id="item_05_main" data-item="05" data-slot="main">{{item_05_main_prefill}}</textarea>
    </div>
    <div class="ops-block">
      <div class="field">
        <label class="field-label" for="item_05_ops">运营补充<span class="hint">Aha Moment · 用户「get 到」价值的那一刻 + 当前到达率</span></label>
        <textarea id="item_05_ops" data-item="05" data-slot="ops" class="ops-field">{{item_05_ops_prefill}}</textarea>
      </div>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_05_evidence" data-item="05" data-slot="evidence" class="evidence-field">{{item_05_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 06 ============================== -->
<section class="item">
  <div class="num">06</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">核心使用路径</h2>
      <span class="conf {{item_06_confidence}}">CONF · {{item_06_confidence}}</span>
    </div>
    <p class="core">用户从进入到完成核心动作的链路</p>
    <div class="field">
      <label class="field-label" for="item_06_main">主答案</label>
      <textarea id="item_06_main" data-item="06" data-slot="main">{{item_06_main_prefill}}</textarea>
    </div>
    <div class="ops-block">
      <div class="field">
        <label class="field-label" for="item_06_ops">运营补充<span class="hint">关键转化漏斗 + 用户生命周期节点 + 最大漏点</span></label>
        <textarea id="item_06_ops" data-item="06" data-slot="ops" class="ops-field">{{item_06_ops_prefill}}</textarea>
      </div>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_06_evidence" data-item="06" data-slot="evidence" class="evidence-field">{{item_06_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 07 ============================== -->
<section class="item">
  <div class="num">07</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">差异化与竞品</h2>
      <span class="conf {{item_07_confidence}}">CONF · {{item_07_confidence}}</span>
    </div>
    <p class="core">市面替代方案、根本区别在哪</p>
    <div class="field">
      <label class="field-label" for="item_07_main">主答案</label>
      <textarea id="item_07_main" data-item="07" data-slot="main">{{item_07_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_07_evidence" data-item="07" data-slot="evidence" class="evidence-field">{{item_07_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 08 ============================== -->
<section class="item">
  <div class="num">08</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">市场</h2>
      <span class="conf {{item_08_confidence}}">CONF · {{item_08_confidence}}</span>
    </div>
    <p class="core">盘子多大、增速、所处阶段</p>
    <div class="field">
      <label class="field-label" for="item_08_main">主答案</label>
      <textarea id="item_08_main" data-item="08" data-slot="main">{{item_08_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_08_evidence" data-item="08" data-slot="evidence" class="evidence-field">{{item_08_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 09 ============================== -->
<section class="item">
  <div class="num">09</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">商业模式</h2>
      <span class="conf {{item_09_confidence}}">CONF · {{item_09_confidence}}</span>
    </div>
    <p class="core">谁付费、付什么、付多少、为什么持续付</p>
    <div class="field">
      <label class="field-label" for="item_09_main">主答案</label>
      <textarea id="item_09_main" data-item="09" data-slot="main">{{item_09_main_prefill}}</textarea>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_09_evidence" data-item="09" data-slot="evidence" class="evidence-field">{{item_09_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<!-- 10 ============================== -->
<section class="item">
  <div class="num">10</div>
  <div class="body">
    <div class="title-row">
      <h2 class="title">增长杠杆</h2>
      <span class="conf {{item_10_confidence}}">CONF · {{item_10_confidence}}</span>
    </div>
    <p class="core">内容、社交、激励、还是供给侧</p>
    <div class="field">
      <label class="field-label" for="item_10_main">主答案</label>
      <textarea id="item_10_main" data-item="10" data-slot="main">{{item_10_main_prefill}}</textarea>
    </div>
    <div class="ops-block">
      <div class="field">
        <label class="field-label" for="item_10_ops">运营补充<span class="hint">双边产品要看供需关系；单边产品标 N/A · 单边产品</span></label>
        <textarea id="item_10_ops" data-item="10" data-slot="ops" class="ops-field">{{item_10_ops_prefill}}</textarea>
      </div>
    </div>
    <details class="evidence">
      <summary>证据出处</summary>
      <div class="field"><textarea id="item_10_evidence" data-item="10" data-slot="evidence" class="evidence-field">{{item_10_evidence_prefill}}</textarea></div>
    </details>
  </div>
</section>

<footer class="colophon">
  <div>{{product_name}} · 与 <em>{{cmo_name}}</em> 准备稿 (prep stage) · {{date}}</div>
  <div>编辑式 brief · /frontend-design · /talk-cmo-prep · prep_id: {{prep_id}}</div>
</footer>

</main>

<div class="copy-bar">
  <div style="display:flex;flex-direction:column;align-items:center;gap:6px;width:100%;max-width:760px;">
    <div style="display:flex;gap:14px;align-items:center;flex-wrap:wrap;justify-content:center;">
      <button id="copy-handout-btn" class="copy-btn" type="button">📋 Copy Handout Prompt</button>
      <span class="copy-hint">→ 复制后回 Claude Code 粘贴即可触发 /talk-cmo-handout</span>
    </div>
    <textarea id="copy-fallback" rows="3" readonly placeholder="（若浏览器拒绝自动复制，这里会显示 prompt，请手动 Cmd+C）"></textarea>
  </div>
</div>

<script>
(() => {
  const PREP_ID = "{{prep_id}}";

  const collectItems = () => {
    const items = {};
    for (let i = 1; i <= 10; i++) {
      const id = String(i).padStart(2, "0");
      const main = document.getElementById(`item_${id}_main`);
      const ops = document.getElementById(`item_${id}_ops`);
      const ev = document.getElementById(`item_${id}_evidence`);
      items[id] = {
        main: main ? main.value : "",
        ops: ops ? ops.value : null,
        evidence: ev ? ev.value : "",
      };
    }
    return items;
  };

  const buildPrompt = () => {
    const payload = { prep_id: PREP_ID, items: collectItems() };
    const json = JSON.stringify(payload);
    const b64 = btoa(unescape(encodeURIComponent(json)));
    return `/talk-cmo-handout prep-id=${PREP_ID} payload-b64=${b64}`;
  };

  const btn = document.getElementById("copy-handout-btn");
  const fb = document.getElementById("copy-fallback");

  btn.addEventListener("click", async () => {
    const prompt = buildPrompt();
    let copied = false;
    if (navigator.clipboard && navigator.clipboard.writeText) {
      try { await navigator.clipboard.writeText(prompt); copied = true; } catch (_) {}
    }
    if (!copied) {
      // legacy fallback via document.execCommand
      fb.style.display = "block";
      fb.value = prompt;
      fb.focus();
      fb.select();
      try { copied = document.execCommand("copy"); } catch (_) {}
    }
    if (copied) {
      btn.textContent = "✅ 已复制 → 回 Claude Code 粘贴";
      btn.classList.add("copied");
      setTimeout(() => {
        btn.textContent = "📋 Copy Handout Prompt";
        btn.classList.remove("copied");
      }, 4000);
    } else {
      fb.style.display = "block";
      fb.value = prompt;
      fb.focus();
      fb.select();
      btn.textContent = "⚠️ 自动复制被拒 — 已展示在下方文本框，请手动 Cmd+C";
    }
  });
})();
</script>
</body>
</html>
