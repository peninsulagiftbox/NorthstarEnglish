#!/usr/bin/env python3
"""Build a pending human review packet; never confirms content or redistributes speech."""
import difflib
import hashlib
import html
import json
from pathlib import Path
import subprocess
import tempfile
import wave
from content_source import transcript

ROOT=Path(__file__).resolve().parents[1]
SAMPLE=ROOT/'.local/phase10e-r1/samples/a'
OUT=ROOT/'docs/qa/phase10e/human-review'

def generate():
    OUT.mkdir(parents=True,exist_ok=True)
    content=json.loads((SAMPLE/'package.json').read_text());manifest=json.loads((SAMPLE/'manifest.json').read_text())
    proof=manifest['proofreading'];raw=proof['rawTranscript'];corrected=proof['correctedTranscript']
    (OUT/'original.txt').write_text(raw);(OUT/'corrected.txt').write_text(corrected)
    diff=''.join(difflib.unified_diff(raw.splitlines(True),corrected.splitlines(True),fromfile='original',tofile='corrected'))
    (OUT/'text.diff').write_text(diff or '# No textual difference. Human proofreading remains pending.\n')
    digest=hashlib.sha256(transcript([s['text'] for s in content['sentences']])).hexdigest()
    assert digest==content['version']['transcriptSha256']
    files=[]
    for source in content['sources']:
        path=SAMPLE/source['sourceRef'];sha=hashlib.sha256(path.read_bytes()).hexdigest();assert sha==source['sha256']
        files.append(dict(path=source['sourceRef'],sha256=sha,bytes=path.stat().st_size,rightsScope=source['rightsScope'],reviewStatus=source['reviewStatus'],proofRef=source['proofRef']))
    tracks=[]
    for asset in content['audioAssets']:
        audio=SAMPLE/asset['storageKey']
        with tempfile.TemporaryDirectory(prefix='northstar-r1-audio-') as temp:
            wav=Path(temp)/'decoded.wav'
            subprocess.run(['/usr/bin/afconvert','-f','WAVE','-d','LEI16',str(audio),str(wav)],check=True,capture_output=True)
            with wave.open(str(wav)) as reader:duration=reader.getnframes()*1000/reader.getframerate()
        assert abs(duration-asset['durationMs'])<=1
        tracks.append(dict(id=asset['id'],localPath=str(audio),sha256=hashlib.sha256(audio.read_bytes()).hexdigest(),declaredDurationMs=asset['durationMs'],decodedDurationMs=duration,redistribution='NOT AUTHORIZED; local personal non-commercial QA only'))
    record=dict(packageId=content['packageId'],reviewStatus='pending_review',reviewer=None,reviewedAt=None,rightsConfirmation=None,transcriptSha256=digest,sources=files,tracks=tracks,sentences=[dict(id=s['id'],text=s['text'],startMs=s['startMs'],endMs=s['endMs'],audioAssetId=s['audioAssetId'],textConfirmed=None,listened=None,boundaryConfirmed=None,notes=None) for s in content['sentences']])
    (OUT/'review-record-template.json').write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n')
    audio=tracks[0]['localPath'];rows=[]
    for i,s in enumerate(content['sentences'],1):
        rows.append(f'<tr><td>{i}</td><td>{html.escape(s["text"])}</td><td>{s["startMs"]}–{s["endMs"]} ms</td><td><button onclick="playSlice({s["startMs"]},{s["endMs"]})">播放本句</button></td><td>待真人听查</td></tr>')
    relative='../../../../'+str(Path(audio).relative_to(ROOT))
    (OUT/'listen-local.html').write_text('<!doctype html><html lang="zh"><meta charset="utf-8"><title>原创 A：待人工审校</title><style>body{font:16px system-ui;max-width:1100px;margin:32px auto}td,th{padding:12px;text-align:left;border-bottom:1px solid #ddd}button{padding:8px}audio{width:100%}</style><h1>原创 A：pending_review</h1><p>仅供本机非商业个人审校。音频未获得再分发许可，不在证据 ZIP 中。本页播放不等于已听查，不自动写审核记录。</p><audio id="audio" controls src="'+html.escape(relative)+'"></audio><table><thead><tr><th>句</th><th>文本</th><th>时间</th><th>回放</th><th>状态</th></tr></thead><tbody>'+''.join(rows)+'</tbody></table><script>const a=document.getElementById("audio");let end=null;function playSlice(start,stop){end=stop/1000;a.currentTime=start/1000;a.play()}a.addEventListener("timeupdate",()=>{if(end!==null&&a.currentTime>=end){a.pause();end=null}})</script></html>')
    lines=['# Phase 10E-R1 真人审校清单','','状态：**NOT VERIFIED / pending_review**。未获得真人文本校对、逐句听查或使用权确认；不得发布。','','本包仅核验原创 A；未改原始样例。source.reviewedAt 中原有时间是候选记录元数据，reviewer 仍为空，不代表真人审核。','','## 材料与哈希','',f'- 包：`{content["packageId"]}`',f'- 全课 transcript-v1 SHA-256：`{digest}`','- 原稿：`human-review/original.txt`；校对候选：`human-review/corrected.txt`；差异：`human-review/text.diff`（当前无差异，仍需校对）。','- 完整来源、音轨实测时长/哈希、逐句结果空模板：`human-review/review-record-template.json`。',f'- 本机逐句播放器：[打开审校播放器]({OUT}/listen-local.html)。音频仍在 `.local/phase10e-r1/samples/a`；已实际解码核对时长，不等于真人听查。','','## 使用权确认（由真人填写）','','- [ ] 核对原创文本作者及 local_test_only 使用范围。','- [ ] 核对 macOS 系统语音条款与本机非商业个人使用；未获再分发许可，不将音频打包分享。','- [ ] 填写权利证明位置、确认人、真实确认时间及到期条件。','- [ ] 如需公开分发，先另取合法授权并生成新包，不将本清单当授权证明。','','## 逐句文本及听查','','每句依次核对文本、说话内容、截词/漏词/杂音和起止边界；在 JSON 模板的 textConfirmed/listened/boundaryConfirmed 中填写真实结果，并记录备注。','', '| 句 | startMs | endMs | 内容 | 人工结果 |','| --- | --- | --- | --- | --- |']
    for i,s in enumerate(content['sentences'],1):lines.append(f'| {i} | {s["startMs"]} | {s["endMs"]} | {s["text"]} | 未核验 |')
    lines+=['','## 审核记录与后续门禁','','- reviewer：未填写；reviewedAt：未填写；审核结论：pending_review。','- [ ] 审核人填写真实文本结果、逐句音频结果、权利证明，不由自动化代签。','- [ ] 有修改时保留原稿，递增校对 revision，重新计算 transcript/audio/package/manifest SHA；重新 validate/dry-run。','- [ ] 真实记录齐备后才在隔离环境执行显式发布与 Web 学习验收。','- 本轮仅以 synthetic-NOT-human-review fixture 测试引擎；内容发布 PASS 仍 NOT VERIFIED。','']
    (ROOT/'docs/qa/phase10e/10E_R1_HUMAN_REVIEW_CHECKLIST.md').write_text('\n'.join(lines))
    print('Generated pending human review packet; audio stays local; no confirmations written.')

if __name__=='__main__':generate()
