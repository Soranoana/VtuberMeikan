-- =====================================================================
-- V007__init_master_data.sql
-- マスタデータ初期投入
--
-- 【注意】
-- - images_system の gcs_bucket / gcs_object_name はプレースホルダーです。
--   実際のアイコン画像をCloud Storageにアップロードした後、正しいパスに
--   書き換えてください。
-- - screen_word の display_message はサンプルです。文言が固まったら
--   実際の表示テキストに置き換えてください。
-- - IDは自動採番のため、他レコードを参照する箇所はすべて物理名からの
--   サブクエリで解決しており、投入順に依存しません。
-- =====================================================================

-- --------------------------------------------------------------
-- activity_status（活動状態）
-- --------------------------------------------------------------
INSERT INTO activity_status (activity_status_physical_name, target) VALUES
    ('ready', 'vtuber'),
    ('active', 'vtuber'),
    ('graduete', 'vtuber'),
    ('other', 'vtuber'),
    ('deactive', 'vtuber'),
    ('g_ready', 'join_group'),
    ('g_active', 'join_group'),
    ('g_break', 'join_group'),
    ('g_other', 'join_group');

-- --------------------------------------------------------------
-- badge（バッジ）
-- --------------------------------------------------------------
INSERT INTO badge (badge_physical_name) VALUES
    ('most_watch'),
    ('newcomer'),
    ('recently_update');

-- --------------------------------------------------------------
-- priority（優先度）
-- --------------------------------------------------------------
INSERT INTO priority (priority_physical_name, priority_logical_name) VALUES
    ('high', '最優先'),
    ('normal', '通常'),
    ('low', '優先度低');

-- --------------------------------------------------------------
-- response_status（対応状況）
-- --------------------------------------------------------------
INSERT INTO response_status (response_status_physical_name, response_status_logical_name) VALUES
    ('pending', '未対応'),  -- ※varchar(8)制限のため短縮
    ('working', '対応中'),  -- ※varchar(8)制限のため短縮
    ('done', '対応済み');

-- --------------------------------------------------------------
-- report_reason（通報理由）
-- --------------------------------------------------------------
INSERT INTO report_reason (report_reason_physical_name) VALUES
    ('inappropriate'), -- ※varchar(16)制限のため短縮
    ('copyright'),
    ('spam'),
    ('other');

-- --------------------------------------------------------------
-- theme（画面テーマ） ※usersのdisp_themeデフォルトが参照する'default'を含む
-- --------------------------------------------------------------
INSERT INTO theme (theme_physical_name) VALUES
    ('default'),
    ('darkmode'),
    ('heisei_profile'),
    ('heisei_zenryaku');

-- --------------------------------------------------------------
-- user_role（ユーザー権限）
-- --------------------------------------------------------------
INSERT INTO user_role (user_role_physical_name) VALUES
    ('admin'),
    ('vtuber'),
    ('general');

-- --------------------------------------------------------------
-- language（表示言語） ※usersのlanguageデフォルトが参照する'japan'を含む
-- 'dev' は開発中の内部利用および将来的な検証環境専用の物理名確認用
-- --------------------------------------------------------------
INSERT INTO language (language_physical_name, enable) VALUES
    ('dev', TRUE),
    ('japan', TRUE);

-- --------------------------------------------------------------
-- images_system（画像(システム管理)） ※sns_support.image_idがNOT NULLで参照するため先に投入
-- 【要置き換え】実際のアイコン画像のパスに差し替えること
-- --------------------------------------------------------------
INSERT INTO images_system (gcs_bucket, gcs_object_name, content_type) VALUES
    ('vtubermeikan-system-images', 'sns_icons/google.svg', 'image/svg+xml'),
    ('vtubermeikan-system-images', 'sns_icons/x.svg', 'image/svg+xml'),
    ('vtubermeikan-system-images', 'sns_icons/youtube.svg', 'image/svg+xml');

-- --------------------------------------------------------------
-- sns_support（サポートするSNS）
-- --------------------------------------------------------------
INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link)
SELECT 'google', images_system_sequence_id, TRUE, FALSE
FROM images_system WHERE gcs_object_name = 'sns_icons/google.svg';

INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link)
SELECT 'x_twitter', images_system_sequence_id, FALSE, TRUE
FROM images_system WHERE gcs_object_name = 'sns_icons/x.svg';

INSERT INTO sns_support (sns_name_physical_name, image_id, use_login_service, use_sns_link)
SELECT 'youtube', images_system_sequence_id, FALSE, TRUE
FROM images_system WHERE gcs_object_name = 'sns_icons/youtube.svg';

-- --------------------------------------------------------------
-- screen_word（画面文言） ※'japan'言語での各マスタ論理名サンプル
-- message_id_table によって、message_id は各マスタの
-- *_sequence_id を格納する（ポリモーフィック参照）
-- --------------------------------------------------------------
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table)
SELECT
    (SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'),
    badge_sequence_id,
    CASE badge_physical_name
        WHEN 'most_watch' THEN 'よく見られているVtuber'
        WHEN 'newcomer' THEN '新人Vtuber'
        WHEN 'recently_update' THEN '最近更新されたVtuber'
    END,
    'badge'
FROM badge;

-- Excelの9状態・dev/japanの表示文言18件。既存の物理名をそのまま使用する。
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table)
SELECT l.language_sequence_id, a.activity_status_sequence_id,
       CASE WHEN l.language_physical_name = 'dev' THEN v.name ELSE v.label END,
       'activity_status'
