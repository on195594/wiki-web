---
title: AI Agent Workflow Layering and Adoption Order
created: 2026-04-17
updated: 2026-12-26
type: concept
tags:
  - agent
  - mcp
  - automation
  - workflow
  - configuration
  - decision
sources:
  - https://www.langchain.com/blog/patterns-for-building-persistent-agents
  - https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent
  - raw/articles/openai-codex-best-practices-2026-04-17.md
  - raw/articles/x-lanlance-code-mode-json-plumbing-2026-08-24.md
  - https://arxiv.org/abs/2402.01030
  - https://blog.cloudflare.com/code-mode/
  - https://blog.cloudflare.com/code-mode-mcp/
  - https://www.anthropic.com/research/advanced-tool-use
  - https://platform.claude.com/docs/en/agents-and-tools/tool-use/programmatic-tool-calling
  - comparisons/agent-tool-and-interoperability-paradigms.md
status: stable
volatility: medium
review_by: 2027-01-24
description: 说明 Agent 工作流分层与落地顺序、CodeAct/Code Mode
  编排取舍，以及持续任务如何选择规则告警、定时判断或有界目标循环，何时共享心跳或停止检查。
aliases:
  - agent-workflow-layering-and-adoption-order
  - Agent工作流分层与落地顺序
  - 程序化工具编排采用边界
verified_at: 2026-11-02
---

# AI Agent Workflow Layering and Adoption Order

## Summary

本页从 [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering)（及 [openai-codex-best-practices-2026-04-17](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/openai-codex-best-practices-2026-04-17.md)）等来源提炼可移植的职责分层：指令与任务边界、长期知识、方法、工具、确定性编排、验证和可选调度。它是设计参考，不说明任一 Agent 已具备全部能力；先复用现有组件，有真实缺口才扩展。持续任务先看「8. Scheduling layer: cron」：需要按时触发，不代表每轮都要调用模型。

章节路由：`Capability-based layer mapping` · `What this means for AI Agent today` · `Adoption order for AI Agent` · `Concrete decision rules` · `Anti-patterns for AI Agent` · `Practical interpretation of the Codex article` · `Relations`

## Capability-based layer mapping
### 1. Instruction layer
指令与上下文应区分权威级别，按目标宿主支持的规则入口装配：
- system prompt
- developer rules
- 用户请求与显式偏好
- 按需参考的 memory / skills catalog（存在时；不自动获得系统指令权威）
- repo 或项目内本地上下文

这一层决定：语言风格、安全边界、工具纪律、验证要求，以及什么该写入 memory / wiki / skill。

### 2. Task framing layer
进入执行前，任务仍需收敛成：
- 目标
- 上下文
- 约束
- 完成标准

在 AI Agent 里，这通常来自用户当前消息、当前线程已形成的决策，以及必要时的 plan / TODO / 子任务拆解。任务没收敛时，更多工具只会把模糊执行得更快。

### 3. Durable knowledge layer
AI Agent 的长期知识并不只靠一个文件系统位点：

#### Wiki
适合：概念、架构、对比、长期问答、外部文章编译结果。

#### Memory
适合：稳定用户偏好、持久环境事实、短小但长期有用的约束。

#### Sessions recall
适合：跨会话找回最近处理过的问题背景，以及还不值得正式入库的过程经验。

应区分 durable knowledge 和 runtime context；这是设计要求，不是所有 Agent 已实现的产品事实。

### 4. Method layer: skills
当宿主支持 Skill 或项目已有 SOP 时，可复用方法应承载：
- 某一类任务的稳定方法
- 触发条件
- 步骤顺序
- 常见坑
- 验证方式
- 明确边界与 handoff

设计原则应继续保持：窄 scope、明确输入输出、少做大而全、出现重复 prompt 或重复纠错后再沉淀。

### 5. Live capability layer: MCP + tools
AI Agent 的外部实时能力由两部分组成：
- MCP server / external integration
- 本机与内建工具调用

这层适合处理 repo 外数据、动态系统状态、外部平台动作和自动化执行接口。关键约束不是“能接多少”，而是是否真的减少手工往返、是否有稳定收益、是否会放大错误权限（MCP 无状态传输与 OAuth 2.1 安全门禁由子页 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries) 主维护；CLI、Skills、MCP、Code Mode 与 A2A 的六参数选型分界见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)）。

### 6. Programmatic execution layer: Code Mode

[x-lanlance-code-mode-json-plumbing-2026-08-24](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/x-lanlance-code-mode-json-plumbing-2026-08-24.md) 补充了 live capability 与 verification 之间缺失的一层：工具负责提供能力和权限边界，代码负责把这些能力组合成一次可重跑、可检查的执行。

职责分工：

