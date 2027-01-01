-- 自動生成: build_content_seed.py。開発用・初回投入専用。
-- Excel SHA-256: 7618ffc39139fc776688502be8ce3c5df612d481c6423b66c61ea1bb1ea6f8eb
-- V001〜V009とfigma_sns_images.sql適用後に、-v contents_bucket=環境値 を指定する。
\set ON_ERROR_STOP on
\if :{?contents_bucket}
\else
\echo 'contents_bucket を指定してください。'
\quit 1
\endif
BEGIN;
SET LOCAL TIME ZONE 'Asia/Tokyo';
SET LOCAL standard_conforming_strings = on;
LOCK TABLE join_group, users, tag, vtuber_profiles, sns_link, bbs_res, page_author, contact, profile_report, images_contents, likes, movie_link, relation, vtuber_profiles_lang, profile_tag, profile_activity, profile_view_stats, profile_images, user_auth_accounts, profile_delete_requests, page_author_details, profile_badges, page_author_reports IN ACCESS EXCLUSIVE MODE;
DO $$ BEGIN
    IF EXISTS (SELECT 1 FROM join_group) OR EXISTS (SELECT 1 FROM users) OR EXISTS (SELECT 1 FROM tag) OR EXISTS (SELECT 1 FROM vtuber_profiles) OR EXISTS (SELECT 1 FROM sns_link) OR EXISTS (SELECT 1 FROM bbs_res) OR EXISTS (SELECT 1 FROM page_author) OR EXISTS (SELECT 1 FROM contact) OR EXISTS (SELECT 1 FROM profile_report) OR EXISTS (SELECT 1 FROM images_contents) OR EXISTS (SELECT 1 FROM likes) OR EXISTS (SELECT 1 FROM movie_link) OR EXISTS (SELECT 1 FROM relation) OR EXISTS (SELECT 1 FROM vtuber_profiles_lang) OR EXISTS (SELECT 1 FROM profile_tag) OR EXISTS (SELECT 1 FROM profile_activity) OR EXISTS (SELECT 1 FROM profile_view_stats) OR EXISTS (SELECT 1 FROM profile_images) OR EXISTS (SELECT 1 FROM user_auth_accounts) OR EXISTS (SELECT 1 FROM profile_delete_requests) OR EXISTS (SELECT 1 FROM page_author_details) OR EXISTS (SELECT 1 FROM profile_badges) OR EXISTS (SELECT 1 FROM page_author_reports) THEN
        RAISE EXCEPTION 'コンテンツテーブルが空ではありません。初回投入専用です';
    END IF;
END $$;
CREATE TEMP TABLE seed_id_map (table_name text NOT NULL, sample_id integer NOT NULL,
    actual_id integer NOT NULL, PRIMARY KEY (table_name, sample_id)) ON COMMIT DROP;
CREATE OR REPLACE FUNCTION pg_temp.seed_id(t text, n integer) RETURNS integer
LANGUAGE plpgsql STABLE AS $$
DECLARE result integer;
BEGIN
    SELECT actual_id INTO STRICT result FROM pg_temp.seed_id_map WHERE table_name = t AND sample_id = n;
    RETURN result;
