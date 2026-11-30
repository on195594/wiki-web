---
title: Agent Context — System Prompt, Tools and Examples
created: 2026-10-17
updated: 2026-11-30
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
  - raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md
  - raw/articles/langchain-paid-media-agent-2026-09-13.md
  - docs:https://impeccable.style/docs/
  - concepts/ai-agent-tool-selection-architecture.md
  - concepts/hermes-context-engineering-design-priorities.md
  - https://arxiv.org/html/2507.11538v1
  - https://arxiv.org/html/2509.21051v1
  - https://arxiv.org/html/2607.19257v1
  - https://arxiv.org/html/2407.03978v3
  - https://arxiv.org/html/2408.10943v2
  - https://arxiv.org/html/2505.14810v2
  - https://arxiv.org/html/2611.29775
  - https://arxiv.org/html/2404.13208v1
  - https://arxiv.org/html/2502.15851v2
  - https://arxiv.org/html/2604.09443v4
  - https://arxiv.org/html/2611.11571v1
  - https://arxiv.org/html/2501.12948v2
  - https://developers.openai.com/api/docs/guides/reasoning-best-practices
  - https://arxiv.org/html/2506.14641v3
  - https://arxiv.org/html/2605.09678v1
  - https://www.anthropic.com/research/effective-context-engineering-for-ai-agents
status: stable
description: 说明 Agent
  静态上下文面的设计：并发指令的逐条与整组遵从率、多层指令优先级坍塌与运行时监视器边界、窄工具面四阶选择漏斗及区分推理轨迹与动作边界的示例选型。
volatility: medium
review_by: 2027-03-02
aliases:
  - static-agent-context
  - prompt-tools-and-examples
  - Agent静态上下文
  - 系统提示词与工具示例
verified_at: 2026-11-02
---

# Agent Context — System Prompt, Tools and Examples

## Summary

本页是 [agent-context-engineering](/concepts/agent-context-engineering) 的子主题（综合 [machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/machinelearningmastery-prompt-engineering-agentic-ai-2026-05-19.md) 与 [machinelearningmastery-tool-selection-ai-agents-2026-07-06](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/machinelearningmastery-tool-selection-ai-agents-2026-07-06.md)），处理每次运行都要装配的静态上下文面：system prompt、tools 与 examples。核心结论是：system prompt 不能保证多条规则同时得到遵守，也不能代替权限校验，应保持低规则计数的操作简报并将确定性不变量下沉至代码/Schema 门禁；工具面越窄、边界越清晰越好，且“可见”不等于“可用”；示例应避免注入干扰强推理模型的思维链轨迹，聚焦输入—动作/澄清/停止边界。动态历史与状态加工见 [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing)。

## System prompt: operating brief, not exhaustive script

System prompt 应定义角色、权限边界、工具使用原则、停止条件和输出契约，但不应试图用自然语言 `if-else` 穷举所有分支。`SOUL.md`、`CLAUDE.md`、`AGENTS.md` 提供全局或项目级行为边界，skill 的 `Trigger / Workflow / Pitfalls / Verification` 提供按需任务边界，不应把外部文章模板直接塞入全局常驻层。

### 并发规则遵从率与多层指令冲突（`C_static` 门禁）

2024–2026 年的受控指令遵循实验采用不同指标衡量静态提示词的可靠性：

