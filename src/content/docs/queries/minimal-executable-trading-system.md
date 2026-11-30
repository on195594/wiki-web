---
title: Keeping a Trading System Small and Executable
created: 2026-04-17
updated: 2026-11-29
type: query
tags:
  - investment
  - trading
  - architecture
  - governance
sources:
  - queries/trading-lessons-to-hard-rules.md
  - queries/repeat-mistake-detection-in-trading.md
  - queries/post-trade-review-loop.md
  - queries/pre-trade-risk-checklist.md
  - queries/tactical-trading-execution-decision-map.md
  - concepts/investment-risk-control-framework.md
  - raw/articles/nvidia-financial-signal-discovery-multi-agent-2026-05-21.md
  - https://pubmed.ncbi.nlm.nih.gov/25164802/
  - https://constable.blog/wp-content/uploads/2021/12/2009-gigerenzer-brighton-homo-heuristicus.pdf
  - https://ideas.repec.org/a/oup/rfinst/v22y2009i5p1915-1953.html
  - https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf
  - https://www.quantt.co.uk/resources/deflated-sharpe-ratio
status: stable
description: 回答如何控制交易系统规则数量：结合快省启发式（Fast-and-Frugal
  Heuristics）的偏差—方差权衡与样本外估计误差边界，让系统保持小、清楚且可执行。
aliases:
  - how-i-should-keep-my-trading-system-small-and-executable
  - 精简可执行交易系统规则控制
  - 快省启发式与防规则膨胀
volatility: low
---

# Keeping a Trading System Small and Executable

## Summary
这页不是教你再加更多规则，而是教你怎么做减法。目标是避免一个常见结局：每次犯错都加一条，最后系统越来越厚、越来越像百科全书，但真正下单时没人能完整执行。一个系统如果复杂到只能事后解释，就已经不是执行系统，而是自我安慰系统。
Public boundary: this is educational risk-control material, not investment advice or a record of any real account, holding or trade.
First-person wording in checklists and questions is a reusable self-check script, not a record of any author's experience.


## Question
当我的交易规则越来越多时，怎么保持系统足够小、够清楚、真正能执行，而不是越写越复杂、越写越空？

## One-line rule
一个规则如果不能在关键时刻被快速调用，它就更像文本库存，而不是交易系统的一部分。

## Step 1: remember what the system is for
交易系统不是为了“覆盖所有情况”，而是为了：
- 在高压力时提供稳定动作
- 降低临场发挥
- 阻止高代价重复错误
- 把少数关键判断变成可执行约束

所以系统的目标不是完整，而是可执行。

如果一套规则越来越像论文，而越来越不像操作接口，那它就正在失去价值。

## Step 2: separate core rules from supporting notes
不是所有内容都该留在主系统里。

可以分成两层：

### Core rules
必须在真实决策瞬间调用的东西，比如：
- 没有退出计划不得开仓
- 进攻仓在回撤期按既定风控缩仓
- 进攻仓不摊平亏损；核心仓只按既定配置和再平衡规则调整，不临时改计划补亏损
- 核心仓与进攻仓不能混用

规则适用范围由 [investment-risk-control-framework](/concepts/investment-risk-control-framework) 维护；核心仓的退出计划按再平衡或配置失效条件，不统一套用主动交易的价格／时间止损。

### Supporting notes
帮助理解、解释、训练判断的内容，比如：
- 某类错误为什么常见
- 某条规则背后的逻辑
- 历史案例与延伸解释

前者要少、硬、直接；
后者可以多，但不要挤进主决策接口。

## Step 3: test every rule with one brutal question
每条规则都要问一句：

如果我在情绪上头、时间紧、市场在动时，它还能被迅速调用吗？

如果答案是否定的，这条规则很可能：
- 太长
- 太绕
- 太模糊
- 太依赖事后解释

这样的规则，不适合做主系统规则。

## Step 4: remove rules that only restate virtues
系统最容易膨胀的原因，是把大量正确废话也写进规则层。

比如：
- 要冷静
- 要尊重市场
- 要控制风险
- 不要贪心

这些话没错，但它们本身不提供执行接口。

当这类句子太多时，你会误以为自己有系统，实际只是有很多漂亮提醒。

规则层要尽量保留：
- 具体动作
- 明确禁止
- 触发条件
- 可验证执行

## Step 5: watch for signs the system is becoming unexecutable
以下都是系统开始失控的信号：
- 你已经记不住当前最重要的几条规则
- 每次都能从规则里找到替自己开脱的空间
- 规则之间互相打架
- 你得靠临场解释才能决定到底用哪条
- 规则很多，但高频错误还在重复出现

一句话判断：
如果系统让你更会解释，而不是更会执行，它就太大了。

