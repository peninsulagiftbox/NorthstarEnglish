
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;

/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attempt_knowledge` (
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `occurrence_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `revision_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `role` varchar(16) NOT NULL,
  `source_json` json NOT NULL,
  `source_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`attempt_id`,`occurrence_id`),
  UNIQUE KEY `uq_attempt_knowledge_context` (`attempt_id`,`occurrence_id`,`exercise_id`,`version_id`),
  UNIQUE KEY `uq_attempt_knowledge_card_source` (`attempt_id`,`occurrence_id`,`exercise_id`,`version_id`,`concept_id`),
  KEY `attempt_id` (`attempt_id`,`exercise_id`,`version_id`,`sentence_id`),
  KEY `exercise_id` (`exercise_id`,`occurrence_id`,`version_id`,`concept_id`),
  CONSTRAINT `ck_attempt_knowledge_role` CHECK ((`role` in (_utf8mb4'target',_utf8mb4'support')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `attempt_knowledge` WRITE;
/*!40000 ALTER TABLE `attempt_knowledge` DISABLE KEYS */;
/*!40000 ALTER TABLE `attempt_knowledge` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audio_alignment` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `asset_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `audio_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `transcript_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `timebase` varchar(24) NOT NULL,
  `tool` varchar(128) NOT NULL,
  `tool_version` varchar(64) NOT NULL,
  `parameters_json` json NOT NULL,
  `status` varchar(24) NOT NULL,
  `reviewer` varchar(128) DEFAULT NULL,
  `reviewed_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_alignment_asset` (`asset_id`,`version_id`),
  CONSTRAINT `audio_alignment_chk_1` CHECK ((`timebase` = _utf8mb4'asset_milliseconds')),
  CONSTRAINT `audio_alignment_chk_2` CHECK ((`status` in (_utf8mb4'auto_draft',_utf8mb4'needs_review',_utf8mb4'verified',_utf8mb4'rejected'))),
  CONSTRAINT `ck_alignment_review` CHECK (((`status` <> _utf8mb4'verified') or ((`reviewer` is not null) and (char_length(trim(`reviewer`)) > 0) and (`reviewed_at` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `audio_alignment` WRITE;
/*!40000 ALTER TABLE `audio_alignment` DISABLE KEYS */;
/*!40000 ALTER TABLE `audio_alignment` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audio_asset` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `license_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `source_kind` varchar(24) NOT NULL,
  `storage_key` varchar(128) NOT NULL,
  `mime_type` varchar(32) NOT NULL,
  `byte_size` int NOT NULL,
  `duration_ms` int NOT NULL,
  `sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `status` varchar(24) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `storage_key` (`storage_key`),
  UNIQUE KEY `uq_audio_version` (`id`,`lesson_version_id`),
  KEY `lesson_version_id` (`lesson_version_id`),
  KEY `license_id` (`license_id`),
  CONSTRAINT `audio_asset_chk_2` CHECK ((`mime_type` = _utf8mb4'audio/mpeg')),
  CONSTRAINT `audio_asset_chk_3` CHECK ((`byte_size` > 0)),
  CONSTRAINT `audio_asset_chk_4` CHECK ((`duration_ms` > 0)),
  CONSTRAINT `audio_asset_chk_5` CHECK ((`status` in (_utf8mb4'pending',_utf8mb4'ready',_utf8mb4'missing',_utf8mb4'withdrawn'))),
  CONSTRAINT `ck_audio_source_kind` CHECK ((`source_kind` in (_utf8mb4'original_tts',_utf8mb4'original_recording',_utf8mb4'licensed_audio')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `audio_asset` WRITE;
/*!40000 ALTER TABLE `audio_asset` DISABLE KEYS */;
INSERT INTO `audio_asset` VALUES ('demo-01-v1-a01','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/01.mp3','audio/mpeg',25277,3579,'90c66e629d9f24c496592dc2e70fd7ff7c813225deef0022460df5396ffdc6c6','ready'),('demo-01-v1-a02','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/02.mp3','audio/mpeg',25643,3631,'ca0f40378faf10aa19de23d542e4094665e01ad27f5b7720ad1e28467ee37754','ready'),('demo-01-v1-a03','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/03.mp3','audio/mpeg',19243,2717,'9c660eb468564c84146ad531b5b6f5878fbcf85009ea3c40a92bc002c8c376d2','ready'),('demo-01-v1-a04','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/04.mp3','audio/mpeg',25094,3553,'0ba1ba677d405267d607e79f2f5b39f5747fe11514510e075617e22e5bdf8939','ready'),('demo-01-v1-a05','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/05.mp3','audio/mpeg',20523,2900,'6745ddc16f9c0f42aed3c8f7d82311f2797665627be6e7a62fa77e3b69cd9b52','ready'),('demo-01-v1-a06','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/06.mp3','audio/mpeg',22168,3135,'2041131c2fb14f8c6effe0aadcf2caede3dd38de35a181e1e657c9a0f73476f2','ready'),('demo-01-v1-a07','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/07.mp3','audio/mpeg',15403,2168,'060aa44b3a3161daaa729dc1bc63b39e38295c7e9e065026f1cb31b0bf9eb679','ready'),('demo-01-v1-a08','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/08.mp3','audio/mpeg',24728,3500,'dd6265caabca5ebbb99029d2965282847552a1f3d00798746e0a13239f3de28b','ready'),('demo-01-v1-a09','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/09.mp3','audio/mpeg',17597,2482,'d84adf3ce9775ee2da626f1c89fdc558d54c1a4dda4c81c3e6edd029035f4fd6','ready'),('demo-01-v1-a10','demo-01-v1','demo-audio-v1','original_tts','demo-01/v1/audio/10.mp3','audio/mpeg',20888,2952,'5c4237c470fe273ae3b8a854c01c4e15eb929fb2589cafe52a888174c43620a5','ready'),('demo-01-v2-a01','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/01.mp3','audio/mpeg',20448,3408,'4b9a53e056377f039afbaf5b13d6af384265fb584087fef1ed7c932037c3ae0c','ready'),('demo-01-v2-a02','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/02.mp3','audio/mpeg',23616,3936,'2a92ea2f0254401b775ca0909da3298af149aa35d75eb67c08373c04a1b0fefb','ready'),('demo-01-v2-a03','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/03.mp3','audio/mpeg',15696,2616,'1c053cf756705dfde4df612eb33aafea4f198b1b6e9b85839f648b2bba4a988b','ready'),('demo-01-v2-a04','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/04.mp3','audio/mpeg',25200,4200,'8620ccfd1a480328767265d806a614ae3caffad65c9b910a0c6dcb98a50d5c28','ready'),('demo-01-v2-a05','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/05.mp3','audio/mpeg',15264,2544,'67c38c59992871687b5509b5ae5a6431f04c368e969033c18e5b2481c3419a0b','ready'),('demo-01-v2-a06','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/06.mp3','audio/mpeg',17424,2904,'bba41d99234f59338bb36c3912064b4db48df9b8340531aa1406219df2b5b87d','ready'),('demo-01-v2-a07','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/07.mp3','audio/mpeg',11376,1896,'43bea5d0071e3cba51723cf910b0fd5c472cee81326298ae4be287d56e2bceec','ready'),('demo-01-v2-a08','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/08.mp3','audio/mpeg',23616,3936,'4390b9909d9add200f6499d5e16d484a160bed0c3fd7784cc7177d2f452ab4bf','ready'),('demo-01-v2-a09','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/09.mp3','audio/mpeg',13392,2232,'252f691e7406ba15a915645d81266c3f24e230f81d8e281644d8ef4bfa8f3315','ready'),('demo-01-v2-a10','demo-01-v2','demo-edge-gb-v2','original_tts','demo-01/v2/audio/10.mp3','audio/mpeg',20592,3432,'fd3caf2e575955975ef48a7869fb243c908eb81e7b263c16c4582dab70086881','ready');
/*!40000 ALTER TABLE `audio_asset` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `catalog_key` varchar(64) NOT NULL,
  `sequence_no` int NOT NULL,
  `title` varchar(255) NOT NULL,
  `edition_label` varchar(100) NOT NULL,
  `availability` varchar(24) NOT NULL,
  `declared_lesson_count` int NOT NULL,
  `metadata_source` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_book_edition` (`catalog_key`,`edition_label`),
  UNIQUE KEY `uq_book_sequence` (`edition_label`,`sequence_no`),
  CONSTRAINT `book_chk_1` CHECK ((`availability` = _utf8mb4'catalog_only')),
  CONSTRAINT `book_chk_2` CHECK ((`declared_lesson_count` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `book` WRITE;
/*!40000 ALTER TABLE `book` DISABLE KEYS */;
INSERT INTO `book` VALUES ('nce-book-1','nce-1',1,'新概念英语第1册','1997 revised (catalog metadata only)','catalog_only',144,'references/phase1/Northstar_English_Phase1_桌面Web详细设计与验收.md#P02'),('nce-book-2','nce-2',2,'新概念英语第2册','1997 revised (catalog metadata only)','catalog_only',96,'references/phase1/Northstar_English_Phase1_桌面Web详细设计与验收.md#P02'),('nce-book-3','nce-3',3,'新概念英语第3册','1997 revised (catalog metadata only)','catalog_only',60,'references/phase1/Northstar_English_Phase1_桌面Web详细设计与验收.md#P02'),('nce-book-4','nce-4',4,'新概念英语第4册','1997 revised (catalog metadata only)','catalog_only',48,'references/phase1/Northstar_English_Phase1_桌面Web详细设计与验收.md#P02');
/*!40000 ALTER TABLE `book` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `command_receipt` (
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `payload_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `response_json` json DEFAULT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`event_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `command_receipt` WRITE;
/*!40000 ALTER TABLE `command_receipt` DISABLE KEYS */;
INSERT INTO `command_receipt` VALUES ('0478f920-8ec0-43fc-bf09-0239758754d2','a4abd9a02249aad59dcfeef368d1348690bcdb10da9f0d58eebc4df7c8b10c3a','{\"id\": \"c531303d-343f-4b83-ad23-e4051e3069d0\", \"state\": \"practiced\", \"versionNo\": 1}','2026-11-15 12:35:06.285'),('08a79c96-320d-49bf-9f2a-e6d6c14852e9','e9283f54c3f71b7839e312c44cfe0566249504eebfec983555c8d1aeda274920','{\"state\": \"practiced\", \"result\": {\"edits\": [{\"kind\": \"equal\", \"actual\": \"please\", \"expected\": \"please\", \"actualIndex\": 0, \"expectedIndex\": 0}, {\"kind\": \"equal\", \"actual\": \"put\", \"expected\": \"put\", \"actualIndex\": 1, \"expectedIndex\": 1}, {\"kind\": \"equal\", \"actual\": \"them\", \"expected\": \"them\", \"actualIndex\": 2, \"expectedIndex\": 2}, {\"kind\": \"replace\", \"actual\": \"behind\", \"expected\": \"beside\", \"actualIndex\": 3, \"expectedIndex\": 3}, {\"kind\": \"equal\", \"actual\": \"the\", \"expected\": \"the\", \"actualIndex\": 4, \"expectedIndex\": 4}, {\"kind\": \"equal\", \"actual\": \"blue\", \"expected\": \"blue\", \"actualIndex\": 5, \"expectedIndex\": 5}, {\"kind\": \"equal\", \"actual\": \"bench\", \"expected\": \"bench\", \"actualIndex\": 6, \"expectedIndex\": 6}], \"correct\": false, \"algorithmVersion\": \"english_token_v1\"}, \"eventId\": \"08a79c96-320d-49bf-9f2a-e6d6c14852e9\", \"rawText\": \"Please put them behind the blue bench.\", \"attemptId\": \"5fc7c466-6dd4-4605-9159-f71d3d67b9a1\", \"evidenceId\": \"f358ca13-d7f0-4e84-8516-61bd6ddc6eae\", \"reviewItemId\": \"demo-01-v2-s06-review\", \"standardText\": \"Please put them beside the blue bench.\", \"answerExposed\": false}','2026-11-15 12:35:06.198'),('6763b8b4-1a30-471a-9f56-c13e0c432f47','aa7383479b4841cca728e056923c79c477a16455f68fc388c72d1b71ab4358ed','{\"id\": \"e357f96b-5d6c-4bb5-acc1-7c5755561eb2\"}','2026-11-15 12:35:06.311');
/*!40000 ALTER TABLE `command_receipt` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `concept_review_card` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `owner_key` varchar(16) NOT NULL DEFAULT 'local',
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `prompt_kind` varchar(24) NOT NULL,
  `protocol_version` varchar(24) NOT NULL,
  `status` varchar(24) NOT NULL DEFAULT 'pending',
  `due_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `reps` int NOT NULL DEFAULT '0',
  `row_version` bigint NOT NULL DEFAULT '1',
  `scheduler_version` varchar(24) NOT NULL DEFAULT 'simple_v1',
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_concept_card` (`owner_key`,`concept_id`,`prompt_kind`,`protocol_version`),
  UNIQUE KEY `uq_concept_card_identity` (`id`,`concept_id`),
  KEY `ix_concept_card_due` (`status`,`due_at`,`id`),
  KEY `concept_id` (`concept_id`),
  CONSTRAINT `ck_concept_card_prompt` CHECK ((`prompt_kind` = _utf8mb4'meaning_recall')),
  CONSTRAINT `ck_concept_card_protocol` CHECK ((`protocol_version` = _utf8mb4'concept_review_v1')),
  CONSTRAINT `ck_concept_card_reps` CHECK ((`reps` >= 0)),
  CONSTRAINT `ck_concept_card_scheduler` CHECK ((`scheduler_version` = _utf8mb4'simple_v1')),
  CONSTRAINT `ck_concept_card_status` CHECK ((`status` = _utf8mb4'pending'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `concept_review_card` WRITE;
/*!40000 ALTER TABLE `concept_review_card` DISABLE KEYS */;
INSERT INTO `concept_review_card` VALUES ('fcdc5ba7-e0f0-11f1-9919-4ea33ff2c95f','local','r3-db-fixture-concept','meaning_recall','concept_review_v1','pending','2026-11-15 12:35:06.426',0,1,'simple_v1','2026-11-15 12:35:06.426','2026-11-15 12:35:06.426');
/*!40000 ALTER TABLE `concept_review_card` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `concept_review_result` (
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `card_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `rating` varchar(16) NOT NULL,
  `origin` varchar(24) NOT NULL DEFAULT 'self_rating',
  `scheduler_version` varchar(24) NOT NULL DEFAULT 'simple_v1',
  `previous_due_at` datetime(3) NOT NULL,
  `next_due_at` datetime(3) NOT NULL,
  `previous_row_version` bigint NOT NULL,
  `client_occurred_at` varchar(40) NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`event_id`),
  UNIQUE KEY `uq_concept_result_version` (`card_id`,`previous_row_version`),
  CONSTRAINT `ck_concept_result_origin` CHECK ((`origin` = _utf8mb4'self_rating')),
  CONSTRAINT `ck_concept_result_rating` CHECK ((`rating` in (_utf8mb4'again',_utf8mb4'good'))),
  CONSTRAINT `ck_concept_result_scheduler` CHECK ((`scheduler_version` = _utf8mb4'simple_v1'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `concept_review_result` WRITE;
/*!40000 ALTER TABLE `concept_review_result` DISABLE KEYS */;
/*!40000 ALTER TABLE `concept_review_result` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `concept_review_source` (
  `card_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `occurrence_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`card_id`,`attempt_id`,`occurrence_id`),
  KEY `card_id` (`card_id`,`concept_id`),
  KEY `attempt_id` (`attempt_id`,`occurrence_id`,`exercise_id`,`version_id`,`concept_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `concept_review_source` WRITE;
/*!40000 ALTER TABLE `concept_review_source` DISABLE KEYS */;
/*!40000 ALTER TABLE `concept_review_source` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `content_license` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `source_type` varchar(20) NOT NULL,
  `source_ref` varchar(255) NOT NULL,
  `review_status` varchar(24) NOT NULL,
  `details_json` json NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_license_source` (`source_ref`,`source_type`),
  CONSTRAINT `content_license_chk_1` CHECK ((`source_type` in (_utf8mb4'original',_utf8mb4'licensed'))),
  CONSTRAINT `content_license_chk_2` CHECK ((`review_status` in (_utf8mb4'pending_review',_utf8mb4'confirmed',_utf8mb4'rejected',_utf8mb4'expired')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `content_license` WRITE;
/*!40000 ALTER TABLE `content_license` DISABLE KEYS */;
INSERT INTO `content_license` VALUES ('demo-audio-v1','original','prototype:0debbd92494b34f9905e38386fe57fc833170c8dfd2ed50e1fa1cc5a4623306f:audio','pending_review','{\"id\": \"demo-audio-v1\", \"owner\": \"unknown\", \"voice\": \"unknown\", \"medium\": \"audio\", \"proofRef\": null, \"generator\": \"unknown\", \"sourceRef\": \"prototype:0debbd92494b34f9905e38386fe57fc833170c8dfd2ed50e1fa1cc5a4623306f:audio\", \"territory\": \"unknown\", \"sourceType\": \"original\", \"declaration\": \"参考设计声明文本及讲解原创、音频本地合成用于功能测试；未取得独立授权凭据。\", \"rightsScope\": \"local_test_only; formal publication blocked pending review\", \"reviewStatus\": \"pending_review\"}'),('demo-edge-gb-v2','original','edge-tts:7.3.1:demo-01-v2','pending_review','{\"id\": \"demo-edge-gb-v2\", \"owner\": \"unknown\", \"voice\": \"Mia=en-GB-SoniaNeural; Leo=en-GB-RyanNeural\", \"medium\": \"audio\", \"proofRef\": null, \"generator\": \"edge-tts 7.3.1 / Microsoft Edge online text-to-speech\", \"sourceRef\": \"edge-tts:7.3.1:demo-01-v2\", \"territory\": \"unknown\", \"parameters\": {\"rate\": \"+0%\", \"pitch\": \"+0Hz\", \"format\": \"audio-24khz-48kbitrate-mono-mp3\", \"volume\": \"+0%\"}, \"sourceType\": \"original\", \"declaration\": \"从本项目原创10句文本在线合成；生成技术与参数已记录，服务及输出正式发布权利尚未独立核实。\", \"rightsScope\": \"local_test_only; formal publication blocked pending review\", \"reviewStatus\": \"pending_review\", \"generatedDate\": \"2026-10-22\", \"selectionEvidence\": \"2026-10-22 user listening preference: British Edge Sonia/Ryan is better; local technical evaluation passed\"}'),('demo-text-v1','original','prototype:0debbd92494b34f9905e38386fe57fc833170c8dfd2ed50e1fa1cc5a4623306f:text','pending_review','{\"id\": \"demo-text-v1\", \"owner\": \"unknown\", \"voice\": \"unknown\", \"medium\": \"text\", \"proofRef\": null, \"generator\": \"unknown\", \"sourceRef\": \"prototype:0debbd92494b34f9905e38386fe57fc833170c8dfd2ed50e1fa1cc5a4623306f:text\", \"territory\": \"unknown\", \"sourceType\": \"original\", \"declaration\": \"参考设计声明文本及讲解原创、音频本地合成用于功能测试；未取得独立授权凭据。\", \"rightsScope\": \"local_test_only; formal publication blocked pending review\", \"reviewStatus\": \"pending_review\"}');
/*!40000 ALTER TABLE `content_license` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `content_validation` (
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `snapshot_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `content_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `manifest_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `algorithm` varchar(40) NOT NULL,
  `reviewer` varchar(128) NOT NULL,
  `validated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`version_id`),
  CONSTRAINT `content_validation_chk_1` CHECK ((`algorithm` = _utf8mb4'northstar.relational.v1'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `content_validation` WRITE;
/*!40000 ALTER TABLE `content_validation` DISABLE KEYS */;
/*!40000 ALTER TABLE `content_validation` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `kind` varchar(24) NOT NULL,
  `algorithm_version` varchar(32) NOT NULL DEFAULT 'english_token_v1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_exercise_context` (`id`,`version_id`,`sentence_id`),
  UNIQUE KEY `uq_exercise_version` (`id`,`version_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `ck_exercise_kind` CHECK ((`kind` in (_utf8mb4'dictation',_utf8mb4'reading_choice',_utf8mb4'quiz_choice')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise` WRITE;
/*!40000 ALTER TABLE `exercise` DISABLE KEYS */;
INSERT INTO `exercise` VALUES ('demo-01-v1-quiz-01','demo-01','demo-01-v1','demo-01-v1-s01','quiz_choice','quiz_choice_v1'),('demo-01-v1-quiz-02','demo-01','demo-01-v1','demo-01-v1-s06','quiz_choice','quiz_choice_v1'),('demo-01-v1-quiz-03','demo-01','demo-01-v1','demo-01-v1-s06','quiz_choice','quiz_choice_v1'),('demo-01-v1-reading-01','demo-01','demo-01-v1','demo-01-v1-s06','reading_choice','reading_choice_v1'),('demo-01-v1-s01-dictation','demo-01','demo-01-v1','demo-01-v1-s01','dictation','english_token_v1'),('demo-01-v1-s02-dictation','demo-01','demo-01-v1','demo-01-v1-s02','dictation','english_token_v1'),('demo-01-v1-s03-dictation','demo-01','demo-01-v1','demo-01-v1-s03','dictation','english_token_v1'),('demo-01-v1-s04-dictation','demo-01','demo-01-v1','demo-01-v1-s04','dictation','english_token_v1'),('demo-01-v1-s05-dictation','demo-01','demo-01-v1','demo-01-v1-s05','dictation','english_token_v1'),('demo-01-v1-s06-dictation','demo-01','demo-01-v1','demo-01-v1-s06','dictation','english_token_v1'),('demo-01-v1-s07-dictation','demo-01','demo-01-v1','demo-01-v1-s07','dictation','english_token_v1'),('demo-01-v1-s08-dictation','demo-01','demo-01-v1','demo-01-v1-s08','dictation','english_token_v1'),('demo-01-v1-s09-dictation','demo-01','demo-01-v1','demo-01-v1-s09','dictation','english_token_v1'),('demo-01-v1-s10-dictation','demo-01','demo-01-v1','demo-01-v1-s10','dictation','english_token_v1'),('demo-01-v2-quiz-01','demo-01','demo-01-v2','demo-01-v2-s01','quiz_choice','quiz_choice_v1'),('demo-01-v2-quiz-02','demo-01','demo-01-v2','demo-01-v2-s06','quiz_choice','quiz_choice_v1'),('demo-01-v2-quiz-03','demo-01','demo-01-v2','demo-01-v2-s06','quiz_choice','quiz_choice_v1'),('demo-01-v2-reading-01','demo-01','demo-01-v2','demo-01-v2-s06','reading_choice','reading_choice_v1'),('demo-01-v2-s01-dictation','demo-01','demo-01-v2','demo-01-v2-s01','dictation','english_token_v1'),('demo-01-v2-s02-dictation','demo-01','demo-01-v2','demo-01-v2-s02','dictation','english_token_v1'),('demo-01-v2-s03-dictation','demo-01','demo-01-v2','demo-01-v2-s03','dictation','english_token_v1'),('demo-01-v2-s04-dictation','demo-01','demo-01-v2','demo-01-v2-s04','dictation','english_token_v1'),('demo-01-v2-s05-dictation','demo-01','demo-01-v2','demo-01-v2-s05','dictation','english_token_v1'),('demo-01-v2-s06-dictation','demo-01','demo-01-v2','demo-01-v2-s06','dictation','english_token_v1'),('demo-01-v2-s07-dictation','demo-01','demo-01-v2','demo-01-v2-s07','dictation','english_token_v1'),('demo-01-v2-s08-dictation','demo-01','demo-01-v2','demo-01-v2-s08','dictation','english_token_v1'),('demo-01-v2-s09-dictation','demo-01','demo-01-v2','demo-01-v2-s09','dictation','english_token_v1'),('demo-01-v2-s10-dictation','demo-01','demo-01-v2','demo-01-v2-s10','dictation','english_token_v1');
/*!40000 ALTER TABLE `exercise` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_attempt` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `raw_text` text NOT NULL,
  `correct` tinyint(1) NOT NULL,
  `answer_exposed` tinyint(1) NOT NULL,
  `algorithm_version` varchar(32) NOT NULL,
  `result_json` json NOT NULL,
  `client_occurred_at` varchar(40) NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_id` (`event_id`),
  UNIQUE KEY `uq_attempt_event` (`id`,`event_id`),
  UNIQUE KEY `uq_attempt_target` (`id`,`version_id`,`sentence_id`),
  UNIQUE KEY `uq_attempt_exercise` (`id`,`exercise_id`,`version_id`,`sentence_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `exercise_id` (`exercise_id`,`version_id`,`sentence_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_attempt` WRITE;
/*!40000 ALTER TABLE `exercise_attempt` DISABLE KEYS */;
INSERT INTO `exercise_attempt` VALUES ('5fc7c466-6dd4-4605-9159-f71d3d67b9a1','08a79c96-320d-49bf-9f2a-e6d6c14852e9','demo-01','demo-01-v2','demo-01-v2-s06','demo-01-v2-s06-dictation','Please put them behind the blue bench.',0,0,'english_token_v1','{\"edits\": [{\"kind\": \"equal\", \"actual\": \"please\", \"expected\": \"please\", \"actualIndex\": 0, \"expectedIndex\": 0}, {\"kind\": \"equal\", \"actual\": \"put\", \"expected\": \"put\", \"actualIndex\": 1, \"expectedIndex\": 1}, {\"kind\": \"equal\", \"actual\": \"them\", \"expected\": \"them\", \"actualIndex\": 2, \"expectedIndex\": 2}, {\"kind\": \"replace\", \"actual\": \"behind\", \"expected\": \"beside\", \"actualIndex\": 3, \"expectedIndex\": 3}, {\"kind\": \"equal\", \"actual\": \"the\", \"expected\": \"the\", \"actualIndex\": 4, \"expectedIndex\": 4}, {\"kind\": \"equal\", \"actual\": \"blue\", \"expected\": \"blue\", \"actualIndex\": 5, \"expectedIndex\": 5}, {\"kind\": \"equal\", \"actual\": \"bench\", \"expected\": \"bench\", \"actualIndex\": 6, \"expectedIndex\": 6}], \"correct\": false, \"algorithmVersion\": \"english_token_v1\"}','2026-11-15T00:00:00Z','2026-11-15 12:35:06.244');
/*!40000 ALTER TABLE `exercise_attempt` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_draft` (
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `raw_text` text NOT NULL,
  `row_version` bigint NOT NULL DEFAULT '1',
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`sentence_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `exercise_draft_chk_1` CHECK ((`row_version` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_draft` WRITE;
/*!40000 ALTER TABLE `exercise_draft` DISABLE KEYS */;
/*!40000 ALTER TABLE `exercise_draft` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_knowledge` (
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `occurrence_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `role` varchar(16) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`exercise_id`,`occurrence_id`),
  UNIQUE KEY `uq_exercise_knowledge_context` (`exercise_id`,`occurrence_id`,`version_id`,`concept_id`),
  KEY `exercise_id` (`exercise_id`,`version_id`),
  KEY `occurrence_id` (`occurrence_id`,`version_id`,`concept_id`),
  CONSTRAINT `ck_exercise_knowledge_role` CHECK ((`role` in (_utf8mb4'target',_utf8mb4'support')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_knowledge` WRITE;
/*!40000 ALTER TABLE `exercise_knowledge` DISABLE KEYS */;
/*!40000 ALTER TABLE `exercise_knowledge` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_sentence` (
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `role` varchar(16) NOT NULL,
  `primary_guard` char(64) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS ((case when (`role` = _utf8mb4'primary') then `exercise_id` else NULL end)) STORED,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`exercise_id`,`sentence_id`),
  UNIQUE KEY `uq_exercise_sentence_context` (`exercise_id`,`version_id`,`sentence_id`),
  UNIQUE KEY `uq_exercise_sentence_primary` (`primary_guard`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `ck_exercise_sentence_role` CHECK ((`role` in (_utf8mb4'primary',_utf8mb4'supporting')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_sentence` WRITE;
/*!40000 ALTER TABLE `exercise_sentence` DISABLE KEYS */;
/*!40000 ALTER TABLE `exercise_sentence` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_set` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `purpose` varchar(24) NOT NULL,
  `protocol_version` varchar(32) NOT NULL,
  `context_group_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `set_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `frozen` tinyint(1) NOT NULL DEFAULT '0',
  `snapshot_origin` varchar(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_set_version` (`id`,`version_id`),
  UNIQUE KEY `uq_default_quiz` (`version_id`,`purpose`),
  CONSTRAINT `exercise_set_chk_1` CHECK ((`purpose` = _utf8mb4'practice')),
  CONSTRAINT `exercise_set_chk_2` CHECK ((`protocol_version` = _utf8mb4'quiz_choice_v1')),
  CONSTRAINT `exercise_set_chk_3` CHECK ((`snapshot_origin` in (_utf8mb4'legacy_reconstructed',_utf8mb4'version_content'))),
  CONSTRAINT `exercise_set_chk_4` CHECK (((0 = `frozen`) or (`set_hash` is not null)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_set` WRITE;
/*!40000 ALTER TABLE `exercise_set` DISABLE KEYS */;
INSERT INTO `exercise_set` VALUES ('2331bc22-5103-458f-b485-4ab936bd309e','demo-01-v2','practice','quiz_choice_v1',NULL,'bb5e4a37f948054b71a1496ae39cd060d32fa8c55bd15715993b426c0b5bea88',1,'version_content'),('8e0ed5b5-5862-4444-a1e2-4b6141756c1f','demo-01-v1','practice','quiz_choice_v1',NULL,'32e80da0d8ac9ba8cdbd4c948ba94372100a56a4f89252358c8f1a6fd75efdb4',1,'version_content');
/*!40000 ALTER TABLE `exercise_set` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exercise_set_item` (
  `set_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `ordinal` int NOT NULL,
  `question_json` json NOT NULL,
  `item_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`set_id`,`exercise_id`),
  UNIQUE KEY `uq_set_ordinal` (`set_id`,`ordinal`),
  UNIQUE KEY `uq_set_item_context` (`set_id`,`exercise_id`,`version_id`,`sentence_id`),
  KEY `set_id` (`set_id`,`version_id`),
  KEY `exercise_id` (`exercise_id`,`version_id`,`sentence_id`,`knowledge_point_id`),
  CONSTRAINT `exercise_set_item_chk_1` CHECK ((`ordinal` between 1 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `exercise_set_item` WRITE;
/*!40000 ALTER TABLE `exercise_set_item` DISABLE KEYS */;
INSERT INTO `exercise_set_item` VALUES ('2331bc22-5103-458f-b485-4ab936bd309e','demo-01-v2-quiz-01','demo-01-v2','demo-01-v2-s01','demo-01-v2-kp-community-garden',1,'{\"id\": \"demo-01-v2-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v2-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v2-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v2-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v2-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v2-s01\"]}','ed102bd6c78121ebed3b7569eb26727766bfc5194d85ade68f4acfe1787d397c'),('2331bc22-5103-458f-b485-4ab936bd309e','demo-01-v2-quiz-02','demo-01-v2','demo-01-v2-s06','demo-01-v2-kp-beside',2,'{\"id\": \"demo-01-v2-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v2-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v2-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v2-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v2-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}','b1a710eab630636851da50a06089a29b3c6eb0afd00c9cd8024b0590fb53277f'),('2331bc22-5103-458f-b485-4ab936bd309e','demo-01-v2-quiz-03','demo-01-v2','demo-01-v2-s06','demo-01-v2-kp-please',3,'{\"id\": \"demo-01-v2-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v2-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v2-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v2-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v2-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}','9ba21e5be9b8ce08e8e32ce4f769db37598eaf68d7d24b9aa2aba35c7849a56c'),('8e0ed5b5-5862-4444-a1e2-4b6141756c1f','demo-01-v1-quiz-01','demo-01-v1','demo-01-v1-s01','demo-01-v1-kp-community-garden',1,'{\"id\": \"demo-01-v1-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v1-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v1-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v1-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v1-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v1-s01\"]}','574192fa2df21a68d6de4f4c5bbd93b1cf0cde7870667daa2f72ef103f28058d'),('8e0ed5b5-5862-4444-a1e2-4b6141756c1f','demo-01-v1-quiz-02','demo-01-v1','demo-01-v1-s06','demo-01-v1-kp-beside',2,'{\"id\": \"demo-01-v1-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v1-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v1-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v1-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v1-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}','4893dcf45487629f1d36b9eb7cdcc84b259b84c2049578962d2be6bd63362745'),('8e0ed5b5-5862-4444-a1e2-4b6141756c1f','demo-01-v1-quiz-03','demo-01-v1','demo-01-v1-s06','demo-01-v1-kp-please',3,'{\"id\": \"demo-01-v1-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v1-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v1-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v1-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v1-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}','ae0a0984e4ef312d6f47791af578b5e4425114b624e9955219fc568c7baa03c7');
/*!40000 ALTER TABLE `exercise_set_item` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `flyway_schema_history` (
  `installed_rank` int NOT NULL,
  `version` varchar(50) DEFAULT NULL,
  `description` varchar(200) NOT NULL,
  `type` varchar(20) NOT NULL,
  `script` varchar(1000) NOT NULL,
  `checksum` int DEFAULT NULL,
  `installed_by` varchar(100) NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`),
  KEY `flyway_schema_history_s_idx` (`success`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `flyway_schema_history` WRITE;
/*!40000 ALTER TABLE `flyway_schema_history` DISABLE KEYS */;
INSERT INTO `flyway_schema_history` VALUES (1,'001','local settings and environment','SQL','V001__local_settings_and_environment.sql',1471618639,'northstar_migrator','2026-11-15 12:34:59',23,1),(2,'002','catalog content versions','SQL','V002__catalog_content_versions.sql',-2144798329,'northstar_migrator','2026-11-15 12:34:59',103,1),(3,'003','study session resume','SQL','V003__study_session_resume.sql',48286543,'northstar_migrator','2026-11-15 12:34:59',22,1),(4,'004','attempts evidence drafts review sources','SQL','V004__attempts_evidence_drafts_review_sources.sql',-1456550431,'northstar_migrator','2026-11-15 12:34:59',171,1),(5,'005','knowledge points and exercise links','SQL','V005__knowledge_points_and_exercise_links.sql',-429000248,'northstar_migrator','2026-11-15 12:34:59',91,1),(6,'006','recordings and writing revisions','SQL','V006__recordings_and_writing_revisions.sql',-240614492,'northstar_migrator','2026-11-15 12:34:59',74,1),(7,'007','quiz runs and review results','SQL','V007__quiz_runs_and_review_results.sql',-692164458,'northstar_migrator','2026-11-15 12:34:59',101,1),(8,'008','recording preference','SQL','V008__recording_preference.sql',-1543956184,'northstar_migrator','2026-11-15 12:34:59',9,1),(9,'009.01','paragraph table','SQL','V009_01__paragraph_table.sql',1731004367,'northstar_migrator','2026-11-15 12:35:00',12,1),(10,'009.02','sentence paragraph column','SQL','V009_02__sentence_paragraph_column.sql',-1851757044,'northstar_migrator','2026-11-15 12:35:00',30,1),(11,'009.03','demo paragraph backfill','SQL','V009_03__demo_paragraph_backfill.sql',-640997792,'northstar_migrator','2026-11-15 12:35:00',5,1),(12,'009.04','sentence paragraph constraint','SQL','V009_04__sentence_paragraph_constraint.sql',-1234805181,'northstar_migrator','2026-11-15 12:35:00',34,1),(13,'009.05','lesson catalog order','SQL','V009_05__lesson_catalog_order.sql',-734876503,'northstar_migrator','2026-11-15 12:35:00',24,1),(14,'009.06','content identity registries','SQL','V009_06__content_identity_registries.sql',782493301,'northstar_migrator','2026-11-15 12:35:00',21,1),(15,'009.07','identity context columns','SQL','V009_07__identity_context_columns.sql',-1395899468,'northstar_migrator','2026-11-15 12:35:00',44,1),(16,'009.08','legacy identity registration','SQL','V009_08__legacy_identity_registration.sql',153376039,'northstar_migrator','2026-11-15 12:35:00',34,1),(17,'009.09','identity context constraints','SQL','V009_09__identity_context_constraints.sql',-1471086145,'northstar_migrator','2026-11-15 12:35:00',87,1),(18,'009.10','version sentence mapping','SQL','V009_10__version_sentence_mapping.sql',-1119391094,'northstar_migrator','2026-11-15 12:35:00',17,1),(19,'009.11','version publication lifecycle','SQL','V009_11__version_publication_lifecycle.sql',-1039825711,'northstar_migrator','2026-11-15 12:35:00',30,1),(20,'009.12','publication validation and audit','SQL','V009_12__publication_validation_and_audit.sql',273627207,'northstar_migrator','2026-11-15 12:35:00',17,1),(21,'009.13','original lesson kind','SQL','V009_13__original_lesson_kind.sql',784961628,'northstar_migrator','2026-11-15 12:35:00',24,1),(22,'009.14','original recording source','SQL','V009_14__original_recording_source.sql',-1154331714,'northstar_migrator','2026-11-15 12:35:00',24,1),(23,'009.15','mapping null safety','SQL','V009_15__mapping_null_safety.sql',1720131740,'northstar_migrator','2026-11-15 12:35:00',47,1),(24,'010.01','sentence audio support index','SQL','V010_01__sentence_audio_support_index.sql',1532397938,'northstar_migrator','2026-11-15 12:35:00',3,1),(25,'010.02','shared sentence audio','SQL','V010_02__shared_sentence_audio.sql',-1975138483,'northstar_migrator','2026-11-15 12:35:00',16,1),(26,'010.03','nonzero sentence interval','SQL','V010_03__nonzero_sentence_interval.sql',-1195449387,'northstar_migrator','2026-11-15 12:35:00',38,1),(27,'010.04','lesson main audio','SQL','V010_04__lesson_main_audio.sql',578955897,'northstar_migrator','2026-11-15 12:35:00',11,1),(28,'010.05','audio alignment review','SQL','V010_05__audio_alignment_review.sql',1505527587,'northstar_migrator','2026-11-15 12:35:00',10,1),(29,'010.06','explicit playback resume','SQL','V010_06__explicit_playback_resume.sql',905515044,'northstar_migrator','2026-11-15 12:35:00',29,1),(30,'011.01','quiz support keys','SQL','V011_01__quiz_support_keys.sql',-523658445,'northstar_migrator','2026-11-15 12:35:00',24,1),(31,'011.02','exercise set','SQL','V011_02__exercise_set.sql',-149241912,'northstar_migrator','2026-11-15 12:35:00',10,1),(32,'011.03','exercise set item','SQL','V011_03__exercise_set_item.sql',1782829199,'northstar_migrator','2026-11-15 12:35:00',12,1),(33,'011.04','quiz run counts','SQL','V011_04__quiz_run_counts.sql',222935814,'northstar_migrator','2026-11-15 12:35:00',15,1),(34,'011.05','quiz run item','SQL','V011_05__quiz_run_item.sql',-782518225,'northstar_migrator','2026-11-15 12:35:00',16,1),(35,'011.06','verified quiz backfill','SQL','V011_06__verified_quiz_backfill.sql',-1279464633,'northstar_migrator','2026-11-15 12:35:00',9,1),(36,'011.07','quiz count constraint','SQL','V011_07__quiz_count_constraint.sql',1593452627,'northstar_migrator','2026-11-15 12:35:00',22,1),(37,'011.08','quiz integrity','SQL','V011_08__quiz_integrity.sql',-1473295800,'northstar_migrator','2026-11-15 12:35:01',63,1),(38,'011.09','quiz freeze guards','SQL','V011_09__quiz_freeze_guards.sql',230115653,'northstar_migrator','2026-11-15 12:35:01',16,1),(39,'012.01','knowledge concept','SQL','V012_01__knowledge_concept.sql',-1290871984,'northstar_migrator','2026-11-15 12:35:01',33,1),(40,'012.02','knowledge occurrence','SQL','V012_02__knowledge_occurrence.sql',-879379717,'northstar_migrator','2026-11-15 12:35:01',39,1),(41,'012.03','legacy knowledge link','SQL','V012_03__legacy_knowledge_link.sql',-880535712,'northstar_migrator','2026-11-15 12:35:01',15,1),(42,'012.04','exercise sentence','SQL','V012_04__exercise_sentence.sql',163284702,'northstar_migrator','2026-11-15 12:35:01',21,1),(43,'012.05','exercise knowledge','SQL','V012_05__exercise_knowledge.sql',31911119,'northstar_migrator','2026-11-15 12:35:01',12,1),(44,'012.06','knowledge projection','SQL','V012_06__knowledge_projection.sql',-1185260865,'northstar_migrator','2026-11-15 12:35:01',61,1),(45,'012.07','attempt knowledge','SQL','V012_07__attempt_knowledge.sql',-1089621767,'northstar_migrator','2026-11-15 12:35:01',22,1),(46,'012.08','occurrence revision integrity','SQL','V012_08__occurrence_revision_integrity.sql',614772575,'northstar_migrator','2026-11-15 12:35:01',46,1),(47,'012.09','concept review card','SQL','V012_09__concept_review_card.sql',-1897723092,'northstar_migrator','2026-11-15 12:35:01',17,1),(48,'012.10','concept review source','SQL','V012_10__concept_review_source.sql',1214340811,'northstar_migrator','2026-11-15 12:35:01',20,1),(49,'012.11','concept review result','SQL','V012_11__concept_review_result.sql',747985570,'northstar_migrator','2026-11-15 12:35:01',16,1),(50,'012.12','review result immutable','SQL','V012_12__review_result_immutable.sql',850502351,'northstar_migrator','2026-11-15 12:35:01',3,1),(51,'013.01','import batch','SQL','V013_01__import_batch.sql',-242417795,'northstar_migrator','2026-11-15 12:35:01',8,1),(52,'013.02','import entry','SQL','V013_02__import_entry.sql',-1886819888,'northstar_migrator','2026-11-15 12:35:01',9,1),(53,'013.03','import mutex','SQL','V013_03__import_mutex.sql',702772253,'northstar_migrator','2026-11-15 12:35:01',6,1),(54,'013.04','import mutex seed','SQL','V013_04__import_mutex_seed.sql',-1137159881,'northstar_migrator','2026-11-15 12:35:01',1,1);
/*!40000 ALTER TABLE `flyway_schema_history` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `import_batch` (
  `package_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `package_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `raw_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `manifest_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `plan_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `target_identity` varchar(255) NOT NULL,
  `schema_version` varchar(32) NOT NULL,
  `package_json` json NOT NULL,
  `manifest_json` json NOT NULL,
  `plan_json` json NOT NULL,
  `state` varchar(24) NOT NULL,
  `error_code` varchar(128) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`package_id`),
  CONSTRAINT `import_batch_chk_1` CHECK ((`state` in (_utf8mb4'validated',_utf8mb4'staged',_utf8mb4'materialized',_utf8mb4'applied',_utf8mb4'published',_utf8mb4'partial_failed')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `import_batch` WRITE;
/*!40000 ALTER TABLE `import_batch` DISABLE KEYS */;
/*!40000 ALTER TABLE `import_batch` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `import_entry` (
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `package_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `expected_current_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `snapshot_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `state` varchar(24) NOT NULL,
  `applied_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`version_id`),
  UNIQUE KEY `uq_import_package` (`package_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  CONSTRAINT `import_entry_chk_1` CHECK ((`state` in (_utf8mb4'applied',_utf8mb4'published')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `import_entry` WRITE;
/*!40000 ALTER TABLE `import_entry` DISABLE KEYS */;
/*!40000 ALTER TABLE `import_entry` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `import_mutex` (
  `id` varchar(24) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `ck_import_mutex` CHECK ((`id` = _utf8mb4'content-import'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `import_mutex` WRITE;
/*!40000 ALTER TABLE `import_mutex` DISABLE KEYS */;
INSERT INTO `import_mutex` VALUES ('content-import');
/*!40000 ALTER TABLE `import_mutex` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `knowledge_concept` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `kind` varchar(24) NOT NULL,
  `canonical_key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin NOT NULL,
  `sense_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_concept_identity` (`kind`,`canonical_key`,`sense_key`),
  CONSTRAINT `ck_knowledge_kind` CHECK ((`kind` in (_utf8mb4'vocabulary',_utf8mb4'grammar',_utf8mb4'collocation',_utf8mb4'pattern')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `knowledge_concept` WRITE;
/*!40000 ALTER TABLE `knowledge_concept` DISABLE KEYS */;
INSERT INTO `knowledge_concept` VALUES ('r3-db-fixture-concept','vocabulary','r3-db-fixture','restore-only','2026-11-15 12:35:06.424');
/*!40000 ALTER TABLE `knowledge_concept` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `knowledge_concept_revision` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `revision_no` int NOT NULL,
  `display_name` varchar(255) NOT NULL,
  `explanation` text NOT NULL,
  `source_ref` varchar(255) NOT NULL,
  `reviewer` varchar(128) NOT NULL,
  `review_status` varchar(24) NOT NULL,
  `reviewed_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_concept_revision` (`concept_id`,`revision_no`),
  UNIQUE KEY `uq_revision_id_concept` (`id`,`concept_id`),
  CONSTRAINT `ck_revision_confirmed` CHECK (((`review_status` = _utf8mb4'confirmed') = (`reviewed_at` is not null))),
  CONSTRAINT `ck_revision_no` CHECK ((`revision_no` >= 1)),
  CONSTRAINT `ck_revision_status` CHECK ((`review_status` in (_utf8mb4'pending_review',_utf8mb4'confirmed',_utf8mb4'rejected')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `knowledge_concept_revision` WRITE;
/*!40000 ALTER TABLE `knowledge_concept_revision` DISABLE KEYS */;
/*!40000 ALTER TABLE `knowledge_concept_revision` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `knowledge_occurrence` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `revision_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `scope` varchar(16) NOT NULL,
  `paragraph_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `location_guard` varchar(80) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS ((case `scope` when _utf8mb4'lesson' then _ascii'L' when _utf8mb4'paragraph' then concat(_ascii'P:',`paragraph_id`) else concat(_ascii'S:',`sentence_id`) end)) STORED,
  `usage_json` json NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_occurrence_context` (`id`,`version_id`,`concept_id`),
  UNIQUE KEY `uq_occurrence_location` (`version_id`,`revision_id`,`location_guard`),
  KEY `concept_id` (`concept_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `paragraph_id` (`paragraph_id`,`version_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`,`paragraph_id`),
  KEY `fk_occurrence_revision_concept` (`revision_id`,`concept_id`),
  CONSTRAINT `ck_occurrence_scope` CHECK ((((`scope` = _utf8mb4'lesson') and (`paragraph_id` is null) and (`sentence_id` is null)) or ((`scope` = _utf8mb4'paragraph') and (`paragraph_id` is not null) and (`sentence_id` is null)) or ((`scope` = _utf8mb4'sentence') and (`paragraph_id` is not null) and (`sentence_id` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `knowledge_occurrence` WRITE;
/*!40000 ALTER TABLE `knowledge_occurrence` DISABLE KEYS */;
/*!40000 ALTER TABLE `knowledge_occurrence` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `knowledge_point` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `term` varchar(100) NOT NULL,
  `meaning` varchar(255) NOT NULL,
  `usage_note` varchar(255) NOT NULL,
  `example_text` text NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_knowledge_context` (`id`,`version_id`,`sentence_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `knowledge_point` WRITE;
/*!40000 ALTER TABLE `knowledge_point` DISABLE KEYS */;
INSERT INTO `knowledge_point` VALUES ('demo-01-v1-kp-bench','demo-01','demo-01-v1','demo-01-v1-s06','bench','长椅','名词 · 本课指供人坐的长椅','the blue bench'),('demo-01-v1-kp-beside','demo-01','demo-01-v1','demo-01-v1-s06','beside','在……旁边','介词 · 表示在某物旁边，相当于 next to','Please put them beside the blue bench.'),('demo-01-v1-kp-community-garden','demo-01','demo-01-v1','demo-01-v1-s01','community garden','社区花园','名词短语 · 本课指社区共用的花园','Is this the community garden?'),('demo-01-v1-kp-please','demo-01','demo-01-v1','demo-01-v1-s06','please + verb','请……（礼貌请求）','本地预置讲解 · please + 动词原形','Please put them beside the blue bench.'),('demo-01-v1-kp-soil','demo-01','demo-01-v1','demo-01-v1-s08','soil','土壤','不可数名词 · 本课指种植物的土壤','The soil is still wet.'),('demo-01-v1-kp-watering-can','demo-01','demo-01-v1','demo-01-v1-s09','watering can','浇水壶','名词短语 · 本课指浇水用的壶','I can bring a watering can.'),('demo-01-v2-kp-bench','demo-01','demo-01-v2','demo-01-v2-s06','bench','长椅','名词 · 本课指供人坐的长椅','the blue bench'),('demo-01-v2-kp-beside','demo-01','demo-01-v2','demo-01-v2-s06','beside','在……旁边','介词 · 表示在某物旁边，相当于 next to','Please put them beside the blue bench.'),('demo-01-v2-kp-community-garden','demo-01','demo-01-v2','demo-01-v2-s01','community garden','社区花园','名词短语 · 本课指社区共用的花园','Is this the community garden?'),('demo-01-v2-kp-please','demo-01','demo-01-v2','demo-01-v2-s06','please + verb','请……（礼貌请求）','本地预置讲解 · please + 动词原形','Please put them beside the blue bench.'),('demo-01-v2-kp-soil','demo-01','demo-01-v2','demo-01-v2-s08','soil','土壤','不可数名词 · 本课指种植物的土壤','The soil is still wet.'),('demo-01-v2-kp-watering-can','demo-01','demo-01-v2','demo-01-v2-s09','watering can','浇水壶','名词短语 · 本课指浇水用的壶','I can bring a watering can.');
/*!40000 ALTER TABLE `knowledge_point` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `knowledge_projection` (
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `protocol_version` varchar(32) NOT NULL,
  `relations_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `registered_by` varchar(128) NOT NULL,
  `frozen` tinyint(1) NOT NULL DEFAULT '0',
  `frozen_at` datetime(3) DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`version_id`),
  CONSTRAINT `ck_projection_frozen` CHECK (((`frozen` = false) or (`frozen_at` is not null)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `knowledge_projection` WRITE;
/*!40000 ALTER TABLE `knowledge_projection` DISABLE KEYS */;
/*!40000 ALTER TABLE `knowledge_projection` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learning_evidence` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `recording_event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `writing_revision_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_id` (`event_id`),
  UNIQUE KEY `attempt_id` (`attempt_id`),
  UNIQUE KEY `recording_event_id` (`recording_event_id`),
  UNIQUE KEY `writing_revision_id` (`writing_revision_id`),
  KEY `attempt_id_2` (`attempt_id`,`event_id`),
  CONSTRAINT `ck_evidence_one_source` CHECK (((((`attempt_id` is not null) + (`recording_event_id` is not null)) + (`writing_revision_id` is not null)) = 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `learning_evidence` WRITE;
/*!40000 ALTER TABLE `learning_evidence` DISABLE KEYS */;
INSERT INTO `learning_evidence` VALUES ('65232d5e-537c-476e-af49-3016032d5a60',NULL,'0478f920-8ec0-43fc-bf09-0239758754d2',NULL,'c531303d-343f-4b83-ad23-e4051e3069d0'),('f358ca13-d7f0-4e84-8516-61bd6ddc6eae','5fc7c466-6dd4-4605-9159-f71d3d67b9a1','08a79c96-320d-49bf-9f2a-e6d6c14852e9',NULL,NULL);
/*!40000 ALTER TABLE `learning_evidence` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `legacy_knowledge_link` (
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `occurrence_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `concept_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `mapping_basis` varchar(48) NOT NULL,
  `reviewer` varchar(128) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`knowledge_point_id`),
  UNIQUE KEY `uq_legacy_context` (`knowledge_point_id`,`version_id`,`sentence_id`),
  UNIQUE KEY `uq_legacy_occurrence` (`occurrence_id`),
  KEY `concept_id` (`concept_id`),
  CONSTRAINT `ck_legacy_basis` CHECK ((`mapping_basis` in (_utf8mb4'manual_review',_utf8mb4'synthetic_fixture_reviewed')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `legacy_knowledge_link` WRITE;
/*!40000 ALTER TABLE `legacy_knowledge_link` DISABLE KEYS */;
/*!40000 ALTER TABLE `legacy_knowledge_link` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lesson` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `slug` varchar(128) NOT NULL,
  `kind` varchar(24) NOT NULL,
  `availability` varchar(24) NOT NULL,
  `book_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `current_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `sequence_no` int DEFAULT NULL,
  `display_number` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`),
  UNIQUE KEY `uq_lesson_book_sequence` (`book_id`,`sequence_no`),
  KEY `fk_current_version` (`current_version_id`,`id`),
  CONSTRAINT `ck_lesson_kind` CHECK ((`kind` in (_utf8mb4'original_demo',_utf8mb4'original',_utf8mb4'licensed'))),
  CONSTRAINT `ck_lesson_sequence` CHECK (((`sequence_no` is null) or (`sequence_no` > 0))),
  CONSTRAINT `lesson_chk_2` CHECK ((`availability` in (_utf8mb4'draft',_utf8mb4'available',_utf8mb4'withdrawn')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `lesson` WRITE;
/*!40000 ALTER TABLE `lesson` DISABLE KEYS */;
INSERT INTO `lesson` VALUES ('demo-01','the-neighborhood-garden','original_demo','available',NULL,'demo-01-v2',NULL,NULL);
/*!40000 ALTER TABLE `lesson` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lesson_audio` (
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `asset_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`version_id`),
  UNIQUE KEY `uq_lesson_main_audio` (`asset_id`,`version_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `lesson_audio` WRITE;
/*!40000 ALTER TABLE `lesson_audio` DISABLE KEYS */;
/*!40000 ALTER TABLE `lesson_audio` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lesson_version` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_no` int NOT NULL,
  `license_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `content_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `manifest_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `payload_json` json NOT NULL,
  `release_ready` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `publication_state` varchar(16) NOT NULL DEFAULT 'draft',
  `content_readiness` varchar(24) NOT NULL DEFAULT 'basic_content',
  `schema_version` varchar(64) NOT NULL DEFAULT 'northstar.local.basic.v1',
  `published_at` datetime(3) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_version` (`lesson_id`,`version_no`),
  UNIQUE KEY `uq_version_lesson` (`id`,`lesson_id`),
  KEY `license_id` (`license_id`),
  CONSTRAINT `ck_content_readiness` CHECK ((`content_readiness` in (_utf8mb4'legacy_unassessed',_utf8mb4'basic_content',_utf8mb4'teaching_complete'))),
  CONSTRAINT `ck_publication_state` CHECK ((`publication_state` in (_utf8mb4'draft',_utf8mb4'validated',_utf8mb4'published',_utf8mb4'withdrawn'))),
  CONSTRAINT `lesson_version_chk_1` CHECK ((`version_no` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `lesson_version` WRITE;
/*!40000 ALTER TABLE `lesson_version` DISABLE KEYS */;
INSERT INTO `lesson_version` VALUES ('demo-01-v1','demo-01',1,'demo-text-v1','8b9f28f5efbce6276b234fa7c794fd1e1b186fece0fe00961bb91525ab6abbd8','9058690eb42559ee5f11c42fa1666fa71651ed992cc6bba86be42e016093385d','{\"id\": \"demo-01\", \"kind\": \"original_demo\", \"slug\": \"the-neighborhood-garden\", \"title\": \"The Neighborhood Garden\", \"bookId\": null, \"version\": 1, \"exercises\": [{\"id\": \"demo-01-v1-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v1-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v1-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v1-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v1-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v1-s01\"]}, {\"id\": \"demo-01-v1-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v1-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v1-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v1-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v1-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v1-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v1-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v1-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v1-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-reading-01\", \"kind\": \"reading_choice\", \"prompt\": \"Where should Mia put the small plants?\", \"options\": [{\"id\": \"demo-01-v1-reading-01-a\", \"text\": \"Next to the blue bench.\"}, {\"id\": \"demo-01-v1-reading-01-b\", \"text\": \"Inside the classroom.\"}, {\"id\": \"demo-01-v1-reading-01-c\", \"text\": \"Under a red table.\"}], \"answerKey\": \"demo-01-v1-reading-01-a\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-writing-01\", \"kind\": \"writing_prompt\", \"prompt\": \"写 2–3 句关于你在花园里帮忙的英文。\", \"sentenceIds\": [\"demo-01-v1-s05\", \"demo-01-v1-s06\", \"demo-01-v1-s09\"], \"targetExpressions\": [\"please\", \"beside\", \"I can\"]}, {\"id\": \"demo-01-v1-dictation-s01\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Good morning. Is this the community garden?\", \"sentenceIds\": [\"demo-01-v1-s01\"]}, {\"id\": \"demo-01-v1-dictation-s02\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Yes, it is. Are you here to help?\", \"sentenceIds\": [\"demo-01-v1-s02\"]}, {\"id\": \"demo-01-v1-dictation-s03\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"I am. My name is Mia.\", \"sentenceIds\": [\"demo-01-v1-s03\"]}, {\"id\": \"demo-01-v1-dictation-s04\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Nice to meet you, Mia. I am Leo.\", \"sentenceIds\": [\"demo-01-v1-s04\"]}, {\"id\": \"demo-01-v1-dictation-s05\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Where should I put these small plants?\", \"sentenceIds\": [\"demo-01-v1-s05\"]}, {\"id\": \"demo-01-v1-dictation-s06\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Please put them beside the blue bench.\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-dictation-s07\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Do they need water now?\", \"sentenceIds\": [\"demo-01-v1-s07\"]}, {\"id\": \"demo-01-v1-dictation-s08\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Just a little. The soil is still wet.\", \"sentenceIds\": [\"demo-01-v1-s08\"]}, {\"id\": \"demo-01-v1-dictation-s09\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"I can bring a watering can.\", \"sentenceIds\": [\"demo-01-v1-s09\"]}, {\"id\": \"demo-01-v1-dictation-s10\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"That would be great. Thank you!\", \"sentenceIds\": [\"demo-01-v1-s10\"]}], \"licenseId\": \"demo-text-v1\", \"sentences\": [{\"id\": \"demo-01-v1-s01\", \"text\": \"Good morning. Is this the community garden?\", \"endMs\": 3579, \"focus\": \"Is this ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 1, \"stableKey\": \"s01\", \"explanation\": \"Good morning 是日常早间问候。Is this ...? 用来确认某个地点或事物。\", \"translation\": \"早上好。这里是社区花园吗？\", \"audioAssetId\": \"demo-01-v1-a01\"}, {\"id\": \"demo-01-v1-s02\", \"text\": \"Yes, it is. Are you here to help?\", \"endMs\": 3631, \"focus\": \"Are you here to ...?\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 2, \"stableKey\": \"s02\", \"explanation\": \"Yes, it is 是对 Is this ...? 的肯定回答。Are you here to ...? 用来询问来意。\", \"translation\": \"是的。你是来帮忙的吗？\", \"audioAssetId\": \"demo-01-v1-a02\"}, {\"id\": \"demo-01-v1-s03\", \"text\": \"I am. My name is Mia.\", \"endMs\": 2717, \"focus\": \"My name is ...\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 3, \"stableKey\": \"s03\", \"explanation\": \"I am 可简短回答 Are you ...? My name is ... 用于自我介绍。\", \"translation\": \"是的。我叫米娅。\", \"audioAssetId\": \"demo-01-v1-a03\"}, {\"id\": \"demo-01-v1-s04\", \"text\": \"Nice to meet you, Mia. I am Leo.\", \"endMs\": 3553, \"focus\": \"Nice to meet you\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 4, \"stableKey\": \"s04\", \"explanation\": \"Nice to meet you 是第一次见面时常用的礼貌表达。\", \"translation\": \"很高兴认识你，米娅。我是利奥。\", \"audioAssetId\": \"demo-01-v1-a04\"}, {\"id\": \"demo-01-v1-s05\", \"text\": \"Where should I put these small plants?\", \"endMs\": 2900, \"focus\": \"Where should I ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 5, \"stableKey\": \"s05\", \"explanation\": \"Where should I ...? 用于询问应该在哪里做某事。should 后接动词原形。\", \"translation\": \"我应该把这些小植物放在哪里？\", \"audioAssetId\": \"demo-01-v1-a05\"}, {\"id\": \"demo-01-v1-s06\", \"text\": \"Please put them beside the blue bench.\", \"endMs\": 3135, \"focus\": \"Please + verb / beside\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 6, \"stableKey\": \"s06\", \"explanation\": \"Please + 动词原形构成礼貌请求。beside 表示在……旁边。\", \"translation\": \"请把它们放在蓝色长椅旁边。\", \"audioAssetId\": \"demo-01-v1-a06\"}, {\"id\": \"demo-01-v1-s07\", \"text\": \"Do they need water now?\", \"endMs\": 2168, \"focus\": \"Do they need ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 7, \"stableKey\": \"s07\", \"explanation\": \"Do they need ...? 是一般现在时的疑问句；they 指代前面提到的植物。\", \"translation\": \"它们现在需要浇水吗？\", \"audioAssetId\": \"demo-01-v1-a07\"}, {\"id\": \"demo-01-v1-s08\", \"text\": \"Just a little. The soil is still wet.\", \"endMs\": 3500, \"focus\": \"a little / still\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 8, \"stableKey\": \"s08\", \"explanation\": \"Just a little 指只有少量。still 表示仍然；wet 表示湿的。\", \"translation\": \"只需要一点点。土壤还是湿的。\", \"audioAssetId\": \"demo-01-v1-a08\"}, {\"id\": \"demo-01-v1-s09\", \"text\": \"I can bring a watering can.\", \"endMs\": 2482, \"focus\": \"I can + verb\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 9, \"stableKey\": \"s09\", \"explanation\": \"I can + 动词原形表达能够做某事；watering can 指浇水壶。\", \"translation\": \"我可以拿一个浇水壶来。\", \"audioAssetId\": \"demo-01-v1-a09\"}, {\"id\": \"demo-01-v1-s10\", \"text\": \"That would be great. Thank you!\", \"endMs\": 2952, \"focus\": \"That would be great\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 10, \"stableKey\": \"s10\", \"explanation\": \"That would be great 是礼貌、自然地表达赞同与感谢的方式。\", \"translation\": \"那太好了。谢谢你！\", \"audioAssetId\": \"demo-01-v1-a10\"}], \"versionId\": \"demo-01-v1\", \"usageScope\": \"local_test_only\", \"vocabulary\": [{\"id\": \"demo-01-v1-kp-community-garden\", \"term\": \"community garden\", \"example\": \"Is this the community garden?\", \"meaning\": \"社区花园\", \"sentenceIds\": [\"demo-01-v1-s01\"]}, {\"id\": \"demo-01-v1-kp-beside\", \"term\": \"beside\", \"example\": \"Please put them beside the blue bench.\", \"meaning\": \"在……旁边\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-kp-bench\", \"term\": \"bench\", \"example\": \"the blue bench\", \"meaning\": \"长椅\", \"sentenceIds\": [\"demo-01-v1-s06\"]}, {\"id\": \"demo-01-v1-kp-soil\", \"term\": \"soil\", \"example\": \"The soil is still wet.\", \"meaning\": \"土壤\", \"sentenceIds\": [\"demo-01-v1-s08\"]}, {\"id\": \"demo-01-v1-kp-watering-can\", \"term\": \"watering can\", \"example\": \"I can bring a watering can.\", \"meaning\": \"浇水壶\", \"sentenceIds\": [\"demo-01-v1-s09\"]}], \"availability\": \"available\", \"releaseReady\": false, \"explanationLabel\": \"本地预置讲解\"}',0,'2026-11-15 12:35:03.663','published','legacy_unassessed','northstar.legacy.demo.v1',NULL),('demo-01-v2','demo-01',2,'demo-text-v1','2b628a96067bc974bd5e5df96be6f8fab9bfd623306c4a1f4424e8061374a1c0','33f7a8ed163a1a458113fc5cb5e1e3acb952d85fdd9c96ec5a3909fcc6b6a392','{\"id\": \"demo-01\", \"kind\": \"original_demo\", \"slug\": \"the-neighborhood-garden\", \"title\": \"The Neighborhood Garden\", \"bookId\": null, \"version\": 2, \"exercises\": [{\"id\": \"demo-01-v2-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v2-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v2-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v2-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v2-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v2-s01\"]}, {\"id\": \"demo-01-v2-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v2-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v2-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v2-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v2-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v2-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v2-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v2-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v2-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-reading-01\", \"kind\": \"reading_choice\", \"prompt\": \"Where should Mia put the small plants?\", \"options\": [{\"id\": \"demo-01-v2-reading-01-a\", \"text\": \"Next to the blue bench.\"}, {\"id\": \"demo-01-v2-reading-01-b\", \"text\": \"Inside the classroom.\"}, {\"id\": \"demo-01-v2-reading-01-c\", \"text\": \"Under a red table.\"}], \"answerKey\": \"demo-01-v2-reading-01-a\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-writing-01\", \"kind\": \"writing_prompt\", \"prompt\": \"写 2–3 句关于你在花园里帮忙的英文。\", \"sentenceIds\": [\"demo-01-v2-s05\", \"demo-01-v2-s06\", \"demo-01-v2-s09\"], \"targetExpressions\": [\"please\", \"beside\", \"I can\"]}, {\"id\": \"demo-01-v2-dictation-s01\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Good morning. Is this the community garden?\", \"sentenceIds\": [\"demo-01-v2-s01\"]}, {\"id\": \"demo-01-v2-dictation-s02\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Yes, it is. Are you here to help?\", \"sentenceIds\": [\"demo-01-v2-s02\"]}, {\"id\": \"demo-01-v2-dictation-s03\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"I am. My name is Mia.\", \"sentenceIds\": [\"demo-01-v2-s03\"]}, {\"id\": \"demo-01-v2-dictation-s04\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Nice to meet you, Mia. I am Leo.\", \"sentenceIds\": [\"demo-01-v2-s04\"]}, {\"id\": \"demo-01-v2-dictation-s05\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Where should I put these small plants?\", \"sentenceIds\": [\"demo-01-v2-s05\"]}, {\"id\": \"demo-01-v2-dictation-s06\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Please put them beside the blue bench.\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-dictation-s07\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Do they need water now?\", \"sentenceIds\": [\"demo-01-v2-s07\"]}, {\"id\": \"demo-01-v2-dictation-s08\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"Just a little. The soil is still wet.\", \"sentenceIds\": [\"demo-01-v2-s08\"]}, {\"id\": \"demo-01-v2-dictation-s09\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"I can bring a watering can.\", \"sentenceIds\": [\"demo-01-v2-s09\"]}, {\"id\": \"demo-01-v2-dictation-s10\", \"kind\": \"dictation\", \"prompt\": \"听音写句子\", \"answerKey\": \"That would be great. Thank you!\", \"sentenceIds\": [\"demo-01-v2-s10\"]}], \"licenseId\": \"demo-text-v1\", \"sentences\": [{\"id\": \"demo-01-v2-s01\", \"text\": \"Good morning. Is this the community garden?\", \"endMs\": 3408, \"focus\": \"Is this ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 1, \"stableKey\": \"s01\", \"explanation\": \"Good morning 是日常早间问候。Is this ...? 用来确认某个地点或事物。\", \"translation\": \"早上好。这里是社区花园吗？\", \"audioAssetId\": \"demo-01-v2-a01\"}, {\"id\": \"demo-01-v2-s02\", \"text\": \"Yes, it is. Are you here to help?\", \"endMs\": 3936, \"focus\": \"Are you here to ...?\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 2, \"stableKey\": \"s02\", \"explanation\": \"Yes, it is 是对 Is this ...? 的肯定回答。Are you here to ...? 用来询问来意。\", \"translation\": \"是的。你是来帮忙的吗？\", \"audioAssetId\": \"demo-01-v2-a02\"}, {\"id\": \"demo-01-v2-s03\", \"text\": \"I am. My name is Mia.\", \"endMs\": 2616, \"focus\": \"My name is ...\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 3, \"stableKey\": \"s03\", \"explanation\": \"I am 可简短回答 Are you ...? My name is ... 用于自我介绍。\", \"translation\": \"是的。我叫米娅。\", \"audioAssetId\": \"demo-01-v2-a03\"}, {\"id\": \"demo-01-v2-s04\", \"text\": \"Nice to meet you, Mia. I am Leo.\", \"endMs\": 4200, \"focus\": \"Nice to meet you\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 4, \"stableKey\": \"s04\", \"explanation\": \"Nice to meet you 是第一次见面时常用的礼貌表达。\", \"translation\": \"很高兴认识你，米娅。我是利奥。\", \"audioAssetId\": \"demo-01-v2-a04\"}, {\"id\": \"demo-01-v2-s05\", \"text\": \"Where should I put these small plants?\", \"endMs\": 2544, \"focus\": \"Where should I ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 5, \"stableKey\": \"s05\", \"explanation\": \"Where should I ...? 用于询问应该在哪里做某事。should 后接动词原形。\", \"translation\": \"我应该把这些小植物放在哪里？\", \"audioAssetId\": \"demo-01-v2-a05\"}, {\"id\": \"demo-01-v2-s06\", \"text\": \"Please put them beside the blue bench.\", \"endMs\": 2904, \"focus\": \"Please + verb / beside\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 6, \"stableKey\": \"s06\", \"explanation\": \"Please + 动词原形构成礼貌请求。beside 表示在……旁边。\", \"translation\": \"请把它们放在蓝色长椅旁边。\", \"audioAssetId\": \"demo-01-v2-a06\"}, {\"id\": \"demo-01-v2-s07\", \"text\": \"Do they need water now?\", \"endMs\": 1896, \"focus\": \"Do they need ...?\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 7, \"stableKey\": \"s07\", \"explanation\": \"Do they need ...? 是一般现在时的疑问句；they 指代前面提到的植物。\", \"translation\": \"它们现在需要浇水吗？\", \"audioAssetId\": \"demo-01-v2-a07\"}, {\"id\": \"demo-01-v2-s08\", \"text\": \"Just a little. The soil is still wet.\", \"endMs\": 3936, \"focus\": \"a little / still\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 8, \"stableKey\": \"s08\", \"explanation\": \"Just a little 指只有少量。still 表示仍然；wet 表示湿的。\", \"translation\": \"只需要一点点。土壤还是湿的。\", \"audioAssetId\": \"demo-01-v2-a08\"}, {\"id\": \"demo-01-v2-s09\", \"text\": \"I can bring a watering can.\", \"endMs\": 2232, \"focus\": \"I can + verb\", \"speaker\": \"Mia\", \"startMs\": 0, \"sequence\": 9, \"stableKey\": \"s09\", \"explanation\": \"I can + 动词原形表达能够做某事；watering can 指浇水壶。\", \"translation\": \"我可以拿一个浇水壶来。\", \"audioAssetId\": \"demo-01-v2-a09\"}, {\"id\": \"demo-01-v2-s10\", \"text\": \"That would be great. Thank you!\", \"endMs\": 3432, \"focus\": \"That would be great\", \"speaker\": \"Leo\", \"startMs\": 0, \"sequence\": 10, \"stableKey\": \"s10\", \"explanation\": \"That would be great 是礼貌、自然地表达赞同与感谢的方式。\", \"translation\": \"那太好了。谢谢你！\", \"audioAssetId\": \"demo-01-v2-a10\"}], \"versionId\": \"demo-01-v2\", \"audioLabel\": \"Microsoft Edge 在线合成 · 英式英语 · Mia: Sonia / Leo: Ryan\", \"usageScope\": \"local_test_only\", \"vocabulary\": [{\"id\": \"demo-01-v2-kp-community-garden\", \"term\": \"community garden\", \"example\": \"Is this the community garden?\", \"meaning\": \"社区花园\", \"sentenceIds\": [\"demo-01-v2-s01\"]}, {\"id\": \"demo-01-v2-kp-beside\", \"term\": \"beside\", \"example\": \"Please put them beside the blue bench.\", \"meaning\": \"在……旁边\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-kp-bench\", \"term\": \"bench\", \"example\": \"the blue bench\", \"meaning\": \"长椅\", \"sentenceIds\": [\"demo-01-v2-s06\"]}, {\"id\": \"demo-01-v2-kp-soil\", \"term\": \"soil\", \"example\": \"The soil is still wet.\", \"meaning\": \"土壤\", \"sentenceIds\": [\"demo-01-v2-s08\"]}, {\"id\": \"demo-01-v2-kp-watering-can\", \"term\": \"watering can\", \"example\": \"I can bring a watering can.\", \"meaning\": \"浇水壶\", \"sentenceIds\": [\"demo-01-v2-s09\"]}], \"availability\": \"available\", \"releaseReady\": false, \"explanationLabel\": \"本地预置讲解\"}',0,'2026-11-15 12:35:03.796','published','legacy_unassessed','northstar.legacy.demo.v1',NULL);
/*!40000 ALTER TABLE `lesson_version` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paragraph` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `stable_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sequence_no` int NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `identity_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_paragraph_version` (`id`,`version_id`),
  UNIQUE KEY `uq_paragraph_key` (`version_id`,`stable_key`),
  UNIQUE KEY `uq_paragraph_sequence` (`version_id`,`sequence_no`),
  UNIQUE KEY `uq_paragraph_identity` (`version_id`,`identity_id`),
  KEY `fk_paragraph_lesson` (`version_id`,`lesson_id`),
  KEY `fk_paragraph_identity` (`identity_id`,`lesson_id`),
  CONSTRAINT `ck_paragraph_sequence` CHECK ((`sequence_no` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `paragraph` WRITE;
/*!40000 ALTER TABLE `paragraph` DISABLE KEYS */;
INSERT INTO `paragraph` VALUES ('a214bafb-e722-4f77-b5ed-62311f41b116','demo-01-v2','original-dialogue',1,'demo-01','e9a29d88-3176-4fba-bc1a-be0335fe4642'),('af61b21b-371a-4550-85a2-8301db66a325','demo-01-v1','original-dialogue',1,'demo-01','ff62f8dc-3ded-49ce-9777-9c28e3701181');
/*!40000 ALTER TABLE `paragraph` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `paragraph_identity` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `registry_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_paragraph_identity_registry` (`lesson_id`,`registry_key`),
  UNIQUE KEY `uq_paragraph_identity_lesson` (`id`,`lesson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `paragraph_identity` WRITE;
/*!40000 ALTER TABLE `paragraph_identity` DISABLE KEYS */;
INSERT INTO `paragraph_identity` VALUES ('ff62f8dc-3ded-49ce-9777-9c28e3701181','demo-01','64b9c18f-4fee-4b23-9296-e9c4b44cd8ab'),('e9a29d88-3176-4fba-bc1a-be0335fe4642','demo-01','e081ea58-dc2d-46a6-8c8b-326427c6dfef');
/*!40000 ALTER TABLE `paragraph_identity` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_recording` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `mime_type` varchar(64) NOT NULL,
  `duration_ms` int NOT NULL,
  `byte_size` int NOT NULL,
  `sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `status` varchar(16) NOT NULL,
  `client_created_at` varchar(40) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_id` (`event_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `personal_recording_chk_1` CHECK ((`duration_ms` between 250 and 120000)),
  CONSTRAINT `personal_recording_chk_2` CHECK ((`byte_size` between 32 and 8388608)),
  CONSTRAINT `personal_recording_chk_3` CHECK ((`status` in (_utf8mb4'pending',_utf8mb4'ready',_utf8mb4'missing',_utf8mb4'deleted')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `personal_recording` WRITE;
/*!40000 ALTER TABLE `personal_recording` DISABLE KEYS */;
INSERT INTO `personal_recording` VALUES ('e357f96b-5d6c-4bb5-acc1-7c5755561eb2','demo-01','demo-01-v2','demo-01-v2-s06','6763b8b4-1a30-471a-9f56-c13e0c432f47','audio/webm',1000,13820,'629c780a219ee8f034a6c514f7c89cd100f2efe5707b325d27c68ca8315ddd05','ready','2026-11-15T00:00:00Z','2026-11-15 12:35:06.319');
/*!40000 ALTER TABLE `personal_recording` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `practice_progress` (
  `target_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `kind` varchar(16) NOT NULL,
  `current_state` varchar(24) NOT NULL,
  PRIMARY KEY (`target_key`,`kind`),
  CONSTRAINT `practice_progress_chk_1` CHECK ((`kind` in (_utf8mb4'speaking',_utf8mb4'writing'))),
  CONSTRAINT `practice_progress_chk_2` CHECK ((`current_state` in (_utf8mb4'not_started',_utf8mb4'in_progress',_utf8mb4'practiced',_utf8mb4'skipped',_utf8mb4'paused')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `practice_progress` WRITE;
/*!40000 ALTER TABLE `practice_progress` DISABLE KEYS */;
INSERT INTO `practice_progress` VALUES ('demo-01-v2-s06','speaking','in_progress'),('demo-01-v2-writing-01','writing','practiced');
/*!40000 ALTER TABLE `practice_progress` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `project_identity` (
  `project_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`project_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `project_identity` WRITE;
/*!40000 ALTER TABLE `project_identity` DISABLE KEYS */;
INSERT INTO `project_identity` VALUES ('northstar-english-local-v1','2026-11-15 12:34:58.404');
/*!40000 ALTER TABLE `project_identity` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `publication_audit` (
  `operation_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `request_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `action` varchar(16) NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `target_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `expected_current_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `actual_current_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `content_sha256` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `result_code` varchar(64) NOT NULL,
  `response_json` json NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`operation_id`),
  CONSTRAINT `publication_audit_chk_1` CHECK ((`action` in (_utf8mb4'publish',_utf8mb4'withdraw')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `publication_audit` WRITE;
/*!40000 ALTER TABLE `publication_audit` DISABLE KEYS */;
/*!40000 ALTER TABLE `publication_audit` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_answer` (
  `run_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `option_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`run_id`,`exercise_id`),
  UNIQUE KEY `attempt_id` (`attempt_id`),
  UNIQUE KEY `uq_answer_attempt` (`run_id`,`exercise_id`,`attempt_id`,`version_id`,`sentence_id`,`option_id`),
  KEY `run_id` (`run_id`,`version_id`),
  KEY `exercise_id` (`exercise_id`,`version_id`,`sentence_id`),
  KEY `attempt_id_2` (`attempt_id`,`version_id`,`sentence_id`),
  KEY `attempt_id_3` (`attempt_id`,`exercise_id`,`version_id`,`sentence_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `quiz_answer` WRITE;
/*!40000 ALTER TABLE `quiz_answer` DISABLE KEYS */;
/*!40000 ALTER TABLE `quiz_answer` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_progress` (
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `current_state` varchar(24) NOT NULL,
  PRIMARY KEY (`version_id`),
  CONSTRAINT `quiz_progress_chk_1` CHECK ((`current_state` in (_utf8mb4'not_started',_utf8mb4'in_progress',_utf8mb4'practiced',_utf8mb4'skipped',_utf8mb4'paused')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `quiz_progress` WRITE;
/*!40000 ALTER TABLE `quiz_progress` DISABLE KEYS */;
/*!40000 ALTER TABLE `quiz_progress` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_question` (
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `payload_json` json NOT NULL,
  PRIMARY KEY (`exercise_id`),
  UNIQUE KEY `uq_question_context` (`exercise_id`,`version_id`,`sentence_id`,`knowledge_point_id`),
  KEY `knowledge_point_id` (`knowledge_point_id`,`version_id`,`sentence_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `quiz_question` WRITE;
/*!40000 ALTER TABLE `quiz_question` DISABLE KEYS */;
INSERT INTO `quiz_question` VALUES ('demo-01-v1-quiz-01','demo-01-v1','demo-01-v1-s01','demo-01-v1-kp-community-garden','{\"id\": \"demo-01-v1-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v1-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v1-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v1-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v1-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v1-s01\"]}'),('demo-01-v1-quiz-02','demo-01-v1','demo-01-v1-s06','demo-01-v1-kp-beside','{\"id\": \"demo-01-v1-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v1-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v1-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v1-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v1-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}'),('demo-01-v1-quiz-03','demo-01-v1','demo-01-v1-s06','demo-01-v1-kp-please','{\"id\": \"demo-01-v1-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v1-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v1-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v1-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v1-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v1-s06\"]}'),('demo-01-v2-quiz-01','demo-01-v2','demo-01-v2-s01','demo-01-v2-kp-community-garden','{\"id\": \"demo-01-v2-quiz-01\", \"kind\": \"quiz_choice\", \"prompt\": \"Mia is at a ...\", \"options\": [{\"id\": \"demo-01-v2-quiz-01-a\", \"text\": \"community garden\"}, {\"id\": \"demo-01-v2-quiz-01-b\", \"text\": \"railway station\"}, {\"id\": \"demo-01-v2-quiz-01-c\", \"text\": \"post office\"}], \"answerKey\": \"demo-01-v2-quiz-01-a\", \"explanation\": \"对话第一句给出了地点。\", \"sentenceIds\": [\"demo-01-v2-s01\"]}'),('demo-01-v2-quiz-02','demo-01-v2','demo-01-v2-s06','demo-01-v2-kp-beside','{\"id\": \"demo-01-v2-quiz-02\", \"kind\": \"quiz_choice\", \"prompt\": \"Where should the plants go?\", \"options\": [{\"id\": \"demo-01-v2-quiz-02-a\", \"text\": \"Beside the blue bench\"}, {\"id\": \"demo-01-v2-quiz-02-b\", \"text\": \"On the roof\"}, {\"id\": \"demo-01-v2-quiz-02-c\", \"text\": \"In the car\"}], \"answerKey\": \"demo-01-v2-quiz-02-a\", \"explanation\": \"第六句出现 beside the blue bench。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}'),('demo-01-v2-quiz-03','demo-01-v2','demo-01-v2-s06','demo-01-v2-kp-please','{\"id\": \"demo-01-v2-quiz-03\", \"kind\": \"quiz_choice\", \"prompt\": \"Which is a polite request?\", \"options\": [{\"id\": \"demo-01-v2-quiz-03-a\", \"text\": \"Please put them here.\"}, {\"id\": \"demo-01-v2-quiz-03-b\", \"text\": \"Put is them.\"}, {\"id\": \"demo-01-v2-quiz-03-c\", \"text\": \"Them please here.\"}], \"answerKey\": \"demo-01-v2-quiz-03-a\", \"explanation\": \"Please + 动词原形构成礼貌请求。\", \"sentenceIds\": [\"demo-01-v2-s06\"]}');
/*!40000 ALTER TABLE `quiz_question` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_run` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `correct_count` int NOT NULL,
  `submitted_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `total_count` int NOT NULL,
  `submitted_count` int NOT NULL,
  `set_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `set_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exposure_status` varchar(16) NOT NULL,
  `measurement_policy_version` varchar(32) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_id` (`event_id`),
  UNIQUE KEY `uq_quiz_context` (`id`,`version_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `set_id` (`set_id`,`version_id`),
  CONSTRAINT `ck_quiz_counts` CHECK (((`total_count` between 1 and 100) and (`submitted_count` = `total_count`) and (`correct_count` between 0 and `submitted_count`))),
  CONSTRAINT `ck_quiz_exposure` CHECK ((`exposure_status` = _utf8mb4'unknown'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `quiz_run` WRITE;
/*!40000 ALTER TABLE `quiz_run` DISABLE KEYS */;
/*!40000 ALTER TABLE `quiz_run` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `quiz_run_item` (
  `run_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `set_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `set_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `ordinal` int NOT NULL,
  `question_json` json NOT NULL,
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `option_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`run_id`,`exercise_id`),
  UNIQUE KEY `attempt_id` (`attempt_id`),
  UNIQUE KEY `uq_run_ordinal` (`run_id`,`ordinal`),
  KEY `run_id` (`run_id`,`version_id`),
  KEY `set_id` (`set_id`,`exercise_id`,`version_id`,`sentence_id`),
  KEY `run_id_2` (`run_id`,`exercise_id`,`attempt_id`,`version_id`,`sentence_id`,`option_id`),
  KEY `attempt_id_2` (`attempt_id`,`exercise_id`,`version_id`,`sentence_id`),
  CONSTRAINT `quiz_run_item_chk_1` CHECK ((`ordinal` between 1 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `quiz_run_item` WRITE;
/*!40000 ALTER TABLE `quiz_run_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `quiz_run_item` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reading_answer` (
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `option_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`attempt_id`),
  KEY `attempt_id` (`attempt_id`,`version_id`,`sentence_id`),
  KEY `exercise_id` (`exercise_id`,`version_id`,`sentence_id`),
  KEY `option_id` (`option_id`,`exercise_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reading_answer` WRITE;
/*!40000 ALTER TABLE `reading_answer` DISABLE KEYS */;
/*!40000 ALTER TABLE `reading_answer` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reading_option` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_reading_option` (`id`,`exercise_id`),
  KEY `exercise_id` (`exercise_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reading_option` WRITE;
/*!40000 ALTER TABLE `reading_option` DISABLE KEYS */;
INSERT INTO `reading_option` VALUES ('demo-01-v1-reading-01-a','demo-01-v1-reading-01'),('demo-01-v1-reading-01-b','demo-01-v1-reading-01'),('demo-01-v1-reading-01-c','demo-01-v1-reading-01'),('demo-01-v2-reading-01-a','demo-01-v2-reading-01'),('demo-01-v2-reading-01-b','demo-01-v2-reading-01'),('demo-01-v2-reading-01-c','demo-01-v2-reading-01');
/*!40000 ALTER TABLE `reading_option` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reading_progress` (
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `current_state` varchar(24) NOT NULL,
  PRIMARY KEY (`exercise_id`),
  CONSTRAINT `reading_progress_chk_1` CHECK ((`current_state` in (_utf8mb4'not_started',_utf8mb4'in_progress',_utf8mb4'practiced',_utf8mb4'skipped',_utf8mb4'paused')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reading_progress` WRITE;
/*!40000 ALTER TABLE `reading_progress` DISABLE KEYS */;
/*!40000 ALTER TABLE `reading_progress` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reading_question` (
  `exercise_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `payload_json` json NOT NULL,
  PRIMARY KEY (`exercise_id`),
  UNIQUE KEY `uq_reading_context` (`exercise_id`,`version_id`,`sentence_id`),
  KEY `knowledge_point_id` (`knowledge_point_id`,`version_id`,`sentence_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `reading_question` WRITE;
/*!40000 ALTER TABLE `reading_question` DISABLE KEYS */;
INSERT INTO `reading_question` VALUES ('demo-01-v1-reading-01','demo-01-v1','demo-01-v1-s06','demo-01-v1-kp-beside','{\"id\": \"demo-01-v1-reading-01\", \"kind\": \"reading_choice\", \"prompt\": \"Where should Mia put the small plants?\", \"options\": [{\"id\": \"demo-01-v1-reading-01-a\", \"text\": \"Next to the blue bench.\"}, {\"id\": \"demo-01-v1-reading-01-b\", \"text\": \"Inside the classroom.\"}, {\"id\": \"demo-01-v1-reading-01-c\", \"text\": \"Under a red table.\"}], \"answerKey\": \"demo-01-v1-reading-01-a\", \"sentenceIds\": [\"demo-01-v1-s06\"]}'),('demo-01-v2-reading-01','demo-01-v2','demo-01-v2-s06','demo-01-v2-kp-beside','{\"id\": \"demo-01-v2-reading-01\", \"kind\": \"reading_choice\", \"prompt\": \"Where should Mia put the small plants?\", \"options\": [{\"id\": \"demo-01-v2-reading-01-a\", \"text\": \"Next to the blue bench.\"}, {\"id\": \"demo-01-v2-reading-01-b\", \"text\": \"Inside the classroom.\"}, {\"id\": \"demo-01-v2-reading-01-c\", \"text\": \"Under a red table.\"}], \"answerKey\": \"demo-01-v2-reading-01-a\", \"sentenceIds\": [\"demo-01-v2-s06\"]}');
/*!40000 ALTER TABLE `reading_question` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recording_observation` (
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `recording_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `self_rating` varchar(24) NOT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`event_id`),
  KEY `recording_id` (`recording_id`),
  CONSTRAINT `recording_observation_chk_1` CHECK ((`self_rating` in (_utf8mb4'replay_only',_utf8mb4'try_again',_utf8mb4'satisfied')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `recording_observation` WRITE;
/*!40000 ALTER TABLE `recording_observation` DISABLE KEYS */;
/*!40000 ALTER TABLE `recording_observation` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review_item` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `status` varchar(24) NOT NULL DEFAULT 'pending',
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `owner_key` varchar(16) NOT NULL DEFAULT 'local',
  `target_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `card_kind` varchar(24) NOT NULL DEFAULT 'dictation',
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `due_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `scheduler_version` varchar(24) NOT NULL DEFAULT 'simple_v1',
  `reps` int NOT NULL DEFAULT '0',
  `row_version` bigint NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_review_target` (`id`,`version_id`,`sentence_id`),
  UNIQUE KEY `uq_review_card` (`owner_key`,`version_id`,`target_key`,`card_kind`),
  KEY `sentence_id_2` (`sentence_id`,`version_id`),
  KEY `knowledge_point_id` (`knowledge_point_id`,`version_id`,`sentence_id`),
  KEY `ix_review_due` (`status`,`due_at`,`id`),
  CONSTRAINT `review_item_chk_1` CHECK ((`status` = _utf8mb4'pending')),
  CONSTRAINT `review_item_chk_2` CHECK ((`reps` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `review_item` WRITE;
/*!40000 ALTER TABLE `review_item` DISABLE KEYS */;
INSERT INTO `review_item` VALUES ('demo-01-v2-s06-review','demo-01-v2-s06','demo-01-v2','pending','2026-11-15 12:35:06.250','local','demo-01-v2-s06','dictation',NULL,'2026-11-15 12:35:06.250','simple_v1',0,1);
/*!40000 ALTER TABLE `review_item` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review_result` (
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `item_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `rating` varchar(16) NOT NULL,
  `origin` varchar(24) NOT NULL DEFAULT 'self_rating',
  `scheduler_version` varchar(24) NOT NULL DEFAULT 'simple_v1',
  `previous_due_at` datetime(3) NOT NULL,
  `next_due_at` datetime(3) NOT NULL,
  `previous_row_version` bigint NOT NULL,
  `client_occurred_at` varchar(40) NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`event_id`),
  UNIQUE KEY `uq_review_result_version` (`item_id`,`previous_row_version`),
  CONSTRAINT `review_result_chk_1` CHECK ((`rating` in (_utf8mb4'again',_utf8mb4'good'))),
  CONSTRAINT `review_result_chk_2` CHECK ((`origin` = _utf8mb4'self_rating'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `review_result` WRITE;
/*!40000 ALTER TABLE `review_result` DISABLE KEYS */;
/*!40000 ALTER TABLE `review_result` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `review_source` (
  `attempt_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `item_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `reason` varchar(64) NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`attempt_id`),
  KEY `attempt_id` (`attempt_id`,`version_id`,`sentence_id`),
  KEY `item_id` (`item_id`,`version_id`,`sentence_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `review_source` WRITE;
/*!40000 ALTER TABLE `review_source` DISABLE KEYS */;
INSERT INTO `review_source` VALUES ('5fc7c466-6dd4-4605-9159-f71d3d67b9a1','demo-01-v2-s06-review','dictation_token_difference','demo-01-v2-s06','demo-01-v2');
/*!40000 ALTER TABLE `review_source` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sentence` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `stable_key` varchar(64) NOT NULL,
  `sequence_no` int NOT NULL,
  `speaker` varchar(64) NOT NULL,
  `text` text NOT NULL,
  `translation` text NOT NULL,
  `explanation` text NOT NULL,
  `focus` varchar(255) NOT NULL,
  `audio_asset_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `start_ms` int NOT NULL,
  `end_ms` int NOT NULL,
  `paragraph_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `identity_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sentence_sequence` (`lesson_version_id`,`sequence_no`),
  UNIQUE KEY `uq_sentence_key` (`lesson_version_id`,`stable_key`),
  UNIQUE KEY `uq_sentence_version` (`id`,`lesson_version_id`),
  UNIQUE KEY `uq_sentence_identity` (`lesson_version_id`,`identity_id`),
  UNIQUE KEY `uq_sentence_context` (`id`,`lesson_version_id`,`lesson_id`),
  UNIQUE KEY `uq_sentence_paragraph` (`id`,`lesson_version_id`,`paragraph_id`),
  KEY `lesson_version_id` (`lesson_version_id`,`lesson_id`),
  KEY `audio_asset_id` (`audio_asset_id`,`lesson_version_id`),
  KEY `ix_sentence_paragraph_version` (`paragraph_id`,`lesson_version_id`),
  KEY `fk_sentence_identity` (`identity_id`,`lesson_id`),
  CONSTRAINT `ck_sentence_interval` CHECK ((`end_ms` > `start_ms`)),
  CONSTRAINT `ck_sentence_start` CHECK ((`start_ms` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `sentence` WRITE;
/*!40000 ALTER TABLE `sentence` DISABLE KEYS */;
INSERT INTO `sentence` VALUES ('demo-01-v1-s01','demo-01','demo-01-v1','s01',1,'Mia','Good morning. Is this the community garden?','早上好。这里是社区花园吗？','Good morning 是日常早间问候。Is this ...? 用来确认某个地点或事物。','Is this ...?','demo-01-v1-a01',0,3579,'af61b21b-371a-4550-85a2-8301db66a325','5b1b6397-726b-4bce-a8ab-9ab4465ec6b0'),('demo-01-v1-s02','demo-01','demo-01-v1','s02',2,'Leo','Yes, it is. Are you here to help?','是的。你是来帮忙的吗？','Yes, it is 是对 Is this ...? 的肯定回答。Are you here to ...? 用来询问来意。','Are you here to ...?','demo-01-v1-a02',0,3631,'af61b21b-371a-4550-85a2-8301db66a325','5ee777cf-d4d0-4e77-aeb7-94433826e8c9'),('demo-01-v1-s03','demo-01','demo-01-v1','s03',3,'Mia','I am. My name is Mia.','是的。我叫米娅。','I am 可简短回答 Are you ...? My name is ... 用于自我介绍。','My name is ...','demo-01-v1-a03',0,2717,'af61b21b-371a-4550-85a2-8301db66a325','7ba886cb-e049-414f-9380-1403ba89f1ab'),('demo-01-v1-s04','demo-01','demo-01-v1','s04',4,'Leo','Nice to meet you, Mia. I am Leo.','很高兴认识你，米娅。我是利奥。','Nice to meet you 是第一次见面时常用的礼貌表达。','Nice to meet you','demo-01-v1-a04',0,3553,'af61b21b-371a-4550-85a2-8301db66a325','882fefd4-ae2f-43ee-b87c-1f6744b4fdeb'),('demo-01-v1-s05','demo-01','demo-01-v1','s05',5,'Mia','Where should I put these small plants?','我应该把这些小植物放在哪里？','Where should I ...? 用于询问应该在哪里做某事。should 后接动词原形。','Where should I ...?','demo-01-v1-a05',0,2900,'af61b21b-371a-4550-85a2-8301db66a325','657f1d3d-cca1-4951-bb2d-747c282a857b'),('demo-01-v1-s06','demo-01','demo-01-v1','s06',6,'Leo','Please put them beside the blue bench.','请把它们放在蓝色长椅旁边。','Please + 动词原形构成礼貌请求。beside 表示在……旁边。','Please + verb / beside','demo-01-v1-a06',0,3135,'af61b21b-371a-4550-85a2-8301db66a325','084b1d14-a68e-4579-8762-8a330d1340df'),('demo-01-v1-s07','demo-01','demo-01-v1','s07',7,'Mia','Do they need water now?','它们现在需要浇水吗？','Do they need ...? 是一般现在时的疑问句；they 指代前面提到的植物。','Do they need ...?','demo-01-v1-a07',0,2168,'af61b21b-371a-4550-85a2-8301db66a325','e219f1b2-8e66-4964-aeeb-665f7a097b30'),('demo-01-v1-s08','demo-01','demo-01-v1','s08',8,'Leo','Just a little. The soil is still wet.','只需要一点点。土壤还是湿的。','Just a little 指只有少量。still 表示仍然；wet 表示湿的。','a little / still','demo-01-v1-a08',0,3500,'af61b21b-371a-4550-85a2-8301db66a325','ba159541-ebe3-4526-ba2a-d7c8d170663c'),('demo-01-v1-s09','demo-01','demo-01-v1','s09',9,'Mia','I can bring a watering can.','我可以拿一个浇水壶来。','I can + 动词原形表达能够做某事；watering can 指浇水壶。','I can + verb','demo-01-v1-a09',0,2482,'af61b21b-371a-4550-85a2-8301db66a325','aaf1178f-1ffb-4e51-bd46-93a0e1782061'),('demo-01-v1-s10','demo-01','demo-01-v1','s10',10,'Leo','That would be great. Thank you!','那太好了。谢谢你！','That would be great 是礼貌、自然地表达赞同与感谢的方式。','That would be great','demo-01-v1-a10',0,2952,'af61b21b-371a-4550-85a2-8301db66a325','bc547fd9-d32f-43e7-9604-e70c97806c78'),('demo-01-v2-s01','demo-01','demo-01-v2','s01',1,'Mia','Good morning. Is this the community garden?','早上好。这里是社区花园吗？','Good morning 是日常早间问候。Is this ...? 用来确认某个地点或事物。','Is this ...?','demo-01-v2-a01',0,3408,'a214bafb-e722-4f77-b5ed-62311f41b116','bef1dded-af7b-4fb0-8b99-d14d9a33fcbb'),('demo-01-v2-s02','demo-01','demo-01-v2','s02',2,'Leo','Yes, it is. Are you here to help?','是的。你是来帮忙的吗？','Yes, it is 是对 Is this ...? 的肯定回答。Are you here to ...? 用来询问来意。','Are you here to ...?','demo-01-v2-a02',0,3936,'a214bafb-e722-4f77-b5ed-62311f41b116','f2f76109-4cce-461c-972d-e4965a54548c'),('demo-01-v2-s03','demo-01','demo-01-v2','s03',3,'Mia','I am. My name is Mia.','是的。我叫米娅。','I am 可简短回答 Are you ...? My name is ... 用于自我介绍。','My name is ...','demo-01-v2-a03',0,2616,'a214bafb-e722-4f77-b5ed-62311f41b116','f104cec5-ee29-4581-ac14-a9d723a74849'),('demo-01-v2-s04','demo-01','demo-01-v2','s04',4,'Leo','Nice to meet you, Mia. I am Leo.','很高兴认识你，米娅。我是利奥。','Nice to meet you 是第一次见面时常用的礼貌表达。','Nice to meet you','demo-01-v2-a04',0,4200,'a214bafb-e722-4f77-b5ed-62311f41b116','29ac5723-05b3-4a24-a551-aded752aa562'),('demo-01-v2-s05','demo-01','demo-01-v2','s05',5,'Mia','Where should I put these small plants?','我应该把这些小植物放在哪里？','Where should I ...? 用于询问应该在哪里做某事。should 后接动词原形。','Where should I ...?','demo-01-v2-a05',0,2544,'a214bafb-e722-4f77-b5ed-62311f41b116','1306f7ba-9871-45a8-bf98-9b7df0e2358a'),('demo-01-v2-s06','demo-01','demo-01-v2','s06',6,'Leo','Please put them beside the blue bench.','请把它们放在蓝色长椅旁边。','Please + 动词原形构成礼貌请求。beside 表示在……旁边。','Please + verb / beside','demo-01-v2-a06',0,2904,'a214bafb-e722-4f77-b5ed-62311f41b116','87d0374a-0dad-4b42-8269-9bee475d862a'),('demo-01-v2-s07','demo-01','demo-01-v2','s07',7,'Mia','Do they need water now?','它们现在需要浇水吗？','Do they need ...? 是一般现在时的疑问句；they 指代前面提到的植物。','Do they need ...?','demo-01-v2-a07',0,1896,'a214bafb-e722-4f77-b5ed-62311f41b116','aeed8176-76d6-43e5-bab1-b7dff3d28ebf'),('demo-01-v2-s08','demo-01','demo-01-v2','s08',8,'Leo','Just a little. The soil is still wet.','只需要一点点。土壤还是湿的。','Just a little 指只有少量。still 表示仍然；wet 表示湿的。','a little / still','demo-01-v2-a08',0,3936,'a214bafb-e722-4f77-b5ed-62311f41b116','a6e286ba-22cf-49de-8bad-955c1309fcff'),('demo-01-v2-s09','demo-01','demo-01-v2','s09',9,'Mia','I can bring a watering can.','我可以拿一个浇水壶来。','I can + 动词原形表达能够做某事；watering can 指浇水壶。','I can + verb','demo-01-v2-a09',0,2232,'a214bafb-e722-4f77-b5ed-62311f41b116','a95858e7-7727-4c55-9bb4-5463f42e6cd1'),('demo-01-v2-s10','demo-01','demo-01-v2','s10',10,'Leo','That would be great. Thank you!','那太好了。谢谢你！','That would be great 是礼貌、自然地表达赞同与感谢的方式。','That would be great','demo-01-v2-a10',0,3432,'a214bafb-e722-4f77-b5ed-62311f41b116','0739b1e5-53ad-49c6-91ba-978c27204e20');
/*!40000 ALTER TABLE `sentence` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sentence_identity` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `registry_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sentence_identity_registry` (`lesson_id`,`registry_key`),
  UNIQUE KEY `uq_sentence_identity_lesson` (`id`,`lesson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `sentence_identity` WRITE;
/*!40000 ALTER TABLE `sentence_identity` DISABLE KEYS */;
INSERT INTO `sentence_identity` VALUES ('f104cec5-ee29-4581-ac14-a9d723a74849','demo-01','06f851b5-6805-47ff-9e84-d224e2953541'),('a6e286ba-22cf-49de-8bad-955c1309fcff','demo-01','1d71b234-60ee-4aea-abaf-47920fa544cd'),('0739b1e5-53ad-49c6-91ba-978c27204e20','demo-01','1fb4539a-90e9-443b-8dcc-973303f7a936'),('084b1d14-a68e-4579-8762-8a330d1340df','demo-01','23c47438-ae86-49ab-af77-8b848c5e128a'),('657f1d3d-cca1-4951-bb2d-747c282a857b','demo-01','33bd07e3-626a-47e8-babf-eae9d7a69ffc'),('aaf1178f-1ffb-4e51-bd46-93a0e1782061','demo-01','58894176-f040-4a15-bdba-fc6bcd31ed0f'),('ba159541-ebe3-4526-ba2a-d7c8d170663c','demo-01','72abb3fb-5d10-405f-8ca6-32dc1d80a170'),('87d0374a-0dad-4b42-8269-9bee475d862a','demo-01','81304b23-0af1-48f4-b30d-e7b691e72ea4'),('f2f76109-4cce-461c-972d-e4965a54548c','demo-01','9479c686-6ea4-4af9-9606-cdc8144b930a'),('7ba886cb-e049-414f-9380-1403ba89f1ab','demo-01','a3f16402-7745-44d3-83e6-241b02387401'),('5b1b6397-726b-4bce-a8ab-9ab4465ec6b0','demo-01','b451d6b7-8ae3-4e85-bede-a46c85113861'),('29ac5723-05b3-4a24-a551-aded752aa562','demo-01','b4aab232-7970-4a5e-9a6e-bbab343e5983'),('1306f7ba-9871-45a8-bf98-9b7df0e2358a','demo-01','bbc46d5c-be42-4776-8aae-3435c41ff309'),('5ee777cf-d4d0-4e77-aeb7-94433826e8c9','demo-01','bc613d9c-bd14-419d-bd18-4b2d101153a2'),('e219f1b2-8e66-4964-aeeb-665f7a097b30','demo-01','bcdb9c40-ce7b-47cd-9c5a-23038d2a6442'),('aeed8176-76d6-43e5-bab1-b7dff3d28ebf','demo-01','c72d5911-e197-4957-b2c8-a31b45a8ad68'),('bc547fd9-d32f-43e7-9604-e70c97806c78','demo-01','cc5889b7-afe4-4470-8739-ff046a13d5d4'),('a95858e7-7727-4c55-9bb4-5463f42e6cd1','demo-01','d0da2a40-66b0-4513-862d-f0c5a396d7d6'),('882fefd4-ae2f-43ee-b87c-1f6744b4fdeb','demo-01','dff65790-b8c9-446e-87a7-9a9f8faa6b1b'),('bef1dded-af7b-4fb0-8b99-d14d9a33fcbb','demo-01','e849a0c4-ccb6-4fd6-ab95-b0e6d84576d4');
/*!40000 ALTER TABLE `sentence_identity` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `study_event` (
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `action` varchar(24) NOT NULL,
  `client_occurred_at` varchar(40) NOT NULL,
  `recorded_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`event_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `study_event_chk_1` CHECK ((`action` in (_utf8mb4'start',_utf8mb4'skip',_utf8mb4'pause')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `study_event` WRITE;
/*!40000 ALTER TABLE `study_event` DISABLE KEYS */;
/*!40000 ALTER TABLE `study_event` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `study_resume` (
  `owner_key` varchar(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `session_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `tab_key` varchar(16) NOT NULL,
  `show_english` tinyint(1) NOT NULL DEFAULT '1',
  `show_translation` tinyint(1) NOT NULL DEFAULT '1',
  `row_version` bigint NOT NULL DEFAULT '1',
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `playing_sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `position_ms` int NOT NULL DEFAULT '0',
  `playback_coordinate` varchar(24) DEFAULT NULL,
  `playback_mode` varchar(16) DEFAULT NULL,
  `full_asset_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `asset_position_ms` int DEFAULT NULL,
  PRIMARY KEY (`owner_key`),
  UNIQUE KEY `session_id` (`session_id`),
  KEY `version_id` (`version_id`,`lesson_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  KEY `fk_resume_playing` (`playing_sentence_id`,`version_id`),
  KEY `fk_resume_full_audio` (`full_asset_id`,`version_id`),
  CONSTRAINT `ck_resume_full_position` CHECK ((((coalesce(`playback_mode`,_utf8mb4'segment') = _utf8mb4'segment') and (`full_asset_id` is null) and (`asset_position_ms` is null)) or ((`playback_mode` = _utf8mb4'full') and (`full_asset_id` is not null) and (`asset_position_ms` is not null) and (`asset_position_ms` >= 0)))),
  CONSTRAINT `ck_resume_owner` CHECK ((`owner_key` = _ascii'local')),
  CONSTRAINT `ck_resume_tab` CHECK ((`tab_key` in (_utf8mb4'text',_utf8mb4'dictation',_utf8mb4'vocabulary',_utf8mb4'speaking',_utf8mb4'writing',_utf8mb4'quiz'))),
  CONSTRAINT `ck_resume_version` CHECK ((`row_version` > 0)),
  CONSTRAINT `study_resume_chk_1` CHECK ((`position_ms` >= 0)),
  CONSTRAINT `study_resume_chk_2` CHECK (((`playback_coordinate` is null) or (`playback_coordinate` = _utf8mb4'segment_offset_v1'))),
  CONSTRAINT `study_resume_chk_3` CHECK (((`playback_mode` is null) or (`playback_mode` in (_utf8mb4'segment',_utf8mb4'full'))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `study_resume` WRITE;
/*!40000 ALTER TABLE `study_resume` DISABLE KEYS */;
/*!40000 ALTER TABLE `study_resume` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `study_stage` (
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `current_state` varchar(24) NOT NULL,
  `practice_count` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`sentence_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`),
  CONSTRAINT `study_stage_chk_1` CHECK ((`current_state` in (_utf8mb4'not_started',_utf8mb4'in_progress',_utf8mb4'practiced',_utf8mb4'skipped',_utf8mb4'paused'))),
  CONSTRAINT `study_stage_chk_2` CHECK ((`practice_count` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `study_stage` WRITE;
/*!40000 ALTER TABLE `study_stage` DISABLE KEYS */;
INSERT INTO `study_stage` VALUES ('demo-01-v2-s06','demo-01-v2','practiced',1);
/*!40000 ALTER TABLE `study_stage` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_setting` (
  `owner_key` varchar(16) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `project_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Asia/Shanghai',
  `default_speed` decimal(3,2) NOT NULL DEFAULT '1.00',
  `show_translation` tinyint(1) NOT NULL DEFAULT '1',
  `show_hints` tinyint(1) NOT NULL DEFAULT '1',
  `shortcut_enabled` tinyint(1) NOT NULL DEFAULT '1',
  `recording_retention` varchar(16) NOT NULL DEFAULT 'manual',
  `row_version` bigint NOT NULL DEFAULT '0',
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `recording_enabled` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`owner_key`),
  KEY `fk_setting_project` (`project_key`),
  CONSTRAINT `ck_local_owner` CHECK ((`owner_key` = _ascii'local')),
  CONSTRAINT `ck_retention` CHECK ((`recording_retention` = _utf8mb4'manual')),
  CONSTRAINT `ck_row_version` CHECK ((`row_version` >= 0)),
  CONSTRAINT `ck_speed` CHECK ((`default_speed` in (0.75,1.00,1.25,1.50)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `user_setting` WRITE;
/*!40000 ALTER TABLE `user_setting` DISABLE KEYS */;
INSERT INTO `user_setting` VALUES ('local','northstar-english-local-v1','Asia/Shanghai',1.00,1,1,1,'manual',0,'2026-11-15 12:34:59.281','2026-11-15 12:34:59.281',1);
/*!40000 ALTER TABLE `user_setting` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `version_sentence_map` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `from_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `to_version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `from_sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `to_sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `relation` varchar(16) DEFAULT NULL,
  `mapping_status` varchar(16) NOT NULL,
  `mapping_group` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `reviewer` varchar(128) NOT NULL,
  `confirmation_source` varchar(255) NOT NULL,
  `reason` varchar(1000) NOT NULL,
  `confirmed_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  `target_uniqueness_key` varchar(64) CHARACTER SET ascii COLLATE ascii_bin GENERATED ALWAYS AS (coalesce(`to_sentence_id`,_ascii'~no_target')) STORED,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_mapping_edge` (`from_version_id`,`to_version_id`,`from_sentence_id`,`to_sentence_id`),
  UNIQUE KEY `uq_mapping_target` (`from_version_id`,`to_version_id`,`from_sentence_id`,`target_uniqueness_key`),
  KEY `from_version_id` (`from_version_id`,`lesson_id`),
  KEY `to_version_id` (`to_version_id`,`lesson_id`),
  KEY `from_sentence_id` (`from_sentence_id`,`from_version_id`,`lesson_id`),
  KEY `to_sentence_id` (`to_sentence_id`,`to_version_id`,`lesson_id`),
  CONSTRAINT `ck_map_review` CHECK (((char_length(trim(`reviewer`)) > 0) and (char_length(trim(`reason`)) > 0) and (char_length(trim(`confirmation_source`)) > 0))),
  CONSTRAINT `ck_map_target_required` CHECK ((((`mapping_status` = _utf8mb4'confirmed') and (`to_sentence_id` is not null) and (`relation` is not null) and (`relation` in (_utf8mb4'equivalent',_utf8mb4'edited',_utf8mb4'split',_utf8mb4'merged'))) or ((`mapping_status` = _utf8mb4'no_target') and (`to_sentence_id` is null) and (`relation` is null)))),
  CONSTRAINT `ck_map_versions` CHECK ((`from_version_id` <> `to_version_id`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `version_sentence_map` WRITE;
/*!40000 ALTER TABLE `version_sentence_map` DISABLE KEYS */;
/*!40000 ALTER TABLE `version_sentence_map` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vocabulary_favorite` (
  `knowledge_point_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `favorite` tinyint(1) NOT NULL,
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`knowledge_point_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `vocabulary_favorite` WRITE;
/*!40000 ALTER TABLE `vocabulary_favorite` DISABLE KEYS */;
INSERT INTO `vocabulary_favorite` VALUES ('demo-01-v1-kp-bench',1,'2026-11-15 12:35:03.972'),('demo-01-v1-kp-beside',1,'2026-11-15 12:35:03.972'),('demo-01-v1-kp-community-garden',1,'2026-11-15 12:35:03.972'),('demo-01-v1-kp-please',1,'2026-11-15 12:35:03.972'),('demo-01-v1-kp-soil',1,'2026-11-15 12:35:03.972'),('demo-01-v1-kp-watering-can',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-bench',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-beside',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-community-garden',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-please',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-soil',1,'2026-11-15 12:35:03.972'),('demo-01-v2-kp-watering-can',1,'2026-11-15 12:35:03.972');
/*!40000 ALTER TABLE `vocabulary_favorite` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `writing_draft` (
  `task_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `raw_text` text NOT NULL,
  `row_version` bigint NOT NULL DEFAULT '1',
  `next_revision` int NOT NULL DEFAULT '1',
  `updated_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`task_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `writing_draft` WRITE;
/*!40000 ALTER TABLE `writing_draft` DISABLE KEYS */;
INSERT INTO `writing_draft` VALUES ('demo-01-v2-writing-01','Please put a plant beside the bench.',1,2,'2026-11-15 12:35:06.268');
/*!40000 ALTER TABLE `writing_draft` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `writing_revision` (
  `id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `task_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `event_id` char(36) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_no` int NOT NULL,
  `raw_text` text NOT NULL,
  `source_draft_version` bigint NOT NULL,
  `parent_revision_id` char(36) CHARACTER SET ascii COLLATE ascii_bin DEFAULT NULL,
  `created_at` datetime(3) NOT NULL DEFAULT (utc_timestamp(3)),
  PRIMARY KEY (`id`),
  UNIQUE KEY `event_id` (`event_id`),
  UNIQUE KEY `uq_revision_number` (`task_id`,`version_no`),
  UNIQUE KEY `uq_revision_parent` (`id`,`task_id`),
  KEY `parent_revision_id` (`parent_revision_id`,`task_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `writing_revision` WRITE;
/*!40000 ALTER TABLE `writing_revision` DISABLE KEYS */;
INSERT INTO `writing_revision` VALUES ('c531303d-343f-4b83-ad23-e4051e3069d0','demo-01-v2-writing-01','0478f920-8ec0-43fc-bf09-0239758754d2',1,'Please put a plant beside the bench.',1,NULL,'2026-11-15 12:35:06.291');
/*!40000 ALTER TABLE `writing_revision` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `writing_source` (
  `task_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `sentence_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  PRIMARY KEY (`task_id`,`sentence_id`),
  KEY `task_id` (`task_id`,`version_id`),
  KEY `sentence_id` (`sentence_id`,`version_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `writing_source` WRITE;
/*!40000 ALTER TABLE `writing_source` DISABLE KEYS */;
INSERT INTO `writing_source` VALUES ('demo-01-v1-writing-01','demo-01-v1','demo-01-v1-s05'),('demo-01-v1-writing-01','demo-01-v1','demo-01-v1-s06'),('demo-01-v1-writing-01','demo-01-v1','demo-01-v1-s09'),('demo-01-v2-writing-01','demo-01-v2','demo-01-v2-s05'),('demo-01-v2-writing-01','demo-01-v2','demo-01-v2-s06'),('demo-01-v2-writing-01','demo-01-v2','demo-01-v2-s09');
/*!40000 ALTER TABLE `writing_source` ENABLE KEYS */;
UNLOCK TABLES;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `writing_task` (
  `id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `lesson_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `version_id` varchar(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `prompt` text NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_writing_context` (`id`,`version_id`),
  KEY `version_id` (`version_id`,`lesson_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `writing_task` WRITE;
/*!40000 ALTER TABLE `writing_task` DISABLE KEYS */;
INSERT INTO `writing_task` VALUES ('demo-01-v1-writing-01','demo-01','demo-01-v1','Write 2–3 sentences about helping in a garden. Use please, beside, or I can ...'),('demo-01-v2-writing-01','demo-01','demo-01-v2','Write 2–3 sentences about helping in a garden. Use please, beside, or I can ...');
/*!40000 ALTER TABLE `writing_task` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;

/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


ALTER TABLE `attempt_knowledge` ADD CONSTRAINT `attempt_knowledge_ibfk_1` FOREIGN KEY (`attempt_id`, `exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `exercise_id`, `version_id`, `sentence_id`);
ALTER TABLE `attempt_knowledge` ADD CONSTRAINT `attempt_knowledge_ibfk_2` FOREIGN KEY (`exercise_id`, `occurrence_id`, `version_id`, `concept_id`) REFERENCES `exercise_knowledge` (`exercise_id`, `occurrence_id`, `version_id`, `concept_id`);
ALTER TABLE `audio_alignment` ADD CONSTRAINT `audio_alignment_ibfk_1` FOREIGN KEY (`asset_id`, `version_id`) REFERENCES `audio_asset` (`id`, `lesson_version_id`);
ALTER TABLE `audio_asset` ADD CONSTRAINT `audio_asset_ibfk_1` FOREIGN KEY (`lesson_version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `audio_asset` ADD CONSTRAINT `audio_asset_ibfk_2` FOREIGN KEY (`license_id`) REFERENCES `content_license` (`id`);
ALTER TABLE `concept_review_card` ADD CONSTRAINT `concept_review_card_ibfk_1` FOREIGN KEY (`concept_id`) REFERENCES `knowledge_concept` (`id`);
ALTER TABLE `concept_review_result` ADD CONSTRAINT `concept_review_result_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `concept_review_result` ADD CONSTRAINT `concept_review_result_ibfk_2` FOREIGN KEY (`card_id`) REFERENCES `concept_review_card` (`id`);
ALTER TABLE `concept_review_source` ADD CONSTRAINT `concept_review_source_ibfk_1` FOREIGN KEY (`card_id`, `concept_id`) REFERENCES `concept_review_card` (`id`, `concept_id`);
ALTER TABLE `concept_review_source` ADD CONSTRAINT `concept_review_source_ibfk_2` FOREIGN KEY (`attempt_id`, `occurrence_id`, `exercise_id`, `version_id`, `concept_id`) REFERENCES `attempt_knowledge` (`attempt_id`, `occurrence_id`, `exercise_id`, `version_id`, `concept_id`);
ALTER TABLE `content_validation` ADD CONSTRAINT `content_validation_ibfk_1` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `exercise` ADD CONSTRAINT `exercise_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `exercise` ADD CONSTRAINT `exercise_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `exercise_attempt` ADD CONSTRAINT `exercise_attempt_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `exercise_attempt` ADD CONSTRAINT `exercise_attempt_ibfk_2` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `exercise_attempt` ADD CONSTRAINT `exercise_attempt_ibfk_3` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `exercise_draft` ADD CONSTRAINT `exercise_draft_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `exercise_draft` ADD CONSTRAINT `exercise_draft_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `exercise_knowledge` ADD CONSTRAINT `exercise_knowledge_ibfk_1` FOREIGN KEY (`exercise_id`, `version_id`) REFERENCES `exercise` (`id`, `version_id`);
ALTER TABLE `exercise_knowledge` ADD CONSTRAINT `exercise_knowledge_ibfk_2` FOREIGN KEY (`occurrence_id`, `version_id`, `concept_id`) REFERENCES `knowledge_occurrence` (`id`, `version_id`, `concept_id`);
ALTER TABLE `exercise_sentence` ADD CONSTRAINT `exercise_sentence_ibfk_1` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `exercise_set` ADD CONSTRAINT `exercise_set_ibfk_1` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `exercise_set_item` ADD CONSTRAINT `exercise_set_item_ibfk_1` FOREIGN KEY (`set_id`, `version_id`) REFERENCES `exercise_set` (`id`, `version_id`);
ALTER TABLE `exercise_set_item` ADD CONSTRAINT `exercise_set_item_ibfk_2` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`, `knowledge_point_id`) REFERENCES `quiz_question` (`exercise_id`, `version_id`, `sentence_id`, `knowledge_point_id`);
ALTER TABLE `import_entry` ADD CONSTRAINT `import_entry_ibfk_1` FOREIGN KEY (`package_id`) REFERENCES `import_batch` (`package_id`);
ALTER TABLE `import_entry` ADD CONSTRAINT `import_entry_ibfk_2` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `knowledge_concept_revision` ADD CONSTRAINT `knowledge_concept_revision_ibfk_1` FOREIGN KEY (`concept_id`) REFERENCES `knowledge_concept` (`id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `fk_occurrence_revision_concept` FOREIGN KEY (`revision_id`, `concept_id`) REFERENCES `knowledge_concept_revision` (`id`, `concept_id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `knowledge_occurrence_ibfk_1` FOREIGN KEY (`concept_id`) REFERENCES `knowledge_concept` (`id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `knowledge_occurrence_ibfk_2` FOREIGN KEY (`revision_id`) REFERENCES `knowledge_concept_revision` (`id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `knowledge_occurrence_ibfk_3` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `knowledge_occurrence_ibfk_4` FOREIGN KEY (`paragraph_id`, `version_id`) REFERENCES `paragraph` (`id`, `version_id`);
ALTER TABLE `knowledge_occurrence` ADD CONSTRAINT `knowledge_occurrence_ibfk_5` FOREIGN KEY (`sentence_id`, `version_id`, `paragraph_id`) REFERENCES `sentence` (`id`, `lesson_version_id`, `paragraph_id`);
ALTER TABLE `knowledge_point` ADD CONSTRAINT `knowledge_point_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `knowledge_point` ADD CONSTRAINT `knowledge_point_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `knowledge_projection` ADD CONSTRAINT `knowledge_projection_ibfk_1` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `learning_evidence` ADD CONSTRAINT `learning_evidence_ibfk_1` FOREIGN KEY (`attempt_id`, `event_id`) REFERENCES `exercise_attempt` (`id`, `event_id`);
ALTER TABLE `learning_evidence` ADD CONSTRAINT `learning_evidence_ibfk_2` FOREIGN KEY (`recording_event_id`) REFERENCES `recording_observation` (`event_id`);
ALTER TABLE `learning_evidence` ADD CONSTRAINT `learning_evidence_ibfk_3` FOREIGN KEY (`writing_revision_id`) REFERENCES `writing_revision` (`id`);
ALTER TABLE `learning_evidence` ADD CONSTRAINT `learning_evidence_ibfk_4` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `legacy_knowledge_link` ADD CONSTRAINT `legacy_knowledge_link_ibfk_1` FOREIGN KEY (`knowledge_point_id`, `version_id`, `sentence_id`) REFERENCES `knowledge_point` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `legacy_knowledge_link` ADD CONSTRAINT `legacy_knowledge_link_ibfk_2` FOREIGN KEY (`occurrence_id`) REFERENCES `knowledge_occurrence` (`id`);
ALTER TABLE `legacy_knowledge_link` ADD CONSTRAINT `legacy_knowledge_link_ibfk_3` FOREIGN KEY (`concept_id`) REFERENCES `knowledge_concept` (`id`);
ALTER TABLE `lesson` ADD CONSTRAINT `fk_current_version` FOREIGN KEY (`current_version_id`, `id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `lesson` ADD CONSTRAINT `lesson_ibfk_1` FOREIGN KEY (`book_id`) REFERENCES `book` (`id`);
ALTER TABLE `lesson_audio` ADD CONSTRAINT `lesson_audio_ibfk_1` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `lesson_audio` ADD CONSTRAINT `lesson_audio_ibfk_2` FOREIGN KEY (`asset_id`, `version_id`) REFERENCES `audio_asset` (`id`, `lesson_version_id`);
ALTER TABLE `lesson_version` ADD CONSTRAINT `lesson_version_ibfk_1` FOREIGN KEY (`lesson_id`) REFERENCES `lesson` (`id`);
ALTER TABLE `lesson_version` ADD CONSTRAINT `lesson_version_ibfk_2` FOREIGN KEY (`license_id`) REFERENCES `content_license` (`id`);
ALTER TABLE `paragraph` ADD CONSTRAINT `fk_paragraph_identity` FOREIGN KEY (`identity_id`, `lesson_id`) REFERENCES `paragraph_identity` (`id`, `lesson_id`);
ALTER TABLE `paragraph` ADD CONSTRAINT `fk_paragraph_lesson` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `paragraph` ADD CONSTRAINT `fk_paragraph_version` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `paragraph_identity` ADD CONSTRAINT `paragraph_identity_ibfk_1` FOREIGN KEY (`lesson_id`) REFERENCES `lesson` (`id`);
ALTER TABLE `personal_recording` ADD CONSTRAINT `personal_recording_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `personal_recording` ADD CONSTRAINT `personal_recording_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `personal_recording` ADD CONSTRAINT `personal_recording_ibfk_3` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `quiz_answer` ADD CONSTRAINT `quiz_answer_ibfk_1` FOREIGN KEY (`run_id`, `version_id`) REFERENCES `quiz_run` (`id`, `version_id`);
ALTER TABLE `quiz_answer` ADD CONSTRAINT `quiz_answer_ibfk_2` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_answer` ADD CONSTRAINT `quiz_answer_ibfk_3` FOREIGN KEY (`attempt_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_answer` ADD CONSTRAINT `quiz_answer_ibfk_4` FOREIGN KEY (`attempt_id`, `exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `exercise_id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_progress` ADD CONSTRAINT `quiz_progress_ibfk_1` FOREIGN KEY (`version_id`) REFERENCES `lesson_version` (`id`);
ALTER TABLE `quiz_question` ADD CONSTRAINT `quiz_question_ibfk_1` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_question` ADD CONSTRAINT `quiz_question_ibfk_2` FOREIGN KEY (`knowledge_point_id`, `version_id`, `sentence_id`) REFERENCES `knowledge_point` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_run` ADD CONSTRAINT `quiz_run_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `quiz_run` ADD CONSTRAINT `quiz_run_ibfk_2` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `quiz_run` ADD CONSTRAINT `quiz_run_ibfk_3` FOREIGN KEY (`set_id`, `version_id`) REFERENCES `exercise_set` (`id`, `version_id`);
ALTER TABLE `quiz_run_item` ADD CONSTRAINT `quiz_run_item_ibfk_1` FOREIGN KEY (`run_id`, `version_id`) REFERENCES `quiz_run` (`id`, `version_id`);
ALTER TABLE `quiz_run_item` ADD CONSTRAINT `quiz_run_item_ibfk_2` FOREIGN KEY (`set_id`, `exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise_set_item` (`set_id`, `exercise_id`, `version_id`, `sentence_id`);
ALTER TABLE `quiz_run_item` ADD CONSTRAINT `quiz_run_item_ibfk_3` FOREIGN KEY (`run_id`, `exercise_id`, `attempt_id`, `version_id`, `sentence_id`, `option_id`) REFERENCES `quiz_answer` (`run_id`, `exercise_id`, `attempt_id`, `version_id`, `sentence_id`, `option_id`);
ALTER TABLE `quiz_run_item` ADD CONSTRAINT `quiz_run_item_ibfk_4` FOREIGN KEY (`attempt_id`, `exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `exercise_id`, `version_id`, `sentence_id`);
ALTER TABLE `reading_answer` ADD CONSTRAINT `reading_answer_ibfk_1` FOREIGN KEY (`attempt_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `reading_answer` ADD CONSTRAINT `reading_answer_ibfk_2` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`) REFERENCES `reading_question` (`exercise_id`, `version_id`, `sentence_id`);
ALTER TABLE `reading_answer` ADD CONSTRAINT `reading_answer_ibfk_3` FOREIGN KEY (`option_id`, `exercise_id`) REFERENCES `reading_option` (`id`, `exercise_id`);
ALTER TABLE `reading_option` ADD CONSTRAINT `reading_option_ibfk_1` FOREIGN KEY (`exercise_id`) REFERENCES `reading_question` (`exercise_id`);
ALTER TABLE `reading_progress` ADD CONSTRAINT `reading_progress_ibfk_1` FOREIGN KEY (`exercise_id`) REFERENCES `reading_question` (`exercise_id`);
ALTER TABLE `reading_question` ADD CONSTRAINT `reading_question_ibfk_1` FOREIGN KEY (`exercise_id`, `version_id`, `sentence_id`) REFERENCES `exercise` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `reading_question` ADD CONSTRAINT `reading_question_ibfk_2` FOREIGN KEY (`knowledge_point_id`, `version_id`, `sentence_id`) REFERENCES `knowledge_point` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `recording_observation` ADD CONSTRAINT `recording_observation_ibfk_1` FOREIGN KEY (`recording_id`) REFERENCES `personal_recording` (`id`);
ALTER TABLE `recording_observation` ADD CONSTRAINT `recording_observation_ibfk_2` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `review_item` ADD CONSTRAINT `review_item_ibfk_1` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `review_item` ADD CONSTRAINT `review_item_ibfk_2` FOREIGN KEY (`knowledge_point_id`, `version_id`, `sentence_id`) REFERENCES `knowledge_point` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `review_result` ADD CONSTRAINT `review_result_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `review_result` ADD CONSTRAINT `review_result_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `review_item` (`id`);
ALTER TABLE `review_source` ADD CONSTRAINT `review_source_ibfk_1` FOREIGN KEY (`attempt_id`, `version_id`, `sentence_id`) REFERENCES `exercise_attempt` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `review_source` ADD CONSTRAINT `review_source_ibfk_2` FOREIGN KEY (`item_id`, `version_id`, `sentence_id`) REFERENCES `review_item` (`id`, `version_id`, `sentence_id`);
ALTER TABLE `sentence` ADD CONSTRAINT `fk_sentence_identity` FOREIGN KEY (`identity_id`, `lesson_id`) REFERENCES `sentence_identity` (`id`, `lesson_id`);
ALTER TABLE `sentence` ADD CONSTRAINT `fk_sentence_paragraph_version` FOREIGN KEY (`paragraph_id`, `lesson_version_id`) REFERENCES `paragraph` (`id`, `version_id`);
ALTER TABLE `sentence` ADD CONSTRAINT `sentence_ibfk_1` FOREIGN KEY (`lesson_version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `sentence` ADD CONSTRAINT `sentence_ibfk_2` FOREIGN KEY (`audio_asset_id`, `lesson_version_id`) REFERENCES `audio_asset` (`id`, `lesson_version_id`);
ALTER TABLE `sentence_identity` ADD CONSTRAINT `sentence_identity_ibfk_1` FOREIGN KEY (`lesson_id`) REFERENCES `lesson` (`id`);
ALTER TABLE `study_event` ADD CONSTRAINT `study_event_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `study_event` ADD CONSTRAINT `study_event_ibfk_2` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `study_event` ADD CONSTRAINT `study_event_ibfk_3` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `study_resume` ADD CONSTRAINT `fk_resume_full_audio` FOREIGN KEY (`full_asset_id`, `version_id`) REFERENCES `lesson_audio` (`asset_id`, `version_id`);
ALTER TABLE `study_resume` ADD CONSTRAINT `fk_resume_playing` FOREIGN KEY (`playing_sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `study_resume` ADD CONSTRAINT `study_resume_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `study_resume` ADD CONSTRAINT `study_resume_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `study_stage` ADD CONSTRAINT `study_stage_ibfk_1` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `user_setting` ADD CONSTRAINT `fk_setting_project` FOREIGN KEY (`project_key`) REFERENCES `project_identity` (`project_key`);
ALTER TABLE `version_sentence_map` ADD CONSTRAINT `version_sentence_map_ibfk_1` FOREIGN KEY (`from_version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `version_sentence_map` ADD CONSTRAINT `version_sentence_map_ibfk_2` FOREIGN KEY (`to_version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);
ALTER TABLE `version_sentence_map` ADD CONSTRAINT `version_sentence_map_ibfk_3` FOREIGN KEY (`from_sentence_id`, `from_version_id`, `lesson_id`) REFERENCES `sentence` (`id`, `lesson_version_id`, `lesson_id`);
ALTER TABLE `version_sentence_map` ADD CONSTRAINT `version_sentence_map_ibfk_4` FOREIGN KEY (`to_sentence_id`, `to_version_id`, `lesson_id`) REFERENCES `sentence` (`id`, `lesson_version_id`, `lesson_id`);
ALTER TABLE `vocabulary_favorite` ADD CONSTRAINT `vocabulary_favorite_ibfk_1` FOREIGN KEY (`knowledge_point_id`) REFERENCES `knowledge_point` (`id`);
ALTER TABLE `writing_draft` ADD CONSTRAINT `writing_draft_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `writing_task` (`id`);
ALTER TABLE `writing_revision` ADD CONSTRAINT `writing_revision_ibfk_1` FOREIGN KEY (`task_id`) REFERENCES `writing_task` (`id`);
ALTER TABLE `writing_revision` ADD CONSTRAINT `writing_revision_ibfk_2` FOREIGN KEY (`event_id`) REFERENCES `command_receipt` (`event_id`);
ALTER TABLE `writing_revision` ADD CONSTRAINT `writing_revision_ibfk_3` FOREIGN KEY (`parent_revision_id`, `task_id`) REFERENCES `writing_revision` (`id`, `task_id`);
ALTER TABLE `writing_source` ADD CONSTRAINT `writing_source_ibfk_1` FOREIGN KEY (`task_id`, `version_id`) REFERENCES `writing_task` (`id`, `version_id`);
ALTER TABLE `writing_source` ADD CONSTRAINT `writing_source_ibfk_2` FOREIGN KEY (`sentence_id`, `version_id`) REFERENCES `sentence` (`id`, `lesson_version_id`);
ALTER TABLE `writing_task` ADD CONSTRAINT `writing_task_ibfk_1` FOREIGN KEY (`version_id`, `lesson_id`) REFERENCES `lesson_version` (`id`, `lesson_id`);

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;

/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `attempt_knowledge_no_update` BEFORE UPDATE ON `attempt_knowledge` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Attempt knowledge snapshots are immutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `attempt_knowledge_no_delete` BEFORE DELETE ON `attempt_knowledge` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Attempt knowledge snapshots are immutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `concept_review_result_no_update` BEFORE UPDATE ON `concept_review_result` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Concept review results are immutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `concept_review_result_no_delete` BEFORE DELETE ON `concept_review_result` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Concept review results are immutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_knowledge_no_insert` BEFORE INSERT ON `exercise_knowledge` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_knowledge_no_update` BEFORE UPDATE ON `exercise_knowledge` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) OR (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_knowledge_no_delete` BEFORE DELETE ON `exercise_knowledge` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_sentence_no_insert` BEFORE INSERT ON `exercise_sentence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_sentence_no_update` BEFORE UPDATE ON `exercise_sentence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) OR (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `exercise_sentence_no_delete` BEFORE DELETE ON `exercise_sentence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `quiz_set_no_update` BEFORE UPDATE ON `exercise_set` FOR EACH ROW BEGIN
 IF OLD.frozen THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen quiz set is immutable'; END IF;
 IF NEW.frozen AND ((SELECT COUNT(*) FROM exercise_set_item WHERE set_id=OLD.id) NOT BETWEEN 1 AND 100 OR (SELECT MAX(ordinal) FROM exercise_set_item WHERE set_id=OLD.id)<>(SELECT COUNT(*) FROM exercise_set_item WHERE set_id=OLD.id)) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cannot freeze empty or unordered quiz set'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `quiz_set_no_delete` BEFORE DELETE ON `exercise_set` FOR EACH ROW BEGIN IF OLD.frozen THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen quiz set is immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `quiz_item_no_insert` BEFORE INSERT ON `exercise_set_item` FOR EACH ROW BEGIN IF (SELECT frozen FROM exercise_set WHERE id=NEW.set_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen quiz items are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `quiz_item_no_update` BEFORE UPDATE ON `exercise_set_item` FOR EACH ROW BEGIN IF (SELECT frozen FROM exercise_set WHERE id=OLD.set_id) OR (SELECT frozen FROM exercise_set WHERE id=NEW.set_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen quiz items are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `quiz_item_no_delete` BEFORE DELETE ON `exercise_set_item` FOR EACH ROW BEGIN IF (SELECT frozen FROM exercise_set WHERE id=OLD.set_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen quiz items are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `knowledge_revision_no_update` BEFORE UPDATE ON `knowledge_concept_revision` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Knowledge concept revisions are append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `knowledge_revision_no_delete` BEFORE DELETE ON `knowledge_concept_revision` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Knowledge concept revisions are append-only'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `occurrence_no_insert` BEFORE INSERT ON `knowledge_occurrence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `occurrence_no_update` BEFORE UPDATE ON `knowledge_occurrence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) OR (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `occurrence_no_delete` BEFORE DELETE ON `knowledge_occurrence` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `knowledge_projection_no_insert` BEFORE INSERT ON `knowledge_projection` FOR EACH ROW BEGIN
 IF NEW.frozen THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Projection freezes only after relations are registered'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `knowledge_projection_no_update` BEFORE UPDATE ON `knowledge_projection` FOR EACH ROW BEGIN
 IF OLD.frozen THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge projection is immutable'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `knowledge_projection_no_delete` BEFORE DELETE ON `knowledge_projection` FOR EACH ROW BEGIN
 IF OLD.frozen THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge projection is immutable'; END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `legacy_link_no_insert` BEFORE INSERT ON `legacy_knowledge_link` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `legacy_link_no_update` BEFORE UPDATE ON `legacy_knowledge_link` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) OR (SELECT frozen FROM knowledge_projection WHERE version_id=NEW.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `legacy_link_no_delete` BEFORE DELETE ON `legacy_knowledge_link` FOR EACH ROW BEGIN IF (SELECT frozen FROM knowledge_projection WHERE version_id=OLD.version_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Frozen knowledge relations are immutable'; END IF; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`northstar_migrator`@`%`*/ /*!50003 TRIGGER `review_result_no_update` BEFORE UPDATE ON `review_result` FOR EACH ROW BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Quiz review results are immutable'; END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;

/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

