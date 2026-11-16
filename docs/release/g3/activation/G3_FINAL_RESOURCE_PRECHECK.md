# 正式资源只读核查
采样日期 2026-11-16 Asia/Shanghai；瞬时采样，不代表24小时稳定性。
macOS 27.2.1 (26B131)，Mac15,12 / Apple M3 / 16GiB，Docker daemon可访问、配额 7.75 GiB。Node v22.23.2；Java21已由S1 runtime_check验证。
首次preflight退出1：独立安全工作树无.local/jdk21；指定本项目已有Java路径后退出0。失败stderr保留，不改全局Java。
三个端口3100/51782/3308均FREE；正式数据根不存在；S1 resource_names_free核对Compose项目/容器/Volume名均未占用。
MySQL mysql:8.4.9 digest c36050afdca850f23cef85703f84c7531a5ae155a11b5ee1c60acb09937c4084 匹配。
峰值预算 10.98 GiB；实测空闲 16.93 GiB；余量 5.95 GiB。预算含产物双份、两数据库卷、备份及系统余量；真实库增长后按正式备份公式复测。
swap：vm.swapusage: total = 9216.00M  used = 8668.50M  free = 547.50M  (encrypted)。内存压力工具报告42% free（其定义不等于物理空闲页）；高swap不能推断长期可用，通过技术预算不等于日常性能通过。
现有资源已只读列举，原始清单 environment-precheck.json 仅本机保留，不纳入脱敏包。未执行stats以外资源变更，未清理任何卷。若安装时空间不足，由用户自行选择释放空间；不自动清理历史测试卷。
身份核验见identity-verification.json：23安装文件、667源码、正式JAR/Web、71迁移、完整内容哈希逐项复核。主目录旧安装器SHA不匹配S1，因此正式入口固定到独立安全工作树。
安装前必须重新采样并核对审批有效期及所有SHA；本次只读结果不会替代执行前检查。
