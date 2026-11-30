---
title: Detecting Repeat Trading Mistakes
created: 2026-04-17
updated: 2026-11-29
type: query
tags:
  - investment
  - trading
  - validation
  - debugging
sources:
  - queries/post-trade-review-loop.md
  - queries/pre-trade-risk-checklist.md
  - queries/when-not-to-trade.md
  - queries/losing-position-review-method.md
  - queries/tactical-trading-execution-decision-map.md
  - concepts/investment-risk-control-framework.md
  - concepts/agent-failure-closed-loop-evaluation.md
  - concepts/agent-closed-loop-learning-from-corrections-to-rules.md
  - raw/articles/nvidia-financial-signal-discovery-multi-agent-2026-05-21.md
  - docs:https://www.pnlledger.com/expectancy-r-multiples-the-plain-english-guide/
  - https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf
status: stable
description: 回答如何从多笔交易中区分过程违背与合规亏损、识别重复错误模式并防范小样本假阳性过拟合。
aliases:
  - how-i-should-detect-repeat-mistakes-in-my-trading
  - 重复交易错误识别与防假阳性
  - 过程违背与合规亏损分离
volatility: low
---

# Detecting Repeat Trading Mistakes

## Summary
这页不是复盘单笔交易，而是往上一层看：哪些错误不是偶发，而是在反复出现。目标是把“我最近老出同一种问题”的模糊感觉，压缩成可识别的重复模式，再决定哪些该升成硬规则，哪些还只是一次性失误。
Public boundary: this is educational risk-control material, not investment advice or a record of any real account, holding or trade.
First-person wording in checklists and questions is a reusable self-check script, not a record of any author's experience.


## Question
我怎么从多笔交易里识别重复性错误，并把它们变成真正有效的规则修正？

## One-line rule
单笔交易暴露的是事件，多笔相似失误暴露的才是模式；只有模式，才值得升级成硬规则。

## Step 1: stop looking at trades as isolated stories
如果每笔交易都被当成独立故事，你会很难发现：
- 同样的问题已经出现好几次
- 只是换了标的和市场背景
- 错误外观不同，但底层机制一样

所以先换一个视角：
不要问“这笔怎么了”，先问“这类事是不是最近一直在发生”。

## Step 2: group mistakes by mechanism, not by ticker
识别重复错误时，不要按股票代码、日期、盈亏金额分组，而要按错误机制分组。

比如可以分成：
- 太早入场 / 没等确认
- 亏损后补仓
- 仓位过大
- 盈利仓过早卖飞
- 止损拖延
- 回撤期还在高频硬做
- 用核心仓的钱做进攻仓动作
- 情绪明显不稳时仍然下单
- 没有退出计划就入场

这样才能看清真正重复的，是行为，而不是表面行情。

## Step 3: define what counts as a repeat mistake
不是某个问题出现两次就一定要大改系统。

更合理的判断是：
- 同一类错误在短期内反复出现
- 它已经明显影响结果分布
- 它不是偶发失误，而是稳定在相似情境下重现

也就是说，重复性错误通常有三个特征：
- 可命名
- 可复现
- 可归因

不能稳定命名的错误，往往还不够成熟；
不能稳定复现的错误，往往还不够构成模式。

## Step 4: look for the trigger context, not just the error itself
真正要抓的，不只是“我犯了什么错”，还包括：

我通常在什么情境下犯这个错？

比如：
- 连续亏损后更容易超仓
- 市场大涨时更容易追高
- 浮盈出现后更容易过早卖飞
- 很忙很累时更容易跳过检查清单
- 看到别人赚钱时更容易手痒开仓

这一步很重要，因为规则修正真正要针对的是“触发环境”，而不只是表面动作。

## Step 5: separate process bugs from system bugs
很多重复错误其实分两类：

### Process bug
意思是：
- 系统规则本身没问题
- 但你执行不到位
- 问题主要在纪律、状态、流程漏检

例如：
- 明明有止损规则，但总拖
- 明明有仓位规则，但总在激动时放大
- 明明不该交易，但情绪上来还是硬动

### System bug
意思是：
- 规则本身就不够清晰
- 某类情境没有被系统覆盖
- 你每次到类似局面都靠临场发挥

例如：
- 对“什么时候减仓”一直没有清楚规则
- 对“回撤期要不要缩仓”没有制度
- 对“什么时候是再平衡而不是补仓”定义不清

先分清是 process bug 还是 system bug，后面的修正才会有效。

### 过程违背率、R 倍数损耗归因与防假阳性升级门禁

