# DB設計

合意済み変更と未決事項は [設計確認記録](設計確認記録.md)、画像保存の構成は [画像ストレージ設計](画像ストレージ設計.md) を参照。

## 共通監査列

| カラム物理名 | カラム論理名 | 型 | 既定値 | 非NULL | Unique | 備考 |
|---|---|---|---|---|---|---|
| create_datetime | 作成日 | timestamptz | CURRENT_TIMESTAMP | x |  |  |
| create_user | 作成ユーザー | varchar(32) | CURRENT_USER | x |  | 物理名を保存 |
| update_datetime | 更新日 | timestamptz | CURRENT_TIMESTAMP | x |  |  |
| update_user | 更新ユーザー | varchar(32) | CURRENT_USER | x |  | 物理名を保存 |
| soft_delete_flag | 論理削除フラグ | boolean | FALSE | x |  |  |

## テーブル一覧

| No | 物理名 | 論理名 | 分類 | 説明 |
|---|---|---|---|---|
| 1 | vtuber_profiles | Vtuberプロフィール | コンテンツ(動的) | プロフィール本体。特に言語に依存しないIDや数値、FKが設定してあるものなど |
| 2 | join_group | 所属 | コンテンツ(動的) | Vtuberの所属を管理する。ホロライブ、にじさんじ、個人勢など |
| 3 | tag | タグ | コンテンツ(動的) | ユーザーが任意でつけられるタグ。歌ってみた、ゲーム実況、ASMRなど |
| 4 | badge | バッジ | システム管理(静的) | システム的に自動で付与されるバッジを管理する。よく見られているVtuber、新人Vtuber、最近更新されたVtuberなど |
| 5 | activity_status | 活動状態 | システム管理(静的) | Vtuber、所属の活動状態を管理する。準備中、活動中、休止中、卒業済みなど |
| 6 | sns_link | SNSリンク | コンテンツ(動的) | プロフィールのSNSリンクを管理する。アイコン、ラベル、URLがあるため別テーブルになった |
| 7 | bbs_res | BBS | コンテンツ(動的) | 各Vtuber詳細画面でのチャットのレスを管理。 |
| 8 | page_author | ページ編集者 | コンテンツ(動的) | 1回の保存につき編集履歴本体1件。変更内容・対象言語はpage_author_detailsに保存 |
| 9 | contact | 問い合わせ | コンテンツ(動的) | ユーザーからの問い合わせ情報。問い合わせ内容や連絡先を管理 |
| 10 | priority | 優先度 | システム管理(静的) | 管理者向け。問い合わせに対する優先度を管理するためのステータス定義。最優先、優先度低など |
| 11 | response_status | 対応状況 | システム管理(静的) | 管理者向け。問い合わせに対する対応状況を管理するためのステータス定義。未対応、対応中など |
| 12 | language | 表示言語 | システム管理(静的) | Webサイトが対応する言語の定義。 |
| 13 | screen_word | 画面文言 | システム管理(静的) | 画面表示する単語全般やプルダウン、バッジなどの中身を定義する。表示言語ごとに用意する。画面要素x表示言語 |
| 14 | sns_support | サポートするSNS | システム管理(静的) | Google,Tiktokなどについて、ログインに使用するサービスの有効無効、プロフィール画面のSNSリンク向けに、SNSのアイコンとサービス名、および有効無効、論理名、画像IDを管理 |
| 15 | profile_report | プロフィール通報 | コンテンツ(動的) | ユーザーからの通報情報。どういった通報であるかを管理 |
| 16 | report_reason | 通報理由 | システム管理(静的) | 通報の報告理由のプルダウン定義。 |
| 17 | users | ユーザー | コンテンツ(動的) | Vtuber本人や管理者も含めたユーザー情報 |
| 18 | theme | 画面テーマ | システム管理(静的) | サイト全体のテーマ設定。ライトテーマ、ダークテーマ、プロフィール帳テーマなど |
| 19 | user_role | ユーザー権限 | システム管理(静的) | ユーザーに紐づく権限。管理者、Vtuber、一般など |
| 20 | images_contents | 画像(ユーザー投稿) | コンテンツ(動的) | Vtuberのサムネイル画像など保管するCloud Storage(GCS)へのURLを管理する |
| 21 | images_system | 画像(システム管理) | システム管理(静的) | アイコン画像などのシステム固定の画像を保管するCloud Storage(GCS)へのURLを管理する |
| 22 | screen_element | 画面要素 | システム管理(静的) | 画面要素名の一覧を管理する |
| 23 | likes | いいね | コンテンツ(動的) | ユーザーから個別のプロフィール・編集履歴へのいいねを管理する |
| 24 | movie_link | 動画リンク | コンテンツ(動的) | プロフィールにリンクされる動画を管理する |
| 25 | relation | 関係値 | コンテンツ(動的) | 相関図に使用するプロフィール間の関係値（ノード）を管理する |
| 26 | vtuber_profiles_lang | Vtuberプロフィール(各言語) | コンテンツ(動的) | プロフィール本体。特に言語に依存する項目 |
| 27 | profile_tag | プロフィールのタグ | コンテンツ(動的) | プロフィールに紐づくタグを管理する |
| 28 | profile_activity | プロフィールの活動ジャンル | コンテンツ(動的) | プロフィールに紐づく活動ジャンルを管理する |
| 29 | delete_request_reason | 削除申請理由 | システム管理(静的) | プロフィールの削除申請に伴う申請理由を管理する(Vtuber詳細画面→編集→削除申請→削除申請理由) |
| 30 | profile_view_stats | プロフィール累計PV | コンテンツ(動的) | プロフィール単位の累計PVと最終集計日時。バッチ更新、日別保存なし |
| 31 | profile_images | プロフィール画像 | コンテンツ(動的) | プロフィールの複数画像と表示順。全言語共通。有効画像は既定10枚まで（設定で変更可） |
| 32 | user_auth_accounts | 外部認証アカウント | コンテンツ(動的) | 内部ユーザーと外部認証IDの対応。複数ログイン方法に対応 |
| 33 | profile_delete_requests | プロフィール削除申請 | コンテンツ(動的) | ログイン利用者からの削除申請。管理者承認時にプロフィールを論理削除 |
| 34 | page_author_details | 編集履歴明細 | コンテンツ(動的) | 編集した項目ごとの言語と変更前後。履歴・いいねは本体単位 |
| 35 | profile_badges | プロフィールバッジ | コンテンツ(動的) | 1日1回判定。新人1年・登録/編集7日・累計PV上位100位。日本時間。詳細はバッジ付与仕様.md |
| 36 | page_author_reports | 編集履歴通報 | コンテンツ(動的) | 編集履歴本体ごとの通報理由・詳細・通報者・日時を保存 |

## テーブル定義詳細


