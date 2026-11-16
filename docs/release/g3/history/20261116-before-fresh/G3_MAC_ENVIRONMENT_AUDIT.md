# G3_MAC_ENVIRONMENT_AUDIT

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

采样：2026-11-16T14:00:27.666029+08:00。Apple M3 / arm64；macOS 27.2.1；物理内存 16 GiB。用户设备型号按任务声明为 MacBook Air，未读取设备序列号。

Docker 29.9.3，8 CPU，内存 7.748 GiB。8 个既有运行容器：6 个旧 Northstar R2 MySQL + 其他项目 PostgreSQL/Redis；本轮不停止、不改端口、不改卷。既有卷元数据清单保留私有 `.local/g3/environment.json`，未连接任何既有 MySQL。

资源快照：旧 MySQL 合计约 1.71 GiB，其他两容器约 169 MiB；容器统计不包含完整虚拟机开销。系统 swap 已用约 2.91 GiB/4 GiB；memory_pressure 查询可用百分比45%，不等于可直接分配45%物理内存。负载首次采样 2.92/3.29/3.07。浏览器/微信/编辑器等已在用，不能认为整机资源专供 Northstar。

磁盘460 GiB，总体已用93%，可用约34 GiB。不能自动清理旧卷或项目。新卷、备份、构建与日志还会增长；正式迁移前根据真实数据字节数，留足源数据、完整备份、独立恢复目标与日志空间，否则停止。建议可用不足15 GiB时不启动新的恢复任务（运维预警值，非测试结论）。

默认 Node26.8.1，不满足项目；项目命令显式使用 `/opt/homebrew/opt/node@22/bin/node` 22.23.2。Java使用项目 `.local/jdk21/jdk-21.0.12.1+1/Contents/Home` 21.0.12.1，不改全局版本。MySQL 新容器8.4.9。冻结 Web Next16.4.2；正式产物身份本轮重新核对667项源码输入及routes manifest。

`.env`仅提取非秘密端口：Web3100/API8085/MySQL3308；不是实际数据库身份依据。首次端口采样没有本项目原生API/Web监听，也没有3308监听；不能因此断言不存在个人数据库（可能在停止容器或其他目录）。

实际监听清单（首次快照；进程名/PID仅用于本机审计，不能据此终止）：

