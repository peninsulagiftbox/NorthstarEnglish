-- Account lineage: new migration; teaching history is never rewritten.
DELIMITER $$
CREATE TRIGGER task_evidence_assessment_guard AFTER INSERT ON task_evidence FOR EACH ROW
BEGIN
 DECLARE purpose VARCHAR(16);
 DECLARE valid_context INT DEFAULT 0;
 SELECT JSON_UNQUOTE(JSON_EXTRACT(config_json,'$.assessmentPurpose')) INTO purpose FROM learning_task WHERE plan_id=NEW.plan_id AND id=NEW.task_id;
 IF purpose IN ('delayed','transfer') THEN
  SELECT COUNT(*) INTO valid_context FROM attempt_context c JOIN attempt_context b ON b.attempt_id=c.baseline_attempt_id
   WHERE c.attempt_id=NEW.attempt_id AND c.purpose=purpose AND c.exposure='confirmed' AND c.first_independent
   AND NOT c.text_observed AND NOT c.answer_observed AND NOT c.hint_used
   AND EXISTS(SELECT 1 FROM attempt_knowledge n JOIN attempt_knowledge k ON n.concept_id=k.concept_id WHERE n.attempt_id=c.attempt_id AND k.attempt_id=b.attempt_id AND n.role='target' AND k.role='target')
   AND ((purpose='delayed' AND (TIMESTAMPDIFF(SECOND,b.measured_at,c.measured_at) BETWEEN 86400 AND 259200 OR TIMESTAMPDIFF(SECOND,b.measured_at,c.measured_at) BETWEEN 432000 AND 777600))
    OR (purpose='transfer' AND c.context_group_id<>b.context_group_id AND c.scenario_key<>b.scenario_key AND c.measured_at>=b.measured_at));
  IF valid_context<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='QUALIFIED_ASSESSMENT_REQUIRED'; END IF;
 END IF;
END$$
CREATE TRIGGER output_submission_source_guard BEFORE INSERT ON output_submission FOR EACH ROW
BEGIN
 DECLARE valid_source INT DEFAULT 0;
 SELECT COUNT(*) INTO valid_source FROM task_evidence e WHERE e.id=NEW.evidence_id AND (e.writing_revision_id IS NOT NULL OR e.recording_event_id IS NOT NULL);
 IF valid_source<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='OUTPUT_SOURCE_REQUIRED'; END IF;
 IF NEW.parent_submission_id IS NOT NULL THEN
  SELECT COUNT(*) INTO valid_source FROM task_evidence e JOIN output_submission p ON p.id=NEW.parent_submission_id JOIN task_evidence b ON b.id=p.evidence_id
   JOIN writing_revision r ON r.id=e.writing_revision_id AND r.parent_revision_id=b.writing_revision_id
   WHERE e.id=NEW.evidence_id AND e.instance_id=b.instance_id AND e.task_id=b.task_id;
  IF valid_source<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='OUTPUT_PARENT_CONTEXT_MISMATCH'; END IF;
 END IF;
END$$
DELIMITER ;