### vtuber_profiles（Vtuberプロフィール）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | vtuber_profiles_sequence_id | VtuberプロフィールID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | varchar(30) |  |  |  | x | x |  | URL用・可変。1〜30文字。半角英数字を1文字以上含む。記号 _ - . · は位置自由。大小文字を区別 |
| 3 | user_id | ユーザーID | integer |  | x | users.users_sequence_id |  |  |  | 紐づけられたVtuberアカウント。型はFK参照先と同じ整数型 |
| 4 | join_group | 所属 | integer |  | x | join_group.join_group_sequence_id |  |  |  | 型はFK参照先と同じ整数型 / 画面実装済: x |
| 5 | debut_date | デビュー日 | timestamptz |  |  |  |  |  |  | 画面実装済: x |
| 6 | activity_status | 活動状態 | integer |  | x | activity_status.activity_status_sequence_id | x |  |  | target=vtuberのみ参照可。整数FK。DBトリガーで検証 |
| 7 | stream_tag | 配信タグ | varchar(128) |  |  |  |  |  |  | プロフィールにつき1つ。表示言語にかかわらず共通。任意入力。例：#みらい配信 / 画面実装済: x |
| 8 | fanart_tag | ファンアートタグ | varchar(128) |  |  |  |  |  |  | プロフィールにつき1つ。表示言語にかかわらず共通。任意入力。例：#みらいアート / 画面実装済: x |
| 9 | r18_fanart_tag | R18ファンアートタグ | varchar(128) |  |  |  |  |  |  | プロフィールにつき1つ。表示言語にかかわらず共通。任意入力。例：#みらいR18アート / 画面実装済: x |
| 10 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 11 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 12 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 13 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 14 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### join_group（所属）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | join_group_sequence_id | 所属ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | group_name | 所属名 | varchar(64) |  |  |  | x | x |  | 画面実装済: x |
| 3 | operation_status | 運営状態 | integer |  | x | activity_status.activity_status_sequence_id |  |  |  | target=join_groupのみ参照可。未設定はNULL。DBトリガーで検証 |
| 4 | group_detail | 所属説明 | text |  |  |  |  |  |  |  |
| 5 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### tag（タグ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | tag_sequence_id | タグID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | tag | タグ名 | text |  |  |  | x | x |  | 画面実装済: x |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### profile_badges（プロフィールバッジ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_badges_sequence_id | プロフィールバッジID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | プロフィールとバッジの組で一意。複数種類のバッジを付与可 |
| 3 | badge_id | バッジID | integer |  | x | badge.badge_sequence_id | x | △ |  | 同じ組の再付与は既存行を復帰。固定順：新人→最近更新→よく見られている。詳細はバッジ付与仕様.md |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE | 解除はTRUE。再付与は同じ行をFALSEへ戻す。付与の履歴は保持しない |

1プロフィールに複数種類のバッジを付与できる。同一プロフィール・同一バッジは、論理削除済み行も含め1件のみ。解除はsoft_delete_flag=TRUE、再付与は同じ行をFALSEへ戻す。表示時は関連行・プロフィール・バッジがすべて未削除であるものを対象にする。現在の付与状態を保持し、付与・解除の履歴や有効期限・表示順位は今回追加しない。1日1回、日本時間で自動判定する。新人はデビュー日から1年間（2月29日は翌年3月1日に解除）、最近更新は新規登録・編集から7日間、よく見られているは累計PVの上位100位（同順位を含み、0件は除外）。活動休止・卒業済みも対象。表示順は新人→最近更新→よく見られているで固定。詳細は[バッジ付与仕様](バッジ付与仕様.md)を参照。

複合UNIQUE `(vtuber_profiles_id, badge_id)`、逆引きインデックス `idx_profile_badges_badge`、共通の監査更新トリガーを設ける。関連サンプルは開発DB構築時に、判定基準日時を固定して用意する。

### badge（バッジ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | badge_sequence_id | バッジID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | badge_physical_name | バッジ名(物理名) | varchar(24) |  |  |  | x | x |  | 画面実装済: x / 論理名はscreen_wordテーブルで管理する。具体的な要素の候補：よく見られているVtuber、新人Vtuber、最近更新されたVTuber |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### activity_status（活動状態）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | activity_status_sequence_id | 活動状態ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | activity_status_physical_name | 活動状態名(物理名) | varchar(8) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する。具体的な要素の候補：活動開始前(VTuber準備中)、活動中、卒業済み |
| 3 | target | 対象 | enum |  |  |  | x |  |  | activity_target_enum：vtuber / join_group。参照中の対象変更は拒否 |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

プロフィールのactivity_statusはtarget=vtuber、所属のoperation_statusはtarget=join_groupのみ参照できる。所属の未設定（NULL）は従来どおり許可。INSERT・対象IDのUPDATE時にDBトリガーで検証し、参照中の活動状態はtargetを変更できない（論理削除済みの参照も含む）。参照時はマスター行をFOR SHAREでロックし、対象変更との同時実行を制御する。マスターの対象変更はREAD COMMITTEDまたはSERIALIZABLEで実行し、それ以外の分離レベルは拒否する。デッドロック・直列化失敗時はトランザクション全体を再試行する。画面・APIも対象に応じて候補を絞り込み、入力を検証する。

### sns_link（SNSリンク）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | sns_link_sequence_id | SNSリンクID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 3 | sns_icon | SNSアイコン | integer |  | x | sns_support.sns_support_sequence_id |  |  |  | 型はFK参照先と同じ整数型 / 選択なしも含む |
| 4 | sns_link_label | ラベル名 | varchar(32) |  |  |  |  |  |  | SNSアイコンに紐づくSNS名 |
| 5 | sns_url | URL | text |  |  |  | x |  |  |  |
| 6 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 9 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 10 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### bbs_res（BBS）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | bbs_res_sequence_id | BBSID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 3 | user_id | ユーザーID | integer |  | x | users.users_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 4 | res_text | レス内容 | text |  |  |  | x |  |  |  |
| 5 | res_datetime | 投稿日時時刻 | timestamptz |  |  |  | x |  |  |  |
| 6 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 9 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 10 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### page_author（ページ編集者・編集履歴本体）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | page_author_sequence_id | ページ編集者ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | integer |  | x | users.users_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 3 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 4 | operation_type | 保存種別 | varchar(6) |  |  |  | x |  | update | create=新規登録、update=更新。1回の保存につき本体1件。変更項目はpage_author_detailsへ |
| 5 | fix_datetime | 修正日時 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | report_count | 通報数 | integer |  |  |  | x |  | 0 | 編集履歴通報の有効件数。DBトリガーで増減 |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。

### contact（問い合わせ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | contact_sequence_id | 問い合わせID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | mail_address | メールアドレス | varchar(255) |  |  |  | x |  |  | 画面入力必須: x |
| 3 | subject | 件名 | varchar(255) |  |  |  | x |  |  | 画面入力必須: x |
| 4 | contact_detail | 問い合わせ内容 | text |  |  |  | x |  |  | 画面入力必須: x |
| 5 | priority_physical_name | 優先度(物理名) | integer |  | x | priority.priority_sequence_id |  |  |  | 型はFK参照先と同じ整数型 |
| 6 | response_status_physical_name | 対応状況(物理名) | integer |  | x | response_status.response_status_sequence_id |  |  |  | 型はFK参照先と同じ整数型 |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### priority（優先度）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | priority_sequence_id | 優先度ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | priority_physical_name | 優先度(物理名) | varchar(8) |  |  |  | x | x |  |  |
| 3 | priority_logical_name | 優先度(論理名) | varchar(8) |  |  |  |  |  |  | 管理者向けのため、日本語固定 |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### response_status（対応状況）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | response_status_sequence_id | 対応状況ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | response_status_physical_name | 対応状況(物理名) | varchar(8) |  |  |  | x | x |  |  |
| 3 | response_status_logical_name | 対応状況(論理名) | varchar(8) |  |  |  |  |  |  | 管理者向けのため、日本語固定 |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### language（表示言語）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | language_sequence_id | 表示言語ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | language_physical_name | 表示言語(物理名) | varchar(16) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する |
| 3 | language_image | 言語画像 | integer |  | x | images_system.images_system_sequence_id |  |  |  | 型はFK参照先と同じ整数型 / SVG |
| 4 | enable | 有効フラグ | boolean |  |  |  | x |  | FALSE |  |
| 5 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### screen_word（画面文言）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | screen_word_sequence_id | 画面文言ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | language_physical_name | 表示言語(物理名) | integer |  | x | language.language_sequence_id | x | △ |  | 型はFK参照先と同じ整数型。language_physical_name + message_id_table + message_id で UNIQUEにする |
| 3 | message_id | メッセージID | integer |  |  |  | x | △ |  | ワードの検索キー。screen_element.screen_element_sequence_idかそれ以外のテーブルの対象IDが入る(実質的なFKとして運用)。language_physical_name + message_id_table + message_id で UNIQUEにする |
| 4 | display_message | 文言 | text |  |  |  |  |  |  | 実際に表示されるワード |
| 5 | message_id_table | メッセージID参照元テーブル | enum |  |  |  | x | △ |  | メッセージIDの参照元のテーブルをテーブル名のenumで管理する。language_physical_name + message_id_table + message_id で UNIQUEにする |
| 6 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 9 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 10 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