## Step 6: prefer fewer rules with higher blocking power
一个小系统的关键，不是规则少，而是每条规则都能挡住大问题。

高价值规则通常有这些特征：
- 覆盖面广
- 能阻止高代价错误
- 不依赖复杂判断
- 一旦执行，明显改善结果分布

例如：
- 没有退出计划不得开仓
- 不用核心仓做进攻仓动作
- 回撤期自动缩仓
- 连续情绪化交易后强制停手

这种规则数量不必多，但阻断力很强。

## Step 7: compress related rules into one operational gate
系统膨胀时，一个常见做法是：
- 遇到问题 A 加一条
- 遇到问题 B 再加一条
- 遇到类似问题 C 又加一条

更好的方式往往是压缩成一个 gate。

例如，不要分散成：
- 不要冲动开仓
- 不要没计划开仓
- 不要情绪化开仓
- 不要在回撤期乱开仓

而可以压成：
- 任何开仓前，必须通过 pre-trade checklist；任何一项答不清，不得下单

这样主系统更短，但约束力反而更强。

## Step 8: distinguish system growth from system overfitting
系统不是不能增长，但要警惕过拟合自己最近的痛点。

过拟合的典型表现是：
- 因为最近一次失误就新增很细的专门规则
- 规则只适用于某一个非常具体场景
- 新规则解决了一个小问题，却制造了更多理解负担

更健康的增长方式是：
- 先看是不是重复模式
- 再看能否抽象成跨场景适用的约束
- 最后再决定是否进入核心规则层

### 认知科学与金融计量依据：快省启发式（Fast-and-Frugal Heuristics）与偏差—方差权衡

为什么在充满噪声与非平稳变化的金融市场中，“少数几条高阻断力的简单规则”往往比“每次亏钱都打补丁的复杂规则手册”更稳健？

