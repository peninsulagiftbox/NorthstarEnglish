-- The old (task_id, version_no) unique key also supports the outgoing task FK.
-- Preserve a non-unique task-leading index before changing uniqueness to owner/task/version.
CREATE INDEX ix_writing_revision_task ON writing_revision(task_id);

-- V016.01 maps the explicit local owner; the application must remain stopped.
-- V016.02 reinstates the immutable guard before an application can start.
DROP TRIGGER plan_instance_no_update;
