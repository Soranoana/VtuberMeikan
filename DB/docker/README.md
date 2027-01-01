# ローカル開発環境

2026-12-31構築。Composeプロジェクトは`vtuber-meikan-local-v2`。既存の旧プロジェクトやボリュームは操作しない。

## サービスと保存先

| サービス | 用途 | 永続化 |
|---|---|---|
| postgres | PostgreSQL 15、現行DDL36テーブル | postgres_data_v2 |
| image-init | 初期画像をファイル単位で配置。既存ファイルは上書きしない | images_data_v2 |
| images | Nginxで画像を読み取り専用配信 | images_data_v2 |
| pgadmin | DB管理画面 | pgadmin_data_v2 |
| app（追加Compose） | Next.js開発サーバー | node_modules・.next専用ボリューム |

ボリューム名にはComposeプロジェクト名が付く。ホストへの公開先は127.0.0.1に限定する。image-initの終了コード0は正常終了で、常駐する必要はない。

PostgreSQLの公式初期化機構は[空のデータ領域でのみ初期化処理を実行する](https://hub.docker.com/_/postgres)。`10-init.sh`はDDL9本→SNS画像とSNS→コンテンツ146行の順で投入する。SQLエラー時は停止し、すべて成功したときだけ初期化完了マーカーを保存する。DBのhealthcheckは完了マーカーとTCP接続を確認し、投入途中のDBをreadyとしない。[Composeの依存条件](https://docs.docker.com/compose/how-tos/startup-order/)により、pgAdminはDB準備完了後、画像配信は画像配置成功後、アプリはDB・画像配信の準備完了後に起動する。

## 環境設定

`.env.example`を必要に応じてリポジトリルートの`.env`へコピーする。既定値のままならコピー不要。Compose用の`.env`と、ホストでNext.jsを動かす際の`.env.local`は別の設定ファイルである。

| 変数 | 既定値・意味 |
|---|---|
| DB_PORT / DB_NAME / DB_USER / DB_PASSWORD | 5432 / vtuber_meikan / postgres / password |
| PGADMIN_PORT / PGADMIN_EMAIL / PGADMIN_PASSWORD | 8080 / admin@example.com / admin |
| APP_PORT | 3000 |
| IMAGE_HTTP_PORT | 8081 |
| IMAGE_STORAGE_DRIVER | local（現在のComposeはローカル専用） |
| IMAGE_LOCAL_ROOT | アプリ内の`/var/lib/vtuber-images` |
| IMAGE_SYSTEM_BUCKET | local-system。現在のDB列に投入する環境別の保存先名 |
| IMAGE_CONTENTS_BUCKET | local-contents。同上 |
| IMAGE_SYSTEM_BASE_URL / IMAGE_CONTENTS_BASE_URL | 省略時は`http://localhost:${IMAGE_HTTP_PORT}`。必要に応じて上書き可能 |

画像パスは`system/sns/...`と`contents/profiles/...`。ボリューム内でもこの階層を保持し、URLはベースURL＋`/`＋DBのオブジェクトパスで組み立てる。ローカルにはGCSバケットを作らない。保存先名・配信ベースURLは環境設定で管理するが、GCS切り替えの実装と、Excel・DDLからgcs_bucket/cdn_url列を削除する変更は未実施。現行DDLを保った段階的な構築である。

pgAdminにはHost=`postgres`の接続先を登録済み。DB_USERを変更した場合は登録サーバーのUsernameも変更する。初回作成後にDB_PASSWORD等の値だけを変えても、既存DB内のアカウントは自動更新されない。

## 再起動・構成変更

起動・停止のコマンドは[ルートREADME](../../README.md)を参照。アプリも起動した環境では2つのComposeファイルを指定して操作する。

- 再起動・コンテナ再作成ではDBの初期投入を繰り返さず、既存データを保持する。
- DDL・サンプル変更時は自動再投入しない。適用方法を決めてから実行する。
- 初期化に失敗した場合はログを確認する。未完了マーカーによりDBがunhealthyになる。データ領域を削除して自動やり直しする処理はない。
- 初期画像に追加があった場合は`docker compose run --rm image-init`で不足分をコピーできる。同名の既存ファイルは更新しない。
- DBのみ構成とアプリ込み構成を交互に使うと、アプリがorphanとして表示されることがある。ボリューム削除や`--remove-orphans`による解消は不要。

## 今回の確認結果

- DB35テーブル、ユーザー19件、プロフィール6件、SNS12件、表示文言158件、プロフィール画像2件を確認。
- 画像14件についてHTTPの内容・MIME・SHA-256が素材manifestと一致。
- postgresとimagesのコンテナを再作成し、35テーブルの全行（監査列を含む）と画像14件が変わらないことを確認。
- pgAdmin、アプリのトップ画面、既存プロフィールAPIのHTTP 200応答を確認。その後、プロフィール画面・APIをDBへ接続した（[仕様と検証](profile-api.md)）。

開発DBは構築済みで継続利用できる。本番DBは構築していない。

2027-01-01: 編集履歴通報用のV009を追加。既存DBにはV009のみを追加適用し、初期化済みボリュームを削除しない。手順は[DB README](../README.md)を参照。
