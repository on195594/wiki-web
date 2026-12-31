---
title: 智能体中心与能力中心：跨端接手研究，还是只共享结果？
created: 2026-12-14
updated: 2026-12-14
type: comparison
tags:
  - agent
  - architecture
  - comparison
  - harness
  - mcp
  - decision
sources:
  - concepts/agent-production-harness-and-cloud-runtime-boundaries.md
  - concepts/deterministic-analytics-llm-reasoning-boundary.md
  - concepts/mcp-stateless-architecture-and-authorization-boundaries.md
  - https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md
  - https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/src/types.ts
  - https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/src/harness/submissions.ts
status: stable
description: 用跨端研究与试算案例区分执行过程、领域规则和结果的归属，比较智能体中心与能力中心架构，并以 Pi Durable 1.10.0 说明工具隔离和恢复边界。
aliases:
  - agent-centric
  - capability-centric
  - 双入口研究系统
  - 研究运行时与领域能力
volatility: low
---

# 智能体中心与能力中心：跨端接手研究，还是只共享结果？

## Summary

**关掉发起任务的客户端，另一个入口还需要接着做什么？** 如果只需查阅资料、笔记和计算结果，共享数据和可独立调用的能力就够了。若还要知道任务进展、停止执行，或沿原上下文追问，就要明确由哪个运行时保存并继续这段工作。这两项要求不冲突：**集中管理需要延续的研究，独立实现可复用的业务规则。**

以下是面向人和外部 AI 共用分析系统的设计推论。两种名称描述谁控制研究过程，不规定部署拓扑。文末的 SDK 行为只限指定版本。

## 谁对研究过程负责

| 决策 | 能力中心（Capability-centric） | 智能体中心（Agent-centric） |
| --- | --- | --- |
| 谁选择下一步 | 各客户端调取资料和计算工具，自行组织分析 | 应用内智能体在同一运行时中选择材料与工具 |
| 换端能接手什么 | 显式保存的成果；应用无法恢复未提交的客户端推理过程 | 获授权者可按会话标识查看、停止、继续应用托管的研究 |
| 得到什么 | 能直接利用外部模型，简单任务不必再调用内部模型 | 客户端不必各自实现研究编排，可共享进度和上下文 |
| 付出什么 | 不同客户端的方法可能分叉，交接时容易丢失假设 | 运行时升级牵涉未完成的工作；把普通操作也交给模型会增加成本和延迟 |

如果只有一次性查数，不必为将来可能出现的长任务先建调度器。反过来，若每次换端都要人工复述上轮判断，增加更多查询工具也无法补回那段过程。此时先让两个入口操作同一会话，而不是在各端同步两份任务状态。

## 一次换仓试算，三种操作

以合成的研究场景为例。人用 Web，外部 AI 用 MCP。两端都能完成任务，不要求按钮与工具一一对应。使用者选择要做的事，不必在两套研究引擎间选择。

1. **按指定数量试算。** 获授权的外部 AI 指定方案和时点，应用取数后把持仓、现金、价格、费率和滑点假设显式传给计算函数。函数返回扣费后的仓位，不自行读取最新行情，也不依赖会话。若外部 AI 自行解释，交接时保存其结论即可。
2. **问「与维持现状相比，换仓值得吗？」** 需要跨端追问时，把方案及可复算的输入交给获授权的研究会话。智能体可以复用同一函数验证数字，再解释差异。不要把客户端转述的数字当作原始依据。
3. **查看进度、停止或调整。** 人从 Web 读取或停止这次运行，无需模型重新总结。修改数量时先按原口径重算，只有要求重新判断时才继续推理。保存一次试算不等于提交交易。

**用费率变更检验可扩展性。** 计费函数只接收业务参数，不接收 Web 请求、MCP 消息或运行时会话。只改费率就不改提示词或会话引擎；若增加费用明细，才扩展需要展示明细的接口。先接入实际需要它的一端，不必把智能体的每个内部工具都发布成外部接口。

**要复盘的是判断，不是聊天记录。** 仅对日后要比较的建议保留当时输入、口径、方案和理由。即使费率更新、笔记改写或会话归档，也应能按原口径复算。计算与解释的分工见 [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary)。

## 共享不意味着扩大权限

- **盲研要隔离实际能接触的资料。** 仅隐藏持仓工具还不够，个人笔记或嵌套调用也可能暴露持仓。只给新会话公开材料和不含持仓的问题；要结合账户时，另开获授权的会话引用公开结论，不把持仓带回盲研会话。
- **接手不继承对方的权限。** 会话标识用于定位，不是凭据。调用者须有权读取已有内容；后续操作同时受会话原有范围和调用者当前授权约束。直接调用和经智能体转调遵守相同边界，参见 [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)。
- **能提议不等于能提交。** 若敏感操作必须本人决定，最简单的做法是只让智能体拟草案，由本人在可信渠道核对具体内容并提交，不让模型转述充当确认。

## 用 Pi Durable 1.10.0 检验四个常见假设

以下核对的是 [v1.10.0 的公开文档与源码](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md#L1-L5)，不是其他版本的承诺，也不是端到端运行验证。

| 容易误判 | 固定版本的行为与设计含义 |
| --- | --- |
| 跨端找会话就要另建会话表 | 可以[枚举会话](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/src/types.ts#L1027-L1031)，并用[会话文档与创建时初始化](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md#L980-L1015)保存标题或范围。先区分列举与复杂检索；元数据本身不执行授权。 |
| 模型看不到的工具就无法使用 | [`modelTools` 只缩小模型看到的集合](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md#L437-L451)。检查会话实际启用的 `tools`，以及其他工具通过嵌套调用可达的 `callable`。 |
| 两个入口可以各开一个写进程 | [同一存储要求单写进程，运行时不提供跨进程锁](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md#L1056)。多个客户端可经同一写入宿主接入，不各自恢复同一份工作。 |
| 提交去重等于业务只写一次 | [同一会话按 `requestId` 查找已有提交](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/src/harness/submissions.ts#L229-L238)：类型不同报错，同类型不比较完整内容。进程在工具执行中退出时，只有[声明可安全重放的工具](https://github.com/earendil-works/pi/blob/23b38e60d3506a7fefc2b31db65e680f4d7a8350/packages/durable/README.md#L339)才可能自动重跑。若业务写入已完成但结果未记下，应先核实业务记录，再决定是否重试。 |

**何时删除自建代码？** 先核对当前版本的原生能力，只补实际缺口。升级时按原故障场景验证等价性，特别是未完成任务和已发生的外部写入。迁移必要数据与调用方后，删除被替代的实现，保留仍有价值的业务行为测试。更广的恢复边界见 [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)。

## Relations

- refines: [agent-production-harness-and-cloud-runtime-boundaries](/concepts/agent-production-harness-and-cloud-runtime-boundaries)
- related: [deterministic-analytics-llm-reasoning-boundary](/concepts/deterministic-analytics-llm-reasoning-boundary), [mcp-stateless-architecture-and-authorization-boundaries](/concepts/mcp-stateless-architecture-and-authorization-boundaries)

