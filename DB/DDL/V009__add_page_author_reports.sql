-- 編集履歴本体への通報。適用済みV001～V008は変更しない。
BEGIN;
CREATE TABLE page_author_reports (
    page_author_reports_sequence_id serial PRIMARY KEY,
    user_id integer REFERENCES users(users_sequence_id),
    page_author_id integer NOT NULL REFERENCES page_author(page_author_sequence_id),
    report_reason_physical_name integer NOT NULL REFERENCES report_reason(report_reason_sequence_id),
    report_detail text NOT NULL CHECK (report_detail ~ '[^[:space:]]'),
    report_datetime timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    create_datetime timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    create_user varchar(32) NOT NULL DEFAULT CURRENT_USER,
    update_datetime timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    update_user varchar(32) NOT NULL DEFAULT CURRENT_USER,
    soft_delete_flag boolean NOT NULL DEFAULT FALSE
);
CREATE INDEX idx_page_author_reports_target ON page_author_reports(page_author_id);
CREATE INDEX idx_page_author_reports_user ON page_author_reports(user_id);
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON page_author_reports
    FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();

-- 有効な通報の増減を同じトランザクションで反映する。
-- 移行前の通報数は保持し、根拠のない過去の通報本文は生成しない。
CREATE FUNCTION sync_page_author_report_count() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP <> 'INSERT' AND NOT OLD.soft_delete_flag THEN
        UPDATE page_author SET report_count=report_count-1 WHERE page_author_sequence_id=OLD.page_author_id;
    END IF;
    IF TG_OP <> 'DELETE' AND NOT NEW.soft_delete_flag THEN
        UPDATE page_author SET report_count=report_count+1 WHERE page_author_sequence_id=NEW.page_author_id;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_page_author_report_count
    AFTER INSERT OR DELETE OR UPDATE OF page_author_id,soft_delete_flag ON page_author_reports
    FOR EACH ROW EXECUTE FUNCTION sync_page_author_report_count();
COMMENT ON TABLE page_author_reports IS '編集履歴本体ごとの通報理由・詳細・通報者・日時';
COMMENT ON COLUMN page_author_reports.user_id IS 'プロフィール通報と同じく任意。ローカルAPIは固定テストユーザーを保存';
COMMENT ON COLUMN page_author_reports.page_author_id IS '通報対象の編集履歴本体。所属プロフィールはpage_authorから取得';
COMMENT ON COLUMN page_author_reports.report_detail IS '必須。空文字・空白文字のみは不可';
COMMENT ON COLUMN page_author.report_count IS '編集履歴通報の有効件数。DBトリガーで増減。移行前の件数は保持';
COMMIT;
