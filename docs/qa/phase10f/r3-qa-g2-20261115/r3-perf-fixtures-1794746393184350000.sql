START TRANSACTION;
INSERT INTO user_account(id,display_name) VALUES('f542d968-b067-512e-8b27-8871788b30c6','Synthetic performance account');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1fd65c2e-8c06-593b-8588-bf37c43d3865',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ebbb7937-2668-53ad-85e9-42c78daceed0','1fd65c2e-8c06-593b-8588-bf37c43d3865',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ebbb7937-2668-53ad-85e9-42c78daceed0','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('36461c19-fa38-5e39-812f-2c4c8008d422',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'de017b79-ec51-5165-a5ea-96f74307fe55','36461c19-fa38-5e39-812f-2c4c8008d422',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('de017b79-ec51-5165-a5ea-96f74307fe55','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9652bd1c-540b-50d5-8cff-1a120735dc5c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ce7e0d48-afff-5aaf-8670-f44703df9d96','9652bd1c-540b-50d5-8cff-1a120735dc5c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ce7e0d48-afff-5aaf-8670-f44703df9d96','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2f62fec2-2d35-50fb-b736-a9fe54fed19a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e6653697-47b5-5226-a3df-2b912c923b96','2f62fec2-2d35-50fb-b736-a9fe54fed19a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e6653697-47b5-5226-a3df-2b912c923b96','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('14b44842-16c0-5e91-9702-8ca747edd3fc',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e84013bb-4612-5b7d-8c37-6212e494c908','14b44842-16c0-5e91-9702-8ca747edd3fc',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e84013bb-4612-5b7d-8c37-6212e494c908','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e5d563ce-4550-5cf3-adcd-7b86cae4927d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd0904919-e747-5ed2-83b8-2ab307907239','e5d563ce-4550-5cf3-adcd-7b86cae4927d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d0904919-e747-5ed2-83b8-2ab307907239','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('43e9d882-693e-5f2a-a5ff-d6ca5fe214a4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0fdea74b-f5ca-5b92-bec2-6b59788af7d8','43e9d882-693e-5f2a-a5ff-d6ca5fe214a4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0fdea74b-f5ca-5b92-bec2-6b59788af7d8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6749b687-d9f4-5bdd-b50b-37109e504a48',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e1b742ef-4e55-5095-809a-4aa1672bad63','6749b687-d9f4-5bdd-b50b-37109e504a48',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e1b742ef-4e55-5095-809a-4aa1672bad63','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c96c430e-f4e1-5d11-a3ea-7cf2621c9bc3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '83caaf72-9653-5ef5-824d-f66507ba4fc3','c96c430e-f4e1-5d11-a3ea-7cf2621c9bc3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('83caaf72-9653-5ef5-824d-f66507ba4fc3','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0d5b5841-1a7d-59c5-96f0-ab2c37d5f531',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2f23e884-66ea-5ed6-85ec-e9c665755d58','0d5b5841-1a7d-59c5-96f0-ab2c37d5f531',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2f23e884-66ea-5ed6-85ec-e9c665755d58','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('fd5fc90b-14bf-55c3-9611-8aa475614f6a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '81514586-ab08-5860-8e6d-46c0d3ca3340','fd5fc90b-14bf-55c3-9611-8aa475614f6a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('81514586-ab08-5860-8e6d-46c0d3ca3340','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6a360f3b-b19c-5cbe-8475-09e0ae773ba0',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a49128f1-8820-5960-8534-f82a8d869f29','6a360f3b-b19c-5cbe-8475-09e0ae773ba0',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a49128f1-8820-5960-8534-f82a8d869f29','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9ac13ae8-bf4b-5b6d-b26e-513e4a088d71',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '8144e0ee-5d9f-5b0a-a2f7-52945c60451b','9ac13ae8-bf4b-5b6d-b26e-513e4a088d71',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('8144e0ee-5d9f-5b0a-a2f7-52945c60451b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('858b3287-ead7-54d4-9161-13faf8a3e5d6',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3ec79733-da93-5508-bb4b-e1550c2baca4','858b3287-ead7-54d4-9161-13faf8a3e5d6',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3ec79733-da93-5508-bb4b-e1550c2baca4','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6a0f818e-ba6a-5a44-9051-e17430d0d1df',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '10e6a304-5a83-5ac4-8a46-b80e115a07a3','6a0f818e-ba6a-5a44-9051-e17430d0d1df',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('10e6a304-5a83-5ac4-8a46-b80e115a07a3','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1b79cb1d-2101-5884-ab46-c1f6c4d9833e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd5a185a3-1f92-5bca-8adc-0257670c19a5','1b79cb1d-2101-5884-ab46-c1f6c4d9833e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d5a185a3-1f92-5bca-8adc-0257670c19a5','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f0dc691e-6494-52cb-87e6-8b9717a5f55f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd72dc450-9cdf-5af2-89c1-2498cdce7af1','f0dc691e-6494-52cb-87e6-8b9717a5f55f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d72dc450-9cdf-5af2-89c1-2498cdce7af1','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('272257f7-4fd6-56a0-80c5-774f800d24d4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '05a62dd4-d010-5897-ad8d-d4f0e1d28798','272257f7-4fd6-56a0-80c5-774f800d24d4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('05a62dd4-d010-5897-ad8d-d4f0e1d28798','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7caea153-5190-5b1f-8b5c-c99b26561c46',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '16852d44-599d-589d-97b5-f808ded075cb','7caea153-5190-5b1f-8b5c-c99b26561c46',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('16852d44-599d-589d-97b5-f808ded075cb','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6d7d4bd0-9f20-5a9b-9865-15ae30a804bb',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'aaef2d88-ae13-54f4-a703-91807b6ced4e','6d7d4bd0-9f20-5a9b-9865-15ae30a804bb',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('aaef2d88-ae13-54f4-a703-91807b6ced4e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('499083ff-7801-502e-b653-3a5a87a9ce49',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '119a371d-f671-5277-a5d3-97272827cc54','499083ff-7801-502e-b653-3a5a87a9ce49',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('119a371d-f671-5277-a5d3-97272827cc54','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d0246e64-5322-5734-87c6-91dcb9428549',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd2a73919-ec36-5303-9ccc-5a8500ab3734','d0246e64-5322-5734-87c6-91dcb9428549',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d2a73919-ec36-5303-9ccc-5a8500ab3734','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2784e921-dd31-59de-9fbd-a45f57a7c9e3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3dc5f6f0-e3f2-5cf3-83ce-9622b218a46d','2784e921-dd31-59de-9fbd-a45f57a7c9e3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3dc5f6f0-e3f2-5cf3-83ce-9622b218a46d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('78bbcb7d-aff0-5b95-b231-73f4818e19a3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd2e6acef-8bb4-504b-983d-21de06992f55','78bbcb7d-aff0-5b95-b231-73f4818e19a3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d2e6acef-8bb4-504b-983d-21de06992f55','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ce942304-76f5-5f4d-9d8a-8b9c0e839331',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9180040d-e648-5ffb-875c-1b264694c599','ce942304-76f5-5f4d-9d8a-8b9c0e839331',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9180040d-e648-5ffb-875c-1b264694c599','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6f3a6877-5d16-557e-8c32-a8f881bdd91b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd6e8c810-5b4e-55cf-9c8c-d73bc647076e','6f3a6877-5d16-557e-8c32-a8f881bdd91b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d6e8c810-5b4e-55cf-9c8c-d73bc647076e','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d6075a92-f0b3-5f27-8b6e-da6a10012031',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '072233ea-b415-5134-bd7c-128c4e317c78','d6075a92-f0b3-5f27-8b6e-da6a10012031',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('072233ea-b415-5134-bd7c-128c4e317c78','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('81c9d54f-ef55-5bf4-887a-429b4cdaae2a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1aece904-c86d-5b69-be76-20f241eb7373','81c9d54f-ef55-5bf4-887a-429b4cdaae2a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1aece904-c86d-5b69-be76-20f241eb7373','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1ac59aca-40c9-508d-9013-a12344f8eef7',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'cd0201c2-3923-590d-bd0e-dd01a8239800','1ac59aca-40c9-508d-9013-a12344f8eef7',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('cd0201c2-3923-590d-bd0e-dd01a8239800','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6c615ab2-7234-587a-a7f7-5030a253b6ac',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1160f609-124b-5ec9-8414-f5ff2ced30af','6c615ab2-7234-587a-a7f7-5030a253b6ac',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1160f609-124b-5ec9-8414-f5ff2ced30af','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6aa07d0f-59a3-5cb8-922f-9fd70f5d3dae',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '09e5e76d-c413-5459-a5b8-21ed5d73b6f0','6aa07d0f-59a3-5cb8-922f-9fd70f5d3dae',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('09e5e76d-c413-5459-a5b8-21ed5d73b6f0','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('72a78f93-8c03-53b9-8103-22631d6d8607',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '88aa2843-00f1-5857-97a7-60dad33b97df','72a78f93-8c03-53b9-8103-22631d6d8607',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('88aa2843-00f1-5857-97a7-60dad33b97df','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a3a58c98-d1c6-57c3-9624-7aa3a394f88a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3656af84-1991-5e6d-a0cf-772392e5dbc8','a3a58c98-d1c6-57c3-9624-7aa3a394f88a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3656af84-1991-5e6d-a0cf-772392e5dbc8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a2a5a214-3e6a-51ac-9d68-f59aeba12b83',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '49bc5240-45b5-5403-9782-bc6d583a71c5','a2a5a214-3e6a-51ac-9d68-f59aeba12b83',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('49bc5240-45b5-5403-9782-bc6d583a71c5','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0494a1ca-b22a-58b2-af30-d970e0f6c215',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '74bc48d6-c810-56cb-bd12-db89ce71c510','0494a1ca-b22a-58b2-af30-d970e0f6c215',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('74bc48d6-c810-56cb-bd12-db89ce71c510','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('b1758ff2-77c5-5e24-8401-ed4924a75012',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9703a6d2-94f2-5e25-8d14-f38fb881af69','b1758ff2-77c5-5e24-8401-ed4924a75012',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9703a6d2-94f2-5e25-8d14-f38fb881af69','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5930f78f-b1ad-5619-aa91-6b56acdb55db',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '878d12eb-4fc0-5114-8b50-bff4e377d3de','5930f78f-b1ad-5619-aa91-6b56acdb55db',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('878d12eb-4fc0-5114-8b50-bff4e377d3de','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('bcb151b8-f0db-5460-9f53-806683ac0f99',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '005d0403-6f8b-598e-a5b8-b8fdfedc38aa','bcb151b8-f0db-5460-9f53-806683ac0f99',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('005d0403-6f8b-598e-a5b8-b8fdfedc38aa','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c5d45688-07cf-5eec-8026-45dea33ed647',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2104d2a2-9ac5-5b93-be36-3f3c40f799b1','c5d45688-07cf-5eec-8026-45dea33ed647',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2104d2a2-9ac5-5b93-be36-3f3c40f799b1','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e5de022c-3e82-5f1b-85fb-eb9bb7165167',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ab8acd63-cd30-51f2-8300-2811cbcf0987','e5de022c-3e82-5f1b-85fb-eb9bb7165167',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ab8acd63-cd30-51f2-8300-2811cbcf0987','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0e17da5d-85eb-5bff-90b2-703b1e25541e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6ef394de-20f7-5d20-8094-fe116da706de','0e17da5d-85eb-5bff-90b2-703b1e25541e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6ef394de-20f7-5d20-8094-fe116da706de','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dd5ddd3d-08ee-5775-8899-c5f24f916b38',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '8276a973-8de7-5ca2-a8d6-610adc195934','dd5ddd3d-08ee-5775-8899-c5f24f916b38',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('8276a973-8de7-5ca2-a8d6-610adc195934','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('98435a37-0be0-53f0-924c-8ed3c4db68b4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'bce7f207-4912-5c37-94cc-78924e79ab2a','98435a37-0be0-53f0-924c-8ed3c4db68b4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('bce7f207-4912-5c37-94cc-78924e79ab2a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('cb65d898-e6f0-5ee5-8097-ee90bd9c87ab',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '20a6789e-5903-5fd6-ac4b-1d73459c2a6a','cb65d898-e6f0-5ee5-8097-ee90bd9c87ab',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('20a6789e-5903-5fd6-ac4b-1d73459c2a6a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('04ff1764-6cab-534d-9df2-fc4fd9d440b0',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '991867ba-83ed-51cb-b953-7d82cd2aaf3f','04ff1764-6cab-534d-9df2-fc4fd9d440b0',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('991867ba-83ed-51cb-b953-7d82cd2aaf3f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e6d014ce-8fbd-5942-9932-8b07b45d5ef4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '308ad7d6-687a-5e2a-96b0-6a2e2ecc48bf','e6d014ce-8fbd-5942-9932-8b07b45d5ef4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('308ad7d6-687a-5e2a-96b0-6a2e2ecc48bf','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5ebebcf5-1a2e-5db1-ad06-e4a408c4bacd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5b47ebc0-3f2d-5de7-b65d-e533a9a7478a','5ebebcf5-1a2e-5db1-ad06-e4a408c4bacd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5b47ebc0-3f2d-5de7-b65d-e533a9a7478a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('fe849d64-8745-5145-a260-f920c41937d1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b6e9ecd6-2412-5b09-9425-e7ff7b9c606f','fe849d64-8745-5145-a260-f920c41937d1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b6e9ecd6-2412-5b09-9425-e7ff7b9c606f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7e5433d0-1795-5b9f-8beb-d70db3b91708',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '79086126-7dc4-531a-8a2d-f52aa1c5d89f','7e5433d0-1795-5b9f-8beb-d70db3b91708',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('79086126-7dc4-531a-8a2d-f52aa1c5d89f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8ab86224-49f9-5c74-bfa7-8adc44259c6b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '08c67093-3e05-5446-879b-e2403cb95036','8ab86224-49f9-5c74-bfa7-8adc44259c6b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('08c67093-3e05-5446-879b-e2403cb95036','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('12042b63-41b4-5316-8710-5a3daccbfb2c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'f35e5809-0934-53af-a346-6b582fb2d4ac','12042b63-41b4-5316-8710-5a3daccbfb2c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('f35e5809-0934-53af-a346-6b582fb2d4ac','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5d0b57b4-9d06-5bd1-9530-c2aae87cb6f3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a4af70fd-7dd9-5ed6-8c50-e476f490524f','5d0b57b4-9d06-5bd1-9530-c2aae87cb6f3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a4af70fd-7dd9-5ed6-8c50-e476f490524f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('15556438-c447-5e4b-acfe-8e6fbbc2cdf5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5d0b6438-0c65-597c-9996-8ba22fb788b1','15556438-c447-5e4b-acfe-8e6fbbc2cdf5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5d0b6438-0c65-597c-9996-8ba22fb788b1','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('56ef881f-5904-53f3-b2b9-1619bc46b1ca',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e8b8a1e9-73c7-5d7e-9326-76fd246134e0','56ef881f-5904-53f3-b2b9-1619bc46b1ca',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e8b8a1e9-73c7-5d7e-9326-76fd246134e0','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('90707009-d157-539e-bc3c-e27b84aafae3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'dcff5ce6-f446-5a96-8cca-bda3ff6a08c3','90707009-d157-539e-bc3c-e27b84aafae3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('dcff5ce6-f446-5a96-8cca-bda3ff6a08c3','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('29b12209-7966-5273-bbec-6740763b8b66',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '471d2d59-d1b0-5f7e-9add-42666e77a4c6','29b12209-7966-5273-bbec-6740763b8b66',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('471d2d59-d1b0-5f7e-9add-42666e77a4c6','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('15fafb74-d258-54c3-87f3-599068c99a19',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ee51e8ae-8ea3-5ca6-aea8-9eed5f7a9849','15fafb74-d258-54c3-87f3-599068c99a19',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ee51e8ae-8ea3-5ca6-aea8-9eed5f7a9849','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('bad47279-20b6-51b5-bdb9-045e795e4c64',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2893af92-4a42-52ea-9d0a-b63c2648ee42','bad47279-20b6-51b5-bdb9-045e795e4c64',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2893af92-4a42-52ea-9d0a-b63c2648ee42','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('bca4f443-f6e3-508d-91b5-52a92d6449b4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4bb1706f-2b49-57e4-9ddf-bfdb80f790df','bca4f443-f6e3-508d-91b5-52a92d6449b4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4bb1706f-2b49-57e4-9ddf-bfdb80f790df','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f89da229-7292-54da-9889-b41bd0d355e4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '59f70e41-7531-524f-8bb0-b87ab3aec06d','f89da229-7292-54da-9889-b41bd0d355e4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('59f70e41-7531-524f-8bb0-b87ab3aec06d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1b71760a-3ea5-5bdf-96c5-f9e47be21aff',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1d20db4a-c384-5e74-82e9-a192a5d08702','1b71760a-3ea5-5bdf-96c5-f9e47be21aff',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1d20db4a-c384-5e74-82e9-a192a5d08702','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d340ddeb-4865-5ee2-b1eb-0fb6d0113c95',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '752d8b3a-c35d-5f6f-ba94-1e7e6089e662','d340ddeb-4865-5ee2-b1eb-0fb6d0113c95',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('752d8b3a-c35d-5f6f-ba94-1e7e6089e662','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c2301f2e-9a6f-5021-ad13-c5735b06ce30',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b92e1d3a-782b-59b7-a506-9add6a369e6a','c2301f2e-9a6f-5021-ad13-c5735b06ce30',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b92e1d3a-782b-59b7-a506-9add6a369e6a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c83d39b6-84bd-5623-a94d-921bd5834d20',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'df7c1366-50cb-5c64-978c-7c795101c0b6','c83d39b6-84bd-5623-a94d-921bd5834d20',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('df7c1366-50cb-5c64-978c-7c795101c0b6','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('4dcbf63b-ba4e-5aff-9351-291a2e54d9aa',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '10571077-6da7-52fa-a350-5ebe9e50bb14','4dcbf63b-ba4e-5aff-9351-291a2e54d9aa',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('10571077-6da7-52fa-a350-5ebe9e50bb14','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('845056de-5844-52c5-92d5-af6cd1e8658e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4e6da61d-e3fb-574d-95ac-ddbcb4e129b5','845056de-5844-52c5-92d5-af6cd1e8658e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4e6da61d-e3fb-574d-95ac-ddbcb4e129b5','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5b165567-ebff-58bc-821e-fac4eef546c2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c533827b-6207-50c6-a127-e00316dc933d','5b165567-ebff-58bc-821e-fac4eef546c2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c533827b-6207-50c6-a127-e00316dc933d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e8ee5fc3-99a6-53e1-9f46-070d93f0d621',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4ade563b-f0ec-51ce-b67c-7e94ff5c0ddf','e8ee5fc3-99a6-53e1-9f46-070d93f0d621',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4ade563b-f0ec-51ce-b67c-7e94ff5c0ddf','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2aaeae58-565c-5c9d-bc29-ff50110e31f7',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '93ea2e19-1736-5681-af13-fc29d8df63d8','2aaeae58-565c-5c9d-bc29-ff50110e31f7',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('93ea2e19-1736-5681-af13-fc29d8df63d8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('66ed2e4b-ffd2-5766-80b2-c21a84e18665',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5bcc2b0e-68aa-558d-9879-43d8d4a3b1dd','66ed2e4b-ffd2-5766-80b2-c21a84e18665',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5bcc2b0e-68aa-558d-9879-43d8d4a3b1dd','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('580d9477-bff3-5e32-9164-9c6ad86171ba',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e9c97c2a-7c4e-59b7-bef7-2dd8ae62bb12','580d9477-bff3-5e32-9164-9c6ad86171ba',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e9c97c2a-7c4e-59b7-bef7-2dd8ae62bb12','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ae232bc6-a4e5-5190-a883-a5083017a48e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9ac4b673-809a-5a4f-85c8-c31ff97b80b1','ae232bc6-a4e5-5190-a883-a5083017a48e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9ac4b673-809a-5a4f-85c8-c31ff97b80b1','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7cdae5a4-b6ce-5647-85ea-61ba5f3343ce',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3b165fa4-6e05-5a18-a542-9ba3799e8f51','7cdae5a4-b6ce-5647-85ea-61ba5f3343ce',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3b165fa4-6e05-5a18-a542-9ba3799e8f51','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f51e4255-bce3-5a6e-9a09-0d7ff0c8ea92',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1ea36123-52eb-5add-bc1f-e88b86ff5b22','f51e4255-bce3-5a6e-9a09-0d7ff0c8ea92',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1ea36123-52eb-5add-bc1f-e88b86ff5b22','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('60a0dfeb-f3be-53c6-8d58-e38e2b3793ee',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1bddee84-f0aa-5b15-b170-64059d14b656','60a0dfeb-f3be-53c6-8d58-e38e2b3793ee',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1bddee84-f0aa-5b15-b170-64059d14b656','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8cda38b5-8398-5110-9662-b7750d9b2801',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a70a7edc-e020-505d-a43c-6cf2e3df4101','8cda38b5-8398-5110-9662-b7750d9b2801',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a70a7edc-e020-505d-a43c-6cf2e3df4101','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d547d113-ffd6-5324-a43b-9dc31b5439fd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'de05a144-38f6-5c66-aee0-269e12ab83ec','d547d113-ffd6-5324-a43b-9dc31b5439fd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('de05a144-38f6-5c66-aee0-269e12ab83ec','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('59ba927e-102a-5ffe-8414-b743e50401f1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ec87e4c9-a892-51d2-86a7-ee15bd77f5f4','59ba927e-102a-5ffe-8414-b743e50401f1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ec87e4c9-a892-51d2-86a7-ee15bd77f5f4','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d2c503f7-2397-5c4b-8300-347e06e7808d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2998acfb-d853-5777-8006-ba498733586b','d2c503f7-2397-5c4b-8300-347e06e7808d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2998acfb-d853-5777-8006-ba498733586b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('28e6c8b2-c7e7-5652-ad76-b79244f399cd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4f3698b3-e69d-50bb-9470-23830899b3e1','28e6c8b2-c7e7-5652-ad76-b79244f399cd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4f3698b3-e69d-50bb-9470-23830899b3e1','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('09e38f80-176b-5495-a40b-5e7fc12816c4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'f3bd7556-3b7d-5dde-975c-8f23d52c489f','09e38f80-176b-5495-a40b-5e7fc12816c4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('f3bd7556-3b7d-5dde-975c-8f23d52c489f','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('878cb52b-8626-5095-ad36-ebab7463f58b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4d3e11b0-5f5e-5bb5-92c9-3e0a125c4db6','878cb52b-8626-5095-ad36-ebab7463f58b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4d3e11b0-5f5e-5bb5-92c9-3e0a125c4db6','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('76a299cf-8333-5e75-85b6-7f87af8fd441',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6b9873c2-1360-5602-b786-8504d9be97a7','76a299cf-8333-5e75-85b6-7f87af8fd441',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6b9873c2-1360-5602-b786-8504d9be97a7','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8bb62816-fa1d-5559-bf71-ada62b75517b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '99e1a689-c9e5-534a-9eba-ae80c0bb6138','8bb62816-fa1d-5559-bf71-ada62b75517b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('99e1a689-c9e5-534a-9eba-ae80c0bb6138','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f097e76c-5f71-537d-851a-1bd0535486d5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '826d394a-91db-580a-abae-906e8c27f070','f097e76c-5f71-537d-851a-1bd0535486d5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('826d394a-91db-580a-abae-906e8c27f070','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ce6d484e-bbed-5f99-8176-74cae60e8cb1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b096cea7-c53a-56d6-a0f7-bb405e1dcf32','ce6d484e-bbed-5f99-8176-74cae60e8cb1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b096cea7-c53a-56d6-a0f7-bb405e1dcf32','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f9c79d19-a9b3-50a3-91de-79952f342169',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '28de2bdb-28ea-5dba-b76f-430fb05ad333','f9c79d19-a9b3-50a3-91de-79952f342169',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('28de2bdb-28ea-5dba-b76f-430fb05ad333','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('abf36145-127f-5f39-90d1-2bb7c45b63c3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '31cb9cf6-1592-5da7-8811-e141c828e48b','abf36145-127f-5f39-90d1-2bb7c45b63c3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('31cb9cf6-1592-5da7-8811-e141c828e48b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6532a783-3af0-5dda-868e-cbcf0166fc6a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5df2da19-59a2-5bad-a360-4cca9d5a8ec0','6532a783-3af0-5dda-868e-cbcf0166fc6a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5df2da19-59a2-5bad-a360-4cca9d5a8ec0','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e063f054-64ea-5c84-bcf5-9e697e81c34e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b880a25e-85ef-5c97-bf03-0cc757063b67','e063f054-64ea-5c84-bcf5-9e697e81c34e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b880a25e-85ef-5c97-bf03-0cc757063b67','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('106d38a0-f619-599d-b2ac-b372f814cd43',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b2ad173a-581c-5b15-93ef-77505c02583b','106d38a0-f619-599d-b2ac-b372f814cd43',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b2ad173a-581c-5b15-93ef-77505c02583b','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7a012d51-70e8-594b-9e6c-6677674fc626',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7ce233d0-d1af-5c83-90d9-97bec856fed2','7a012d51-70e8-594b-9e6c-6677674fc626',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7ce233d0-d1af-5c83-90d9-97bec856fed2','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('85fcfe43-afe1-583c-a9d5-fc0a6e8a1d37',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5d40d7fd-b2b5-5414-acdf-754d90508662','85fcfe43-afe1-583c-a9d5-fc0a6e8a1d37',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5d40d7fd-b2b5-5414-acdf-754d90508662','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a3c22c93-e307-566f-ab4d-2e57dc7d30c4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '543246d2-9c97-5405-8f25-8a3d96f746b0','a3c22c93-e307-566f-ab4d-2e57dc7d30c4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('543246d2-9c97-5405-8f25-8a3d96f746b0','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d3baa67e-4aa4-5dd5-b3d7-7dd53ce87d24',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '71922c48-71d3-5323-829c-d8a4ddc5b9fe','d3baa67e-4aa4-5dd5-b3d7-7dd53ce87d24',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('71922c48-71d3-5323-829c-d8a4ddc5b9fe','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('55c23ad7-a8b6-55ee-85a7-28406b0083e6',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7ce6085b-ed1c-5247-ab9e-9838225692a2','55c23ad7-a8b6-55ee-85a7-28406b0083e6',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7ce6085b-ed1c-5247-ab9e-9838225692a2','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('657d5511-49d4-55c1-9aad-a3c52b0df8d8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ed346f23-be66-57b5-9f99-cf8ab75cf21d','657d5511-49d4-55c1-9aad-a3c52b0df8d8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ed346f23-be66-57b5-9f99-cf8ab75cf21d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dc0e7daf-14d5-5bda-9936-3a44715fab9e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '92f9539d-92a7-594b-a200-ecfab79d9578','dc0e7daf-14d5-5bda-9936-3a44715fab9e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('92f9539d-92a7-594b-a200-ecfab79d9578','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('42dfc927-d84d-59b4-8466-a84f6da42d08',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'bbbe120c-0871-5d69-bbec-2f34e2a75806','42dfc927-d84d-59b4-8466-a84f6da42d08',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('bbbe120c-0871-5d69-bbec-2f34e2a75806','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('76ace328-c35d-5eb6-9942-405208b4d3e8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '24dd1cbc-a798-5d39-ad12-7aa4884a8091','76ace328-c35d-5eb6-9942-405208b4d3e8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('24dd1cbc-a798-5d39-ad12-7aa4884a8091','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('28678953-5239-583a-a900-cbc7dc692174',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd968f03d-3c56-5650-9226-50c8a282d17c','28678953-5239-583a-a900-cbc7dc692174',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d968f03d-3c56-5650-9226-50c8a282d17c','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a39f8e6b-5b64-5eb9-b025-c505b072d487',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'dc8e30ea-67e1-58b5-86df-03bd5dbe7c37','a39f8e6b-5b64-5eb9-b025-c505b072d487',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('dc8e30ea-67e1-58b5-86df-03bd5dbe7c37','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5936e67d-1ac1-5ba2-a59c-11bd3f66eeee',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'bbc470d2-a1e7-5a82-9ef6-25702d30258b','5936e67d-1ac1-5ba2-a59c-11bd3f66eeee',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('bbc470d2-a1e7-5a82-9ef6-25702d30258b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('be1fd71f-66b6-58c0-90b3-ad838602dab6',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c15a57aa-886c-5493-91ec-cdfc31b999be','be1fd71f-66b6-58c0-90b3-ad838602dab6',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c15a57aa-886c-5493-91ec-cdfc31b999be','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3782d988-5fc0-54c1-a23d-948a83e86cea',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6a485cb0-c160-58e0-9327-7f6a2cf5034c','3782d988-5fc0-54c1-a23d-948a83e86cea',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6a485cb0-c160-58e0-9327-7f6a2cf5034c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8e8631e1-ef68-5078-a7bf-c3131a69665d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '31843e7a-0968-5820-a5bb-acb1c310e2cf','8e8631e1-ef68-5078-a7bf-c3131a69665d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('31843e7a-0968-5820-a5bb-acb1c310e2cf','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f1a3f357-151b-5366-91af-eb8aca411f24',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '004267aa-bf92-52c8-bb8b-9981ea2902ee','f1a3f357-151b-5366-91af-eb8aca411f24',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('004267aa-bf92-52c8-bb8b-9981ea2902ee','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9f1a452e-9c48-5353-9622-d0bcbe63bad9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4d71bacf-5333-5e07-9cc3-3c5f107c81b5','9f1a452e-9c48-5353-9622-d0bcbe63bad9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4d71bacf-5333-5e07-9cc3-3c5f107c81b5','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('bab46f71-518c-57dc-9166-16f2a38b27e9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c58d0f58-171a-5d92-83d2-bf3ee35ca715','bab46f71-518c-57dc-9166-16f2a38b27e9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c58d0f58-171a-5d92-83d2-bf3ee35ca715','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('b83abab2-9078-574a-a0ba-bd0eacd44751',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9c742343-f964-5f7c-8ef8-9b5a671aae8c','b83abab2-9078-574a-a0ba-bd0eacd44751',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9c742343-f964-5f7c-8ef8-9b5a671aae8c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('10674d86-2b6e-5fda-bf14-3ce34e2d277b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '573599a5-b289-5e9d-90f0-d61c7344946c','10674d86-2b6e-5fda-bf14-3ce34e2d277b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('573599a5-b289-5e9d-90f0-d61c7344946c','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dc6f299d-0155-5d17-b586-1d78ceea5e93',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ff3a0f12-ed7b-5e0b-b7f2-091fd3980f2d','dc6f299d-0155-5d17-b586-1d78ceea5e93',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ff3a0f12-ed7b-5e0b-b7f2-091fd3980f2d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c1bccec4-a9e7-5722-be15-eafd7fccc205',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '212e24ac-e321-5a0f-90e7-ca4caef96d20','c1bccec4-a9e7-5722-be15-eafd7fccc205',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('212e24ac-e321-5a0f-90e7-ca4caef96d20','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8153353b-3531-5d77-8733-ec24b32c92ca',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'dad3da3e-959c-5034-b039-7709b4cebbf8','8153353b-3531-5d77-8733-ec24b32c92ca',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('dad3da3e-959c-5034-b039-7709b4cebbf8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('31f5719b-693b-58b7-b6a9-56b14ee2e63f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'eec37a97-5ad3-5e95-9b29-1af4b9445b0f','31f5719b-693b-58b7-b6a9-56b14ee2e63f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('eec37a97-5ad3-5e95-9b29-1af4b9445b0f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9e16a286-7fb7-568f-ab8e-50cbfaff9a27',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'f7f06291-9e78-5c29-8219-9303903e91ca','9e16a286-7fb7-568f-ab8e-50cbfaff9a27',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('f7f06291-9e78-5c29-8219-9303903e91ca','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ccbf032f-e558-5b0c-b503-b80d67fb8f41',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0433a032-6292-55df-8afb-becb94a22699','ccbf032f-e558-5b0c-b503-b80d67fb8f41',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0433a032-6292-55df-8afb-becb94a22699','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('421e211b-ee80-5fb6-8c9b-f391aa15c3f3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4b5621f4-5110-588d-92a2-68c4a9a62803','421e211b-ee80-5fb6-8c9b-f391aa15c3f3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4b5621f4-5110-588d-92a2-68c4a9a62803','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3594c9f5-67f0-54b5-99a2-a86e06371d1d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '36cd234b-a794-5223-aeb8-9b97a910b52c','3594c9f5-67f0-54b5-99a2-a86e06371d1d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('36cd234b-a794-5223-aeb8-9b97a910b52c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e07d9bc7-1fa2-56ed-b302-8636207a8f13',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '46f479d0-7320-52ba-88b8-fdb6af58a645','e07d9bc7-1fa2-56ed-b302-8636207a8f13',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('46f479d0-7320-52ba-88b8-fdb6af58a645','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c3465b93-1a82-50dc-b181-2cfa45a7c1a5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '81c70b04-1d20-53e8-b74a-ef62aa0b9aa4','c3465b93-1a82-50dc-b181-2cfa45a7c1a5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('81c70b04-1d20-53e8-b74a-ef62aa0b9aa4','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a885710b-10c3-5cab-87df-fe6776a354f7',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e6947e3d-e653-56ca-b387-822822140f3e','a885710b-10c3-5cab-87df-fe6776a354f7',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e6947e3d-e653-56ca-b387-822822140f3e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('83fc68af-672b-5bca-8df9-f0f32556f1dd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '71dcfe8f-897e-5a8a-94cf-6990fd6a4d3e','83fc68af-672b-5bca-8df9-f0f32556f1dd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('71dcfe8f-897e-5a8a-94cf-6990fd6a4d3e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('38e3667c-b938-5a7c-9344-7c9cf52abbd2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '56565e81-b4a1-5675-91df-bea5060df87a','38e3667c-b938-5a7c-9344-7c9cf52abbd2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('56565e81-b4a1-5675-91df-bea5060df87a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('67b07f1d-efb3-59a7-96f7-dc5927cecacb',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '043a1816-9025-54f4-86b3-f8b567b20036','67b07f1d-efb3-59a7-96f7-dc5927cecacb',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('043a1816-9025-54f4-86b3-f8b567b20036','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9899d20f-3481-5a0f-8078-192f4059599f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '88722e1b-3eb4-5a23-bb85-99f10e7900aa','9899d20f-3481-5a0f-8078-192f4059599f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('88722e1b-3eb4-5a23-bb85-99f10e7900aa','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('707cbe0f-d26b-5010-9e21-349e977adc6d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b2dbf5e9-76e9-54c7-8ece-11215b1ebc2a','707cbe0f-d26b-5010-9e21-349e977adc6d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b2dbf5e9-76e9-54c7-8ece-11215b1ebc2a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3933b469-0c6c-5ef5-86bf-dafe58d77904',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6b6d0a05-467f-5985-9b22-81fbf19f7337','3933b469-0c6c-5ef5-86bf-dafe58d77904',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6b6d0a05-467f-5985-9b22-81fbf19f7337','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a59a5033-c51a-5874-a5f0-0402a593a974',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '65655cd0-be8b-510c-b69c-52c5e6c16c7b','a59a5033-c51a-5874-a5f0-0402a593a974',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('65655cd0-be8b-510c-b69c-52c5e6c16c7b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('af2693bb-86ab-5d93-b882-a17d16b5190e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd3f9e80a-4c44-5d56-bebc-28df1053968c','af2693bb-86ab-5d93-b882-a17d16b5190e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d3f9e80a-4c44-5d56-bebc-28df1053968c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2dd02161-39a9-541d-af01-bd35aba1ee5c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e34b25ae-4046-5e49-98b3-2f6f6a719269','2dd02161-39a9-541d-af01-bd35aba1ee5c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e34b25ae-4046-5e49-98b3-2f6f6a719269','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1b272de1-5978-5d1b-a71e-1379d61c947e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9b5b3e48-6df9-5d1b-8d2a-b0e43506c28d','1b272de1-5978-5d1b-a71e-1379d61c947e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9b5b3e48-6df9-5d1b-8d2a-b0e43506c28d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1ac0e08d-b52d-5327-8d4d-1dd4ad5e252a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '15f9dec1-1c89-58b3-9f82-01f087e83682','1ac0e08d-b52d-5327-8d4d-1dd4ad5e252a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('15f9dec1-1c89-58b3-9f82-01f087e83682','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5d9a7efe-28b7-5769-832c-8cd284548b04',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0b764edb-c61d-5e65-8625-187b9dc3ecb0','5d9a7efe-28b7-5769-832c-8cd284548b04',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0b764edb-c61d-5e65-8625-187b9dc3ecb0','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('83d5d174-b7eb-53e7-b953-26595f6b2bcd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9988c445-4148-5797-87a3-ed472e770414','83d5d174-b7eb-53e7-b953-26595f6b2bcd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9988c445-4148-5797-87a3-ed472e770414','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3fdbee6d-3e56-589a-aff3-aa159572bd99',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'eb088dd7-3c32-5e3d-aead-bbe682067e83','3fdbee6d-3e56-589a-aff3-aa159572bd99',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('eb088dd7-3c32-5e3d-aead-bbe682067e83','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('596b40e2-9b40-573f-bddb-ffb9bb484814',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e74cac87-c64a-5fc3-b6d6-b1210e5a25ad','596b40e2-9b40-573f-bddb-ffb9bb484814',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e74cac87-c64a-5fc3-b6d6-b1210e5a25ad','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('cf0bc5af-7d5c-5503-ab14-c9497880752e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '60649a2e-6eea-5860-bba4-d1a2f026e0bc','cf0bc5af-7d5c-5503-ab14-c9497880752e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('60649a2e-6eea-5860-bba4-d1a2f026e0bc','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('051cd12e-5908-5f17-aa93-4f3c662d4a5e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '28bb5382-c997-501d-9eec-66859b58f590','051cd12e-5908-5f17-aa93-4f3c662d4a5e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('28bb5382-c997-501d-9eec-66859b58f590','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('efdc93b7-1aaa-50c2-bfbc-5cd62bdd3c58',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '27aad2f2-337e-524e-9b68-4dfb51490772','efdc93b7-1aaa-50c2-bfbc-5cd62bdd3c58',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('27aad2f2-337e-524e-9b68-4dfb51490772','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5886f256-bd04-54b2-bf5c-b9bf443c9d0b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd45efcf6-a718-5366-affd-772c3d684cac','5886f256-bd04-54b2-bf5c-b9bf443c9d0b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d45efcf6-a718-5366-affd-772c3d684cac','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f38fef87-7f13-5193-9757-c735e585bb90',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7fcae083-5c94-584c-9b1d-b497c636563c','f38fef87-7f13-5193-9757-c735e585bb90',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7fcae083-5c94-584c-9b1d-b497c636563c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('4f11f620-db25-5b20-b78a-bbc65d3e0e35',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '8b7648a2-4c05-5337-b7be-422303ca2224','4f11f620-db25-5b20-b78a-bbc65d3e0e35',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('8b7648a2-4c05-5337-b7be-422303ca2224','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('25864b89-2ad9-5d8d-925c-f87bf3e6959b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6aa2fec6-e151-5fe9-9261-7969d7ac056c','25864b89-2ad9-5d8d-925c-f87bf3e6959b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6aa2fec6-e151-5fe9-9261-7969d7ac056c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('b3ce6044-c826-5245-9490-d7f54ff8bfec',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b92871e5-09c6-5389-be8b-7e559dade034','b3ce6044-c826-5245-9490-d7f54ff8bfec',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b92871e5-09c6-5389-be8b-7e559dade034','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a48007f3-e825-5687-9274-1890d119b45d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '15be4877-b8bc-5223-9b2b-c6b39de491ac','a48007f3-e825-5687-9274-1890d119b45d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('15be4877-b8bc-5223-9b2b-c6b39de491ac','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5fb74225-32ec-5882-b3ff-8ec03f7e4632',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ff85a7e5-e30b-5216-8528-69d7330b652f','5fb74225-32ec-5882-b3ff-8ec03f7e4632',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ff85a7e5-e30b-5216-8528-69d7330b652f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('426c1368-d918-5ebf-9298-19a49841551d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '632721f3-4d4e-5755-a19e-d4a90d713409','426c1368-d918-5ebf-9298-19a49841551d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('632721f3-4d4e-5755-a19e-d4a90d713409','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f100d926-6d34-59a3-b000-9afae3a6edd8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '007821f4-653a-5c96-b135-580baa7c713f','f100d926-6d34-59a3-b000-9afae3a6edd8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('007821f4-653a-5c96-b135-580baa7c713f','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8011b8ce-1fd1-52c4-b87d-9ff506263c0f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'f1be1d37-e7ec-58c2-96ba-95a72a777132','8011b8ce-1fd1-52c4-b87d-9ff506263c0f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('f1be1d37-e7ec-58c2-96ba-95a72a777132','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1052b50c-a2a5-550f-861a-ae9ab1b5969f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd7f8cc01-57fb-5372-a261-0897f744a552','1052b50c-a2a5-550f-861a-ae9ab1b5969f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d7f8cc01-57fb-5372-a261-0897f744a552','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3b6f5e00-2626-56d5-9932-86b48ec80906',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6d96a8d2-5ded-5cd1-b84e-e6e1044d80d3','3b6f5e00-2626-56d5-9932-86b48ec80906',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6d96a8d2-5ded-5cd1-b84e-e6e1044d80d3','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d894466a-e072-5ad9-9931-905a42014cae',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'dfdc459a-0b7f-59c2-8db4-d89520bdb8fc','d894466a-e072-5ad9-9931-905a42014cae',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('dfdc459a-0b7f-59c2-8db4-d89520bdb8fc','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2489b146-63f8-56b6-b129-a0dd8a44025e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '73d47207-7874-5dec-8fef-2a315efb0010','2489b146-63f8-56b6-b129-a0dd8a44025e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('73d47207-7874-5dec-8fef-2a315efb0010','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7ac30fca-cbac-5db3-8752-e679e19c9cdb',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '18588ef8-e7f5-5718-b2e6-5167391df787','7ac30fca-cbac-5db3-8752-e679e19c9cdb',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('18588ef8-e7f5-5718-b2e6-5167391df787','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6ada1a4f-95ef-55ae-b968-1ac22a8126d3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd1d5e0e8-742d-576b-8401-4f9a8ab01335','6ada1a4f-95ef-55ae-b968-1ac22a8126d3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d1d5e0e8-742d-576b-8401-4f9a8ab01335','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7c2c222d-fca2-59a1-a9b1-d0cf3d50bab8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5f14864f-6192-5ea4-9461-0bbb22b76b87','7c2c222d-fca2-59a1-a9b1-d0cf3d50bab8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5f14864f-6192-5ea4-9461-0bbb22b76b87','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ffab32c0-07a4-565b-9021-9b9db0c0457f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '26ec0d24-e594-5e7e-908f-fc67491cdac9','ffab32c0-07a4-565b-9021-9b9db0c0457f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('26ec0d24-e594-5e7e-908f-fc67491cdac9','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dc2c1444-9e7d-5c8b-8f47-68356bc23a1d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2696bae5-4254-5100-9708-c15eba2342bb','dc2c1444-9e7d-5c8b-8f47-68356bc23a1d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2696bae5-4254-5100-9708-c15eba2342bb','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('b0b15257-f032-5a1c-8a2e-a7dd8a0bfe7e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '30cc3667-95bc-57f2-8218-18fcf217967a','b0b15257-f032-5a1c-8a2e-a7dd8a0bfe7e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('30cc3667-95bc-57f2-8218-18fcf217967a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1eb35f71-7ab9-5cdd-9cac-ec188b324515',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9b06fb66-c27b-5a57-a416-24653eec7d5b','1eb35f71-7ab9-5cdd-9cac-ec188b324515',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9b06fb66-c27b-5a57-a416-24653eec7d5b','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('bb2c9a63-384b-5860-959e-9115216772d2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '29438f57-eecb-5ebb-bb02-306e1063c6ad','bb2c9a63-384b-5860-959e-9115216772d2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('29438f57-eecb-5ebb-bb02-306e1063c6ad','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0788f3c1-409e-5dd4-896f-af69e9dedf7f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0bd7d7ba-69a9-54b8-8ce9-acb0a5b0b290','0788f3c1-409e-5dd4-896f-af69e9dedf7f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0bd7d7ba-69a9-54b8-8ce9-acb0a5b0b290','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8c72e916-1ca7-5ee3-b3a3-3524decf675c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1002776d-38e8-515c-b09b-55cd3a38d26d','8c72e916-1ca7-5ee3-b3a3-3524decf675c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1002776d-38e8-515c-b09b-55cd3a38d26d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c562d95c-3d14-504e-b64c-1efc87e5c54f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a6f2c02a-7c71-550b-b04b-fd311eadb795','c562d95c-3d14-504e-b64c-1efc87e5c54f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a6f2c02a-7c71-550b-b04b-fd311eadb795','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ff854890-7b36-5d8a-951d-e400f987f944',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '48fa4d78-ec54-50fb-9289-17c06647f397','ff854890-7b36-5d8a-951d-e400f987f944',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('48fa4d78-ec54-50fb-9289-17c06647f397','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('060f8d3c-1f07-5d03-88c5-57523edf80cd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6226845c-674e-5837-9778-8d68115cdc13','060f8d3c-1f07-5d03-88c5-57523edf80cd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6226845c-674e-5837-9778-8d68115cdc13','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0ff789b2-df22-53d6-af76-75af02cbb5f5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'efa62ae8-013d-54dc-8604-98751248ecc6','0ff789b2-df22-53d6-af76-75af02cbb5f5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('efa62ae8-013d-54dc-8604-98751248ecc6','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a5614479-72c3-5932-8533-8620721a2cc3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '52301c24-b65c-548c-8be0-019c3bfefe65','a5614479-72c3-5932-8533-8620721a2cc3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('52301c24-b65c-548c-8be0-019c3bfefe65','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d56f0924-327e-53f1-8d5c-38666df580dc',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '65584731-7220-530f-8046-0d003dc15e6d','d56f0924-327e-53f1-8d5c-38666df580dc',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('65584731-7220-530f-8046-0d003dc15e6d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0fd07c1c-d258-5833-ae3b-149153494ab1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '19722483-f46f-5e0c-816d-87e9e0f6ab8f','0fd07c1c-d258-5833-ae3b-149153494ab1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('19722483-f46f-5e0c-816d-87e9e0f6ab8f','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('933e0ba4-baec-51ee-8c02-ff7b4f574fea',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'fea4e90d-f871-5e99-92fa-eace11fa4b64','933e0ba4-baec-51ee-8c02-ff7b4f574fea',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('fea4e90d-f871-5e99-92fa-eace11fa4b64','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dce7f28d-9b25-5efa-8aba-99f879c6fade',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '52d56bb3-5b36-5748-bb93-9bf645111b32','dce7f28d-9b25-5efa-8aba-99f879c6fade',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('52d56bb3-5b36-5748-bb93-9bf645111b32','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1fb34eae-3c0e-5dc4-9a2b-dfe5fb75ba95',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7830d4ca-e5b7-5471-a91c-f56a850ad962','1fb34eae-3c0e-5dc4-9a2b-dfe5fb75ba95',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7830d4ca-e5b7-5471-a91c-f56a850ad962','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3df41a12-9685-55bd-b7e2-cc750eaec827',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '371e71ed-78ef-5591-a8a2-20441c532a09','3df41a12-9685-55bd-b7e2-cc750eaec827',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('371e71ed-78ef-5591-a8a2-20441c532a09','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e55a4a91-92f8-5362-8301-cb6be0ea88de',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c9bed829-d142-5c1b-ba50-9813e9c1a209','e55a4a91-92f8-5362-8301-cb6be0ea88de',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c9bed829-d142-5c1b-ba50-9813e9c1a209','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('011fc7a7-d683-5aba-afb0-c7d235d16bd0',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '888a96f4-e870-58a5-bbd0-ea54c36e00fc','011fc7a7-d683-5aba-afb0-c7d235d16bd0',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('888a96f4-e870-58a5-bbd0-ea54c36e00fc','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('cc918bad-a09f-58d4-bdd7-4702c782df9d',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b02abac1-edf9-59fb-891a-d518dc9ce766','cc918bad-a09f-58d4-bdd7-4702c782df9d',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b02abac1-edf9-59fb-891a-d518dc9ce766','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('de631776-7423-5f6a-b168-a0e3597116b4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '656213ea-ceca-5be5-8fe5-53dc55c206e8','de631776-7423-5f6a-b168-a0e3597116b4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('656213ea-ceca-5be5-8fe5-53dc55c206e8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e7722713-658f-5992-9073-0adaecf0c998',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e62ff03d-0682-5a8d-8c40-5fceb632bad9','e7722713-658f-5992-9073-0adaecf0c998',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e62ff03d-0682-5a8d-8c40-5fceb632bad9','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5d59960e-2b37-57f1-b490-130fb7b76d47',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'eae8cf08-4baa-5c60-a0b8-83802fa2c739','5d59960e-2b37-57f1-b490-130fb7b76d47',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('eae8cf08-4baa-5c60-a0b8-83802fa2c739','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0fd2456b-51ed-56ea-897d-6c8abab0bdc8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e4648678-f6b6-539d-8f84-ded6e058bca4','0fd2456b-51ed-56ea-897d-6c8abab0bdc8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e4648678-f6b6-539d-8f84-ded6e058bca4','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a2df0a6f-f73d-5cf6-ad20-7ee68a7b5fef',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'efbccb6c-0b11-5c3a-8445-871bd1074eee','a2df0a6f-f73d-5cf6-ad20-7ee68a7b5fef',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('efbccb6c-0b11-5c3a-8445-871bd1074eee','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('32008706-60fa-5214-ab8b-c8f181b4e77f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '60f6a01f-db94-5875-8a73-667df8d47378','32008706-60fa-5214-ab8b-c8f181b4e77f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('60f6a01f-db94-5875-8a73-667df8d47378','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1cee729a-06fc-5425-9956-b3605db2995f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9bb2cf88-61bc-5f42-8360-512cf0a078ea','1cee729a-06fc-5425-9956-b3605db2995f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9bb2cf88-61bc-5f42-8360-512cf0a078ea','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a439f41b-2178-5e9e-85d4-a25ea5bbbfa6',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd4451893-84aa-5f66-ad84-8d143dbdda43','a439f41b-2178-5e9e-85d4-a25ea5bbbfa6',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d4451893-84aa-5f66-ad84-8d143dbdda43','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('198a22e2-a0d8-5d32-93d1-c49fc61befa1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '17dbb369-a4de-5b9a-9629-fe4250003709','198a22e2-a0d8-5d32-93d1-c49fc61befa1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('17dbb369-a4de-5b9a-9629-fe4250003709','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c51da9fd-2cdc-55bd-a0d7-3ccf1a8e12f1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'fe337cb9-0e81-5d72-bf3a-410bee6c1b13','c51da9fd-2cdc-55bd-a0d7-3ccf1a8e12f1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('fe337cb9-0e81-5d72-bf3a-410bee6c1b13','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('70ad6274-489b-52d9-bdd6-3c39e910af86',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'cc10541c-ab04-5c4d-8c84-587b53c72c9b','70ad6274-489b-52d9-bdd6-3c39e910af86',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('cc10541c-ab04-5c4d-8c84-587b53c72c9b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('03acc84d-efa7-54d2-9865-2a8a55bb93f1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9e304d40-d9f6-5047-91ea-10f40e127e54','03acc84d-efa7-54d2-9865-2a8a55bb93f1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9e304d40-d9f6-5047-91ea-10f40e127e54','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2f286187-f9e5-5b63-8b83-616fc5f331fd',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '25f0a056-c3dd-5a7e-8c3e-a878e12ac4a5','2f286187-f9e5-5b63-8b83-616fc5f331fd',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('25f0a056-c3dd-5a7e-8c3e-a878e12ac4a5','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5f3c3b50-4318-5353-a08f-b1c3a0e7ccb5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '55f779fe-4457-5110-9d5f-ab9cde288e59','5f3c3b50-4318-5353-a08f-b1c3a0e7ccb5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('55f779fe-4457-5110-9d5f-ab9cde288e59','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6eea76dc-4dc3-54b7-b334-7038231d21d9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a08723cf-bf79-5445-8cda-46ea007c2ee7','6eea76dc-4dc3-54b7-b334-7038231d21d9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a08723cf-bf79-5445-8cda-46ea007c2ee7','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a1fe10cd-a9e9-56d7-982f-569bc4e0a16b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1499950e-6d12-5cee-86d8-c6b98cb15d27','a1fe10cd-a9e9-56d7-982f-569bc4e0a16b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1499950e-6d12-5cee-86d8-c6b98cb15d27','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('320e92ac-f08a-5c6f-bc66-6db3effe9084',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0a1c1da5-33e7-5fcd-b22f-3674db51944e','320e92ac-f08a-5c6f-bc66-6db3effe9084',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0a1c1da5-33e7-5fcd-b22f-3674db51944e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('611839b9-a529-571f-aa85-cfd51e0aabd8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5d029d60-e07f-5c04-8412-fbd279200fa0','611839b9-a529-571f-aa85-cfd51e0aabd8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5d029d60-e07f-5c04-8412-fbd279200fa0','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ba227021-ad6f-5e72-b2e2-9412dbc2b5ab',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '015a4dea-c190-5aed-9c24-71f26a5e7070','ba227021-ad6f-5e72-b2e2-9412dbc2b5ab',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('015a4dea-c190-5aed-9c24-71f26a5e7070','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e0d8b4af-0709-568e-a9b2-c79f869b194e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '980f53eb-25cb-5785-a8d5-e648b7443a56','e0d8b4af-0709-568e-a9b2-c79f869b194e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('980f53eb-25cb-5785-a8d5-e648b7443a56','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('2b1bca8f-770f-5deb-97d2-55a6858c3c25',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9b32e529-0935-5459-a910-3676db7d2c03','2b1bca8f-770f-5deb-97d2-55a6858c3c25',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9b32e529-0935-5459-a910-3676db7d2c03','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e2404719-ece7-517d-8d62-236e51a2701e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd576d951-5416-5d4d-ae16-d40d7f3a7e12','e2404719-ece7-517d-8d62-236e51a2701e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d576d951-5416-5d4d-ae16-d40d7f3a7e12','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('54068c28-b89b-5add-8155-2f975952bca3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'bb6bd589-3baa-56b3-94bb-aa488a693e26','54068c28-b89b-5add-8155-2f975952bca3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('bb6bd589-3baa-56b3-94bb-aa488a693e26','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a6159a7e-5543-597f-8b44-a2233d8a2eef',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b564c976-8c6f-52bf-8ed0-3ff61b07d6a4','a6159a7e-5543-597f-8b44-a2233d8a2eef',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b564c976-8c6f-52bf-8ed0-3ff61b07d6a4','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c2a42e8f-b871-5273-9281-fdece14712a2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b43e251c-281c-5730-86f1-d4036f3013a0','c2a42e8f-b871-5273-9281-fdece14712a2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b43e251c-281c-5730-86f1-d4036f3013a0','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ba2cd796-9ee0-5090-9a3a-9a3476454968',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '2a1f09a2-7ec1-50cf-8fae-3a6f881bce8b','ba2cd796-9ee0-5090-9a3a-9a3476454968',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('2a1f09a2-7ec1-50cf-8fae-3a6f881bce8b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('a234a4ce-adce-502b-b19d-8db26063f064',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '039540fa-750b-5ed1-aec2-11e792bebd5e','a234a4ce-adce-502b-b19d-8db26063f064',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('039540fa-750b-5ed1-aec2-11e792bebd5e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dcfeed0c-63db-5878-95f3-0b0705ad8675',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a13e338b-7a7f-5661-9980-edee11e3fdb9','dcfeed0c-63db-5878-95f3-0b0705ad8675',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a13e338b-7a7f-5661-9980-edee11e3fdb9','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e6868d59-12ee-5ff7-8436-56a44a9b7add',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7fe8dcad-5a67-5420-963b-0b5ad27ad75e','e6868d59-12ee-5ff7-8436-56a44a9b7add',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7fe8dcad-5a67-5420-963b-0b5ad27ad75e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c2f12709-26a4-5ae2-8abc-70666307cdc1',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '22bf9362-7de7-5edb-9ab7-beb81a29fa0c','c2f12709-26a4-5ae2-8abc-70666307cdc1',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('22bf9362-7de7-5edb-9ab7-beb81a29fa0c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('59cdf340-54a7-5b98-b177-473869752c08',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b2a67b88-7211-5933-88e6-4e4c3bebbebf','59cdf340-54a7-5b98-b177-473869752c08',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b2a67b88-7211-5933-88e6-4e4c3bebbebf','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('31fe7d4a-4053-5c6c-88a1-55cead6628ba',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4bd1271b-aa71-5dee-afb0-52b955ce6cff','31fe7d4a-4053-5c6c-88a1-55cead6628ba',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4bd1271b-aa71-5dee-afb0-52b955ce6cff','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('90fa8b34-7790-54b4-a667-67691c3a7a36',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'fa3f9b9e-c8c9-5fdb-9344-ccca6448949c','90fa8b34-7790-54b4-a667-67691c3a7a36',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('fa3f9b9e-c8c9-5fdb-9344-ccca6448949c','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('013d837c-9d24-5acf-bab0-ce3b4a8baf67',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '165be09e-f540-5236-8839-c12708eddc68','013d837c-9d24-5acf-bab0-ce3b4a8baf67',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('165be09e-f540-5236-8839-c12708eddc68','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7250fd71-f331-535e-a839-82e0e78839ea',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '0b7138e3-ac8d-592a-bd1f-3f0e53fcdf48','7250fd71-f331-535e-a839-82e0e78839ea',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('0b7138e3-ac8d-592a-bd1f-3f0e53fcdf48','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e10fdc5f-c1f3-5813-accb-0d48e8fac3d2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'cb8b32f1-818c-56ce-b8ba-76cff7ee0544','e10fdc5f-c1f3-5813-accb-0d48e8fac3d2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('cb8b32f1-818c-56ce-b8ba-76cff7ee0544','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7c20c6b4-f3c8-54f4-887c-638f3ae9bc8f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1d4395ce-e5fa-5b1d-a5bb-08ff05d8728d','7c20c6b4-f3c8-54f4-887c-638f3ae9bc8f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1d4395ce-e5fa-5b1d-a5bb-08ff05d8728d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('17c65159-57b0-5594-9e2f-a3e4e0a1e8cb',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b989d50a-15e1-5517-9ad1-f5319d46861f','17c65159-57b0-5594-9e2f-a3e4e0a1e8cb',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b989d50a-15e1-5517-9ad1-f5319d46861f','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1a1cbc31-43a5-52c5-83b5-be1525250320',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c07cccd2-bd27-5865-aec0-a7789a1b9f41','1a1cbc31-43a5-52c5-83b5-be1525250320',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c07cccd2-bd27-5865-aec0-a7789a1b9f41','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3cb63cc2-7de9-5edc-8498-78069c57c605',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9abc0a94-814f-513a-9dd8-20c46aa2b848','3cb63cc2-7de9-5edc-8498-78069c57c605',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9abc0a94-814f-513a-9dd8-20c46aa2b848','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('f0927694-a8aa-5f9d-9153-c7d4680db978',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3165f2fd-5a25-503c-97f5-5f2c861ba6f5','f0927694-a8aa-5f9d-9153-c7d4680db978',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3165f2fd-5a25-503c-97f5-5f2c861ba6f5','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('cb6d4430-b56e-53cb-8459-b21e82acc91b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '44e9c9b3-4925-5295-93cd-9ae52bb5ef39','cb6d4430-b56e-53cb-8459-b21e82acc91b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('44e9c9b3-4925-5295-93cd-9ae52bb5ef39','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ec089bfe-eb7d-5036-b06a-60e5a0e738f8',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '8b937991-738d-5709-8c20-ef6fd88b1b6b','ec089bfe-eb7d-5036-b06a-60e5a0e738f8',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('8b937991-738d-5709-8c20-ef6fd88b1b6b','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3ff10d93-1e8a-5540-97bd-891ee33a5152',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b8120aa4-5806-5452-9acf-f573bb7e396e','3ff10d93-1e8a-5540-97bd-891ee33a5152',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b8120aa4-5806-5452-9acf-f573bb7e396e','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('156ed3ed-0064-5570-ba46-c32db64ebfe4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4da8d852-b722-51a9-87df-15643c605fc2','156ed3ed-0064-5570-ba46-c32db64ebfe4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4da8d852-b722-51a9-87df-15643c605fc2','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c8ee5636-075b-5062-8006-e942174f04d5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7a289edf-252f-5bce-8aab-124cc959dbb8','c8ee5636-075b-5062-8006-e942174f04d5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7a289edf-252f-5bce-8aab-124cc959dbb8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('7b8880ba-f40e-5afa-8f57-2bc2ce506794',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '19b28c79-ab04-5e06-b8ba-678f321be497','7b8880ba-f40e-5afa-8f57-2bc2ce506794',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('19b28c79-ab04-5e06-b8ba-678f321be497','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('56a31dbe-1608-5624-8176-81a5f7bc29c3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '271250f7-0fef-550d-89a1-7f393e940449','56a31dbe-1608-5624-8176-81a5f7bc29c3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('271250f7-0fef-550d-89a1-7f393e940449','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1a5aef38-9f4d-51ea-b301-6c96086cc03e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a439f9c6-d6d8-5719-86e9-a4ebc12351a7','1a5aef38-9f4d-51ea-b301-6c96086cc03e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a439f9c6-d6d8-5719-86e9-a4ebc12351a7','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('eecad9e0-33ce-5301-b454-25525f61abb9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3eaac807-33a4-57f0-9a55-52ccdf7c7106','eecad9e0-33ce-5301-b454-25525f61abb9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3eaac807-33a4-57f0-9a55-52ccdf7c7106','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('717ad395-193c-509c-b5f3-12426ca283f4',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '69b8e205-dbe6-553c-aaac-ad535709e3ce','717ad395-193c-509c-b5f3-12426ca283f4',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('69b8e205-dbe6-553c-aaac-ad535709e3ce','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('98ef82ce-5d52-56b3-9222-6e8ee309222b',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3816ef53-3150-54fa-a6e0-585739087404','98ef82ce-5d52-56b3-9222-6e8ee309222b',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3816ef53-3150-54fa-a6e0-585739087404','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('9b8d721a-d5f5-52b1-b300-8d020ff10589',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '54e142bf-f795-5d2c-8ca5-d1c165f643f5','9b8d721a-d5f5-52b1-b300-8d020ff10589',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('54e142bf-f795-5d2c-8ca5-d1c165f643f5','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6d18c788-5d95-5bf9-a8d5-7b8bc58c0b0a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '79f91b2d-495e-5ccf-870f-078fc9053022','6d18c788-5d95-5bf9-a8d5-7b8bc58c0b0a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('79f91b2d-495e-5ccf-870f-078fc9053022','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5a58e410-5f9c-5fe7-8402-68aa44436cfa',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3c78ffb8-a17f-59a6-88e4-97486556cc3a','5a58e410-5f9c-5fe7-8402-68aa44436cfa',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3c78ffb8-a17f-59a6-88e4-97486556cc3a','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c6a0bf21-959e-550a-995e-6a69b5b982a9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '609525c0-5aef-5a1f-a400-d3a6406dfc14','c6a0bf21-959e-550a-995e-6a69b5b982a9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('609525c0-5aef-5a1f-a400-d3a6406dfc14','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-13 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3f23ae8f-7cfc-56a4-be12-281ac7f37a28',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6aa75b2f-d770-5193-8cdd-e0085dfcce71','3f23ae8f-7cfc-56a4-be12-281ac7f37a28',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6aa75b2f-d770-5193-8cdd-e0085dfcce71','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-14 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('edc6ce82-4a5b-5a2a-894a-babb68ecea88',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'fcebcc85-37a9-5564-afa4-5b2efcbb3d2e','edc6ce82-4a5b-5a2a-894a-babb68ecea88',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('fcebcc85-37a9-5564-afa4-5b2efcbb3d2e','immediate',
            'original','original','unknown',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-15 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c73c387a-4050-5108-9266-2a0d452860cc',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '9dd0f634-afea-5063-8724-51c32548736c','c73c387a-4050-5108-9266-2a0d452860cc',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('9dd0f634-afea-5063-8724-51c32548736c','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-16 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('434c87ed-57ad-5c5a-a056-272d51b7e6bf',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3693c2d0-32e7-5ad0-a0b8-4188671d47ac','434c87ed-57ad-5c5a-a056-272d51b7e6bf',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3693c2d0-32e7-5ad0-a0b8-4188671d47ac','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-17 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('1ed48d5a-7b68-5906-b6d9-ef26f698c8de',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '995d1175-bb6a-5232-acda-50427351e1be','1ed48d5a-7b68-5906-b6d9-ef26f698c8de',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('995d1175-bb6a-5232-acda-50427351e1be','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d39492ba-9286-54d6-89f5-7e89653bdf58',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6039467e-aa3b-53a0-b9de-49c0928d2b62','d39492ba-9286-54d6-89f5-7e89653bdf58',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6039467e-aa3b-53a0-b9de-49c0928d2b62','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('afc37734-b10f-5e56-a321-889683095c1c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '869501d4-5e5a-505b-8d96-b47093f74329','afc37734-b10f-5e56-a321-889683095c1c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('81cab462-8649-5db2-889f-3fb54e333724',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd6969b94-42c0-59e9-a2b0-1d51804ca1cc','81cab462-8649-5db2-889f-3fb54e333724',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d6969b94-42c0-59e9-a2b0-1d51804ca1cc','immediate',
            'original','original','confirmed',1,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='d6969b94-42c0-59e9-a2b0-1d51804ca1cc';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('e3d89422-36a9-5d1f-b17c-f9923865813e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5d14ecdf-99a2-52af-a2e5-5653fb02568d','e3d89422-36a9-5d1f-b17c-f9923865813e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5d14ecdf-99a2-52af-a2e5-5653fb02568d','immediate',
            'original','original','confirmed',0,1,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='5d14ecdf-99a2-52af-a2e5-5653fb02568d';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('363fdabe-3199-5af1-a7bc-73f7fccc4f12',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4129c0c2-1984-52f4-a462-29acc9c7df10','363fdabe-3199-5af1-a7bc-73f7fccc4f12',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4129c0c2-1984-52f4-a462-29acc9c7df10','immediate',
            'original','original','confirmed',0,0,
            1,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='4129c0c2-1984-52f4-a462-29acc9c7df10';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8d7d6e4a-41ea-577d-ad70-72ddf3fd53fc',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '5465c250-f5fa-5380-8527-6275f1ad6d5b','8d7d6e4a-41ea-577d-ad70-72ddf3fd53fc',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('5465c250-f5fa-5380-8527-6275f1ad6d5b','immediate',
            'original','original','confirmed',0,0,
            0,0,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='5465c250-f5fa-5380-8527-6275f1ad6d5b';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ff9f2b60-3c4c-573e-928d-ad0a4192be5c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '00ba4e20-ebcc-5996-b459-d42b1300a589','ff9f2b60-3c4c-573e-928d-ad0a4192be5c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('00ba4e20-ebcc-5996-b459-d42b1300a589','immediate',
            'original','original','exposed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='00ba4e20-ebcc-5996-b459-d42b1300a589';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('ab60149c-cc60-5c8d-ac1c-62289cfc273f',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e146b37e-e3a6-538c-b283-becae9e9cfae','ab60149c-cc60-5c8d-ac1c-62289cfc273f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e146b37e-e3a6-538c-b283-becae9e9cfae','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='e146b37e-e3a6-538c-b283-becae9e9cfae';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('378a85bf-ee54-5814-9de5-0c6e9cacdab9',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'd9bdfdea-96a5-5e72-b4df-c1c7b19685d9','378a85bf-ee54-5814-9de5-0c6e9cacdab9',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('d9bdfdea-96a5-5e72-b4df-c1c7b19685d9','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            'e146b37e-e3a6-538c-b283-becae9e9cfae','2026-11-10 23:59:59.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='d9bdfdea-96a5-5e72-b4df-c1c7b19685d9';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3a9b0e66-b2d2-54c4-ab6c-44fb7f6bee71',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e387d983-3c10-582b-93a6-656bbe0b6cff','3a9b0e66-b2d2-54c4-ab6c-44fb7f6bee71',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e387d983-3c10-582b-93a6-656bbe0b6cff','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='e387d983-3c10-582b-93a6-656bbe0b6cff';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('5b6cb36b-cc6d-5fa7-b3ba-ba16dfe1dbc5',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3575e5b6-d129-579d-883a-9aa23acc1755','5b6cb36b-cc6d-5fa7-b3ba-ba16dfe1dbc5',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3575e5b6-d129-579d-883a-9aa23acc1755','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            'e387d983-3c10-582b-93a6-656bbe0b6cff','2026-11-11 23:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='3575e5b6-d129-579d-883a-9aa23acc1755';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('dad2a51f-78bc-5bb5-b9f6-84ea5d14a95e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '3ae88539-56dd-55f2-8f6d-646e0dd35008','dad2a51f-78bc-5bb5-b9f6-84ea5d14a95e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('3ae88539-56dd-55f2-8f6d-646e0dd35008','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='3ae88539-56dd-55f2-8f6d-646e0dd35008';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0f780f07-073e-5926-a29b-8f001382bb63',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '6fd2fb2f-aa82-528c-8cbc-179e175c76e7','0f780f07-073e-5926-a29b-8f001382bb63',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('6fd2fb2f-aa82-528c-8cbc-179e175c76e7','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '3ae88539-56dd-55f2-8f6d-646e0dd35008','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='6fd2fb2f-aa82-528c-8cbc-179e175c76e7';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('631cae78-d4e8-51a5-acbc-536fc155011e',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'ab164be1-a972-5ec5-a967-0bc54f2a8ba6','631cae78-d4e8-51a5-acbc-536fc155011e',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('ab164be1-a972-5ec5-a967-0bc54f2a8ba6','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='ab164be1-a972-5ec5-a967-0bc54f2a8ba6';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d806ebe5-92f0-577c-b4c4-15673aeb0c9a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '926c4464-e699-5eee-9410-b37722eb5e5c','d806ebe5-92f0-577c-b4c4-15673aeb0c9a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('926c4464-e699-5eee-9410-b37722eb5e5c','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            'ab164be1-a972-5ec5-a967-0bc54f2a8ba6','2026-11-14 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='926c4464-e699-5eee-9410-b37722eb5e5c';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('4309ab0f-49fa-5d47-8d49-5a0fcf91b241',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '27b36ab0-7f78-5486-8657-a26956c52bc2','4309ab0f-49fa-5d47-8d49-5a0fcf91b241',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('27b36ab0-7f78-5486-8657-a26956c52bc2','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='27b36ab0-7f78-5486-8657-a26956c52bc2';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('3855d954-763f-546e-98a6-a1e67c914a87',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '7c307150-be0f-59e8-8346-afa81a3b994d','3855d954-763f-546e-98a6-a1e67c914a87',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('7c307150-be0f-59e8-8346-afa81a3b994d','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '27b36ab0-7f78-5486-8657-a26956c52bc2','2026-11-14 00:00:01.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='7c307150-be0f-59e8-8346-afa81a3b994d';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('18eac000-bac7-5955-a03d-f53993aafe25',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '488a9c5f-4850-587c-abf4-4d2928b23a7d','18eac000-bac7-5955-a03d-f53993aafe25',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('488a9c5f-4850-587c-abf4-4d2928b23a7d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='488a9c5f-4850-587c-abf4-4d2928b23a7d';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('82d52c49-9c60-514e-848b-3b417fb01e16',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4dfcec17-de84-552e-9768-05a73a227fc2','82d52c49-9c60-514e-848b-3b417fb01e16',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4dfcec17-de84-552e-9768-05a73a227fc2','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '488a9c5f-4850-587c-abf4-4d2928b23a7d','2026-11-16 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='4dfcec17-de84-552e-9768-05a73a227fc2';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('8cc25965-a086-5066-9869-82896b8aa8f2',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '1ec65e27-266b-574e-8512-9b8e3e9d2bc8','8cc25965-a086-5066-9869-82896b8aa8f2',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('1ec65e27-266b-574e-8512-9b8e3e9d2bc8','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='1ec65e27-266b-574e-8512-9b8e3e9d2bc8';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('aedab2f0-b6e5-5eb0-a16b-669e979af341',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c2837406-15a6-53ed-bbfd-69b130a10bb2','aedab2f0-b6e5-5eb0-a16b-669e979af341',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c2837406-15a6-53ed-bbfd-69b130a10bb2','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '1ec65e27-266b-574e-8512-9b8e3e9d2bc8','2026-11-20 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='c2837406-15a6-53ed-bbfd-69b130a10bb2';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('c9b381bb-b993-5c12-9d87-93fec12685f0',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '88070d1d-fed9-5464-a5ae-e4aab49f12f3','c9b381bb-b993-5c12-9d87-93fec12685f0',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('88070d1d-fed9-5464-a5ae-e4aab49f12f3','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='88070d1d-fed9-5464-a5ae-e4aab49f12f3';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('045d0c5e-09b3-5b08-8c22-03047216b4ac',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e78c749b-fc01-50b2-913f-75c1a503e9d8','045d0c5e-09b3-5b08-8c22-03047216b4ac',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e78c749b-fc01-50b2-913f-75c1a503e9d8','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '88070d1d-fed9-5464-a5ae-e4aab49f12f3','2026-11-20 00:00:01.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='e78c749b-fc01-50b2-913f-75c1a503e9d8';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('958e2877-9236-5cf5-ac6e-f20036e25898',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '935db32e-1eaa-543d-976b-cdfea9859c0d','958e2877-9236-5cf5-ac6e-f20036e25898',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('935db32e-1eaa-543d-976b-cdfea9859c0d','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='935db32e-1eaa-543d-976b-cdfea9859c0d';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('52eb4b14-50d9-5fa9-88cd-99185786b5ea',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '463178f7-067a-593d-98a8-05b5f6ab0a8d','52eb4b14-50d9-5fa9-88cd-99185786b5ea',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('463178f7-067a-593d-98a8-05b5f6ab0a8d','transfer',
            'other-room','other-task','confirmed',0,0,
            0,1,'local_evidence_v1',
            '935db32e-1eaa-543d-976b-cdfea9859c0d','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='463178f7-067a-593d-98a8-05b5f6ab0a8d';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('cb198587-9526-567d-9383-231dfa3501a3',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'bf87d2bd-9c00-5746-86ac-b967e6b45269','cb198587-9526-567d-9383-231dfa3501a3',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('bf87d2bd-9c00-5746-86ac-b967e6b45269','transfer',
            'original','other-task','confirmed',0,0,
            0,1,'local_evidence_v1',
            '935db32e-1eaa-543d-976b-cdfea9859c0d','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='bf87d2bd-9c00-5746-86ac-b967e6b45269';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('24b976ee-bfcf-5ce1-b5d6-bfa3070104db',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'e27533eb-f41c-57c7-bed2-87b346692c16','24b976ee-bfcf-5ce1-b5d6-bfa3070104db',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('e27533eb-f41c-57c7-bed2-87b346692c16','transfer',
            'other-room','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '935db32e-1eaa-543d-976b-cdfea9859c0d','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='e27533eb-f41c-57c7-bed2-87b346692c16';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0827c104-9d31-5bb4-b4eb-557b6b052c6c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'b08c8e46-e689-5dcf-92e6-41b7426202e8','0827c104-9d31-5bb4-b4eb-557b6b052c6c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('b08c8e46-e689-5dcf-92e6-41b7426202e8','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='b08c8e46-e689-5dcf-92e6-41b7426202e8';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('0721c769-0d80-507a-a947-2a14522041ac',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '22f18ee2-2a87-5bfc-85ac-503e4aeece7b','0721c769-0d80-507a-a947-2a14522041ac',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('22f18ee2-2a87-5bfc-85ac-503e4aeece7b','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('010569b4-301e-518e-a68b-77f8110cd51a',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'a31f5f4e-bb61-5c69-8618-6bbdd2fb1ad8','010569b4-301e-518e-a68b-77f8110cd51a',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('a31f5f4e-bb61-5c69-8618-6bbdd2fb1ad8','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            '22f18ee2-2a87-5bfc-85ac-503e4aeece7b','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='a31f5f4e-bb61-5c69-8618-6bbdd2fb1ad8';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('18808530-26bc-5194-b18b-9f127f20b87c',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'c1bc8c0d-a4b6-5fa4-bdac-38d4196c7d04','18808530-26bc-5194-b18b-9f127f20b87c',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('c1bc8c0d-a4b6-5fa4-bdac-38d4196c7d04','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('d9487869-80cf-5bc5-92bb-cd1a32d43973',REPEAT('0',64),JSON_OBJECT(),'00000000-0000-4000-8000-000000000001');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT '4e325dbb-7fbf-5fd6-a2e1-d4d720ecce0e','d9487869-80cf-5bc5-92bb-cd1a32d43973',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',1,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','00000000-0000-4000-8000-000000000001' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('4e325dbb-7fbf-5fd6-a2e1-d4d720ecce0e','delayed',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            'c1bc8c0d-a4b6-5fa4-bdac-38d4196c7d04','2026-11-12 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='4e325dbb-7fbf-5fd6-a2e1-d4d720ecce0e';
INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES('6b13ba79-09c8-5f70-9804-cd8470b4899f',REPEAT('0',64),JSON_OBJECT(),'f542d968-b067-512e-8b27-8871788b30c6');
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT 'dae28e65-762d-5125-88e3-9a475b255b68','6b13ba79-09c8-5f70-9804-cd8470b4899f',e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',0,FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z','f542d968-b067-512e-8b27-8871788b30c6' FROM (SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES('dae28e65-762d-5125-88e3-9a475b255b68','immediate',
            'original','original','confirmed',0,0,
            0,1,'local_evidence_v1',
            NULL,'2026-11-11 00:00:00.000');
INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id='dae28e65-762d-5125-88e3-9a475b255b68';
COMMIT;