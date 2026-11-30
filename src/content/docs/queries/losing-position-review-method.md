---
title: Reviewing a Losing Position
created: 2026-04-17
updated: 2026-11-29
type: query
tags:
  - investment
  - trading
  - validation
  - risk-control
sources:
  - queries/pre-trade-risk-checklist.md
  - queries/when-not-to-trade.md
  - queries/combining-two-investment-frameworks.md
  - queries/tactical-trading-execution-decision-map.md
  - concepts/investment-risk-control-framework.md
  - concepts/leontraveller-trading-and-investment-system.md
  - https://econpapers.repec.org/RePEc:bla:jfinan:v:40:y:1985:i:3:p:777-90
  - https://faculty.haas.berkeley.edu/odean/papers%20current%20versions/areinvestorsreluctant.pdf
  - docs:https://www.pnlledger.com/expectancy-r-multiples-the-plain-english-guide/
  - https://web.mit.edu/curhan/www/docs/Articles/15341_Readings/Behavioral_Decision_Theory/Kahneman_Tversky_1979_Prospect_theory.pdf
  - https://business.columbia.edu/sites/default/files-efs/pubfiles/1154/thaler_and_johnson.pdf
status: stable
description: 回答亏损仓位出现后如何结合 Shefrin & Statman (1985) 与 Odean (1998)
  处置效应一手实证、前景理论损失区风险寻求及回本效应区分正常波动与结构失效。
aliases:
  - how-i-should-review-a-losing-position
  - 亏损仓位复盘与处置效应鉴别
  - 正常波动与结构失效区分方法
volatility: low
---

# Reviewing a Losing Position

## Summary
这页不是讲“亏了怎么办最安慰自己”，而是讲亏损仓位出现后，怎么把问题拆清：这是正常波动、系统内小亏、结构失效后的该认错，还是被我包装成“长期主义”或“再平衡”的情绪补仓。目标是尽快把亏损仓位从情绪对象，重新变回一个需要判断和处理的头寸。
Public boundary: this is educational risk-control material, not investment advice or a record of any real account, holding or trade.
First-person wording in checklists and questions is a reusable self-check script, not a record of any author's experience.


## Question
当一个持仓开始亏损后，我应该怎么复盘和判断，才不会把小错拖成大错？

## One-line rule
先判断这笔仓位到底属于哪一层，再判断它是在正常回撤里，还是已经失效；不要先急着找理由继续抱着。

## Step 1: classify the position before doing anything else
先确认这笔仓位本来属于：
- 核心仓
- 进攻仓

这一步必须先做，因为两类仓位的亏损处理逻辑完全不同：
- 核心仓先问配置与再平衡
- 进攻仓先问趋势、结构与止损

如果你连它原本属于哪层都说不清，说明问题已经开始混层了。

## Step 2: review the original reason for entry
然后回到最开始：
- 我当时为什么买
- 当时对应的规则是什么
- 原来的退出条件是什么
- 现在是没到退出条件，还是我根本没定义

这一步很重要，因为很多亏损仓的问题，不是市场特别坏，而是你当初根本没有清晰计划。

如果现在回看发现：
- 当初是情绪入场
- 当初没有退出计划
- 当初仓位就超了

那这笔亏损的第一结论不是“该不该补”，而是“这笔交易从开始就不合格”。

## Step 3: ask whether it is a normal loss or a broken thesis
接着只问一个核心问题：

这是系统内允许的小亏，还是原始逻辑已经坏了？

### 对进攻仓
重点看：
- 趋势还在不在
- 结构有没有破坏
- 止损有没有被触发
- 时间止损是否已经到点
- 当前继续持有，是遵守规则，还是推迟认错

如果结构已经坏了，但你还在想“它也许会回来”，通常就不是复盘，而是在拖延。

### 对核心仓
重点看：
- 这是市场正常波动，还是资产逻辑发生变化
- 当前下跌，是配置中本来允许的波动，还是当初买入逻辑已经变了
- 现在动作应该是按制度再平衡，还是根本不该动

核心仓允许波动，但不允许把“长期”当作拒绝思考的借口。

## Step 4: separate rebalancing from emotional averaging down
这是最容易混掉的一步。

