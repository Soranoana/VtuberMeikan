# 現行DB設計と初期DDL

正本は[DB設計.xlsx](../.design/DB/DB設計.xlsx)。[定義書](../.design/DB/DB設計.md)と[確認記録](../.design/DB/設計確認記録.md)を併読する。現行DDLは2026-12-31にローカル開発DBへ適用済み。本番は未適用。

## 初期構築の順序

1. 空の開発DBでDDL/V001〜V008を番号順に実行する。エラー時は停止する設定を使用する。
2. 環境別の画像保存設定を決め、[Figmaから保存した開発用画像](seed/assets/README.md)を画像保存先へ配置する。
3. seed/figma_sns_images.sqlを環境のsystem_bucketを指定して実行する。画像の採番IDから一時対応表を作り、同じ接続でsns_support_after_images.sqlを呼び出す。初回投入専用。詳しい手順・失敗時の注意は画像READMEを参照する。
4. [テストデータ投入手順](seed/README.md)に従い、seed/content_samples.sqlをcontents_bucket指定で実行する。Excelサンプルと画像・追加履歴の計146行を、実IDへ解決して投入する。
5. PostgreSQLで制約・トリガー・同時更新・APIの動作を検証する。

V007は画像非依存のマスター77件と表示文言134件。追加SQLはSNS12件と表示文言24件。画像パスは開発用画像のmanifestに記録し、画像IDは投入時の採番結果を使う。language_imageのNULLは任意項目としてExcelどおり保持する。

## 開発環境構築時の作業

- [ローカル開発環境](docker/README.md)を構築済み。旧init.sqlを参照せず、空の新規ボリュームへ現行DDL・テストデータを投入する。旧環境のDB・ボリュームは変更していない。
- 画像14件を永続ボリュームへ配置し、配信を確認済み。保存先名・配信URLを環境設定へ用意した。gcs_bucket/cdn_url列の削除とAPI/GCS対応は[画像ストレージ設計](../.design/DB/画像ストレージ設計.md)に従う次の工程。
- SNS12件のSVG・プロフィールPNG2件、SNS投入SQL、画像の関連づけを含むコンテンツ146行の投入SQLを準備済み。SQLiteモデルに加え、PostgreSQL 15.14の一時DBで通常採番・採番位置をずらした実投入を検証済み。常用開発DBでも初期投入とコンテナ再作成後の保持を確認済み。APIのDB接続・同時更新の検証とPV・バッジのバッチ実装は未実施。
- 正本の物理名はそのまま使用する。response_statusのpendding等を独断で改名しない。