在概率性交易系统中，单笔或连续数笔亏损本身不等于“犯错”。结合 [P&L Ledger 对 R 倍数期望值与过程执行的区分](https://www.pnlledger.com/expectancy-r-multiples-the-plain-english-guide/) 以及知识库内 [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation) 与 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 的证据治理原则，识别重复错误时必须防止两种归因偏差：**一是把合规执行下的正常概率回撤（合规亏损）误判为规则错误；二是因单次重伤的显著痛感（Salience Bias）在小样本上过拟合出无效新规则**。

**[推论]** 在多笔交易样本（$n$ 笔）中排查重复模式时，可按以下三项准则过滤噪声：
1. **先按过程合规性（Process Compliance）分流，再核算 R 倍数损耗**：依事前规则将每笔交易标记为“过程合规”“过程违背（如越权摊平、突破 `G_max / R_cluster / R_open / D_max` 强行开仓）”或“证据不足”，不按盈亏反推合规性。过程违背率按可判定的适用交易计数，未知样本另列；再分别统计各子集的净 R 分布。亏损集中在违背子集是强化门禁的线索，不足以单独证明因果；合规子集的超预期尾部亏损或样本均值 $\widehat{E[R]}$ 恶化应触发系统/风险模型审查，而非自动确诊策略失效。
2. **重复模式与规则晋升分开**：同一错误机制跨独立机会复现即可登记候选模式，记录频次、适用机会数、触发情境与风险暴露。盈利但违规、险些越线或已被拦截的事件也应记录，不能以已实现负 R 为准入条件。复盘窗口、最小样本及晋升阈值需事先确定，不把 `2–3` 次当作统计显著性；晋升硬规则还须检验可执行性、反向案例与误伤成本（见 [trading-lessons-to-hard-rules](/queries/trading-lessons-to-hard-rules)）。
3. **单次极端事件的隔离审查**：单次严重越权或风险模型缺口即可先触发保守停手与调查，不等待重复或实际亏损；除不可破红线外，还应检查执行、流动性、跳空与数据问题。暂时防护不等于已证明新策略有效，不因单次行情形态直接给技术指标打补丁。参照 [Bailey & López de Prado (2014) 对回测过拟合与多重检验选择偏差的证明](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf) 及 [nvidia-financial-signal-discovery-multi-agent-2026-05-21](https://github.com/on195594/wiki/blob/de8c7ba23c7ad4471d1994b00164250246eca4ab/raw/articles/nvidia-financial-signal-discovery-multi-agent-2026-05-21.md)，若每次亏损后都在历史样本上微调指标参数直到“刚好避开上次亏损”，实质是在增加隐性试验次数 $N$，从而增加把样本内偶然拟合误当成可泛化优势的风险；具体样本外损失仍须独立检验，不能由试验次数或假定的均值回归性质直接推出（见 [minimal-executable-trading-system](/queries/minimal-executable-trading-system)）。

## Step 6: only promote repeat mistakes into rules when the rule is actionable
不是每个重复问题都适合写成规则。

只有当它能被压成明确动作时，才值得升级。

好的规则通常长这样：
- 连续两笔情绪化交易后，强制停手一天
- 回撤期内，进攻仓单笔仓位自动缩小一级
- 任何补仓想法都必须先写明：这是再平衡还是情绪补仓
- 没有退出计划的仓位，一律不得开仓

坏规则通常长这样：
- 要更冷静
- 不要冲动
- 尽量别贪心

后者只是愿望，不是规则。

## Step 7: do not confuse one painful trade with a repeat pattern
有时一笔特别疼的单子，会让人误以为它代表一切。

但痛感不等于频率。

所以要反过来问：
- 这问题之前真的多次出现了吗？
- 还是只是这次亏得特别让人记住？
- 我是因为模式在调整规则，还是因为情绪在找出口？

如果只是单次重伤，不等于它自动值得升成高优先级硬规则。

## Step 8: keep a short list of live repeat mistakes
最实用的做法，不是维护一份很长的问题大全，而是始终只盯当前最活跃的 2-3 个重复错误。

例如当前 live mistakes 可能是：
- 入场过早
- 回撤期仓位不收
- 盈利仓过早减仓

只盯少数几个，才更有机会真的改掉。

一次想修十个问题，通常最后一个都修不动。

## Simple repeat-mistake template
当你怀疑某问题在重复时，最少记录这几项：
- 这个错误叫什么？
- 它最近出现了几次？
- 它通常在什么情境下出现？
- 它属于 process bug 还是 system bug？
- 我准备把它压成哪一条具体规则？

## Quick pattern-promotion gate
将某类问题标记为“重复错误模式”并移交规则升级前，逐项核对以下三条门禁：
1. **跨样本复现而非单次痛感**：该错误机制是否在多笔独立交易机会（含盈利但违规或险些越线的事件）中稳定重现，而非仅因单笔大亏造成显著性偏差？
2. **触发环境可定位**：能否稳定命名该机制、明确区分执行违背（Process Bug）与规则缺失（System Bug），并指出具体的诱发情境线索？
3. **动作约束可编译**：能否在不做历史曲线过拟合修补的前提下，将该模式压缩为一条可客观判定的具体阻断动作？未同时满足三项前仅保留观察记录。

## Takeaway
单笔复盘解决的是“这次哪里错了”；
重复错误识别解决的是“我为什么总在类似地方出错”。

真正有价值的模式识别，不是为了多写总结，而是为了把反复流血的地方，尽快堵成硬规则。

## Relations
- depends_on: [post-trade-review-loop](/queries/post-trade-review-loop), [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist), [when-not-to-trade](/queries/when-not-to-trade), [losing-position-review-method](/queries/losing-position-review-method), [investment-risk-control-framework](/concepts/investment-risk-control-framework)
- related: [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map), [trading-lessons-to-hard-rules](/queries/trading-lessons-to-hard-rules), [minimal-executable-trading-system](/queries/minimal-executable-trading-system), [agent-failure-closed-loop-evaluation](/concepts/agent-failure-closed-loop-evaluation), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)

