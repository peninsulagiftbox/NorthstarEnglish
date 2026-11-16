-- Account lineage: new migration; teaching history is never rewritten.
CREATE TABLE learning_plan (
 id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 plan_version INT NOT NULL CHECK(plan_version>0),
 payload_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 payload_json JSON NOT NULL,
 UNIQUE KEY uq_plan_version(id,version_id),
 FOREIGN KEY(version_id) REFERENCES lesson_version(id)
);

CREATE TABLE learning_step (
 id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 phase VARCHAR(24) NOT NULL CHECK(phase IN ('diagnostic','comprehension','intensive','practice','output','feedback','delayed')),
 required BOOLEAN NOT NULL,
 ordinal INT NOT NULL CHECK(ordinal>0),
 config_json JSON NOT NULL,
 PRIMARY KEY(plan_id,id),
 FOREIGN KEY(plan_id) REFERENCES learning_plan(id)
);

CREATE TABLE step_dependency (
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 step_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 prerequisite_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 PRIMARY KEY(plan_id,step_id,prerequisite_id),
 CHECK(step_id<>prerequisite_id),
 FOREIGN KEY(plan_id,step_id) REFERENCES learning_step(plan_id,id),
 FOREIGN KEY(plan_id,prerequisite_id) REFERENCES learning_step(plan_id,id)
);

CREATE TABLE learning_task (
 id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 kind VARCHAR(24) NOT NULL CHECK(kind IN ('exercise_set','writing','recording_output')),
 set_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 writing_task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
 config_json JSON NOT NULL,
 PRIMARY KEY(plan_id,id),
 UNIQUE KEY uq_task_version(plan_id,id,version_id),
 FOREIGN KEY(plan_id,version_id) REFERENCES learning_plan(id,version_id),
 FOREIGN KEY(set_id,version_id) REFERENCES exercise_set(id,version_id),
 FOREIGN KEY(writing_task_id,version_id) REFERENCES writing_task(id,version_id),
 CHECK((kind='exercise_set' AND set_id IS NOT NULL AND writing_task_id IS NULL) OR
 (kind='writing' AND set_id IS NULL AND writing_task_id IS NOT NULL) OR
 (kind='recording_output' AND set_id IS NULL AND writing_task_id IS NULL))
);

CREATE TABLE step_task (
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 step_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 required BOOLEAN NOT NULL,
 PRIMARY KEY(plan_id,step_id,task_id),
 FOREIGN KEY(plan_id,step_id) REFERENCES learning_step(plan_id,id),
 FOREIGN KEY(plan_id,task_id) REFERENCES learning_task(plan_id,id)
);

CREATE TABLE plan_instance (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 selection_json JSON NOT NULL,
 selection_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
 UNIQUE KEY uq_instance_plan(id,plan_id,version_id),
 FOREIGN KEY(plan_id,version_id) REFERENCES learning_plan(id,version_id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);

CREATE TABLE step_progress (
 instance_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 required BOOLEAN NOT NULL,
 state VARCHAR(24) NOT NULL DEFAULT 'not_started' CHECK(state IN ('not_started','in_progress','practiced','skipped','paused')),
 row_version BIGINT NOT NULL DEFAULT 1 CHECK(row_version>0),
 PRIMARY KEY(instance_id,task_id),
 UNIQUE KEY uq_progress_context(instance_id,plan_id,task_id,version_id),
 FOREIGN KEY(instance_id,plan_id,version_id) REFERENCES plan_instance(id,plan_id,version_id),
 FOREIGN KEY(plan_id,task_id,version_id) REFERENCES learning_task(plan_id,id,version_id)
);

CREATE TABLE task_evidence (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 instance_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 plan_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 attempt_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL UNIQUE,
 writing_revision_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL UNIQUE,
 recording_event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL UNIQUE,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
 CHECK((attempt_id IS NOT NULL)+(writing_revision_id IS NOT NULL)+(recording_event_id IS NOT NULL)=1),
 FOREIGN KEY(instance_id,plan_id,task_id,version_id) REFERENCES step_progress(instance_id,plan_id,task_id,version_id),
 FOREIGN KEY(attempt_id) REFERENCES exercise_attempt(id),
 FOREIGN KEY(writing_revision_id) REFERENCES writing_revision(id),
 FOREIGN KEY(recording_event_id) REFERENCES recording_observation(event_id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);

CREATE TABLE plan_progress_event (
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 instance_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 previous_state VARCHAR(24) NOT NULL,
 state VARCHAR(24) NOT NULL DEFAULT 'not_started' CHECK(state IN ('not_started','in_progress','practiced','skipped','paused')),
 previous_version BIGINT NOT NULL CHECK(previous_version>0),
 created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
 UNIQUE KEY uq_progress_revision(instance_id,task_id,previous_version),
 FOREIGN KEY(instance_id,task_id) REFERENCES step_progress(instance_id,task_id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);

CREATE TABLE output_submission (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 evidence_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 parent_submission_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
 FOREIGN KEY(evidence_id) REFERENCES task_evidence(id),
 FOREIGN KEY(parent_submission_id) REFERENCES output_submission(id)
);

CREATE TABLE output_assessment (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 submission_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 rubric_version VARCHAR(64) NOT NULL,
 rater VARCHAR(128) NOT NULL,
 assessment_type VARCHAR(16) NOT NULL CHECK(assessment_type IN ('self','manual')),
 assessment_payload JSON NOT NULL,
 assessed_at DATETIME(3) NOT NULL,
 FOREIGN KEY(submission_id) REFERENCES output_submission(id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);

