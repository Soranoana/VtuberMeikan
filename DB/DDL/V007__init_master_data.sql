-- Excel DB設計.xlsx のマスターを正本として生成（2026-12-30）。
-- 新規DBへの初回投入用。ID見本を固定せず物理名から実IDを解決する。
-- SNSとその文言は画像準備後に DB/seed/sns_support_after_images.sql で投入。
-- 架空の画像パス・画像レコードは投入しない。

INSERT INTO badge (badge_physical_name) VALUES
    ('most_watch'),
    ('newcomer'),
    ('recently_update');

INSERT INTO activity_status (activity_status_physical_name, target) VALUES
    ('ready', 'vtuber'),
    ('active', 'vtuber'),
    ('graduate', 'vtuber'),
    ('other', 'vtuber'),
    ('deactive', 'vtuber'),
    ('g_ready', 'join_group'),
    ('g_active', 'join_group'),
    ('g_break', 'join_group'),
    ('g_other', 'join_group');

INSERT INTO priority (priority_physical_name, priority_logical_name) VALUES
    ('high', '高'),
    ('mid', '中'),
    ('low', '低');

INSERT INTO response_status (response_status_physical_name, response_status_logical_name) VALUES
    ('not_yet', '未対応'),
    ('doing', '対応中'),
    ('done', '対応済'),
    ('pendding', '保留'),
    ('do_not', '不要');

INSERT INTO language (language_physical_name, language_image, enable) VALUES
    ('dev', NULL, TRUE),
    ('japan', NULL, TRUE);

INSERT INTO report_reason (report_reason_physical_name) VALUES
    ('not_appropriate'),
    ('spam'),
    ('incorrect'),
    ('rights'),
    ('not_him'),
    ('other');

INSERT INTO theme (theme_physical_name) VALUES
    ('default'),
    ('darkmode'),
    ('heisei_profile'),
    ('heisei_zenryaku');

INSERT INTO user_role (user_role_physical_name) VALUES
    ('no_login'),
    ('vtuber'),
    ('vt_ban'),
    ('common'),
    ('com_ban'),
    ('admin'),
    ('admin_ai'),
    ('dev');

INSERT INTO screen_element (message_id) VALUES
    ('mutter'),
    ('activity'),
    ('tag'),
    ('dream'),
    ('hobby'),
    ('favorite'),
    ('messages'),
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

INSERT INTO delete_request_reason (delete_request_reason_physical_name) VALUES
    ('from_himself'),
    ('deactive'),
    ('serious_mistake'),
    ('privacy_pii'),
    ('rights'),
    ('duplicate'),
    ('other');

INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'most_watch'), 'most_watch', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'newcomer'), 'newcomer', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'recently_update'), 'recently_update', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'most_watch'), 'よく見られているVtuber', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'newcomer'), '新人Vtuber', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT badge_sequence_id FROM badge WHERE badge_physical_name = 'recently_update'), '最近更新されたVtuber', 'badge');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'ready'), 'ready', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'active'), 'active', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'graduate'), 'graduate', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'other'), 'other', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'deactive'), 'deactive', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_ready'), 'g_ready', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_active'), 'g_active', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_break'), 'g_break', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_other'), 'g_other', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'ready'), '活動開始前(VTuber準備中)', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'active'), '活動中', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'graduate'), '卒業済み', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'other'), 'その他', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'deactive'), '休止中', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_ready'), '活動開始前', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_active'), '活動中', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_break'), '解散', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT activity_status_sequence_id FROM activity_status WHERE activity_status_physical_name = 'g_other'), 'その他', 'activity_status');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_appropriate'), 'not_appropriate', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'spam'), 'spam', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'incorrect'), 'incorrect', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'rights'), 'rights', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_him'), 'not_him', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'other'), 'other', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_appropriate'), '不適切な内容', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'spam'), 'スパム', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'incorrect'), '誤った情報', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'rights'), '著作権・権利侵害', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'not_him'), 'なりすまし', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT report_reason_sequence_id FROM report_reason WHERE report_reason_physical_name = 'other'), 'その他', 'report_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'default'), 'default', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'darkmode'), 'darkmode', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_profile'), 'heisei_profile', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_zenryaku'), 'heisei_zenryaku', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'default'), 'ライトモード', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'darkmode'), 'ダークモード', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_profile'), 'プロフィール帳（平成風）', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT theme_sequence_id FROM theme WHERE theme_physical_name = 'heisei_zenryaku'), '前略プロフィール風', 'theme');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'no_login'), 'no_login', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vtuber'), 'vtuber', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vt_ban'), 'vt_ban', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'common'), 'common', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'com_ban'), 'com_ban', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin'), 'admin', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin_ai'), 'admin_ai', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'dev'), 'dev', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'no_login'), '未ログイン', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vtuber'), '承認済みVTuber', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'vt_ban'), '承認済みVtuber(BAN済み)', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'common'), '一般', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'com_ban'), '一般(BAN済み)', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin'), '管理者', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'admin_ai'), '管理者(AI)', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT user_role_sequence_id FROM user_role WHERE user_role_physical_name = 'dev'), '開発者', 'user_role');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'from_himself'), 'from_himself', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'deactive'), 'deactive', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'serious_mistake'), 'serious_mistake', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'privacy_pii'), 'privacy_pii', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'rights'), 'rights', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'duplicate'), 'duplicate', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'other'), 'other', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'from_himself'), '本人からの申請', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'deactive'), '活動終了・引退', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'serious_mistake'), '掲載情報の重大な誤り', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'privacy_pii'), 'プライバシー・個人情報に関する問題', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'rights'), '著作権・肖像権の問題', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'duplicate'), '重複ページの存在', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT delete_request_reason_sequence_id FROM delete_request_reason WHERE delete_request_reason_physical_name = 'other'), 'その他', 'delete_request_reason');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'mutter'), 'mutter', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity'), 'activity', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'tag'), 'tag', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dream'), 'dream', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'hobby'), 'hobby', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'favorite'), 'favorite', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'messages'), 'messages', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'mutter'), 'ひとこと', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity'), '活動ジャンル', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'tag'), 'タグ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dream'), '将来の夢', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'hobby'), '趣味・特技', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'favorite'), '好きなもの', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'messages'), 'メッセージ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_url_id'), 'profile_url_id', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_user_id'), 'profile_user_id', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'join_group'), 'join_group', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'debut_date'), 'debut_date', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity_status'), 'activity_status', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'stream_tag'), 'stream_tag', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'fanart_tag'), 'fanart_tag', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'r18_fanart_tag'), 'r18_fanart_tag', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'name'), 'name', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'nickname'), 'nickname', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_type'), 'birthday_type', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_date'), 'birthday_date', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_text'), 'birthday_text', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'blood_type'), 'blood_type', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'height'), 'height', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'weight'), 'weight', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'residence'), 'residence', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'catchphrase'), 'catchphrase', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dis_favorite'), 'dis_favorite', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_detail'), 'profile_detail', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'sns_links'), 'sns_links', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_images'), 'profile_images', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'dev'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'movie_links'), 'movie_links', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_url_id'), 'プロフィールURL用ID', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_user_id'), '紐付けユーザー', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'join_group'), '所属', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'debut_date'), 'デビュー日', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'activity_status'), '活動状態', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'stream_tag'), '配信タグ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'fanart_tag'), 'ファンアートタグ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'r18_fanart_tag'), 'R18ファンアートタグ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'name'), '名前', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'nickname'), 'ニックネーム', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_type'), '誕生日の入力形式', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_date'), '誕生日（日付）', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'birthday_text'), '誕生日（自由記入）', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'blood_type'), '血液型', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'height'), '身長', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'weight'), '体重', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'residence'), '出身・居住地', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'catchphrase'), 'キャッチフレーズ', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'dis_favorite'), '嫌いなもの', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_detail'), '詳細プロフィール', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'sns_links'), 'SNSリンク', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'profile_images'), 'プロフィール画像', 'screen_element');
INSERT INTO screen_word (language_physical_name, message_id, display_message, message_id_table) VALUES
    ((SELECT language_sequence_id FROM language WHERE language_physical_name = 'japan'), (SELECT screen_element_sequence_id FROM screen_element WHERE message_id = 'movie_links'), '動画リンク', 'screen_element');
