---
title: Agent 生产级 Harness 与云端运行时边界
created: 2026-11-02
updated: 2026-12-15
type: concept
tags:
  - agent
  - harness
  - lifecycle
  - deployment
  - orchestration
  - governance
  - verification
  - linux
sources:
  - https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent
  - raw/articles/stencil-the-harness-playbook-2026-09-05.md
  - raw/articles/tetral-next-scaling-problem-2026-09-06.md
  - raw/articles/microsoft-devblogs-agent-harness-production-ready-2026-08-27.md
  - raw/articles/claude-abc-legal-managed-agents-2026-08-17.md
  - concepts/agent-development-lifecycle.md
  - concepts/agent-autonomy-ladder-for-hermes-workflows.md
  - https://www.cs.cornell.edu/andru/cs711/2002fa/reading/sagas.pdf
  - https://www.cs.princeton.edu/techreports/1987/070.pdf
  - https://dblp.org/rec/conf/sigmod/ZhangNBB94.html
  - https://adapt.ls.fi.upm.es/transactions.pdf/@@download/file/transactions.pdf
  - https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html
  - https://arxiv.org/html/2610.41453v1
  - https://docs.temporal.io/workflow-definition
  - https://docs.temporal.io/workflow-execution/limits
  - https://docs.temporal.io/workflow-execution/continue-as-new
  - https://docs.temporal.io/production-deployment/worker-deployments/worker-versioning
  - https://docs.temporal.io/develop/python/workflows/versioning
  - https://docs.restate.dev/foundations/key-concepts
  - https://restate.dev/vs/temporal
  - https://restate.dev/blog/dealing-with-versioning-in-long-running-agents
  - https://www.dbos.dev/durable-execution
  - https://www.dbos.dev/blog/dbos-new-features-march-2026
  - https://www.dbos.dev/blog/whats-new-in-dbos-november-2026
  - https://developers.cloudflare.com/agents/agent-class/durable-execution/
  - https://blog.cloudflare.com/faster-agent-sandboxes
  - https://vercel.com/i/agent-runtime
  - https://www.anthropic.com/research/managed-agents
  - https://www.vldb.org/cidrdb/2026/consistency-and-correctness-in-data-oriented-workflow-systems.html
  - https://docs.langchain.com/oss/python/langgraph/checkpointers
  - https://docs.langchain.com/oss/javascript/langgraph/checkpointers
  - https://docs.langchain.com/oss/javascript/langgraph/fault-tolerance
  - https://docs.langchain.com/oss/python/langgraph/functional-api
  - https://datatracker.ietf.org/doc/html/draft-ietf-httpapi-idempotency-key-header-09
  - https://docs.stripe.com/api/idempotent_requests
  - https://docs.stripe.com/api-v2-overview
  - https://arxiv.org/html/2611.23353v2
  - https://arxiv.org/html/2608.29381v1
  - https://arxiv.org/html/2611.20711v1
status: stable
volatility: medium
verified_at: 2026-12-03
review_by: 2027-04-03
description: 定义生产级 Agent Harness 的有状态执行边界、事件溯源确定性重放/边缘 Fiber/图超步检查点对照、71–98%
  推理等待态计费与冷启动经济学、跨版本钉扎与静默语义损坏防御、五窗口预落盘幂等对账恢复、持续任务的授权复核，以及 Agent-as-Code 的 PR
  控制面。
aliases:
  - production-agent-harness
  - cloud-agent-runtime-boundaries
  - harness-execution-boundary
  - 生产级Harness边界
  - 云端长程运行时恢复
---

# Agent 生产级 Harness 与云端运行时边界

## Summary

