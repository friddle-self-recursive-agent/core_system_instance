---
name: architecture-and-runtime-bugs
docType: VerifyDoc
scope: core_system
ownerRefs: [{kind: ServiceDesc, name: core_system}]
---
# 系统回归检查

每个检查项描述可重复验证的系统行为。运行时报告按检查编号关联证据、目标版本和结果。未执行的检查记录为未验证。

- **`B1`（三段式 Session 闭环）**：第一段包含基础命令+目录 Index+近期相关 Session 检索，第三段由 `SessionClosed` 异步触发且不阻塞主会话返回。
- **`B2`（0–100 标度统一）**：`lint/metadatainfo.sh` 全绿；文档、事件、亲和矩阵与 `/v1/context/relevance` 分值全在 `0–100`。
- **`B3`（会话自复用与缓存双可调）**：多轮对话复用同一 Session 保 Prefix KV Cache；`CtxCache` 容量与 `takeBudget` 动态调整生效。
- **`B4`（按 Tag 细粒度触发缓存）**：任务命中已缓存 Tag 时直接触发 `TagCtxShard[tagType:tag]`，第一段仅差量侦察未命中 Tag。
- **`B5`（按相关性阈值抑制重建）**：引用版本变化时直接依赖项失效并重建。相关性阈值只决定间接关联的预热顺序。
- **`B6`（防刷分 + 人类评论因子 + 独立 Agent 裁决）**：同质高相关任务经 $w_{\text{div}}$ 折扣不刷高全局 `importance`；L0 保底 $\ge 95$；UI `humanScore` 可评；演化草案未经独立 Judge Agent 审核不入库。
- **`B7`（业务系统双 `cored` 与账本/事件分离）**：业务系统独立 `cored` 运行；控制面 `event_log` 仅收系统级/报警/对账失败三类事件，零逐笔财务流水。
- **`B8`（单文件单 Scheme 与代码触发边界）**：`lint/single-scheme.sh` 全绿；改已支持 Scheme 值免改代码，改契约触发代码构建。
- **`B9`（SQLite 默认权威与定时 Git 导出）**：root `cored` 默认挂载 SQLite `docs DB`（无 `--docs-backend git`），定时导出 Git 工作树与侧车幂等可推。
- **`B10`（底层 `Heartbeat` 默认隐藏与 Event/Agent Scope 隔离）**：`Heartbeat` / `ReconcileTick` 等 `tier: infra` 事件默认 `visibility: default-hidden` 不出现在默认事件流/关注报告/第一段侦察；Event 必带 `metadata.scope`，且越出 `agent.spec.eventScopes` 的事件被派发/消费闸门禁拦截截。
- **`B11`（`ServiceDesc` ↔ `ServiceInstance` 1:N `[metadata 关联]` 追踪）**：`ImplDoc` / `VerifyDoc` 的 `trace.implements` / `verifies` 在 `DocIndex` 与 `.md.metadatainfo` 中正确反向聚合为设计文档的 `trace.implemented_by`（1 对 N）；上游设计 `resourceVersion` 推进时自动将下游 N 篇实现文档标为 `stale`。
- **`B12`（回滚策略、四分类与回滚文档描述）**：`WorkService.tools` 与 `TaskScheme.steps` 支持 `rollback: {policy: never|auto|ask|optional, type: irreversible|code|agent|human, description, docRef?}`；凡需回滚的操作必带文档描述并按 `irreversible / code / agent / human` 正确分派。
- **`B13`（并发冲突任务在 Apply 关口拦截并直接询问）**：两个同时改同一对象的任务在 `Apply` 关口（乐观锁 `409`）被拦截；第二个任务检测到与第一个任务冲突时，直接触发询问「暂停第一个任务（`pause-first`）还是放弃当前任务（`abort-current`）」。
- **`B14`（外部系统 `trustLevel` 与 Workflow 级 `trustGate` 内容检验）**：内部系统默认 `trustLevel: trusted`；标记 `trustLevel: external` 的 `Provider` / `ConnectorOps` 返回内容进入 Workflow 时，按 Workflow 级可配置的 `trustGate`（`mode: code | agent`）执行内容校验。
