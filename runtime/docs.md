# Docs — 文档管理内核（类别 / 温度 / 分页 / 冷化 / 清理）

> **机制内核**（2026-12-09 用户裁决）：文档管理机制的实现面文档，随实现放实例仓；声明面红线见 core_system rule/rule_doc.md（R-DOC-11）。

| 项 | 值 |
|---|---|
| K8s 对照 | —（存储分层与读面分页；类比 etcd 字节视图 + informer 本地缓存） |
| 形态 | 机制概念：DocType 注册字段 + 存储分层 + List 读面契约 + cleanup workflow 节点；不新增权威对象 |
| 作用域 | 全局（跨四层 scope 生效） |
| 状态 | 定稿（类别固定/温度动态；冷层独立 sqlite 且 ref 统一；R 类两路清理；A 类账本冷存不删） |

## 1. 定义

文档面会朝两个方向爆炸，必须分开治：

1. **条目数爆炸**（每次 apply / session / event 都产文档）→ 分页 + 冷化 + 清理；
2. **单篇体积爆炸**（大正文、会话轨迹、产物）→ 正文/产物走 storage-system 文件层，docs 表只留 `ref + hash + 摘要`（R-DOC-7）。

用一个机制解两个问题是反模式：**分页不解决大正文，冷化不解决大文件**。

内核给每份文档/对象两个**正交属性**：

- **类别（class）：按类型固定**，注册在 DocType（R-DOC-11）；
- **温度（temperature）：按状态动态**，由引擎按声明规则计算。

| 类别 | 全称 | 写者 | 权威与存储 | 导出 | 清理 |
|---|---|---|---|---|---|
| **D** | Declared（持久/声明） | 人经 Apply（上游系统亦经 Apply） | docs DB，权威 | release 节点导出 git（默认导出） | **永不自动清理**；删除走 Apply + 人审，级联 ownerRef |
| **R** | Runtime（运行时/可重建） | 引擎 / Agent / 会话 | `rt_*` 表（独立 sqlite），可重建 | `exportDefault: false` | 终态 + idle 后两路：中间产物直删 / 有审计价值者冷存 |
| **A** | Audit（审计账本） | 引擎自产 | `event_log` / `apply_log` / `cleanup_log` / 属性回整账 | 不导出 | **只增不删**；到期冷存，查询面照常可见 |

归类判据：

- D 回答"系统该是什么/怎么实现"——Goal/Desc/Rule/对象 YAML、ImplDoc/VerifyDoc 等持久设计文档；
- R 回答"系统刚才发生了什么/算出了什么"——BugDoc、SessionLog、PlanDoc、DriftReport、Proposal、Ref；
  - **Ref 形状是声明对象，生命周期是运行时**（TTL + 运行时随手入册），按 R 管；
- A 回答"谁在何时做过什么"——账本类，是事实不是投影，冷化只做物理分层。

**类别固定、温度动态**：类别写进 DocType 注册项，Agent 不参与分类、不得改类别（改类别=改注册，走 Builtin 级准入）；温度由引擎按 `retention` 声明机械判定。这是 P6（意图不可私改）在生命周期维度的延伸。

温度三档：

| 温度 | 判据 | 读面行为 |
|---|---|---|
| hot | 实际（未终态），或最近被 apply/read；L0/L1（importance ≥ 80）恒 hot | 进热索引与 `CtxCache` |
| warm | 已终态，但仍有活 ownerRef / D 类 `trace` 引用，或在可查窗口内 | 进索引摘要，正文按需展开 |
| cold | 终态 + 末次 apply/read 超过 `retention.idle` | 只留 `ref + hash + 摘要` 在 DocIndex，正文在冷层 |

## 2. 边界

**是**：类别注册、存储分层、List 游标契约、冷化判定、清理编排、清理账。

**不是**：

- 不是文档内容权威（D 类权威仍是 sqlite `docs DB`，见 R-DOC-7）；
- 不是索引/检索本体（DocIndex / `CtxCache` 是派生物，见 [context.md](context.md)）；
- 不是权限面（冷数据读取同样过 P7 权限域，冷层不是 bypass）；
- 不替任何概念定义意图（分类只决定存哪、怎么读、何时清，不改任何 Spec）。

## 3. 结构

### 3.1 DocType 注册字段（Scheme `aspect: docs`，一文件一 Scheme，R-DOC-8）

