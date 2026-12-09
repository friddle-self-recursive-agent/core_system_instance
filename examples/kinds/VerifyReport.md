# VerifyReport 示例（最小合法实例）

来源：scheme.yaml `kind: VerifyReport` 注册项（模板缺省 builtin-verify-report）。

```yaml
apiVersion: core/v1
kind: VerifyReport
metadata:
  name: verify-report-run42
  scope: global
spec:
  run: 42                                 # 幂等锚 verify-report-run42
  target: "site: console 审计（5 页面）"
  template: verify-report/builtin-verify-report
  pages:
    - route: /overview
      screenshot: evidence/overview.png   # 引用路径，不内嵌大对象
      verdict: ok                         # ok|fail|evidence_missing|design_missing
    - route: /workflows
      screenshot: evidence/workflows.png
      verdict: fail
      findings:
        - dimension: ux
          severity: P1                    # P0|P1|P2 闭合
          what: "暂停按钮无确认二次提示"
          evidence: "evidence/workflows-pause.png"
          designRef: core_system_instance:runtime/workflow.md#审批
          acceptance: "高危操作需二次确认"
  summary: {pages: 5, ok: 4, fail: 1, p0: 0, p1: 1, p2: 0}   # 与 pages 同源计数
status: {}
```

## 反例

```yaml
# ✗ verdict: pass——闭合集外，apply 拒绝
# ✗ severity: high——只收 P0|P1|P2
# ✗ summary.ok 与 pages 明细不符——同源纪律违反
```
