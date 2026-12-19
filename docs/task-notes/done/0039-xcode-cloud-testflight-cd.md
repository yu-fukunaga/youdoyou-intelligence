---
id: "0039"
status: "done"
created: "2026-10-11T14:58:57.000Z"
modified: "2026-12-19T16:49:56.000Z"
completedAt: "2026-12-19T16:49:56.000Z"
labels: ["client"]
epic: "🦔 品質基盤整備"
order: ""
---

# Xcode Cloud で TestFlight 配信の CD 構築 devのみ

## Overview

テスト環境配信と本番リリースの手順・バージョン管理を整理し、Xcode Cloud → TestFlight の CD で実機にアプリが届くようにする。

---

## Details

### 配信方針(dev / prod)
- dev(Test): main マージごとに配信する。PR は更新ごとには配信せず、確認したいときに Xcode Cloud で PR を選んで手動開始する。
- prod(Release): リリースタグ作成時に配信する。このtaskでは実施しない。まだ本番環境がないため。

### PR からの配信を手動開始にした経緯
- PR のラベルをきっかけに配信する案もあったが、Xcode Cloud の開始条件にラベルはない。
- GitHub Actions から App Store Connect API で起動すればできるが、認証情報を GitHub に置くことになるため見送った。

### GoogleService-Info.plistの扱い
- 原本は 1Password に置き、リポジトリ内には gitignore の対象としても置いたままにしない。
- Xcode Cloud ではシークレットから、ローカルでは make で 1Password から取り出す。どちらもビルド時に `.app` へ移動する。
- エミュレーターの設定はダミー値なのでコードに書き、plist を不要にする。

---

## Operation

### Task1: Firebase の設定ファイルをリポジトリに置かない形にする

- `make client/firebase-config` で dev の plist を 1Password から取り出し、`make client/firebase-config-clean` で消す。
- `YouDoYou_Dev` のビルド時に plist を `.app` へ移動する。取り出しが必要なのは、初回とクリーンビルドの後だけ。
- `REVERSED_CLIENT_ID` はビルド時に plist から読み、`.app` の `Info.plist` に書き込む。このため xcconfig は廃止する。
- このビルドフェーズは、ウィジェットの埋め込みより後に置く。前に置くと依存が循環してビルドできない。

### Task2: Xcode Cloud で plist を復元する

- `client/ci_scripts/ci_post_clone.sh` がシークレットから plist を復元する。ディレクトリ名とファイル名は Xcode Cloud で決まっている。
- シークレット名は環境によらず `GOOGLE_SERVICE_INFO_BASE64` に統一し、ワークフローごとに値を登録する。

```
$ op read "op://Private/youdoyou-intelligence-dev/GoogleService-Info.plist" | base64 | pbcopy
```

### Task3: Xcode Cloud のワークフローを設定する(リポジトリの変更なし)

公式ドキュメント
- https://developer.apple.com/documentation/xcode/getting-started-with-xcode-cloud

設定
- 自動開始: main の変更
- 手動開始: main と PR
- 配信先: TestFlight の内部テスト

確認結果
- PR からの手動開始で archive と TestFlight への配信が成功し、実機に届いた(ビルド 6)。
- TestFlight に「テスターから削除された」と表示されたが、テストを停止して招待し直すと解消した。