END $$;
INSERT INTO pg_temp.seed_id_map VALUES ('badge', 1, (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'most_watch' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('badge', 2, (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'newcomer' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('badge', 3, (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'recently_update' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 1, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'ready' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 2, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'active' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 3, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'graduate' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 4, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'other' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 5, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'deactive' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 6, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_ready' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 7, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_active' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 8, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_break' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('activity_status', 9, (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_other' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('priority', 1, (SELECT priority_sequence_id FROM priority WHERE priority_physical_name = 'high' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('priority', 2, (SELECT priority_sequence_id FROM priority WHERE priority_physical_name = 'mid' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('priority', 3, (SELECT priority_sequence_id FROM priority WHERE priority_physical_name = 'low' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('response_status', 1, (SELECT response_status_sequence_id FROM response_status WHERE response_status_physical_name = 'not_yet' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('response_status', 2, (SELECT response_status_sequence_id FROM response_status WHERE response_status_physical_name = 'doing' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('response_status', 3, (SELECT response_status_sequence_id FROM response_status WHERE response_status_physical_name = 'done' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('response_status', 4, (SELECT response_status_sequence_id FROM response_status WHERE response_status_physical_name = 'pendding' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('response_status', 5, (SELECT response_status_sequence_id FROM response_status WHERE response_status_physical_name = 'do_not' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('language', 1, (SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('language', 2, (SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 1, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'google' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 2, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'tiktok' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 3, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twitch' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 4, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'x' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 5, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'facebook' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 6, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'line' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 7, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'discord' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 8, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'steam' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 9, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'instagram' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 10, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twicas' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 11, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'niconico' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('sns_support', 12, (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'youtube' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 1, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_appropriate' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 2, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'spam' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 3, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'incorrect' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 4, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'rights' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 5, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_him' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('report_reason', 6, (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'other' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('theme', 1, (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'default' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('theme', 2, (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'darkmode' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('theme', 3, (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_profile' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('theme', 4, (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_zenryaku' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 1, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'no_login' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 2, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vtuber' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 3, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vt_ban' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 4, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'common' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 5, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'com_ban' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 6, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 7, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin_ai' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('user_role', 8, (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'dev' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 1, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'mutter' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 2, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 3, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'tag' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 4, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dream' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 5, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'hobby' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 6, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'favorite' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 7, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'messages' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 8, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_url_id' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 9, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_user_id' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 10, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'join_group' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 11, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'debut_date' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 12, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity_status' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 13, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'stream_tag' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 14, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'fanart_tag' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 15, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'r18_fanart_tag' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 16, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'name' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 17, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'nickname' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 18, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_type' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 19, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_date' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 20, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_text' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 21, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'blood_type' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 22, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'height' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 23, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'weight' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 24, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'residence' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 25, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'catchphrase' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 26, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dis_favorite' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 27, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_detail' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 28, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'sns_links' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 29, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_images' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('screen_element', 30, (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'movie_links' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 1, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'from_himself' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 2, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'deactive' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 3, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'serious_mistake' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 4, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'privacy_pii' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 5, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'rights' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 6, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'duplicate' AND NOT soft_delete_flag));
INSERT INTO pg_temp.seed_id_map VALUES ('delete_request_reason', 7, (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'other' AND NOT soft_delete_flag));
-- join_group / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('ウィンタースカイ', pg_temp.seed_id('activity_status', 7), '大手アイドル事務所')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 1, join_group_sequence_id FROM inserted;
-- join_group / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('オーシャンウェーブ', pg_temp.seed_id('activity_status', 7), '大手ライバー養成所')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 2, join_group_sequence_id FROM inserted;
-- join_group / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('スターライトプロダクション', pg_temp.seed_id('activity_status', 7), 'プレースホルダー')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 3, join_group_sequence_id FROM inserted;
-- join_group / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('フォレストエンタメ', pg_temp.seed_id('activity_status', 7), 'プレースホルダー')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 4, join_group_sequence_id FROM inserted;
-- join_group / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('ムーンライトエンターテイメント', pg_temp.seed_id('activity_status', 7), 'プレースホルダー')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 5, join_group_sequence_id FROM inserted;
-- join_group / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO join_group (group_name, operation_status, group_detail)
    VALUES ('個人勢', pg_temp.seed_id('activity_status', 7), '個人勢')
    RETURNING join_group_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'join_group', 6, join_group_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000001', '星空みらい', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-10T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 1, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000002', '星空ファン1', pg_temp.seed_id('user_role', 4), FALSE, '2024-12-19T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 2, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000003', '星空ファン2', pg_temp.seed_id('user_role', 4), FALSE, '2024-12-20T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 3, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000004', '星空ファン3', pg_temp.seed_id('user_role', 4), FALSE, '2025-12-27T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 4, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000005', '星空ファン4', pg_temp.seed_id('user_role', 4), FALSE, '2026-01-31T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 5, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000006', '星空ファン5', pg_temp.seed_id('user_role', 4), FALSE, '2026-02-01T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 6, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000007', '星空ファン6', pg_temp.seed_id('user_role', 4), TRUE, '2026-02-02T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 7, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行19
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000008', '星空ファン7', pg_temp.seed_id('user_role', 4), TRUE, '2026-02-03T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 8, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行20
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000009', '星空ファン8', pg_temp.seed_id('user_role', 4), TRUE, '2026-02-04T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 9, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行21
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000010', '星空ファン9', pg_temp.seed_id('user_role', 4), TRUE, '2026-02-05T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 10, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行22
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000011', '星空ファン10', pg_temp.seed_id('user_role', 4), TRUE, '2026-08-20T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 11, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行23
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000012', '雪華ユキ', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-21T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 12, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行24
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000013', '月夜ルナ', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-22T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 13, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行25
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000014', '桜花さくら', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-23T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 14, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行26
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000015', '海風マリン', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-24T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 15, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行27
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000016', '紅葉もみじ', pg_temp.seed_id('user_role', 2), FALSE, '2026-08-25T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 16, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行28
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000017', '管理者', pg_temp.seed_id('user_role', 6), FALSE, '2026-08-26T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 17, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行29
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000018', '管理者AI', pg_temp.seed_id('user_role', 7), FALSE, '2025-10-31T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 18, users_sequence_id FROM inserted;
-- users / 各テーブル(コンテンツ(動的)):行30
WITH inserted AS (
    INSERT INTO users (user_id, user_name, user_role_physical_name, user_name_hidden_flag, register_date, disp_theme, language)
    VALUES ('u0000019', '開発者アカウント', pg_temp.seed_id('user_role', 8), FALSE, '2026-08-28T00:00:00', pg_temp.seed_id('theme', 1), pg_temp.seed_id('language', 2))
    RETURNING users_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'users', 19, users_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('ASMR')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 1, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('お絵描き')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 2, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('ゲーム実況')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 3, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('歌ってみた')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 4, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('環境音')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 5, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('雑談')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 6, tag_sequence_id FROM inserted;
-- tag / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO tag (tag)
    VALUES ('ホラーゲーム')
    RETURNING tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'tag', 7, tag_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('mirai001', pg_temp.seed_id('users', 1), pg_temp.seed_id('join_group', 3), '2023-04-01T00:00:00', pg_temp.seed_id('activity_status', 1), '#みらい配信', '#みらいアート', '#みらいR18アート')
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 1, vtuber_profiles_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('yuki0001', pg_temp.seed_id('users', 12), pg_temp.seed_id('join_group', 1), '2024-02-29T00:00:00', pg_temp.seed_id('activity_status', 1), NULL, NULL, NULL)
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 2, vtuber_profiles_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('runa0001', pg_temp.seed_id('users', 13), pg_temp.seed_id('join_group', 5), '2025-11-30T00:00:00', pg_temp.seed_id('activity_status', 1), NULL, NULL, NULL)
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 3, vtuber_profiles_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('sakura01', pg_temp.seed_id('users', 14), pg_temp.seed_id('join_group', 6), '2022-03-30T00:00:00', pg_temp.seed_id('activity_status', 1), NULL, NULL, NULL)
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 4, vtuber_profiles_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('marine01', pg_temp.seed_id('users', 15), pg_temp.seed_id('join_group', 2), '2024-03-01T00:00:00', pg_temp.seed_id('activity_status', 1), NULL, NULL, NULL)
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 5, vtuber_profiles_sequence_id FROM inserted;
-- vtuber_profiles / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO vtuber_profiles (vtuber_profiles_id, user_id, join_group, debut_date, activity_status, stream_tag, fanart_tag, r18_fanart_tag)
    VALUES ('momiji01', pg_temp.seed_id('users', 16), pg_temp.seed_id('join_group', 4), '2023-11-01T00:00:00', pg_temp.seed_id('activity_status', 1), NULL, NULL, NULL)
    RETURNING vtuber_profiles_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles', 6, vtuber_profiles_sequence_id FROM inserted;
-- images_contents / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO images_contents (user_id, gcs_bucket, gcs_object_name, cdn_url, content_type, width, height, file_size)
    VALUES (pg_temp.seed_id('users', 1), :'contents_bucket', 'contents/profiles/otaku_girl_fashion.png', NULL, 'image/png', 586, 761, 372984)
    RETURNING images_contents_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'images_contents', 1, images_contents_sequence_id FROM inserted;
-- images_contents / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO images_contents (user_id, gcs_bucket, gcs_object_name, cdn_url, content_type, width, height, file_size)
    VALUES (pg_temp.seed_id('users', 12), :'contents_bucket', 'contents/profiles/asobu_cat_shadow.png', NULL, 'image/png', 938, 935, 463135)
    RETURNING images_contents_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'images_contents', 2, images_contents_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 1), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000001')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 1, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 2), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000002')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 2, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 3), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000003')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 3, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 4), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000004')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 4, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 5), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000005')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 5, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 6), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000006')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 6, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 7), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000007')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 7, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行19
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 8), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000008')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 8, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行20
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 9), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000009')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 9, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行21
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 10), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000010')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 10, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行22
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 11), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000011')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 11, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行23
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 12), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000012')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 12, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行24
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 13), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000013')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 13, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行25
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 14), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000014')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 14, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行26
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 15), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000015')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 15, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行27
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 16), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000016')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 16, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行28
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 17), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000017')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 17, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行29
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 18), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000018')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 18, user_auth_accounts_sequence_id FROM inserted;
-- user_auth_accounts / 各テーブル(コンテンツ(動的)):行30
WITH inserted AS (
    INSERT INTO user_auth_accounts (user_id, login_service_id, provider_user_id)
    VALUES (pg_temp.seed_id('users', 19), pg_temp.seed_id('sns_support', 1), 'test-provider-1-user-0000019')
    RETURNING user_auth_accounts_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'user_auth_accounts', 19, user_auth_accounts_sequence_id FROM inserted;
-- sns_link / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO sns_link (vtuber_profiles_id, sns_icon, sns_link_label, sns_url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('sns_support', 12), 'YouTube', 'https://www.youtube.com/channel/UC1234567890')
    RETURNING sns_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'sns_link', 1, sns_link_sequence_id FROM inserted;
-- sns_link / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO sns_link (vtuber_profiles_id, sns_icon, sns_link_label, sns_url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('sns_support', 4), 'X（旧Twitter）', 'https://twitter.com/mirai_chan')
    RETURNING sns_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'sns_link', 2, sns_link_sequence_id FROM inserted;
-- sns_link / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO sns_link (vtuber_profiles_id, sns_icon, sns_link_label, sns_url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('sns_support', 2), 'TikTok', 'https://www.tiktok.com/@mirai_chan')
    RETURNING sns_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'sns_link', 3, sns_link_sequence_id FROM inserted;
-- sns_link / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO sns_link (vtuber_profiles_id, sns_icon, sns_link_label, sns_url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), NULL, 'Webサイト', 'https://www.mirai-chan.com')
    RETURNING sns_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'sns_link', 4, sns_link_sequence_id FROM inserted;
-- bbs_res / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO bbs_res (vtuber_profiles_id, user_id, res_text, res_datetime)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('users', 2), '応援しています！', '2025-12-20T14:30:00')
    RETURNING bbs_res_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'bbs_res', 1, bbs_res_sequence_id FROM inserted;
-- bbs_res / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO bbs_res (vtuber_profiles_id, user_id, res_text, res_datetime)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('users', 3), '配信楽しみにしてます♪', '2025-12-21T10:15:00')
    RETURNING bbs_res_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'bbs_res', 2, bbs_res_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 18), pg_temp.seed_id('vtuber_profiles', 1), 'create', '2025-11-01T10:00:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 1, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 2), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2025-12-10T14:20:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 2, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 3), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2025-12-20T11:15:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 4, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 4), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2025-12-28T15:45:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 5, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 5), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-01T09:30:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 6, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 6), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-02T12:00:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 7, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 7), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-03T16:20:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 8, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行19
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 8), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-04T10:45:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 9, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行20
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 9), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-05T14:15:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 10, page_author_sequence_id FROM inserted;
-- page_author / 各テーブル(コンテンツ(動的)):行21
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 10), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-02-06T18:30:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 11, page_author_sequence_id FROM inserted;
-- page_author / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 1), pg_temp.seed_id('vtuber_profiles', 1), 'update', '2026-12-30T00:00:00+09:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 12, page_author_sequence_id FROM inserted;
-- page_author / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO page_author (user_id, vtuber_profiles_id, operation_type, fix_datetime, report_count)
    VALUES (pg_temp.seed_id('users', 12), pg_temp.seed_id('vtuber_profiles', 2), 'update', '2026-12-30T00:00:00+09:00', 0)
    RETURNING page_author_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author', 13, page_author_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=eRsGyueVLvQ')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 1, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://youtu.be/NcP8Du0cBkU')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 2, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=41hv2tW5Lc4')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 3, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://youtu.be/Rhy0eVtudrI')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 4, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=Y-rmzh0PI3c')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 5, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://youtu.be/K0Ilt-cP-yM')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 6, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=u9lj-c29dxI')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 7, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行19
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/shorts/mCugN4-EO8w')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 8, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行20
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=_cMxraX_5RE')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 9, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行21
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/shorts/lck3aPO2dXg')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 10, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行22
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=Q0zri3tzbek')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 11, movie_link_sequence_id FROM inserted;
-- movie_link / 各テーブル(コンテンツ(動的)):行23
WITH inserted AS (
    INSERT INTO movie_link (vtuber_profiles_id, url)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'https://www.youtube.com/watch?v=DFs93KJHAHg')
    RETURNING movie_link_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'movie_link', 12, movie_link_sequence_id FROM inserted;
-- relation / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO relation (node_from, node_to, node_name)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('vtuber_profiles', 3), '憧れの先輩')
    RETURNING relation_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'relation', 1, relation_sequence_id FROM inserted;
-- relation / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO relation (node_from, node_to, node_name)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('vtuber_profiles', 4), 'コラボ仲間')
    RETURNING relation_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'relation', 2, relation_sequence_id FROM inserted;
-- relation / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO relation (node_from, node_to, node_name)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('vtuber_profiles', 5), '同期')
    RETURNING relation_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'relation', 3, relation_sequence_id FROM inserted;
-- relation / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO relation (node_from, node_to, node_name)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('vtuber_profiles', 6), 'ライバル')
    RETURNING relation_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'relation', 4, relation_sequence_id FROM inserted;
-- vtuber_profiles_lang / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO vtuber_profiles_lang (vtuber_profiles_id, lang, name, nickname, birthday_type, birthday_date, birthday_text, blood_type, height, weight, residence, mutter, catchphrase, favorite, dis_favorite, hobby, dream, messages, profile_detail)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('language', 2), '星空みらい', 'みらいちゃん', 'date', '2026-02-07', NULL, 'A型', '158cm', 'りんご3個分', '星の国', 'みんなと一緒に楽しい時間を過ごしたいな～！', '星空から届けるキラキラの笑顔！', 'ゲーム、歌、お絵かき', 'ホラー', 'イラスト制作', 'みんなに笑顔を届けたい', 'いつも応援ありがとうございます！', '### みらいちゃんについて

みらいちゃんは、スターライトプロダクション所属のVTuberです。ゲーム実況や歌ってみた、お絵かきなど、幅広いジャンルで活動しています。

**好きなこと**
- ゲーム
- 歌
- お絵かき

**嫌いなもの**
- ホラー

**趣味**
- イラスト制作

**キャッチフレーズ**
- 星空から届けるキラキラの笑顔！

**夢**
- みんなに笑顔を届けたい

**メッセージ**
- いつも応援ありがとうございます！

**ひとこと**
- みんなと一緒に楽しい時間を過ごしたいな～！

**活動歴**
- 2年

**活動ジャンル**
- ゲーム実況')
    RETURNING vtuber_profiles_lang_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'vtuber_profiles_lang', 1, vtuber_profiles_lang_sequence_id FROM inserted;
-- profile_tag / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO profile_tag (vtuber_profiles_id, tag)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('tag', 3))
    RETURNING profile_tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_tag', 1, profile_tag_sequence_id FROM inserted;
-- profile_tag / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO profile_tag (vtuber_profiles_id, tag)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('tag', 4))
    RETURNING profile_tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_tag', 2, profile_tag_sequence_id FROM inserted;
-- profile_tag / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO profile_tag (vtuber_profiles_id, tag)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('tag', 2))
    RETURNING profile_tag_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_tag', 3, profile_tag_sequence_id FROM inserted;
-- profile_activity / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO profile_activity (vtuber_profiles_id, activity)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 'ゲーム実況')
    RETURNING profile_activity_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_activity', 1, profile_activity_sequence_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 1, vtuber_profiles_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 2), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 2, vtuber_profiles_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 3), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 3, vtuber_profiles_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 4), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 4, vtuber_profiles_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 5), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 5, vtuber_profiles_id FROM inserted;
-- profile_view_stats / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO profile_view_stats (vtuber_profiles_id, total_views, last_aggregated_at)
    VALUES (pg_temp.seed_id('vtuber_profiles', 6), 0, NULL)
    RETURNING vtuber_profiles_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_view_stats', 6, vtuber_profiles_id FROM inserted;
-- profile_images / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO profile_images (vtuber_profiles_id, image_id, display_order)
    VALUES (pg_temp.seed_id('vtuber_profiles', 1), pg_temp.seed_id('images_contents', 1), 1)
    RETURNING profile_images_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_images', 1, profile_images_sequence_id FROM inserted;
-- profile_images / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO profile_images (vtuber_profiles_id, image_id, display_order)
    VALUES (pg_temp.seed_id('vtuber_profiles', 2), pg_temp.seed_id('images_contents', 2), 1)
    RETURNING profile_images_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'profile_images', 2, profile_images_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行12
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 8), NULL, NULL, 'mirai001')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 1, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行13
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 9), NULL, NULL, pg_temp.seed_id('users', 1)::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 2, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行14
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 10), NULL, NULL, pg_temp.seed_id('join_group', 3)::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 3, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行15
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 11), NULL, NULL, '2023-04-01T00:00:00+09:00')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 4, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行16
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 12), NULL, NULL, pg_temp.seed_id('activity_status', 1)::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 5, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行17
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 13), NULL, NULL, '#みらい配信')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 6, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行18
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 14), NULL, NULL, '#みらいアート')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 7, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行19
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 15), NULL, NULL, '#みらいR18アート')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 8, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行20
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 16), pg_temp.seed_id('language', 2), NULL, '星空みらい')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 9, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行21
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 17), pg_temp.seed_id('language', 2), NULL, 'みらいちゃん')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 10, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行22
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 18), pg_temp.seed_id('language', 2), NULL, 'date')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 11, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行23
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 19), pg_temp.seed_id('language', 2), NULL, '2026-02-07')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 12, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行24
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 21), pg_temp.seed_id('language', 2), NULL, 'A型')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 13, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行25
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 22), pg_temp.seed_id('language', 2), NULL, '158cm')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 14, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行26
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 23), pg_temp.seed_id('language', 2), NULL, 'りんご3個分')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 15, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行27
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 24), pg_temp.seed_id('language', 2), NULL, '星の国')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 16, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行28
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 1), pg_temp.seed_id('language', 2), NULL, 'よろしくお願いします！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 17, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行29
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 25), pg_temp.seed_id('language', 2), NULL, '星空から届けるキラキラの笑顔！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 18, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行30
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 6), pg_temp.seed_id('language', 2), NULL, '星空、甘いもの、ゲーム')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 19, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行31
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 26), pg_temp.seed_id('language', 2), NULL, 'ホラー')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 20, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行32
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 5), pg_temp.seed_id('language', 2), NULL, 'イラスト、ピアノ、料理')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 21, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行33
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 4), pg_temp.seed_id('language', 2), NULL, '大きなライブをすること、みんなを笑顔にすること')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 22, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行34
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 7), pg_temp.seed_id('language', 2), NULL, 'いつも見てくれてありがとう！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 23, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行35
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 27), pg_temp.seed_id('language', 2), NULL, '### みらいちゃんについて

