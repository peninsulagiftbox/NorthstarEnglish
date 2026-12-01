'use client';
import { useEffect, useState } from 'react';
import { enqueue,deliver,pendingCommand,type Command } from '@/lib/persistence/outbox';
import { read,write } from '@/lib/persistence/db';
import { Button,Message } from '@/components/ui/Primitives';
type Session={id:string;purpose:string;questions:{id:string;prompt:string;options:{id:string;text:string}[]}[]};
export function AssessmentTask({instanceId,taskId}:{instanceId:string;taskId:string}){
 const key=`assessment:${instanceId}:${taskId}`;
 const [session,setSession]=useState<Session|null>(null),[answers,setAnswers]=useState<Record<string,string>>({}),[pending,setPending]=useState<Command|null>(null),[error,setError]=useState(''),[busy,setBusy]=useState(false),[result,setResult]=useState<{correctCount:number}|null>(null);
 useEffect(()=>{let active=true;Promise.all([read<Session>('drafts',key),pendingCommand(key)]).then(([s,p])=>{if(active){setSession(s??null);setPending(p??null);}}).catch(e=>{if(active)setError(e.message);});return()=>{active=false;};},[key]);
 async function dispatch(path:string,body:Record<string,unknown>){setBusy(true);setError('');try{const previous=await pendingCommand(key);const command=previous??await enqueue(key,path,body);setPending(command);const data=await deliver<Session&{correctCount:number}>(key,command);setPending(null);if(data.questions){await write('drafts',key,data);setSession(data);}else{setResult(data);await write('drafts',key,null);}}catch(e){setError((e as Error).message);}finally{setBusy(false);}}
 return <details><summary>服务端正式评量 · {taskId}</summary><p className="muted">标准答案由服务端判定。已有文本曝光、提示或重复题将被排除；提交时间及延迟窗口来自服务端。排除样本仍保留练习历史。</p>
 {!session&&!result&&<Button disabled={busy} onClick={()=>dispatch('/teaching/assessments',{instanceId,taskId})}>建立评量会话</Button>}
 {session&&!result&&<fieldset disabled={busy}><legend>{session.purpose} · 正式答题</legend>{session.questions.map(q=><section key={q.id}><p>{q.prompt}</p>{q.options.map(o=><label key={o.id}><input type="radio" name={q.id} checked={answers[q.id]===o.id} onChange={()=>setAnswers(old=>({...old,[q.id]:o.id}))}/>{o.text}</label>)}</section>)}<Button disabled={Object.keys(answers).length!==session.questions.length} onClick={()=>dispatch(`/teaching/assessments/${session.id}/submissions`,{answers})}>正式交卷</Button></fieldset>}
 {pending&&<Button disabled={busy} onClick={()=>dispatch(pending.path,pending.body)}>重试待确认原事件</Button>}{result&&<Message>成绩已保存：正确 {result.correctCount}；是否属于合格评量请查看五层报告。可继续关联真实作答来源到计划任务。</Message>}{error&&<Message error>{error}</Message>}
 </details>;
}
