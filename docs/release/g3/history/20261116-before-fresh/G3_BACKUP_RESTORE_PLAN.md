# G3_BACKUP_RESTORE_PLAN

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

G3隔离演练：PASS_SYNTHETIC_ONLY。个人备份：NOT_VERIFIED / NOT_EXECUTED（未获授权）。

本轮新源容器→完整dump/触发器/媒体/录音→新恢复容器+新卷。源与恢复的身份、真实端口见rehearsal-result.json；source/restored均本轮生成，不复用个人库。79表1171单元格逐值HEX对账，147外键零孤儿；Flyway history精确一致，25内容文件+1合成WebM逐文件SHA一致。数据库重启后逐值一致，最终JAR恢复前后启动及原会话读取通过。合成练习有真实HTTP提交和幂等重放，但不算真人学习。

本轮sha256：

```json
{
  "synthetic-backup-media.zip": "09701af433fb7c6fbd14c25d6f107b0a551b2772612e6563494b35eae27983f0",
  "synthetic-backup-triggers.sql": "c5fd2a555547e804fd805d2b6c5b30aaec05045f4d7dca87235a87a683228499",
  "synthetic-backup.sql": "8ef44dc7a9286e3aea61386e751629ac4f49e74655ec87e7460162573923c623",
  "synthetic-backup-recordings.zip": "9e50940cec9d491fb96b6db0498d099ab8409ffb9d2be1327a73193220f33a00"
}
```

原始SQL、媒体zip和日志只存 `.local/g3/1794808797539877000/evidence/`，不进入公开证据包。重现命令：

```sh
python3 scripts/g3/rehearse.py --candidate /Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish
```

该脚本只创建新标签资源，无个人target参数；退出只停止本轮容器，保留卷和失败日志。依赖项目Java21、已缓存MySQL8.4.9及G2固定产物。禁止把此脚本当个人备份工具。

个人备份待授权执行顺序：

1. 明确批准数据库UUID/卷、媒体目录、配置路径、私有备份目录和停写窗口；核对磁盘及候选不变。
2. 用户完成原origin同步，停止本人学习写入；停止指定API/Web，DB继续运行；没有停写前的一致性保证则不备份。
3. 同一停写窗口生成完整事务一致数据库dump、触发器、Flyway history；保留原件，不改checksum。复制所有关联媒体和录音，运行配置含秘密的备份单独密封0600，不进入证据包。
4. 清单记录时间、源server_uuid/数据库/容器/卷/内容版本、逐文件SHA256和字节数、备份工具版本；验证dump可读、媒体引用无缺失。备份目录不在MySQL卷内，不上传云端。
5. 独立新空目标恢复，旧目标保留。循环FK先装表/数据，再逐条ADD FOREIGN KEY实际校验，最后恢复原触发器；全程不关闭外键，不repair/clean/baseline。
6. 全表逐PK逐列HEX比对、原history一致、NULL/JSON/毫秒保留、所有FK反连接零孤儿、所有媒体SHA一致；新API读取作文版本/练习来源/报告/录音。再重启恢复DB/API验证一致。
7. 恢复失败保留现场，备份不标可信，禁止继续迁移；记录实际耗时及RTO，不能用合成小库耗时预测个人恢复时间。

本轮合成数据不覆盖真实学习计划、五层报告所有状态或真实录音听感；G2有更丰富合成恢复证据，但个人目标仍必须独立验收。DDL可能部分提交，反向SQL不是完整恢复手段。