複合UNIQUE：`(language_physical_name, message_id_table, message_id)`。言語・参照先テーブル・対象IDがすべて同じ文言の二重登録を防ぐ。各列単独のUNIQUEではない。

### sns_support（サポートするSNS）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | sns_support_sequence_id | サポートするSNSID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | sns_name_physical_name | サービス名(物理名) | varchar(32) |  |  |  | x | x |  |  |
| 3 | image_id | 画像ID | integer |  | x | images_system.images_system_sequence_id | x |  |  | SNSアイコン。型はFK参照先と同じ整数型 / SVG形式 |
| 4 | use_login_service | ログインサービス有効フラグ | boolean |  |  |  | x |  | TRUE |  |
| 5 | use_sns_link | SNSリンク有効フラグ | boolean |  |  |  | x |  | TRUE |  |
| 6 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 9 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 10 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### profile_report（プロフィール通報）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_report_sequence_id | プロフィール通報ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | integer |  | x | users.users_sequence_id |  |  |  | 型はFK参照先と同じ整数型 |
| 3 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 4 | report_reason_physical_name | 通報理由(物理名) | integer |  | x | report_reason.report_reason_sequence_id | x |  |  | 型はFK参照先と同じ整数型 / 画面入力必須: x |
| 5 | report_detail | 詳細 | text |  |  |  | x |  |  | 画面入力必須: x |
| 6 | report_datetime | 通報日時 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### report_reason（通報理由）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | report_reason_sequence_id | 通報理由ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | report_reason_physical_name | 通報理由(物理名) | varchar(16) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### users（ユーザー）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | users_sequence_id | ユーザーID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | varchar(8) |  |  |  | x | x | 自動払い出し |  |
| 3 | user_name | ユーザー名 | varchar(64) |  |  |  |  |  |  |  |
| 4 | user_role_physical_name | ユーザー権限(物理名) | integer |  | x | user_role.user_role_sequence_id |  |  |  | 型はFK参照先と同じ整数型 |
| 5 | user_name_hidden_flag | 画面非表示フラグ | boolean |  |  |  | x |  | FALSE | ユーザー名を画面表示するかマスクするか |
| 6 | register_date | 登録日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | disp_theme | 画面テーマ | integer |  | x | theme.theme_sequence_id | x |  | "default"のID | 型はFK参照先と同じ整数型 |
| 8 | language | 表示言語 | integer |  | x | language.language_sequence_id | x |  | "japan"のID | 型はFK参照先と同じ整数型 |
| 9 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 12 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 13 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### theme（画面テーマ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | theme_sequence_id | 画面テーマID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | theme_physical_name | 画面テーマ(物理名) | varchar(16) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### user_role（ユーザー権限）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | user_role_sequence_id | ユーザー権限ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_role_physical_name | ユーザー権限(物理名) | varchar(8) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### images_contents（画像(ユーザー投稿)）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | images_contents_sequence_id | 画像(ユーザー投稿)ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | integer |  | x | users.users_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 3 | gcs_bucket | バケット名 | varchar(100) |  |  |  | x |  |  | 環境変数に変更する予定 |
| 4 | gcs_object_name | オブジェクトパス | varchar(512) |  |  |  | x |  |  | (例: vtubers/123/icon.webp) |
| 5 | cdn_url | CDNのURL | varchar(512) |  |  |  |  |  |  | Cloud CDN経由の配信URL / 環境変数に変更する予定 |
| 6 | content_type | コンテンツタイプ(拡張子等) | varchar(50) |  |  |  |  |  |  | image/png, image/webp等 / スクリプトにて自動的に付与予定 |
| 7 | width | 画像幅 | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 8 | height | 画像高 | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 9 | file_size | ファイルサイズ | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 10 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 11 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 12 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 13 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 14 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### images_system（画像(システム管理)）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | images_system_sequence_id | 画像(システム管理)ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | gcs_bucket | バケット名 | varchar(100) |  |  |  | x |  |  | 環境変数に変更する予定 |
| 3 | gcs_object_name | オブジェクトパス | varchar(512) |  |  |  | x |  |  | (例: vtubers/123/icon.webp) |
| 4 | cdn_url | CDNのURL | varchar(512) |  |  |  |  |  |  | Cloud CDN経由の配信URL / 環境変数に変更する予定 |
| 5 | content_type | コンテンツタイプ(拡張子等) | varchar(50) |  |  |  |  |  |  | image/png, image/webp等 / スクリプトにて自動的に付与予定 |
| 6 | width | 画像幅 | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 7 | height | 画像高 | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 8 | file_size | ファイルサイズ | integer |  |  |  |  |  |  | スクリプトにて自動的に付与予定 |
| 9 | alt_text | 付加テキスト | varchar(255) |  |  |  |  |  |  |  |
| 10 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 11 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 12 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 13 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 14 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### screen_element（画面要素）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | screen_element_sequence_id | 画面要素ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | message_id | メッセージID | varchar(16) |  |  |  | x | x |  | ワードの検索キー |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### likes（いいね）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | likes_sequence_id | いいねID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | likes_do_user | いいねした人 | integer |  | x | users.users_sequence_id | x | △ |  | likes_target_profileとの組、likes_target_editとの組をそれぞれUNIQUEにする。型はFK参照先と同じ整数型。 |
| 3 | likes_target_profile | 対象プロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id |  | △ |  | profile時のみ必須。edit時はNULL。likes_do_userと複合UNIQUE。 |
| 4 | likes_target_edit | 対象編集履歴ID | integer |  | x | page_author.page_author_sequence_id |  | △ |  | edit時のみ必須。profile時はNULL。likes_do_userと複合UNIQUE。 |
| 5 | likes_type | いいね種別 | enum |  |  |  | x |  |  | profileはプロフィールIDのみ、editは編集履歴IDのみを指定するCHECK制約。両方NULL・両方指定は不可。 |
| 6 | likes_datetime | いいねした日 | timestamptz |  |  |  | x |  |  |  |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

