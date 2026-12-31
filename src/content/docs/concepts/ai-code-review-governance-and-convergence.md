---
title: AI Code Review Governance, Traceability, and Convergence
created: 2026-11-02
updated: 2026-12-26
type: concept
tags:
  - agent
  - ai-coding
  - workflow
  - governance
  - verification
  - evaluation
sources:
  - raw/articles/thenewstack-kill-code-review-theater-2026-09-30.md
  - docs:https://www.oreilly.com/radar/code-review-after-code-gets-cheap/
  - raw/articles/claude-dev-solving-code-review-at-anthropic-2026-10-15.md
  - raw/articles/addyosmani-critical-thinking-when-agents-do-the-work-2026-11-03.md
  - concepts/hermes-ai-workflow-formalization-principles.md
  - concepts/agent-self-validation-loops.md
  - https://claude.dev/blog/solving-code-review-at-anthropic/
  - https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/
  - https://davisjam.github.io/model-based-agentic-software-engineering/book/se-handbook/software-engineering-handbook.pdf
  - https://sback.it/publications/icse2013.pdf
  - https://sback.it/publications/icse2018seip.pdf
  - https://dora.dev/ai/gen-ai-report/dora-impact-of-generative-ai-in-software-development.pdf
  - https://dora.dev/dora-report-2025/
  - https://services.google.com/fh/files/misc/dora-roi-of-ai-assisted-software-development-2026.pdf
  - https://arxiv.org/html/2611.18939v1
  - https://arxiv.org/html/2509.14745v3
  - https://www.faros.ai/blog/ai-acceleration-whiplash-takeaways
  - docs:http://csis.pace.edu/~ogotel/research/GOTEL94%20An%20Analysis%20of%20the%20Requirements%20Traceability%20Problem.pdf
  - https://swehb.nasa.gov/plugins/viewsource/viewpagesrc.action?pageId=215777306
  - https://swehb.nasa.gov/plugins/viewsource/viewpagesrc.action?pageId=32604549
  - https://www.computer.org/csdl/magazine/co/1978/04/01646911/13rRUILLkyp
  - https://web.eecs.umich.edu/~weimerw/2022-481F/readings/mutation-testing.pdf
  - https://arxiv.org/html/2102.11378v2
  - https://arxiv.org/html/2103.07189v1
  - https://arxiv.org/html/2501.12862v1
  - https://engineering.fb.com/2026/10/29/security/catching-bugs-before-they-land-jittestings-human-on-the-loop-approach-at-full-scale/
  - https://pubsonline.informs.org/doi/10.1287/opre.9.3.383
  - https://www.informs.org/content/download/255808/2414681/file/little_paper.pdf
  - https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/single-server-queue-in-heavy-traffic/81C55BC00A68FE6D5385638AA0B0AF37
  - https://academic.oup.com/jrsssb/article/24/2/383/7035157
  - https://www.veracode.com/blog/2026-genai-code-security-report-ai-risk/
  - https://arxiv.org/abs/2609.23270
  - https://arxiv.org/html/2609.23270v1
  - https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen
  - https://arxiv.org/abs/2605.17062
  - https://labs.cloudsecurityalliance.org/wp-content/uploads/2026/04/CSA_research_note_slopsquatting-ai-supply-chain_20260419-csa-styled-1.pdf
  - https://www.gitclear.com/ai_assistant_code_quality_2025_research
  - https://www.gitclear.com/the_ai_code_quality_maintainability_gap
status: stable
description: 定义 AI 生成代码的分层审查、Gotel/NASA 双向追溯、Google/Meta 增量变异测试、安全默认漏洞与
  Slopsquatting 依赖准入门禁、克隆膨胀监控及风险分级收敛，并以 Little 定律、Kingman 重负载公式约束审查容量边界。
aliases:
  - ai-code-review-governance
  - code-review-convergence
  - agentic-code-review
  - orchestration-tax
  - AI代码审查治理与收敛
  - 代码审查容量与追溯边界
volatility: medium
review_by: 2027-05-01
verified_at: 2026-12-07
---

# AI Code Review Governance, Traceability, and Convergence

## Summary