みらいちゃんは、スターライトプロダクション所属のVTuberです。ゲーム実況や歌ってみた、お絵かきなど、幅広いジャンルで活動しています。

**好きなこと**
- ゲーム
- 歌
- お絵かき

**嫌いなもの**
- ホラー

**趣味**
- イラスト制作

**キャッチフレーズ**
- 星空から届けるキラキラの笑顔！

**夢**
- みんなに笑顔を届けたい

**メッセージ**
- いつも応援ありがとうございます！

**ひとこと**
- みんなと一緒に楽しい時間を過ごしたいな～！

**活動歴**
- 2年

**活動ジャンル**
- ゲーム実況')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 24, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行36
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 2), NULL, NULL, '["その他"]')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 25, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行37
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 3), NULL, NULL, jsonb_build_array(jsonb_build_object('tag_id', pg_temp.seed_id('tag', 3), 'label', 'ゲーム実況'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 4), 'label', '歌ってみた'))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 26, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行38
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 28), NULL, NULL, jsonb_build_array(jsonb_build_object('sns_link_id', pg_temp.seed_id('sns_link', 1), 'sns_icon', pg_temp.seed_id('sns_support', 12), 'sns_link_label', 'YouTube', 'sns_url', 'https://www.youtube.com/channel/UC1234567890'), jsonb_build_object('sns_link_id', pg_temp.seed_id('sns_link', 2), 'sns_icon', pg_temp.seed_id('sns_support', 4), 'sns_link_label', 'X（旧Twitter）', 'sns_url', 'https://twitter.com/mirai_chan'), jsonb_build_object('sns_link_id', pg_temp.seed_id('sns_link', 3), 'sns_icon', pg_temp.seed_id('sns_support', 2), 'sns_link_label', 'TikTok', 'sns_url', 'https://www.tiktok.com/@mirai_chan'), jsonb_build_object('sns_link_id', pg_temp.seed_id('sns_link', 4), 'sns_icon', NULL, 'sns_link_label', 'Webサイト', 'sns_url', 'https://www.mirai-chan.com'))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 27, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行39
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 1), pg_temp.seed_id('screen_element', 30), NULL, NULL, jsonb_build_array(jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 1), 'url', 'https://www.youtube.com/watch?v=eRsGyueVLvQ'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 2), 'url', 'https://youtu.be/NcP8Du0cBkU'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 3), 'url', 'https://www.youtube.com/watch?v=41hv2tW5Lc4'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 4), 'url', 'https://youtu.be/Rhy0eVtudrI'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 5), 'url', 'https://www.youtube.com/watch?v=Y-rmzh0PI3c'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 6), 'url', 'https://youtu.be/K0Ilt-cP-yM'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 7), 'url', 'https://www.youtube.com/watch?v=u9lj-c29dxI'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 8), 'url', 'https://www.youtube.com/shorts/mCugN4-EO8w'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 9), 'url', 'https://www.youtube.com/watch?v=_cMxraX_5RE'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 10), 'url', 'https://www.youtube.com/shorts/lck3aPO2dXg'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 11), 'url', 'https://www.youtube.com/watch?v=Q0zri3tzbek'), jsonb_build_object('movie_link_id', pg_temp.seed_id('movie_link', 12), 'url', 'https://www.youtube.com/watch?v=DFs93KJHAHg'))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 28, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行40
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 2), pg_temp.seed_id('screen_element', 1), pg_temp.seed_id('language', 2), 'よろしくお願いします！', '星のように輝く配信を目指してます！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 29, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行41
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 2), pg_temp.seed_id('screen_element', 2), NULL, '["その他"]', '["ゲーム実況","歌枠"]')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 30, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行42
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 4), pg_temp.seed_id('screen_element', 3), NULL, jsonb_build_array(jsonb_build_object('tag_id', pg_temp.seed_id('tag', 3), 'label', 'ゲーム実況'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 4), 'label', '歌ってみた'))::text, jsonb_build_array(jsonb_build_object('tag_id', pg_temp.seed_id('tag', 3), 'label', 'ゲーム実況'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 4), 'label', '歌ってみた'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 6), 'label', '雑談'))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 31, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行43
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 5), pg_temp.seed_id('screen_element', 2), NULL, '["ゲーム実況","歌枠"]', '["ゲーム実況"]')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 32, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行44
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 6), pg_temp.seed_id('screen_element', 4), pg_temp.seed_id('language', 2), '大きなライブをすること、みんなを笑顔にすること', 'みんなに笑顔を届けたい')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 33, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行45
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 7), pg_temp.seed_id('screen_element', 1), pg_temp.seed_id('language', 2), '星のように輝く配信を目指してます！', 'みんなと一緒に楽しい時間を過ごしたいな～！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 34, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行46
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 8), pg_temp.seed_id('screen_element', 5), pg_temp.seed_id('language', 2), 'イラスト、ピアノ、料理', 'イラスト制作')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 35, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行47
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 9), pg_temp.seed_id('screen_element', 6), pg_temp.seed_id('language', 2), '星空、甘いもの、ゲーム', 'ゲーム、歌、お絵かき')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 36, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行48
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 10), pg_temp.seed_id('screen_element', 3), NULL, jsonb_build_array(jsonb_build_object('tag_id', pg_temp.seed_id('tag', 3), 'label', 'ゲーム実況'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 4), 'label', '歌ってみた'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 6), 'label', '雑談'))::text, jsonb_build_array(jsonb_build_object('tag_id', pg_temp.seed_id('tag', 2), 'label', 'お絵描き'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 3), 'label', 'ゲーム実況'), jsonb_build_object('tag_id', pg_temp.seed_id('tag', 4), 'label', '歌ってみた'))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 37, page_author_details_sequence_id FROM inserted;
-- page_author_details / 各テーブル(コンテンツ(動的)):行49
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 11), pg_temp.seed_id('screen_element', 7), pg_temp.seed_id('language', 2), 'いつも見てくれてありがとう！', 'いつも応援ありがとうございます！')
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 38, page_author_details_sequence_id FROM inserted;
-- page_author_details / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 12), pg_temp.seed_id('screen_element', 29), NULL, NULL, jsonb_build_array(jsonb_build_object('image_id', pg_temp.seed_id('images_contents', 1), 'display_order', 1))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 39, page_author_details_sequence_id FROM inserted;
-- page_author_details / 開発用追加: Figma画像とその追加履歴
WITH inserted AS (
    INSERT INTO page_author_details (page_author_id, fix_item, language_id, fix_before, fix_after)
    VALUES (pg_temp.seed_id('page_author', 13), pg_temp.seed_id('screen_element', 29), NULL, NULL, jsonb_build_array(jsonb_build_object('image_id', pg_temp.seed_id('images_contents', 2), 'display_order', 1))::text)
    RETURNING page_author_details_sequence_id
)
INSERT INTO pg_temp.seed_id_map SELECT 'page_author_details', 40, page_author_details_sequence_id FROM inserted;
-- 明示投入した公開ユーザーIDと自動採番の衝突を防ぐ。シーケンスは巻き戻さない。
SELECT setval('users_id_seq', GREATEST((SELECT last_value FROM users_id_seq),
    (SELECT MAX(substring(user_id FROM 2)::bigint) FROM users WHERE user_id ~ '^u[0-9]{7}$')), true);
COMMIT;
