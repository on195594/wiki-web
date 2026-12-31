---
title: Agent Context — System Prompt, Tools and Examples
created: 2026-10-17
updated: 2026-12-26
type: concept
tags:
  - agent
  - llm
  - context-engineering
  - workflow
sources:
  - raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md
  - raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md
  - raw/articles/microsoft-developer-ai-coding-agents-use-technology-2026-05-27.md
  - https://developer.microsoft.com/blog/how-ai-coding-agents-actually-use-your-technology/
  - raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md
  - raw/articles/langchain-paid-media-agent-2026-09-13.md
  - https://www.langchain.com/blog/paid-media-agent
  - docs:https://impeccable.style/docs/
  - concepts/ai-agent-tool-selection-architecture.md
  - concepts/hermes-context-engineering-design-priorities.md
  - https://arxiv.org/html/2507.11538v1
  - https://arxiv.org/html/2509.21051v1
  - https://arxiv.org/pdf/2607.19257v1
  - https://arxiv.org/html/2407.03978v3
  - https://arxiv.org/html/2408.10943v2
  - https://arxiv.org/html/2505.14810v2
  - https://arxiv.org/html/2604.09443v4
  - https://arxiv.org/html/2611.11571v1
  - https://arxiv.org/html/2501.12948v2
  - https://developers.openai.com/api/docs/guides/reasoning-best-practices
  - https://arxiv.org/html/2506.14641v3
  - https://www.anthropic.com/research/effective-context-engineering-for-ai-agents
status: stable
description: 说明如何区分逐条命中、整组全对和多轮持续遵从，检查工具候选是否覆盖任务，并按目标模型和失败类型选择示例。
volatility: medium
review_by: 2027-02-07
aliases:
  - static-agent-context
  - prompt-tools-and-examples
  - Agent静态上下文
  - 系统提示词与工具示例
verified_at: 2026-11-02
---

# Agent Context — System Prompt, Tools and Examples

## Summary

装配系统指令、工具和示例时，先看关键约束能否同时满足，再看正确工具是否进入候选、示例能否减少实际错误。权限与确定性校验由宿主执行。装配总原则见 [agent-context-engineering](/concepts/agent-context-engineering)，运行时历史与状态见 [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)。

## System prompt: operating brief, not exhaustive script

[Agent 提示词教程](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md) 将系统提示词作为操作简报。写明目标、权限边界、工具使用原则、停止条件和输出要求。只在特定任务需要的流程可以按需读取。

### 并发规则遵从率与多层指令冲突（`C_static` 门禁）

比较指令遵从率时，先确定什么算一次成功。下列数字使用不同的统计单位。

