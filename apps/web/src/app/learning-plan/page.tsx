import { Suspense } from 'react';
import { PlanEntry } from '@/components/teaching/PlanEntry';
export default function Page(){return <Suspense fallback={<p>正在读取教学计划…</p>}><PlanEntry/></Suspense>;}
