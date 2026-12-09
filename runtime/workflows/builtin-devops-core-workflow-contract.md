---
name: builtin-devops-core-workflow-contract
docType: WorkflowDesign
scope: devops
ownerRefs: [{kind: Workflow, name: builtin-devops-core}]
tags: [domain:devops, workflow:builtin-devops-core, contract:decl, audit:20261129]
---
# builtin-devops-core 声明面契约（阶段 2 + 阶段 3）

> 状态：声明面权威；按定稿设计 `devops-service-design.md` §2.1/§2.2/§3 落位。
> 权威 YAML：`I/examples/workflows/builtin-devops-core.yaml`（本契约只描述，不覆盖设计文档）。
> 机制对齐：D/core/scheme.yaml（Workflow/unit/agentJudge/approvalGate/Escalate dedup）、
> `workflow.ValidateDecl`（W/internal/workflow/validate_decl.go）、`scheme.ValidateDoc`（CORE_DOCS_ROOT 对账）。

## 1. 定位与层级

- kind=Workflow，name=builtin-devops-core，metadata.scope=devops，`labels.domain=devops`。
- 层级 builtin-default：`enabled: true`（devops 域出厂默认开启，可关）、`immutableNodes: false`（节点可配，不默认锁死）、`undeletable: true`。
- services.involved=[devops]（scope-service=devops，scopeRole=scope-agent→`agent/devops-agent`），mode=act。
- 执行单元只用既有词形：`connectops|agent|service|gate`；`event-bind`/`approval-gate`/`finish` 均为 **unit=gate 控制节点**，非新 unit、非新审批机制（对应设计 §2.1「event-bind 不是新 unit」）。

## 2. 入口（entryEvents / 阶段 3 inspection-hang 接入）

`spec.triggers.events.types` 与 `entryPoints[].events`、`logSource.events` 同集：

| 事件 | 来源/说明 |
|---|---|
| inspection-hang | scope=devops；EventBind 指向本 workflow 首个 gate（`event-bind`）→ agent-judge |
| ServiceAbnormal | 服务异常（scope=devops） |
| MetricThreshold | 阈值桥自产，dedup=`<metric>:<window>` |
| ReconcileTick | 定时巡检底层节拍（tier=infra） |
| SrePageRequested | SRE 页面请求（scope=devops） |

inspection-hang 专用声明（`spec.inspectionHang`）：

- `scope: devops` —— 目标词形：事件 scope 从 global 改为 devops；event.metadata.scope ∈ agent.spec.eventScopes 强制校验。
- `gracePeriod: 10m` + `graceFrom: cored-ready` —— 以 cored ready（重启完成）时刻起算，10min 内 session 未拉起不判异常（避开正常拉起，与 #90/#82 同一时钟）。
- `dedup: "<workflow>:<reason>"` —— 与 scheme.yaml:423 Escalate dedup 契约同语义键：同因刷新不新建 run；`payloadRunIds: true` 表示 run 号进 payload 列表。
- `target: agent-judge` —— EventBind 落点=agent-judge 控制节点。

## 3. A/B 双路拓扑（设计 §2.1）

```
event-bind(gate, 5 entryEvents) ──→ agent-judge(op=judge-devops, globalRuleRefs=[rule/issue-judge])
       ├─ [proposal/worth_fixing] → Planning(/proposal) → AwaitingApproval(approval-gate)
       │        └─ ApprovalGranted → Executing(developer-system) → Verifying(verify)
       │             → Deploying(deploy-system) → Reporting(finish)
       │        └─ ApprovalRejected → Failed
       ├─ [up] → Upgrading(service-up) → Watching(watch)
       │        ├─ watch-ok（连续 3 次采样全 ok）→ Reporting(finish)
       │        ├─ watch-fail → Analyzing（回灌 judge，maxRounds=3）
       │        └─ escalate（3 轮到顶）→ Failed（onEscalate: pause + dedup=<workflow>:<reason>）
       ├─ [close|blacklist|bind|ignore] → Reporting(finish)
       └─ 交叉：branches.cross=true, maxParallel=2, order=[proposal, up]（judge 可同时含两分支）
```

- **A 路**：提案必经审批闸，不直接落库。`approval-gate` 复用 `core-system-developer-loop.yaml:94` 同名闸
  （AwaitingApproval，`ApprovalGranted→Planning`）与 scheme.yaml:527 approvalGate adapter（human/agent/auto + fallback）；
  `reuseRef` 为声明面标注，非新建节点。developer-system/deploy-system 两节点同为 `unit=service`（内部 agent 执行，
  contextPassing 必传上一轮详细上下文，permissionRole 随文档授予）。
