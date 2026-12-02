-- Shared performance migration; depends on account ownership and teaching attempt_context.
-- Reuse visible ascending BTREE indexes with the same leading columns.
SET @r3_equivalent = (SELECT COUNT(*) FROM (
 SELECT INDEX_NAME FROM information_schema.STATISTICS
 WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='attempt_context'
 GROUP BY INDEX_NAME
 HAVING SUBSTRING_INDEX(GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX),',',2)='purpose,baseline_attempt_id'
 AND MIN(IS_VISIBLE='YES' AND INDEX_TYPE='BTREE' AND SUB_PART IS NULL AND COLLATION='A')=1
) r3_indexes);
SET @r3_ddl = IF(@r3_equivalent>0,'SELECT 1','CREATE INDEX idx_context_purpose_baseline ON attempt_context(purpose,baseline_attempt_id)');
PREPARE r3_index_statement FROM @r3_ddl;
EXECUTE r3_index_statement;
DEALLOCATE PREPARE r3_index_statement;