本页作为 [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)（Principle 4）的子主题，解决 AI 编程的代码激增下如何避免“形式化走过场（review theater）”与“Agent 互审死循环”：以需求—实现双向追溯识别行为偏移，以断言有效性与影响半径分配人工审查深度，并用前置自验证、共识降噪、风险分级审批、三轮收敛上限与快速回滚构建防线，以**回滚率与事故率不上升**作为硬护栏。

章节路由：`1. 自动验证不替代共享理解：保留决策、讨论与责任` · `2. 以双向追溯、测试有效性与影响半径决定审查深度` · `3. 分层防线、风险分级审批与审查收敛：以回滚率约束人类注意力` · `4. 先读证据，并让生成吞吐服从可承担责任的处理能力` · `5. 全页证据与采用边界` · `Relations`

## 1. 自动验证不替代共享理解：保留决策、讨论与责任

Ankit Jain 在 [thenewstack-kill-code-review-theater-2026-09-30](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/thenewstack-kill-code-review-theater-2026-09-30.md)（2026-09-30）指出，“Agent 编写 → AI 评论 → Agent 修改 → 人类略看合并”的 review theater 既漏检“是否在解正确问题”，也切断团队知识传递（其提出的 `Argue / Capture / Codify / Debate / Own` 五层仅界定各环节负责什么，不把五层设为所有工作流程的必经重流程）：

1. **分开验实现与判目标**：测试与类型仅覆盖已编码条件（与 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 一致）；未决业务目标与取舍须交回责任人裁决，不以多模型共识替代（执行前反迎合挑战见 [ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution)）。
2. **保留决策理由而不堆积对话**：跨会话、多人或高反悔成本决策在既有 spec / ADR / PR 中记录选型依据、被拒备选与未决分歧；局部可逆小修不额外造文档。
3. **重复规范下沉确定性检查**：可判定规则优先固化为类型、测试或静态检查而非堆叠提示词（如“金额禁用浮点数”属团队规则示例；晋升门禁见 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)）。
4. **自动检查不免除主体责任**：明确规则维护人、剩余风险裁决人与发布批准人；高风险代码按安全、权限与生产数据边界执行人工审查。

