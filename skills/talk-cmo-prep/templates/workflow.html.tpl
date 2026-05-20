<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>{{product_name}} · talk-cmo workflow · {{date}}</title>
<!-- talk-cmo-workflow-meta {{meta_json}} -->
<!--
  ============================================================
  talk-cmo-prep · workflow status board (talk-html style)
  ============================================================
  4 phases visualised:
    ① SCAN     → cwd repo scanned
    ② PREP     → interactive prep.html rendered
    ③ HANDOUT  → user pasted copy-prompt → /talk-cmo-handout fired
    ④ PUBLISH  → handout HTML pushed to gist

  Per-page slots (rendered by talk-cmo-prep):
    {{prep_id}}              orchestrator id
    {{product_name}}         display name
    {{cmo_name}}             CMO display name
    {{date}}                 YYYY-MM-DD
    {{repo_path}}            absolute repo path
    {{scan_summary}}         one-line summary of scan results
    {{prep_html_path}}       absolute path to prep.html (file://)
    {{meta_json}}            JSON for downstream tools

  Phase ③ + ④ start as ⏳ placeholders. talk-cmo-handout rewrites them to
  ✅ links once it succeeds. The rewrite is a simple sed targeting the
  HANDOUT_REWRITE and PUBLISH_REWRITE blocks marked below.
  ============================================================
-->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,400;9..144,500;9..144,600;9..144,700&family=Noto+Serif+SC:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
<style>
  :root {
    --paper:    #f4efe3;
    --ink:      #1a1a1a;
    --muted:    #6f6a5d;
    --rule:     #d9d3c2;
    --accent:   #3d4f24;
    --pending:  #b04a1f;
    --pending-bg: #fbe9dc;
    --done-bg:  #d8e6c8;
    --serif:    "Fraunces", "Noto Serif SC", ui-serif, Georgia, serif;
    --body:     "Noto Serif SC", "Fraunces", ui-serif, Georgia, serif;
    --mono:     "JetBrains Mono", ui-monospace, "SFMono-Regular", Menlo, monospace;
  }
  *, *::before, *::after { box-sizing: border-box; }
  html, body { margin: 0; padding: 0; background: var(--paper); color: var(--ink); font-family: var(--body); font-size: 16px; line-height: 1.7; -webkit-font-smoothing: antialiased; }
  body::before {
    content: ""; position: fixed; inset: 0; pointer-events: none; z-index: 0; opacity: 0.04;
    background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='160' height='160'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='0.85' numOctaves='2' stitchTiles='stitch'/></filter><rect width='100%25' height='100%25' filter='url(%23n)'/></svg>");
  }
  main { position: relative; z-index: 1; max-width: 820px; margin: 0 auto; padding: 48px 32px 64px; }

  header.masthead { border-bottom: 1px solid var(--ink); padding-bottom: 22px; margin-bottom: 32px; }
  header .kicker { font-family: var(--mono); font-size: 11px; letter-spacing: 0.16em; text-transform: uppercase; color: var(--muted); margin-bottom: 12px; }
  header .kicker .dot { display: inline-block; width: 6px; height: 6px; background: var(--accent); border-radius: 50%; vertical-align: middle; margin: 0 8px 2px 0; }
  header h1 { font-family: var(--serif); font-weight: 500; font-size: clamp(26px, 4vw, 34px); line-height: 1.1; margin: 0 0 10px 0; letter-spacing: -0.01em; }
  header h1 em { font-style: italic; color: var(--accent); font-weight: 400; }
  header .deck { margin: 0; color: var(--muted); font-size: 15px; }
  header .byline { margin-top: 10px; font-family: var(--mono); font-size: 11px; color: var(--muted); letter-spacing: 0.04em; }

  /* phase grid */
  .phases { display: grid; grid-template-columns: 1fr; gap: 0; margin-top: 8px; border: 1px solid var(--ink); border-radius: 4px; overflow: hidden; }
  .phase { display: grid; grid-template-columns: 80px 1fr auto; column-gap: 16px; align-items: center; padding: 22px 24px; border-top: 1px solid var(--rule); }
  .phase:first-child { border-top: none; }
  .phase .num { font-family: var(--serif); font-weight: 500; font-size: 36px; color: var(--accent); line-height: 1; }
  .phase .body .title { font-family: var(--serif); font-weight: 600; font-size: 19px; margin: 0 0 4px 0; }
  .phase .body .desc { font-size: 14px; color: var(--muted); margin: 0; line-height: 1.55; }
  .phase .body .link { font-family: var(--mono); font-size: 12.5px; margin-top: 6px; word-break: break-all; }
  .phase .body .link a { color: var(--accent); text-decoration: none; border-bottom: 1px dotted var(--accent); }
  .phase .body .link a:hover { color: var(--ink); border-bottom-style: solid; }
  .phase .status { font-family: var(--mono); font-size: 12px; letter-spacing: 0.08em; text-transform: uppercase; padding: 4px 10px; border-radius: 3px; border: 1px solid; white-space: nowrap; }
  .phase.done .status { color: var(--accent); border-color: var(--accent); background: var(--done-bg); }
  .phase.pending .status { color: var(--pending); border-color: var(--pending); background: var(--pending-bg); }
  .phase.pending .num { color: var(--pending); opacity: 0.5; }

  /* repo summary card */
  .repo-card { margin-top: 32px; padding: 16px 20px; border: 1px solid var(--rule); background: rgba(255,253,246,0.6); border-radius: 4px; }
  .repo-card .label { font-family: var(--mono); font-size: 11px; letter-spacing: 0.14em; text-transform: uppercase; color: var(--accent); margin-bottom: 8px; }
  .repo-card .path { font-family: var(--mono); font-size: 13px; color: var(--ink); word-break: break-all; }
  .repo-card .summary { font-size: 14.5px; color: var(--muted); margin-top: 8px; }

  footer.colophon {
    margin-top: 40px; padding-top: 18px; border-top: 1px solid var(--ink);
    font-family: var(--mono); font-size: 11px; color: var(--muted); letter-spacing: 0.05em; text-align: center;
  }
  footer.colophon em { font-style: italic; color: var(--ink); }

  @media (max-width: 600px) {
    main { padding: 32px 18px 48px; }
    .phase { grid-template-columns: 56px 1fr; row-gap: 8px; padding: 18px 16px; }
    .phase .status { grid-column: 1 / -1; justify-self: start; }
  }
</style>
</head>
<body>
<main>

<header class="masthead">
  <div class="kicker"><span class="dot"></span>talk-cmo workflow · 状态板 · {{date}}</div>
  <h1>{{product_name}}<br><em>与 {{cmo_name}} 的</em> 准备稿 · 流程进度</h1>
  <p class="deck">这一页只给你（开发者）看，告诉你 talk-cmo 工作流当前停在哪一步。CMO 看的是 ④ 阶段产出的 gist URL。</p>
  <div class="byline">prep_id: {{prep_id}}</div>
</header>

<section class="phases" id="phases">
  <div class="phase done">
    <div class="num">①</div>
    <div class="body">
      <h3 class="title">SCAN · cwd repo 已扫描</h3>
      <p class="desc">scanner 在 repo 内 grep 了 10 项相关线索（路由 / README / pricing / referral / analytics 等），结果写入 prep 目录的 repo-scan.log 与 10items.json。</p>
      <div class="link"><a href="file://{{prep_dir}}/repo-scan.log">repo-scan.log →</a></div>
    </div>
    <div class="status">✅ done</div>
  </div>

  <div class="phase done">
    <div class="num">②</div>
    <div class="body">
      <h3 class="title">PREP · 交互页已生成</h3>
      <p class="desc">scanner 预填的 10 项答案 + confidence chip + 证据出处。你需要在浏览器里逐项核对、补全 LOW confidence 的项目，然后点底部 [Copy Handout Prompt]。</p>
      <div class="link"><a href="file://{{prep_html_path}}">prep.html →</a></div>
    </div>
    <div class="status">✅ done</div>
  </div>

  <!-- HANDOUT_REWRITE_START -->
  <div class="phase pending" id="phase-handout">
    <div class="num">③</div>
    <div class="body">
      <h3 class="title">HANDOUT · 等待粘贴 copy-prompt</h3>
      <p class="desc">点 prep.html 底部按钮 → 剪贴板拿到一行 <code style="font-family:var(--mono);font-size:13px;background:rgba(0,0,0,0.04);padding:1px 6px;border-radius:2px;">/talk-cmo-handout prep-id=... payload-b64=...</code> → 回 Claude Code 粘贴 → handout 阶段会跑 4 项双验证（证据 / jargon / 待补动作 / 运营必填）。</p>
    </div>
    <div class="status">⏳ pending</div>
  </div>
  <!-- HANDOUT_REWRITE_END -->

  <!-- PUBLISH_REWRITE_START -->
  <div class="phase pending" id="phase-publish">
    <div class="num">④</div>
    <div class="body">
      <h3 class="title">PUBLISH · 等待 handout 通过验证</h3>
      <p class="desc">handout 通过 4 项校验后会渲染 CMO-clean 终版 HTML，调 publish.sh 推 GitHub gist，把 rendered URL 回写到这里。这一行的 URL 就是你给 CMO 的链接。</p>
    </div>
    <div class="status">⏳ pending</div>
  </div>
  <!-- PUBLISH_REWRITE_END -->
</section>

<section class="repo-card">
  <div class="label">REPO</div>
  <div class="path">{{repo_path}}</div>
  <div class="summary">{{scan_summary}}</div>
</section>

<footer class="colophon">
  <div>{{product_name}} · talk-cmo workflow · <em>{{cmo_name}}</em> · {{date}}</div>
  <div>/talk-cmo-suite · prep_id: {{prep_id}}</div>
</footer>

</main>
</body>
</html>