1. **少即是多效应（Less-is-More Effect）与偏差—方差分解（Gigerenzer & Brighton, 2009）**：Gerd Gigerenzer 与 Henry Brighton（2009，*Topics in Cognitive Science*，[*Homo Heuristicus: Why Biased Minds Make Better Inferences*](https://pubmed.ncbi.nlm.nih.gov/25164802/)，[PDF](https://constable.blog/wp-content/uploads/2021/12/2009-gigerenzer-brighton-homo-heuristicus.pdf)）讨论简单启发式在某些环境中的优势。对固定数据生成机制下的平方损失，期望预测误差可分解为：
   $$\mathbb{E}[\text{Squared Prediction Error}] = \text{Bias}^2 + \text{Variance} + \sigma_{\epsilon}^2$$
   **[推论]** 针对单笔历史失误追加条件，可能降低训练误差却增加过拟合风险；训练误差不等于上述统计偏差，每增加一个规则也不必然增大方差。简化规则可能降低估计方差与执行负担，但是否更稳健需用独立样本与实际执行证据检验，尤其不能将固定分布下的分解直接当作非平稳市场的保证。
2. **复杂参数优化在金融样本外的脆弱性（DeMiguel, Garlappi & Uppal, 2009）**：Victor DeMiguel 等人（2009，*Review of Financial Studies*，[*Optimal Versus Naive Diversification: How Inefficient is the 1/N Portfolio Strategy?*](https://ideas.repec.org/a/oup/rfinst/v22y2009i5p1915-1953.html)）在 7 个市场数据集上对比了 14 种精密均值—方差及其贝叶斯/收缩扩展模型与无需参数估计的 $1/N$ 等权规则，发现参数估计误差在样本外抵消了复杂模型的理论优势；其按美国股票市场参数校准的分析与模拟估计，25 个资产时样本均值—方差策略及相关扩展约需 `3,000` 个月估计窗口才能超越基准，这不是所有模型或市场的统一门槛。
3. **多重假设检验选择偏差与回测过拟合（Bailey & López de Prado, 2014）及受限算子库边界**：David H. Bailey 与 Marcos López de Prado（2014，*The Journal of Portfolio Management* 40(5)，94–107，[*The Deflated Sharpe Ratio: Correcting for Selection Bias, Backtest Overfitting, and Non-Normality*](https://www.davidhbailey.com/dhbpapers/deflated-sharpe.pdf)；参见 [DSR 实现解读（非官方规范）](https://www.quantt.co.uk/resources/deflated-sharpe-ratio)）分析了反复搜寻参数造成的选择偏差。在独立、同分布且夏普估计近似正态、零均值的简化下，设 $N>1$ 为独立试验数，$\operatorname{Var}\{\widehat{SR}_n\}$ 为可比试验间夏普估计的横截面方差，样本内最高夏普的期望阈值可近似为：
   $$SR_0 \approx \sqrt{\operatorname{Var}\{\widehat{SR}_n\}}\left[(1-\gamma)\Phi^{-1}\!\left(1-\frac{1}{N}\right)+\gamma\Phi^{-1}\!\left(1-\frac{1}{Ne}\right)\right]$$
   其中 $\gamma \approx 0.5772$ 为欧拉—马歇罗尼常数，$\Phi$ 为标准正态分布函数。对应的缩减夏普比率（Deflated Sharpe Ratio）进一步纳入样本长度 $T$、样本偏度 $\hat{\gamma}_3$ 与皮尔逊峰度 $\hat{\gamma}_4$（正态分布为 3）。复算必须保留试验间夏普方差、完整试验记录及原始采样频率，不能只凭试验次数和年化夏普推算 DSR；相关参数变体也不能直接当作独立试验，应说明有效试验数的估计及不确定性。DSR 是对选择调整后阈值的统计检验，不是未来盈利概率，也不自动修正收益自相关或替代独立样本外检验。

   本地收录的 [nvidia-financial-signal-discovery-multi-agent-2026-05-21](https://github.com/on195594/wiki/blob/b70ecd535b07abb6fdff773ee34cf822be67d7cf/raw/articles/nvidia-financial-signal-discovery-multi-agent-2026-05-21.md)（参见 [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)）展示了工程层面的防幻觉与评估边界：一方面用 66 个固定签名的结构化算子库（`calculator.json`）替代自由组合公式；另一方面，即便候选信号在 3,504 个交易日上取得 $t = -5.37$（$p < 10^{-7}$）的统计显著性，其样本内 $|\text{Mean Rank IC}| = 0.0134$ 仍低于该示例预设的 `0.02` 接受门槛；这不是通用机构合格线，文中统计显著性也不等于已验证扣除费用、滑点及冲击成本后的可交易收益。

**[推论]** 这并不意味着“规则越粗糙越好”或“等权配置永远最优”，而是说明：**任何新增交易规则带来的边际风险阻断收益，必须显著大于它引入的样本外过拟合方差与临场执行摩擦**。“10 秒内能否判定”可作为本页的执行便利性自检，不是论文推导出的统计阈值；难以快速调用的规则应先澄清触发条件，再决定是否降级或合并进上层门禁（见 [trading-lessons-to-hard-rules](/queries/trading-lessons-to-hard-rules)）。

## Step 9: run periodic rule-pruning
系统要定期做减法，不然只会积灰。

可以定期检查：
- 哪些规则已经没人真正使用
- 哪些规则已被更上层 gate 覆盖
- 哪些规则长期边界模糊、总在解释
- 哪些规则副作用比收益更大

删规则不是削弱系统，而是防止系统失真。这与知识与规则系统治理中的 [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance) 及 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules) 遵循同一反熵增原则：活跃规则面必须具备晋升门槛与定期退役机制，防止单次痛点驱动的规则只增不减。

## Simple pruning template
做规则治理时，最少问这几项：
- 这条规则现在还在拦真正的问题吗？
- 它能被快速调用吗？
- 它和别的规则重复吗？
- 它是在帮助执行，还是增加解释空间？

## Quick pruning gate
新增规则或定期修剪交易系统时，逐项执行以下三步裁决：
1. **高压可调用性**：盘中剧烈波动或时间受限时，核心主规则能否在数秒内无歧义复述并判定触发？无法快速判定的条文降级为背景说明或合并进上层门禁。
2. **边际阻断净收益**：该规则拦截高代价重复错误的净保护收益，是否显著大于其新增的理解负担、临场开脱空间与样本外过拟合方差？
3. **减法测试**：若将该规则直接移出主规则面（或并入 [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist) 单一闸门），系统整体约束力是否反而更清晰？若是，立即合并或退役。

## Takeaway
一个真正可用的交易系统，不是最全面的系统，而是你在最差状态下仍能执行的系统。

真正好的规则治理，不是不断做加法，而是：
- 把重要的留下
- 把模糊的压缩
- 把重复的合并
- 把无效的删掉

## Relations
- depends_on: [trading-lessons-to-hard-rules](/queries/trading-lessons-to-hard-rules), [repeat-mistake-detection-in-trading](/queries/repeat-mistake-detection-in-trading), [post-trade-review-loop](/queries/post-trade-review-loop), [pre-trade-risk-checklist](/queries/pre-trade-risk-checklist), [investment-risk-control-framework](/concepts/investment-risk-control-framework)
- related: [tactical-trading-execution-decision-map](/queries/tactical-trading-execution-decision-map), [hermes-active-surface-lifecycle-governance](/concepts/hermes-active-surface-lifecycle-governance), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [constrained-toolbox-evaluator-loop](/concepts/constrained-toolbox-evaluator-loop)

