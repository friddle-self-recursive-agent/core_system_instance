# 标准安装手册（实例层）— 本实例现行步骤

概念模型：core_system rule/install-standard.md（互指）。本篇=77 宿主现行实操。

## ConnectOps/工具集安装（以 connectops-gh 为例）
1. 构建：`cd connectops-gh && go build -o bin/gh-watch ./cmd/gh-watch`（各仓 Makefile 同词形）
2. 落位：`cp bin/* ~/bin/`
3. 声明 apply：`python3 deploy/bin/apply_doc.py objects/*.yaml`（subject {"user":"global/admin","roles":["role/global/admin"]}；或 console apply）
4. scheme 校验：Console 对象面确认 ConnectorOps/Provider 在册、implements 的 Interface 在册
5. 探活：`~/bin/gh-watch --once`；cli 通道直跑 op 探活；auth 型探活=secretstore.Resolve 命中（#406）

## 现行已装清单
- connectops-gh（watch 桥常驻）、connectops-magpie、connectops-mail；#438 体系：connectops-feishu/jev/usersysso/lark 待拆装

## 失败处理
任一相位失败按 core_system rule/install-standard.md 失败词形留痕；探活不过=安装未完成，勿标 converged。