本页作为 [agent-development-lifecycle](/concepts/agent-development-lifecycle) 在 Build / Deploy / Govern 交界处的架构子主题，综合 Stencil [stencil-the-harness-playbook-2026-09-05](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/stencil-the-harness-playbook-2026-09-05.md)、Tetral [tetral-next-scaling-problem-2026-09-06](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/tetral-next-scaling-problem-2026-09-06.md)、Microsoft Agent Framework [microsoft-devblogs-agent-harness-production-ready-2026-08-27](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/microsoft-devblogs-agent-harness-production-ready-2026-08-27.md) 与 ABC Legal [claude-abc-legal-managed-agents-2026-08-17](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/claude-abc-legal-managed-agents-2026-08-17.md) 等工程案例及持久化执行与崩溃恢复实证，定义 Agent 走向生产必须立住的四条边界：

1. **有状态执行边界（`D_replay`）**：单一权威会话状态、控制面与执行面分离、有界工作单元，并在事件溯源确定性重放与图超步状态快照间显式选型。
2. **共享定义与薄宿主分离**：指令、工具、权限与生命周期收敛于单一 factory，由 CLI、托管服务与评测器作为薄宿主消费。
3. **长程运行时与沙箱计算分离（`I_idem`）**：逐一核对意图提交、外部副作用、结果确认、重试身份与代际隔离五个故障窗口，以预落盘幂等键与崩溃对账约束跨系统写操作。恢复任务时按当前权限重新鉴权，不从检查点恢复旧授权。
4. **Agent-as-Code 与 PR 控制面**：prompt、工具列表与配置变更全量纳入 Git 与人工 PR 审批，禁止模型在线直接改写生产规则。

章节路由：`1. Harness 作为有状态执行边界` · `2. 共享 Agent 定义与薄宿主分层` · `3. 云端长程 Agent：运行时与计算机分离及故障窗口` · `4. Agent-as-Code 与 PR 变更控制面` · `5. 证据边界与适用限制` · `Relations`

## 1. Harness 作为有状态执行边界

Stencil [stencil-the-harness-playbook-2026-09-05](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/stencil-the-harness-playbook-2026-09-05.md) 指出，Agent Harness 是围绕模型与工具循环的有状态执行边界，持有权威会话状态、控制面策略、有界工作单元、子代理/后台生命周期与可观测投影。`[推论]` 核心可迁移契约包括：

- **单一权威状态**：凡影响 rewind、fork、resume、retry、子代理或崩溃恢复的状态须持久化或可从权威 run/session 重建，禁依赖进程局部闭包或内存注册表（本地同步边界见 [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy)）。
- **控制面与执行面分离**：受信任父进程/宿主持有状态、路由、审批、策略与凭据；Worker 与沙箱仅执行带显式超时、取消、资源上限与清理逻辑的有界工作单元。
- **权威状态回读与最小表面**：UI/日志仅为状态投影，终态与副作用须从最强权威状态回读（见 [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification)）；无明确本地故障与独立验证路径前不预建冗余抽象。

### 1.1 三类有状态持久化范式对照：事件溯源确定性重放 vs. 边缘 Actor 显式检查点 vs. 图超步状态快照（`D_replay`）

