-- Account lineage: new migration; teaching history is never rewritten.
DELIMITER $$
CREATE TRIGGER learning_plan_draft_insert BEFORE INSERT ON learning_plan FOR EACH ROW
BEGIN
 DECLARE lifecycle VARCHAR(16);
 SELECT publication_state INTO lifecycle FROM lesson_version WHERE id=NEW.version_id;
 IF lifecycle<>'draft' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TEACHING_CONTENT_FROZEN'; END IF;
END$$
CREATE TRIGGER learning_task_draft_insert BEFORE INSERT ON learning_task FOR EACH ROW
BEGIN
 DECLARE lifecycle VARCHAR(16);
 SELECT publication_state INTO lifecycle FROM lesson_version WHERE id=NEW.version_id;
 IF lifecycle<>'draft' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TEACHING_CONTENT_FROZEN'; END IF;
END$$
CREATE TRIGGER learning_step_draft_insert BEFORE INSERT ON learning_step FOR EACH ROW
BEGIN
 DECLARE lifecycle VARCHAR(16);
 SELECT v.publication_state INTO lifecycle FROM lesson_version v JOIN learning_plan p ON p.version_id=v.id WHERE p.id=NEW.plan_id;
 IF lifecycle<>'draft' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TEACHING_CONTENT_FROZEN'; END IF;
END$$
CREATE TRIGGER step_dependency_draft_insert BEFORE INSERT ON step_dependency FOR EACH ROW
BEGIN
 DECLARE lifecycle VARCHAR(16);
 SELECT v.publication_state INTO lifecycle FROM lesson_version v JOIN learning_plan p ON p.version_id=v.id WHERE p.id=NEW.plan_id;
 IF lifecycle<>'draft' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TEACHING_CONTENT_FROZEN'; END IF;
END$$
CREATE TRIGGER step_task_draft_insert BEFORE INSERT ON step_task FOR EACH ROW
BEGIN
 DECLARE lifecycle VARCHAR(16);
 SELECT v.publication_state INTO lifecycle FROM lesson_version v JOIN learning_plan p ON p.version_id=v.id WHERE p.id=NEW.plan_id;
 IF lifecycle<>'draft' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='TEACHING_CONTENT_FROZEN'; END IF;
END$$
DELIMITER ;
