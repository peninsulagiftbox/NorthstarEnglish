"""R3-REL G1-02 grants, adapted only to campaign-bound SQL transport."""
def grant(run, role):
    sql = lambda role, query: run.sql(role, query)
    sql(role, "REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'northstar_app'@'%';"
              "REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'northstar_importer'@'%';")
    tables = ["content_license", "book", "lesson", "lesson_version", "paragraph", "sentence",
              "audio_asset", "sentence_identity", "paragraph_identity", "audio_alignment", "lesson_audio",
              "knowledge_point", "exercise", "reading_question", "reading_option", "quiz_question",
              "knowledge_concept", "knowledge_concept_revision", "knowledge_occurrence", "legacy_knowledge_link",
              "exercise_sentence", "exercise_knowledge", "knowledge_projection", "exercise_set", "exercise_set_item",
              "content_validation", "publication_audit", "import_batch", "import_entry", "writing_task", "writing_source", "learning_plan", "learning_step", "learning_task", "step_dependency", "step_task"]
    for schema in ["northstar_phase01_test"]:
        present = set(sql(role, f"SELECT table_name FROM information_schema.tables WHERE table_schema='{schema}'").decode().splitlines())
        sql(role, f"GRANT SELECT ON {schema}.* TO 'northstar_app'@'%'; REVOKE ALL PRIVILEGES ON {schema}.* FROM 'northstar_app'@'%'; GRANT SELECT ON {schema}.* TO 'northstar_app'@'%';")
        for table in ("study_resume", "user_setting", "user_account", "command_receipt", "study_stage", "exercise_draft",
                      "review_item", "vocabulary_favorite", "reading_progress", "writing_draft", "personal_recording",
                      "practice_progress", "quiz_progress", "concept_review_card", "step_progress", "lesson_version_resume"):
            if table in present:
                sql(role, f"GRANT INSERT,UPDATE ON {schema}.{table} TO 'northstar_app'@'%';")
        if "auth_session" in present:
            sql(role, f"GRANT SELECT,INSERT,UPDATE,DELETE ON {schema}.auth_session TO 'northstar_app'@'%';")
        for table in ("exercise_attempt", "learning_evidence", "study_event", "review_source", "reading_answer",
                      "writing_revision", "recording_observation", "quiz_run", "quiz_answer", "quiz_run_item",
                      "review_result", "attempt_knowledge", "concept_review_source", "concept_review_result",
                      "knowledge_concept", "knowledge_concept_revision", "knowledge_occurrence",
                      "exercise_sentence", "exercise_knowledge", "legacy_knowledge_link", "plan_instance", "task_evidence", "plan_progress_event", "output_submission", "output_assessment", "attempt_context", "assessment_session", "assessment_observation", "assessment_submission"):
            if table in present:
                sql(role, f"GRANT INSERT ON {schema}.{table} TO 'northstar_app'@'%';")
        if "knowledge_projection" in present:
            sql(role, f"GRANT INSERT,UPDATE ON {schema}.knowledge_projection TO 'northstar_app'@'%';")
        if "import_mutex" in present:
            sql(role, f"GRANT UPDATE ON {schema}.import_mutex TO 'northstar_importer'@'%';")
        sql(role, f"GRANT SELECT ON {schema}.* TO 'northstar_importer'@'%';")
        for table in tables:
            if table not in present:
                continue
            sql(role, f"GRANT INSERT ON {schema}.{table} TO 'northstar_importer'@'%';")
        for table, columns in {"lesson": "current_version_id,availability",
                               "lesson_version": "publication_state,published_at",
                               "knowledge_projection": "frozen,frozen_at",
                               "exercise_set": "set_hash,frozen",
                               "import_batch": "state,error_code,updated_at",
                               "import_entry": "state"}.items():
            if table in present:
                sql(role, f"GRANT UPDATE({columns}) ON {schema}.{table} TO 'northstar_importer'@'%';")
