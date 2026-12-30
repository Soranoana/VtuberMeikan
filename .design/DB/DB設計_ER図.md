# DB設計ER図

バッジの付与・解除と固定表示順は[バッジ付与仕様](バッジ付与仕様.md)を参照。


## 1. VTuberプロフィール関連

プロフィールのactivity_statusはtarget=vtuber、所属のoperation_statusはtarget=join_groupのみ参照できる。所属の未設定（NULL）は従来どおり許可。INSERT・対象IDのUPDATE時にDBトリガーで検証し、参照中の活動状態はtargetを変更できない（論理削除済みの参照も含む）。参照時はマスター行をFOR SHAREでロックし、対象変更との同時実行を制御する。マスターの対象変更はREAD COMMITTEDまたはSERIALIZABLEで実行し、それ以外の分離レベルは拒否する。デッドロック・直列化失敗時はトランザクション全体を再試行する。画面・APIも対象に応じて候補を絞り込み、入力を検証する。

```mermaid
erDiagram
    profile_badges {
        serial profile_badges_sequence_id PK
        integer vtuber_profiles_id FK
        integer badge_id FK
        boolean soft_delete_flag
    }
    vtuber_profiles ||--o{ profile_badges : badges
    badge ||--o{ profile_badges : assignments
    profile_images {
        serial profile_images_sequence_id PK
        integer vtuber_profiles_id FK
        integer image_id FK
        integer display_order "1以上・昇順"
    }
    vtuber_profiles ||--o{ profile_images : images
    images_contents ||--o{ profile_images : image
    profile_view_stats {
        integer vtuber_profiles_id PK, FK
        bigint total_views "初期値0・0以上"
        timestamptz last_aggregated_at "未集計はNULL"
    }
    vtuber_profiles ||--o| profile_view_stats : view_stats
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK
        varchar vtuber_profiles_id UK "URL用・1〜30文字、英数字必須、記号 _ - . · は位置自由、大小文字を区別"
        serial user_id FK
        serial join_group FK
        serial activity_status FK
        varchar stream_tag "1つ・全言語共通"
        varchar fanart_tag "1つ・全言語共通"
        varchar r18_fanart_tag "1つ・全言語共通"
    }
    join_group {
        serial join_group_sequence_id PK
        serial operation_status FK
    }
    activity_status {
        serial activity_status_sequence_id PK
        activity_target_enum target
    }
    users {
        serial users_sequence_id PK
    }
    bbs_res {
        serial bbs_res_sequence_id PK
        serial vtuber_profiles_id FK
        serial user_id FK
    }
    movie_link {
        serial movie_link_sequence_id PK
        serial vtuber_profiles_id FK
    }
    relation {
        serial relation_sequence_id PK
        serial node_from FK
        serial node_to FK
    }
    vtuber_profiles_lang {
        serial vtuber_profiles_lang_sequence_id PK
        serial vtuber_profiles_id FK
        serial lang FK
        varchar birthday_type
        date birthday_date
        varchar birthday_text
        varchar weight "任意入力・自由記入"
        varchar residence "任意入力・自由記入"
    }
    tag {
        serial tag_sequence_id PK
    }

    vtuber_profiles ||--o{ bbs_res : has
    vtuber_profiles ||--o{ movie_link : has
    vtuber_profiles ||--o{ relation : node
    vtuber_profiles }o--|| users : owned_by
    vtuber_profiles }o--|| join_group : belongs_to
    vtuber_profiles }o--|| activity_status : status

    join_group }o--|| activity_status : operation_status

    bbs_res }o--|| vtuber_profiles : profile
    bbs_res }o--|| users : author

    movie_link }o--|| vtuber_profiles : profile

    relation }o--|| vtuber_profiles : source
    relation }o--|| vtuber_profiles : target
```

## 2. プロフィール拡張

```mermaid
erDiagram
    language {
        serial language_sequence_id PK
    }
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK
        varchar vtuber_profiles_id UK "URL用・1〜30文字、英数字必須、記号 _ - . · は位置自由、大小文字を区別"
        varchar stream_tag "1つ・全言語共通"
        varchar fanart_tag "1つ・全言語共通"
        varchar r18_fanart_tag "1つ・全言語共通"
    }
    vtuber_profiles_lang {
        serial vtuber_profiles_lang_sequence_id PK
        serial vtuber_profiles_id FK
        serial lang FK
        varchar birthday_type
        date birthday_date
        varchar birthday_text
        varchar weight "任意入力・自由記入"
        varchar residence "任意入力・自由記入"
    }
    tag {
        serial tag_sequence_id PK
    }
    profile_tag {
        serial profile_tag_sequence_id PK
        serial vtuber_profiles_id FK
        serial tag FK
    }
    profile_activity {
        serial profile_activity_sequence_id PK
        serial vtuber_profiles_id FK
    }

    vtuber_profiles_lang }o--|| vtuber_profiles : profile
    vtuber_profiles_lang }o--|| language : language

    profile_tag }o--|| vtuber_profiles : profile
    profile_tag }o--|| tag : tag

    profile_activity }o--|| vtuber_profiles : profile
```

## 3. SNS・画像

