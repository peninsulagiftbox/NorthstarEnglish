-- Account lineage: new migration; teaching history is never rewritten.
SET @purpose_check = (SELECT tc.CONSTRAINT_NAME FROM information_schema.TABLE_CONSTRAINTS tc JOIN information_schema.CHECK_CONSTRAINTS cc ON cc.CONSTRAINT_SCHEMA=tc.CONSTRAINT_SCHEMA AND cc.CONSTRAINT_NAME=tc.CONSTRAINT_NAME WHERE tc.TABLE_SCHEMA=DATABASE() AND tc.TABLE_NAME='exercise_set' AND tc.CONSTRAINT_TYPE='CHECK' AND cc.CHECK_CLAUSE LIKE '%purpose%');
SET @drop_purpose = CONCAT('ALTER TABLE exercise_set DROP CHECK `',@purpose_check,'`');
PREPARE drop_purpose FROM @drop_purpose;
EXECUTE drop_purpose;
DEALLOCATE PREPARE drop_purpose;
ALTER TABLE exercise_set ADD CONSTRAINT ck_set_assessment_purpose CHECK(purpose IN ('practice','immediate','delayed','transfer'));