FROM (VALUES
    ('ready', '活動開始前(VTuber準備中)'),
    ('active', '活動中'),
    ('graduete', '卒業済み'),
    ('other', 'その他'),
    ('deactive', '休止中'),
    ('g_ready', '活動開始前'),
    ('g_active', '活動中'),
    ('g_break', '解散'),
    ('g_other', 'その他')
) AS v(name, label)
JOIN activity_status a ON a.activity_status_physical_name = v.name
CROSS JOIN language l
WHERE l.language_physical_name IN ('dev', 'japan');

-- 編集履歴の修正項目。キーはscreen_element.message_id（varchar(16)）に保持する。
INSERT INTO screen_element (message_id) VALUES
    ('mutter'), ('activity'), ('tag'), ('dream'), ('hobby'), ('favorite'), ('messages');

-- 実際の採番IDを参照して登録する。ExcelのID見本とは投入件数が異なるため、
-- 表示文言の参照は言語・参照先・message_idで解決する。履歴明細のfix_itemはscreen_element.message_idから実IDを解決する。
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table)
SELECT l.language_sequence_id, e.screen_element_sequence_id,
       CASE WHEN l.language_physical_name = 'dev' THEN v.message_id ELSE v.label END,
       'screen_element'
FROM (VALUES
    ('mutter', 'ひとこと'), ('activity', '活動ジャンル'), ('tag', 'タグ'),
    ('dream', '将来の夢'), ('hobby', '趣味・特技'), ('favorite', '好きなもの'),
    ('messages', 'メッセージ')
) AS v(message_id, label)
JOIN screen_element e ON e.message_id = v.message_id
CROSS JOIN language l
WHERE l.language_physical_name IN ('dev', 'japan');

-- 削除申請理由と表示文言（Excelの7選択肢・2言語。参照は実際の採番IDを解決）
INSERT INTO delete_request_reason (delete_request_reason_physical_name) VALUES
    ('from_himself'),
    ('deactive'),
    ('serious_mistake'),
    ('privacy_pii'),
    ('rights'),
    ('duplicate'),
    ('other');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table)
SELECT l.language_sequence_id, r.delete_request_reason_sequence_id, v.label, 'delete_request_reason'
FROM (VALUES
    ('dev', 'from_himself', 'from_himself'),
    ('dev', 'deactive', 'deactive'),
    ('dev', 'serious_mistake', 'serious_mistake'),
    ('dev', 'privacy_pii', 'privacy_pii'),
    ('dev', 'rights', 'rights'),
    ('dev', 'duplicate', 'duplicate'),
    ('dev', 'other', 'other'),
    ('japan', 'from_himself', '本人からの申請'),
    ('japan', 'deactive', '活動終了・引退'),
    ('japan', 'serious_mistake', '掲載情報の重大な誤り'),
    ('japan', 'privacy_pii', 'プライバシー・個人情報に関する問題'),
    ('japan', 'rights', '著作権・肖像権の問題'),
    ('japan', 'duplicate', '重複ページの存在'),
    ('japan', 'other', 'その他')
) AS v(language_name, reason_name, label)
JOIN language l ON l.language_physical_name = v.language_name
JOIN delete_request_reason r ON r.delete_request_reason_physical_name = v.reason_name;

-- 編集可能項目を追加（既存7キーを維持）。明細はscreen_elementの実IDを参照する。
INSERT INTO screen_element (message_id) VALUES
    ('profile_url_id'),
    ('profile_user_id'),
    ('join_group'),
    ('debut_date'),
    ('activity_status'),
    ('stream_tag'),
    ('fanart_tag'),
    ('r18_fanart_tag'),
    ('name'),
    ('nickname'),
    ('birthday_type'),
    ('birthday_date'),
    ('birthday_text'),
    ('blood_type'),
    ('height'),
    ('weight'),
    ('residence'),
    ('catchphrase'),
    ('dis_favorite'),
    ('profile_detail'),
    ('sns_links'),
    ('profile_images'),
    ('movie_links');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table)
SELECT l.language_sequence_id, e.screen_element_sequence_id,
       CASE WHEN l.language_physical_name = 'dev' THEN v.message_id ELSE v.label END,
       'screen_element'
FROM (VALUES
    ('profile_url_id', 'プロフィールURL用ID'),
    ('profile_user_id', '紐付けユーザー'),
    ('join_group', '所属'),
    ('debut_date', 'デビュー日'),
    ('activity_status', '活動状態'),
    ('stream_tag', '配信タグ'),
    ('fanart_tag', 'ファンアートタグ'),
    ('r18_fanart_tag', 'R18ファンアートタグ'),
    ('name', '名前'),
    ('nickname', 'ニックネーム'),
    ('birthday_type', '誕生日の入力形式'),
    ('birthday_date', '誕生日（日付）'),
    ('birthday_text', '誕生日（自由記入）'),
    ('blood_type', '血液型'),
    ('height', '身長'),
    ('weight', '体重'),
    ('residence', '出身・居住地'),
    ('catchphrase', 'キャッチフレーズ'),
    ('dis_favorite', '嫌いなもの'),
    ('profile_detail', '詳細プロフィール'),
    ('sns_links', 'SNSリンク'),
    ('profile_images', 'プロフィール画像'),
    ('movie_links', '動画リンク')
) AS v(message_id, label)
JOIN screen_element e ON e.message_id = v.message_id
CROSS JOIN language l
WHERE l.language_physical_name IN ('dev', 'japan');
