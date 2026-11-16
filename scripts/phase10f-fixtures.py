#!/usr/bin/env python3
"""Original A/B teaching candidates; synthetic review stays isolated and explicitly labelled."""
import json,copy,hashlib,shutil
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
BASE=Path('/Users/wangshiqi/Project/NorthstarEnglish/.local/phase10e/samples')
def raw(value):return json.dumps(value,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()
def build(letter):
 source=BASE/letter;dest=ROOT/'.local/phase10f/samples'/letter
 shutil.copytree(source,dest,dirs_exist_ok=True)
 content=json.loads((dest/'package.json').read_text());manifest=json.loads((dest/'manifest.json').read_text())
 old=content['version']['id'];new=old.replace('sample-', 'teaching-')
 for file in source.rglob('*'):
  if file.is_file() and file.name not in ('package.json','manifest.json'):
   target=dest/str(file.relative_to(source)).replace(old,new);target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(file,target)
 content=json.loads(json.dumps(content,ensure_ascii=False).replace(old,new));manifest=json.loads(json.dumps(manifest,ensure_ascii=False).replace(old,new))
 # Media paths belong to the new immutable version; keep the original bytes.
 for asset in content['audioAssets']:
  oldkey=asset['storageKey'].replace(new,old);newkey=asset['storageKey']
  (dest/newkey).parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source/oldkey,dest/newkey)
 content['schemaVersion']='northstar.content.teaching.v1';content['version']['contentReadiness']='teaching_complete'
 content['lesson']['id']='teaching-'+letter;content['lesson']['slug']='teaching-'+letter
 content['packageId']='teaching-'+letter+'-v1-package';manifest['packageId']=content['packageId']
 default=content['exerciseSets'][0]
 questions_a=[('Where is the lamp?', 'Next to the window', 'Far from the window'),('Where should the clock be put?', 'Beside the lamp', 'Under the notebook'),('Which phrase can replace beside?', 'Next to', 'Far away from'),('Choose a location phrase using beside.', 'Beside the window', 'Before nine'),('Does beside describe a nearby position?', 'Yes', 'No')]
 questions_b=[('Where does the class meet?', 'Beside the river', 'Inside the bank'),('What is the purpose of the walk?', 'Observing the bridge and river', 'Buying a clock'),('How many arches do the pupils find?', 'Three', 'Five'),('Which arch is wider?', 'The middle arch', 'All are equal'),('Why do they let a cyclist pass?', 'The path is narrow', 'The bridge is closed'),('What does the bird carry?', 'Grass for its nest', 'A bank leaflet'),('Where is the nest?', 'Above the water', 'Inside the school'),('How do pupils protect the bird?', 'They watch without reaching', 'They pick up the nest'),('Why does Jon visit the small bank?', 'To ask about saving for a bicycle', 'To photograph a bird'),('What does the leaflet support?', 'Learning about savings', 'Counting bridge arches'),('What does the contrast between the two banks show?', 'A word may have different meanings', 'Both places are made of grass'),('Which summary fits the passage?', 'A walk connects observation and word meaning', 'The class repairs a clock')]
 delayed_a=[('A lamp is beside a window. Are they near each other?', 'Yes, they are next to each other', 'No, they are far apart'),('Put a clock beside a lamp: choose a paraphrase.', 'Put the clock next to the lamp', 'Put the clock far from the lamp'),('Which location is NOT beside a window?', 'Far from the window', 'Next to the window'),('Which preposition expresses next-to position?', 'Beside', 'During'),('Choose the same meaning as beside the table.', 'Next to the table', 'After the table')]
 delayed_b=[('Which two senses of bank appear?', 'River edge and financial place', 'School and bridge'),('What makes the middle arch distinct?', 'It is wider', 'It has no water below'),('Why do pupils remain on the path while watching?', 'To avoid disturbing the bird', 'To touch its nest'),('Which detail supports care for wildlife?', 'Nobody reaches toward the nest', 'A worker gives a leaflet'),('What goal motivates the savings question?', 'A bicycle', 'A camera'),('Which event follows lunch?', 'A visit to the bank', 'The class first counts the arches'),('What links the final examples in notebooks?', 'Two meanings of bank', 'Two kinds of lamp'),('Which evidence locates the bird near water?', 'The nest is above the water', 'The leaflet has numbers'),('Which event illustrates taking turns?', 'Letting a cyclist pass', 'Reading the leaflet'),('How does the teacher support Jon?', 'Reading the numbers together', 'Taking the nest home'),('What is the main contrast in paragraph meaning?', 'Natural place versus financial institution', 'Clock versus battery'),('Choose a supported inference.', 'The walk offers practical vocabulary learning', 'The bank owns every river')]
 if letter=='b':
  k=copy.deepcopy(content['knowledge'][0]);k.update(occurrenceId=new+'-narrative',conceptId='original-narrative-evidence',kind='pattern',canonicalKey='narrative evidence',senseKey='source-supported-summary',term='narrative evidence',meaning='从叙述中提取证据并概括');content['knowledge'].append(k)
 for index,eid in enumerate(default['exerciseIds']):
  q=next(x for x in content['exercises'] if x['id']==eid);prompt,correct,wrong=(questions_a if letter=='a' else questions_b)[index]
  q.update(prompt=prompt,options=[dict(id=eid+'-a',text=correct),dict(id=eid+'-b',text=wrong)],answerKey=eid+'-a',explanation='本地预置讲解：核对原创课文证据。')
  if letter=='b':q['occurrenceIds']=[new+'-narrative'];q['sentenceIds']=[x['id'] for x in content['sentences']]
 delay=copy.deepcopy(default);delay['id']=new+'-delayed';delay['purpose']='delayed';delay['exerciseIds']=[]
 for index,eid in enumerate(default['exerciseIds']):
  original=next(x for x in content['exercises'] if x['id']==eid);q=copy.deepcopy(original);q['id']=eid+'-d';prompt,correct,wrong=(delayed_a if letter=='a' else delayed_b)[index];q.update(prompt=prompt,options=[dict(id=q['id']+'-a',text=correct),dict(id=q['id']+'-b',text=wrong)],answerKey=q['id']+'-a')
  # A held-out item identity is kept distinct; same scenario is NOT transfer evidence.
  content['exercises'].append(q);delay['exerciseIds'].append(q['id'])
 content['exerciseSets'].append(delay)
 version=new;prefix='plan-'+letter
 tasks=[dict(taskId=prefix+'-quiz',versionId=version,kind='exercise_set',title='独立基础题' if letter=='a' else '论点与证据题',evidenceRule='all_exercises_submitted',setId=default['id'],assessmentPurpose='immediate',contextGroupId='repair-room' if letter=='a' else 'community-debate',scenarioKey='repair-dialogue' if letter=='a' else 'public-argument'),
 dict(taskId=prefix+'-delayed',versionId=version,kind='exercise_set',title='24–72小时延迟复测',evidenceRule='all_exercises_submitted',setId=delay['id'],assessmentPurpose='delayed',contextGroupId='repair-room' if letter=='a' else 'community-debate',scenarioKey='repair-dialogue' if letter=='a' else 'public-argument'),
 dict(taskId=prefix+'-writing',versionId=version,kind='writing',title='基础句型应用' if letter=='a' else '独立观点与修订',evidenceRule='submitted_revision',prompt='Write three original instructions about a repair.' if letter=='a' else 'Explain your view on a shared community space and revise it after feedback.',sourceSentenceIds=[content['sentences'][0]['id']]),
 dict(taskId=prefix+'-recording',versionId=version,kind='recording_output',title='主动复述',evidenceRule='recording_playback',sourceSentenceIds=[content['sentences'][0]['id']])]
 def step(name,phase,refs,required=True,deps=(),**extra):return dict(stepId=name,phase=phase,objectiveIds=['goal-'+letter],taskRefs=refs,required=required,recommended=True,prerequisiteStepIds=list(deps),completionRule='all_task_evidence',**extra)
 plan=dict(planId=prefix,planVersion=1,objectives=[dict(objectiveId='goal-'+letter,description='听辨基础句型并复述' if letter=='a' else '整体理解、观点表达及修订')],omittedPhases={'diagnostic':'使用即时客观练习作为起点','comprehension':'理解问题合并在客观练习中','intensive':'复用六Tab中的本地预置讲解'},steps=[
 step('practice','practice',[prefix+'-quiz']),step('output','output',[prefix+'-recording'] if letter=='a' else [prefix+'-writing']),step('feedback','feedback',[prefix+'-recording'] if letter=='a' else [prefix+'-writing'],feedbackTaskRefs=[prefix+'-recording'] if letter=='a' else [prefix+'-writing']),step('delayed','delayed',[prefix+'-delayed'],policyVersion='local_evidence_v1',window='24_72h')])
 content['learningPlan']=plan;content['learningTasks']=tasks
 config=ROOT/'content/teaching-v1'/letter;config.mkdir(parents=True,exist_ok=True);(config/'teaching.json').write_text(json.dumps(dict(schemaVersion=content['schemaVersion'],reviewStatus='pending_review',learningPlan=plan,learningTasks=tasks),ensure_ascii=False,indent=2)+'\n')
 # Source originals remain unreviewed. These copies are only synthetic contract fixtures.
 for record in content['sources']:record.update(reviewStatus='confirmed',reviewer='synthetic-10f-NOT-human-review')
 for asset in content['audioAssets']:asset['alignment'].update(status='verified',reviewer='synthetic-10f-NOT-human-listening',reviewedAt='2026-11-05T00:00:00Z')
 manifest['proofreading'].update(status='confirmed',revision=1,reviewer='synthetic-10f-NOT-human-review',reviewedAt='2026-11-05T00:00:00Z')
 data=raw(content);manifest.update(rawSha256=hashlib.sha256(data).hexdigest(),contentSha256=hashlib.sha256(data).hexdigest())
 (dest/'package.json').write_bytes(data);(dest/'manifest.json').write_bytes(raw(manifest))
 return content
if __name__=='__main__':
 a=build('a');b=build('b')
 for number in range(1,5):
  c=copy.deepcopy(a if number<=2 else b);c['learningPlan']['planId']+='-book'+str(number)
  c['learningPlan']['objectives'][0]['description']=['听辨与问答','叙事与时态','复杂句与概括','论证与独立写作'][number-1]
  p=ROOT/'content/teaching-v1/fixtures'/('book-'+str(number)+'.json');p.parent.mkdir(exist_ok=True);p.write_text(json.dumps(c,ensure_ascii=False,indent=2)+'\n')
 print('A/B synthetic bundles and four configuration fixtures created; NOT human review or textbook ingestion')
