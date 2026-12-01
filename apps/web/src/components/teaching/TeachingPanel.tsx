'use client';
import { useEffect, useState } from 'react';
import { AssessmentTask } from './AssessmentTask';
import { request } from '@/lib/api/catalog';
import { useLesson } from '@/lib/state/LessonProvider';
import { pendingCommand, enqueue, deliver, type Command } from '@/lib/persistence/outbox';
import { remove } from '@/lib/persistence/db';
import { Button, Card, Message } from '@/components/ui/Primitives';
type Task = { taskId: string; title: string; kind: string };
type Step = { stepId: string; phase: string; taskRefs: string[]; required: boolean; prerequisiteStepIds: string[] };
type Plan = { available: boolean; plan?: { planId: string; objectives: { objectiveId: string; description: string }[]; steps: Step[] }; tasks?: Task[]; instances?: { id: string }[] };
type Progress = { taskId: string; required: boolean; state: string; rowVersion: number; evidenceCount: number; kind: string };
type Instance = { id: string; tasks: Progress[]; numerator: number; denominator: number; completionLabel: string };
type Source = { id: string; versionNo?: number; exerciseId?: string; recordingId?: string };
type Output = { id: string; taskId: string; writingRevisionId?: string; recordingEventId?: string; parentSubmissionId?: string; assessmentCount: number };
const states: Record<string, string> = { not_started: '未开始', in_progress: '进行中', practiced: '已练习', skipped: '已跳过', paused: '已暂停' };
export function TeachingPanel() {
 const { lesson, update } = useLesson();
 const [plan,setPlan]=useState<Plan|null>(null),[instance,setInstance]=useState<Instance|null>(null),[error,setError]=useState(''),[notice,setNotice]=useState(''),[busy,setBusy]=useState(false),[retry,setRetry]=useState(0);
 const [selected,setSelected]=useState<string[]>([]),[sources,setSources]=useState<Source[]>([]),[sourceTask,setSourceTask]=useState(''),[outputs,setOutputs]=useState<Output[]>([]),[pending,setPending]=useState<Command|null>(null);
 const key=`teaching:${lesson.versionId}`;
 useEffect(()=>{let active=true;request<Plan>(`/teaching/plans?lessonId=${encodeURIComponent(lesson.id)}&versionId=${encodeURIComponent(lesson.versionId)}`).then(async p=>{if(!active)return;setPlan(p);if(p.instances?.length){const i=await request<Instance>(`/teaching/instances/${p.instances[0].id}`);if(active)setInstance(i);}setError('');}).catch(e=>{if(active)setError(e.message);});pendingCommand(key).then(c=>{if(active)setPending(c??null);}).catch(e=>{if(active)setError(e.message);});return()=>{active=false;};},[lesson.id,lesson.versionId,retry,key]);
 async function refresh(id: string){setInstance(await request<Instance>(`/teaching/instances/${id}`));setOutputs(await request<Output[]>(`/teaching/outputs?instanceId=${id}`));}
 async function send(path: string, body: Record<string,unknown>){
  setBusy(true);setError('');setNotice('');
  try { if(await pendingCommand(key))throw new Error('本机有待确认命令，请先重试原事件或明确放弃本机命令。');const command=await enqueue(key,path,body);setPending(command);const result=await deliver<Instance>(key,command);setPending(null);if(result.id && result.tasks)await refresh(result.id);else if(instance)await refresh(instance.id);setNotice('服务端已保存；已练习不代表答案正确或能力达标。'); }
  catch(e){setError(e instanceof Error?e.message:'保存失败；本机事件保留。');}finally{setBusy(false);}
 }
 if(error&&!plan)return <Card><Message error>{error}</Message><Button onClick={()=>{setError('');setRetry(x=>x+1);}}>重试教学计划</Button></Card>;
 if(!plan)return <Message>正在读取教学目标与学习计划…</Message>;
 if(!plan.available||!plan.plan)return <p className="muted">完整教学计划未验收 · 仍可继续现有学习任务。</p>;
 const definition=plan.plan,required=new Set(definition.steps.filter(s=>s.required).flatMap(s=>s.taskRefs));
 return <Card><details><summary>教学目标与本次学习计划{instance?` · 必需任务 ${instance.completionLabel}`:''}</summary>
 <ul>{definition.objectives.map(o=><li key={o.objectiveId}>{o.description}</li>)}</ul>
 <ol>{definition.steps.map(s=><li key={s.stepId}>{s.phase} · {s.required?'必需':'选做'} · {s.taskRefs.map(t=>plan.tasks?.find(x=>x.taskId===t)?.title??t).join('、')}{s.prerequisiteStepIds.length>0&&` · 前置：${s.prerequisiteStepIds.join('、')}`}</li>)}</ol>
 <p className="muted">计划完成率按冻结的必需任务计算；跳过、暂停、草稿与播放不算完成。选做单列。</p>
 {!instance?<><fieldset disabled={busy}><legend>选择本轮选做任务</legend>{plan.tasks?.filter(t=>!required.has(t.taskId)).map(t=><label key={t.taskId}><input type="checkbox" checked={selected.includes(t.taskId)} onChange={e=>setSelected(old=>e.target.checked?[...old,t.taskId]:old.filter(x=>x!==t.taskId))}/>{t.title}</label>)}</fieldset><Button disabled={busy} onClick={()=>send('/teaching/instances',{planId:definition.planId,selectedTaskIds:selected})}>创建学习计划快照</Button></>:<>
 <p>必需任务：{instance.completionLabel} · {instance.denominator?`${Math.round(instance.numerator/instance.denominator*100)}%`:''}</p>
 <ul>{instance.tasks.map(t=><li key={t.taskId}><strong>{plan.tasks?.find(x=>x.taskId===t.taskId)?.title??t.taskId}</strong> · {t.required?'必需':'已选选做'} · {states[t.state]} · 历史证据 {t.evidenceCount}
 <div className="toolbar"><Button disabled={busy} onClick={()=>{update({tab:t.kind==='writing'?'writing':t.kind==='recording_output'?'speaking':'quiz'});setNotice('请完成真实任务，再关联正式提交来源。延迟任务需要到期且符合独立评量条件。');}}>进入任务</Button>{[['in_progress','开始/恢复'],['paused','暂停'],['skipped','跳过']].map(([state,label])=><Button key={state} disabled={busy} onClick={()=>send(`/teaching/instances/${instance.id}/events`,{taskId:t.taskId,expectedVersion:t.rowVersion,state})}>{label}</Button>)}<Button disabled={busy} onClick={async()=>{setError('');try{setSources(await request<Source[]>(`/teaching/instances/${instance.id}/sources?taskId=${encodeURIComponent(t.taskId)}`));setSourceTask(t.taskId);}catch(e){setError((e as Error).message);}}}>关联真实提交</Button></div>
 {t.kind==='exercise_set'&&<AssessmentTask instanceId={instance.id} taskId={t.taskId}/>}
 </li>)}</ul>
 {sourceTask&&<section aria-label="证据来源"><h3>正式来源 · {sourceTask}</h3>{!sources.length?<p>尚无可关联来源；草稿和仅上传的录音不会列入。</p>:<ul>{sources.map(s=><li key={s.id}>{s.exerciseId??(s.versionNo?`写作V${s.versionNo}`:'录音回放')} · {s.id}<Button disabled={busy} onClick={()=>{const t=instance.tasks.find(x=>x.taskId===sourceTask)!;send(`/teaching/instances/${instance.id}/evidence`,{taskId:t.taskId,expectedVersion:t.rowVersion,attemptId:t.kind==='exercise_set'?s.id:null,writingRevisionId:t.kind==='writing'?s.id:null,recordingEventId:t.kind==='recording_output'?s.id:null});}}>绑定该来源</Button></li>)}</ul>}</section>}
 <Button disabled={busy} onClick={()=>refresh(instance.id).catch(e=>setError(e.message))}>刷新状态与输出历史</Button>
 {outputs.map(o=><OutputReview key={o.id} output={o} send={send} busy={busy}/>)}
 </>}
 {pending&&<Message error>本机存在待确认事件 {pending.eventId}；尚不能宣称数据库已持久化。<Button disabled={busy} onClick={async()=>{setBusy(true);try{const result=await deliver<Instance>(key,pending);setPending(null);if(result.tasks)await refresh(result.id);setError('');setNotice('原事件已确认，无重复提交。');}catch(e){setError((e as Error).message);}finally{setBusy(false);}}}>重试原事件</Button><Button disabled={busy} onClick={async()=>{if(!window.confirm('只放弃本机待确认命令；服务端可能已成功，请刷新核对。是否继续？'))return;await remove('outbox',key,pending.eventId);setPending(null);if(instance)await refresh(instance.id);}}>放弃本机命令</Button></Message>}
 {error&&<Message error>{error}</Message>}{notice&&<Message>{notice}</Message>}
 </details></Card>;
}
function OutputReview({output,send,busy}:{output:Output;send:(path:string,body:Record<string,unknown>)=>Promise<void>;busy:boolean}){
 const [rater,setRater]=useState(''),[comment,setComment]=useState(''),[history,setHistory]=useState<{id:string;rater:string;assessmentType:string;assessmentPayload:string}[]>([]),[error,setError]=useState('');
 return <section><h3>输出 {output.id}</h3><p>来源 {output.writingRevisionId??output.recordingEventId} · 评阅 {output.assessmentCount} 版{output.parentSubmissionId&&` · 父提交 ${output.parentSubmissionId}`}</p><p className="muted">未评阅时只证明输出尝试；没有AI、ASR或专业语音评分。</p>
 <label>实际人工评阅者<input value={rater} onChange={e=>setRater(e.target.value)} maxLength={128}/></label><label>人工反馈<textarea value={comment} onChange={e=>setComment(e.target.value)} maxLength={8000}/></label><Button disabled={busy||!rater.trim()||!comment.trim()} onClick={()=>send(`/teaching/outputs/${output.id}/assessments`,{rubricVersion:'manual-comment-v1',rater,assessmentType:'manual',comment})}>追加人工评阅</Button><Button onClick={async()=>{try{setHistory(await request(`/teaching/outputs/${output.id}/assessments`));setError('');}catch(e){setError((e as Error).message);}}}>查看评阅版本</Button>{history.map(h=><p key={h.id}>{h.rater} · {h.assessmentType} · {h.assessmentPayload}</p>)}{error&&<Message error>{error}</Message>}
 </section>;
}