`ck_likes_target`で、種別に応じて片方の対象IDだけを必須とする。`(likes_do_user, likes_target_profile)`と`(likes_do_user, likes_target_edit)`をそれぞれUNIQUEとし、同じ利用者による同じ対象への重複を防ぐ。論理削除済み行も一意制約に含む。

### movie_link（動画リンク）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | movie_link_sequence_id | 動画リンクID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 3 | url | 動画URL | text |  |  |  | x |  |  |  |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### relation（関係値）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | relation_sequence_id | 関係値ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | node_from | ノード元 | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | node_from + node_to で UNIQUEにする。型はFK参照先と同じ整数型 |
| 3 | node_to | ノード先 | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | node_from + node_to で UNIQUEにする。型はFK参照先と同じ整数型 |
| 4 | node_name | 関係名 | varchar(32) |  |  |  | x |  |  |  |
| 5 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### vtuber_profiles_lang（Vtuberプロフィール(各言語)）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | vtuber_profiles_lang_sequence_id | Vtuberプロフィール(各言語)ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | vtuber_profiles_id + lang で UNIQUEにする。型はFK参照先と同じ整数型 |
| 3 | lang | 言語 | integer |  | x | language.language_sequence_id | x | △ |  | vtuber_profiles_id + lang で UNIQUEにする。型はFK参照先と同じ整数型 |
| 4 | name | 名前 | varchar(128) |  |  |  | x |  |  | 画面入力必須: x / 画面実装済: x |
| 5 | nickname | ニックネーム | varchar(128) |  |  |  |  |  |  | 画面実装済: x |
| 6 | birthday_type | 誕生日入力方式 | varchar(9) |  |  |  |  |  |  | 画面実装済: x / date／free_text。未入力は3項目ともNULL。CHECKで選択した欄のみ値を許可 |
| 7 | birthday_date | 誕生日(日付) | date |  |  |  |  |  |  | 画面実装済: x / date選択時のみ必須。画面表示はyyyy年m月d日 |
| 8 | birthday_text | 誕生日(自由記入) | varchar(32) |  |  |  |  |  |  | 画面実装済: x / free_text選択時のみ必須。日付欄はNULL |
| 9 | blood_type | 血液型 | varchar(16) |  |  |  |  |  |  | 画面実装済: x |
| 10 | height | 身長 | varchar(16) |  |  |  |  |  |  | 画面実装済: x |
| 11 | weight | 体重 | varchar(32) |  |  |  |  |  |  | 任意入力。単位を含む自由記入（例：りんご3個分）。言語別に保持 / 画面実装済: x |
| 12 | residence | 住んでいるところ | varchar(32) |  |  |  |  |  |  | 任意入力。自由記入（例：星の国）。言語別に保持 / 画面実装済: x |
| 13 | mutter | ひとこと | text |  |  |  |  |  |  | 画面実装済: x |
| 14 | catchphrase | キャッチフレーズ | varchar(64) |  |  |  |  |  |  | 画面実装済: x |
| 15 | favorite | 好きなもの | varchar(64) |  |  |  |  |  |  | 画面実装済: x |
| 16 | dis_favorite | 苦手なもの | varchar(64) |  |  |  |  |  |  | 画面実装済: x |
| 17 | hobby | 趣味・特技 | varchar(64) |  |  |  |  |  |  | 画面実装済: x |
| 18 | dream | 将来の夢 | varchar(64) |  |  |  |  |  |  | 画面実装済: x |
| 19 | messages | メッセージ | text |  |  |  |  |  |  | 画面実装済: x |
| 20 | profile_detail | プロフィール詳細 | text |  |  |  |  |  |  | 画面実装済: x / マークダウン対応 |
| 21 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 22 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 23 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 24 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 25 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

誕生日は選択した方式に対応する欄だけに値を保持する。DDLのCHECK制約で、未選択欄への入力や不明な方式を拒否する。サンプルはdate／2026年2月7日／NULL。

### profile_tag（プロフィールのタグ）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_tag_sequence_id | プロフィールのタグID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | vtuber_profiles_id + tag で UNIQUEにする。型はFK参照先と同じ整数型 |
| 3 | tag | タグ名 | integer |  | x | tag.tag_sequence_id | x | △ |  | vtuber_profiles_id + tag で UNIQUEにする。型はFK参照先と同じ整数型 / 画面実装済: x |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### profile_activity（プロフィールの活動ジャンル）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_activity_sequence_id | プロフィールの活動ジャンルID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | vtuber_profiles_id + activity で UNIQUEにする。型はFK参照先と同じ整数型 |
| 3 | activity | 活動ジャンル | varchar(16) |  |  |  | x | △ |  | vtuber_profiles_id + activity で UNIQUEにする / 画面実装済: x |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

### profile_view_stats（プロフィール累計PV）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | vtuber_profiles_id | VプロフィールID | integer | x | x | vtuber_profiles.vtuber_profiles_sequence_id | x | x(PK制約) |  | プロフィールごとに最大1行。URL用IDではなく内部IDを参照 |
| 2 | total_views | 累計PV数 | bigint |  |  |  | x |  | 0 | 0以上。日別の集計結果は保持しない |
| 3 | last_aggregated_at | 最終集計日時 | timestamptz |  |  |  |  |  |  | 未集計はNULL。バッチが累計PV数と同時に更新する |
| 4 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 5 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 6 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 8 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。集計バッチが行を作成・更新し、プロフィール登録時は集計行を必須としない。集計行がない場合は0PV／未集計として表示する。全言語共通で、PV更新ではプロフィール本体を更新しない。


### profile_images（プロフィール画像）

有効なプロフィール画像の上限は既定10枚とし、アプリケーションの設定値で変更できるようにする。有効枚数はprofile_images・images_contentsがともに未削除の関連を数える。上限は枚数に対する制限であり、display_orderの値は10以下に制限しない。 追加・復帰時はプロフィール行をロックし、上限確認と保存を同一トランザクションで行う。詳細は[画像ストレージ設計](画像ストレージ設計.md)を参照。

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_images_sequence_id | プロフィール画像ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | VプロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | 全言語共通。画像IDとの組、表示順との組をそれぞれUNIQUEにする。有効画像は既定10枚。詳細は画像ストレージ設計.md |
| 3 | image_id | 画像ID | integer |  | x | images_contents.images_contents_sequence_id | x | △ |  | 同じプロフィール内で同じ画像は1回のみ。画像実体はimages_contentsで管理 |
| 4 | display_order | 表示順 | integer |  |  |  | x | △ |  | 1以上、小さい順に表示。同じプロフィール内で重複不可。欠番可 / サムネイル：未削除の関連行・画像のうち表示順が最小の画像 |
| 5 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 7 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 9 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。画像と表示順は全言語共通。`(vtuber_profiles_id, image_id)`と`(vtuber_profiles_id, display_order)`をそれぞれUNIQUEとし、表示順は1以上の整数を昇順で使用する。論理削除済み行も一意制約に含む。画像なしは関連行なしで表す。並べ替えは同一トランザクション内で未使用の正数を経由するなど、一意制約を守って行う。

一覧等のサムネイルは、関連行・画像とも論理削除されていない画像のうち表示順が最小のものを使用する。表示順位1の存在は必須にせず、保存された順位の最小値で判定する。画像がない場合の代替表示は画面実装時に決定する。


