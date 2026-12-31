---
title: Software Engineering Laws — Quality
created: 2026-08-10
updated: 2026-12-26
type: concept
tags:
  - research
  - architecture
  - decision
sources:
  - raw/articles/laws-of-software-engineering/index.md
  - raw/articles/laws-of-software-engineering/boy-scout-rule.md
  - raw/articles/laws-of-software-engineering/broken-windows-theory.md
  - raw/articles/laws-of-software-engineering/kernighans-law.md
  - raw/articles/laws-of-software-engineering/lehmans-laws.md
  - raw/articles/laws-of-software-engineering/linuss-law.md
  - raw/articles/laws-of-software-engineering/murphys-law.md
  - raw/articles/laws-of-software-engineering/pesticide-paradox.md
  - raw/articles/laws-of-software-engineering/postels-law.md
  - raw/articles/laws-of-software-engineering/sturgeons-law.md
  - raw/articles/laws-of-software-engineering/technical-debt.md
  - raw/articles/laws-of-software-engineering/testing-pyramid.md
  - docs:https://www.rfc-editor.org/info/rfc9413/
  - https://datatracker.ietf.org/doc/html/rfc793
  - https://www.rfc-editor.org/rfc/rfc9413.html
  - https://c2.com/doc/oopsla92.html
  - https://martinfowler.com/bliki/TestPyramid.html
  - https://labs.cs.upt.ro/~oose/uploads/SQA/lehmann.pdf
status: stable
description: 汇总软件质量、演化、测试、协议主动维护（Postel's Law 与 RFC 9413 边界）及技术债相关经验法则，供设计和评审时快速检索。
volatility: low
aliases:
  - se-laws-quality
  - quality-engineering-laws
  - 软件工程质量与演化法则
  - 破窗效应与技术债维护法则
---

# Software Engineering Laws — Quality

## Summary

