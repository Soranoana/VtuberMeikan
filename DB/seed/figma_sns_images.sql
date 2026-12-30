-- PostgreSQLの一時表から通常表へはFKを張れないため、画像の実在・有効性はSNS投入前のチェックで検証する。
-- psql専用。V001〜V008適用後、画像を配置してから初回のみ実行する。
-- system_bucket は構築環境の値を -v system_bucket=... で渡す。
\set ON_ERROR_STOP on
\if :{?system_bucket}
\else
\echo 'system_bucket を指定してください。'
\quit 1
\endif
BEGIN;
CREATE TEMP TABLE sns_icon_mapping (
    sns_name_physical_name varchar(32) PRIMARY KEY,
    image_id integer NOT NULL
);
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/google.svg', 'image/svg+xml', 20, 20, 1115, 'google')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'google', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/tiktok.svg', 'image/svg+xml', 24, 24, 439, 'tiktok')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'tiktok', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/twitch.svg', 'image/svg+xml', 24, 24, 308, 'twitch')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'twitch', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/x.svg', 'image/svg+xml', 24, 24, 279, 'x')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'x', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/facebook.svg', 'image/svg+xml', 24, 24, 412, 'facebook')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'facebook', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/line.svg', 'image/svg+xml', 24, 24, 372, 'line')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'line', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/discord.svg', 'image/svg+xml', 24, 24, 1208, 'discord')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'discord', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/steam.svg', 'image/svg+xml', 24, 24, 1053, 'steam')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'steam', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/instagram.svg', 'image/svg+xml', 24, 24, 1446, 'instagram')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'instagram', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/twicas.svg', 'image/svg+xml', 24, 24, 421, 'twicas')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'twicas', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/niconico.svg', 'image/svg+xml', 24, 24, 390, 'niconico')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'niconico', images_system_sequence_id FROM image;
WITH image AS (
    INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type, width, height, file_size, alt_text)
    VALUES (:'system_bucket', 'system/sns/youtube.svg', 'image/svg+xml', 24, 24, 474, 'youtube')
    RETURNING images_system_sequence_id
)
INSERT INTO pg_temp.sns_icon_mapping SELECT 'youtube', images_system_sequence_id FROM image;
COMMIT;
-- 同一接続でSNS本体と文言を登録する。
\ir sns_support_after_images.sql
