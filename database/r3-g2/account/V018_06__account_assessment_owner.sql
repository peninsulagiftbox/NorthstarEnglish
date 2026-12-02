ALTER TABLE assessment_observation ADD owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '00000000-0000-4000-8000-000000000001';
CREATE INDEX ix_observation_owner_version ON assessment_observation(owner_key,version_id);
