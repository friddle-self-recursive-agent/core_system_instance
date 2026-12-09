# NodeExecuteOps 示例（最小合法实例）

来源：scheme.yaml `kind: NodeExecuteOps` 注册项（concepts/node-execute.md v2 三型）。

```yaml
apiVersion: core/v1
kind: NodeExecuteOps
metadata:
  name: page-audit
  scope: global
spec:
  name: page-audit                        # 必填（节点按名寻址）
  schemeMode: optional                    # required|optional|skip；required 必带 schemeRef
  schemeRef: verify-report/builtin-verify-report
  implementation:                         # 必填，三型闭合集
    type: builtin                         # builtin=随 core 编译（如 page-audit）
    generated: {}                         # builtin 型时 generated/script 段缺省
  ops: [audit.run, audit.report]          # 空=不限动作集
```

script 型变体：

```yaml
apiVersion: core/v1
kind: NodeExecuteOps
metadata:
  name: db-vacuum
  scope: global
spec:
  name: db-vacuum
  implementation:
    type: script
    script:
      runtime: python3
      entry: main
      sandbox: worktree                   # worktree|tmpdir|host
      body: |
        print("vacuum done")
```

## 反例

```yaml
# ✗ implementation.type: shell——builtin|generated|script 闭合集外，apply 拒绝
# ✗ schemeMode: required 且 schemeRef 缺省——checker 拒绝
```
