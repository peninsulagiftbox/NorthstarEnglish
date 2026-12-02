"""Grant the cloud learner only the writes used by the existing learning workflows."""
import subprocess
query="GRANT SELECT ON northstar_english.* TO 'northstar_app'@'%';\n"
for table in ['study_resume','user_setting','command_receipt','study_stage','exercise_draft','review_item','vocabulary_favorite','reading_progress','writing_draft','personal_recording','practice_progress','quiz_progress','concept_review_card','knowledge_projection']:
 query+="GRANT INSERT,UPDATE ON northstar_english."+table+" TO 'northstar_app'@'%';\n"
for table in ['exercise_attempt','learning_evidence','study_event','review_source','reading_answer','writing_revision','recording_observation','quiz_run','quiz_answer','quiz_run_item','review_result','attempt_knowledge','concept_review_source','concept_review_result','knowledge_concept','knowledge_concept_revision','knowledge_occurrence','exercise_sentence','exercise_knowledge','legacy_knowledge_link']:
 query+="GRANT INSERT ON northstar_english."+table+" TO 'northstar_app'@'%';\n"
subprocess.run(['docker','compose','-f','infra/cloud/compose.yml','exec','-T','mysql','sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot'],input=query,text=True,check=True)
print('Runtime learning grants configured; no DDL granted to learner')
