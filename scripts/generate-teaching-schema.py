#!/usr/bin/env python3
"""Generate teaching-v1 from core-v1 plus this explicit extension."""
import copy,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
s=copy.deepcopy(json.loads((root/'apps/api/src/main/resources/catalog/core-v1.schema.json').read_text()))
def obj(properties,required=None):return dict(type='object',additionalProperties=False,properties=properties,required=list(properties) if required is None else required)
def array(items):return dict(type='array',items=items,minItems=1,maxItems=100,uniqueItems=True)
id={'$ref':'#/$defs/id'};text=dict(type='string',minLength=1,maxLength=4000);ids=array(id)
s['$defs']['set']['properties']['purpose']={'enum':['practice','immediate','delayed','transfer']}
s['title']='Northstar teaching-v1';s['properties']['schemaVersion']={'const':'northstar.content.teaching.v1'}
s['$defs']['version']['properties']['contentReadiness']={'const':'teaching_complete'}
s['required']+=['learningPlan','learningTasks']
s['properties']['learningPlan']=obj(dict(planId=id,planVersion=dict(type='integer',minimum=1),objectives=array(obj(dict(objectiveId=id,description=text))),
 omittedPhases=dict(type='object',additionalProperties=text),steps=array(obj(dict(stepId=id,phase=dict(enum=['diagnostic','comprehension','intensive','practice','output','feedback','delayed']),objectiveIds=ids,taskRefs=ids,required=dict(type='boolean'),recommended=dict(type='boolean'),prerequisiteStepIds=dict(type='array',items=id,uniqueItems=True,maxItems=100),completionRule=dict(const='all_task_evidence'),feedbackTaskRefs=ids,policyVersion=dict(const='local_evidence_v1'),window=dict(enum=['24_72h','day7'])),['stepId','phase','objectiveIds','taskRefs','required','recommended','prerequisiteStepIds','completionRule']))))
s['properties']['learningTasks']=array(obj(dict(taskId=id,versionId=id,kind=dict(enum=['exercise_set','writing','recording_output']),title=text,evidenceRule=dict(enum=['all_exercises_submitted','submitted_revision','recording_playback']),setId=id,prompt=text,sourceSentenceIds=ids,assessmentPurpose=dict(enum=['immediate','delayed','transfer']),contextGroupId=id,scenarioKey=id),['taskId','versionId','kind','title','evidenceRule']))
(root/'apps/api/src/main/resources/catalog/teaching-v1.schema.json').write_text(json.dumps(s,ensure_ascii=False,indent=2)+'\n')