1. **事件溯源确定性重放（[Temporal](https://docs.temporal.io/workflow-definition) / [Restate](https://docs.restate.dev/foundations/key-concepts) / [DBOS](https://www.dbos.dev/durable-execution)）**：仅持久化外部非确定性结果日志 $H_{1..t-1} = \langle e_1, \dots, e_{t-1} \rangle$，经确定性折叠 $S_t = \text{FoldL}(f_{\text{det}}, x_0, H_{1..t-1})$ 重建内存态；重放命中历史事件即直接注入结果，混入未封装时钟、随机 UUID、外部读取或 LLM 采样致命令序列失配则抛 `Non-Determinism Error`。

   - **实现取舍**：Temporal 外部集群单次 Event History 设有严格硬限（见下方时效边界框），超长会话须调 [`Continue-As-New`](https://docs.temporal.io/workflow-execution/continue-as-new) 截断重开；Restate 以内嵌共识日志与 HTTP/2 流将单步持久化 P99 压至 `< 10 ms` 并提供按键串行 Virtual Objects（[Restate vs Temporal](https://restate.dev/vs/temporal)）；DBOS 将检查点与 `@DBOS.transaction()` 合入同一 PostgreSQL 本地 ACID 事务（Stonebraker 等在 [CIDR 2026](https://www.vldb.org/cidrdb/2026/consistency-and-correctness-in-data-oriented-workflow-systems.html) 指出低冲突下物理回退优于 Saga，高并发或长外部步骤仍需 Saga 补偿），并于 2026 年补齐**工作流热补丁（[DBOS Patching，2026-03-03](https://www.dbos.dev/blog/dbos-new-features-march-2026)）**与**零计算资源挂起（[DBOS Resource-Free Workflow Suspension，2026-11-30](https://www.dbos.dev/blog/whats-new-in-dbos-november-2026)，长等待审批或休眠期间释放全部 CPU/内存占用）**。

> [!volatile]
> verified_at: 2026-12-03
> review_by: 2027-03-03
> source: https://docs.temporal.io/workflow-execution/limits
>
> Temporal 外部集群单次 Workflow Execution 的 Event History 硬限为 **51,200 事件或 50 MB**（10,240 事件 / 10 MB 告警，并发未决 Activity / 子流 / Signal 上限各 2,000）。托管云版本配额随平台迭代可能调整，上线长程循环前须复核官方文档。

   - **跨版本钉扎防静默语义损坏**：[Restate 2026-03 报告](https://restate.dev/blog/dealing-with-versioning-in-long-running-agents)指出，挂起期间热改工具契约量纲（如风险分 `0–10` 改 `0–100`）会使恢复模型误读旧事件值 `8` 而**不触发重放报错（静默语义损坏）**；生产宜用执行钉扎（[Temporal `PINNED`](https://docs.temporal.io/production-deployment/worker-deployments/worker-versioning) 配 `Continue-As-New` 或不可变端点）替代繁琐代码内 [`patched()`](https://docs.temporal.io/develop/python/workflows/versioning)。

2. **图超步状态快照（[LangGraph Checkpointers](https://docs.langchain.com/oss/python/langgraph/checkpointers)）**：按超步双表落盘字典序 ULID `checkpoints` 与并行中间写入 `writes`（同超步兄弟节点失败免重跑已成功节点；支持 `"exit" / "async" / "sync"`，注意 [JS SDK](https://docs.langchain.com/oss/javascript/langgraph/checkpointers) 早期 tick 异步调度说明）。

   - **节点内重放盲区与存储复杂度**：恢复停在超步/节点边界——单节点串联多次外部写操作中途崩溃或 `interrupt()` 会从头重跑前置副作用，须拆节点或用 [`@task`](https://docs.langchain.com/oss/python/langgraph/functional-api) 配幂等键（[Fault Tolerance](https://docs.langchain.com/oss/javascript/langgraph/fault-tolerance)）；每步追加固定大小数据保留 $N$ 步全量快照累计存储 $O(N^2)$，`langgraph>=1.2` 测试版 `DeltaChannel` 增量记录降至 $O(N)$。

3. **边缘 Actor 显式检查点（[Cloudflare Agents Fibers，2026-10-27](https://developers.cloudflare.com/agents/agent-class/durable-execution/)）**：面向 Durable Objects 这类可能因缩容或驱逐随时回收进程的无服务器边缘运行时，由于 JavaScript 闭包无法跨进程序列化，运行时不提供透明事件重放，而是要求开发者显式调用 `ctx.stash(data)` 落盘关键状态，并在实例重建后通过 `onFiberRecovered(ctx)` 钩子手工续接；且 `runFiber()` 默认不提供自动重试，外部调用仍需应用层配合幂等键与补偿。

| 对照维度 | 事件溯源确定性重放（Temporal / Restate / DBOS） | 边缘 Actor 显式检查点（Cloudflare Agents Fibers） | 图超步状态快照（LangGraph Checkpointer） | `[推论]` 运行时契约 `D_replay` 门禁 |
| :--- | :--- | :--- | :--- | :--- |
| **最小恢复粒度** | 亚节点级：单个 `Activity` / `ctx.run()` / `@DBOS.step()` | 显式 `ctx.stash(data)` 边界；`runFiber()` 无自动重试 | 超步/节点级；多工具写拆节点或套 `@task`；外部写仍须幂等或对账 | 单恢复单元内禁裸串联多个非幂等外部写 |
| **存储增长与硬限** | $O(N)$；Temporal 单次 Event History 有硬限（数值见上方时效框） | 受 Durable Object 存储配额约束，仅持久化显式 stash 载荷 | 每步追加固定大小数据且保留全部 $N$ 步时，全量快照累计 $O(N^2)$，增量记录 $O(N)$ | 长程循环绑定 `Continue-As-New`、增量压缩或快照裁剪 |
| **跨版本演进风险** | 序列变更报 `NonDeterminismError`；量纲热更致静默语义损坏 | 闭包不可序列化，须在 `onFiberRecovered(ctx)` 自行处理版本兼容 | 旧快照直跑新图易反序列化失败或语义错位 | 在途运行绑定不可变 `BuildID / SchemaHash`（`PINNED`） |

## 2. 共享 Agent 定义与薄宿主分层

[microsoft-devblogs-agent-harness-production-ready-2026-08-27](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/microsoft-devblogs-agent-harness-production-ready-2026-08-27.md) 将 instructions、tools、skills、memory、approvals 与资源生命周期集中于共享 Agent factory，供 console、hosted service 与 eval runner 薄宿主复用同一定义：
- **宿主环境策略隔离**：托管宿主默认关闭容器本地文件与 shell，代码执行仅在外部强隔离沙箱成立时启用（子进程 `LocalCodeAct` 非安全沙箱）。
- **评测回流与按需采用**：先跑确定性本地检查再加模型评分，真实 trace 故障回流下一轮 eval 而非在线改 Agent；`[推论]` 仅在确有多运行载体时引入 factory/thin-host，单入口脚本保持最简形态。

共享 Agent 定义并不意味着每次操作都要调用模型。判断何时只需复用业务函数、何时需要跨端继续同一项研究，见 [agent-centric-vs-capability-centric-architecture](/comparisons/agent-centric-vs-capability-centric-architecture)。

## 3. 云端长程 Agent：运行时与计算机分离及故障窗口

Tetral [tetral-next-scaling-problem-2026-09-06](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/tetral-next-scaling-problem-2026-09-06.md) 将无状态 Agent 循环与按需沙箱分离（Gateway 持凭据、Bridge 管 PostgreSQL 状态与回执、Queue/Inbox 持久投递、Sandbox 隔离执行；跨 thread 并行不共享上下文，会话路由见 [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing)）。

### 2026 云端运行时等待态经济学与延迟边界

生产级云端 Agent 的核心成本与延迟矛盾在于**算力空闲占比极高**：
- **71–98% 推理等待与按需挂起**：[Vercel Agent Runtime](https://vercel.com/i/agent-runtime) 引用的一项 Agent 工作负载研究显示，模型推理占总运行时长的 **`71–98%`**（随基准与模型而异），沙箱在两次命令之间大多空等；按墙钟 CPU 计费的常驻容器因此会为等待付费，可改用只对实际 CPU 时间计费的运行时，或以 [DBOS 零计算资源挂起](https://www.dbos.dev/blog/whats-new-in-dbos-november-2026) 释放闲置算力。持久化工作流同样受事件预算约束：Vercel 默认 Node.js 运行时单次运行上限 `25,000` 事件、超过 `2,000` 事件后重放变慢，应把细碎操作合并为步骤；重新部署时在途运行默认钉扎在启动它的部署版本上（与上文跨版本钉扎同理）。
- **懒加载沙箱与热池冷启动优化**：[Anthropic Managed Agents（2026-04-08）](https://www.anthropic.com/research/managed-agents)将外部只追加 Session 日志（按 `getEvents()` 切片按需入窗）与计算沙箱解耦，采用**懒加载沙箱分配（lazy sandbox provisioning）**将首字时间 p50 TTFT 降低约 **`60%`**、p95 降低 **`>90%`**；[Cloudflare Faster Agent Sandboxes（2026-09-30）](https://blog.cloudflare.com/faster-agent-sandboxes)通过预热虚拟机池与本地 Durable Object 调度，将沙箱中位可交互时间（TTI）从 **`4.049 s`** 压缩至 **`648 ms`**。

### 跨进程恢复的五个核对窗口与单调代际隔离

针对“外部操作已发生但未收到确认”窗口，`[推论]` 跨进程恢复须逐项核对：（1）**意图提交**（调度前落盘唯一操作身份）；（2）**外部效果**（核对目标端幂等键或按操作身份查询权威回执；查询未见结果不代表在途请求不会生效）；（3）**结果确认**（返回后 reducer 更新前崩溃防重跑）；（4）**重试身份**（复用原操作身份）；（5）**旧执行者隔离（Stale worker fencing）**。

Kleppmann（2016，[*How to do distributed locking*](https://martin.kleppmann.com/2016/02/08/how-to-do-distributed-locking.html)）证明异步暂停/重排下本地自检租约 TTL 无法阻止僵尸覆盖写入。`[推论]` 调度队列须发放严格单调代际号 $g_1 < g_2 < \dots$，由受控存储端原子维护会话最大代际 $g_{\max}(s)$ 并硬拒绝 $g_{\text{req}} < g_{\max}(s)$ 的迟到写入（比较、受保护写入与 $g_{\max}(s)$ 更新同属单一原子操作；持久化成本取舍见 [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs)）。

### 长程副作用的 Saga 补偿、柔性枢轴与模糊远程结果恢复

结合 Garcia-Molina & Salem（1987，[CS-TR-070-87](https://www.cs.princeton.edu/techreports/1987/070.pdf)、[*SAGAS* PDF](https://www.cs.cornell.edu/andru/cs711/2002fa/reading/sagas.pdf)）以及 Mehrotra 等（1992 ICDCS）与 Zhang 等（1994，[SIGMOD DBLP](https://dblp.org/rec/conf/sigmod/ZhangNBB94.html)；综述见 [IST Survey §2.4](https://adapt.ls.fi.upm.es/transactions.pdf/@@download/file/transactions.pdf)）的柔性长事务分类，跨外部 API 工具链 $T_1, \dots, T_n$ 按可逆性分为三类并配合未知结果取证：

1. **可补偿事务（Compensable）**：具备业务逆操作 $C_i$，后续失败时逆序执行 $C_{k-1}, \dots, C_1$ 向后恢复（$C_i$ 为语义补偿而非抹除外部中间可见态；`[推论]` 跨 API 补偿须配业务幂等或服务端原子去重，结果未知时禁盲目重补）。

2. **枢轴事务（Pivot，不可逆 Go/No-Go 分界点）**：发正式邮件、发包、破坏性迁移或扣款等不可撤回动作；**Tool Gate 人工审批、非对称降级（[agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows)）、dry-run 与权威快照必须严格前置在枢轴提交之前**（事故止血应用见 [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response)）。

3. **可重试事务（Retryable）**：枢轴之后的归档、索引与回执步骤，配合唯一操作身份向前幂等重试直至收敛。

4. **模糊远程结果的先取证后恢复**：[*Evidence-Guided Recovery*（arXiv:2610.41453v1 §2.3）](https://arxiv.org/html/2610.41453v1)指出，若在途旧请求仍可能提交，单次负向回读不足以放行非幂等重试。`[推论]` 恢复须先核操作身份、回执账本与权威状态（[stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification)），严格区分“暂未查到效果”与“服务端确认未提交终态 / 已过请求终止加可见性界限”；无法排除竞态时保留 `unknown` 并停机升级人工确认。

### 跨外部系统幂等契约与 2026 恢复连续性实证（`I_idem`）

运行时内部 Effectively-Once 不自动延伸至外部 HTTP API（[DBOS Guide](https://www.dbos.dev/durable-execution)）：

- **HTTP 幂等头与失败缓存差异**：[Stripe v1](https://docs.stripe.com/api/idempotent_requests) 重放首次缓存响应（含首次 `500`），[Stripe v2](https://docs.stripe.com/api-v2-overview) 推进未完成操作重试收敛。幂等键须在副作用发生前同步落盘（`durability="sync"`），协议头状态码边界见下方时效框。

> [!volatile]
> verified_at: 2026-12-03
> review_by: 2027-03-03
> source: https://datatracker.ietf.org/doc/html/draft-ietf-httpapi-idempotency-key-header-09
>
> IETF `draft-ietf-httpapi-idempotency-key-header-09`（2026-11-21 草案）规定缺键返 `400`、同键异参返 `422`、在途冲突返 `409`（键长上限 `255` 字符、保留期至少 `24` 小时）。该文档尚处 Internet-Draft 阶段而非正式 RFC，对接外部网关前须核对最新草案版本或 RFC 定稿。

- **“幂等不等于恢复”消融（[*Idempotency Is Not Recovery*，arXiv:2611.23353v2](https://arxiv.org/html/2611.23353v2)）**：Windows / Linux 各 `7,513` 次故障试验（F1–F10）中，完整配置 `B3`（预留账本 + 稳定标识 + 目标幂等 + 崩溃对账 + 密封证据）将重复副作用从 `117/200` 压至 **`0/200`**（F4 丢响应 `66/100 → 0/100`）；去本地账本（`A1`）致 **`170/170` 孤儿副作用**（恢复率 `300/300 → 200/300`），去崩溃对账（`A2`）致 **`100/100` 永久 `Ambiguous`**；`B3` 吞吐约为无持久基线的 `1/7`（Windows `3.00` vs `20.57 ops/s`，Linux `41.94` vs `318.81 ops/s`，单动作中位增 `4` 个 SQLite 事务与 `10,204` 字节；F6 证据 I/O 故障下 `75/100` 挂起未决）。

- **执行连续性撕裂与提示词负迁移**：[*Safe to Resume?*（arXiv:2608.29381v1）](https://arxiv.org/html/2608.29381v1) 在 `1,735` 次运行中测得检查点漏文件态（SF1）**`67.2%`（1,166/1,735）**、非绑定随机重放（SF4）`67.7%`（VM 快照将 SF1/SF2 清零仍留 `55` 例外部失配 SF3），崩溃注入下裸 `Execute → Commit` 重复率 **`93.8%`（90/96）**、裸 `Commit → Execute` 漏执行率 **`96.9%`（93/96）**；[*AgentFaultBench*（arXiv:2611.20711v1，1,944 次 GitLab CE 实验）](https://arxiv.org/html/2611.20711v1)显示泛化注入恢复提示词反使 GPT-4o mini 严格安全成功率降 `8.33` 个百分点（`124/216` vs `142/216`），且 `318/1,879` 次违背前置读取校验契约。

`[推论]` 衔接 [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering)，跨系统写须满足预落盘幂等对账序 `I_idem`：$\text{Persist}(k, \text{fingerprint}) \prec \text{Exec}(k) \prec \text{Reconcile}(k)$ 并同步对齐会话与工作区文件态（只读路径豁免账本开销）。

### 凭据隔离与 Tool Gate 授权分离

连接服务隔离保存模型与 MCP 凭据，Tool Gate 在调度前按参数值级策略审批并记录决定（困惑副手边界见 [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary)，内核与微虚拟机沙箱隔离见 [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation)，候选产物复核与编排边界见 [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns)）。

### 持续任务：恢复进度，不恢复旧权限

[LangChain 工程案例（2026-12-14）](https://www.langchain.com/blog/how-we-rebuilt-langsmith-chat-into-a-persistent-agent)：定时检查绑定发起人和原线程，每次触发都核验发起人的访问权。短期令牌临近过期时，工作进程在 Agent 暂停后换取新令牌，再从断点继续；发起人失去访问权时，系统终止调度。长期聊天机器人令牌留在 Agent 外部，避免随输入进入检查点与追踪记录。

[设计推论] 对代用户执行的任务，按以下时点处理：

1. **创建**：记录发起人、业务空间、获准动作、交付目标、截止或停止条件与取消方式。保存授权引用而非长期凭证；会话与受众分离见 [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing)。
2. **触发或续接**：只在原任务范围与当前权限的交集内执行。凭证过期可重新获取；授权撤销就停止受影响的工作，不换用更高权限的服务身份。若暂时无法鉴权，暂停并记录异常，不据此判定永久撤权。
3. **执行与交付**：写入、发帖前复核取消状态、权限和受众。若权限已收窄，不把旧检查点中的受限结果重新交给模型或发给用户。
4. **结束与重试**：达标、到期或取消后阻止新触发；已在途的副作用仍需对账。即使在最后一次执行前移除调度，也不能证明发帖恰好一次，超时后按本节的故障窗口核对结果再决定是否重发。

## 4. Agent-as-Code 与 PR 变更控制面

ABC Legal [claude-abc-legal-managed-agents-2026-08-17](https://github.com/on195594/wiki/blob/86555d79f07d349faca552751d374aa2d17d2770/raw/articles/claude-abc-legal-managed-agents-2026-08-17.md) 将每个 Agent 的 prompt、工具、调度、凭据引用与 memory 配置纳入 Git PR 人工审批，新 Agent 先经 human-in-the-loop 积累标注与 eval 达标后再分级放权；持续调优采用 `Initial Agent → Harvester（采集反馈标签） → Tuner（提配置 PR）` 三段分离，**合并权始终归属人类**（衔接 [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules)、[agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops) 与 [hermes-model-specific-harness-profiles](/concepts/hermes-model-specific-harness-profiles)）。

## 5. 证据边界与适用限制

Stencil 插件/延迟细节、Tetral 个人 k3s Alpha 拓扑、ABC Legal 报告的约 `98%` 一致性与最高约 `50%` 成本降幅，以及 2026 单机故障注入预印本均属来源特定条件下的结果，不构成跨云多租户 SLA 承诺、单机短任务照搬重型持久化引擎的默认要求，亦不授权自动修改现有 runtime、Skill、MCP、cron 或网关配置。

## Relations

- refines: [agent-development-lifecycle](/concepts/agent-development-lifecycle)
- depends_on: [stateful-agent-environments-and-grounded-verification](/concepts/stateful-agent-environments-and-grounded-verification), [local-first-sync-confirmed-mirror-outbox-conflict-policy](/concepts/local-first-sync-confirmed-mirror-outbox-conflict-policy)
- related: [agent-centric-vs-capability-centric-architecture](/comparisons/agent-centric-vs-capability-centric-architecture), [agent-orchestration-production-tradeoffs](/concepts/agent-orchestration-production-tradeoffs), [hermes-model-specific-harness-profiles](/concepts/hermes-model-specific-harness-profiles), [agent-closed-loop-learning-from-corrections-to-rules](/concepts/agent-closed-loop-learning-from-corrections-to-rules), [agent-experience-consolidation-loops](/concepts/agent-experience-consolidation-loops), [subagent-orchestration-patterns](/concepts/subagent-orchestration-patterns), [chat-to-agent-session-routing](/concepts/chat-to-agent-session-routing), [google-sre-gemini-cli-incident-response](/concepts/google-sre-gemini-cli-incident-response), [agent-skill-provider-governance-boundary](/concepts/agent-skill-provider-governance-boundary), [agent-security-architecture-and-prompt-injection-defense](/concepts/agent-security-architecture-and-prompt-injection-defense), [agent-execution-sandboxing-and-browser-isolation](/concepts/agent-execution-sandboxing-and-browser-isolation), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering), [agent-autonomy-ladder-for-hermes-workflows](/concepts/agent-autonomy-ladder-for-hermes-workflows)

