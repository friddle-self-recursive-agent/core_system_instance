# DocumentDiff · 审查恢复检查的改动

下面是一份生成的待审说明示例。目标和运行标识用于回到实际差异。

```yaml
apiVersion: core/v1
kind: DocumentDiff
metadata:
  name: review-recovery-42
  scope: global
spec:
  target: ServiceDesc/delivery/release
  run: 42
  changed: 删除一项发布前检查
  verdict: 移除回滚证据要求可能放行未验证版本，建议补充等价检查后再审。
```

## 核对结果

检查 target 指向的对象与运行是否匹配。verdict 表示审查意见，正式的批准或拒绝应另查本次审批记录。

[概念和边界](https://github.com/friddle-self-recursive-agent/core_system/blob/main/concepts/DocumentDiff.md) · [字段声明](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/setup/default_scheme.yaml#L442-L453) · [实现](https://github.com/friddle-self-recursive-agent/core_system_workservice/blob/master/internal/approvaldiff/approvaldiff.go) · [示例目录](../README.md)
