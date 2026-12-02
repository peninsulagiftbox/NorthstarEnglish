-- Account lineage: new migration; teaching history is never rewritten.
CREATE TABLE attempt_context (
 attempt_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
 purpose VARCHAR(16) NOT NULL CHECK(purpose IN ('immediate','delayed','transfer')),
 context_group_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 scenario_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 exposure VARCHAR(16) NOT NULL CHECK(exposure IN ('confirmed','exposed','unknown')),
 text_observed BOOLEAN NOT NULL,
 answer_observed BOOLEAN NOT NULL,
 hint_used BOOLEAN NOT NULL,
 first_independent BOOLEAN NOT NULL,
 policy_version VARCHAR(32) NOT NULL CHECK(policy_version='local_evidence_v1'),
 baseline_attempt_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 measured_at DATETIME(3) NOT NULL,
 FOREIGN KEY(attempt_id) REFERENCES exercise_attempt(id),
 FOREIGN KEY(baseline_attempt_id) REFERENCES exercise_attempt(id),
 CHECK(attempt_id<>baseline_attempt_id)
);

