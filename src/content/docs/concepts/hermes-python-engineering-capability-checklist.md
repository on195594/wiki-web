---
title: AI Agent Python Engineering Capability Checklist
created: 2026-06-16
updated: 2026-12-02
type: concept
tags:
  - agent
  - tool
  - ai-coding
  - workflow
  - governance
  - optimization
  - architecture
  - validation
  - pydantic
  - typed-boundary
sources:
  - raw/articles/machinelearningmastery-python-concepts-ai-engineer-2026-06-12.md
  - raw/articles/realpython-python-performance-optimization-guide-2026-10-21.md
  - raw/articles/kdnuggets-advanced-python-design-patterns-for-data-scientists.md
  - https://peps.python.org/pep-0343/
  - https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/
  - https://vorpus.org/blog/timeouts-and-cancellation-for-humans/
  - https://peps.python.org/pep-0654/
  - https://peps.python.org/pep-3156/
  - https://docs.python.org/3.13/library/asyncio-task.html#task-groups
  - https://docs.python.org/3.13/library/contextlib.html#contextlib.contextmanager
  - https://docs.python.org/3/library/asyncio-exceptions.html
  - https://docs.python.org/3/library/asyncio-task.html
  - https://docs.python.org/3/library/asyncio-sync.html
  - https://docs.python.org/3/library/asyncio-queue.html
  - https://docs.python.org/3/library/asyncio-threading.html
  - https://anyio.readthedocs.io/en/stable/cancellation.html
  - https://trio.readthedocs.io/en/stable/reference-core.html
  - https://peps.python.org/pep-0703/
  - https://peps.python.org/pep-0779/
  - https://peps.python.org/pep-0803/
  - https://docs.python.org/3/whatsnew/3.14.html
  - https://docs.python.org/3/whatsnew/3.15.html
  - https://docs.python.org/3/howto/free-threading-python.html
  - https://docs.python.org/3/builtins/threadsafety.html
  - https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/
  - https://pydantic.dev/docs/validation/2.0/usage/strict_mode/
  - https://pydantic.dev/docs/validation/dev/api/pydantic/config/
  - https://pydantic.dev/docs/validation/dev/concepts/unions/
  - https://pydantic.dev/docs/validation/dev/concepts/type_adapter/
  - https://pydantic.dev/docs/validation/dev/errors/errors/
aliases:
  - agent-python-engineering-capability-checklist
  - Python工程能力检查清单
  - 异步取消背压与严格类型清单
status: stable
description: 列出 AI Agent 执行 Python 工程任务时的流式输入、边沿与电平触发屏蔽取消清理、有界队列内存背压、Pydantic v2
  递归严格解析与判别联合分派、Python 3.14–3.15 自由线程 GIL 门禁及按变更压力选择最小设计边界。
volatility: medium
review_by: 2027-01-17
verified_at: 2026-11-02
---

# AI Agent Python Engineering Capability Checklist

## Summary

AI Agent 执行 Python 工程任务时，应按输入规模、资源生命周期与并发失败语义选型：在外部入口执行递归严格解析（`S_strict`），以有界屏蔽清理与队列背压（`C_cancel`）收紧异步及自由线程边界，坚持先测量后优化，并按真实变更压力选择最小抽象边界。

本页整合 [machinelearningmastery-python-concepts-ai-engineer-2026-06-12](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/machinelearningmastery-python-concepts-ai-engineer-2026-06-12.md)、[realpython-python-performance-optimization-guide-2026-10-21](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/realpython-python-performance-optimization-guide-2026-10-21.md) 与 [kdnuggets-advanced-python-design-patterns-for-data-scientists](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/kdnuggets-advanced-python-design-patterns-for-data-scientists.md)，并对照 Python 3.13–3.15 官方文档、PEP 规范与 Pydantic v2 文档补齐运行时不变量。

章节路由：`Core principle` · `Durable units from the article` · `AI Agent 落地矩阵与晋升检查清单` · `适用边界与非目标` · `Relations`

## Core principle

> AI Agent 的可靠性取决于工具边界、资源状态、输入规模、并发控制和验证闭环；Python 代码应将这些约束显式编码，而非依赖模型临场判断。

## Durable units from the article

### 1. Large inputs should default to streaming
- **适用场景**：网页正文提取、长文本摘要、日志分析、JSONL/CSV/数据库导出、批量文件与大规模 API 聚合。

- **检查与映射**：先按输入上界和可用内存判断能否一次性物化；大或无界输入用 `iterator / generator / chunk pipeline`；保留 source packet 可追溯元数据，显式标记完整源、局部截断或抽取降级摘要。

