-- =====================================================================
-- V001__init_enum_types.sql
-- ENUM型の定義
-- =====================================================================

CREATE TYPE likes_type_enum AS ENUM ('profile', 'edit');

-- Excel「enum定義」を基準とする。表示文言はscreen_wordで
-- 言語 × 参照先テーブル × 対象IDの組み合わせとして管理する。
CREATE TYPE message_type_enum AS ENUM (
    'badge',
    'activity_status',
    'sns_support',
    'report_reason',
    'theme',
    'user_role',
    'delete_request_reason',
    'screen_element',
    'language'
);

-- 活動状態をプロフィール用と所属用に分ける。
CREATE TYPE activity_target_enum AS ENUM ('vtuber', 'join_group');
