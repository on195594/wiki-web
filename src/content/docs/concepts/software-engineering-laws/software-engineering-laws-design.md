---
title: Software Engineering Laws — Design
created: 2026-08-10
updated: 2026-12-26
type: concept
tags:
  - research
  - architecture
  - decision
sources:
  - raw/articles/laws-of-software-engineering/index.md
  - raw/articles/laws-of-software-engineering/dry-principle.md
  - raw/articles/laws-of-software-engineering/kiss-principle.md
  - raw/articles/laws-of-software-engineering/law-of-demeter.md
  - raw/articles/laws-of-software-engineering/principle-of-least-astonishment.md
  - raw/articles/laws-of-software-engineering/solid-principles.md
  - raw/articles/laws-of-software-engineering/yagni.md
  - docs:https://www.artima.com/articles/orthogonality-and-the-dry-principle
  - docs:https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction
  - docs:https://kentcdodds.com/blog/aha-programming
  - docs:https://www2.ccs.neu.edu/research/demeter/demeter-method/LawOfDemeter/general-formulation.html
  - docs:https://www.computer.org/csdl/journal/ts/1996/10/e0751/13rRUNvyamE
  - docs:https://www.cs.cmu.edu/~wing/publications/LiskovWing94.pdf
  - docs:https://martinfowler.com/bliki/Yagni.html
  - https://www2.ccs.neu.edu/research/demeter/demeter-method/LawOfDemeter/object-formulation.html
  - https://www.cs.umd.edu/users/basili/publications/journals/J62.pdf
status: stable
description: 用于检索和比较软件设计中控制知识重复（DRY vs AHA）、复杂度、调用耦合（Law of
  Demeter）、里氏行为子类型（LSP）与超前实现（YAGNI）的经验法则。
volatility: low
aliases:
  - se-laws-design
  - design-engineering-laws
  - 软件工程设计法则
  - 知识重复与耦合控制法则
---

# Software Engineering Laws — Design

## Summary