**原典与行业队列实证**：
- **现代代码审查原典**：Bacchelli & Bird（ICSE 2013，[微软 CodeFlow 570 条评论与 873 人调研](https://sback.it/publications/icse2013.pdf)）发现实际评论 **29%（165/570）针对可维护性、仅 14%（78/570）涉功能逻辑缺陷**，核心瓶颈在于理解意图与上下文；Sadowski 等（ICSE-SEIP 2018，[Google Critique 900 万 CL 统计](https://sback.it/publications/icse2018seip.pdf)）显示高效审查依赖极小批量与 Tricorder 静态分流（**中位修改 24 行**、逾 `35%` 仅改 1 文件、中位 1 人审核、周转低于 `4h`）。
- **AI 时代验证税与 PR 粒度**：[DORA 2024](https://dora.dev/ai/gen-ai-report/dora-impact-of-generative-ai-in-software-development.pdf) 测得 AI 采用率每升 `25%` 关联吞吐 `-1.5%`、稳定性 `-7.2%`；[DORA 2025](https://dora.dev/dora-report-2025/) 与 [DORA ROI 2026](https://services.google.com/fh/files/misc/dora-roi-of-ai-assisted-software-development-2026.pdf) 报告吞吐正相关（非同团队纵向追踪），缺乏小批量与自动测试时验证税仍压制稳定性。Watanabe 等（TOSEM 2026，[arXiv:2509.14745v3](https://arxiv.org/html/2509.14745v3)，567 个 Claude Code PR）测得首提新增中位数 `48` 行 vs 人工 `24` 行（删除 `7` vs `8`），多目标 PR 占 `85/213` vs 人工 `27/221`，`214/475` 合入前有修改（不等同人工返工）。
- **辅助审查普及率与观测遥测**：Newman、Bird 等（微软 2026-11，[arXiv:2611.18939v1](https://arxiv.org/html/2611.18939v1)，$N=2,590$）报告 `82%` 受访者个人用过 AI 辅助审查（非团队采用率，未证明缓解或加剧积压）；[Faros AI（2026-04，22,000 名开发者非随机观测）](https://www.faros.ai/blog/ai-acceleration-whiplash-takeaways)报告首审等待中位数 `+156.6%`、审查停留 `+441.5%`、免审合并 `+31.3%`；TNS 文章标有 Aviator 赞助及 CrewAI 投资披露，其“近 1000 条评论 / 前 20 类问题”仅作启发建议。

## 2. 以双向追溯、测试有效性与影响半径决定审查深度

Markus Eisele 在 [Code Review After Code Gets Cheap](https://www.oreilly.com/radar/code-review-after-code-gets-cheap/)（2026-10-16 发布；2026-10-17 提取并于 2026-11-02 在线复核可读正文，未核验流程图图像）与 James C. Davis 在 [*The Software Engineering Handbook*（2026-11-19 修订第 9 章）](https://davisjam.github.io/model-based-agentic-software-engineering/book/se-handbook/software-engineering-handbook.pdf) 确立了四条操作准则：
1. **双向追溯从实际 diff 出发**：结合 Gotel & Finkelstein（ICRE 1994，[pre-RS vs post-RS 追溯原典](http://csis.pace.edu/~ogotel/research/GOTEL94%20An%20Analysis%20of%20the%20Requirements%20Traceability%20Problem.pdf)）与 NASA [SWE-052](https://swehb.nasa.gov/plugins/viewsource/viewpagesrc.action?pageId=215777306) / [SWE-072](https://swehb.nasa.gov/plugins/viewsource/viewpagesrc.action?pageId=32604549)，**前向追溯**（需求 → 代码/测试）查遗漏，**反向追溯**（实际 diff → 共享组件、未编辑调用方与上游需求）查镀金与隐式副作用（2026 合成需求一致性基准不作免审依据）。
2. **防范代码与测试共谋误解**：CI 全绿不证明预期符合需求；审查边界断言（必要时临时移除关键检查确认变红）及验收标准自身变更，换模型重审不替代确定性断言与人工裁决。
3. **按影响半径、可逆性与主张层级取证**：小 diff 不等于低风险；组件交互或端到端主张须在对应层级取证，防范两项检查共享同一未验证假设。例如原文虚构退款例中（超过 `100` 欧元须额外审批、恰好 `100` 欧元无需），测试须区分 `100` 与 `100.01` 并验证真实阻断付款请求；若 Agent 在共享支付客户端私加超时重试，回滚部署无法追回重复退付资金。
4. **证据绑定当前待批 commit**：将核心主张锚定至当前修订的具体测试断言与 CI 结果，代码再改即刷新证据。

### 用增量与 LLM 引导变异测试验证关键断言

行覆盖率无法识别无断言或弱断言测试，工业级变异测试分三层落地：
1. **耦合效应与等价变异体**：DeMillo、Lipton & Sayward（1978，[IEEE 记录](https://www.computer.org/csdl/magazine/co/1978/04/01646911/13rRUILLkyp)，付费墙摘要；交叉核对 [Jia & Harman 2011 综述 PDF](https://web.eecs.umich.edu/~weimerw/2022-481F/readings/mutation-testing.pdf)）提出称职程序员假设与故障耦合效应；评分须剔除外部行为一致的等价变异体（占随机变异 `10%–40%`，通用判定不可判定）。
2. **差分限定与贫瘠节点过滤（Google）**：Petrović 等（2021，[arXiv:2102.11378v2](https://arxiv.org/html/2102.11378v2)，776,740 个 CL / 1,690 万变异体）仅变异 PR 改动行、跳过日志/缓存等 AST 贫瘠节点且每行至多留 1 个变异体，将单审中位变异体从 **820 压至 7 个**、有效动作率从 `15%` 升至 `89%`；6 年 1,502 个高优生产缺陷回溯（[arXiv:2103.07189v1](https://arxiv.org/html/2103.07189v1)）证实 **`70%`** 存在变异耦合。
3. **LLM 定向变异与即时测试推送（Meta ACH / JiTTesting）**：Foster 等（2025，[arXiv:2501.12862v1](https://arxiv.org/html/2501.12862v1)，10,795 个 Kotlin 类）结合等价检测器（精确率 `0.95` / 召回率 `0.96`）直接推送杀变异单测，工程师接受率 **`73%`** 且 **`49%`（277/571）** 新增有效测试未增加任何行覆盖率；[Meta 2026-10 JiTTesting](https://engineering.fb.com/2026/10/29/security/catching-bugs-before-they-land-jittestings-human-on-the-loop-approach-at-full-scale/) 以随 PR 运行的不入库短命测试取得 `60%` 真阳性率，半年上线前拦截 74 起严重隐私故障（SEV 降 `20%`）。

`[推论]` 审查结算、权限或高频回归路径时优先做**差分定向变异抽检**（如将 `> 100` 变为 `>= 100` 检验边界断言），仅对改变约定业务行为的存活变异补强断言。

### 安全默认缺口、Slopsquatting 依赖准入与克隆膨胀监测

除功能缺陷与断言强度外，2025–2026 年实证表明 AI 生成代码在**安全基线、依赖供应链与长期可维护性**三处存在结构性退化，须前置纳入确定性过滤层 $p_{\text{filter}}$（静态依赖图与共变影响面识别见 [repository-level-code-intelligence-layer](/concepts/repository-level-code-intelligence-layer)）：

1. **默认安全通过率停滞不前**：[Veracode 2026 GenAI Code Security Report（2026-07）](https://www.veracode.com/blog/2026-genai-code-security-report-ai-risk/) 在跨模型、语言与 CWE 类别的无定向提示测试中发现约 **`44%`** 的任务引入安全漏洞，平均安全通过率仅 **`56%`**（较早期 `55%` 几乎原地踏步）。[arXiv:2609.23270v1（2026-09）](https://arxiv.org/html/2609.23270v1) 的五模型配对评估进一步指出，单靠泛化安全提示词难以收口，需在金额、时间、幂等与访问控制等高危域提供结构化规格框架。
2. **包名幻觉与 Slopsquatting 供应链投毒**：[Spracklen 等（USENIX Security 2025 杰出论文）](https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen) 在 16 个模型、57.6 万份 Python/JS 样本中测得商用模型包名幻觉率至少 `5.2%`、开源模型 `21.7%`（累计 `205,474` 个虚构包名）。2026 年前沿模型复现研究（[arXiv:2605.17062v4，2026-05，199,840 次生成并对照实时 PyPI/npm 复核](https://arxiv.org/abs/2605.17062)）证实前沿模型幻觉率已降至 **`3.6%–5.0%`**（生成级 `2.2%–3.4%`，开源与闭源差距消失），但 Python 仍高于 JS、`104` 个虚构包名被全部 5 个前沿模型共同幻觉，且至少 **`23` 个模型建议包名曾托管过恶意软件**。结合 [Cloud Security Alliance 研究简报（2026-04，注：非官方 AI 辅助研究稿）](https://labs.cloudsecurityalliance.org/wp-content/uploads/2026/04/CSA_research_note_slopsquatting-ai-supply-chain_20260419-csa-styled-1.pdf)，当 Coding Agent 自主执行 `pip/npm install` 时，人类原本扫视包名的隐式检查点消失，须将**依赖白名单、注册表存在性/发布时长校验与锁文件固定**设为合并与执行前置门禁。
3. **代码克隆膨胀与重构萎缩（Maintainability Gap）**：[GitClear（2025）](https://www.gitclear.com/ai_assistant_code_quality_2025_research) 及 [2026 Maintainability Gap 研究摘要](https://www.gitclear.com/the_ai_code_quality_maintainability_gap) 追踪行业提交发现，代表重构复用的移动行（moved lines）占比从 2021 年的 `25%` 降至 2024 年不足 `10%`，复制粘贴行从 `8.3%` 升至 `12.3%`（2024 年首次反超重构行），含重复代码块的提交两年间增长约 `10×`。`[推论]` 在代码审查与 CI 观测中应把**新增重复块比率与未清理临时副本**作为长期退化警戒信号，防止仓库退化为只增不改的“永生 V1”债堆。

## 3. 分层防线、风险分级审批与审查收敛：以回滚率约束人类注意力

Osmani、Lunt & Wang 在 [claude-dev-solving-code-review-at-anthropic-2026-10-15](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/claude-dev-solving-code-review-at-anthropic-2026-10-15.md)（[原文正文](https://claude.dev/blog/solving-code-review-at-anthropic/)，收敛比例与均轮次沿用 2026-10-18 采集记录、未重核图表像素；2026-10-19 局部复核确认敏感路径与 CI 至少一人审，纠偏早期 raw 摘要表误并的两人审）给出约 `90%` 代码由 Agent 生成时的七层防线（内部复盘指标：monorepo 日均变更由 5 月约 `2,500` 增至 9 月逾 `30,000`；Claude Code 仓 6–9 月合并 PR 翻倍、回滚率降逾 `40%`；实质评论占比 `16% → 54%`；收敛改造后一轮通过率 `65% → 78%`、五轮以上 `8.9% → 1.5%`、均轮次 `2.08 → 1.32`）：

1. **前置自验证与源头规则**：开 PR 前作者 Agent 必跑测试/构建/Lint/UI 比对并经独立 subagent 审 diff（见 [agent-self-validation-loops](/concepts/agent-self-validation-loops)、[subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）；高频问题下沉为 Lint、Skill、`CLAUDE.md` 或模块所有者的 `REVIEW.md`（限 Nit 数、标跳过路径、强制文件行号证据）。
2. **多 Agent 共识降噪与阻断结案**：按 `Quick / Standard / Deep` 并行寻错与独立投票过滤，仅发共识问题并标 `Important / Nit / Pre-existing`；未结案缺陷或安全发现阻断合并。
3. **按变更风险分级审批与四条责任红线**：双分类器区分低风险（文档、文案、特性开关后增量）、中风险（常规产品及缓存/自动更新/系统提示词等敏感区）与高风险（核心高危路径，少数需两人审；所有者敏感路径与 CI 文件至少一人审）。必须守住：（a）轻审批仅限受信任作者；（b）Agent 审批永不顶替人类名额；（c）发起 Prompt 的人类担责；（d）审批绑定单一 commit，新推送或手工解冲突即失效重审（团队尚无回滚率波动自动收紧审批的熔断器，缺阻断 CI、合并队列、开关灰度与秒级回滚前严禁照搬零人工审批）。
4. **强制三轮收敛与事故回归集**：针对双 Agent 互审死循环（曾现通宵逾 50 轮且 `59%` 指摘首轮即存在），强制**三轮上限**（超限退回重审方案）、后续仅重审增量 diff、按类报错一次修完且禁重发旧意见（补充 [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow)），并用历史事故/回滚 PR 构建回归集校准误报（见 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation)）。
5. **人类聚焦五项高阶裁决**：是否值得构建、高风险代码、范式级架构、核对自动检查盲区、以及结果担责（配合合并队列、灰度与按需代码可视化解释）。

### 按变更触发验证：从观察到拦截

Addy Osmani 记录了 Claude Code 团队如何为审查配置独立规则、观察新门禁和评估漏检。[How the Claude Code team thinks about verification（2026-11-16）](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/)

1. **按 diff 触发检查，隔离裁判规则。** 每项可靠性检查记录「从 diff 可识别的触发条件 → 要检查的行为 → 相关事故或 PR」，由代码负责人维护。例如，会话存储或消息类型变化时，检查旧会话记录能否安全加载。审查读取基准或默认分支的 `REVIEW.md`；PR 可以提议修改规则，但本次审查不用它刚改过的版本裁判自己。
2. **新门禁先观察，再决定是否拦截。** 先记录哪些提交本会被挡，不实际阻断；回看误报后再决定是否启用强制模式。团队还记录每个提交采用何种验证方式，包括未验证的情况。**[推论]** 验证方式记录不是通过证据；验收仍应核对绑定到当前修订的实际结果。
3. **分阶段诊断漏检。** 在已有的历史事故评测中，分别衡量「初次发现 → 验证后保留 → 最终报告」的召回率，区分一开始未发现缺陷，还是后续验证或筛选丢掉了真实问题。保留稳定变更作为对照以监测误报，不用一个端到端分数掩盖差异。

## 4. 先读证据，并让生成吞吐服从可承担责任的处理能力

[addyosmani-critical-thinking-when-agents-do-the-work-2026-11-03](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/addyosmani-critical-thinking-when-agents-do-the-work-2026-11-03.md) 强调：（1）收到完成通知先读实际执行命令与输出再读摘要；（2）显式审查 Agent 替人作出的默认值、排除范围与冲突取舍；（3）警惕生成产量超出人类敢署名担责产量的**编排税（orchestration tax）**——积压超限时应先强化自动验证或主动降并发/缩批次，而非降低证据标准（人类理解与认知替代诊断见 [ai-assistance-cognitive-substitution-and-skill-formation](/concepts/ai-assistance-cognitive-substitution-and-skill-formation)）。

### 排队论形式化：Little 定律、Kingman 拥塞公式与审查容量边界

`[推论]` 结合 **Little 定律**（[Little 1961](https://pubsonline.informs.org/doi/10.1287/opre.9.3.383)；有限窗免稳态精确恒等及积压侵蚀服务率见 [Little 2011 PDF](https://www.informs.org/content/download/255808/2414681/file/little_paper.pdf) §4.1.1）与 **Kingman 重负载近似**（[Kingman 1961](https://www.cambridge.org/core/journals/mathematical-proceedings-of-the-cambridge-philosophical-society/article/single-server-queue-in-heavy-traffic/81C55BC00A68FE6D5385638AA0B0AF37)、[1962](https://academic.oup.com/jrsssb/article/24/2/383/7035157)，付费墙摘要核对）：设候选生成率 $\lambda_{\text{gen}}$、前置过滤拦截率 $p_{\text{filter}} \in [0, 1)$、人类有效审查率 $\mu_{\text{rev}} = 1/\tau_{\text{rev}}$，则单评审员瓶颈（如敏感模块 CODEOWNERS 退化的 $G/G/1$）利用率与排队延迟满足：
$$\rho_{\text{rev}} = \frac{\lambda_{\text{gen}}(1 - p_{\text{filter}})}{\mu_{\text{rev}}} < 1, \qquad W_q \approx \left(\frac{\rho_{\text{rev}}}{1 - \rho_{\text{rev}}}\right)\left(\frac{c_a^2 + c_s^2}{2}\right)\tau_{\text{rev}}, \qquad L_{\text{WIP}} = \lambda_{\text{eff}}(W_q + \tau_{\text{rev}})$$

- **高利用率拥塞爆炸**：$\rho_{\text{rev}}$ 从 `0.70` 推至 `0.95` 时，$\frac{\rho}{1-\rho}$ 从 `2.33` 暴涨逾 8 倍至 `19.0`（积压切换开销还会反噬 $\mu_{\text{rev}}$），强压消化必退化为 Review Theater。
- **小步单一意图降方差**：拆分单意图小 PR 附验证证据，同步压低服务耗时方差 $c_s^2$ 与 $\tau_{\text{rev}}$。
- **多轮互审收缩判据**：设单轮修复消解率 $\beta_{\text{fix}}$、新缺陷再生率 $\gamma_{\text{regen}}$，仅当净收缩率 $r_{\text{conv}} = 1 - \beta_{\text{fix}} + \gamma_{\text{regen}} < 1$ 时缺陷期望 $D_0 r_{\text{conv}}^k$ 收敛；否则互改振荡，须设硬上限 $K_{\max}=3$ 且仅重审增量 diff（见 [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow)）。

## 5. 全页证据与采用边界

Anthropic 两篇工程实践（含 2026-11-16 验证机制自述）属同一团队内部复盘而非独立外部验证（无公开原始数据集或跨组织受控对照），O'Reilly 退款阈值与“编排税”属方法与容量框架而非通用实证常数；`CLAUDE.md`、`REVIEW.md`、`/code-review`、`/security-review` 及放行阈值均为来源特定实现。2026-12-07 增补的 Veracode、GitClear 属行业遥测报告，CSA Slopsquatting 简报自标为非官方 AI 辅助研究稿，Spracklen (2025) 与 `arXiv:2605.17062v4` 核对自公开摘要与论文记录，均未作本地复现。全页仅沉淀审查治理知识，不默认启用自动合并、多 Agent 辩论、必填 PR 模板、Hook、Skill 或权限变更。

## Relations

- refines: [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)
- depends_on: [agent-self-validation-loops](/concepts/agent-self-validation-loops), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)
- related: [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation), [ai-assumption-challenger-before-execution](/concepts/ai-assumption-challenger-before-execution), [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow), [ai-assistance-cognitive-substitution-and-skill-formation](/concepts/ai-assistance-cognitive-substitution-and-skill-formation), [repository-level-code-intelligence-layer](/concepts/repository-level-code-intelligence-layer)

