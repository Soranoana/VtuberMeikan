-- =====================================================================
-- V005__init_indexes.sql
-- インデックス作成
--
-- PKおよびUNIQUE制約（V002/V004で作成済み）にはPostgreSQLが自動で
-- インデックスを作成するため、ここには含めない。
-- =====================================================================

-- vtuber_profiles
CREATE INDEX idx_vtuber_profiles_user_id        ON vtuber_profiles (user_id);
CREATE INDEX idx_vtuber_profiles_join_group      ON vtuber_profiles (join_group);
CREATE INDEX idx_vtuber_profiles_activity_status ON vtuber_profiles (activity_status);

-- sns_link
CREATE INDEX idx_sns_link_profile ON sns_link (vtuber_profiles_id);

-- bbs_res
CREATE INDEX idx_bbs_res_profile  ON bbs_res (vtuber_profiles_id);
CREATE INDEX idx_bbs_res_user     ON bbs_res (user_id);
CREATE INDEX idx_bbs_res_datetime ON bbs_res (res_datetime DESC); -- 投稿日時降順ソート

-- page_author
CREATE INDEX idx_page_author_profile ON page_author (vtuber_profiles_id);
CREATE INDEX idx_page_author_user    ON page_author (user_id);

-- movie_link
CREATE INDEX idx_movie_link_profile ON movie_link (vtuber_profiles_id);

-- profile_report
CREATE INDEX idx_profile_report_profile ON profile_report (vtuber_profiles_id);
CREATE INDEX idx_profile_report_user    ON profile_report (user_id);

-- likes（対象別の検索用。利用者と各対象IDの複合UNIQUEはV004で作成済み）
CREATE INDEX idx_likes_target_profile ON likes (likes_target_profile);
CREATE INDEX idx_likes_target_edit ON likes (likes_target_edit);

-- screen_word（言語×文言種別×message_idの検索は、V002で追加した複合UNIQUE制約
-- uq_screen_word_lang_type_message の自動インデックスでカバーされるため、
-- 重複する非UNIQUEインデックスはここでは作成しない）

-- images_contents
CREATE INDEX idx_images_contents_user ON images_contents (user_id);

-- プロフィール別の表示順検索は複合UNIQUEを利用。画像側からの参照検索用。
CREATE INDEX idx_profile_images_image ON profile_images (image_id);

-- ユーザーに関連付いたログイン方法の検索
CREATE INDEX idx_user_auth_accounts_user ON user_auth_accounts (user_id);

-- 申請中の重複のみ禁止。却下後の再申請・別利用者の申請は可能。
-- 論理削除フラグだけでこの制約を回避しない。
CREATE UNIQUE INDEX uq_profile_delete_requests_pending
    ON profile_delete_requests (user_id, vtuber_profiles_id) WHERE status = 'pending';
-- プロフィール単位の履歴検索・申請中行の一括承認
CREATE INDEX idx_profile_delete_requests_profile_status ON profile_delete_requests (vtuber_profiles_id, status);
CREATE INDEX idx_profile_delete_requests_reason ON profile_delete_requests (delete_request_reason_id);
CREATE INDEX idx_profile_delete_requests_reviewer ON profile_delete_requests (reviewed_by);

-- 全言語共通のNULLも同一本体・同一項目で1件のみ。論理削除済み行も一意制約に含む。
CREATE UNIQUE INDEX uq_page_author_details_common
    ON page_author_details (page_author_id, fix_item) WHERE language_id IS NULL;
CREATE UNIQUE INDEX uq_page_author_details_language
    ON page_author_details (page_author_id, fix_item, language_id) WHERE language_id IS NOT NULL;
CREATE INDEX idx_page_author_details_parent ON page_author_details (page_author_id);
CREATE INDEX idx_page_author_details_item ON page_author_details (fix_item);
CREATE INDEX idx_page_author_details_language ON page_author_details (language_id);

-- プロフィールからの検索は複合UNIQUEの先頭列を利用。バッジからの逆引き用。
CREATE INDEX idx_profile_badges_badge ON profile_badges (badge_id);
