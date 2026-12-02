-- Only the teaching 014.01 lineage is accepted by this migration location.
CREATE TABLE user_account (
  id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  email VARCHAR(254) CHARACTER SET ascii COLLATE ascii_bin NULL UNIQUE,
  password_hash VARCHAR(160) CHARACTER SET ascii COLLATE ascii_bin NULL,
  display_name VARCHAR(80) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
  CONSTRAINT ck_account_email CHECK (email IS NULL OR email=LOWER(TRIM(email))),
  CONSTRAINT ck_account_password CHECK (password_hash IS NULL OR password_hash LIKE 'pbkdf2$%')
);

CREATE TABLE auth_session (
  token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
  account_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  expires_at DATETIME(3) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
  INDEX ix_auth_session_expiry(expires_at),
  FOREIGN KEY(account_id) REFERENCES user_account(id) ON DELETE CASCADE
);

INSERT INTO user_account(id,display_name) VALUES ('00000000-0000-4000-8000-000000000001','本地学习者');

ALTER TABLE user_setting DROP CHECK ck_local_owner, MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL;
UPDATE user_setting SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';
ALTER TABLE study_resume DROP CHECK ck_resume_owner, MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL;
UPDATE study_resume SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';
ALTER TABLE review_item MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
UPDATE review_item SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';
ALTER TABLE concept_review_card MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
UPDATE concept_review_card SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';

ALTER TABLE command_receipt ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE exercise_attempt ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE learning_evidence ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE study_event ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE study_stage ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE exercise_draft ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE review_source ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE vocabulary_favorite ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE reading_answer ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE reading_progress ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE writing_draft ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE writing_revision ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE personal_recording ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE practice_progress ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE recording_observation ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE quiz_run ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE quiz_answer ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE quiz_progress ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE review_result ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE concept_review_source ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
ALTER TABLE concept_review_result ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';

-- Outgoing foreign keys require an index whose first column is the referenced key.
-- Owner-first primary keys cannot replace these indexes. Keep them non-unique so
-- two accounts may favorite the same content independently.
CREATE INDEX ix_favorite_knowledge ON vocabulary_favorite(knowledge_point_id);
CREATE INDEX ix_reading_progress_exercise ON reading_progress(exercise_id);
CREATE INDEX ix_writing_draft_task ON writing_draft(task_id);
CREATE INDEX ix_quiz_progress_version ON quiz_progress(version_id);

ALTER TABLE study_stage DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,sentence_id);
ALTER TABLE exercise_draft DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,sentence_id);
ALTER TABLE vocabulary_favorite DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,knowledge_point_id);
ALTER TABLE reading_progress DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,exercise_id);
ALTER TABLE writing_draft DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,task_id);
ALTER TABLE writing_revision DROP INDEX uq_revision_number, ADD UNIQUE KEY uq_revision_number(owner_key,task_id,version_no);
ALTER TABLE practice_progress DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,target_key,kind);
ALTER TABLE quiz_progress DROP PRIMARY KEY, ADD PRIMARY KEY(owner_key,version_id);

CREATE INDEX ix_attempt_owner_time ON exercise_attempt(owner_key,recorded_at);
CREATE INDEX ix_command_owner ON command_receipt(owner_key,recorded_at);
CREATE INDEX ix_recording_owner ON personal_recording(owner_key,created_at);

-- Teaching history is preserved; only its explicit local owner is mapped.
ALTER TABLE plan_instance DROP CHECK plan_instance_chk_1,
 MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL;
UPDATE plan_instance SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';
ALTER TABLE lesson_version_resume DROP CHECK lesson_version_resume_chk_1,
 MODIFY owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL;
UPDATE lesson_version_resume SET owner_key='00000000-0000-4000-8000-000000000001' WHERE owner_key='local';

ALTER TABLE assessment_observation ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
CREATE INDEX ix_observation_owner_version ON assessment_observation(owner_key,version_id);
