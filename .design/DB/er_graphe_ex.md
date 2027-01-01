# プロフィール周辺機能の関連図（現行設計）

旧拡張案を現在の確定済みテーブルへ更新（2027-01-01）。図の外へのFKは省略。全体は[全体ER図](DB設計_ER図.md)を参照。

```mermaid
erDiagram
    page_author_reports {
        serial page_author_reports_sequence_id PK "編集履歴通報ID"
        integer user_id FK "ユーザーID"
        integer page_author_id FK "編集履歴ID"
        integer report_reason_physical_name FK "通報理由"
    }
    users {
        serial users_sequence_id PK "ユーザーID"
        integer user_role_physical_name FK "ユーザー権限(物理名)"
        integer disp_theme FK "画面テーマ"
        integer language FK "表示言語"
    }
    user_auth_accounts {
        serial user_auth_accounts_sequence_id PK "外部認証アカウントID"
        integer user_id FK "ユーザーID"
        integer login_service_id FK "ログインサービスID"
    }
    sns_support {
        serial sns_support_sequence_id PK "サポートするSNSID"
        integer image_id FK "画像ID"
    }
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK "VtuberプロフィールID"
        integer user_id FK "ユーザーID"
        integer join_group FK "所属"
        integer activity_status FK "活動状態"
    }
    profile_images {
        serial profile_images_sequence_id PK "プロフィール画像ID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer image_id FK "画像ID"
    }
    images_contents {
        serial images_contents_sequence_id PK "画像(ユーザー投稿)ID"
        integer user_id FK "ユーザーID"
    }
    profile_badges {
        serial profile_badges_sequence_id PK "プロフィールバッジID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer badge_id FK "バッジID"
    }
    badge {
        serial badge_sequence_id PK "バッジID"
    }
    profile_view_stats {
        integer vtuber_profiles_id PK, FK "VプロフィールID"
    }
    likes {
        serial likes_sequence_id PK "いいねID"
        integer likes_do_user FK "いいねした人"
        integer likes_target_profile FK "対象プロフィールID"
        integer likes_target_edit FK "対象編集履歴ID"
    }
    page_author {
        serial page_author_sequence_id PK "ページ編集者ID"
        integer user_id FK "ユーザーID"
        integer vtuber_profiles_id FK "VプロフィールID"
    }
    page_author_details {
        serial page_author_details_sequence_id PK "編集履歴明細ID"
        integer page_author_id FK "編集履歴本体ID"
        integer fix_item FK "修正項目"
        integer language_id FK "編集対象の言語ID"
    }
    screen_element {
        serial screen_element_sequence_id PK "画面要素ID"
    }
    language {
        serial language_sequence_id PK "表示言語ID"
        integer language_image FK "言語画像"
    }
    profile_delete_requests {
        serial profile_delete_requests_sequence_id PK "削除申請ID"
        integer vtuber_profiles_id FK "対象プロフィールID"
        integer user_id FK "申請者ユーザーID"
        integer delete_request_reason_id FK "削除申請理由ID"
        integer reviewed_by FK "判断者ユーザーID"
    }
    delete_request_reason {
        serial delete_request_reason_sequence_id PK "削除申請理由ID"
    }
    language ||..o{ users : "language"
    users ||..o{ user_auth_accounts : "user_id"
    sns_support ||..o{ user_auth_accounts : "login_service_id"
    users |o..o{ vtuber_profiles : "user_id"
    vtuber_profiles ||..o{ profile_images : "vtuber_profiles_id"
    images_contents ||..o{ profile_images : "image_id"
    users ||..o{ images_contents : "user_id"
    vtuber_profiles ||..o{ profile_badges : "vtuber_profiles_id"
    badge ||..o{ profile_badges : "badge_id"
    vtuber_profiles ||--o| profile_view_stats : "vtuber_profiles_id"
    users ||..o{ likes : "likes_do_user"
    vtuber_profiles |o..o{ likes : "likes_target_profile"
    page_author |o..o{ likes : "likes_target_edit"
    users ||..o{ page_author : "user_id"
    vtuber_profiles ||..o{ page_author : "vtuber_profiles_id"
    page_author ||..o{ page_author_details : "page_author_id"
    screen_element ||..o{ page_author_details : "fix_item"
    language |o..o{ page_author_details : "language_id"
    vtuber_profiles ||..o{ profile_delete_requests : "vtuber_profiles_id"
    users ||..o{ profile_delete_requests : "user_id"
    delete_request_reason ||..o{ profile_delete_requests : "delete_request_reason_id"
    users |o..o{ profile_delete_requests : "reviewed_by"
    page_author ||..o{ page_author_reports : "page_author_id"
    users |o..o{ page_author_reports : "user_id"
```
