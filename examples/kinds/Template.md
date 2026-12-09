# Template 示例（最小合法实例）

来源：scheme.yaml `kind: Template` 注册项（统一模具×五层 appliesTo）。

```yaml
apiVersion: core/v1
kind: Template
metadata:
  name: tpl-go-web-service
  scope: global
spec:
  appliesTo: workservice   # workservice|servicedesc|serviceinstance|workspace|workflow
  provides:
    capabilities: [http-server]
    category: business
  requires:                                 # 要求集——禁止实际地址
    images: [{name: app, source: "registry.cn/example/app", digest: "sha256:abc123"}]
    storage: {kind: oss, size: 10Gi, speed: warm}
    ports: [8080]
  mold:                                     # 层特有骨架（workservice=六面体）
    connector: {types: [http], mode: http}
    tools: [{op: healthz, idempotent: true, undo: none,
             rollback: {policy: never, type: code, description: "只读"}}]
  install:
    - action: pull-image                    # digest 必填；幂等；三段 undo
  postInstall:
    - action: register-workservice          # 产出六面体骨架
  asks:                                     # resolver 解析不了的才问（必带缺省；R-UX-1）
    - {field: domain, question: "对外域名？", kind: string, default: svc.internal}
  chain: [servicedesc, serviceinstance]     # 实例化下探层序
```

## 反例

```yaml
# ✗ requires.images[].digest 缺失——install 层 digest 必填
# ✗ requires.storage 写实际地址 nas://10.x——要求集禁实际地址（Ref 语义）
# ✗ asks 缺 default——resolver 解析不了的才问且必带缺省/示例（R-UX-1）
```
