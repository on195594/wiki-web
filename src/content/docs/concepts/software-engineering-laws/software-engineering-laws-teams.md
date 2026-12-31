---
title: Software Engineering Laws — Teams
created: 2026-08-10
updated: 2026-12-31
type: concept
tags:
  - research
  - architecture
  - decision
sources:
  - raw/articles/laws-of-software-engineering/index.md
  - raw/articles/laws-of-software-engineering/brooks-law.md
  - raw/articles/laws-of-software-engineering/bus-factor.md
  - raw/articles/laws-of-software-engineering/conways-law.md
  - raw/articles/laws-of-software-engineering/dilbert-principle.md
  - raw/articles/laws-of-software-engineering/dunbars-number.md
  - raw/articles/laws-of-software-engineering/peter-principle.md
  - raw/articles/laws-of-software-engineering/prices-law.md
  - raw/articles/laws-of-software-engineering/putts-law.md
  - raw/articles/laws-of-software-engineering/ringelmann-effect.md
  - docs:https://www.pearson.com/en-us/subject-catalog/p/Brooks-Mythical-Man-Month-The-Essays-on-Software-Engineering-Anniversary-Edition-2nd-Edition/P200000000149?view=educator
  - https://www.cs.virginia.edu/~evans/greatworks/mythical.pdf
  - https://www.melconway.com/Home/Committees_Paper.html
  - https://www.cambridge.org/core/journals/behavioral-and-brain-sciences/article/abs/coevolution-of-neocortical-size-group-size-and-language-in-humans/4290FF4D7362511136B9A15A96E74FEF
  - https://pmc.ncbi.nlm.nih.gov/articles/PMC8103230/
  - https://www.sciencedirect.com/science/article/abs/pii/0306457388900490
status: stable
description: 用于检索和评审团队规模、两两沟通通道二次方增长（Brooks's Law）、知识分布、组织结构、晋升机制与协作成本相关的软件工程经验法则。
volatility: low
aliases:
  - se-laws-teams
  - team-engineering-laws
  - 软件工程团队与组织法则
  - 沟通开销与康威定律地图
---

# Software Engineering Laws — Teams

## Summary

本页汇总 9 条与团队有关的软件工程经验法则，覆盖延期项目增员、关键知识集中、组织沟通结构、管理岗位匹配、群体规模及个人贡献变化等问题。这些条目主要是启发式模型，适合用于提出评审问题，不应被当作普遍成立的强制规则。

## 使用边界

- “原陈述”沿用来源汇编的英文简述。文献中的观测对象和适用前提见各条目的说明。
- 数字模型用于识别风险和形成假设，不能直接代替对交付质量、职责差异、系统复杂度及团队环境的实际调查。
- 讽刺性组织原则用于暴露潜在机制，不足以单独判断个人能力或决定任免。
- 本页综合来源中的机制、经典公式及关联；针对 LLM 与多智能体协作的跨领域映射均显式标注为 `[推论]`，不作为原始经验法则的自带推论。

## 法则记录

### Brooks's Law

- **ID**：lse-brooks-law
- **原陈述**：Adding manpower to a late software project makes it later.
- **核心机制**：Brooks 在《人月神话》第 2 章区分了可独立拆分、有顺序约束、拆分后还需协调的任务。若关键路径必须串行，增加人手无法缩短这段耗时。若可以拆分，新人的培训与协调成本仍可能抵消分工收益。
  在**每两人都需单独协调**的假设下，$n$ 人的无向沟通通道数为
  $$C(n) = \frac{n(n-1)}{2}.$$
  例如从 5 人增加到 10 人，潜在配对由 10 对增加到 45 对。实际耗时还取决于哪些人需要沟通、沟通频率和每次成本。