本页汇总六条 Design 类软件工程法则，用于设计评审时识别知识重复、不必要复杂度、结构耦合、违背预期的行为、面向对象设计缺陷和超前实现。它们是强度与适用条件各异的经验性指导，不是脱离上下文即可强制执行的规则。完整来源入口见 [来源总索引](https://github.com/on195594/wiki/blob/main/raw/articles/laws-of-software-engineering/index.md)，跨类别决策入口见 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map)。

## 使用边界

- 法则应服务于当前需求、可维护性和变更风险，不应仅凭形式特征机械套用。
- 相似代码不必然表达同一知识，更多接口或抽象层也不必然改善设计。
- 评审结论应结合实际调用关系、用户预期、当前需求以及测试与重构能力。
- “原陈述”沿用来源汇编的英文简述。引用原作者的具体定义时，以对应原文为准。

## 法则记录

### DRY (Don't Repeat Yourself)

- **ID**：lse-dry-principle
- **原陈述**：Every piece of knowledge must have a single, unambiguous, authoritative representation.
- **核心机制**：Hunt 与 Thomas 在 2003 年访谈中解释，DRY 关注需要同步维护的知识，范围包括数据库 Schema、测试计划、构建系统和文档。同一规则应有一处权威定义，可以从它生成多份代码或文档。
- **适用与评审问题**：[综合] 规则变化时，哪些地方需要手工同步？[推论] 在 [Agent 工程](/concepts/agentic-programming-system-engineering) 中，Prompt、Skill 与校验器能否引用同一份契约，或从中生成各自所需的部分？
- **误用与限制**：独立演变的逻辑即使暂时相似，也可能不适合合并。Sandi Metz 建议，若共享实现需要不断增加参数和分支来迁就调用方，可先拆回各处再找共性。Kent C. Dodds 引用 Cher Scarlett 的 **AHA（Avoid Hasty Abstractions）** 提醒开发者避免草率抽象。
- **来源**：[dry-principle](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/dry-principle.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/dry-principle/)；[Hunt & Thomas (2003): DRY](https://www.artima.com/articles/orthogonality-and-the-dry-principle)；[Sandi Metz (2016): The Wrong Abstraction](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction)；[Kent C. Dodds (2020): AHA Programming](https://kentcdodds.com/blog/aha-programming)

### KISS (Keep It Simple, Stupid)

- **ID**：lse-kiss-principle
- **原陈述**：Designs and systems should be as simple as possible.
- **核心机制**：KISS 将满足当前需求的简单设计视为优先选择，因为更少的代码和结构通常更容易理解、调试、维护与修改，也更少产生连锁影响。它反对为尚未出现的问题引入聪明但不必要的复杂方案。
- **适用与评审问题**：[综合] 是否存在更短、更直接且同样满足需求的实现？当前抽象或扩展机制是否解决了真实问题？团队成员能否快速理解、定位并修改该设计？
- **误用与限制**：来源强调的是避免“不必要”的复杂度，而非忽略已存在的需求；来源未系统给出简单性与其他质量目标冲突时的反例。
- **来源**：[kiss-principle](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/kiss-principle.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/kiss-principle/)

### Law of Demeter

- **ID**：lse-law-of-demeter
- **原陈述**：An object should only interact with its immediate friends, not strangers.
- **核心机制**：美国东北大学 Demeter 项目将这条风格规则追溯到 Ian Holland（1987）。它限制一个方法需要了解的对象结构。按项目的**对象形式**，方法可以向自身、参数、在方法内创建的对象和自身的直接组成对象发消息。直接组成对象包括自身方法返回的对象和自身集合属性的元素。该版本还出于实用考虑允许访问全局对象。
- **适用与评审问题**：[综合] 在 `order.getCustomer().getAddress().getZipCode()` 中，若客户改为支持多个地址，调用方是否都得学会选择收货地址？能否由订单提供表达该意图的接口？[推论] 评审 [Agent 工具](/concepts/agentic-programming-system-engineering) 时，可检查工具是否依赖宿主内部结构。具体访问权限仍由授权契约决定。
- **误用与限制**：应看调用方依赖了哪些对象，不能只数句点。Demeter 项目指出，增加委托方法可能扩大类接口。Basili、Briand 与 Melo（1996，p. 752、表 3）在八个 C++ 项目中以类成员函数或操作符直接调用的函数数目度量 RFC（Response For a Class）。样本中 RFC 越大，验收测试在该类中检出缺陷的概率越高。研究没有检验遵守本法则能否降低缺陷率。
- **来源**：[law-of-demeter](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/law-of-demeter.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/law-of-demeter/) · [Demeter 项目的一般表述及接口权衡](https://www2.ccs.neu.edu/research/demeter/demeter-method/LawOfDemeter/general-formulation.html) · [对象形式](https://www2.ccs.neu.edu/research/demeter/demeter-method/LawOfDemeter/object-formulation.html) · [Basili、Briand 与 Melo（1996），A Validation of Object-Oriented Design Metrics as Quality Indicators](https://www.cs.umd.edu/users/basili/publications/journals/J62.pdf)

### Principle of Least Astonishment

- **ID**：lse-principle-of-least-astonishment
- **原陈述**：Software and interfaces should behave in a way that least surprises users and other developers.
- **核心机制**：软件、界面和 API 的名称、默认值、行为及副作用应符合用户或开发者基于平台惯例与上下文形成的心理模型。可预测性能够降低误用概率，并改善易用性、开发体验和信任。
- **适用与评审问题**：[综合] 名称、类型和上下文是否足以让使用者正确预测行为？默认值与错误处理是否符合平台惯例？接口是否存在未被名称或契约揭示的副作用？
- **误用与限制**：来源说明违背该原则未必破坏功能，但会损害信任和易用性；来源未系统说明不同用户群体预期冲突时应如何取舍。
- **来源**：[principle-of-least-astonishment](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/principle-of-least-astonishment.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/principle-of-least-astonishment/)

### SOLID Principles

- **ID**：lse-solid-principles
- **原陈述**：Five main guidelines that enhance software design, making code more maintainable and scalable.
- **核心机制**：SOLID 包含单一职责（SRP）、开放封闭（OCP）、里氏替换（LSP）、接口隔离（ISP）和依赖倒置（DIP）。其中 LSP 关注行为兼容。按 Liskov 与 Wing（1994，p. 1812），调用方依据超类型规范可证明的安全性质，在换用子类型对象后仍应成立。
  论文给出两种定义。按 §5.2 图 4 的约束规则，将子类型状态映射到超类型后，对应方法的参数类型可逆变、返回类型可协变，异常不得超出约定，前置条件不得强化，后置条件不得弱化。子类型还需保持超类型的不变量与历史约束。例如容器的元素数不超过容量是单个状态的不变量，容量在整个生命周期不变则是跨状态的历史约束。若超类型承诺后者，子类型新增的扩容操作也不能破坏它。
- **适用与评审问题**：[综合] 类是否混合了多个变化原因？扩展是否总要修改稳定代码？替换实现后，原有调用能否满足同样的契约？调用方是否被迫依赖不用的接口？高层逻辑是否直接绑定具体实现？
- **误用与限制**：[推论] 用这些问题评审 [工具或模型替换](/concepts/agentic-programming-system-engineering) 时，要分别验证输入范围、输出保证与副作用。签名一致不能证明行为兼容，额外拆分接口也有维护成本。
- **来源**：[solid-principles](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/solid-principles.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/solid-principles/)；[Liskov & Wing (1994, ACM TOPLAS) PDF](https://www.cs.cmu.edu/~wing/publications/LiskovWing94.pdf)

### YAGNI (You Aren't Gonna Need It)

- **ID**：lse-yagni
- **原陈述**：Don't add functionality until it is necessary.
- **核心机制**：YAGNI 来自极限编程（XP）的简单设计实践。Fowler 用尚未开放的功能说明，提前实现会占用当前交付时间，还可能让每次后续改动都得维护一条最终无人使用的路径。
- **适用与评审问题**：[综合] 现在加入扩展点能满足哪个已知需求？若等需求明确再做，届时需要改什么，如何验证，迁移成本是否明显更高？
- **误用与限制**：推迟功能的前提是代码仍易于修改。重构、自动化测试和持续交付能为后续变更提供保障，不能以 YAGNI 为由省掉这类工作。Fowler 也指出，有时延后改动会更贵。
- **来源**：[yagni](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/yagni.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/yagni/)；[Martin Fowler (2015): Yagni](https://martinfowler.com/bliki/Yagni.html)

## 类别内关系

- [综合] [KISS](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/kiss-principle.md) 与 [YAGNI](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/yagni.md) 共同抑制当前需求之外的设计复杂度：前者审视方案是否足够简单，后者审视功能或扩展是否现在就有必要。
- [综合] [DRY](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/dry-principle.md) 与 [SOLID](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/solid-principles.md) 都试图降低变更传播：DRY 集中同一知识的表示，SOLID 通过职责、接口、替换与依赖关系控制结构性影响；二者也在来源的 related_laws 中互相关联。
- [综合] [Law of Demeter](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/law-of-demeter.md) 与 [SOLID](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/solid-principles.md) 都通过减少不必要的结构知识和耦合来隔离变化，并由来源声明为相关法则。
- [综合] [Law of Demeter](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/law-of-demeter.md) 与 [Principle of Least Astonishment](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/principle-of-least-astonishment.md) 都关注接口使用者可见的交互：前者限制跨层导航，后者要求行为符合名称、上下文和惯例；二者由来源声明为相关法则。
- [综合] [KISS](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/kiss-principle.md) 可作为应用 [DRY](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/dry-principle.md)、[SOLID](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/solid-principles.md) 和 [Law of Demeter](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/law-of-demeter.md) 时的复杂度校验，避免为了形式合规而引入超过当前问题所需的抽象或委托。

## 使用方法

1. 从当前评审风险出发选择法则：重复知识看 DRY，方案复杂度看 KISS，跨对象导航看 Law of Demeter，接口预期看 Least Astonishment，面向对象结构看 SOLID，未来功能看 YAGNI。
2. 将对应的“适用与评审问题”用于代码、API 或架构评审，并以实际变更路径和当前需求作答。
3. 同时检查“误用与限制”；若采用一条法则会引入新的复杂度，应比较其维护收益与新增成本。
4. 将结论记录为上下文相关的设计判断，而不是无条件的合规判定；跨类别权衡参见 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map)。

## Relations

- related: [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering)