```yaml
apiVersion: doc.core/v1
kind: DocType
metadata: {name: SessionLog}
spec:
  appliesTo: {kinds: [ServiceInstance]}
  category: runtime          # declared | runtime | audit（固定；改=新版本）
  exportDefault: false       # D 类=true；R/A 类=false；导出只取 true 的类
  retention:                 # 仅 R/A 声明；D 类省略（永不冷化）
    after: terminal          # 仅终态项进入判定
    idle: 30d                # 末次 apply/read 后经过时长
    policy: archive          # invalidate | archive | delete
    keepRef: true            # ref+hash+摘要留在 DocIndex，保证可展开
  writers: [agent]
```

### 3.2 存储分层

```
docs          (kind, scope, name, rv, category=declared, content, …)      权威，单写者
rt_*          (kind, scope, name, rv, state=active|terminal|archived, …)  运行态投影，可重建
cold_*        (ref, hash, digest, archivedAt, blobPointer, …)             冷层，独立 sqlite
DocIndex      (ref, sha, chunk, summary, tags, importance, …)             派生，可重建
event_log / apply_log / cleanup_log / 属性回整账                           只增审计
```

**冷层独立 sqlite**（对齐 [event.md](event.md) 规则 21③：builtin 侧持久化永远不进主线一致性域），与 docs 库不共写事务；**ref 空间统一**——同一 `(kind, scope, name)` 或 `ref + hash` 全层通用，`Expand(ref)` 按需回原文，复用 [context.md](context.md) 的 chunk→原文展开机制。

### 3.3 List 读面契约

```
List(kind, scope, selector?, cursor?, limit, rv?, temperature?)
  → { items: [投影（不含 content）], nextCursor, highWaterRv, truncated }
```

- **keyset 游标**：不透明 token，内部 `(sortKey, lastRv, scopePath, temperature)`；**不用 OFFSET**——level-triggered 下随时有新写入，OFFSET 会漂移、重复、漏项。
- **水位快照**：一次对账/导出/索引重建固定一个 `highWaterRv`，分页全程不漂移，否则 P3 的"全量对账"会拿到撕裂视图。
- **投影不带正文**：列表只出索引字段；正文走 `Get(ref)`，冷层走 `Expand(ref)`。
- 检索面走 DocIndex 候选 + `takeBudget`（[context.md](context.md) 规则 4），分页不是"读完全量再切 N 条"。

## 4. 生命周期

```
写：Apply → 权限系统 → 分类路由（D→docs DB / R→rt_* / A→账本）
读：List(cursor, rv, temperature) → DocIndex（候选+摘要） → Get / Expand（冷层按需）
维：水位增量索引 → 冷化判定 → cleanup workflow 节点 → 清理账
```

### 4.1 冷化

1. 只对 R/A 类的**终态项**生效；D 类永不冷（L0/L1 宪法保底 95 不能被物理埋掉）。
2. 冷化动作 = 搬冷层 + 留摘要 + 标 `archived`；**水位无变化零动作**（幂等，同 R-DOC-7 release 导出节点）。
3. **冷化 ≠ 删指针**：仍被活 ownerRef / D 类 `trace` 指向的对象，冷层必须可解析，否则 [R-DOC-9](../rule/rule_doc.md) 的 stale link 检测会误判成孤儿。
4. A 类账本到期**只冷存不删**；查询面照常可见，物理分层对上层透明（event.md 规则 4 的 30d / critical 1y 保留期是判据来源）。

### 4.2 清理：R 类两路，A 类不删

| 路线 | 对象 | 处置 |
|---|---|---|
| 中间产物 | BugDoc、可行性表（R-DOC-10） | 验证 OK 后直接删条目/整文档；历史查 git，不留永久登记表 |
| 有审计价值 | SessionLog、Proposal、DriftReport、审批记录 | `archive` 冷存；保留期后按 `retention.policy` 处置 |
| 审计账本 | A 类全部（`event_log` / `apply_log` / `cleanup_log` / 属性回整账） | 冷存，永不删除 |

三种清理语义严格分开：

1. `invalidate`：标失效留壳（可查"曾经有过"）；
2. `archive`：搬冷层，可恢复；
3. `delete`：真删，按 ownerRef 级联子对象。

删除前闸：① 仍有活引用或被 D 类 `trace` 指向 → 拒删；② 过权限域（P7）；③ 高危类 dry-run 出清单人确认。