- **适用与评审问题**：[综合] 剩余工作中，哪些能由新人独立接手？培训和集成要占用哪些关键成员的时间？新增贡献能否在截止前抵消这些成本？
- **误用与限制**：[推论] 评估 [多智能体编排](/concepts/llm-engineering-knowledge-map) 时，若 $n$ 个成员中有一位协调者，其他成员只与协调者通信，就只有 $n-1$ 对直接联系。仍需测量消息量、协调者排队和结果合并耗时，不能从通道数直接推算工期。
- **来源**：[brooks-law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/brooks-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/brooks-law/) · [Brooks，The Mythical Man-Month，第 2 章，pp. 16–19](https://www.cs.virginia.edu/~evans/greatworks/mythical.pdf)

### Bus Factor

- **ID**：lse-bus-factor
- **原陈述**：The minimum number of team members whose loss would put the project in serious trouble.
- **核心机制**：Bus Factor 衡量关键知识是否集中在人类单点故障上。数值较低意味着少数成员一旦离开，系统维护、部署或关键工作就可能停滞；文档、代码评审、结对、指导和职责轮换有助于分散知识。
- **适用与评审问题**：[综合] 哪些系统、算法或运维流程只有一两个人能够处理？若相关成员突然不可用，其他人能否凭现有文档、评审记录和实践经验接手？
- **误用与限制**：它衡量的是知识分布与连续性风险，不等同于个人绩效排名；来源未给出适用于所有团队的统一目标数值。
- **来源**：[bus-factor](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/bus-factor.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/bus-factor/)

### Conway's Law

- **ID**：lse-conways-law
- **原陈述**：Organizations design systems that mirror their own communication structure.
- **核心机制**：Conway 在《How Do Committees Invent?》中指出，设计团队的分工和沟通路径会限制它能有效探索的方案。若两个子系统需要共同设计接口，负责双方的团队却无法直接协调，该方案就更难推进。
- **适用与评审问题**：[综合] 期望的系统边界需要哪些团队共同决策？谁能协调接口变更？实际沟通路径上是否存在反复交接或无人负责的环节？
- **误用与限制**：[综合] 可以据此检查分工与目标架构是否相容，不能仅凭组织图预测实现，或保证通过重组得到指定架构。
- **来源**：[conways-law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/conways-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/conways-law/) · [Conway（1968），How Do Committees Invent?，关于组建设计团队的段落](https://www.melconway.com/Home/Committees_Paper.html)

### Dilbert Principle

- **ID**：lse-dilbert-principle
- **原陈述**：Companies tend to promote incompetent employees to management to limit the damage they can do.
- **核心机制**：该原则以讽刺方式批评用晋升代替绩效处理的组织行为：把不适合当前岗位的人转入管理层，可能同时失去执行能力并引入缺乏技术可信度或领导能力的管理者。技术能力和人员领导能力是不同技能。
- **适用与评审问题**：[综合] 此次管理晋升是在确认领导能力，还是在回避当前岗位的绩效问题？候选人的技术背景、人员领导能力和意愿是否分别得到评估？
- **误用与限制**：来源明确指出其表达具有夸张和讽刺性质，不能据此推断管理者普遍无能，也不能把晋升当作个人能力不足的证据。
- **来源**：[dilbert-principle](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/dilbert-principle.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/dilbert-principle/)

### Dunbar's Number

- **ID**：lse-dunbars-number
- **估计对象**：Dunbar（1993，§3.1，式 1）用 36 个非人灵长类动物属的数据拟合新皮层相对大小与平均群体规模的关系，外推人类平均群体规模为 147.8 人，报告的 95% 置信区间为 100.2–231.1 人。这是“约 150 人”的由来。
- **适用与评审问题**：[综合] 成员还能迅速找到负责某项变更的人吗？跨组交接是否频繁卡住？可按实际协作关系调整分组、职责说明和沟通渠道。
- **误用与限制**：Dunbar 明确说明外推超出了样本范围。Lindenfors 等（2021，表 1）换用不同数据和方法后，均值估计差异大，区间也很宽。这些结果不足以给每个人能维持的关系数设上限，更不能据此规定软件团队在何时拆组。
- **来源**：[dunbars-number](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/dunbars-number.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/dunbars-number/) · [Dunbar（1993），期刊摘要（原引 §3.1 Group Size in Modern Humans，DOI: 10.1017/S0140525X00032325）](https://www.cambridge.org/core/journals/behavioral-and-brain-sciences/article/abs/coevolution-of-neocortical-size-group-size-and-language-in-humans/4290FF4D7362511136B9A15A96E74FEF) · [Lindenfors 等（2021），‘Dunbar's number’ deconstructed，结果与表 1](https://pmc.ncbi.nlm.nih.gov/articles/PMC8103230/)

### Peter Principle

- **ID**：lse-peter-principle
- **原陈述**：In a hierarchy, every employee tends to rise to their level of incompetence.
- **核心机制**：若晋升只奖励当前岗位的成功，员工可能不断被提升，直至进入能力不匹配的角色。工程能力不会自动转化为管理能力；双轨职业路径、任前验证和新经理培训可降低这种错配。
- **适用与评审问题**：[综合] 晋升标准是在评价目标岗位所需能力，还是只依据候选人在当前岗位的成绩？是否存在技术晋升路径、试任机会和必要培训？
- **误用与限制**：该原则描述晋升制度可能产生的倾向，不表示每位员工都会变得不胜任，也不应被用于给个人贴固定能力标签。
- **来源**：[peter-principle](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/peter-principle.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/peter-principle/)

### Price's Law

- **ID**：lse-prices-law
- **研究假说**：Price 的平方根假说讨论文献产量。若某领域有 $N$ 位发文作者，假说预计其中最高产的约 $\sqrt{N}$ 人贡献一半文献。Nicholls（1988）用实测和模拟的作者产量分布检验，结果未支持这个假说。
- **适用与评审问题**：[综合] 可据此追问关键交付是否过度集中。哪些工作只有少数人能完成？如果他们离开或过载，谁能接手？
- **误用与限制**：不能按团队人数推算个人贡献或划定核心人员。只数提交次数还可能漏掉评审、可靠性、安全、支持和文档工作。
- **来源**：[prices-law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/prices-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/prices-law/) · [Nicholls（1988），Price's square root law，期刊摘要](https://www.sciencedirect.com/science/article/abs/pii/0306457388900490)

### Putt's Law

- **ID**：lse-putts-law
- **原陈述**：Those who understand technology don't manage it, and those who manage it don't understand it.
- **核心机制**：管理职责与深度技术理解常由不同人员承担，角色分离可能造成期限预期脱离技术复杂度，也可能使工程人员忽视业务语境。来源建议通过管理者掌握技术基础或由兼具技术理解的领导者连接两侧。
- **适用与评审问题**：[综合] 决策者是否理解实现复杂度、质量与测试成本？技术人员是否理解业务目标和约束？团队是否有能够在管理与技术语境之间进行双向解释的角色？
- **误用与限制**：来源明确说明这一描述并非普遍成立；它用于提示理解鸿沟，不足以证明管理者必然不懂技术或技术专家必然不适合管理。
- **来源**：[putts-law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/putts-law.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/putts-law/)

### The Ringelmann Effect

- **ID**：lse-ringelmann-effect
- **原陈述**：Individual productivity decreases as group size increases.
- **核心机制**：群体扩大后，沟通、会议、对齐和集成成本增加，个人贡献也可能因责任感或可见性下降而减少，因此人均产出可能降低。明确职责和采用小而聚焦的团队可缓解这一效应。
- **适用与评审问题**：[综合] 增员带来的产出是否超过新增协调成本？成员是否拥有清晰、可见的责任边界？能否用更小且聚焦的协作单元完成工作？
- **误用与限制**：该效应描述团队扩大时的常见倾向，不表示每次扩组都会降低总产出；来源未给出适用于所有软件团队的固定最佳规模。
- **来源**：[ringelmann-effect](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/ringelmann-effect.md)；[canonical URL](https://lawsofsoftwareengineering.com/laws/ringelmann-effect/)

## 类别内关系

- [综合] 延期项目增员（[Brooks's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/brooks-law.md)）与团队扩张（[The Ringelmann Effect](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/ringelmann-effect.md)）都可能增加沟通和协调成本，使产出无法按人数线性增长。
- [综合] [Dunbar's Number](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/dunbars-number.md) 提醒团队调查关系维护成本，[Ringelmann Effect](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/ringelmann-effect.md) 关注群体扩大后的人均投入与协调损耗，[Conway's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/conways-law.md) 则说明沟通结构如何影响系统边界。
- [综合] [Bus Factor](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/bus-factor.md) 与 [Price's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/prices-law.md) 都提示关键贡献或知识可能集中于少数成员；前者聚焦人员流失造成的连续性风险，后者聚焦贡献分布及关键成员流失或过载的影响。
- [综合] [Peter Principle](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/peter-principle.md)、[Dilbert Principle](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/dilbert-principle.md) 与 [Putt's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/putts-law.md) 从不同机制描述技术组织中的岗位错配：按旧岗位成绩晋升、用晋升回避绩效处理，以及管理权与技术理解之间的分离。
- [综合] [Brooks's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/brooks-law.md)、[Bus Factor](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/bus-factor.md)、[Conway's Law](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/conways-law.md)、[Dunbar's Number](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/dunbars-number.md) 与 [Ringelmann Effect](https://github.com/on195594/wiki/blob/46cb8a9e3ba0915868e99f5ef799f7b53b12755a/raw/articles/laws-of-software-engineering/ringelmann-effect.md) 的来源均声明了类别内关联，可共同用于检查增员、知识分布、沟通边界和团队规模之间的相互影响。

## 使用方法

1. 先从 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map) 定位当前决策涉及的是规模、知识、组织边界还是岗位机制。
2. 选择对应记录，把“适用与评审问题”用于访谈、方案评审或复盘，并收集团队自身证据。
3. 将法则视为风险线索：若观察与法则一致，再制定小范围、可验证的调整；若不一致，则保留实际证据，不强行套用。
4. 需要核对原始摘录和来源范围时，进入 [来源总索引](https://github.com/on195594/wiki/blob/main/raw/articles/laws-of-software-engineering/index.md) 或各记录的 canonical URL。

## Relations

- related: [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map), [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map)

