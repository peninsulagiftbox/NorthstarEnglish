# Northstar English 阿里云部署与收尾复核

部署执行：2026-11-06。中断后复核：2026-11-11（Asia/Shanghai）。用户已明确授权部署到服务器、供外网访问，并选择先使用服务器IP。

结果：**公网 HTTPS 与受保护学习站 PASS**。云端课程入口：`https://121.40.252.247/courses`。

## 修改与部署范围

- `apps/api/src/main/java/local/northstar/catalog/AudioProbe.java`：保留macOS afconvert，Linux使用/usr/bin/ffmpeg解码真实PCM，再以同一WAVE读取器计算时长。缺少解码器仍明确失败，没有以文件元信息伪装解码通过。
- `infra/cloud/`：独立前后端Dockerfile、Compose、初始化/最小授权脚本、HTTPS网关及证书续期service/timer。
- 云端目录 `/opt/northstar-english`；新建独立数据库卷 `northstar_english_cloud_data`。未上传本机个人数据库、私人录音、浏览器状态或已有.env。
- 原微信站继续使用80端口；原MySQL3306、Redis6379和Java17应用保留。只向原Nginx配置增加ACME挑战路径，修改前已备份；英语站新增443监听。11月6日核对原微信后端MainPID仍为127546，原站HTTP200。
- 云端使用独立新凭据、新数据库和Demo初始化，Flyway013.04，默认demo-01-v2。A/B合成审核fixture未导入云端；来源/授权字段未改写。

## 运行拓扑与保护

| 组件 | 监听/配置 |
| --- | --- |
| 公网入口 | 443 / Nginx，受信任IP证书及HTTP Basic登录保护 |
| Web | 127.0.0.1:3102，Node22容器 |
| API | 127.0.0.1:8092，独立Java21容器 |
| MySQL | 127.0.0.1:3309，独立MySQL8.4.9容器/卷 |
| 录音 | /opt/northstar-english/recordings，持久绑定目录 |
| 数据库及登录凭据 | 项目私有.env/access.txt；不提交Git、不写入公开日志 |

访问账号为 `northstar`。密码见本机私有 `.local/cloud-release/access.txt`（0600）。源文件与日志存于 `.local/cloud-release/`，该目录含私密材料，不应打包公开。

网关先进行认证，仅把本项目合法HTTPS Origin映射到内部localhost Origin，其他Origin传入拒绝值；后端原LocalAccessFilter和写请求专用头校验保留。网关认证密码不继续传给应用。数据库和API没有直接对公网监听。

云端为内存约1.6GB、2核的既有服务器，为新项目设置MySQL384MB、API512MB、Web256MB容器上限，Java堆192MB；没有更换服务器全局Java17。容器restart=unless-stopped，数据卷及录音目录独立持久化。

## HTTPS与续期

使用Certbot5.4.0（项目独立venv），先验证staging，再签发正式Let's Encrypt短期IP证书。证书与账户配置位于 `/opt/northstar-english/tls`，不覆盖其他项目证书。机制依据：[Let's Encrypt IP证书官方说明](https://letsencrypt.org/2026/03/11/shorter-certs-certbot)。

`northstar-certificate.timer` 每日两次检查续期，成功后执行nginx -t及平滑reload。11月6日确认timer已启用，已启动续期dry-run；由于会话中断，本轮没有取得该dry-run最终日志，不能将它单独声称PASS。

11月11日从公网验证证书链受信任、IP SAN匹配、TLSv1.3；实际呈现的新证书签发于 **11月10日11:14:16**，到期于 **11月17日03:14:15**（北京时间）。这证明线上证书已从初始11月6日证书更新，而不只依赖定时器配置推测续期有效。

## 实际验证

1. 后端构建：首次普通沙箱运行中6项Mockito用例无法自附加，原日志保留；正常权限重跑package通过。仅新增平台解码选择，原本地音频路径保留。
2. 服务器Docker前后端构建通过；54条增量迁移应用至013.04，显式空库初始化完成。项目运行账号按现有学习工作流授权，不授予DDL。
3. 公网未认证health返回401；认证health、课程页、Demo返回200，Demo有10句且为v2。
4. 11月6日及11月11日全部10条音频Range均返回206/256字节，经过真实Linux解码校验。
5. 合法Origin的空resume请求返回400（到达业务参数校验，未写入学习记录）；非法Origin返回403。
6. 11月6日真实浏览器已认证进入HTTPS站：1440×900、1280×800、980×900、760×900布局通过；听写尾部内边距25/25/21/21px，无横向溢出；音频实际播放/暂停成功，pageerror=0。安全上下文为true，麦克风API存在；没有宣称真麦克风或声音质量已自动验收。
7. 浏览器所有学习写请求拦截，没有生成虚假作答/自评证据。初始云端exercise_attempt计数为0。

本机证据：`.local/cloud-release/public-http-checks.json`、`media-and-origin-checks.json`、`browser-result.json`、`recheck-20261111.json`、`tls-recheck-20261111.json`、`media-origin-recheck-20261111.json`。截图：`output/playwright/dictation-layout/cloud-*.png`。

## 失败记录和限制

- 初次IP证书staging因项目目录权限限制导致挑战文件不可读，修正公开挑战目录的遍历权限后staging和正式签发成功；数据库及明文凭据文件仍0600。
- 部署辅助命令曾尝试install文件到同一路径并停止在续期配置前；已改chmod并完成timer配置，未遗漏后续检查。
- 11月11日SSH重连仍返回Connection closed，当前管理通道受限；本轮通过独立公网HTTPS复核站点、认证、音频及证书。未将此前服务器内部检查冒充今日SSH检查，也未重新初始化数据。
- 本机个人学习记录未迁至云端，两个环境的数据独立；云端目前为个人密码保护站，不是多账号系统。
- HTTPS发布不改变内容授权与人工审校结论；本阶段样例未获可公开再分发确认，不能把工程上线当作内容发布PASS。
- 云端数据采用持久卷，后续个人使用需要另行建立和演练定期数据库/录音备份；本次不把持久卷说成已有备份方案。

本轮未Git提交、合并或推送，未进入10F。交付后站点保持运行。
