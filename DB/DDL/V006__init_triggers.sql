-- =====================================================================
-- V006__init_triggers.sql
-- 監査列自動更新・活動状態の対象検証トリガー
--
-- UPDATE時に update_datetime / update_user を自動更新する。
-- create_datetime / create_user はINSERT時のDEFAULTのみで、
-- UPDATE時には変更しない。
--
-- 【注意】CURRENT_USER はPostgreSQLの接続ロール名を返す。
-- アプリケーションがサービスアカウント1つでDBに接続する構成の場合、
-- 全行が同じ値（例: "app"）になり、実際にどのエンドユーザーが
-- 操作したかは記録されない。エンドユーザー単位で記録したい場合は、
-- アプリ側で `SET LOCAL app.current_user_id = '...'` のようなセッション
-- 変数を設定し、DEFAULT/トリガー内で
-- current_setting('app.current_user_id', true) を使う方式に
-- 変更する必要がある。個人開発の初期段階であれば一旦このままでも
-- 問題ないが、複数管理者での運用を始める際は見直しを推奨する。
-- =====================================================================

CREATE OR REPLACE FUNCTION set_update_audit_columns()
RETURNS TRIGGER AS $$
BEGIN
    NEW.update_datetime := CURRENT_TIMESTAMP;
    NEW.update_user := CURRENT_USER;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 対象テーブル全35件にBEFORE UPDATEトリガーを設定
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON vtuber_profiles       FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON join_group            FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON tag                    FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON badge                  FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON activity_status         FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON sns_link                 FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON bbs_res                   FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON page_author                FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON contact                     FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON priority                     FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON response_status              FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON language                      FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON screen_word                    FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON sns_support                     FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_report                   FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON report_reason                     FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON users                              FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON theme                               FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON user_role                            FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON images_contents                       FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON images_system                          FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON screen_element                          FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON likes                                    FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON movie_link                                FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON relation                                   FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON vtuber_profiles_lang                        FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_tag                                  FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_activity                              FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_view_stats FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_images FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON user_auth_accounts FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON delete_request_reason FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_delete_requests FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
CREATE TRIGGER trg_update_audit BEFORE UPDATE ON page_author_details FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();


-- 活動状態の対象整合。参照時にマスター行を共有ロックし、対象変更との競合を防ぐ。
CREATE OR REPLACE FUNCTION check_activity_status_target()
RETURNS TRIGGER AS $$
DECLARE
    status_id integer;
    actual_target activity_target_enum;
BEGIN
    status_id := (to_jsonb(NEW) ->> TG_ARGV[0])::integer;
    IF status_id IS NULL THEN
        RETURN NEW; -- 所属は任意。プロフィールの必須性はNOT NULLで保証。
    END IF;
    SELECT target INTO actual_target FROM activity_status
        WHERE activity_status_sequence_id = status_id FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'activity_status % does not exist', status_id USING ERRCODE = '23503';
    END IF;
    IF actual_target <> TG_ARGV[1]::activity_target_enum THEN
        RAISE EXCEPTION 'activity_status % must target %', status_id, TG_ARGV[1]
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_profile_activity_target
    BEFORE INSERT OR UPDATE OF activity_status ON vtuber_profiles
    FOR EACH ROW EXECUTE FUNCTION check_activity_status_target('activity_status', 'vtuber');
CREATE TRIGGER trg_group_activity_target
    BEFORE INSERT OR UPDATE OF operation_status ON join_group
    FOR EACH ROW EXECUTE FUNCTION check_activity_status_target('operation_status', 'join_group');

-- マスター側の変更でも不整合を作らない。論理削除済みの参照も対象に含む。
CREATE OR REPLACE FUNCTION guard_activity_status_target_change()
RETURNS TRIGGER AS $$
BEGIN
    -- 古いスナップショットによる参照の見落としを避ける。
    IF NEW.target IS DISTINCT FROM OLD.target
       AND current_setting('transaction_isolation') NOT IN ('read committed', 'serializable') THEN
        RAISE EXCEPTION 'target changes require READ COMMITTED or SERIALIZABLE'
            USING ERRCODE = '25000';
    END IF;
    IF NEW.target IS DISTINCT FROM OLD.target AND (
        EXISTS (SELECT 1 FROM vtuber_profiles WHERE activity_status = OLD.activity_status_sequence_id)
        OR EXISTS (SELECT 1 FROM join_group WHERE operation_status = OLD.activity_status_sequence_id)
    ) THEN
        RAISE EXCEPTION 'cannot change target of referenced activity_status %', OLD.activity_status_sequence_id
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_activity_target_change
    BEFORE UPDATE OF target ON activity_status
    FOR EACH ROW EXECUTE FUNCTION guard_activity_status_target_change();

CREATE TRIGGER trg_update_audit BEFORE UPDATE ON profile_badges FOR EACH ROW EXECUTE FUNCTION set_update_audit_columns();