| 检查对象 | 论文实际统计的结果 |
| --- | --- |
| 单条要求 | [IFScale，§4.2、表 1](https://arxiv.org/html/2507.11538v1) 要求商业报告覆盖 500 个指定关键词时，`gemini-2.5-pro-preview` 的 68.9% 是关键词命中率，不能当成报告全对率 |
| 整份回答 | [VeyraBench，表 4](https://arxiv.org/pdf/2607.19257v1) 按格式和放置位置汇总。80 条规则时，Gemini Flash 和 Qwen 27B 的全对率仍有 1.9% 和 0.6%，其余三项为零。到 120 条时五项均为零。该合成实验不能给出生产提示词的条数上限 |
| 一组条件分支 | [ComplexBench，图 7](https://arxiv.org/html/2407.03978v3) 将同一分支结构下条件不同的指令组成一组。GPT-4 在多层嵌套 Selection 的 Coherent Test 中有 14.9% 的组全部答对 |
| 连续多轮 | [SysBench，表 4](https://arxiv.org/html/2408.10943v2) 的 Dependent 子集里，GPT-4o 的 `R5 = 33.7%` 表示前五轮每轮都满足全部约束。即使第五轮表现稳定，累计全对率也可能下降 |
| 优先级冲突 | [ManyIH-Bench，§4、表 2](https://arxiv.org/html/2604.09443v4) 对编码和指令跟随两类共 853 个样本分配优先级，要求所有生效指令满足，编码题还须通过单测。序数优先级设置下十个模型整体通过率为 4.1%–42.7%，不能视为线上编码 Agent 的权限执行率 |

[Harada 等，图 6](https://arxiv.org/html/2509.21051v1) 用逻辑回归等方法估计多条指令同时满足的概率。实际验收可直接测试常见组合。涉及推理时，可参考 [MathIF，表 3](https://arxiv.org/html/2505.14810v2)，分开记录题目是否答对和输出约束是否满足。

**工程建议（`C_static`）**　用目标模型测试关键要求同时出现、条件切换和指令冲突的情况。能由 Schema 或检查器验证的要求交给代码。权限由宿主执行，具体边界见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)。[运行时策略实验，表 4](https://arxiv.org/html/2611.11571v1) 在 33 个有效变体中分别测量校验器单独运行时放行多少，普通参数校验放行 18 个，任务绑定能力加信息流控制放行 1 个。这个对照比较两种校验器，无法量出提示词相对校验器的差距。

### Project mode declaration as high-density context

[towardsdatascience-context-engineering-data-scientists-2026-08-30](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md) 提出用**短模式声明 + 不可省略硬边界**（如在既有 `AGENTS.md` / `CLAUDE.md` 中标明当前属于 EDA、研究还是生产交付）替代冗长分支规则；模式标签仅表达高密度策略差异，数据权限、生产写入与回滚红线仍须显式写出，单一模式项目无需强加模板。

### UI 设计上下文：产品目标与定向改进意图

[Impeccable 官方文档](https://impeccable.style/docs/)（Paul Bakaus 署名，2026-10-01 提取并于 2026-11-02 在线复核文档首页与 24 个命令概览；未核验子页面或复现安装实效）提供了高密度 UI 上下文实例：初始化记录目标受众与产品目标，迭代时用定向维度（如 `typeset` 排版层级、`layout` 视线分组、`quieter` 降噪）描述局部问题并明确保留既有有效决策，同时区分效果图先行（comp-led）与直接编码（code-led）的经验取舍。`[推论]` UI 改进可将上下文收敛为“受众目标 + 本轮改进维度 + 保留决策”，复用既有项目文档并结合 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 的浏览器渲染截图验收，不替代功能与可访问性检查。

### On-demand skill decomposition, not one microtask per file

拆分微任务子技能的唯一可迁移判据是：拆分能实质省略当前任务的无关上下文、子流程具备独立触发与验证边界，且现有 owner 已无法清晰承载；否则保持单一 owner 加按需 reference（瘦身准则见 [hermes-skill-refactoring-methodology](/concepts/hermes-skill-refactoring-methodology)）。

## Tools: narrow action surface with negative boundaries

按 [工具选择教程](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md) 的思路，说明工具适用场景、排除条件、成本、失败信号和恢复办法。相似工具容易混淆时先厘清职责。收窄候选集时也要测是否遗漏关键工具。

### AX 级联补充：可见不等于可用

[Microsoft Developer，The information cascade](https://developer.microsoft.com/blog/how-ai-coding-agents-actually-use-your-technology/) 用七步说明编码工具如何影响最终交付。宿主装配上下文后，模型理解可用能力、选择并调用工具、处理响应、生成代码，再依据诊断结果迭代。定位问题时，先查描述是否入窗，再查工具选择和调用是否正确，最后检查结果与报错是否支持后续修复。来源记录见 [microsoft-developer-ai-coding-agents-use-technology-2026-05-27](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/microsoft-developer-ai-coding-agents-use-technology-2026-05-27.md)。

### 工具可用性与逐轮候选集分离

[ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) 维护可用、召回、选对、执行成功四个环节的条件概率。以正确工具已获授权、候选外工具不能直接调用的单目标任务为例，候选太窄会漏召回，候选太宽可能增加选择错误。两阶段发现与全集直选要在同一批完整任务上比较，计入发现、回退、延迟及缓存成本。预算分配见 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)。

### Paid Media Agent：按需工具与确定性计算案例

[LangChain 的实践报告，第 3 节](https://www.langchain.com/blog/paid-media-agent) 称平台提供 200 多个工具，其中较小的只读目录仅加载描述与参数就需约 38,000 Token。改用搜索、读取所选工具的 Schema、执行三步后，首轮约 12,000 Token，广告写入另走审批路径。报告流程还将日期对齐、汇总和比较交给 Python，并减少模型调用。整份报告提速不能单独归因于工具发现。案例边界见 [langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/langchain-paid-media-agent-2026-09-13.md)。

## Examples: demonstrate behavior, not only answers

[DeepSeek-R1，Prompting Engineering](https://arxiv.org/html/2501.12948v2) 报告其评测中加入示例后表现退化，建议直接说明问题和输出格式。[OpenAI 推理模型指南](https://developers.openai.com/api/docs/guides/reasoning-best-practices) 建议先试零样本，复杂输出可补充与指令一致的输入输出示例。这些建议没有确立统一的退化机制。

[Cheng 等，表 3](https://arxiv.org/html/2506.14641v3) 比较零样本与带示例的思维链提示。Qwen2.5-72B-it 在 LogicQA 上零样本为 62.96%，加入三个示例后为 12.66%。这项实验没有比较工具调用、澄清或停止示例的效果。

[Anthropic，The anatomy of effective context](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents) 建议根据测试暴露的失败补充少量有代表性、覆盖不同情形的示例。**工程建议**　若问题是模型分不清何时行动，可用一对相近输入演示边界。例如只读查询的对象明确时查证，出现两个同名对象且没有区分依据时先澄清。用未出现在示例中的相邻情形复测，确认正确调用和正确停止都能做到。

## Relations
- refines: [agent-context-engineering](/concepts/agent-context-engineering)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)
- related: [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [hermes-skill-refactoring-methodology](/concepts/hermes-skill-refactoring-methodology), [agent-self-validation-loops](/concepts/agent-self-validation-loops)

