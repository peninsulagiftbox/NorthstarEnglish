-- Account lineage: new migration; teaching history is never rewritten.
CREATE TABLE lesson_version_resume (
 owner_key CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 lesson_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 version_id VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
 checkpoint_json JSON NOT NULL,
 row_version BIGINT NOT NULL CHECK(row_version>0),
 event_id CHAR(36) CHARACTER SET ascii COLLATE ascii_bin NULL,
 updated_at DATETIME(3) NOT NULL,
 PRIMARY KEY(owner_key,version_id),
 FOREIGN KEY(version_id,lesson_id) REFERENCES lesson_version(id,lesson_id),
 FOREIGN KEY(event_id) REFERENCES command_receipt(event_id)
);

INSERT INTO lesson_version_resume(owner_key,lesson_id,version_id,checkpoint_json,row_version,updated_at)
 SELECT owner_key,lesson_id,version_id,JSON_OBJECT('lessonId',lesson_id,'versionId',version_id,'sentenceId',sentence_id,'tab',tab_key,
 'showEnglish',IF(show_english,CAST('true' AS JSON),CAST('false' AS JSON)),'showTranslation',IF(show_translation,CAST('true' AS JSON),CAST('false' AS JSON)),
 'playingSentenceId',playing_sentence_id,'positionMs',position_ms,'playbackMode',playback_mode,'fullAssetId',full_asset_id,'assetPositionMs',asset_position_ms,'playbackCoordinate','segment_offset_v1'),row_version,updated_at FROM study_resume;
