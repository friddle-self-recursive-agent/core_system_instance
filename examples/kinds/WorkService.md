# WorkService 示例（最小合法实例·六面体）

来源：scheme.yaml `kind: WorkService` 注册项（global/workservices/<name>/workservice.yaml，作用域=Global）。

```yaml
apiVersion: core/v1
kind: WorkService
metadata:
  name: gitlab
  scope: global
spec:
  category: tool
  connector:                              # 连接面
    types: [git]
    mode: cli                             # cli|http|both（双通道同 op 语义）
    impl: {kind: tool, ref: ref/tool-gh}
    download: "pkg://gh"                  # image:// | git:// | pkg://
    scheme: {ops: [issue.list, issue.comment], params: {}}
    llmPrompt: "GitHub/GitLab 仓库操作工具。"
  observation:                            # 观测面（意图；数据在 MetricsInfo）
    metrics:
      - name: issueBacklog
        query: "issues(state=open)"
        thresholds: [{op: gt, limit: 50}]
  data:                                   # 数据面（Ref 解析权威之一）
    entities:
      - {name: issue, store: ref/gitlab-store, access: api}
  flows:
    - {name: issue-fix, stages: [triage, fix, verify]}
  runtime:                                # 运行状态观测面
    probes:
      - {httpGet: /healthz, period: 60s}
  tools:                                  # 工具与调用描述面（Ops 描述来源）
    - op: issue.list
      params: {state: string}
      idempotent: true
      undo: none
      rollback: {policy: never, type: code, description: "只读操作无需回滚"}
status:
  conditions: []                          # runtime 面探针回写
```

## 反例

```yaml
# ✗ connector.llmPrompt 缺失——必填（!string），准入拒绝
# ✗ download 写成裸 URL——词形限 image://|git://|pkg://
# ✗ rollback.description 缺省——四类回滚方式必须带文档描述
```