```mermaid
erDiagram
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK
        varchar vtuber_profiles_id UK "URL用・1〜30文字、英数字必須、記号 _ - . · は位置自由、大小文字を区別"
        varchar stream_tag "1つ・全言語共通"
        varchar fanart_tag "1つ・全言語共通"
        varchar r18_fanart_tag "1つ・全言語共通"
    }
    users {
        serial users_sequence_id PK
    }
    sns_link {
        serial sns_link_sequence_id PK
        serial vtuber_profiles_id FK
        serial sns_icon FK
    }
    sns_support {
        serial sns_support_sequence_id PK
        serial image_id FK
    }
    language {
        serial language_sequence_id PK
    }
    images_contents {
        serial images_contents_sequence_id PK
        serial user_id FK
    }
    images_system {
        serial images_system_sequence_id PK
    }

    sns_link }o--|| vtuber_profiles : profile
    sns_link }o--|| sns_support : icon

    sns_support }o--|| language : sns_name
    sns_support }o--|| images_system : image

    images_contents }o--|| users : owner
```

## 4. ユーザー・管理マスター

```mermaid
erDiagram
    user_auth_accounts {
        serial user_auth_accounts_sequence_id PK
        integer user_id FK
        integer login_service_id FK
        varchar provider_user_id "サービス内で一意の固定ID"
    }
    users ||--o{ user_auth_accounts : authentication
    sns_support ||--o{ user_auth_accounts : provider
    sns_support {
        serial sns_support_sequence_id PK
    }
    users {
        serial users_sequence_id PK
        serial user_role_physical_name FK
        serial disp_theme FK
        serial language FK
    }
    user_role {
        serial user_role_sequence_id PK
    }
    theme {
        serial theme_sequence_id PK
    }
    language {
        serial language_sequence_id PK
    }
    screen_element {
        serial screen_element_sequence_id PK
    }
    screen_word {
        serial screen_word_sequence_id PK
        serial language_physical_name FK
    }
    badge {
        serial badge_sequence_id PK
    }
    priority {
        serial priority_sequence_id PK
    }
    response_status {
        serial response_status_sequence_id PK
    }
    report_reason {
        serial report_reason_sequence_id PK
    }

    users }o--|| user_role : role
    users }o--|| theme : theme
    users }o--|| language : language

    screen_word }o--|| language : language
```

## 5. 通報・問い合わせ・削除申請

```mermaid
erDiagram
    page_author_details {
        serial page_author_details_sequence_id PK
        integer page_author_id FK
        integer fix_item FK
        integer language_id FK "全言語共通はNULL"
        text fix_before "追加・新規登録はNULL"
        text fix_after "削除はNULL"
    }
    page_author ||--|{ page_author_details : changes
    page_author_details }o--|| screen_element : item
    page_author_details }o--o| language : target_language
    screen_element {
        serial screen_element_sequence_id PK
    }
    language {
        serial language_sequence_id PK
    }
    profile_delete_requests {
        serial profile_delete_requests_sequence_id PK
        integer vtuber_profiles_id FK
        integer user_id FK
        integer delete_request_reason_id FK
        text request_detail "必須・空白のみ不可"
        timestamptz requested_at
        varchar status "pending / approved / rejected"
        integer reviewed_by FK "判断時に必須"
        timestamptz reviewed_at "判断時に必須"
        text rejection_reason "任意"
    }
    delete_request_reason {
        serial delete_request_reason_sequence_id PK
        varchar delete_request_reason_physical_name UK
    }
    vtuber_profiles ||--o{ profile_delete_requests : deletion_requests
    users ||--o{ profile_delete_requests : requester
    users |o--o{ profile_delete_requests : reviewer
    delete_request_reason ||--o{ profile_delete_requests : reason
    users {
        serial users_sequence_id PK
    }
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK
        varchar vtuber_profiles_id UK "URL用・1〜30文字、英数字必須、記号 _ - . · は位置自由、大小文字を区別"
        varchar stream_tag "1つ・全言語共通"
        varchar fanart_tag "1つ・全言語共通"
        varchar r18_fanart_tag "1つ・全言語共通"
    }
    page_author {
        serial page_author_sequence_id PK
        serial user_id FK
        serial vtuber_profiles_id FK
        varchar operation_type "create / update"
    }
    screen_word {
        serial screen_word_sequence_id PK
    }
    contact {
        serial contact_sequence_id PK
        serial priority_physical_name FK
        serial response_status_physical_name FK
    }
    priority {
        serial priority_sequence_id PK
    }
    response_status {
        serial response_status_sequence_id PK
    }
    profile_report {
        serial profile_report_sequence_id PK
        serial user_id FK
        serial vtuber_profiles_id FK
        serial report_reason_physical_name FK
    }
    report_reason {
        serial report_reason_sequence_id PK
    }
    likes {
        serial likes_sequence_id PK
        integer likes_do_user FK
        integer likes_target_profile FK
        integer likes_target_edit FK
    }

    page_author }o--|| users : author
    page_author }o--|| vtuber_profiles : profile

    contact }o--|| priority : priority
    contact }o--|| response_status : response

    profile_report }o--|| users : reporter
    profile_report }o--|| vtuber_profiles : target
    profile_report }o--|| report_reason : reason

    likes }o--|| users : do_user
    likes }o--o| vtuber_profiles : target_profile
    likes }o--o| page_author : target_edit
```
