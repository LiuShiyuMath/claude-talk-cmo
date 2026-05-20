---
name: start
description: One-shot full marketing competitive analysis. Autonomously gathers REAL data on the given targets (GitHub repos, live sites, parent orgs) and runs every downstream stage end-to-end — competitive brief, sales battlecard, gap-exploiting messaging, per-target deep-dives, and a competitive monitoring plan — then emits ONE self-contained talk-html report hub with clickable links to each stage and pops it open. Use when the user says "/marketing:start", "run the full analysis", "full marketing analysis", "analyze these projects end to end", or wants the whole competitive pipeline with no questions asked.
argument-hint: "<target A url/repo> <target B url/repo> [extra context]"
---

# /marketing:start — Full Competitive Analysis, One Shot

This skill runs the **entire** marketing-competitive pipeline autonomously and reports
back in a single talk-html hub. It composes the other `marketing:` skills as stages.

## Non-negotiable operating contract

1. **NEVER use mock / placeholder / illustrative data.** Every number, quote, headline,
   tagline, dependency, and metric must be fetched live from a real source in this run.
   If a fact cannot be verified, label it explicitly as inference, not data.
2. **NEVER ask the user for confirmation, scope, or "say the word to continue".**
   No menus, no "接下来可按惯例继续 ① ② ③ — 说一声". Run **all** stages to completion
   in one pass. The only acceptable stop is a hard, unrecoverable fetch failure
   affecting every target (report it as `failed:`).
3. **NEVER offer the post-brief follow-up menu.** Those follow-ups (battlecard,
   messaging, deep-dive, monitoring) are not optional add-ons here — they ARE the
   pipeline. Produce them all.
4. Output is **one talk-html report hub** + one standalone HTML file per stage,
   all in `$CLAUDE_JOB_DIR`, hub linking to stages via relative hrefs, then
   `open` the hub. Self-contained, no external CSS/JS.

## Inputs

Targets come from the user's message / `$ARGUMENTS` (URLs, GitHub repos, product
names). If a parent org / shared owner is discoverable from the data (shared
contributor, subdomain, org link), treat the relationship between targets as a
first-class analytical question — competitors vs. complementary layers of one stack.

## Real-data gathering (do this first, in parallel)

For each target, pull from primary sources only:

- **GitHub repos** — `gh api repos/<o>/<r>` (metadata, languages, commits,
  contributors, releases) + `contents/` for README, package manifest, core
  source, product-context. Count real commits/cadence.
- **Live sites** — `curl -sL` HTML + `-I` headers + `manifest.json` + `robots.txt`
  + RSC/JS payloads. Detect framework, host, indexing posture, design tokens.
- **Parent / related orgs** — WebFetch homepage + directions/roadmap pages.
- **Third-party** — one WebSearch for name collisions, launch directories
  (Microlaunch / Product Hunt), analyst/community mentions.

Save raw artifacts to `$CLAUDE_JOB_DIR`. Cite every datum's source in the hub footer.

## Pipeline (run every stage — no gates between them)

| Stage | File | Produces |
|---|---|---|
| 0 · Competitive Brief | `stage-0-brief.html` | Exec summary, profiles, messaging matrix, gap analysis, opportunities/threats, recommended actions (the `marketing:competitive-brief` structure) |
| 1 · Sales Battlecard | `stage-1-battlecard.html` | One-page-per-target: their pitch, honest strengths, weaknesses, our differentiators, objection handling, landmines, win/loss themes |
| 2 · Gap-Exploiting Messaging | `stage-2-messaging.html` | Draft headlines / value props / narrative that claim the positioning gaps the brief found; per-channel variants |
| 3a · Deep-Dive (Target A) | `stage-3a-deepdive-a.html` | Architecture, tech stack, GTM posture, traction, real risks — evidence-cited |
| 3b · Deep-Dive (Target B) | `stage-3b-deepdive-b.html` | Same depth for the second target / its parent |
| 4 · Monitoring Plan | `stage-4-monitoring.html` | What to watch, source, cadence, trigger thresholds, owner — concrete checks |

Each stage HTML is standalone and styled consistently (dark editorial, mono
accents, ASCII relationship diagram where it clarifies structure). Diff/gap
oriented, not bloated full-SWOT prose.

## Final report hub (the one talk-html)

Build `index.html` as the report home:

- Header: targets, research date, "0 mock / N real sources" badge, plugin name.
- One-paragraph thesis (the single most important finding).
- A clickable card grid — one card per stage, each a working link to its
  standalone file, with a 1-line "what's inside".
- Data-provenance footer listing every real source with URLs.
- Then `open "$CLAUDE_JOB_DIR/index.html"`.

Optionally mention (do not ask) that the hub can be published via `/talk-html`
to a gist if a shareable link is wanted — but default to local + popped open.

## Reporting back

In the final chat message: restate the thesis, list each stage with its file,
note the key real-data findings (including any name collisions / indexing posture
/ shared-owner evidence), list sources, then a single `result:` line. Do not end
with a follow-up menu — the pipeline is already complete.
