# 開発用画像（Figma資料から流用）

2026-12-30の合意に基づき `.design/figma_ai` で使われている素材を保存した。元資料は変更していない。

- `system/sns/`：SNS12件。GoogleはLoginPage.tsx、残り11件はSnsLinksEditor.tsxのSVGを抽出。形状・色を保持し、JSX属性だけをSVG用に変換した。Figma側のtwitcastingはDBのtwicasに対応する。
- `contents/profiles/`：sampleData.tsが参照するPNG2件。星空みらいはotaku_girl_fashion.png、雪華ユキはasobu_cat_shadow.png。同一URLの繰り返しは1枚として扱い、表示順位は1とする。
- `manifest.json`：元ファイル・外部URL・対応名・寸法・容量・SHA-256。keyのfigma-profile番号はFigma資料内の識別子で、DBの採番IDではない。

## DB投入と配置

このディレクトリは開発用の素材原本。Docker構築時にsystem/とcontents/以下を画像保存先へ配置し、manifestのpathを基準にオブジェクトパスを解決する。配信URL・ボリューム配置は構築時に設定する。

SNSは空の開発DBへV001〜V008を適用した後、`psql -v ON_ERROR_STOP=1 -v system_bucket=環境の保存先名 -f DB/seed/figma_sns_images.sql` で画像12件とSNS12件・文言24件を同じ接続で投入する。採番結果を一時対応表へ渡すため、Excelの画像ID見本に依存しない。現行DDLの必須gcs_bucketへ環境値を渡す暫定方式であり、環境設定への移行時に更新する。cdn_urlはNULLとし、未確定の配信URLを作らない。

初回投入専用。SNS投入に失敗した場合は画像投入済みの可能性があるため、同スクリプトを無条件に再実行しない。プロフィール用のimages_contents/profile_imagesと追加履歴は、[コンテンツ投入SQL](../README.md)に含めた。mirai001・yuki0001の実IDと各紐付けユーザーの実IDを解決して関連づける。2026-12-31に新規ローカル開発DBへ投入し、Dockerボリューム配置と画像配信を確認済み。旧環境の既存DBへは適用していない。

## 出典

SVGは上記の既存ソース内の表現をそのまま流用しており、公式ロゴとの一致を新たに保証するものではない。PNGはmanifest記載の既存参照URLから取得した。既存のATTRIBUTIONS.mdにあるUnsplashの記載を、この2件のPNGの出典として流用していない。
