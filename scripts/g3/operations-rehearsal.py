#!/usr/bin/env python3
"""Exercise prepared operations against the newly installed rehearsal only."""
from security import require
import argparse
import base64
from datetime import datetime, timedelta, timezone
from types import SimpleNamespace
import wave
import importlib.util
from ipaddress import IPv4Network
import json
import os
from pathlib import Path
import subprocess
import time
import urllib.request
import urllib.error
import uuid

spec=importlib.util.spec_from_file_location('operations',Path(__file__).with_name('personal-beta.py'))
ops=importlib.util.module_from_spec(spec)
spec.loader.exec_module(ops)


def install_rehearsal(root, java, node, subnets):
    campaign = 'northstar-g3-install-s1-beta-b-' + str(time.time_ns())
    candidate = ops.ROOT
    identity = ops.g3.candidate_identity(candidate)
    proof_dir = root.parent / (root.name + '-synthetic-inputs')
    proof_dir.mkdir(parents=True, mode=0o700)
    expected = ops.installation_identity(identity, candidate, root, campaign, 53308)
    now = datetime.now(timezone.utc)
    approval_id = campaign + '-synthetic-only'
    approval = dict(expected, status='APPROVED', synthetic_fixture=True, approval_id=approval_id,
        approved_by='isolated rehearsal fixture', approval_time=now.isoformat(), expires_at=(now + timedelta(hours=2)).isoformat(),
        human_confirmation='APPROVE ' + approval_id + ' ' + expected['installer_script_manifest_sha'],
        allowed_actions=['install', 'initialize_content'])
    from security import file_manifest
    review = dict(status='APPROVED', synthetic_fixture=True, reviewed_by='isolated rehearsal fixture', review_time=now.isoformat(),
        content_manifest=file_manifest(candidate/'content'), text_correct=True, text_audio_match=True,
        questions_answers_correct=True, text_rights_confirmed=True, audio_rights_confirmed=True,
        personal_beta_allowed=True, audio_segments_reviewed=list(range(1, 11)),
        text_rights_proof='synthetic fixture', audio_rights_proof='synthetic fixture', rights_scope='isolated rehearsal only')
    ops.save(proof_dir/'approval.json', approval)
    ops.save(proof_dir/'review.json', review)
    return ops.install(SimpleNamespace(root=root, candidate=candidate, rehearsal=True, test_campaign=campaign,
        java=java, node=node, test_subnets=subnets, approval_record=proof_dir/'approval.json', content_signoff=proof_dir/'review.json'))


def synthetic_audio(folder):
    source = folder/'synthetic-silence.wav'
    destination = folder/'synthetic-silence.m4a'
    with wave.open(str(source), 'wb') as wav:
        wav.setparams((1, 2, 16000, 16000, 'NONE', 'not compressed'))
        wav.writeframes(bytes(32000))
    subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', str(source), str(destination)], check=True)
    return destination.read_bytes()


def seed_knowledge_fixture(run, role):
    run.sql(role, """
        INSERT INTO knowledge_concept(id,kind,canonical_key,sense_key)
          VALUES ('beta-b-fixture','vocabulary','beside','beta-b-fixture');
        SET @revision=UUID(), @occurrence=UUID();
        INSERT INTO knowledge_concept_revision(id,concept_id,revision_no,display_name,explanation,source_ref,reviewer,review_status,reviewed_at)
          VALUES (@revision,'beta-b-fixture',1,'beside','Synthetic rehearsal fixture','isolated rehearsal','rehearsal fixture','confirmed',UTC_TIMESTAMP(3));
        INSERT INTO knowledge_occurrence(id,concept_id,revision_id,lesson_id,version_id,scope,usage_json)
          VALUES (@occurrence,'beta-b-fixture',@revision,'demo-01','demo-01-v2','lesson','{}');
        INSERT INTO exercise_knowledge(exercise_id,occurrence_id,version_id,concept_id,role)
          VALUES ('demo-01-v2-s06-dictation',@occurrence,'demo-01-v2','beta-b-fixture','target');
    """)