本页整理 Quality 类别的 11 条软件工程经验法则，覆盖增量改善、代码退化、可调试性、软件演化、协作审查、防御性设计、测试更新、互操作性、价值筛选与技术债管理。它们是启发评审的问题框架，不是具有统一证据强度的科学定律；原始条目索引见 [来源总索引](https://github.com/on195594/wiki/blob/main/raw/articles/laws-of-software-engineering/index.md)，跨类别决策入口见 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map)。

章节路由：`使用边界` · `法则记录` · `类别内关系` · `使用方法` · `Relations`

## 使用边界

- 这些法则主要是经验性启发，不应脱离系统风险、团队能力和业务约束机械执行。
- “原陈述”沿用来源汇编的措辞。其中的 “twice”“all”“anything”“90%” 等不能直接当作固定系数或绝对保证。
- 质量改善应与当前变更范围相称；来源支持持续的小步改进，不支持借题进行无限清理或大规模重写。
- 测试、容错和协作审查各自只能降低部分风险，不能替代明确的协议、安全边界、错误处理或维护责任。

## 法则记录

### The Boy Scout Rule

- **ID**：lse-boy-scout-rule
- **原陈述**：Leave the code better than you found it.
- **核心机制**：在功能开发或缺陷修复所触及的局部持续进行小幅清理，例如改善命名、简化逻辑、消除重复或补充关键测试；这些低成本改进会逐步提高可读性、可扩展性和共同所有权，并减少技术债积累。
- **适用与评审问题**：[综合] 当前变更附近是否存在一个范围明确、可随本次工作安全完成的小型质量改进？
- **误用与限制**：来源明确指出该规则不要求一次实现完美，也不主张大爆炸式重写或无止境的琐碎清理。
- **来源**：[boy-scout-rule](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/boy-scout-rule.md)；[canonical](https://lawsofsoftwareengineering.com/laws/boy-scout-rule/)

### Broken Windows Theory

- **ID**：lse-broken-windows-theory
- **原陈述**：Don't leave broken windows (bad designs, wrong decisions, or poor code) unrepaired.
- **核心机制**：可见但长期未处理的缺陷、失败测试、过时代码或文档会传递“质量并不重要”的信号，促使更多绕过流程和草率修改，形成代码健康度下降的循环；及时修复小问题有助于维持质量规范。
- **适用与评审问题**：[综合] 当前可见的小缺陷是否正在降低团队对测试、设计或维护标准的预期，并可能诱发进一步退化？
- **误用与限制**：来源未系统给出反例；该条目描述的是质量问题可能滚雪球的机制，不应被写成每个小问题都会必然导致系统性衰退的保证。
- **相关概念**：[Entropy and Entropy Increase](/concepts/entropy-and-entropy-increase) 区分物理熵、信息熵与 “software entropy” 工程类比。
- **来源**：[broken-windows-theory](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/broken-windows-theory.md)；[canonical](https://lawsofsoftwareengineering.com/laws/broken-windows-theory/)

### Kernighan's Law

- **ID**：lse-kernighans-law
- **原陈述**：Debugging is twice as hard as writing the code in the first place.
- **核心机制**：编写代码时拥有的上下文和心智模型会消退，而调试还需同时理解代码行为及其失败原因；接近理解能力极限的聪明或复杂实现，会给后续定位问题设置更高障碍。
- **适用与评审问题**：[综合] 实现是否足够清晰，使缺少原始上下文的维护者仍能理解执行路径、定位失败并安全修改？
- **误用与限制**：“twice”是强调调试负担的经验性表达，来源未将其定义为可普遍测量的固定倍数；可维护性与优化之间仍需结合实际约束判断。
- **来源**：[kernighans-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/kernighans-law.md)；[canonical](https://lawsofsoftwareengineering.com/laws/kernighans-law/)

### Lehman's Laws of Software Evolution

- **ID**：lse-lehmans-laws
- **核心机制**：Lehman 把八条演化规律的范围限定在解决现实问题的 E 型系统。环境变化会使软件原有假设逐渐失效，降低用户满意度。若不断叠加变更又不整理依赖，系统复杂度也会增加。一次发布包含的变化越多，参与者就越难掌握相关信息。
- **适用与评审问题**：[综合] 业务与环境的哪些变化已经使旧假设失效？本轮变更增加了哪些依赖？团队有多少时间理解改动、整理设计并验证行为？
- **误用与限制**：Lehman 在 §3 说明，这些观察和模型用于探索软件演化机制。仅凭它们无法计算某次发布的容量，也无法推断单个模块每次修改都会更复杂。
- **来源**：[lehmans-laws](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/lehmans-laws.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/lehmans-laws/) · [Lehman，Laws of Software Evolution Revisited，§§1、2.1–2.2、2.5、2.7、3](https://labs.cs.upt.ro/~oose/uploads/SQA/lehmann.pdf)

### Linus's Law

- **ID**：lse-linuss-law
- **原陈述**：Given enough eyeballs, all bugs are shallow.
- **核心机制**：让更多具有不同经验的人使用、审查和复现软件，会提高某个人识别缺陷、找到复现条件或提出修复的机会；内部代码评审和结对编程也可利用这一机制。
- **适用与评审问题**：[综合] 关键代码是否真正获得了足够且有效的关注，并有渠道把发现、复现信息和修复转化为受控变更？
- **误用与限制**：来源明确说明该法则并非绝对成立；开放源码本身不会自动修复缺陷，还需要活跃审查、协调和质量控制。Heartbleed 被用来说明“可见”不等于“有人在看”。
- **来源**：[linuss-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/linuss-law.md)；[canonical](https://lawsofsoftwareengineering.com/laws/linuss-law/)

### Murphy's Law / Sod's Law

- **ID**：lse-murphys-law
- **原陈述**：Anything that can go wrong will go wrong.
- **核心机制**：在大规模或长期运行中，空值、竞态、网络中断、异常输入等可发生的失败最终可能暴露；因此应在边界处验证输入、处理异常、优雅失败，并准备监控、回滚、备份和应急方案。
- **适用与评审问题**：[综合] 已识别的可行失败路径是否具有相称的校验、错误处理、测试和恢复措施？
- **误用与限制**：该陈述是用于促使防御性设计的经验性提醒，来源未提供“所有可能失败必然发生”的系统证据，也未要求不计成本地覆盖一切想象场景。
- **来源**：[murphys-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/murphys-law.md)；[canonical](https://lawsofsoftwareengineering.com/laws/murphys-law/)

### Pesticide Paradox

- **ID**：lse-pesticide-paradox
- **原陈述**：Repeatedly running the same tests becomes less effective over time.
- **核心机制**：固定测试集会持续覆盖已知行为和回归，但在已暴露缺陷被修复后，对新功能、新输入组合和新边界问题的发现能力会下降；测试集需根据版本变化及生产遗漏持续补充，并结合探索性测试。
- **适用与评审问题**：[综合] 测试是否随着功能、缺陷模式和生产反馈更新，而非只重复执行已经稳定通过的既有用例？
- **误用与限制**：来源明确说明该悖论不意味着回归测试无用；旧测试仍用于捕获回归，只是不能独自承担发现新缺陷的任务。
- **来源**：[pesticide-paradox](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/pesticide-paradox.md)；[canonical](https://lawsofsoftwareengineering.com/laws/pesticide-paradox/)

### Postel's Law

- **ID**：lse-postels-law
- **原陈述**：Be conservative in what you do, be liberal in what you accept from others.
- **核心机制**：历史上的 TCP 规范 RFC 793 §2.10 用上面的表述说明健壮性原则。发送方应遵守协议。接收方先查协议对合法变体、未知扩展和错误的规定。若协议规定忽略某类未知字段，照此处理可让不同实现保持一致。自行猜测发送方意图则可能造成分歧。
- **适用与评审问题**：[综合] 规范是否给出了统一处理规则？若必须兼容旧实现，谁能修复问题，如何发现仍依赖这种兼容的客户端，何时可以撤掉临时措施？[推论] 对 [LLM 工具调用](/concepts/llm-engineering-knowledge-map) 中越权或语义不明的参数，拒绝执行并在安全范围内反馈原因。
- **误用与限制**：IAB 的信息性文档 RFC 9413 §4.1 用 TLS 说明协议退化。部分服务端收到末尾是空扩展的 `ClientHello` 就断开连接，客户端只好把非空扩展排在最后。长期迁就这类缺陷会让其他实现也被迫沿用变通做法。
  RFC 9413 §§2.2–3、5–5.1 的主动维护建议适用于实现能及时更新的互联网协议。应协调修订规范与实现。对规范未定义的情形，显式失败可帮助发现错误，但严格检查需要规范支持，反馈也要考虑安全。无状态端点若对每个未经认证的报文都返回错误响应，可能引发拒绝服务，此时可能需要静默丢弃。
- **来源**：[postels-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/postels-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/postels-law/) · [RFC 793 §2.10（1981）](https://datatracker.ietf.org/doc/html/rfc793) · [IAB RFC 9413（2023），Maintaining Robust Protocols](https://www.rfc-editor.org/rfc/rfc9413.html)

### Sturgeon's Law

- **ID**：lse-sturgeons-law
- **原陈述**：90% of everything is crap.
- **核心机制**：大量代码、功能、实验或技术投入可能只产生有限价值，少数部分才形成主要影响；承认噪声的存在，有助于持续筛选、精炼并聚焦高价值工作，避免把所有产出视为等价。
- **适用与评审问题**：[综合] 当前功能、代码路径或项目组合中，哪些部分有实际价值证据，哪些部分只在增加复杂度和维护成本？
- **误用与限制**：“90%”是来源中的概括性表达，不是用于项目验收或人员评价的固定比例；来源未提供可跨场景直接套用的量化方法。
- **来源**：[sturgeons-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/sturgeons-law.md)；[canonical](https://lawsofsoftwareengineering.com/laws/sturgeons-law/)

### Technical Debt

- **ID**：lse-technical-debt
- **核心机制**：Ward Cunningham（1992）用 WyCash 的开发经历解释债务比喻。先交付能工作的初版可以提早获得反馈，随后要按新认识整理或重写。若初版长期未整理，后续修改为迁就旧实现而多花的时间就是“利息”。
- **适用与评审问题**：[综合] 哪个具体实现让哪些改动反复增加成本？早交付带来了什么收益？现在重构、补测或消除绕行要花多少成本，何时值得做？
- **误用与限制**：[综合] 仅凭进度慢无法认定有技术债。先区分外部排期、问题本身的难度与已有实现引起的额外工作，再安排偿还。
- **来源**：[technical-debt](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/technical-debt.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/technical-debt/) · [Cunningham（1992），The WyCash Portfolio Management System，文末关于 consolidation 的两段](https://c2.com/doc/oopsla92.html)

### Testing Pyramid

- **ID**：lse-testing-pyramid
- **原陈述**：A project should have many fast unit tests, fewer integration tests, and only a small number of UI tests.
- **核心机制**：当跨层测试运行慢、维护贵或容易出现不稳定结果时，用快速单元测试覆盖局部规则，用集成测试验证模块协作，再用端到端测试覆盖需要真实联动的关键路径。
- **适用与评审问题**：[综合] 哪一层能以较低成本稳定复现目标缺陷？如果只测这个层级，会漏掉哪些接口、配置或真实用户路径上的问题？
- **误用与限制**：UI 描述测试对象，端到端描述覆盖范围。界面组件也可以单独测试。若高层测试足够快、可靠且修改成本低，无需为凑金字塔比例而在低层重复相同检查。
- **来源**：[testing-pyramid](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/testing-pyramid.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/testing-pyramid/) · [Fowler，Test Pyramid，注 2 及区分 UI 和端到端的段落](https://martinfowler.com/bliki/TestPyramid.html)

## 类别内关系

- [综合] 小步清理（[The Boy Scout Rule](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/boy-scout-rule.md)）能够偿还局部[技术债](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/technical-debt.md)，并减少可见缺陷（[Broken Windows Theory](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/broken-windows-theory.md)）持续传递质量松懈信号的机会。
- [综合] 长期演化中若只叠加变化，复杂度和修改成本可能增加（[Lehman's Laws](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/lehmans-laws.md)）。重构、补测与小步设计改善（[The Boy Scout Rule](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/boy-scout-rule.md)）可以控制复杂度、偿还[技术债](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/technical-debt.md)。
- [综合] 清晰实现（[Kernighan's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/kernighans-law.md)）降低调试负担，而有效同行审查（[Linus's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/linuss-law.md)）增加发现和解释缺陷的机会；二者共同改善缺陷处理能力，但都不构成无缺陷保证。
- [综合] 防御性设计（[Murphy's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/murphys-law.md)）处理可预见失败，[测试金字塔](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/testing-pyramid.md)控制验证成本，[农药悖论](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/pesticide-paradox.md)要求测试随缺陷模式持续更新。
- [综合] [Postel's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/postels-law.md) 的兼容策略需结合 [Murphy's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/murphys-law.md) 检查失败路径，按协议安全处理异常，避免推测发送方意图而执行危险操作。
- [综合] 价值筛选（[Sturgeon's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/sturgeons-law.md)）可用于识别不值得继续维护的低价值功能或路径，从源头减少长期演化复杂度（[Lehman's Laws](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/lehmans-laws.md)）与[技术债](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/technical-debt.md)，但“90%”不能被当作删除配额。

## 使用方法

1. 先按问题类型选择法则：局部维护看 Boy Scout Rule、Broken Windows 与 Technical Debt；可理解性和协作审查看 Kernighan's Law 与 Linus's Law；测试策略看 Testing Pyramid 与 Pesticide Paradox。
2. 将“适用与评审问题”作为讨论入口，结合当前系统的风险、证据和约束回答，不直接把原陈述转写成强制门禁。
3. 对含绝对措辞或数字的条目，优先使用其“核心机制”和“误用与限制”，避免把修辞性表达当作量化结论。
4. 涉及跨类别权衡时，转到 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map) 查找相关决策入口和来源链。

## Relations

- related: [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map), [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map), [entropy-and-entropy-increase](/concepts/entropy-and-entropy-increase)

