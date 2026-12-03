# 用 Gemini 制作新概念 2、3 课程

在 NorthstarEnglish 根目录执行。脚本使用本机 Python 3 和 bsdtar。默认读取 ~/Downloads/WebsiteDownload/Kuake 下的「新概念2」「新概念3」，工作文件写入已被 Git 忽略的 .local/nce-courses。第二册 96 课，第三册 60 课。仅在已确认的素材使用范围内处理相应课次；使用云端模型时需包含向该服务提供输入的许可范围。

## 给 Gemini 的执行指令

1. 执行下列准备命令。首次试用可在 prepare 后加上 `--book 3 --lesson 1`。工作区保留此前准备过的课，隔离试点可在子命令前加 `--work /tmp/nce-pilot`，后续命令使用同一参数。全量准备应成功退出，且总计 156 课。如提示素材异常，记录对应课号，修正后重跑。

   ```sh
   python3 scripts/nce_courses.py prepare
   ```

2. 执行 `python3 scripts/nce_courses.py next`，只处理返回的一课。按给定的学习句顺序，写每句的中文讲解、一个有教学价值的词汇／搭配／语法点及其语境义。围绕本课编写有依据的原创选择题。逐题检查只有一个正确选项，解析说明依据并区分干扰项。听写由脚本按原句生成。
3. 把回复保存到本课目录的 `reply.json`，使用下方 JSON 结构。复制本次返回的 lessonId、sourceSha256 和 sentenceId。annotations 必须完整覆盖所有学习句。kind 可取 vocabulary、collocation、grammar、pattern。answerIndex 从 0 起算。
4. 用本课真实编号和文件路径执行 submit。报错时修正回复并重试。再次执行 next 领取下一课。遇到本轮无法修正的问题，可执行 `next --skip nce2-l05` 暂缓该课，后续调用继续传本轮暂缓清单。结束时报告成功课数、暂缓课号与原因。中断恢复时直接调用 next。若原始素材有变化，先重跑 prepare。
5. next 返回 complete 表示当前工作目录内已准备的课全部有匹配的教学草稿。全量任务还应核对 preparedLessons 等于 156。返回 deferred 时仍有手动暂缓课。生成草稿后交给人审校。

```json
{
  "lessonId": "<复制本课编号>",
  "sourceSha256": "<复制本课摘要>",
  "annotations": [
    {
      "sentenceId": "<复制学习句 ID>",
      "kind": "collocation",
      "focus": "<英文搭配>",
      "meaning": "<本句中的中文义>",
      "explanation": "<结合上下文解释搭配和用法>"
    }
  ],
  "questions": [
    {
      "sentenceId": "<答案依据所在的学习句 ID>",
      "prompt": "<题干>",
      "options": ["<选项 A>", "<选项 B>", "<选项 C>"],
      "answerIndex": 1,
      "explanation": "<为什么选 B，A 和 C 为什么不成立>"
    }
  ]
}
```

以第三册第 1 课为例：

```sh
python3 scripts/nce_courses.py submit nce3-l01 .local/nce-courses/nce3-l01/reply.json
```

每课的 source.json 保存中英字幕片段、归档内路径、原文摘要、整课英音相对路径与 SHA-256。draft.json 保存讲解、知识点、听写和测验。第二册第一课沿用工作区已有样课的 16 个学习句，分别关联 14 个素材片段。其他课默认每个素材片段对应一个学习单元。字幕的时间标签属于片段内显示时间。

## 人工审校后的导出

按学生用书核对正文、翻译和教学内容。需要修正教学内容时，修改 reply.json 再 submit。需要校正分句／正文时，保留 source.json 中的 fragments 原始记录，修改 sentences，再 next、submit；工作目录中有人工校订时，重新 prepare 请使用独立工作目录，避免覆盖校订。

使用 review-form 输出与该稿摘要绑定的表。人工填写真实审校人、UTC 审校时间、文本与音频各自的使用依据及范围、对齐方法和每句在**整课英音**上的毫秒起止位置。命令示例中的审核文件名可自选。

```sh
python3 scripts/nce_courses.py review-form nce3-l01 > .local/nce-courses/nce3-l01/review.json
JAVA_HOME=/opt/homebrew/opt/openjdk@21 python3 scripts/nce_courses.py pack nce3-l01 .local/nce-courses/nce3-l01/review.json
```

pack 用 macOS afconvert 实际解码时长，生成 basic_content v1 包，再调用现有 Java validate。通过后，课程包位于本课工作目录的 package/。该命令需要已编译的仓库 Java 导入 CLI 及 import-classpath.txt。数据库导入和发布由项目原有流程单独执行。此入口面向新课首版，目标库已存在同课 v1 时，需要单独规划版本升级。