def main():
    os.umask(0o077)
    parser=argparse.ArgumentParser()
    parser.add_argument('--root',type=Path,required=True)
    parser.add_argument('--install', action='store_true')
    parser.add_argument('--java', type=Path)
    parser.add_argument('--node', type=Path, default=Path(ops.DEFAULT_NODE))
    parser.add_argument('--test-subnets', nargs=2, type=IPv4Network, metavar=('SOURCE', 'RESTORE'),
                        help='Optional unused private IPv4 subnets for an isolated rehearsal')
    args=parser.parse_args()
    args.root=args.root.resolve()
    sandbox = ops.ROOT/'.local/g3-s1'
    require(args.root.is_relative_to(sandbox) and args.root != sandbox, 'Rehearsal root must be a child of .local/g3-s1')
    if args.test_subnets:
        source, restore = args.test_subnets
        require(args.install and source.is_private and restore.is_private and not source.overlaps(restore),
                'Supply two distinct private subnets for a new rehearsal only')
    if args.install:
        install_rehearsal(args.root, args.java, args.node, [str(net) for net in args.test_subnets or ()])
    config=json.loads((args.root/'operations.json').read_text())
    require((config['campaign'].startswith('northstar-g3-install-')), 'SecurityGuardError: operations-rehearsal.py:25')
    run=ops.open_run(config);role=config['role']
    result=dict(status='BLOCKED',formalInstallation='NOT_EXECUTED',configRoot=str(args.root.relative_to(ops.ROOT)))
    evidence=run.out
    print('Private evidence:',evidence,flush=True)
    try:
        run.start(role)
        result['start']=ops.launch(config)
        result['runningStatus']=ops.status(config)
        base='http://127.0.0.1:3100/api/v1'
        def request(path,body=None,cookie=None,method=None,expected_account=None):
            headers={'Origin':'http://127.0.0.1:3100','Content-Type':'application/json','X-Northstar-Request':'local-workspace'}
            if cookie:headers['Cookie']=cookie
            if expected_account:headers['X-Northstar-Account']=expected_account
            req=urllib.request.Request(base+path,data=json.dumps(body).encode() if body is not None else None,headers=headers,method=method)
            with urllib.request.urlopen(req,timeout=20) as response:
                raw=response.read()
                value = json.loads(raw) if raw and 'json' in response.headers.get('Content-Type','') else raw
                return value,response.headers.get('Set-Cookie')
        email='operations-'+str(time.time_ns())+'@example.invalid'
        password=uuid.uuid4().hex+'-Synthetic-Only'
        account,cookie=request('/auth/register',dict(email=email,password=password,displayName='Operations synthetic'))
        cookie=cookie.split(';')[0]
        request('/writing/draft',dict(lessonId='demo-01',versionId='demo-01-v2',text='I can help beside the blue bench.',rowVersion=0),cookie,'PUT')
        event=str(uuid.uuid4())
        request('/writing/revisions',dict(eventId=event,lessonId='demo-01',versionId='demo-01-v2',text='I can help beside the blue bench.',draftVersion=1,parentRevisionId=None),cookie)
        lesson = dict(lessonId='demo-01', versionId='demo-01-v2')
        sentence = dict(lesson, sentenceId='demo-01-v2-s06')
        seed_knowledge_fixture(run, role)
        quiz_path = '/quiz?lessonId=demo-01&versionId=demo-01-v2'
        _, other_cookie = request('/auth/register', dict(email='other-'+str(time.time_ns())+'@example.invalid',
            password=password,displayName='Operations synthetic B'))
        other_cookie = other_cookie.split(';')[0]
        for login in (cookie, other_cookie):
            request('/exercises/demo-01-v2-s06-dictation/attempts', dict(sentence, eventId=str(uuid.uuid4()),
                text='Please put them behind the blue bench.', audioPlayed=True, answerExposed=False,
                clientOccurredAt=datetime.now(timezone.utc).isoformat()), login)
            quiz, _ = request(quiz_path, cookie=login)
            request('/quiz/attempts', dict(lesson, eventId=str(uuid.uuid4()),
                answers={q['id']:q['options'][0]['id'] for q in quiz['questions']}, clientOccurredAt=datetime.now(timezone.utc).isoformat()), login)
        audio = synthetic_audio(evidence)
        upload, _ = request('/recordings', dict(sentence, eventId=str(uuid.uuid4()), createdAt=datetime.now(timezone.utc).isoformat(),
            mimeType='audio/mp4', durationMs=1000, audioBase64=base64.b64encode(audio).decode()), cookie)
        media_url = '/recordings/' + upload['id'] + '/audio'
        require(request(media_url, cookie=cookie)[0] == audio, 'Source media bytes differed')
        try:
            request(media_url, cookie=other_cookie)
            raise AssertionError('Other account can read source audio')
        except urllib.error.HTTPError as error:
            require(error.code == 404, 'Expected a private recording to return 404')
        try:
            request('/auth/logout', {}, other_cookie, expected_account=account['id'])
            raise AssertionError('Stale page could change the active account session')
        except urllib.error.HTTPError as error:
            require(error.code == 409, 'Expected stale account to return 409')
        packages = []
        for login in (cookie, other_cookie):
            envelope, _ = request('/data/export', cookie=login)
            preview, _ = request('/data/import-preview', envelope, login)
            require(preview['valid'], 'Own export did not pass preview')
            packages.append(json.loads(envelope['payloadJson'])['tables'])
        for index, tables in enumerate(packages):
            own = {row[0] for row in tables['quiz_run']['rows']}
            links = {row[0] for row in tables['quiz_run_item']['rows']}
            require(bool(own) and links == own and not own.intersection(row[0] for row in packages[1-index]['quiz_run']['rows']),
                'Quiz export includes another account or misses own details')
            known_attempts = {row[0] for row in tables['exercise_attempt']['rows']}
            linked = {row[0] for row in tables['attempt_knowledge']['rows']}
            require(bool(linked) and linked <= known_attempts, 'Knowledge export includes another account or misses own details')
            require('assessment_observation' not in tables and not tables['auth_session']['rows'], 'Export included private operational rows')
        result['twoAccountExportIsolation'] = 'PASS'
        result['staleSessionWrite'] = 'PASS'
        run.sample(role,'operations-live')
        history=run.history(role,'operations-before')
        # Session last-seen timestamps are not mutated by read-only status calls.
        before=run.snapshot(role,'operations-before')
        result['stop']=ops.stop(config)
        result['stoppedStatus']=ops.status(config)
        result['restart']=ops.launch(config)
        user,_=request('/auth/session',cookie=cookie)
        require((user['id']==account['id']), 'SecurityGuardError: operations-rehearsal.py:57')
        writing,_=request('/writing?lessonId=demo-01&versionId=demo-01-v2',cookie=cookie)
        require(('I can help beside the blue bench.' in json.dumps(writing)), 'SecurityGuardError: operations-rehearsal.py:59')
        require((run.history(role,'operations-restarted')==history), 'SecurityGuardError: operations-rehearsal.py:60')
        run.compare(before,run.snapshot(role,'operations-restarted'),'operations-restart-exact',False)
        result['dataAfterStartStop']='PASS'
        result['logs']=dict(files=[p.name for p in (args.root/'logs').glob('*.log')],rotation='10MiB x 4 per service')
        result['backup']=ops.backup(config)
        result['restore']=ops.restore(config,Path(result['backup']['folder']))
        restored=result['restore']['role']
        restored_run=ops.open_run(config)
        restored_run.identities={key:dict(value) for key,value in result['restore']['identities'].items()}
        restored_run.credentials={}
        for r,ident in restored_run.identities.items():
            restored_run.credentials[r]=json.loads((args.root/r/'credentials.json').read_text())
            ident['password']=restored_run.credentials[r]['root']
        restored_run.start(restored)
        try:
            run.compare(before,restored_run.snapshot(restored,'ops-restored'),'operations-restore-exact',False)
            require((restored_run.history(restored,'ops-restored')==history), 'SecurityGuardError: operations-rehearsal.py:74')
            result['restoreExact']='PASS'
        finally:
            restored_run.compose(restored,'stop','mysql')
        restored_config=json.loads((Path(result['restore']['operationsRoot'])/'operations.json').read_text())
        ops.launch(restored_config)
        try:
            user,restored_cookie=request('/auth/login',dict(email=email,password=password))
            require((user['id']==account['id']), 'SecurityGuardError: operations-rehearsal.py:82')
            restored_writing,_=request('/writing?lessonId=demo-01&versionId=demo-01-v2',cookie=restored_cookie.split(';')[0])
            require(('I can help beside the blue bench.' in json.dumps(restored_writing)), 'SecurityGuardError: operations-rehearsal.py:84')
            require(request(media_url, cookie=restored_cookie.split(';')[0])[0] == audio, 'Restored recording bytes differed')
            restored_exercises, _ = request('/study/stages?lessonId=demo-01&versionId=demo-01-v2', cookie=restored_cookie.split(';')[0])
            require(any(row['practiceCount'] > 0 for row in restored_exercises), 'Restored progress missing')
            result['restoredOperationsHttp']='PASS'
            result['restoredAudioBytes']='PASS'
        finally:
            ops.stop(restored_config)
        result['status']='PASS'
    finally:
        ops.stop(config)
        result['privateEvidence']=str(evidence.relative_to(ops.ROOT))
        ops.save(evidence/'RESULT.json',result)
        print(json.dumps(result,indent=2),flush=True)

if __name__=='__main__':main()
