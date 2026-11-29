# Runtime — 文档管理内核落地（docs-lifecycle）

> 概念依据：core_design [concepts/docs.md](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/docs.md)、[rule/rule_doc.md](https://github.com/friddle-self-recursive-agent/core_system/blob/main/rule/rule_doc.md) R-DOC-11（2026-11-29 用户裁决）、concepts/doctype.md、engineering.md §4。本文只写机读落地口径与验收判据（R-DOC-5）；意图与规则在 core_system，此处不复制。

## 1. 注册面（Scheme `aspect: docs`）

- 单文件单 Scheme（R-DOC-8）：`core/schemes/scheme_docs.yaml` 一类一个注册项，导入多 Scheme 聚合文件落库时必拆单文件。
- DocType 注册项增字段（core_design concepts/doctype.md §3）：
  - `category`: `declared | runtime | audit`（固定，改=新版本走 Builtin 级准入）；
  - `exportDefault`: D 类 true、R/A 类 false（release 导出节点只取 true）；
  - `retention`: 仅 R/A 声明 `{after: terminal, idle: <dur>, policy: invalidate|archive|delete, keepRef: true}`；D 类省略且永不冷化。
- 首批类型归类表=core_design `doctypes/README.md` §4（D/R/A 三档与 Ref 的 R 类归属），**代码与配置不复制该表，运行时只读注册**。

## 2. 存储面

| 层 | 表族 | 职责 |
|---|---|---|
| 权威 | `docs` | D 类内容 + `resourceVersion` 乐观锁；单写者 |
| 运行态 | `rt_*` | R 类活体投影（state=active/terminal/archived、expiresAt），重启全量装载重建，与 perf-lint-baseline §2 一致 |
| 冷层 | `cold_*`（独立 sqlite） | R/A 终态项搬移，留 `ref/hash/digest/archivedAt/blobPointer`；与 docs 主线一致性域隔离（event.md 规则 21③ 方向性约束） |
| 索引 | `DocIndex` | 派生可重建；冷项只留摘要 + `ref+hash`，不进热 `CtxCache` |
| 账本 | `event_log` / `apply_log` / `cleanup_log` / 属性回整账 | 只增不删；A 类到期只冷存，查询面照常可见 |

- 冷层路径经装配旗标注入（如 `--cold-db`），真实路径不入公开仓（R-PUB-1/2）。
- `(kind, scope, name)` / `ref + hash` 全层统一，`Expand(ref)` 按需回原文；冷化幂等=水位无变化零动作。
- 多 cored 共库：写面归属唯一 + DB 轮询代际补跨进程通知（open-questions.md#docs 第 3 项未定前应禁用共库冷化/清理）。

## 3. 读面契约

```
List(kind, scope, selector?, cursor?, limit, rv?, temperature?)
  → { items: [投影（无 content）], nextCursor, highWaterRv, truncated }
```

- keyset 游标不透明，内部 `(sortKey, lastRv, scopePath, temperature)`；**禁用 OFFSET**。
- 一次对账/导出固定 `highWaterRv`，分页全程快照不漂移（P3）。
- 列表投影 SELECT 不取 `content` 列（perf-lint-baseline §1.2 ③已有口径）；正文 `Get(ref)`，冷层 `Expand(ref)`。
- 端点词形先占位、实现随行补记（perf-lint-baseline §2.4 范式）：读面扩展为 `GET /v1/docs` 的游标参数与 `GET /v1/docs/{ref}/expand`；未接线=显式 501/unbound，不静默降级为全量读。

## 4. 维护面（workflow 节点，非内核 if-else）

- **导出节点**（既有）：release 域 `connectops-docs` 的 `git-push` / `release-publish`，只取 `exportDefault: true`。
- **cleanup 节点**（本次新增）：读 DocType `retention` 声明执行 `invalidate` / `archive` / `delete` 三语义；删除前过活 ownerRef / D 类 `trace` 引用闸 + 权限闸（P7）+ 高危 dry-run 人确认；动作落 `cleanup_log`，失败在 run history 留痕。
- 三路清理（core_design concepts/docs.md §4.2）：中间产物（BugDoc/可行性表）验证 OK 直删；审计价值运行时产物（SessionLog/Proposal/DriftReport/审批）`archive`；A 类账本永不删除。

## 5. 验收判据（Verify 相位机械门）

1. Scheme `aspect: docs` 分册存在且每个 DocType 有 `category`/`exportDefault`；R/A 类有 `retention`，D 类无 `retention`。
2. `List` 响应含 `nextCursor`/`highWaterRv`，投影 SQL 不取 `content`；同一 `rv` 下翻页无重复/漏项。
3. 冷层为独立 sqlite 文件；冷项 `Expand(ref)` 可回原文；被活 ownerRef / D 类 `trace` 指向的终态项不被冷化。
4. cleanup 节点按 `policy` 产出对应动作，`cleanup_log` 有行；重复执行水位无变化=零新账（幂等）。
5. A 类账本无任何删除路径（code audit 扫描 delete 调用点）。
6. 多 cored 共库场景：单写者归属生效 + 代际通知可达；未满足=该项 unverified，不许 PASS。

## 6. 待定（不阻塞设计定稿）

冷层物理形态、`Expand` 回填热缓存策略、单写者/代际通知实现落点：见 core_design open-questions.md#docs。落地顺序按 core_design concepts/docs.md 规则 10 逐步验收，不一次性全量铺开。

终态制：本文档只展示最终结果，变更历史只在 git 历史（runtime/acceptance.md、git log）。
