-- Fresh installations only. Existing environments retain their original history.
CREATE TABLE project_identity (
    project_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,
    created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3))
);
INSERT INTO project_identity(project_key) VALUES ('northstar-english-local-v1');
