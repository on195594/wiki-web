---
title: Agent 工单：异步交接与任务状态
created: 2026-12-07
updated: 2026-12-07
type: concept
tags:
  - agent
  - workflow
  - orchestration
  - governance
sources:
  - docs:https://www.langchain.com/blog/unreasonable-effectiveness-of-ticketing-systems-for-agents
status: stable
description: 按工单发起者和执行者选择异步交接方式，用最小记录保留负责人、阻塞项、下一步和验收证据。
aliases:
  - 智能体工单
  - Agent 异步交接
  - async-agent-handoffs
volatility: low
verified_at: 2026-12-07
---

# Agent 工单：异步交接与任务状态

## Summary

任务需要跨会话接续、等人裁决或由不同执行者接手时，用一条可持续更新的工单记录：**当前谁负责、在等什么、下一步做什么、凭什么算完成。** 同一会话内即可核验并闭环的任务，通常留在会话待办即可。

## 按发起者与执行者区分四种工单

Harrison Chase 在 LangChain 的 [The unreasonable effectiveness of ticketing systems for agents](https://www.langchain.com/blog/unreasonable-effectiveness-of-ticketing-systems-for-agents)（2026-12-06）中按谁创建、谁执行划分四种模式：

1. **人 → 人：** 传统工单的基线，明确工作内容并追踪由谁完成。
2. **人 → Agent：** 交付任务范围和验收标准。适合相似、独立、易于列举与核验的任务，例如客服；完成记录可为后续评测提供素材。
3. **Agent → 人：** 交付阻塞项和需要人处理或裁决的事项。LangChain 的内部 GTM Agent 把待批准的敏感外联操作交给销售人员，后者可在看板上异步处理。
4. **Agent → Agent：** 交付拆分后的工作和进展。Factory Workstreams 的示例中，Agent 为自己或子代理创建工单，跟踪长任务的子任务；有上下游依赖时，在交接中显式记录。

## 最小工单模板与使用边界

**Wiki 提炼：** `目标与范围｜当前负责人｜状态／阻塞｜下一步｜验收标准或证据链接`。移交时更新负责人和下一步；等待人工裁决时，写清谁需要决定什么；关闭前按标准核验结果并留下可复查的证据。执行者报告完成与验收通过是两个状态。

- **审批权：** 工单可以记录审批请求与结果，创建工单不授予执行权限；需授权的动作继续遵守 [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows) 所区分的监督与控制边界。
- **委派与验证：** 任务拆解、并发隔离和父级验收仍沿用 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)；工单只承载交接所需的状态和引用。
- **事实源：** 优先沿用已有可共享的记录，不把工件内容复制进多处工单。涉及项目工件与外部工单的权威归属时，见 [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types)。

## 证据边界

原文给出作者经验、团队实践和厂商案例，没有提供对照或量化收益。可借用分类与交接思路；模板是 Wiki 提炼，不是经验证的默认流程，也不要求引入特定看板、队列或自动审批。

## Relations

- related: [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types)

