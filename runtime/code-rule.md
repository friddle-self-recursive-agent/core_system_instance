---
name: runtime-code-rule
docType: ImplDoc
scope: core_system/default
ownerRefs: [{kind: ServiceInstance, name: core_system/default}]
labels: {tier: runtime}
---
# Runtime — 代码规范（code-rule）

> 声明面红线=core_system `rule/rule_eng.md`（R-ENG-1..22）。本文是实现侧执行细则，覆盖本仓所辖代码（cored/plugin/console，本体 build 于 workservice 仓）。实现变动→本文先改→代码随动。

## 1. 分支与并发（R-ENG-6/8）

- 分支一律 `agent/<name>` 前缀；worktree 放 `worktrees/<repo>/<branch-slug>`，不放 /tmp、不放仓库内；合并后立即删 worktree。
- 临时文件/验证产物默认部署侧 `tmp/`，永不入库；长期验收证据走 `acceptance/<主题>/` 例外层。
- 单文件 ≤800 行（R-ENG-7 硬红线，`tools/docs-lint/max-file-lines.sh` 回潮即红）；文档侧车随 R-DOC-6。

## 2. Go（cored/workservice）

1. **包职责单一**：`internal/{scheme,apiserver,apply,workflow,...}` 一包一职；超限拆文件不拆抽象。
2. **scheme 改动先 parse 后提交**：scheme.yaml 是 live 读面，改行必须 parse 验证再 push（装配死=apiserver 不监听，stderr 黑洞看不到死因——2026-12 实证教训）。
3. **投影≠账本**：任何判定以账目/存储为扫描基，内存投影只做加速；「投影 count=0」不等于「没有」。
4. **幂等优先**：写路径先想幂等锚（dedupKey/plan-run<N>/同名查重）；状态迁移表驱动，落点=查表非 if 链。
5. **错误三件套**：包装上下文（%w）、留痕（event/log）、可判定（错误词与 scheme 事件词同源）；禁吞错误返回 nil。
6. **事件不丢**：already-running 时 pending 持久化 + 循环退出自动启动；dedup 窗口聚合不跨原因。

## 3. TypeScript/JS（plugin/console）

1. 按「模块/屏」拆；统一 library：marked+dompurify / js-yaml / diff / fast-json-patch / coder/websocket；自写解析器一律迁移。
2. XSS 硬门：渲染必过 dompurify，禁裸 innerHTML（R-UX-4）。
3. 对象级缓存按 resourceVersion；`document.hidden` 暂停轮询（engineering.md §2④）。
4. dsh 原生 token，不自造第二套视觉形态（R-UX-5）。

## 4. 形态与命名

- 代码形态=scheme 形态=文档形态，三处同源；改形态必须三处同一 commit（R-ENG-4）。
- kind/docType/事件词注册先行：kind 未注册即写=全拒，「先注册后写」是 scheme 闸第一纪律。
- 界面文案禁工程黑话（R-UX-3）；机器 kv 不进人读面（R-UX-13）。

## 5. 提交纪律

1. 提交信息=`类型(域): 一句话`，body 带裁决锚（日期+裁决词）与实证（run id/探针输出）。
2. 文档改动与代码改动同 commit（形态同源不劈叉）；scheme.yaml 单独 commit 且先 parse。
3. push 前本地门：`go test`/`npm test` + `tools/docs-lint/` 全绿；红不许 push。
4. md5 相同/去抖窗口命中=幂等跳过（替换部署序列契约 concepts/cli.md §11，参考实现 workservice `deploy/selfupdate_core.sh`，默认 dry-run）。

## 6. 机读门

| 门 | checker |
|---|---|
| R-PUB-1 私密信息 | `tools/docs-lint/personal-info.sh` |
| R-DOC-6 侧车 | `tools/docs-lint/metadatainfo.sh` |
| R-DOC-8 单 Scheme | `tools/docs-lint/single-scheme.sh` |
| R-ENG-7 行数 | `tools/docs-lint/max-file-lines.sh` |
| 终态制 | `tools/docs-lint/doc-final-state.sh` |
| 规则 ID 唯一 | `tools/docs-lint/rule-id-unique.sh` |
