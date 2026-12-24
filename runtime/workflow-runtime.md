# Workflow 如何选择和执行迁移表

[概念](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/workflow.md) → [内联字段](../schemes/Workflow.yaml) → [入口](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/start_run.go) → [查表](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/run.go)

## 先确定本次使用的图

1. `startAnchor` 解析路由、内置表和别名。default-task 的 ChatTaskSubmitted 使用专用序列。simple-shot 的手动 ProjectGuideSubmitted 路径会增加分析与审批。
2. `resolveStartPlan` 核对安装范围、对象和绑定。`applyStartSpec` 对非特殊的内置流程，只有对象允许修改拓扑且相位、边都非空时，才将来源切到对象。对象来源按提供的相位和边装配。文档入口还要满足筛选条件。
3. [Go 注册表](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/workflow.go)中的 MaterializeTransitions 将给定序列物化为相邻 advance 边，并为 AwaitingApproval 补 ApprovalGranted 与 ApprovalRejected。部分内置表有专用分支。对象的显式边可以跨相位，不能根据 YAML 排列猜测下一步。
4. `stepByTable` 按 from 和 on 查表。未命中时不推进。检查 Run 中的来源、触发事件、当前相位、等待原因、派发和回执。审批、重试、汇聚与恢复不会因文档变化而自动发生。

## 按本次派发交接

```yaml
# 节点片段
phases:
  - name: prepare
    phase: Preparing
    unit: nodeExecute
    outputs: [workspace]
  - name: build
    phase: Building
    unit: connectops
    contextPassing: {fields: [base]}
transitions:
  - {from: Preparing, 'on': advance, to: Building, bind: {base: workspace}}
  - {from: Preparing, 'on': blocked, to: Failed}
```

示例省略操作引用和其余边。bind 的键是目标输入，值是来源输出。当前显式绑定适用于 connectops、nodeExecute 和使用 ConnectorOps 的 agent。接收方只取此次派发的结果，缺失时不能继续。未声明 bind 的流程沿用原来的输入机制。

## 可插拔契约的适用范围

[Registry 和 NodeAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/adapter.go) 按标识注册实现。Compile 将特定类型的 spec 编译为 Action，Decode 将可信桥接层回执转为 Decision 和 Outputs。标识为空、重复注册、缺失实现或端口不匹配都应在检查阶段暴露。新增类型须同时提供设计、类型声明、适配器和通过与拒绝用例。在线派发还需要对应运行时支持。

| unit | 职责 | 定义 | 实现 |
| --- | --- | --- | --- |
| [gate](workflow-nodes/gate.md) | 等待信号、审批或记录终点 | [GateNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/gate.yaml) | [GateAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/gate.go) |
| [connectops](workflow-nodes/connectops.md) | 调用连接器上的操作 | [ConnectOpsNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/connectops.yaml) | [ConnectOpsAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/connectops.go) |
| [nodeExecute](workflow-nodes/node-execute.md) | 执行 NodeExecuteOps 声明的操作 | [NodeExecuteNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/node-execute.yaml) | [NodeExecuteAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/node_execute.go) |
| [agent](workflow-nodes/agent.md) | 由 Agent 执行工作方案 | [AgentNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/agent.yaml) | [AgentAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/agent.go) |
| [service](workflow-nodes/service.md) | 调用服务操作或接收作业回执 | [ServiceNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/service.yaml) | [ServiceAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/service.go) |
| [workflow](workflow-nodes/subworkflow.md) | 启动并汇聚子流程 | [SubWorkflowNode](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/subworkflow.yaml) | [SubWorkflowAdapter](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/subworkflow.go) |

在代码仓执行以下命令，检查[严格图](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/schemes/workflow.yaml)的节点引用、端口、路由、终点和可达性。命令仅做离线校验。

```sh
D=internal/workflowcontract
go run ./cmd/corectl workflow check "$D" "$D/examples/nodes.yaml" "$D/examples/feedback.yaml"
go run ./cmd/corectl workflow check "$D" "$D/examples/nodes.yaml" "$D/examples/delivery.yaml"
```

[逐流程相位表](workflow.md) · [交接记录](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflowcontract/docs/handoff.md)

## 复用一个已保存节点

[节点展开代码](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/workflow/node_ref.go)读取内联 phases 中的引用，校验作用域、读取权限、设计依据和当前 resourceVersion。例如，来源节点已声明 advance 与 blocked 两个出口。

```yaml
phases:
  - {name: audit, phase: Checking, nodeRef: 'Workflow/global/library#check', nodeRevision: 3}
  - Reporting
  - Halted
transitions:
  - {from: Checking, 'on': advance, to: Reporting}
  - {from: Checking, 'on': blocked, to: Halted}
```

引用点只允许 name、phase、nodeRef、nodeRevision。消费方为所有出口接线，并对需要传递的输出显式绑定。版本不符时拒绝。通过后保存 originNodeRef、originNodeRevision、originDesignRef 与节点快照，跟随新版本须重新提交。该功能复用单个节点。workflow 单元则创建子运行。

离线严格图的六个适配器使用 [strict_gen.go](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/schemelib/strict_gen.go) 生成的类型。远程回执按派发轮次归档，收到会话编号只证明开始建立关联。执行结果、报告与验收证据独立保存。见[运行时边界](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/docs/runtime-boundary.md)。