### user_auth_accounts（外部認証アカウント）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | user_auth_accounts_sequence_id | 外部認証アカウントID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | integer |  | x | users.users_sequence_id | x |  |  | 内部ユーザーID。複数のログイン方法を関連付け可能 |
| 3 | login_service_id | ログインサービスID | integer |  | x | sns_support.sns_support_sequence_id | x | △ |  | provider_user_idとの組をUNIQUEにする |
| 4 | provider_user_id | 認証サービス側ユーザーID | varchar(255) |  |  |  | x | △ |  | 検証済み認証応答の固定ID。メール・表示名は使用不可。サービス内で一意。大文字小文字を区別 |
| 5 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 7 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 9 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。`(login_service_id, provider_user_id)`をUNIQUEとし、論理削除済み行も対象とする。認証サービスの検証済み応答から得る固定IDを保存し、メールアドレス・表示名・プロフィールURLは識別に使わない。同一ユーザーに複数の認証方法を関連付けられるが、メール一致による自動統合は行わず、本人確認を伴う明示的な連携操作で紐付ける。 1サービスは1つの認証ID名前空間に対応する。


### delete_request_reason（削除申請理由）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | delete_request_reason_sequence_id | 削除申請理由ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | delete_request_reason_physical_name | 削除申請理由(物理名) | varchar(16) |  |  |  | x | x |  | 論理名はscreen_wordテーブルで管理する |
| 3 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 4 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 5 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 6 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 7 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。

### profile_delete_requests（プロフィール削除申請）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | profile_delete_requests_sequence_id | 削除申請ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | vtuber_profiles_id | 対象プロフィールID | integer |  | x | vtuber_profiles.vtuber_profiles_sequence_id | x | △ |  | 同じ申請者・同じプロフィールで申請中の行は1件のみ |
| 3 | user_id | 申請者ユーザーID | integer |  | x | users.users_sequence_id | x | △ |  | ログイン必須。申請者・対象プロフィールの組を申請中のみUNIQUE |
| 4 | delete_request_reason_id | 削除申請理由ID | integer |  | x | delete_request_reason.delete_request_reason_sequence_id | x |  |  | 既存の削除申請理由から1つ選択必須 |
| 5 | request_detail | 削除申請理由の詳細 | text |  |  |  | x |  |  | 必須。空文字・空白文字のみは不可 |
| 6 | requested_at | 申請日時 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | status | 対応状況 | varchar(16) |  |  |  | x |  | pending | pending=申請中、approved=承認済み、rejected=却下。CHECKで3値に限定 |
| 8 | reviewed_by | 判断者ユーザーID | integer |  | x | users.users_sequence_id |  |  |  | 申請中はNULL、承認・却下時は必須。管理者権限をアプリで確認 |
| 9 | reviewed_at | 判断日時 | timestamptz |  |  |  |  |  |  | 申請中はNULL、承認・却下時は必須。申請日時以降 |
| 10 | rejection_reason | 却下理由 | text |  |  |  |  |  |  | 任意。申請者の詳細説明とは別に保持 |
| 11 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 12 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 13 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 14 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 15 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。

- ログイン済み利用者のみ申請可。対象プロフィール・申請者・選択理由1つ・詳細説明・申請日時を必須とする。詳細説明は空文字・空白文字のみを不可とする。
- 対応状況はpending（申請中）・approved（承認済み）・rejected（却下）の3値。初期値pending。状態コードはvarchar(16)とCHECKで定義し、汎用の問い合わせ対応状況とは分ける。
- 申請中は判断者・判断日時をNULLとし、承認・却下時は両方必須。判断日時は申請日時以降。却下理由は任意。
- 同じ申請者・同じプロフィールの申請中の重複だけを部分UNIQUEで禁止。却下後の再申請・別利用者からの申請は許可。論理削除フラグのみでは重複制約を回避しない。
- 申請した時点では公開を維持する。管理者の承認時にvtuber_profiles.soft_delete_flagをTRUEにし、同じプロフィールの申請中の全件をapprovedへ更新する。各行に同じ処理管理者・判断日時を保存する。
- 実装時は、申請・承認・却下の各処理で対象プロフィール行をSELECT FOR UPDATEにより先にロックする。申請は未削除であること、判断は申請中であることを再確認する。承認時のプロフィール論理削除と全申請の更新は同一トランザクションで行い、失敗時は全体をロールバックする。申請と承認の同時実行でも申請中行が取り残されないようにする。
- 管理者権限・申請者のログイン情報はアプリ側で確認し、入力された任意のユーザーIDを信用しない。通常の判断処理は申請中からの遷移に限定する。これらの処理・権限確認は今回のDDL追加だけでは実行されないため、API実装時に適用・検証する。
### page_author_details（編集履歴明細）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | page_author_details_sequence_id | 編集履歴明細ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | page_author_id | 編集履歴本体ID | integer |  | x | page_author.page_author_sequence_id | x | △ |  | 本体1件に複数明細。同一本体・修正項目・対象言語の組は重複不可 |
| 3 | fix_item | 修正項目 | integer |  | x | screen_element.screen_element_sequence_id | x | △ |  | 表示文言ではなく項目キーを参照。対象項目・値形式は編集履歴項目.md参照 |
| 4 | language_id | 編集対象の言語ID | integer |  | x | language.language_sequence_id |  | △ |  | 言語別項目は必須。全言語共通項目はNULL。項目との対応は編集履歴項目.md参照 |
| 5 | fix_before | 変更前 | text |  |  |  |  |  |  | 新規登録・項目追加はNULL。複数要素は一覧全体をJSON文字列で保存 |
| 6 | fix_after | 変更後 | text |  |  |  |  |  |  | 項目削除・一覧全件削除はNULL。変更前後ともNULL・同値は不可 |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER |  |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

共通監査列を付与する。

- 1回の保存をpage_authorの1件として管理し、変更項目ごとのpage_author_detailsを複数紐付ける。いいね・通報数は本体単位。operation_typeはcreate（新規登録）またはupdate（更新）。実際の保存では同一編集者・同一日時でも別操作なら別本体にする。
- 明細のfix_itemはscreen_elementへのFKに変更。項目名の表示はscreen_wordから閲覧者の表示言語で取得する。編集対象のlanguage_idとは別の概念。
- 対象言語は明細に保持し、言語別項目は必須、全言語共通項目はNULL。同一本体・同一項目・同一対象言語は1明細のみとし、NULLの共通項目も部分UNIQUEで重複を防ぐ。
- 新規登録も本体1件とし、入力された項目を変更前NULL・変更後登録値の明細で保存。項目削除は変更前に元の値、変更後NULL。変更前後ともNULLや同値の明細は作らない。
- 画像・SNS・動画・タグ・活動ジャンルは一覧全体の変更前後をJSON文字列で保存する。全件削除後はNULL。画像は画像IDと表示順を保持し、並べ替えも比較可能にする。単一値はtextに保存し、項目別の形式・全30項目の対応は編集履歴項目.mdを参照。
- プロフィールの変更、本体、全明細の保存を同一トランザクションで行う。実装時にロック等で変更前値を確定し、権限・対象言語・対象項目・JSON形式・create時の変更前NULL・明細1件以上を検証する。変更がなければ更新履歴は作らない。DBのFKだけではこれらの業務ルールはすべて強制できない。

詳細は[編集履歴項目](編集履歴項目.md)を参照。

## ER図

