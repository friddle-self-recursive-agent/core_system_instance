# 部署拓扑（实例层）— 2026-12-09 现行

- cored：**10.10.32.77**（`/home/friddle/Project/self-recursive-agent/core_system_workservice`，二进制 ~/bin/cored，`CORE_SYSTEM_ADDR=0.0.0.0:36711`，`CORE_CONSOLE_WEB_DIST=<checkout>/web/dist` 逐请求读盘热生效）
- 启动：红线 `~/bin/start-cored.sh`（nohup；SPAWN_ADDR 三源探活，见 core_system rule/spawn-bridge.md）；看门狗 core-watchdog.sh；启动日志 ~/core-ops/cored-start.log
- 对外入口：https://core-agent.tools.yicoson.cn → 220 tools 机 NPM（proxy_host/20.conf）→ http://10.10.32.77:36711
- **115 整机不可达**（2026-12-09 巡检确认）：22/36711 no-route，勿再连；历史见 git 舊文档
- console 发布四步：workservice main → web/bump-console-pin.sh → web/rebuild-console.sh（systemctl 步无权限可忽略——dist 热生效）→ rsync dist 到 77（root 属主需 sudo）
- 探活：`curl -H 'Authorization: Bearer <token>' -H 'X-Core-Subject: <subj>' http://10.10.32.77:36711/v1/workflows/runs?pageSize=1`
