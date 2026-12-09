# Ref 示例（最小合法实例）

来源：scheme.yaml `kind: Ref` 注册项（声明式逻辑引用）。

```yaml
apiVersion: core/v1
kind: Ref
metadata:
  name: ref-metrics-store
  scope: global
spec:
  resolve:
    system: ref/system-metrics            # 必填（ref!）
    type: service                         # code|doc|url|resource|service
    params: {query: errorRate, window: 5m}
  purpose: "ServiceInstance metricsInfo.store 权威解析"
  ttl: 30m
status:                                   # 解析器回写
  lastResolution:
    at: "2026-12-06T08:00:00Z"
    by: resolver
    value: "prometheus.prod:9090"
    cacheTtl: 30m
```

## 反例

```yaml
# ✗ resolve.params 里写物理地址 <host>:9090——spec 禁物理地址（解析链 ≤2）
# ✗ resolve.system 缺失——必填（ref! 后缀，checker）
# ✗ 无 owner（metadata 缺归属）——owner 必挂（Ref 规则）
```