```mermaid
erDiagram
    vtuber_profiles {
        serial vtuber_profiles_sequence_id PK "VtuberプロフィールID"
        varchar(30) vtuber_profiles_id UK "VプロフィールID"
        integer user_id FK "ユーザーID"
        integer join_group FK "所属"
        timestamptz debut_date "デビュー日"
        integer activity_status FK "活動状態"
        varchar(128) stream_tag "配信タグ"
        varchar(128) fanart_tag "ファンアートタグ"
        varchar(128) r18_fanart_tag "R18ファンアートタグ"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    join_group {
        serial join_group_sequence_id PK "所属ID"
        varchar(64) group_name UK "所属名"
        integer operation_status FK "運営状態"
        text group_detail "所属説明"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    tag {
        serial tag_sequence_id PK "タグID"
        text tag UK "タグ名"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    badge {
        serial badge_sequence_id PK "バッジID"
        varchar(24) badge_physical_name UK "バッジ名(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    activity_status {
        serial activity_status_sequence_id PK "活動状態ID"
        varchar(8) activity_status_physical_name UK "活動状態名(物理名)"
        enum target "対象"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    sns_link {
        serial sns_link_sequence_id PK "SNSリンクID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer sns_icon FK "SNSアイコン"
        varchar(32) sns_link_label "ラベル名"
        text sns_url "URL"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    bbs_res {
        serial bbs_res_sequence_id PK "BBSID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer user_id FK "ユーザーID"
        text res_text "レス内容"
        timestamptz res_datetime "投稿日時時刻"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    page_author {
        serial page_author_sequence_id PK "ページ編集者ID"
        integer user_id FK "ユーザーID"
        integer vtuber_profiles_id FK "VプロフィールID"
        varchar(6) operation_type "保存種別"
        timestamptz fix_datetime "修正日時"
        integer report_count "通報数"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    contact {
        serial contact_sequence_id PK "問い合わせID"
        varchar(255) mail_address "メールアドレス"
        varchar(255) subject "件名"
        text contact_detail "問い合わせ内容"
        integer priority_physical_name FK "優先度(物理名)"
        integer response_status_physical_name FK "対応状況(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    priority {
        serial priority_sequence_id PK "優先度ID"
        varchar(8) priority_physical_name UK "優先度(物理名)"
        varchar(8) priority_logical_name "優先度(論理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    response_status {
        serial response_status_sequence_id PK "対応状況ID"
        varchar(8) response_status_physical_name UK "対応状況(物理名)"
        varchar(8) response_status_logical_name "対応状況(論理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    language {
        serial language_sequence_id PK "表示言語ID"
        varchar(16) language_physical_name UK "表示言語(物理名)"
        integer language_image FK "言語画像"
        boolean enable "有効フラグ"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    screen_word {
        serial screen_word_sequence_id PK "画面文言ID"
        integer language_physical_name FK "表示言語(物理名)"
        integer message_id "メッセージID"
        text display_message "文言"
        enum message_id_table "メッセージID参照元テーブル"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    sns_support {
        serial sns_support_sequence_id PK "サポートするSNSID"
        varchar(32) sns_name_physical_name UK "サービス名(物理名)"
        integer image_id FK "画像ID"
        boolean use_login_service "ログインサービス有効フラグ"
        boolean use_sns_link "SNSリンク有効フラグ"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_report {
        serial profile_report_sequence_id PK "プロフィール通報ID"
        integer user_id FK "ユーザーID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer report_reason_physical_name FK "通報理由(物理名)"
        text report_detail "詳細"
        timestamptz report_datetime "通報日時"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    page_author_reports {
        serial page_author_reports_sequence_id PK "編集履歴通報ID"
        integer user_id FK "ユーザーID"
        integer page_author_id FK "編集履歴ID"
        integer report_reason_physical_name FK "通報理由(物理名)"
        text report_detail "詳細"
        timestamptz report_datetime "通報日時"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    report_reason {
        serial report_reason_sequence_id PK "通報理由ID"
        varchar(16) report_reason_physical_name UK "通報理由(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    users {
        serial users_sequence_id PK "ユーザーID"
        varchar(8) user_id UK "ユーザーID"
        varchar(64) user_name "ユーザー名"
        integer user_role_physical_name FK "ユーザー権限(物理名)"
        boolean user_name_hidden_flag "画面非表示フラグ"
        timestamptz register_date "登録日"
        integer disp_theme FK "画面テーマ"
        integer language FK "表示言語"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    theme {
        serial theme_sequence_id PK "画面テーマID"
        varchar(16) theme_physical_name UK "画面テーマ(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    user_role {
        serial user_role_sequence_id PK "ユーザー権限ID"
        varchar(8) user_role_physical_name UK "ユーザー権限(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    images_contents {
        serial images_contents_sequence_id PK "画像(ユーザー投稿)ID"
        integer user_id FK "ユーザーID"
        varchar(100) gcs_bucket "バケット名"
        varchar(512) gcs_object_name "オブジェクトパス"
        varchar(512) cdn_url "CDNのURL"
        varchar(50) content_type "コンテンツタイプ(拡張子等)"
        integer width "画像幅"
        integer height "画像高"
        integer file_size "ファイルサイズ"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    images_system {
        serial images_system_sequence_id PK "画像(システム管理)ID"
        varchar(100) gcs_bucket "バケット名"
        varchar(512) gcs_object_name "オブジェクトパス"
        varchar(512) cdn_url "CDNのURL"
        varchar(50) content_type "コンテンツタイプ(拡張子等)"
        integer width "画像幅"
        integer height "画像高"
        integer file_size "ファイルサイズ"
        varchar(255) alt_text "付加テキスト"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    screen_element {
        serial screen_element_sequence_id PK "画面要素ID"
        varchar(16) message_id UK "メッセージID"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    likes {
        serial likes_sequence_id PK "いいねID"
        integer likes_do_user FK "いいねした人"
        integer likes_target_profile FK "対象プロフィールID"
        integer likes_target_edit FK "対象編集履歴ID"
        enum likes_type "いいね種別"
        timestamptz likes_datetime "いいねした日"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    movie_link {
        serial movie_link_sequence_id PK "動画リンクID"
        integer vtuber_profiles_id FK "VプロフィールID"
        text url "動画URL"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    relation {
        serial relation_sequence_id PK "関係値ID"
        integer node_from FK "ノード元"
        integer node_to FK "ノード先"
        varchar(32) node_name "関係名"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    vtuber_profiles_lang {
        serial vtuber_profiles_lang_sequence_id PK "Vtuberプロフィール(各言語)ID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer lang FK "言語"
        varchar(128) name "名前"
        varchar(128) nickname "ニックネーム"
        varchar(9) birthday_type "誕生日入力方式"
        date birthday_date "誕生日(日付)"
        varchar(32) birthday_text "誕生日(自由記入)"
        varchar(16) blood_type "血液型"
        varchar(16) height "身長"
        varchar(32) weight "体重"
        varchar(32) residence "住んでいるところ"
        text mutter "ひとこと"
        varchar(64) catchphrase "キャッチフレーズ"
        varchar(64) favorite "好きなもの"
        varchar(64) dis_favorite "苦手なもの"
        varchar(64) hobby "趣味・特技"
        varchar(64) dream "将来の夢"
        text messages "メッセージ"
        text profile_detail "プロフィール詳細"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_tag {
        serial profile_tag_sequence_id PK "プロフィールのタグID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer tag FK "タグ名"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_activity {
        serial profile_activity_sequence_id PK "プロフィールの活動ジャンルID"
        integer vtuber_profiles_id FK "VプロフィールID"
        varchar(16) activity "活動ジャンル"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    delete_request_reason {
        serial delete_request_reason_sequence_id PK "削除申請理由ID"
        varchar(16) delete_request_reason_physical_name UK "削除申請理由(物理名)"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_view_stats {
        integer vtuber_profiles_id PK, FK "VプロフィールID"
        bigint total_views "累計PV数"
        timestamptz last_aggregated_at "最終集計日時"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_images {
        serial profile_images_sequence_id PK "プロフィール画像ID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer image_id FK "画像ID"
        integer display_order "表示順"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    user_auth_accounts {
        serial user_auth_accounts_sequence_id PK "外部認証アカウントID"
        integer user_id FK "ユーザーID"
        integer login_service_id FK "ログインサービスID"
        varchar(255) provider_user_id "認証サービス側ユーザーID"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_delete_requests {
        serial profile_delete_requests_sequence_id PK "削除申請ID"
        integer vtuber_profiles_id FK "対象プロフィールID"
        integer user_id FK "申請者ユーザーID"
        integer delete_request_reason_id FK "削除申請理由ID"
        text request_detail "削除申請理由の詳細"
        timestamptz requested_at "申請日時"
        varchar(16) status "対応状況"
        integer reviewed_by FK "判断者ユーザーID"
        timestamptz reviewed_at "判断日時"
        text rejection_reason "却下理由"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    page_author_details {
        serial page_author_details_sequence_id PK "編集履歴明細ID"
        integer page_author_id FK "編集履歴本体ID"
        integer fix_item FK "修正項目"
        integer language_id FK "編集対象の言語ID"
        text fix_before "変更前"
        text fix_after "変更後"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
    }
    profile_badges {
        serial profile_badges_sequence_id PK "プロフィールバッジID"
        integer vtuber_profiles_id FK "VプロフィールID"
        integer badge_id FK "バッジID"
        timestamptz create_datetime "作成日"
        varchar(32) create_user "作成ユーザー"
        timestamptz update_datetime "更新日"
        varchar(32) update_user "更新ユーザー"
        boolean soft_delete_flag "論理削除フラグ"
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

---

## ENUM型定義

PostgreSQLの `CREATE TYPE` で定義するENUM型の一覧。

| 型名（物理名） | 論理名 | 値一覧 | 使用テーブル.カラム |
|---|---|---|---|
| `activity_target_enum` | 活動状態対象 | `vtuber`, `join_group` | `activity_status.target` |
| `likes_type_enum` | いいね種別 | `profile`, `edit` | `likes.likes_type` |
| `message_type_enum` | 文言種別 | `badge`, `activity_status`, `sns_support`, `report_reason`, `theme`, `user_role`, `delete_request_reason`, `screen_element`, `language` | `screen_word.message_id_table` |

### DDL例

```sql
CREATE TYPE activity_target_enum AS ENUM ('vtuber', 'join_group');
CREATE TYPE likes_type_enum AS ENUM ('profile', 'edit');
CREATE TYPE message_type_enum AS ENUM ('badge', 'activity_status', 'sns_support', 'report_reason', 'theme', 'user_role', 'delete_request_reason', 'screen_element', 'language');
```

---

## インデックス設計

### 基本方針
- PKはPostgreSQLが自動でインデックスを作成するため記載しない
- UNIQUE制約もPostgreSQLが自動でインデックスを作成するため別途不要
- FK列（外部キー）と絞り込み・ソートに使うカラムに作成する

### インデックス一覧

| No | テーブル物理名 | インデックス名 | 対象カラム | 種別 | 備考 |
|---:|---|---|---|---|---|
| 1 | screen_word | uq_screen_word_lang_type_message | language_physical_name, message_id_table, message_id | UNIQUE | 複合制約 |
| 2 | likes | uq_likes_do_profile | likes_do_user, likes_target_profile | UNIQUE | 複合制約 |
| 3 | likes | uq_likes_do_edit | likes_do_user, likes_target_edit | UNIQUE | 複合制約 |
| 4 | relation | uq_relation_from_to | node_from, node_to | UNIQUE | 複合制約 |
| 5 | vtuber_profiles_lang | uq_vtuber_profiles_lang_profile_lang | vtuber_profiles_id, lang | UNIQUE | 複合制約 |
| 6 | profile_tag | uq_profile_tag_profile_tag | vtuber_profiles_id, tag | UNIQUE | 複合制約 |
| 7 | profile_activity | uq_profile_activity_profile_activity | vtuber_profiles_id, activity | UNIQUE | 複合制約 |
| 8 | profile_images | uq_profile_images_profile_image | vtuber_profiles_id, image_id | UNIQUE | 複合制約 |
| 9 | profile_images | uq_profile_images_profile_order | vtuber_profiles_id, display_order | UNIQUE | 複合制約 |
| 10 | user_auth_accounts | uq_user_auth_accounts_service_provider | login_service_id, provider_user_id | UNIQUE | 複合制約 |
| 11 | profile_badges | uq_profile_badges_profile_badge | vtuber_profiles_id, badge_id | UNIQUE | 複合制約 |
| 12 | vtuber_profiles | idx_vtuber_profiles_user_id | user_id | 通常 |  |
| 13 | vtuber_profiles | idx_vtuber_profiles_join_group | join_group | 通常 |  |
| 14 | vtuber_profiles | idx_vtuber_profiles_activity_status | activity_status | 通常 |  |
| 15 | sns_link | idx_sns_link_profile | vtuber_profiles_id | 通常 |  |
| 16 | bbs_res | idx_bbs_res_profile | vtuber_profiles_id | 通常 |  |
| 17 | bbs_res | idx_bbs_res_user | user_id | 通常 |  |
| 18 | bbs_res | idx_bbs_res_datetime | res_datetime DESC | 通常 |  |
| 19 | page_author | idx_page_author_profile | vtuber_profiles_id | 通常 |  |
| 20 | page_author | idx_page_author_user | user_id | 通常 |  |
| 21 | movie_link | idx_movie_link_profile | vtuber_profiles_id | 通常 |  |
| 22 | profile_report | idx_profile_report_profile | vtuber_profiles_id | 通常 |  |
| 23 | profile_report | idx_profile_report_user | user_id | 通常 |  |
| 24 | likes | idx_likes_target_profile | likes_target_profile | 通常 |  |
| 25 | likes | idx_likes_target_edit | likes_target_edit | 通常 |  |
| 26 | images_contents | idx_images_contents_user | user_id | 通常 |  |
| 27 | profile_images | idx_profile_images_image | image_id | 通常 |  |
| 28 | user_auth_accounts | idx_user_auth_accounts_user | user_id | 通常 |  |
| 29 | profile_delete_requests | uq_profile_delete_requests_pending | user_id, vtuber_profiles_id | 部分UNIQUE | WHERE status = 'pending' |
| 30 | profile_delete_requests | idx_profile_delete_requests_profile_status | vtuber_profiles_id, status | 通常 |  |
| 31 | profile_delete_requests | idx_profile_delete_requests_reason | delete_request_reason_id | 通常 |  |
| 32 | profile_delete_requests | idx_profile_delete_requests_reviewer | reviewed_by | 通常 |  |
| 33 | page_author_details | uq_page_author_details_common | page_author_id, fix_item | 部分UNIQUE | WHERE language_id IS NULL |
| 34 | page_author_details | uq_page_author_details_language | page_author_id, fix_item, language_id | 部分UNIQUE | WHERE language_id IS NOT NULL |
| 35 | page_author_details | idx_page_author_details_parent | page_author_id | 通常 |  |
| 36 | page_author_details | idx_page_author_details_item | fix_item | 通常 |  |
| 37 | page_author_details | idx_page_author_details_language | language_id | 通常 |  |
| 38 | profile_badges | idx_profile_badges_badge | badge_id | 通常 |  |
| 39 | page_author_reports | idx_page_author_reports_target | page_author_id | 通常 |  |
| 40 | page_author_reports | idx_page_author_reports_user | user_id | 通常 |  |

## 採番ルール

URLや画面表示に使う人間が読めるIDの自動払い出しルール。  
DB内部の連携はIDで行い、このIDはURL・表示用途のみ。

| カラム | テーブル | フォーマット | 例 | 実装方式 |
|---|---|---|---|---|
| `vtuber_profiles_id` | `vtuber_profiles` | `v` + 7桁ゼロ埋め連番 | `v0000001` | シーケンス + 関数 |
| `user_id` | `users` | `u` + 7桁ゼロ埋め連番 | `u0000001` | シーケンス + 関数 |

プロフィールのURL用IDは初期値の発行後に利用者が変更できる。Excelの`mirai001`等は変更後の例。ユーザーIDのサンプル`u0000001`等は自動採番形式に一致する。ユーザーIDは8文字のまま、プロフィールURL用IDは最大30文字とする。一意制約を維持する。許可文字は半角英数字と `_`・`-`・`.`・`·`（U+00B7）。日本語は対象外。大文字・小文字を区別し、`Mirai`と`mirai`は別IDとして登録できる。入力した表記を保存し、URL検索は完全一致とする。小文字変換や大小文字を無視した検索は行わない。DB列に`COLLATE "C"`を明示し、UNIQUEも大小文字を区別する。1〜30文字とし、半角英数字を最低1文字含むこと。許可記号は先頭・末尾・連続で使用できる。空文字・記号だけのIDは不可。ID変更後の旧URLからの自動転送は行わず、転送用の旧ID管理テーブルも作成しない。URLの解決には現在のIDのみを使用する。通常の編集履歴にはprofile_url_idの変更前・変更後を引き続き保存し、転送には使用しない。

採番範囲は1～9,999,999。上限で停止し、桁あふれによる切り詰めや再利用を防ぐ。

### DDL例

```sql
-- vtuber_profiles_id 用シーケンス
CREATE SEQUENCE vtuber_profiles_id_seq START 1 MAXVALUE 9999999 NO CYCLE;

