'use client';
import { useEffect, useState } from 'react';
import Link from 'next/link';
import { getLessonVersions, request, type LessonSummary, type LessonVersion } from '@/lib/api/catalog';
import { Button,Card,Message } from '@/components/ui/Primitives';
type Metric={numerator:number;denominator:number|null;sampleSize:number;status?:string;exclusions:{evidenceId:string;reason:string;delaySeconds?:number}[];evidenceIds:string[];notDue?:number;missing?:number;asOf:string;policyVersion:string};
type Report={contact:Metric;practice:Metric;immediate:Metric;retention:Record<string,Metric>;transfer:Metric;asOf:string;policyVersion:string};
type Detail={id:string;lessonId:string;versionId:string;exerciseId:string;correct:boolean;exposure:string;contextGroupId?:string;measuredAt?:string};
export function EvidenceReport(){
 const [data,setData]=useState<Report|null>(null),[error,setError]=useState(''),[retry,setRetry]=useState(0),[details,setDetails]=useState<Detail[]>([]),[offset,setOffset]=useState(0),[detailError,setDetailError]=useState('');
 const [lessons,setLessons]=useState<LessonSummary[]>([]);
 const [versions,setVersions]=useState<LessonVersion[]>([]);
 const [lessonId,setLessonId]=useState('');
 const [versionId,setVersionId]=useState('');
 const [filterError,setFilterError]=useState('');
 const query = new URLSearchParams();
 if (lessonId) query.set('lessonId',lessonId);
 if (versionId) query.set('versionId',versionId);
 const filters = query.toString();

 useEffect(()=>{
   let active=true;
   request<LessonSummary[]>('/lessons')
     .then(items=>{if(active)setLessons(items);})
     .catch(()=>{if(active)setFilterError('无法读取课程筛选选项。');});
   return ()=>{active=false;};
 },[]);
 useEffect(()=>{
   if(!lessonId)return;
   let active=true;
   getLessonVersions(lessonId)
     .then(result=>{if(active)setVersions(result.versions.filter(version=>version.readable));})
     .catch(()=>{if(active)setFilterError('无法读取课版筛选选项。');});
   return ()=>{active=false;};
 },[lessonId]);
 useEffect(()=>{
   let active=true;
   request<Report>(`/teaching/reports?${filters}`)
     .then(report=>{if(active)setData(report);})
     .catch(error=>{if(active)setError(error.message);});
   return ()=>{active=false;};
 },[filters,retry]);

 function changeScope(nextLesson:string,nextVersion:string){
   if(nextLesson!==lessonId){setVersions([]);setFilterError('');}
   setLessonId(nextLesson);
   setVersionId(nextVersion);
   setData(null);
   setDetails([]);
   setOffset(0);
   setDetailError('');
 }
 async function load(page:number){
   try{
     const params=new URLSearchParams(filters);
     params.set('limit','50');
     params.set('offset',String(page));
     setDetails(await request<Detail[]>(`/teaching/evidence?${params}`));
     setOffset(page);
     setDetailError('');
   }catch(error){setDetailError((error as Error).message);}
 }
 if(error)return <Card><Message error>{error}</Message><Button onClick={()=>{setError('');setRetry(x=>x+1);}}>重试证据报告</Button></Card>;
 if(!data)return <Message>正在读取五层证据报告…</Message>;
 const layers:[string,Metric][]=[['已接触',data.contact],['已练习',data.practice],['即时掌握证据',data.immediate],['延迟保持 · 24–72小时',data.retention['24_72h']],['延迟保持 · 第7天±2天',data.retention.day7],['跨情境迁移证据',data.transfer]];
 return <Card><h2>五层学习证据</h2>
 <div className="toolbar">
   <label>课程 <select value={lessonId} onChange={event=>changeScope(event.target.value,'')}>
     <option value="">全部课程</option>
     {lessons.map(lesson=><option key={lesson.id} value={lesson.id}>{lesson.title}</option>)}
   </select></label>
   <label>课版 <select disabled={!lessonId} value={versionId} onChange={event=>changeScope(lessonId,event.target.value)}>
     <option value="">全部版本</option>
     {versions.map(version=><option key={version.versionId} value={version.versionId}>{version.versionId}</option>)}
   </select></label>
 </div>
 {filterError&&<Message error>{filterError}</Message>}<p className="muted">计划完成与能力证据分开。旧数据曝光未知时只作练习历史；自评分卡不进入客观正确率。</p>{layers.map(([name,m])=><section key={name}><h3>{name}</h3><p>{m.denominator===null?`${m.numerator} 个独立目标 · ${m.sampleSize} 次观察/提交`:m.denominator?`${m.numerator} / ${m.denominator} · 样本 n=${m.sampleSize}`:'未验证 · 无合格样本'}{m.notDue!==undefined&&` · 未到期 ${m.notDue} · 缺测 ${m.missing}`}</p><details><summary>分母、证据与排除项</summary><p>{m.policyVersion} · {m.asOf}</p>{m.evidenceIds.length>0&&<p>证据ID：{m.evidenceIds.join('、')}</p>}{!m.exclusions.length?<p>无排除项</p>:<ul>{m.exclusions.map(x=><li key={x.evidenceId}>{x.evidenceId} · {x.reason}{x.delaySeconds!=null&&` · 实际延迟 ${x.delaySeconds} 秒`}</li>)}</ul>}</details></section>)}
 <Button onClick={()=>load(0)}>查看原始客观来源（每页50条）</Button>{details.map(d=><p key={d.id}><Link href={`/lesson/${encodeURIComponent(d.lessonId)}?version=${encodeURIComponent(d.versionId)}&tab=quiz`}>{d.lessonId} / {d.versionId}</Link> · {d.id} · {d.correct?'正确':'错误'} · 曝光 {d.exposure} · 情境 {d.contextGroupId??'未知'}</p>)}{details.length>0&&<div className="toolbar"><Button disabled={!offset} onClick={()=>load(Math.max(0,offset-50))}>上一页</Button><Button disabled={details.length<50} onClick={()=>load(offset+50)}>下一页</Button></div>}{detailError&&<Message error>{detailError}</Message>}
 <p className="boundary">人工输出评阅保留在对应任务下；不与客观题合并成能力分。{data.policyVersion} · {data.asOf}</p></Card>;
}