### 2. Resource state needs context-managed boundaries
- **适用场景**：浏览器/CDP 会话、临时目录与缓存、文件句柄、数据库连接、API Session、锁文件、长任务 runner 与推理上下文。

- **检查与协议契约**：临时资源必须封装为上下文管理器或等价清理边界，在成功、异常与取消路径下一致释放并记录审计元数据、回滚或重试状态。[PEP 343](https://peps.python.org/pep-0343/) 规定 `__enter__` 返回后任何退出路径均调用 `__exit__`（进入中途失败由进入逻辑自清，`__exit__` 仅对预期异常返回真值抑制）；[`@contextmanager`](https://docs.python.org/3.13/library/contextlib.html#contextlib.contextmanager) 生成器仅能 `yield` 一次，重试须由外层显式循环调度（见 [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow)）。

### 3. Network-bound workflows should use bounded concurrency (`C_cancel`)
- **适用场景**：多 URL 提取、多 API / 向量库查询、多 subagent 执行、LLM 批调用与状态巡检。

- **检查与结构化并发**：核对并发上限、待执行队列内存背压、绝对超时（deadline）、重试退避、部分失败隔离、结果确定性排序与子任务证据回读。[Nursery 设计](https://vorpus.org/blog/notes-on-structured-concurrency-or-go-statement-considered-harmful/)与 Python 3.11+ [`asyncio.TaskGroup`](https://docs.python.org/3.13/library/asyncio-task.html#task-groups) 将子任务寿命收敛于作用域内（3.15 新增 [`TaskGroup.cancel()`](https://docs.python.org/3/whatsnew/3.15.html) 非异常早退）；首个非取消异常触发组内取消并按 [PEP 654](https://peps.python.org/pep-0654/) 聚合为 `ExceptionGroup` 或 `BaseExceptionGroup`（`KeyboardInterrupt` / `SystemExit` 在等待其余任务后原样重抛；同 `try` 禁混用 `except` 与 `except*`，`except*` 内禁 `return / break / continue`）。

- **取消安全与背压三条硬不变量（`C_cancel`）**：

  1. **`CancelledError` 与 `Task.uncancel()`**：Python 3.8+ `CancelledError` 继承自 `BaseException`（[PEP 3156](https://peps.python.org/pep-3156/)、[asyncio Exceptions](https://docs.python.org/3/library/asyncio-exceptions.html)）；`asyncio` 边沿触发模型下严禁裸吞 `CancelledError` 而不重抛或调用 [`Task.uncancel()`](https://docs.python.org/3/library/asyncio-task.html)，否则直接破坏外层 `TaskGroup` / `asyncio.timeout()` 取消计数状态机。

  2. **电平触发屏蔽清理**：[Trio](https://trio.readthedocs.io/en/stable/reference-core.html) / [AnyIO](https://anyio.readthedocs.io/en/stable/cancellation.html) 电平触发模型下（见 [Timeouts and cancellation for humans](https://vorpus.org/blog/timeouts-and-cancellation-for-humans/)），已取消作用域内异步释放须置于带超时屏蔽块（`move_on_after(t, shield=True)`），且严禁在异步生成器中跨 `yield` 持有 `CancelScope` 或 `TaskGroup`。

  3. **队列背压优于单用信号量**：[`asyncio.Semaphore`](https://docs.python.org/3/library/asyncio-sync.html) 不限制待调度协程堆积；生产者背压须用有界队列 [`asyncio.Queue(maxsize=N)`](https://docs.python.org/3/library/asyncio-queue.html)（配 3.13+ `queue.shutdown()`）加固定 Worker，同步池可用 3.14 [`Executor.map(..., buffersize=N)`](https://docs.python.org/3/whatsnew/3.14.html)。

### 4. Tool and config boundaries should be typed (`S_strict`)
- **适用场景与分工**：内部受信任状态用 `dataclass`；工具封装、CLI/YAML/JSON 配置、tool schema 与交接契约用 Pydantic 严格边界（见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)），遵循 [Parse, don’t validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) 先完成全量解析再触发副作用。

- **Pydantic v2 反熵解析三项守则（`S_strict`）**：

  1. **递归禁未知字段与严格模式边界**：入口启用 [`ConfigDict(strict=True, extra='forbid', hide_input_in_errors=True)`](https://pydantic.dev/docs/validation/dev/api/pydantic/config/) 拦截 `'false'/'0'` 隐式转布尔与幻觉键；注意外层配置不传递给嵌套 `BaseModel`（每个封闭嵌套模型须继承配置了 `extra='forbid'` 的基类），且 [`model_validate_json(..., strict=True)`](https://pydantic.dev/docs/validation/2.0/usage/strict_mode/) 仍允许从 JSON 字符串解析 `UUID / date / datetime / Decimal`。

  2. **判别联合 $O(1)$ 分派**：多工具联合参数必须声明 [`Field(discriminator=...)` 或 `Tag + Discriminator`](https://pydantic.dev/docs/validation/dev/concepts/unions/)（可调用判别器在序列化阶段亦会执行，须兼容 `dict` 与实例），避免无标签 `Union` 抛全分支错误撑爆重试上下文。

  3. **模块级单例 `TypeAdapter` 与错误脱敏**：对 `TypedDict` / `dataclass` / 联合列表，在导入期单例化 [`TypeAdapter`](https://pydantic.dev/docs/validation/dev/concepts/type_adapter/) 避免热路径重复编译核心 schema（注意 `dump_json()` 返回 `bytes`）；回传 [`ValidationError`](https://pydantic.dev/docs/validation/dev/errors/errors/) 给模型前，因 `hide_input_in_errors=True` 不剔除 `e.errors()` 内的结构化 `input`，须按白名单仅保留脱敏后的 `loc / type / msg`。

### 5. Custom abstractions should follow Python protocols
- **适用与检查**：长期复用的任务队列、产物集合、数据集包装、可调用工作流与适配器进入框架/runner 时，按需实现 `len()`、迭代/索引、`__call__` 或上下文协议；一次性脚本不炫技堆叠魔法方法。

### 6. Performance work should be measurement-led (with Free-Threading Guardrails)
基于 [realpython-python-performance-optimization-guide-2026-10-21](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/realpython-python-performance-optimization-guide-2026-10-21.md) 与 [software-engineering-laws-planning](/concepts/software-engineering-laws/software-engineering-laws-planning)：
- **诊断与优化顺序**：先用 `cProfile` 定位端到端热点，再用 `timeit` 做局部对比；按“算法/数据结构（权衡 `set` 构建成本与查询次数）→ 内置/标准库 C 路径（如 `Counter` vs 仍留 Python 层的 `any()` 循环）→ 有界缓存（核对参数可哈希、外部状态变更失效、可变返回值共享风险，分开测冷启动与热命中）”逐级推进，达标即停（验收与成本口径见 [agent-self-validation-loops](/concepts/agent-self-validation-loops)、[production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines)）。

- **Python 3.13–3.15 自由线程（Free-Threading）三条红线**：

  1. **版本门禁**：自由线程由 3.13 实验版（[PEP 703](https://peps.python.org/pep-0703/)）于 3.14 进入正式受支持的 **Phase II 可选构建**（[PEP 779](https://peps.python.org/pep-0779/)，单线程损耗上限 `15%`、内存上限 `20%`；[HOWTO](https://docs.python.org/3/howto/free-threading-python.html) 实测 macOS aarch64 约 `1%`、x86-64 Linux 约 `8%`），3.15 新增稳定 ABI **`abi3t`**（[PEP 803](https://peps.python.org/pep-0803/)、[3.15 说明](https://docs.python.org/3/whatsnew/3.15.html)）。采用 3.14 须选 **`>= 3.14.5`**（3.14.0–3.14.4 增量 GC 内存压力已在 3.14.5 回退分代 GC，见 [3.14 说明](https://docs.python.org/3/whatsnew/3.14.html)）。

  2. **导入后 GIL 核验**：不设 `-X gil` 或 `PYTHON_GIL`，按生产路径导入全部 C 扩展（含懒加载）后，要求无 GIL 的部署须断言 `not sys._is_gil_enabled()`；为 `True` 时排查导入警告与扩展版本（强开 `-X gil=0` 仅压制重开，不证明扩展线程安全）。

  3. **显式锁与每线程单事件循环**：内置容器内部锁 `ob_mutex` 仅保单操作，读改写（`d[k] += 1`）、TOCTOU 与共享迭代仍需 `threading.Lock`（[Thread Safety](https://docs.python.org/3/builtins/threadsafety.html)）；`Task / Future / asyncio.Queue` 非线程安全，须每线程独立事件循环并用 `run_coroutine_threadsafe()` / `call_soon_threadsafe()` 跨线程投递（[asyncio Threading](https://docs.python.org/3/library/asyncio-threading.html)）。

### 7. 按变更压力选择最小设计边界
基于 [kdnuggets-advanced-python-design-patterns-for-data-scientists](https://github.com/on195594/wiki/blob/68f121bad389376367334ae64197121cb08a20a8/raw/articles/kdnuggets-advanced-python-design-patterns-for-data-scientists.md)，引入抽象前先核对“什么在反复变、什么契约须稳定、新增何种失效”，以调用方更简单、更易独立测试为准：
1. **Strategy**：评分/验证分支增加 → 无状态优先传普通 callable，需绑定配置时再封装对象。
2. **Adapter**：异构库接口对齐 → 本地 `typing.Protocol` + 薄包装（`@runtime_checkable` 不验方法签名，形状一致不代表类别顺序或概率校准一致，见 [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries)）。
3. **Template Method**：同构流程防步骤漂移 → 基类固定 `run()`；步骤需自由组合时优先策略组合，且资源清理仍按第 2 节显式保障。
4. **Observer**：解耦训练/运行事件消费 → 显式回调列表配标量 `frozen` dataclass（注意 `frozen=True` 非深度不可变，含可变容器仍可被篡改；回调增多前须定顺序与异常隔离）。
5. **Command**：延后、排队或跨机执行请求 → 请求参数数据化交 `execute(runner)`（数据化不自动保证幂等、安全重试或环境/随机种子复现）。
6. **Facade**：简化多组件装配 → 薄任务入口委托子模块，严禁吞并业务校验与状态沦为新单体。
7. **Proxy**：昂贵资源惰性加载 → 首次访问实例化，须另行处理缓存失效、并发安全与加载失败。

`[推论]` 单一调用者若有真实资源生命周期或变更隔离需求仍可设窄边界，与 [software-engineering-laws-design](/concepts/software-engineering-laws/software-engineering-laws-design) 的 KISS/YAGNI 一致。

## AI Agent 落地矩阵与晋升检查清单

修改工作流或 Python 项目模板时，结合 [how-i-should-use-hermes-for-ai-coding-with-typed-boundaries](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries)（反熵 AI 编程工作流）、[agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering)、[dijkstra-ai-programming-formalization](/concepts/dijkstra-ai-programming-formalization)（形式化规约收敛）与 [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence)（分层代码审查）分别负责的边界逐项核验：

| 工程能力域 | 优先级与推荐落点 | 核心核验门禁（Promotion Gate） |
| :--- | :--- | :--- |
| **1. 大输入流式处理** | `P0` · 提取/摘要清单 | 峰值内存受控，禁用大文件全量读入列表；截断与抽取失败可逐源追溯 |
| **2. 递归严格类型（`S_strict`）** | `P0` · 工具包装 / 配置模板 | 嵌套模型继承 `strict=True, extra='forbid'` 基类；多工具启用判别器；模块级单例 `TypeAdapter` 且回显脱敏 |
| **3. 取消清理与背压（`C_cancel`）** | `P1` · 异步编排 / 运行时 | 禁吞 `CancelledError` 损坏状态机；电平触发下屏蔽异步释放；用 `Queue(maxsize)` 限制待执行内存 |
| **4. 测量优化与自由线程** | `P1` · CPU 多线程 `>= 3.14.5` | 先基准定位再单点优化；自由线程导入生产依赖后检查 GIL，共享可变态加锁且每线程单事件循环 |
| **5. 协议兼容与最小模式** | `P2` · 复用库 / 跨模块边界 | 仅在进入通用框架或存在明确变更压力时引入 Python 协议或薄模式，附带独立回归与 readback 证据 |

## 适用边界与非目标

原文教程中的加速倍数与数据科学示例未经本地运行复现，不充当 AI Agent 性能基准；本页不作语法教程维护，不强制所有内部代码引入 Pydantic 或默认切换自由线程解释器，亦不授权自动新增运行时依赖或修改现行生产配置。

## Relations

- refines: [hermes-ai-workflow-formalization-principles](/concepts/hermes-ai-workflow-formalization-principles)
- depends_on: [typed-ai-agent-boundaries](/concepts/typed-ai-agent-boundaries), [agent-self-validation-loops](/concepts/agent-self-validation-loops), [dijkstra-ai-programming-formalization](/concepts/dijkstra-ai-programming-formalization)
- related: [ai-code-review-governance-and-convergence](/concepts/ai-code-review-governance-and-convergence), [agentic-programming-system-engineering](/concepts/agentic-programming-system-engineering), [agent-context-engineering](/concepts/agent-context-engineering), [software-engineering-laws-planning](/concepts/software-engineering-laws/software-engineering-laws-planning), [software-engineering-laws-design](/concepts/software-engineering-laws/software-engineering-laws-design), [software-engineering-laws-scale](/concepts/software-engineering-laws/software-engineering-laws-scale), [production-agent-evaluation-baselines](/concepts/production-agent-evaluation-baselines), [ai-coding-agent-workflow-types](/concepts/ai-coding-agent-workflow-types), [how-i-should-use-hermes-for-ai-coding-with-typed-boundaries](/queries/how-i-should-use-hermes-for-ai-coding-with-typed-boundaries), [loop-engineering-hermes-agent-workflow](/concepts/loop-engineering-hermes-agent-workflow)

