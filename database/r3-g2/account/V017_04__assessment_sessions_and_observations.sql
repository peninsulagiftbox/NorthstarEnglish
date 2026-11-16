-- Account lineage: new migration; teaching history is never rewritten.
CREATE TABLE assessment_session (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 instance_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 task_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 purpose VARCHAR(16) NOT NULL CHECK(purpose IN ('immediate','delayed','transfer')),
 started_at DATETIME(3) NOT NULL,
 FOREIGN KEY(instance_id,task_id) REFERENCES step_progress(instance_id,task_id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);
CREATE TABLE assessment_observation (
 id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 kind VARCHAR(16) NOT NULL CHECK(kind IN ('text','answer','hint','visit','play')),
 observed_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3)),
 FOREIGN KEY(version_id) REFERENCES lesson_version(id)
);
CREATE TABLE assessment_submission (
 session_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 run_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
 FOREIGN KEY(session_id) REFERENCES assessment_session(id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id),
 FOREIGN KEY(run_id) REFERENCES quiz_run(id)
);
DELIMITER $$
CREATE TRIGGER assessment_session_no_update BEFORE UPDATE ON assessment_session FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_SESSION'$$
CREATE TRIGGER assessment_session_no_delete BEFORE DELETE ON assessment_session FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_SESSION'$$
CREATE TRIGGER assessment_submission_no_update BEFORE UPDATE ON assessment_submission FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_SUBMISSION'$$
CREATE TRIGGER assessment_submission_no_delete BEFORE DELETE ON assessment_submission FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_SUBMISSION'$$
CREATE TRIGGER assessment_observation_no_update BEFORE UPDATE ON assessment_observation FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_OBSERVATION'$$
CREATE TRIGGER assessment_observation_no_delete BEFORE DELETE ON assessment_observation FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ASSESSMENT_OBSERVATION'$$
DELIMITER ;