- **B 路**：`service-up`（unit=service，service=devops，默认内置 agent 拉服务）→ `watch`（samples=3、interval=1m、allOk=finish）。
  失败回灌 judge 最多 3 轮（`params.maxRounds=3`）后 Escalate；`onFailed` 由既有 backoff/rollbackPolicy 承接。
- **gate 零新词形**：`event-bind`/`approval-gate`/`finish` 均为 unit=gate，不新增 unit 词形。

## 4. agent-judge 输出扩展（目标词形声明，非已接线）

`spec.agentJudgeAdapter`（YAML 中仅为**目标词形声明**）对齐设计 §2.2：

- `llm.prompt.system` / `userTemplate` / `ruleRefs: [rule/issue-judge]` / `fewShot`（可配置提示词，不再是硬编码字面量）。
- `outputs: []{id, kind, to}`：`worth_fixing|ignore|proposal|up|close|blacklist|bind`，每条带声明式路由 `to`。
- `branches: {cross: true, maxParallel: 2, order: [proposal, up]}`；`maxRounds: 3`；`outputsLegacy: [worth_fixing, ignore]`；
  `attachments: [{kind: Metric, field: metrics}, {kind: Issue, field: issue}]`。

节点 `agent-judge` 上同步落 `op: judge-devops`、`globalRuleRefs: [rule/issue-judge]`、扩展 `outputs` 与 `params`；
迁移表的 judge 分支边与 `outputs[].to` 同源（可机械对账）。

## 5. 验证与准入

- `workflow.ValidateDecl`：`phases` 声明完整；所有 `transitions.from/to ∈ phases`（`Failed` 为 F-04 终点豁免）；
  节点 `phase ∈ phases`；unit 全在既有词集；service 节点均带 `service`；`entryPoints.node ∈ nodeSet` 且 events 非空；
  `approval.mode=agent` 合法。
- `scheme.ValidateDoc`（CORE_DOCS_ROOT=I/examples/workflows）：kind=Workflow 在册；spec 各声明段形状合规。
- 实测命令（W 仓且 Go 在 PATH）：

```bash
cd W/web && npm test   # 本波未改 web；仅作全仓回归可选
export PATH=<GO_BIN>:$PATH
CORE_SYSTEM_SCHEME=D/core/scheme.yaml \
CORE_DOCS_ROOT=I/examples/workflows \
  go test ./internal/scheme/... ./internal/workflow/... -count=1
```

实测结果：`internal/scheme`、`internal/workflow` 均 ok；新文件单独隔离目录跑 `TestAuthoritativeWorkflowDeclsPass` 亦 PASS。

## 6. 前置依赖（未接线项，须随 scheme/实现修订补 implementation）

1. **judge scheme 扩展**：D/core/scheme.yaml:531 `agentJudge` adapter 仍为旧形
   `{unit, llm:{provider,model,tier}, globalRuleRefs, criteria, outputs:[worth_fixing,ignore]}`；
   需扩 `llm.prompt.system/ruleRefs/userTemplate/fewShot`、`outputs[]{id,kind,to}`、`branches`、`maxRounds`、`attachments`。
2. **runner.go 硬编码**：W/internal/approvaldiff/runner.go:136 system prompt 与 fix|defer 输出 schema 需改为读
   `llm.prompt.system` + `ruleRefs` 注入，并把输出 schema 扩到 proposal/up/close/blacklist/bind；
3. **事件词注册**：scheme.eventTypes 当前无 `inspection-hang`/`ServiceAbnormal`/`SrePageRequested` 三词
   （`MetricThreshold`/`ReconcileTick` 已注册）。`ValidateDecl(raw, sch)` 传真实 scheme 时第 ⑤ 项会拒未注册事件词；
   现有权威测试用 `ValidateDecl(raw, nil)` 故通过。随 scheme.yaml 修订补注册 + dispatch 行
   （inspection-hang 的 scope 由 global 改 devops）。
4. **builtin 注册**：scheme.yaml:527 `runtime.workflows.builtin=[core-system-developer-loop, default-task]` 尚未含
   builtin-devops-core；`builtinSet` 同步。随 scheme.yaml 修订注册。
5. **developer-loop 闸复用**：A 路 `approval-gate` 复用现成闸而非新建，本 YAML 仅以 `reuseRef` 标注；
   运行期引用解析/嵌套 run 的 `entryNode` 接线随 developer-loop 修订确认。
6. **前端配置面板**：workflow-config 的 agent-judge 配置面板（绑 agent、模型、提示词、输出分支）属 web 实现面，
   本波未改；声明面已备齐目标词形。

> 本契约只描述声明面与前置缺口，不宣称 judge 判定、prompt 注入、事件注册或闸复用已在代码实现。