CREATE OR REPLACE FUNCTION generate_vtuber_profiles_id()
RETURNS VARCHAR(8) AS $$
BEGIN
    RETURN 'v' || LPAD(nextval('vtuber_profiles_id_seq')::TEXT, 7, '0');
END;
$$ LANGUAGE plpgsql;

-- users.user_id 用シーケンス
CREATE SEQUENCE users_id_seq START 1 MAXVALUE 9999999 NO CYCLE;

CREATE OR REPLACE FUNCTION generate_users_id()
RETURNS VARCHAR(8) AS $$
BEGIN
    RETURN 'u' || LPAD(nextval('users_id_seq')::TEXT, 7, '0');
END;
$$ LANGUAGE plpgsql;
```

テーブル作成時のDEFALT設定例：

```sql
vtuber_profiles_id VARCHAR(30) COLLATE "C" NOT NULL UNIQUE DEFAULT generate_vtuber_profiles_id()
user_id            VARCHAR(8) NOT NULL UNIQUE DEFAULT generate_users_id()
```

---

## マイグレーション管理方針

V001〜V008は2026-12-31にローカル開発DBへ適用済み。本番は未適用。適用済みファイルを変更せず、以後のスキーマ変更は追加マイグレーションで管理する。

`DB/DDL/`のV001〜V008をファイル名順に実行する。V003で採番・既定値関数を作成してから、V004で動的テーブルを作成する。この順序は空のDBの初期構築用であり、既存の開発DBには再適用しない。

| 順序 | ファイル | 内容 |
|---|---|---|
| V001 | V001__init_enum_types.sql | ENUM型 |
| V002 | V002__init_master_tables.sql | 静的テーブル |
| V003 | V003__init_sequences_functions.sql | 採番・既定値関数 |
| V004 | V004__init_content_tables.sql | 動的テーブル |
| V005 | V005__init_indexes.sql | インデックス |
| V006 | V006__init_triggers.sql | 監査・活動状態制約トリガー |
| V007 | V007__init_master_data.sql | 画像に依存しないマスターと表示文言 |
| V008 | V008__init_comments.sql | テーブル・カラムコメント |

SNS12件と対応する表示文言24件は、画像準備後に[追加投入SQL](../../DB/seed/sns_support_after_images.sql)を実行する。手順と未実施項目は[DB構築案内](../../DB/README.md)を参照。

### page_author_reports（編集履歴通報）

| No | カラム物理名 | カラム論理名 | 型 | PK | FK | FK参照先 | 非NULL | Unique | デフォルト | 備考 |
|---:|---|---|---|---|---|---|---|---|---|---|
| 1 | page_author_reports_sequence_id | 編集履歴通報ID | serial | x |  |  | x | x(PK制約) | SEQUENCE |  |
| 2 | user_id | ユーザーID | integer |  | x | users.users_sequence_id |  |  |  | 型はFK参照先と同じ整数型 |
| 3 | page_author_id | 編集履歴ID | integer |  | x | page_author.page_author_sequence_id | x |  |  | 型はFK参照先と同じ整数型 |
| 4 | report_reason_physical_name | 通報理由(物理名) | integer |  | x | report_reason.report_reason_sequence_id | x |  |  | 型はFK参照先と同じ整数型 / 画面入力必須: x |
| 5 | report_detail | 詳細 | text |  |  |  | x |  |  | 画面入力必須: x |
| 6 | report_datetime | 通報日時 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 7 | create_datetime | 作成日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 8 | create_user | 作成ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 9 | update_datetime | 更新日 | timestamptz |  |  |  | x |  | CURRENT_TIMESTAMP |  |
| 10 | update_user | 更新ユーザー | varchar(32) |  |  |  | x |  | CURRENT_USER | 物理名を保存 |
| 11 | soft_delete_flag | 論理削除フラグ | boolean |  |  |  | x |  | FALSE |  |

通報理由は既存のreport_reasonを共用する。詳細は空文字・空白文字のみを不可とする。user_idのNULL許可はプロフィール通報に合わせるが、ローカルAPIでは固定テストユーザーを保存する。対象プロフィールは編集履歴から取得し、重複して保持しない。

通報の有効件数はpage_author.report_countへDBトリガーで反映する。追加・論理削除・復帰・物理削除と件数更新を同一トランザクションで処理する。移行前の件数は保持し、過去の本文は推測で作らない。利用者・履歴の組にUNIQUEは設けず、プロフィール通報と同じく再送は別件として扱う。対象履歴・所属プロフィール・理由が有効であることはAPIで検証する。

インデックス: idx_page_author_reports_target(page_author_id)、idx_page_author_reports_user(user_id)。共通監査トリガーも適用する。追加DDLはV009__add_page_author_reports.sql。
