# Vtuber名鑑

React・Next.js・PostgreSQLで開発中のプロフィール投稿サイト。

## 現在の状態

- 現行DB設計の36テーブルと開発用テストデータを、Dockerのローカル開発DBへ投入済み。
- SNSアイコン12件・プロフィール画像2件をDockerボリュームに保存し、ローカルで配信する。
- プロフィールの一覧・詳細・登録・編集・画像アップロードは開発DBへ接続済み。保存はローカル開発用ユーザーで行う。本番認証・GCS対応は未実装。詳細は[プロフィールAPI](DB/docker/profile-api.md)を参照。

- プロフィール通報・削除申請もDBへ保存。[仕様・検証](DB/docker/reports-api.md)を参照。申請だけではプロフィールを削除しません。
- プロフィール・個別の編集履歴へのいいね、コメント投稿と自分の投稿履歴もDBへ接続済み。[仕様・検証](DB/docker/interactions-api.md)を参照。

マイページのユーザー名・匿名表示設定もDBへ保存する。[仕様・検証](DB/docker/account-api.md)を参照。

「最近あなたが編集したVTuber」も編集履歴から取得する。[仕様・検証](DB/docker/recent-edits-api.md)を参照。

お問い合わせは[ローカルDBへ保存](DB/docker/contact-api.md)する。メール送信・返信は未実装。

DBの正本・投入手順は[DB/README.md](DB/README.md)、環境の詳細は[ローカル開発環境](DB/docker/README.md)を参照。

## 起動

Docker Desktopを起動する。必要に応じて設定見本をコピーし、ポート等を変更する。設定ファイルなしでもローカル開発用の既定値で起動できる。

```sh
cp .env.example .env
```

### アプリもDockerで起動

```sh
docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
```

`docker-compose.dev.yml`は共通構成への追加設定なので、単独では使用しない。

| サービス | アクセス先（既定値） |
|---|---|
| アプリ | http://localhost:3000 |
| PostgreSQL | localhost:5432 / DB: vtuber_meikan |
| pgAdmin | http://localhost:8080 |
| 画像配信 | http://localhost:8081/system/sns/google.svg |

pgAdminの初期ログインは`admin@example.com` / `admin`。登録済みサーバー「Vtuber名鑑 ローカル開発」のDBパスワードは`password`。これらはローカル開発用の既定値で、`.env`から変更できる。

### アプリをホスト側で起動

Node.js 20以上を使用する。

```sh
docker compose up -d
npm ci
npm run dev
```

すでにDocker内のアプリが起動している場合は、先に次で止める。

```sh
docker compose -f docker-compose.yml -f docker-compose.dev.yml stop app
```

## 状態確認・停止

```sh
docker compose -f docker-compose.yml -f docker-compose.dev.yml ps
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs --tail 100
# コンテナを停止・削除する。DBと画像のボリュームは残す。
docker compose -f docker-compose.yml -f docker-compose.dev.yml down
```

既存データを残す運用では`down -v`を使用しない。DDLやサンプルを変更しても、既存ボリュームへの再投入は自動では行わない。

## データベースと画像

旧`init.sql`は現行環境では使用しない。空のDBボリュームへの初回起動時に`DB/DDL/V001〜V009`、SNS、コンテンツの順で投入する。新しいComposeプロジェクト名は`vtuber-meikan-local-v2`。旧環境のボリュームを削除・移行する処理は含まない。

設定項目は[.env.example](.env.example)を参照。画像URLは環境の配信ベースURLとDBの`gcs_object_name`を組み合わせる。DBの`gcs_bucket`・`cdn_url`列をなくす設計変更はまだ実施しておらず、現在は環境別の保存先名を投入時に渡し、`cdn_url`はNULLとしている。

## 検証

```sh
# Python 3とopenpyxlが必要。隔離した一時PostgreSQLで投入を検証する。
python3 DB/seed/verify_postgres_seed.py
```

常用環境は2026-12-31に初期投入、画像14件の配信、DB・画像コンテナ再作成後のデータ保持を確認。プロフィールAPIと画面のDB連携・同時更新は、[別途検証済み](DB/docker/profile-api.md)。

### 型チェック・本番向けビルド

```sh
# 起動中の開発コンテナで、アプリ全体の型を確認する。
docker compose -f docker-compose.yml -f docker-compose.dev.yml exec -T app npm run typecheck

# 開発サーバーの.nextやDBを変更せず、依存関係の再インストールからビルドする。
docker build --target builder -t vtuber-meikan-build-check .
```

2026-12-31、全体の型チェックと、依存関係を入れ直したDocker環境での本番向けビルド（全ページ生成）を確認済み。

React 18に対応する型定義を明示し、TypeScriptのモジュール解決は[バンドラー向け設定](https://www.typescriptlang.org/tsconfig/moduleResolution.html)を使用する。[Next.jsの型エラー無視設定](https://nextjs.org/docs/14/app/api-reference/next-config-js/typescript)は解除済みで、型エラーがあればビルドも失敗する。

## ライセンス

MIT License
