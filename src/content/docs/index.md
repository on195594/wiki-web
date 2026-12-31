---
title: Wiki Index
created: 2026-04-16
updated: 2026-12-29
type: meta
status: current
description: 面向人类与 AI Agent 的公开长期知识库入口，覆盖智能体架构、上下文工程、评测验证、安全治理、软件工程法则与投资/LifeOS
  方法论；检索知识、核验时效或沉淀复用结论时从此路由。
---

# Wiki Index

> 可跨用户、跨项目复用的公开知识目录。
> 这里记录正式知识页面，不记录个人运行状态、私有会话或任务台账。
> 使用知识前按 [AI Agent Retrieval Priority and Answer Path](/concepts/hermes-retrieval-priority-and-answer-path) 执行 Freshness Gate；摄取分类见 [Wiki Ingestion Workflow](/concepts/wiki-ingestion-workflow)。
> Last updated: 2026-12-29

## 按任务进入

人类与 AI Agent 共用以下正文和证据。按需要选择入口，无需通读目录。

| 现在要做什么 | 入口 |
|---|---|
| 理解知识库如何分层 | [共享知识架构](/concepts/hermes-knowledge-architecture) |
| 找概念、方法或决策 | [完整主题目录](/topics)；[先读页面 Summary，再按需要追来源](/schema#human-and-ai-agent-readers) |
| 判断知识是否仍适用 | [检索与新鲜度规则](/concepts/hermes-retrieval-priority-and-answer-path) |
| 判断内容与证据是否可入库 | [Wiki Schema：准入、主维护位置、证据范围与历史保留](/schema) |
| 新增或更新知识 | [入库流程](/concepts/wiki-ingestion-workflow) · [写作规范](/concepts/hermes-wiki-page-writing-standards) |
| 检查链接、来源与结构 | [健康检查规范](/concepts/hermes-wiki-lint-and-health-check-standards) · [健康检查操作指南](https://github.com/on195594/wiki/blob/main/_meta/wiki-health-check-runbook.md) |
| 接入 AI Agent | [Agent 按需检索入口](/operations/agent-shared-wiki-index) |
| 组织 AI 编程任务 | [工作流入口选择](/concepts/ai-coding-agent-workflow-types) · [类型边界与验证](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries) |
| 评估 Agent 架构方案 | [智能体中心与能力中心：跨端接手还是共享结果](/comparisons/agent-centric-vs-capability-centric-architecture) · [编排取舍](/concepts/agent-orchestration-production-tradeoffs) · [评测框架](/concepts/production-ai-agent-evaluation-framework) |
| 设计人机协同：异步交接、自主度授权与主动打断 | [Agent 工单与异步交接](/concepts/agent-ticketing-for-async-handoffs) · [人类结果与主动打断设计原则](/concepts/ai-agent-human-outcome-design-principle) · [Agent 自主度阶梯](/concepts/agent-autonomy-ladder-for-hermes-workflows) · [执行前假设挑战者](/concepts/ai-assumption-challenger-before-execution) · [认知替代与技能形成](/concepts/ai-assistance-cognitive-substitution-and-skill-formation) |
| 装配 Agent 上下文、控制长对话漂移与设计状态压缩 | [Agent 上下文工程总纲](/concepts/agent-context-engineering) · [静态提示词、工具与示例](/concepts/agent-context-prompt-tools-and-examples) · [历史、状态折叠与有界加工](/concepts/agent-context-history-state-and-bounded-processing) · [上下文设计优先级](/concepts/hermes-context-engineering-design-priorities) · [上下文层操作规则](/concepts/hermes-context-layer-operating-rules) |
| 选择工具与跨代理互操作协议 | [工具与跨边界互操作范式对照](/comparisons/agent-tool-and-interoperability-paradigms) · [MCP 无状态架构与授权安全边界](/concepts/mcp-stateless-architecture-and-authorization-boundaries) · [工具选择架构](/concepts/ai-agent-tool-selection-architecture) |
| 优化 Agent 成本、缓存与模型路由 | [资源优化与路由](/concepts/agent-resource-optimization) · [生产延迟与成本基线](/concepts/production-agent-evaluation-baselines) |
| 设计与评测 Agent 记忆与经验固化 | [经验固化闭环](/concepts/agent-experience-consolidation-loops) · [记忆架构与评测基准对照](/comparisons/agent-memory-architectures-and-evaluation-benchmarks) · [批处理蒸馏与持久 Wiki 对照](/comparisons/managed-agents-knowledge-wiki-vs-governed-markdown-wiki) · [跨源证据导航评测基线](/queries/wiki-cross-source-evidence-navigation-benchmark) |
| 评估 Agent 安全与防提示注入边界 | [安全架构与提示注入防御](/concepts/agent-security-architecture-and-prompt-injection-defense) · [执行沙箱与浏览器隔离](/concepts/agent-execution-sandboxing-and-browser-isolation) · [Skill Provider 治理边界](/concepts/agent-skill-provider-governance-boundary) |
| 查工具配置与能力边界 | [Claude Code 工作流](/concepts/claude-code-practical-workflow-tips) · [Codex 工作流分层](/concepts/codex-agent-workflow-layering)；[具体命令先核对页面的局部证据与官方文档](/schema#local-volatile-claims) |
| 排查生产事故与设计只读监控 | [SRE 事故响应模式](/concepts/google-sre-gemini-cli-incident-response) · [Agent 事故响应接入与安全边界](/comparisons/hermes-vs-google-sre-agentic-incident-response) · [公开信息监控自动化方法](/concepts/public-info-monitoring-automation-methodology)；[执行仍以目标项目 runbook 与审批制度为准](/comparisons/hermes-vs-google-sre-agentic-incident-response#证据边界与不推广事项) |
| 让两套投研系统独立研究、事后对照 | [A 股双轨投研协作总纲](/concepts/dual-track-investment-research-charter) · [a-share-research 与 a-share-durable 技术对照](/comparisons/a-share-research-vs-a-share-durable) · [多智能体同错与分歧](/concepts/multiagent-systemic-failure-modes) |
| 构建投资风控与评估企业基本面 | [投资风险控制框架](/concepts/investment-risk-control-framework) · [普通人长期投资系统](/concepts/ordinary-investor-investment-system) · [多资产组合构建与分散](/concepts/portfolio-construction-and-multi-asset-diversification) · [公司基本面分析决策地图](/queries/company-analysis-decision-map) · [主动交易执行与复盘决策地图](/queries/tactical-trading-execution-decision-map) |
| 规划个人成长、职业跃迁、家庭教育与资金协同（LifeOS） | [LifeOS 总览](/concepts/lifeos-overview) · [工作与职业模型](/concepts/work-and-career-operating-model) · [家庭教育模型](/concepts/family-education-operating-model) · [个人成长模型](/concepts/personal-growth-operating-model) |
| 判断 OKF 工具能否直接读取本库 | [OKF v0.3 适用边界](/queries/okf-for-hermes-wiki-governance-assessment#直接读取仓库会遇到什么) · [本地字段对照](/schema#local-fields-vs-okf-v02--v03) |
| 查看治理与变更 | [Schema](/schema) · [变更日志](https://github.com/on195594/wiki/blob/main/log.md) |

历史 `hermes-*` 文件路径保留以兼容引用；标题和摘要定义当前通用知识范围。Hermes 产品评估与历史决策仍保留产品名，不能当作所有 Agent 的能力声明。

## 浏览主题目录

[概念与方法](/topics#concepts) · [维护与接入](/topics#operations) · [对比分析](/topics#comparisons) · [问题与决策](/topics#queries)（公网产品与框架文档直接查核官方源，不在库内维护镜像，见[实体边界说明](/topics#entities)）

完整页面清单与摘要集中在[主题目录](/topics)维护；新增或更新页面时同步对应条目，任务入口变化时再更新本页。Agent 可先筛选 `_meta/catalog.json`，再读取少量正文。