**编排方式**：cleanup 是 **workflow 节点**，读 DocType 的 `retention` 声明执行，**绝不在 Go 代码中写死类型判断**——沿用 R-DOC-7 把导出改成 release workflow 节点的口径。每次动作落 `cleanup_log`（对象、理由、rv、policy、触发 run），失败在 run history 留痕，不静默。

## 5. 与其他概念的关系

| 概念 | 关系 |
|---|---|
| DocType / Scheme | 类别与保留策略注册在 DocType（`aspect: docs` 分册）；未注册类别的对象拒绝入库 |
| Apply / 权限系统 | 唯一写路径 + 分类路由；D 类删除走 Apply+人审；冷层读取同受 P7 裁剪 |
| R-DOC-7 导出 | 导出与清理同范式：workflow 节点 + 水位幂等；导出只取 `exportDefault: true` |
| Context / DocIndex | 索引是派生；冷项只留摘要+ref+hash，展开走同一检索机制 |
| Event / 关注报告 | A 类账本与实际待办分离（event.md 规则 20）：历史条数不得当待办计数 |
| Revision | `resourceVersion` 既是乐观锁也是分页游标的水位来源；删除后账本仍在 |
| storage-system | 大正文/产物落文件层，docs 只留 ref+hash；冷层 sqlite 亦属文件层 |

## 6. 设计规则

1. **类别固定、温度动态**：类别由 DocType 注册，Agent 不分类、不改类别；温度由 `retention` 机械判定。
2. **两种爆炸分开治**：条目数靠分页+冷化+清理；单篇体积靠文件层 + ref/hash/摘要。
3. **keyset 游标 + 水位快照**：分页不用 OFFSET；一次对账/导出固定 `highWaterRv`，不产生撕裂视图。
4. **列表不带正文**：List 只出投影；`Get(ref)` / `Expand(ref)` 按需拉全文。
5. **冷层独立 sqlite、ref 统一**：与 docs 主线一致性域隔离；冷化幂等（水位无变化零动作），不产生悬空引用。
6. **清理是 workflow 节点**：`invalidate` / `archive` / `delete` 三语义分立，读声明不写死类型；动作落 `cleanup_log`，失败可见。
7. **R 两路清理、A 冷存不删**：中间产物直删；审计价值运行时产物冷存；审计账本永不删除。
8. **五条不变量**：P2 运行时不进权威写路径；P3 冷化/分页后仍能全量对账；P4 维护操作幂等；P6 R/A 不改 D 的 Spec；P7 冷数据读同样过权限域。
9. **单写者 + 跨进程代际通知**：多 cored 共库时写面归属唯一；变更通知用 DB 轮询代际补齐，防分页快照与冷化水位打架。
10. **落地顺序**：① 注册字段+lint → ② 分库+游标 → ③ 冷化+Expand → ④ cleanup 节点+清理账 → ⑤ 索引按水位增量、冷数据不进热索引；每步独立可验。

- 终态制：本文档只展示最终结果，变更历史只在 git 历史（[rule.md](../rule/rule.md)）。

## 7. 可行性分析

| 风险 | 等级 | 说明 | 缓解 |
|---|---|---|---|
| 分页水位漂移 | ⚠️ 中 | 分页期间有新写入 → 对账拿到重复/漏项 | keyset 游标 + 固定 `highWaterRv` 快照 |
| 冷化误判实际 | ⚠️ 中 | 有活引用的终态项被搬走，`trace` 检测误判孤儿 | `after: terminal` + 活 ownerRef/trace 闸 + 保留 ref+hash 摘要 |
| 清理误删 | ⚠️ 中 | 删掉仍被引用或有审计价值的运行时产物 | 引用闸 + 权限闸 + dry-run + 三语义分立（优先 invalidate/archive） |
| 冷层膨胀 | ⚠️ 低 | 冷存只增不减，最终占满磁盘 | A 类保留期 30d/critical 1y；R 类两路清理；冷层体积观测 |
| 跨进程写竞争 | ⚠️ 中 | 多 cored 共库时冷化水位与分页快照打架 | 单写者归属 + DB 轮询代际通知（open-questions#storage 跟进） |
| 大正文绕过分页 | ⚠️ 低 | 列表不取正文但单文档巨大 | 正文/产物走 storage-system 文件层，docs 只留 ref+hash+摘要 |

**结论：可行。分类固定把语义判断从运行时移走，分页/冷化/清理全部按水位机械驱动，与 P2–P7 不变量相容。**

## 8. 待决问题

见 [open-questions.md#docs](../open-questions.md)（冷层物理形态、Expand 缓存策略、单写者落点）。
