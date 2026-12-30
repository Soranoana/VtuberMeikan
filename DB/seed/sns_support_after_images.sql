-- PostgreSQLの一時表から通常表へはFKを張れないため、画像の実在・有効性はSNS投入前のチェックで検証する。
-- 画像準備後の初回投入専用。V001〜V008適用後に同一セッションで実行する。
-- 事前に次の一時テーブルを作成し、12件すべてに実在する画像IDを設定する。
-- CREATE TEMP TABLE sns_icon_mapping (
--   sns_name_physical_name varchar(32) PRIMARY KEY,
--   image_id integer NOT NULL
-- );
-- 本ファイルは一時テーブル作成・架空の画像投入を自動では行わない。
BEGIN;
DO $$
BEGIN
    IF to_regclass('pg_temp.sns_icon_mapping') IS NULL THEN
        RAISE EXCEPTION 'SNS12件の画像を準備し、同一セッションに一時テーブルsns_icon_mappingを設定してください';
    END IF;
    IF EXISTS (
        SELECT 1 FROM (VALUES
            ('google'),
            ('tiktok'),
            ('twitch'),
            ('x'),
            ('facebook'),
            ('line'),
            ('discord'),
            ('steam'),
            ('instagram'),
            ('twicas'),
            ('niconico'),
            ('youtube')
        ) AS expected(name)
        LEFT JOIN pg_temp.sns_icon_mapping m ON m.sns_name_physical_name = expected.name
        LEFT JOIN images_system i ON i.images_system_sequence_id = m.image_id AND NOT i.soft_delete_flag
        WHERE i.images_system_sequence_id IS NULL
    ) THEN
        RAISE EXCEPTION 'SNS12件の有効な画像参照が揃っていません';
    END IF;
END;
$$;
-- DATA BEGIN
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('google', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'google'), TRUE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('tiktok', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'tiktok'), FALSE, TRUE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('twitch', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'twitch'), FALSE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('x', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'x'), FALSE, TRUE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('facebook', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'facebook'), FALSE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('line', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'line'), FALSE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('discord', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'discord'), FALSE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('steam', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'steam'), FALSE, FALSE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('instagram', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'instagram'), FALSE, TRUE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('twicas', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'twicas'), FALSE, TRUE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('niconico', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'niconico'), FALSE, TRUE);
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link) VALUES
    ('youtube', (SELECT image_id FROM pg_temp.sns_icon_mapping WHERE sns_name_physical_name = 'youtube'), FALSE, TRUE);
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'google'), 'google', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'tiktok'), 'tiktok', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twitch'), 'twitch', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'x'), 'x', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'facebook'), 'facebook', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'line'), 'line', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'discord'), 'discord', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'steam'), 'steam', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'instagram'), 'instagram', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twicas'), 'twicas', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'niconico'), 'niconico', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'youtube'), 'youtube', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'google'), 'Google', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'tiktok'), 'TikTok', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twitch'), 'Twitch', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'x'), 'X', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'facebook'), 'Facebook', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'line'), 'LINE', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'discord'), 'Discord', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'steam'), 'Steam', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'instagram'), 'Instagram', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'twicas'), 'ツイキャス', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'niconico'), 'ニコニコ', 'sns_support');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT sns_support_sequence_id FROM sns_support WHERE sns_name_physical_name = 'youtube'), 'YouTube', 'sns_support');
COMMIT;
