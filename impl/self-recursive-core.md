---
name: impl-self-recursive-core
docType: ImplDoc
scope: self-recursive-core
ownerRefs: [{kind: ServiceDesc, name: self-recursive-core}]
---
# 自递归控制面

cored 读取类型和对象，解析引用，校验写请求并记录事件。自身文档和工作流也由同一套版本与授权机制管理。

## 从变更到下一轮检查

- 文档变更保留路径、基线、提交版本和来源。当前工作树、构建内置版本与在线当前版本分别核对，见[文档版本](../runtime/docs.md)。
- SystemChannel 记录提交事实。只有命中路由、流程已启用且通过准入才会启动 Run。相同提交不能作为重复执行的依据。
- [开发循环](../runtime/workflows/core-system-developer-loop-design.md)按证据选择分支，将工作交给子流程。审批、执行、复核各自留下回执。
- 新结果进入下一轮核对。审批未决、证据不足或分支无匹配时保留原因。任务受理、产出代码、通过验收和发布完成是四个不同判断。

## 验证条件

同一输入可追溯到实际使用的版本。并发修订不会覆盖较新基线。关闭的工作流不会因修改帮助文档而自动打开。单次运行只读取对应派发的产物。
