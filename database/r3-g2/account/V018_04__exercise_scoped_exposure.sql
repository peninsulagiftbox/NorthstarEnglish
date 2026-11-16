-- Account lineage: new migration; teaching history is never rewritten.
ALTER TABLE assessment_observation
 ADD COLUMN exercise_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
 ADD CONSTRAINT fk_observation_exercise FOREIGN KEY(exercise_id,version_id) REFERENCES exercise(id,version_id);
