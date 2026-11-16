-- Account lineage: new migration; teaching history is never rewritten.
DELIMITER $$
CREATE TRIGGER task_evidence_declared_window BEFORE INSERT ON task_evidence FOR EACH ROW
BEGIN
 DECLARE purpose VARCHAR(16);
 DECLARE matching_window INT DEFAULT 0;
 SELECT JSON_UNQUOTE(JSON_EXTRACT(config_json,'$.assessmentPurpose')) INTO purpose FROM learning_task WHERE plan_id=NEW.plan_id AND id=NEW.task_id;
 IF purpose='delayed' THEN
  SELECT COUNT(*) INTO matching_window FROM step_task st JOIN learning_step s ON s.plan_id=st.plan_id AND s.id=st.step_id
   JOIN attempt_context c ON c.attempt_id=NEW.attempt_id JOIN attempt_context b ON b.attempt_id=c.baseline_attempt_id
   WHERE st.plan_id=NEW.plan_id AND st.task_id=NEW.task_id AND s.phase='delayed'
    AND ((JSON_UNQUOTE(JSON_EXTRACT(s.config_json,'$.window'))='24_72h' AND TIMESTAMPDIFF(SECOND,b.measured_at,c.measured_at) BETWEEN 86400 AND 259200)
     OR (JSON_UNQUOTE(JSON_EXTRACT(s.config_json,'$.window'))='day7' AND TIMESTAMPDIFF(SECOND,b.measured_at,c.measured_at) BETWEEN 432000 AND 777600));
  IF matching_window=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='DECLARED_DELAYED_WINDOW_REQUIRED'; END IF;
 END IF;
END$$
DELIMITER ;
