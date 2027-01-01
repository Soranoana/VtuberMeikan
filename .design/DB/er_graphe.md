# 関連図（現行設計）

旧UUID設計を整数IDの現行設計へ更新（2027-01-01）。主キー・外部キーのみを表示する。全カラム・制約は[DB設計](DB設計.md)を参照。

```mermaid
erDiagram
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK "VtuberプロフィールID"
        integer user_id FK "ユーザーID"
        integer join_group FK "所属"
        integer activity_status FK "活動状態"
    }
    join_group {
        serial join_group_sequence_id PK "所属ID"
        integer operation_status FK "運営状態"
    }
    tag {
        serial tag_sequence_id PK "タグID"
    }
    badge {
        serial badge_sequence_id PK "バッジID"
    }
    activity_status {
        serial activity_status_sequence_id PK "活動状態ID"
    }
    sns_link {
        serial sns_link_sequence_id PK "SNSリンクID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer sns_icon FK "SNSアイコン"
    }
    bbs_res {
        serial bbs_res_sequence_id PK "BBSID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer user_id FK "ユーザーID"
    }
    page_author {
        serial page_author_sequence_id PK "ページ編集者ID"
        integer user_id FK "ユーザーID"
        integer vtuber_profiles_id FK "VプロフィールID"
    }
    contact {
        serial contact_sequence_id PK "問い合わせID"
        integer priority_physical_name FK "優先度(物理名)"
        integer response_status_physical_name FK "対応状況(物理名)"
    }
    priority {
        serial priority_sequence_id PK "優先度ID"
    }
    response_status {
        serial response_status_sequence_id PK "対応状況ID"
    }
    language {
        serial language_sequence_id PK "表示言語ID"
        integer language_image FK "言語画像"
    }
    screen_word {
        serial screen_word_sequence_id PK "画面文言ID"
        integer language_physical_name FK "表示言語(物理名)"
    }
    sns_support {
        serial sns_support_sequence_id PK "サポートするSNSID"
        integer image_id FK "画像ID"
    }
    profile_report {
        serial profile_report_sequence_id PK "プロフィール通報ID"
        integer user_id FK "ユーザーID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer report_reason_physical_name FK "通報理由(物理名)"
    }
    page_author_reports {
        serial page_author_reports_sequence_id PK "編集履歴通報ID"
        integer user_id FK "ユーザーID"
        integer page_author_id FK "編集履歴ID"
        integer report_reason_physical_name FK "通報理由(物理名)"
    }
    report_reason {
        serial report_reason_sequence_id PK "通報理由ID"
    }
    users {
        serial users_sequence_id PK "ユーザーID"
        integer user_role_physical_name FK "ユーザー権限(物理名)"
        integer disp_theme FK "画面テーマ"
        integer language FK "表示言語"
    }
    theme {
        serial theme_sequence_id PK "画面テーマID"
    }
    user_role {
        serial user_role_sequence_id PK "ユーザー権限ID"
    }
    images_contents {
        serial images_contents_sequence_id PK "画像(ユーザー投稿)ID"
        integer user_id FK "ユーザーID"
    }
    images_system {
        serial images_system_sequence_id PK "画像(システム管理)ID"
    }
    screen_element {
        serial screen_element_sequence_id PK "画面要素ID"
    }
    likes {
        serial likes_sequence_id PK "いいねID"
        integer likes_do_user FK "いいねした人"
        integer likes_target_profile FK "対象プロフィールID"
        integer likes_target_edit FK "対象編集履歴ID"
    }
    movie_link {
        serial movie_link_sequence_id PK "動画リンクID"
        integer vtuber_profiles_id FK "VプロフィールID"
    }
    relation {
        serial relation_sequence_id PK "関係値ID"
        integer node_from FK "ノード元"
        integer node_to FK "ノード先"
    }
    vtuber_profiles_lang {
        serial vtuber_profiles_lang_sequence_id PK "Vtuberプロフィール(各言語)ID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer lang FK "言語"
    }
    profile_tag {
        serial profile_tag_sequence_id PK "プロフィールのタグID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer tag FK "タグ名"
    }
    profile_activity {
        serial profile_activity_sequence_id PK "プロフィールの活動ジャンルID"
        integer vtuber_profiles_id FK "VプロフィールID"
    }
    delete_request_reason {
        serial delete_request_reason_sequence_id PK "削除申請理由ID"
    }
    profile_view_stats {
        integer vtuber_profiles_id PK, FK "VプロフィールID"
    }
    profile_images {
        serial profile_images_sequence_id PK "プロフィール画像ID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer image_id FK "画像ID"
    }
    user_auth_accounts {
        serial user_auth_accounts_sequence_id PK "外部認証アカウントID"
        integer user_id FK "ユーザーID"
        integer login_service_id FK "ログインサービスID"
    }
    profile_delete_requests {
        serial profile_delete_requests_sequence_id PK "削除申請ID"
        integer vtuber_profiles_id FK "対象プロフィールID"
        integer user_id FK "申請者ユーザーID"
        integer delete_request_reason_id FK "削除申請理由ID"
        integer reviewed_by FK "判断者ユーザーID"
    }
    page_author_details {
        serial page_author_details_sequence_id PK "編集履歴明細ID"
        integer page_author_id FK "編集履歴本体ID"
        integer fix_item FK "修正項目"
        integer language_id FK "編集対象の言語ID"
    }
    profile_badges {
        serial profile_badges_sequence_id PK "プロフィールバッジID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer badge_id FK "バッジID"
    }
    users |o..o{ vtuber_profiles : "user_id"
    join_group |o..o{ vtuber_profiles : "join_group"
    activity_status ||..o{ vtuber_profiles : "activity_status"
    activity_status |o..o{ join_group : "operation_status"
    vtuber_profiles ||..o{ sns_link : "vtuber_profiles_id"
    sns_support |o..o{ sns_link : "sns_icon"
    vtuber_profiles ||..o{ bbs_res : "vtuber_profiles_id"
    users ||..o{ bbs_res : "user_id"
    users ||..o{ page_author : "user_id"
    vtuber_profiles ||..o{ page_author : "vtuber_profiles_id"
    priority |o..o{ contact : "priority_physical_name"
    response_status |o..o{ contact : "response_status_physical_name"
    images_system |o..o{ language : "language_image"
    language ||..o{ screen_word : "language_physical_name"
    images_system ||..o{ sns_support : "image_id"
    users |o..o{ profile_report : "user_id"
    vtuber_profiles ||..o{ profile_report : "vtuber_profiles_id"
    report_reason ||..o{ profile_report : "report_reason_physical_name"
    user_role |o..o{ users : "user_role_physical_name"
    theme ||..o{ users : "disp_theme"
    language ||..o{ users : "language"
    users ||..o{ images_contents : "user_id"
    users ||..o{ likes : "likes_do_user"
    vtuber_profiles |o..o{ likes : "likes_target_profile"
    page_author |o..o{ likes : "likes_target_edit"
    vtuber_profiles ||..o{ movie_link : "vtuber_profiles_id"
    vtuber_profiles ||..o{ relation : "node_from"
    vtuber_profiles ||..o{ relation : "node_to"
    vtuber_profiles ||..o{ vtuber_profiles_lang : "vtuber_profiles_id"
    language ||..o{ vtuber_profiles_lang : "lang"
    vtuber_profiles ||..o{ profile_tag : "vtuber_profiles_id"
    tag ||..o{ profile_tag : "tag"
    vtuber_profiles ||..o{ profile_activity : "vtuber_profiles_id"
    vtuber_profiles ||--o| profile_view_stats : "vtuber_profiles_id"
    vtuber_profiles ||..o{ profile_images : "vtuber_profiles_id"
    images_contents ||..o{ profile_images : "image_id"
    users ||..o{ user_auth_accounts : "user_id"
    sns_support ||..o{ user_auth_accounts : "login_service_id"
    vtuber_profiles ||..o{ profile_delete_requests : "vtuber_profiles_id"
    users ||..o{ profile_delete_requests : "user_id"
    delete_request_reason ||..o{ profile_delete_requests : "delete_request_reason_id"
    users |o..o{ profile_delete_requests : "reviewed_by"
    page_author ||..o{ page_author_details : "page_author_id"
    screen_element ||..o{ page_author_details : "fix_item"
    language |o..o{ page_author_details : "language_id"
    vtuber_profiles ||..o{ profile_badges : "vtuber_profiles_id"
    badge ||..o{ profile_badges : "badge_id"
    page_author ||..o{ page_author_reports : "page_author_id"
    users |o..o{ page_author_reports : "user_id"
    report_reason ||..o{ page_author_reports : "report_reason_physical_name"
```
