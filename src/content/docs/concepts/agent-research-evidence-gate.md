---
title: Agent Research Evidence Gate
type: concept
created: 2026-05-22
updated: 2026-12-26
tags:
  - agent
  - multi-agent
  - evaluation
  - workflow
  - research
  - governance
sources:
  - https://machinelearningmastery.com/how-to-build-a-multi-agent-research-assistant-in-python/
  - https://arxiv.org/html/2401.15884v2
  - https://arxiv.org/pdf/2310.11511
  - https://arxiv.org/html/2409.12941v3
  - https://arxiv.org/html/2503.09516v2
  - https://arxiv.org/html/2504.12516v1
  - https://arxiv.org/html/2602.07549v1
  - https://arxiv.org/html/2606.29718v3
  - https://arxiv.org/html/2611.20034v1
status: stable
description: 区分研究教程的补证流程与综合前复判建议，用 LiveLedger、FoldAgent 和 EchoSpec
  说明如何核查逐条约束、重复来源、未作答率和搜索成本。
aliases:
  - evidence-gated-research
  - 研究证据闸门
  - 综合前证据门禁
volatility: medium
review_by: 2027-02-14
verified_at: 2026-11-02
---

# Agent Research Evidence Gate

## Summary

In [How to Build a Multi-Agent Research Assistant in Python](https://machinelearningmastery.com/how-to-build-a-multi-agent-research-assistant-in-python/), Abid Ali Awan (Machine Learning Mastery, 2026-05-21) separates research into coordination, evidence collection, review and writing. The Manager uses the Judge’s list of gaps to direct follow-up searches. When the second review still finds weak evidence, the Manager gathers more sources and sends the material to the Analyst without another review.

**[推论]** Have the Judge check the new evidence against each key claim. Let the Analyst write only after a passing review. If the evidence remains insufficient when the budget runs out, stop and report the gaps. This stricter rule has not been validated here. The tutorial provides an implementation example and makes no controlled comparison with a single agent.

For related decisions, see [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [agent-self-validation-loops](/concepts/agent-self-validation-loops) and [llm-summary-identification-step](/concepts/llm-summary-identification-step).

章节路由：`Core pattern` · `What to preserve from the source` · `Gate contract` · `Failure modes` · `AI Agent mapping` · `Relationship to existing concepts` · `Operating rules` · `Relations`

## Core pattern

The durable pattern is an evidence-gated research loop:

1. **Manager Agent** receives the question and owns the workflow, not the final factual answer.
2. **Search / scrape tools** gather live evidence and preserve source URLs.
3. **Judge Agent** scores whether the evidence is enough and outputs missing information.
4. **Manager** uses `missing_information` to run targeted follow-up searches or URL-level scrapes, then submits the updated evidence to Judge again within the configured round and cost limits.
5. **Analyst Agent** produces the research report only after the final evidence gate passes. If evidence remains insufficient or a limit is reached, the workflow stops and returns an explicit insufficiency status with known gaps, not a report presented as gate-approved synthesis.

The important move is that the loop has a *quality gate* before synthesis. Without that gate, a research assistant can quickly become a fluent summarizer of weak snippets, empty scrapes, stale pages, or model priors.

## What to preserve from the source

Preserve as reusable knowledge:

- Manager should act as an orchestrator, not as the source of truth.
- Judge should be independent from Analyst and return structured fields, not just prose criticism.
- `missing_information` is as important as the score because it tells the next search what to repair.
- Search/scrape tools should return source metadata and cleaned page content when possible.
- Analyst output should have a fixed report contract so the final document remains comparable across runs.
- Multi-step research needs trace IDs or equivalent run evidence to audit tool calls and decisions.

Preserve only as source-specific examples:

- The article's `0.85` Judge threshold is a useful example, not a AI Agent default.
- The `gpt-5.4-mini`, OpenAI Agents SDK, Olostep, and Reflex choices are implementation details, not durable layer decisions.
- Olostep free-tier/account details are time-sensitive and should not become wiki operating rules.
- Reflex UI/PDF export claims are not strong enough to treat as an implementation pattern because the extracted source did not expose full implementation detail.

## Gate contract

A practical Judge contract should contain at least:

```text
is_good_enough: boolean
score: 0.0-1.0
reason: short explanation
missing_information: list of missing source, freshness, counterexample, or detail requirements
```

Recommended interpretation:

- High score means “enough evidence to synthesize,” not “the answer is certainly true.”
- Medium score should usually trigger targeted evidence backfilling instead of a full restart.
- Low score or repeated empty evidence should stop the workflow and disclose the extraction/search limitation.
- Numeric thresholds must be calibrated per task risk, source quality, and cost budget.

### Theoretical Grounding: Corrective RAG, Self-Reflective Critique, and Bounded Stopping

1. **Corrective Retrieval Routing (CRAG)**: Shi-Qi Yan et al. (2024, *Corrective Retrieval Augmented Generation*, [arXiv:2401.15884v2](https://arxiv.org/html/2401.15884v2)) motivate corrective retrieval because generation can be misled by irrelevant or inaccurate retrieved passages. CRAG scores each retrieved document individually: `Correct` applies if at least one document exceeds the upper threshold, `Incorrect` if every document is below the lower threshold, and `Ambiguous` otherwise. For a non-empty retrieval, this can be summarized using the maximum document score $s_r$ and thresholds $(\tau_{\text{high}}, \tau_{\text{low}})$; empty retrieval requires an explicit fallback:
   - `Correct` ($s_r > \tau_{\text{high}}$): decompose retrieved documents into fine-grained knowledge strips, filter irrelevant spans, and recompose before synthesis.
   - `Incorrect` ($s_r < \tau_{\text{low}}$): discard ungrounded initial retrieval and route targeted corrective queries to external web search.
   - `Ambiguous` ($\tau_{\text{low}} \le s_r \le \tau_{\text{high}}$): combine filtered internal evidence with targeted web backfilling.
2. **Self-Reflective Critique Dimensions (Self-RAG)**: Akari Asai et al. (2023/2024, ICLR, *Self-RAG: Learning to Retrieve, Generate, and Critique through Self-Reflection*, [arXiv:2310.11511](https://arxiv.org/pdf/2310.11511)) decompose generation quality into distinct critique dimensions: retrieval necessity (`Retrieve`), passage relevance (`IsRel`), factual entailment support (`IsSup`: fully supported, partially supported, or no support), and overall utility (`IsUse`). `[推论]` In this workflow, an evidence gate should evaluate relevance and support independently of overall usefulness or surface fluency, preventing a fluent Analyst from masking `IsSup = No Support`; `IsUse` is a usefulness rating, not merely a style score.
3. **Bounded stopping**. `[推论]` Apply the following decisions to the latest evidence set. Check source identity, version, freshness and the passages supporting each claim. Treat copies of the same source as one origin.

| Decision | Conditions |
|---|---|
| `SYNTHESIZE` | The latest review is valid, `is_good_enough` is true, the score meets the task threshold and all critical claims have support. Existing evidence can suffice without a new source. |
| `BACKFILL` | A valid review reports insufficient evidence, the reason identifies a gap that can be checked, the last round added relevant evidence, and time, rounds and cost permit another search and review. A corrected passage in an existing source can count as progress. |
| `ABSTAIN_WITH_GAPS` | Otherwise, return the unresolved claims and any review or extraction errors. Missing, malformed or contradictory judgments cannot authorize synthesis. |

Stopping after a failed round with no progress is a conservative budget choice. It leaves open whether a different search would succeed. For a hard cost cap, reserve the next call's maximum cost before dispatch.

### 2025–2026 Long-Horizon Agentic Search Boundaries and Process-Level Stopping Gates

The studies below measure different outcomes. Their results motivate separate checks for answer quality, evidence coverage and the cost of continuing a search.

- **Training and retrieval.** [Search-R1 §5.4, Table 4](https://arxiv.org/html/2503.09516v2) reports higher mean exact match across seven datasets with retrieved-token loss masking than without it (0.305 vs 0.147 for LLaMA3.2-3B-Base). This ablation does not establish that all unmasked training collapses. [FRAMES Fig. 4](https://arxiv.org/html/2409.12941v3) reports the best multi-step accuracy of 0.66 with five retrieval rounds on a benchmark of 824 questions. Neither experiment sets a stopping threshold for an individual answer.
- **Confidence.** On the 1,266-question [BrowseComp benchmark, §§4.1–4.2, Table 3](https://arxiv.org/html/2504.12516v1), GPT-4o and its search preview scored 0.6% and 1.9% accuracy, with calibration errors of 69% and 82%. The checkpoints differed. Deep Research (51.5% accuracy) was separately trained for this type of task. The comparison cannot isolate the effect of switching browsing on.
- **Missing constraints.** [LiveLedger Eq. 3, §§4–5, Table 1 and Appendix A.1](https://arxiv.org/html/2602.07549v1) tracks which conditions each candidate satisfies. Across 215 English questions with multiple independent constraints, adding LiveLedger to gpt-oss-120b ReAct raised accuracy from 39.1% to 50.7%. The underverified answer rate (UAR) fell from 76.3% to 49.8%. Its denominator is **all instances**. The numerator counts final answers marked active with at least one required condition refuted or unsupported, even if the answer is correct. These table entries imply a 26.5 percentage point drop, although §5.2 states 27.5. The ledger informs the next step. It does not guarantee full verification.
- **Stopping and cost.** [FoldAgent §§2.2–2.3 and Tables 3 and 10](https://arxiv.org/html/2606.29718v3) used a **100-question BrowseComp subset**. The authors report means across runs, repeating experiments five times by default. For Qwen3.5-397B-A17B, ReAct and FoldAgent scored 35.0% and 54.0% accuracy. The share of trajectories that gave up or ended in an uncertain wrong answer (ISF) fell from 53.4% to 6.4%, while the share with no answer due to context or turn limits rose from 0% to 30.4%. Mean tool calls rose from 21.7 to 57.4. A drop in ISF alone would overstate the improvement.
- **Repeated sources.** [EchoSpec Fig. 2 and Table 2](https://arxiv.org/html/2611.20034v1) injected paraphrases of a false claim into a Wikipedia corpus. Of questions each model previously answered correctly, 58–66% switched to the injected answer under eight echoes for the four models in Fig. 2. Primary evidence was still in the corpus but less often retrieved. For a real search, trace copied claims to their origin before counting independent support. The synthetic rate does not estimate the prevalence of misinformation on the web.

### `[推论]` Parameterized Evidence-Gate, Identifiability & Verification Decision Matrix (`I_ident / G_evid / F_rt / V_cov`)

These checks are engineering suggestions. Use the **Gate contract** above to decide whether to synthesize, backfill or stop.

| Check | What to verify |
|---|---|
| Supported template slots (`I_ident`) | Count a slot only when all its required facts are supported. Divide by the number of slots, recording N/A for an empty template. Remove unsupported assertions or expose gaps as in [llm-summary-identification-step](/concepts/llm-summary-identification-step). |
| Evidence margin (`G_evid`) | The score minus the task threshold shows how close a review was. A positive margin cannot override an unresolved critical claim. |
| Round-trip fidelity (`F_rt`) | If evidence has been transformed, compare it with its source. For reversible edits see [ai-agent-document-fidelity-risk](/concepts/ai-agent-document-fidelity-risk). Recovery can hide two errors that cancel. |
| Verification coverage (`V_cov`) | Record which parts passed deterministic checks, formal proofs and independent review, including unverified assumptions connecting those parts. See [human-machine-scientific-discovery-verification-scarcity](/concepts/human-machine-scientific-discovery-verification-scarcity). |
| Atomic constraint ledger (`L_ledger`) | For each candidate and required condition, record `Satisfied`, `Refuted` or `Unknown`, with an exact source span and locator where available. A refuted condition rules out that candidate. Any unknown condition remains a gap. Require all necessary conditions to be satisfied before endorsing the candidate. This is stricter than [LiveLedger's online update](https://arxiv.org/html/2602.07549v1). |

## Failure modes

### Fluent weak-evidence synthesis

If Analyst runs before Judge passes, the final report may sound complete while being grounded in snippets, duplicated sources, or stale pages.

Control: require source URLs and make unsupported claims visible as gaps or inference.

### Infinite evidence-backfilling loops

If Judge keeps returning “not enough” without budget limits, Manager may continue searching until max turns, timeout, or cost exhaustion.

Control: set hard limits for rounds, sources, scrape calls, latency, and cost; stop after repeated empty or duplicate results.

### Judge-as-style-reviewer

If Judge mainly critiques tone or formatting, it stops being a research quality gate.

Control: Judge should assess source sufficiency, freshness, relevance, conflict, and missing information.

### Tool/vendor coupling

If the workflow assumes one search/scrape provider is always available, external API failure can collapse the research loop.

Control: treat search and scrape as replaceable tool interfaces; record fallback reason and extraction limitations.

## AI Agent mapping

### Wiki

This concept belongs in wiki as an architecture and workflow pattern for research agents. It explains how to structure evidence-gated research without prescribing a specific provider or active runtime change.

### Skills

Do not promote this directly into a AI Agent skill. A future skill or reference may use it only after a local project validates concrete prompts, stop conditions, and evaluator checks.

### Memory

Do not store the article or threshold in memory. It is not a user preference or environment fact.

### Cron / MCP / runtime

Do not create cron jobs, MCP servers, wrappers, or runtime changes from this article alone. Those layers require a separate project-local validation and explicit approval.

## Relationship to existing concepts

- [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework) defines what production agents should evaluate across retrieval, generation, behavior, and production layers; this page narrows that into a research-agent loop where the Judge decides whether evidence is sufficient before synthesis.
- [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs) explains when supervisor-worker or reflexive loops are worth the overhead; this page is a concrete supervisor/Judge pattern for research tasks.
- [agent-self-validation-loops](/concepts/agent-self-validation-loops) covers validation during iterative execution; this page emphasizes evidence sufficiency and source-grounding before final report generation.
- [llm-summary-identification-step](/concepts/llm-summary-identification-step) shares the same principle for summarization: identify what the source supports before generating claims.
- [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path) and [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence) define upstream `locate` → `expand` routing, Freshness Gate qualification, and claim-level citation support (FActScore / ALCE) before candidate evidence reaches this synthesis gate.
- [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection) and [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark) discuss testing bounded graph expansion on questions without supporting evidence. Research sufficiency and tool authorization are separate decisions.

## Operating rules

- Start with the smallest loop that can answer the research question; do not add agents for aesthetics.
- Make Judge output structured and machine-readable.
- Use `missing_information` to route the next search; do not blindly broaden the query.
- Apply the Gate contract to repeated or empty results and exhausted budgets.
- Preserve source URLs and extraction limitations in the final report.
- Treat thresholds from articles as example magnitudes until calibrated locally.
- Keep active AI Agent layer changes behind separate preflight and approval.

## Relations

- refines: [production-ai-agent-evaluation-framework](/concepts/production-ai-agent-evaluation-framework), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs)
- depends_on: [agent-self-validation-loops](/concepts/agent-self-validation-loops), [llm-summary-identification-step](/concepts/llm-summary-identification-step), [hermes-retrieval-priority-and-answer-path](/concepts/hermes-retrieval-priority-and-answer-path), [hermes-knowledge-freshness-and-claim-evidence](/concepts/hermes-knowledge-freshness-and-claim-evidence)
- related: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop), [human-machine-scientific-discovery-verification-scarcity](/concepts/human-machine-scientific-discovery-verification-scarcity), [hermes-layer-routing-decision-checklist](/concepts/hermes-layer-routing-decision-checklist), [agentic-graphrag-pattern-selection](/concepts/agentic-graphrag-pattern-selection), [wiki-cross-source-evidence-navigation-benchmark](/queries/wiki-cross-source-evidence-navigation-benchmark)