表面上看，“再平衡”和“跌了再买一点”很像，但本质完全不同。

### 再平衡成立时
通常满足：
- 这本来就是核心仓资产
- 组合权重偏离了预设目标
- 动作来自既定制度，而不是临时情绪
- 即使没有价格波动，你也会按同样规则处理

### 情绪补仓成立时
通常表现为：
- 原本是进攻仓或单笔交易
- 现在主要理由变成“跌很多了”
- 你希望通过更低成本证明自己没错
- 如果别人不提醒，你根本不会把它叫作“补亏损仓位”

一句话判断：
如果没有既定配置规则，这笔“再买一点”大概率不是再平衡，而是补仓。

### 行为金融学机制：前景理论损失区凸性、处置效应与回本效应（Break-Even Effect）

Hersh Shefrin 与 Meir Statman（1985，*The Journal of Finance* 40(3), 777–790，[*The Disposition to Sell Winners Too Early and Ride Losers Too Long: Theory and Evidence*](https://econpapers.repec.org/RePEc:bla:jfinan:v:40:y:1985:i:3:p:777-90)）结合前景理论、心理账户、后悔厌恶与自控框架正式定义了“过早卖出赢家、过久死扛输家”的**处置效应（Disposition Effect）**。Terrance Odean（1998，*The Journal of Finance* 53(5), 1775–1798，[*Are Investors Reluctant to Realize Their Losses?*](https://faculty.haas.berkeley.edu/odean/papers%20current%20versions/areinvestorsreluctant.pdf)）在 1987–1993 年 `10,000` 个个人经纪账户真实成交记录中给出了严格实证：全样本已实现盈利比例（`PGR = 0.148`）显著高于已实现亏损比例（`PLR = 0.098`，差值 `0.050`，$t = -35$），仅在 12 月因美国税损收割激励发生反转（`PLR = 0.128` 高于 `PGR = 0.108`）；更重要的是，**被投资者卖出的浮盈股票在随后 1 年内的超额回报，比其继续死扛的浮亏股票平均高出 `+3.41` 个百分点（$p = 0.001$）**，证伪了“散户死扛亏损股是在理性博取均值回归”的辩解。个体投资者普遍以**历史买入成本价**作为心理参考点，在浮亏时转为风险寻求去赌“回本（Get-even-itis）”。

这一行为的微观决策根基来自两项经典理论：
1. **前景理论的参考点价值函数（Kahneman & Tversky, 1979）**：Daniel Kahneman 与 Amos Tversky（1979，*Econometrica*，[*Prospect Theory: An Analysis of Decision under Risk*](https://web.mit.edu/curhan/www/docs/Articles/15341_Readings/Behavioral_Decision_Theory/Kahneman_Tversky_1979_Prospect_theory.pdf)）提出，价值通常在盈利区呈凹性、亏损区呈凸性，并且损失一侧更陡。这是描述性模型，不是所有人都满足的定律；风险偏好还取决于概率权重与选项结构。**[推论]** 在适当概率条件下，它可解释为何有人宁愿承担更大的潜在亏损，也不愿接受确定损失；但未给出回本概率与所有结果时，不能仅凭凸性断言持仓或加仓的主观价值高于止损。
2. **序贯决策中的回本效应（Break-Even Effect，Thaler & Johnson, 1990）**：Richard H. Thaler 与 Eric J. Johnson（1990，*Management Science*，[*Gambling with the House Money and Trying to Break Even*](https://business.columbia.edu/sites/default/files-efs/pubfiles/1154/thaler_and_johnson.pdf)）通过真实金钱实验发现，前期亏损并不会自动让人变保守；相反，当某个后续高风险选项提供了**“刚好抹平前期亏损回到参考点（Break Even）”**的可能时，受试者会表现出强烈的风险寻求倾向。**[推论]** 在交易中，“跌了再补一把摊低均价，只要小幅反弹就能解套”正是典型的回本效应陷阱——它通过压低名义回本价制造心理慰藉，却可能增加实际风险暴露，增幅取决于加仓规模与退出条件。

- **[推论] 机会成本与风险暴露**：亏损本身不能证明价格还会下跌；应检查持有理由是否失效、资金是否仍被低效占用，以及补仓是否扩大超预算风险。
- **对系统期望值（Expectancy）的影响**：在 [R 倍数期望模型](https://www.pnlledger.com/expectancy-r-multiples-the-plain-english-guide/)（见 [position-sizing-method](/queries/position-sizing-method) 与 [post-trade-review-loop](/queries/post-trade-review-loop)）中，正期望取决于完整盈亏分布，不要求每笔亏损都精确截断在 $-1R$。拒绝执行既定退出规则会扩大尾部风险，但跳空或流动性限制也可在完全合规时造成超过 $-1R$ 的损失；抵消多少笔盈利取决于实际平均盈利，不能固定说成“十余笔”。
- **[推论]** 可用“如果空仓，是否仍认可这项配置或 setup”检查成本锚定，但这只是提示，不是强制平仓规则。继续持有与新开仓可能具有不同阈值；还应考虑原定退出条件、当前结构、剩余风险预算、税费和转换成本。历史成本可用于会计与税务核算，但不能单独成为死扛或补仓的理由。

## Step 5: decide whether the next action is hold, cut, or rebalance
### 情况 A：继续持有
只有在以下情况下才合理：
- 仓位仍符合原系统
- 结构或配置逻辑没有失效
- 继续持有是规则要求，不是情绪要求

### 情况 B：认错退出
出现以下情况更应退出：
- 进攻仓止损或时间止损已触发
- 原始 thesis 明显失效
- 当前持有理由已经变成“希望它回来”
- 仓位正在伤系统，而不是只是带来正常波动

### 情况 C：制度化再平衡
只有核心仓并且满足预设规则时，才谈得上再平衡。

如果一个动作既像认错又像补仓，那优先按风险控制解释，而不是按乐观解释。

## Step 6: identify what the loss is teaching
亏损仓位复盘时，真正要总结的不是“这票是不是太垃圾”，而是：
- 我是不是混了账户层
- 我是不是没有退出计划
- 我是不是把 setup 幻想成 conviction
- 我是不是在和市场 argue
- 我是不是在亏损后才临时发明规则

越早把亏损归因到流程和行为，越能减少重复犯错。

## Red flags during losing-position review
复盘时只要出现以下任一条，就要警惕自己已经偏了：
- 我一直在想怎么把成本做低，而不是想这笔交易是否还成立
- 我一直在找支持自己继续拿的理由
- 我开始临时改规则，给当前仓位开特例
- 我嘴上说长期，实际当初就是短线或波段入场
- 我不愿意承认这笔交易从开始就不合格

这些红旗说明：
现在最需要的不是分析更多，而是把仓位与理由重新切开。

## Quick review checklist
亏损出现后，快速过一遍：
- 这笔仓位原本属于核心仓还是进攻仓？
- 最初买入理由是什么？现在还成立吗？
- 原始退出条件是什么？有没有触发？
- 现在的“再买一点”是制度化再平衡，还是情绪补仓？
- 当前持有是在执行规则，还是在推迟认错？

只要最后一问答不干净，就优先按风险控制处理。

## Minimal version for immediate use
当一个仓位开始亏损，先问自己三句：
1. 这笔仓位原本是干什么的？
2. 当初的理由现在还在吗？
3. 我现在是在执行计划，还是在拖延认错？

三句里只要有一句不清楚，就不要急着补。

## Takeaway
亏损仓位最危险的，不是账面数字本身，而是它会逼你开始说服自己。

真正好的复盘，不是帮自己更舒服地继续抱着，而是更快看清：
- 该不该认错
- 该不该不动
- 什么时候才是真正的再平衡

## Relations
- depends_on: [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist), [when-not-to-trade](/queries/when-not-to-trade), [combining-two-investment-frameworks](/queries/combining-two-investment-frameworks), [investment-risk-control-framework](/concepts/investment-risk-control-framework), [leontraveller-trading-and-investment-system](/concepts/leontraveller-trading-and-investment-system)
- related: [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map), [position-sizing-method](/queries/position-sizing-method), [post-trade-review-loop](/queries/post-trade-review-loop)