- **先区分逐条命中与整组全对**：[Harada et al.（EMNLP 2025 Findings）](https://arxiv.org/html/2509.21051v1) 在文本与代码生成实验中发现，指令越多，同时满足全部指令越难；作者用逻辑回归估计成功率，而非假设各条指令独立。[IFScale](https://arxiv.org/html/2507.11538v1) 要求商业报告包含 500 个指定关键词，最佳模型平均满足约 `68%` 的要求，并非 `68%` 的报告全部合格。[VeyraBench](https://arxiv.org/html/2607.19257v1) 则统计整组全对率：在该合成任务的 80 条规则条件下，五个受测模型在四种排版中均未出现全对样本。这个结果不能推出所有模型或生产提示词都有同一条数上限。
- **逻辑嵌套、多轮衰减与长推理冲突**：[ComplexBench（NeurIPS 2024, arXiv:2407.03978v3）](https://arxiv.org/html/2407.03978v3) 中嵌套条件分支（`Selection`）使 `GPT-4` 跌至 `14.9%`；[SysBench（ICLR 2025, arXiv:2408.10943v2）](https://arxiv.org/html/2408.10943v2) 显示系统提示词逐轮严格遵从率在第 5 轮跌至 `33.7%`；[MathIF（arXiv:2505.14810v2）](https://arxiv.org/html/2505.14810v2) 与 [ComplexIF（2026-11, arXiv:2611.29775）](https://arxiv.org/html/2611.29775)分别考察推理时的指令遵从和多轮多约束任务；ComplexIF 可验证任务上，14 个模型满足全部约束的平均比例为 `25.1%`，不等于测得了思维链长度的因果效应。
- **多层 Agent 指令特权坍塌**：尽管双层指令层级训练（[Wallace et al., 2024, arXiv:2404.13208v1](https://arxiv.org/html/2404.13208v1)）改善了简单场景，但在显式指令冲突下顶层优先率跌至 `9.6%–45.8%`（[Control Illusion, arXiv:2502.15851v2](https://arxiv.org/html/2502.15851v2)）；当真实编码与编排 Agent 叠加 6–12 层指令源（平台系统提示、全局与子目录 `AGENTS.md`、Skill、工具描述、同侪代理消息）时，前沿模型在 [ManyIH-Bench（2026-09, arXiv:2604.09443v4）](https://arxiv.org/html/2604.09443v4) 上坍塌至 **`25.3%–42.7%`**。

**[推论] 静态规则检查（`C_static`）**：用目标模型和实际任务检查关键要求能否同时满足。格式与类型交给 Schema / Linter，条件分支按需加载（见 [hermes-skill-refactoring-methodology](/concepts/hermes-skill-refactoring-methodology)）；权限不变量不依赖提示词。[运行时策略实验](https://arxiv.org/html/2611.11571v1) 报告的 `45%` 和 `97%` 分别是朴素校验器和能力绑定校验器对有效变体的拦截率，不是提示词与监视器的对照（安全边界见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)）。

### Project mode declaration as high-density context

[towardsdatascience-context-engineering-data-scientists-2026-08-30](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/towardsdatascience-context-engineering-data-scientists-2026-08-30.md) 提出用**短模式声明 + 不可省略硬边界**（如在既有 `AGENTS.md` / `CLAUDE.md` 中标明当前属于 EDA、研究还是生产交付）替代冗长分支规则；模式标签仅表达高密度策略差异，数据权限、生产写入与回滚红线仍须显式写出，单一模式项目无需强加模板。

### UI 设计上下文：产品目标与定向改进意图

[Impeccable 官方文档](https://impeccable.style/docs/)（Paul Bakaus 署名，2026-10-01 提取并于 2026-11-02 在线复核文档首页与 24 个命令概览；未核验子页面或复现安装实效）提供了高密度 UI 上下文实例：初始化记录目标受众与产品目标，迭代时用定向维度（如 `typeset` 排版层级、`layout` 视线分组、`quieter` 降噪）描述局部问题并明确保留既有有效决策，同时区分效果图先行（comp-led）与直接编码（code-led）的经验取舍。`[推论]` UI 改进可将上下文收敛为“受众目标 + 本轮改进维度 + 保留决策”，复用既有项目文档并结合 [agent-self-validation-loops](/concepts/agent-self-validation-loops) 的浏览器渲染截图验收，不替代功能与可访问性检查。

### On-demand skill decomposition, not one microtask per file

拆分微任务子技能的唯一可迁移判据是：拆分能实质省略当前任务的无关上下文、子流程具备独立触发与验证边界，且现有 owner 已无法清晰承载；否则保持单一 owner 加按需 reference（瘦身准则见 [hermes-skill-refactoring-methodology](/concepts/hermes-skill-refactoring-methodology)）。

## Tools: narrow action surface with negative boundaries

Agent 能调用工具不等于应该暴露更多工具。工具越宽、越相似、越缺少失败语义，模型越容易在多步执行中选错工具。

本页只保留上下文装配层的原则：工具描述应让模型知道“何时使用、何时不用、失败后怎么办、成本/风险是什么”；高风险工具不靠提示词自觉控制，必须配合权限、审批、审计和回滚。工具类型、Schema 与依赖注入详见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)。

### AX 级联补充：可见不等于可用

Microsoft Developer 的 AX 文章（[microsoft-developer-ai-coding-agents-use-technology-2026-05-27](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/microsoft-developer-ai-coding-agents-use-technology-2026-05-27.md)）指出，工具注册成功只代表进入候选面，真正可用须穿过五步级联：（1）harness 是否将描述装入上下文；（2）意图是否语义匹配到该工具；（3）模型是否调用工具而非凭旧参数记忆猜测；（4）Schema 与返回载荷是否紧凑可执行；（5）CLI/LSP/test 报错能否支撑自修复（预算配合见 [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management)）。

### 工具可用性与逐轮候选集分离

[ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture) 区分“系统允许使用哪些工具”与“当前步骤让模型看到哪些工具”，并形式化了四阶条件概率漏斗：
$$P_{\text{succ}}(q) = P_{\text{avail}}(t^* \in \mathcal{T}_{\text{avail}}) \cdot R_K(t^* \in \mathcal{C}_K \mid t^* \in \mathcal{T}_{\text{avail}}) \cdot S_K(\hat{t} = t^* \mid t^* \in \mathcal{C}_K) \cdot E_{t^*}(\text{exec ok} \mid \hat{t} = t^*)$$
`[推论]` 对齐 [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities) 的分层有效窗口预算主模型，静态工具装配须守住两条边界：（1）**严控静态基荷 $B_{\text{sys}}$**，避免宽泛低频工具 Schema 常驻挤压状态与生成余量、拉低全集工具选择准确率 $S_N$；（2）**按完整任务比较端到端净收益**，比较两阶段发现 $R_K S_K E_K$ 与全集直选 $S_N E_N$ 时必须计入发现工具的额外调用、延迟与前缀缓存击穿成本。

### Paid Media Agent：按需工具与确定性计算案例

LangChain 的 [langchain-paid-media-agent-2026-09-13](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/langchain-paid-media-agent-2026-09-13.md) 展示了“模型负责判断，代码负责可复现计算”与工具渐进披露的生产实例：将原始广告与管线指标改由 Python 确定性对齐计算后，冻结测试集耗时由 `1,112` 秒（约 `390` 万输入 Token）降至 `85` 秒；将 200 余个接口收敛至 `Search → Read schema → Run` 后，首轮工具上下文由约 `38,000` Token 降至 `12,000` Token；跨系统指标按权威源分治并诚实保留无法关联的缺口（数值仅限原案例测试集）。

## Examples: demonstrate behavior, not only answers

2025–2026 年实证研究明确区分了**推理轨迹示例（Few-shot CoT）**与**动作边界示例（Behavioral Examples）**的相反效应：

- **强推理模型慎用静态思维链 Few-shot**：[DeepSeek-R1（arXiv:2501.12948v2）](https://arxiv.org/html/2501.12948v2) 与 [OpenAI 推理模型指南](https://developers.openai.com/api/docs/guides/reasoning-best-practices)均指出 Few-shot CoT 会锚定并退化模型内生推理搜索；[Cheng et al.（2026, arXiv:2506.14641v3）](https://arxiv.org/html/2506.14641v3) 实测显式推理示例在跨格式逻辑任务上引发严重负迁移（如 `Qwen2.5-72B` 在 LogicQA 从零样本 `62.96%` 暴跌至 3-shot `12.66%`，LSAT-LR 从 `84.65%` 跌至 `41.55%`），反事实规则任务亦证实 Few-shot 无法替代真实世界状态建模（[arXiv:2605.09678v1](https://arxiv.org/html/2605.09678v1)）。
- **保留紧凑的动作与停止边界示例**：[Anthropic（2025）](https://www.anthropic.com/research/effective-context-engineering-for-ai-agents) 指出，对工具型 Agent 最具性价比的示例不是冗长边缘规则清单或人工编写的思维链，而是少量展示**何时调用何种工具、遇到歧义如何暂停请求澄清、工具报错如何恢复及证据不足如何诚实降级**的紧凑输入—动作对。此类示例应随匹配的 skill / reference 按需加载，不塞入全局常驻上下文。

## Relations
- refines: [agent-context-engineering](/concepts/agent-context-engineering)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [ai-agent-tool-selection-architecture](/concepts/ai-agent-tool-selection-architecture), [hermes-context-engineering-design-priorities](/concepts/hermes-context-engineering-design-priorities)
- related: [agent-context-history-state-and-bounded-processing](/concepts/agent-context-history-state-and-bounded-processing), [hermes-context-layer-operating-rules](/concepts/hermes-context-layer-operating-rules), [ai-coding-assistant-context-budget-management](/concepts/ai-coding-assistant-context-budget-management), [hermes-skill-refactoring-methodology](/concepts/hermes-skill-refactoring-methodology), [agent-self-validation-loops](/concepts/agent-self-validation-loops)