- LLM 负责理解目标、处理歧义、规划、生成程序和语义判断。
- `execute_code` 或等价沙箱负责分页、循环、过滤、排序、连接、重试、格式转换和工具间参数搬运。
- MCP / API / CLI 继续负责连接、文档、鉴权和外部动作；Code Mode 改变消费方式，不取消协议与权限边界。
- 只把压缩后的结果、异常和验证证据交回模型，而不是让完整中间 JSON 反复穿过上下文。

路由依据是数据流，不是调用次数：即使只有少量工具调用，只要中间载荷很大且处理是确定性的，也值得对比程序化方案；反之，即使调用很多，只要每一步都需要新的语义判断，就仍应由模型逐步控制。单次调用已经能直接返回答案时，不增加脚本包装。

确定性编排交给目标项目已有脚本、代码执行工具或工作流 owner，不依赖特定名称的私有 Skill。这一层与 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary) 的原则一致，但覆盖范围从数据分析扩展到通用工具编排。

### 6.1 CodeAct 与多步工具调用：何时先处理明细再返回

当下一步只依赖固定字段和转换规则时，先比较逐轮调用与程序编排。若每一步都需要理解新材料、确认授权或处理歧义，保留相应的判断点。

1. [CodeAct](https://arxiv.org/abs/2402.01030) 让模型用代码表达动作，用变量、循环和条件分支串联步骤。代码可执行不代表转换正确，仍须检查结果与异常路径。
2. [Cloudflare 的 MCP 实例](https://blog.cloudflare.com/code-mode-mcp/) 暴露 `search()` 与 `execute()`；[Anthropic PTC](https://platform.claude.com/docs/en/agents-and-tools/tool-use/programmatic-tool-calling) 让代码在执行容器内调用获准的工具。前者的接口不是后者的必要条件。两者都可以先处理明细，再让模型读摘要。
3. **[推论] 分开算输入量和费用**。若每轮只调一次工具，所有结果原样保留，且最后还有一次回答请求，则第一个结果在后续每次请求中出现，最后一个结果只出现一次。若每次结果等长，累计提交的结果 token 数随调用次数呈二次增长。但裁剪、并行调用或压缩会改变次数；前缀缓存也会改变计费和实际计算量。

用相同任务、完成标准和授权范围对照测试。分别按实际费率计算未缓存输入、缓存读写、输出、工具和沙箱费用，再比较总费用、延迟、失败与重试。不要把 token 数与沙箱费用直接相加。实验数据见 [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms)，逐次授权见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries) 与 [how-i-should-use-hermes-for-ai-coding-with-typed-boundaries](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries)。
证据边界：外部基准的节省比例与端点规模均受原始任务分布约束，可迁移的核心原则是“模型做开放语义判断，代码做确定性搬运与编排”。

### 7. Verification layer
这篇 Codex 文章里最值得 AI Agent 吸收的，不是名词，而是验证闭环。可迁移的验证原则是：
- 修改后要验证
- 不能靠“做了”推断“成功了”
- 要用 read/check/list/test/tool output 做 grounding

因此 verification 不应只是附属动作，而应被视为独立层。任何 write / patch / config / external action 后，都要回到验证层闭环。

### 8. Scheduling layer: cron
目标系统支持且已授权调度时，才引入自动触发。它只适合承接：
- 输入稳定
- 方法稳定
- 失败代价可控
- 交付目标明确

如果 workflow 还依赖人工纠偏，就不该直接升到 cron；应先让 skill 成熟。

#### “帮我盯着”需要哪种执行方式？

[LangChain 的持续任务案例（2026-12-14）](https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent)把阈值提醒交给确认后创建的告警规则，把每轮都要判断的问题交给定时检查，遇到开放目标则先向用户追问衡量指标。

[设计推论] 同样是跟踪客服工单，按所需判断选择最简单的方式，三者不是必须逐级升级的阶段：

- **条件已确定 → 规则或脚本。** “转人工率超过约定阈值就提醒”：按固定口径计算和比较，不唤醒模型。数据缺失不能当作未超阈值，异常与业务提醒分开，见 [public-info-monitoring-automation-methodology](/concepts/public-info-monitoring-automation-methodology)。
- **问题固定、答案需要解释 → 定时 Agent。** “每周判断主要转人工原因有没有变化”：程序先汇总数据，模型只解释差异。保留上次成功结果，区分按变化通知与固定交付；失败不能覆盖成功基线。
- **只给出期望结果 → 先澄清，再决定是否启动有界循环。** “减少不必要的转人工”：先约定基线、目标、不得恶化的指标、预算、验收与停止条件。未获修改授权时只提交建议，不自动改线上系统。自主度和终止条件见 [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows)、[loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow)。

调度器只决定何时触发。发起人授权、任务取消与重试见 [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)；投递受众与静默条件见 [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing)。

#### 回访、目标和周期任务何时停止？

[Nathan Drezner（LangChain，2026-12-19）](https://www.langchain.com/blog/patterns-for-building-persistent-agents) 的 Goals 与 Heartbeat 示例为每位用户分别设置心跳。每次唤醒后，Agent 用该用户的身份检查活跃目标，只在已有授权和约定的跟进时间内推进。周期任务各有时间表。

[推论] 判断本次执行结束后是否还应唤醒，可以按任务的验收条件区分。

- **一次性回访**到约定时点检查一次，兑现后结束。若仍需跟进，明确下一次检查条件。
- **长期目标**要记录预期结果、验收条件、状态与进展、下一步和下次检查条件。例如，若约定双方均须接受会议邀请，就要等到双方确认才算完成。暂停时不推进，完成或放弃后从活跃目标中移除。
- **周期任务**按仍有效的约定执行。每周简报本周已交付，下周仍须按时检查。暂停、取消、到期或授权失效时停止自动交付。

仅在同一用户的授权范围内，为能容忍相似检查延迟的目标共享心跳。若下次唤醒可能错过某个目标的截止时间，可为该目标单独设置定时触发或事件通知。

## What this means for AI Agent today
### Inspect actual capabilities first

先确认目标宿主已提供哪些指令、存储、方法、工具、编排与调度能力。缺少某一层不构成缺陷；没有相应需求就跳过。

### Biggest failure mode: layer mixing
最常见的退化路径是：
- 把一次性任务规则写进 memory
- 把长期概念只留在 session 里
- 把 repo 外动态数据硬塞进 wiki
- 把还不稳定的流程急着做成 cron
- 把本应拆成 skill 的方法继续靠临时 prompt 维持

AI Agent 下一阶段更重要的是“层间路由正确”，不是“层数更多”。

### Missing piece: stronger routing discipline
[hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries) 已经定义了边界，但从这篇文章反推，后续最值得加强的是更显式的路由判断：
- 这是规则，还是方法？
- 这是长期知识，还是当前任务状态？
- 这是外部实时数据，还是应落库的稳定资料？
- 这是适合 skill，还是已足够成熟可上 cron？

## Adoption order for AI Agent
更适合当前 AI Agent 的推进顺序是：
1. 先把 instruction / verification 纪律守住
2. 再把 wiki / memory / skill 的边界路由守稳
3. 再扩 MCP，把高价值外部能力接进来
4. 把无需模型理解的工具编排和中间载荷交给已有脚本或受控代码执行器
5. 最后才把已稳定的 skill 升级为 cron automation

原因很简单：边界没守住时，更多外部源只会让上下文更乱；验证不严格时，自动化只会放大错误；skill 还没稳定时，cron 只会把人工噪声周期化。

## Concrete decision rules
### Put it in wiki when
- 这是可长期复用的概念、架构、案例、对比、编译结果
- 回答未来问题时值得被检索与引用

### Put it in memory when
- 这是稳定偏好、长期事实、环境约束
- 信息很短，但未来反复有用

### Put it in a skill when
- 这是一类任务的固定方法
- 已经出现重复 prompt 或重复纠错
- 需要稳定 handoff 和验证步骤

### Use MCP/tooling when
- 信息在 repo / wiki / session 之外
- 数据会变
- 需要直接调用工具而不是只读描述

### Use programmatic execution when
- 多步工具间存在分页、过滤、排序、连接、重试或参数搬运
- 中间结果不需要模型理解，代码可直接得到下一步输入或最终值
- 把流程放入 `execute_code` 能减少模型可见载荷、往返次数或机械调用
- 若每一步都依赖新的语义判断，或单次直接调用已经足够，则不进入该层

### Use cron when
- 方法已稳定
- 输入模式稳定
- 输出目标清晰
- 不需要频繁人工纠偏

## Anti-patterns for AI Agent
- 用 memory 代替 wiki
- 用 session 代替 skill
- 用 prompt 代替方法沉淀
- 用 cron 代替流程设计
- 用 MCP 代替知识建模
- 用“做过了”代替“验证过了”

## Practical interpretation of the Codex article
把 Codex 原文翻成更符合 AI Agent 的一句话就是：
- AI Agent 不该把所有能力都压进一次会话里临时协调，而应把规则、知识、方法、外部能力、验证和调度分层治理。

## Relations

- depends_on: [hermes-memory-skills-wiki-boundaries](/concepts/hermes-memory-skills-wiki-boundaries), [hermes-knowledge-architecture](/concepts/hermes-knowledge-architecture)
- related: [codex-agent-workflow-layering](/concepts/codex-agent-workflow-layering), [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [how-i-should-use-hermes-for-ai-coding-with-typed-boundaries](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries), [agent-tool-and-interoperability-paradigms](/comparisons/agent-tool-and-interoperability-paradigms), [public-info-monitoring-automation-methodology](/concepts/public-info-monitoring-automation-methodology), [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows), [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow), [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries), [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing)