```text
COMMAND     PID      USER   FD   TYPE             DEVICE SIZE/OFF NODE NAME
rapportd    671 wangshiqi   11u  IPv4 0x44ac5e114ee311e8      0t0  TCP *:60367 (LISTEN)
rapportd    671 wangshiqi   12u  IPv6 0xd4314f12580d6623      0t0  TCP *:60367 (LISTEN)
ControlCe   732 wangshiqi    9u  IPv4 0x14c7d002bc7ed605      0t0  TCP *:7000 (LISTEN)
ControlCe   732 wangshiqi   10u  IPv6 0x2f5517d3606b1661      0t0  TCP *:7000 (LISTEN)
ControlCe   732 wangshiqi   11u  IPv4 0x2873a31a30e802f8      0t0  TCP *:5000 (LISTEN)
ControlCe   732 wangshiqi   12u  IPv6 0xc505df2388584ebb      0t0  TCP *:5000 (LISTEN)
node        950 wangshiqi   46u  IPv4 0xab6782965944a0b1      0t0  TCP 127.0.0.1:8787 (LISTEN)
node        951 wangshiqi   31u  IPv4 0x15d8b8ed6ef05e83      0t0  TCP 127.0.0.1:18789 (LISTEN)
node        951 wangshiqi   32u  IPv6 0xa62f2b798cdfac4e      0t0  TCP [::1]:18789 (LISTEN)
Raycast     979 wangshiqi   34u  IPv4 0x46136ac6d289c36a      0t0  TCP 127.0.0.1:7265 (LISTEN)
WeChat     6463 wangshiqi  201u  IPv4 0x7da7ece442632261      0t0  TCP 127.0.0.1:14013 (LISTEN)
WeChat     6463 wangshiqi  207u  IPv4 0x44ed658972c3ad32      0t0  TCP 127.0.0.1:14016 (LISTEN)
WeChat     6463 wangshiqi  212u  IPv4 0x8ff351417963c8b9      0t0  TCP 127.0.0.1:14019 (LISTEN)
WeChat     6463 wangshiqi  217u  IPv4 0x7ac342c9e63b3fd7      0t0  TCP 127.0.0.1:14022 (LISTEN)
WeChat     6463 wangshiqi  221u  IPv4 0x8471f46dbe02d30d      0t0  TCP 127.0.0.1:14023 (LISTEN)
com.docke 33242 wangshiqi   12u  IPv4 0xbcb815be55adce7d      0t0  TCP 127.0.0.1:15432 (LISTEN)
com.docke 33242 wangshiqi   75u  IPv4 0x5baf772a13768390      0t0  TCP 127.0.0.1:16379 (LISTEN)
com.docke 33242 wangshiqi   99u  IPv4 0x2c3892bf29a18435      0t0  TCP 127.0.0.1:49314 (LISTEN)
com.docke 33242 wangshiqi  103u  IPv4 0xbe8d9d717f4f6f57      0t0  TCP 127.0.0.1:50666 (LISTEN)
com.docke 33242 wangshiqi  105u  IPv4 0x64c8ab13b1a9bdf6      0t0  TCP 127.0.0.1:57175 (LISTEN)
com.docke 33242 wangshiqi  109u  IPv4 0xd703cbbb1c2053ee      0t0  TCP 127.0.0.1:58485 (LISTEN)
com.docke 33242 wangshiqi  113u  IPv4 0xaf8f08dd65b8c182      0t0  TCP 127.0.0.1:49762 (LISTEN)
com.docke 33242 wangshiqi  114u  IPv4 0xc887f1bd38fa5748      0t0  TCP 127.0.0.1:55065 (LISTEN)
com.docke 33242 wangshiqi  116u  IPv4 0xc98fe6a715c10da7      0t0  TCP 127.0.0.1:49538 (LISTEN)
Clash\x20 48622 wangshiqi   74u  IPv4 0x5670028f66a9d813      0t0  TCP 127.0.0.1:14122 (LISTEN)
Clash\x20 48622 wangshiqi   93u  IPv4 0x16f7898f1477d07c      0t0  TCP 127.0.0.1:38324 (LISTEN)
magpie    96087 wangshiqi   17u  IPv4 0x5933175f786b2d2f      0t0  TCP 127.0.0.1:3425 (LISTEN)
```

拟用端口：Web3100、API51782、MySQL3308；均需批准前重测。API51782是冻结Web构建的代理目标，不能只在启动时改API_PORT期望rewrites变化。3100/3308首次未监听；51782演练成功使用，演练结束释放。
演练另用Web3196、MySQL54990/55065；浏览器新库端口见browser-result.json。所有测试映射127.0.0.1。

实测短时资源：512 MiB InnoDB buffer pool、151最大连接（原默认）、Hikari4；MySQL RSS容器统计约530.4 MiB、Java进程RSS209744 KiB、Next进程95696 KiB。不是100k容量或持续运行p95复测。没有降低buffer pool；需限制同时运行测试库数量，不能默默停旧库腾空间。

代理：系统HTTP/HTTPS/SOCKS指向127.0.0.1:7890，绕过列表含127.0.0.1/localhost。隔离Web→API→MySQL实际回环访问成功；不修改代理。当前用户为项目所有者；新演练私有目录0700、秘密文件0600，未审计个人媒体权限（未授权）。

结论：具备短时隔离运行条件；不签署长期日常运行PASS。按需启动能减少待机开销；电池耗电、发热、睡眠唤醒、Mac重启及一天学习观察仍需真实验收，不编造数值。
