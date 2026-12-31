---
title: Software Engineering Laws — Scale
created: 2026-08-10
updated: 2026-12-26
type: concept
tags:
  - research
  - architecture
  - decision
sources:
  - raw/articles/laws-of-software-engineering/index.md
  - raw/articles/laws-of-software-engineering/amdahls-law.md
  - raw/articles/laws-of-software-engineering/gustafsons-law.md
  - raw/articles/laws-of-software-engineering/metcalfes-law.md
  - docs:https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf
  - docs:http://www.johngustafson.net/pubs/pub13/amdahl.pdf
  - https://jeewhanchoi.github.io/uocis531f23/Gustafson.pdf
  - https://gwern.net/doc/economics/automation/metcalfes-law/2013-metcalfe-2.pdf
status: stable
description: 用于检索和比较软件系统扩展中的串行瓶颈、固定工作负载与规模化加速公式（Amdahl / Gustafson）及网络效应。
volatility: low
aliases:
  - se-laws-scale
  - scale-engineering-laws
  - 软件工程规模与加速法则
  - 串行瓶颈与规模化扩展法则
---

# Software Engineering Laws — Scale

## Summary

本页汇集 Scale 类别的三条经验法则，分别说明固定工作量下的并行上限、随资源扩大问题规模的扩展方式，以及网络参与者增长带来的潜在连接价值。它们适合用于架构评审、容量规划与平台增长讨论；分类入口见 [来源总索引](https://github.com/on195594/wiki/blob/main/raw/articles/laws-of-software-engineering/index.md)，决策入口见 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map)。

## 使用边界

计算加速比前，先问“同一任务能快多少”还是“同样时间能多做多少”。前者用单处理器运行时间作基准，后者从扩展任务的并行运行时间估算同一任务的单处理器耗时。两种串行占比的分母不同，不能直接混用。讨论网络效应时，还要另行定义价值指标。

## 法则记录

### Amdahl's Law

- **ID**：lse-amdahls-law
- **原陈述**：The speedup from parallelization is limited by the fraction of work that cannot be parallelized.
- **核心机制**：Amdahl（1967）讨论了串行开销对并行收益的限制。按 Gustafson（1988，pp. 532–533、图 2a）给出的固定工作量模型，设同一任务在**单处理器**上耗时为 $T_1$，其中串行占比为 $s_A$。若串行耗时不变，其余工作可在 $N$ 个同速处理器上均分，且忽略额外开销，则
  $$S_{\text{latency}}(N) = \frac{T_1}{T_N} = \frac{1}{s_A + (1-s_A)/N}.$$
  当 $s_A>0$ 时，$N$ 趋于无穷的加速比极限为 $1/s_A$。例如 $s_A=0.10$ 时，用 10 个处理器可达约 $5.26$ 倍，极限为 $10$ 倍。若 $s_A=0$，模型给出 $S=N$。
- **适用与评审问题**：[综合] 哪些步骤必须串行？共享数据库能并发处理请求，还是必须逐个执行？[推论] 评估 [多智能体协作](/concepts/llm-engineering-knowledge-map) 时，先测单个执行者完成固定任务的耗时，单列增员后才出现的分工、同步与合并成本。
- **误用与限制**：新增开销、负载不均或资源竞争会改变实测加速比。仅凭共享服务、人员或智能体的数量，无法确定串行占比。
- **来源**：[amdahls-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/amdahls-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/amdahls-law/) · [Amdahl（1967，2007 年重印，见编者按）](https://www3.cs.stonybrook.edu/~rezaul/Spring-2012/CSE613/reading/Amdahl-1967.pdf) · [Gustafson（1988，pp. 532–533）](https://jeewhanchoi.github.io/uocis531f23/Gustafson.pdf)

### Gustafson's Law

- **ID**：lse-gustafsons-law
- **原陈述**：It is possible to achieve significant speedup in parallel processing by increasing the problem size.
- **核心机制**：固定时间预算，随资源增加扩大任务。设扩展任务在 $N$ 个处理器上运行时，串行与并行阶段各占总耗时的 $s_G$ 和 $p_G=1-s_G$。若单处理器完成同一任务的串行耗时不变，并行部分耗时是原来的 $N$ 倍，则
  $$S_{\text{scaled}}(N) = \frac{T_1(\text{scaled})}{T_N(\text{scaled})} = s_G + Np_G.$$
  例如扩展任务在 10 个处理器上耗时 10 分钟，其中串行 1 分钟。按模型，单处理器完成它需要 $1+10\times9=91$ 分钟，加速比为 $9.1$ 倍。这里的 $s_G=0.10$ 对应同一任务的 $s_A=1/91$。
- **适用与评审问题**：[综合] 增加资源后，哪些工作可以继续拆分？同一时间内能处理多少数据或达到多高分辨率？新增的通信、同步与 I/O 是否会挤占有效计算时间？
- **误用与限制**：近线性扩展依赖并行工作能随资源增加、串行耗时大致稳定。[推论] 还要区分计算量和问题尺寸。若计算量正比于 $n^3$，同样时间能完成两倍计算量，也只能把尺寸 $n$ 增至原来的 $\sqrt[3]{2}$ 倍。
- **来源**：[gustafsons-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/gustafsons-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/gustafsons-law/) · [Gustafson（1988，p. 533，图 2b 及正文，公式归功于 E. Barsis 的建议）](https://jeewhanchoi.github.io/uocis531f23/Gustafson.pdf)

### Metcalfe's Law

- **ID**：lse-metcalfes-law
- **原陈述**：The value of a network is proportional to the square of the number of users.
- **核心机制**：Metcalfe（2013，p. 28）按每个节点能连接其余 $n-1$ 个节点计数，得到 $n(n-1)$ 条潜在有向连接，以此解释平方近似。[推论] 若按无向配对计，则有 $n(n-1)/2$ 对。从 $n$ 人中离开一人，减少的是涉及该人的 $n-1$ 对，其余用户之间的潜在配对不变。
- **适用与评审问题**：[综合] 产品价值是否确实来自用户之间的连接与互动？新增用户能否为既有用户创造可用的连接机会？评估增长或流失时，是否区分了用户数、潜在连接数与实际产生的增量价值？
- **误用与限制**：从潜在连接数推到总价值，还要假设连接的价值可累加且平均贡献大致稳定。实际互动可能稀疏，新增连接的边际价值也可能递减。
- **来源**：[metcalfes-law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/metcalfes-law.md) · [汇编条目](https://lawsofsoftwareengineering.com/laws/metcalfes-law/) · [Metcalfe（2013），Metcalfe’s Law after 40 Years of Ethernet，pp. 28–29](https://gwern.net/doc/economics/automation/metcalfes-law/2013-metcalfe-2.pdf)

## 类别内关系

- [综合] [Amdahl's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/amdahls-law.md) 提醒评审者识别不会随资源增长而缩短的瓶颈。[Gustafson's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/gustafsons-law.md) 则说明，当问题能够拆分和扩大时，新增资源仍可承担有效工作。
- [综合] [Metcalfe's Law](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/laws-of-software-engineering/metcalfes-law.md) 讨论连接带来的潜在价值，与并行计算的耗时模型分属不同问题。

## 使用方法

1. 先明确扩展对象是固定工作量、可增长的工作量，还是由用户连接形成的网络。
2. 对固定工作量检查串行路径与共享瓶颈；对可增长工作量检查新增资源能否承载更多有效任务；对网络检查潜在连接是否会转化为实际互动价值。
3. 将结论作为评审问题和趋势判断，不把模型直接转换为强制规则或未经验证的容量承诺。
4. 需要跨类别选择法则时，转到 [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map)。

## Relations

- related: [software-engineering-laws-decision-map](/queries/software-engineering-laws-decision-map), [llm-engineering-knowledge-map](/concepts/llm-engineering-knowledge-map)

