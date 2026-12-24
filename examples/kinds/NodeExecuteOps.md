# NodeExecuteOps 示例（最小合法实例）

[NodeExecuteOps](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/NodeExecuteOps.md) 的 implementation.type 支持 builtin、generated、script、cli 和 bootstrap。下方给出内置和脚本两种写法。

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
  implementation:                         # 必填，实现类型须与配置一致
    type: builtin                         # builtin=随 core 编译（如 page-audit）
  ops: [audit.run, audit.report]          # 空=不限动作集
```

## 脚本实现

```yaml
apiVersion: core/v1
kind: NodeExecuteOps
metadata:
  name: check-input
  scope: global
spec:
  name: check-input
  implementation:
    type: script
    script:
      runtime: python3
      entry: main
      sandbox: worktree                   # worktree|tmpdir|host
      body: |
        print("input received")
```

## 反例

```yaml
# ✗ implementation.type: shell——未知类型，执行器拒绝
# ✗ schemeMode: required 且 schemeRef 缺省——checker 拒绝
```
