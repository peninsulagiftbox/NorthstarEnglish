'use client';
import { useEffect,useState } from 'react';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import { request } from '@/lib/api/catalog';
import { enqueue,deliver,pendingCommand,type Command } from '@/lib/persistence/outbox';
import { Button,Card,Message } from '@/components/ui/Primitives';
import { AssessmentTask } from './AssessmentTask';
type Definition={available:boolean;plan?:{planId:string;objectives:{objectiveId:string;description:string}[]};instances?:{id:string}[]};
type Instance={id:string;tasks:{taskId:string;kind:string;state:string}[];completionLabel:string};
export function PlanEntry(){
 const params=useSearchParams(),lesson=params.get('lessonId'),version=params.get('versionId');
 const [definition,setDefinition]=useState<Definition|null>(null),[instance,setInstance]=useState<Instance|null>(null),[error,setError]=useState(''),[pending,setPending]=useState<Command|null>(null),[busy,setBusy]=useState(false),[retry,setRetry]=useState(0);
 const key=`plan-entry:${version}`;
 useEffect(()=>{let active=true;if(!lesson||!version)return;request<Definition>(`/teaching/plans?lessonId=${encodeURIComponent(lesson)}&versionId=${encodeURIComponent(version)}`).then(async d=>{if(!active)return;setDefinition(d);if(d.instances?.length){const i=await request<Instance>(`/teaching/instances/${d.instances[0].id}`);if(active)setInstance(i);}}).catch(e=>{if(active)setError(e.message);});pendingCommand(key).then(p=>{if(active)setPending(p??null);}).catch(e=>{if(active)setError(e.message);});return()=>{active=false;};},[lesson,version,key,retry]);
 async function create(){if(!definition?.plan)return;setBusy(true);try{const command=await pendingCommand(key)??await enqueue(key,'/teaching/instances',{planId:definition.plan.planId,selectedTaskIds:[]});setPending(command);setInstance(await deliver<Instance>(key,command));setPending(null);setError('');}catch(e){setError((e as Error).message);}finally{setBusy(false);}}
 if(!lesson||!version)return <Message error>请从课程目录选择具体课程与版本。</Message>;
 return <Card><h1>教学计划与独立评量</h1><p>{lesson} · {version}</p><p className="muted">此入口先读取目标与题目，不读取课文或标准答案。若先打开课文、看过答案或得到提示，相关样本会被保守排除。教学配置通过不代表学习者已经掌握。</p>{error&&<Message error>{error}<Button onClick={()=>{setError('');setRetry(x=>x+1);}}>重新读取</Button></Message>}{!definition&&!error&&<Message>正在读取教学目标…</Message>}{definition?.available===false&&<p>本版本没有已验收教学计划，仍可进入课文。</p>}{definition?.plan&&<ul>{definition.plan.objectives.map(o=><li key={o.objectiveId}>{o.description}</li>)}</ul>}{definition?.available&&!instance&&<Button disabled={busy} onClick={create}>{pending?'重试创建原事件':'选择本课必需任务'}</Button>}{instance&&<><p>必需任务 {instance.completionLabel}</p>{instance.tasks.filter(t=>t.kind==='exercise_set').map(t=><AssessmentTask key={t.taskId} instanceId={instance.id} taskId={t.taskId}/>)}</>}<p><Link className="button" href={`/lesson/${encodeURIComponent(lesson)}?version=${encodeURIComponent(version)}`}>进入六Tab工作台与输出任务</Link></p><Link href="/reports">查看五层证据报告</Link></Card>;
}
