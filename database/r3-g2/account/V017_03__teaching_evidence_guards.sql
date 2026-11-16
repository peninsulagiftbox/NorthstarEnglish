-- Account lineage: new migration; teaching history is never rewritten.
DELIMITER $$
CREATE TRIGGER task_evidence_source_guard BEFORE INSERT ON task_evidence FOR EACH ROW
BEGIN
 DECLARE valid_source INT DEFAULT 0;
 IF NEW.attempt_id IS NOT NULL THEN
  SELECT COUNT(*) INTO valid_source FROM learning_task t JOIN exercise_set_item i ON i.set_id=t.set_id AND i.version_id=t.version_id
   JOIN exercise_attempt a ON a.exercise_id=i.exercise_id AND a.version_id=t.version_id
   WHERE t.plan_id=NEW.plan_id AND t.id=NEW.task_id AND t.kind='exercise_set' AND a.id=NEW.attempt_id;
 ELSEIF NEW.writing_revision_id IS NOT NULL THEN
  SELECT COUNT(*) INTO valid_source FROM learning_task t JOIN writing_revision r ON r.task_id=t.writing_task_id
   WHERE t.plan_id=NEW.plan_id AND t.id=NEW.task_id AND t.kind='writing' AND r.id=NEW.writing_revision_id;
 ELSE
  SELECT COUNT(*) INTO valid_source FROM learning_task t JOIN personal_recording r ON r.version_id=t.version_id
   JOIN recording_observation o ON o.recording_id=r.id
   WHERE t.plan_id=NEW.plan_id AND t.id=NEW.task_id AND t.kind='recording_output' AND o.event_id=NEW.recording_event_id
   AND JSON_CONTAINS(t.config_json,JSON_QUOTE(r.sentence_id),'$.sourceSentenceIds')=1;
 END IF;
 IF valid_source<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TASK_EVIDENCE_SOURCE_MISMATCH'; END IF;
END$$
CREATE TRIGGER progress_practiced_guard BEFORE UPDATE ON step_progress FOR EACH ROW
BEGIN
 DECLARE total INT DEFAULT 0;
 DECLARE actual INT DEFAULT 0;
 IF NEW.state='practiced' THEN
  SELECT CASE WHEN t.kind='exercise_set' THEN (SELECT COUNT(*) FROM exercise_set_item i WHERE i.set_id=t.set_id) ELSE 1 END
   INTO total FROM learning_task t WHERE t.plan_id=NEW.plan_id AND t.id=NEW.task_id;
  SELECT COUNT(DISTINCT COALESCE(a.exercise_id,e.writing_revision_id,e.recording_event_id)) INTO actual FROM task_evidence e
   LEFT JOIN exercise_attempt a ON a.id=e.attempt_id WHERE e.instance_id=NEW.instance_id AND e.task_id=NEW.task_id;
  IF total=0 OR actual<total THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FORMAL_EVIDENCE_REQUIRED'; END IF;
 END IF;
 IF NEW.instance_id<>OLD.instance_id OR NEW.task_id<>OLD.task_id OR NEW.plan_id<>OLD.plan_id OR NEW.version_id<>OLD.version_id OR NEW.required<>OLD.required THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='FROZEN_PROGRESS_CONTEXT';
 END IF;
END$$
CREATE TRIGGER learning_plan_no_update BEFORE UPDATE ON learning_plan FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_PLAN'$$
CREATE TRIGGER learning_plan_no_delete BEFORE DELETE ON learning_plan FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_PLAN'$$
CREATE TRIGGER learning_step_no_update BEFORE UPDATE ON learning_step FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_STEP'$$
CREATE TRIGGER learning_step_no_delete BEFORE DELETE ON learning_step FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_STEP'$$
CREATE TRIGGER learning_task_no_update BEFORE UPDATE ON learning_task FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_TASK'$$
CREATE TRIGGER learning_task_no_delete BEFORE DELETE ON learning_task FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_LEARNING_TASK'$$
CREATE TRIGGER step_dependency_no_update BEFORE UPDATE ON step_dependency FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_STEP_DEPENDENCY'$$
CREATE TRIGGER step_dependency_no_delete BEFORE DELETE ON step_dependency FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_STEP_DEPENDENCY'$$
CREATE TRIGGER step_task_no_update BEFORE UPDATE ON step_task FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_STEP_TASK'$$
CREATE TRIGGER step_task_no_delete BEFORE DELETE ON step_task FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_STEP_TASK'$$
CREATE TRIGGER plan_instance_no_update BEFORE UPDATE ON plan_instance FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PLAN_INSTANCE'$$
CREATE TRIGGER plan_instance_no_delete BEFORE DELETE ON plan_instance FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PLAN_INSTANCE'$$
CREATE TRIGGER task_evidence_no_update BEFORE UPDATE ON task_evidence FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_TASK_EVIDENCE'$$
CREATE TRIGGER task_evidence_no_delete BEFORE DELETE ON task_evidence FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_TASK_EVIDENCE'$$
CREATE TRIGGER plan_progress_event_no_update BEFORE UPDATE ON plan_progress_event FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PLAN_PROGRESS_EVENT'$$
CREATE TRIGGER plan_progress_event_no_delete BEFORE DELETE ON plan_progress_event FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_PLAN_PROGRESS_EVENT'$$
CREATE TRIGGER output_submission_no_update BEFORE UPDATE ON output_submission FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_OUTPUT_SUBMISSION'$$
CREATE TRIGGER output_submission_no_delete BEFORE DELETE ON output_submission FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_OUTPUT_SUBMISSION'$$
CREATE TRIGGER output_assessment_no_update BEFORE UPDATE ON output_assessment FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_OUTPUT_ASSESSMENT'$$
CREATE TRIGGER output_assessment_no_delete BEFORE DELETE ON output_assessment FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_OUTPUT_ASSESSMENT'$$
CREATE TRIGGER attempt_context_no_update BEFORE UPDATE ON attempt_context FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ATTEMPT_CONTEXT'$$
CREATE TRIGGER attempt_context_no_delete BEFORE DELETE ON attempt_context FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='IMMUTABLE_ATTEMPT_CONTEXT'$$
DELIMITER ;
