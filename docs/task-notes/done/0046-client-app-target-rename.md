---
id: "0046"
status: "done"
created: "2026-12-06T06:16:21.000Z"
modified: "2026-12-06T11:29:19.000Z"
completedAt: "2026-12-06T11:29:19.000Z"
labels: ["client"]
epic: "🐤 リファクタリング"
order: ""
---

# アプリターゲットを YouDoYou に改名し、1ターゲットでマルチプラットフォーム対応する前提に揃える

## Overview

macOS 版は iOS 版と Bundle ID を共有する方針のため、プラットフォームごとにターゲットを分けず、1つのアプリターゲットで iOS/macOS に対応する構成にする。ターゲット名 `YouDoYou_iOS` を `YouDoYou` に改名し、関連する名前を追従させる。

---

## Details

- 0021 では将来の macOS 版を別ターゲット(`YouDoYou_macOS`)とする命名にしていたが、Bundle ID 共有(Universal Purchase)の方針とは1ターゲット構成の方が合う
- Xcode Cloud のプロダクトはターゲット単位で作られ、プロダクト名はターゲット名になる。1プロダクトは1つの Bundle ID(App Store Connect のアプリ)に紐づく
- 同一ターゲットで構成ごとに Bundle ID を分けた状態で2つ目のプロダクトを登録すると、既存プロダクトの紐付けが付け替わる報告がある(Apple Developer Forums thread 839723)
- 現在の Xcode Cloud プロダクト `YouDoYou_iOS` は dev(`jp.co.youdoyou.client.dev`)に紐づいている。ビルドは未実行
- 追従が必要な箇所
  - `project.pbxproj`(ターゲット名・参照)
  - フォルダ `client/YouDoYou_iOS/`、`client/YouDoYou_iOS_UITests/`
  - スキーム `YouDoYou_iOS_Test.xcscheme`、`YouDoYou_WidgetsExtension.xcscheme`
  - テストプラン `YouDoYou_iOS_Test.xctestplan`
  - `client/Makefile` の `-scheme YouDoYou_iOS_Test`
  - Xcode Cloud のプロダクト `YouDoYou_iOS` と `xcshareddata/xcodecloud/manifest.json`
- macOS のビルド先を実際に追加するのはこのタスクの範囲外
- 0039(Xcode Cloud で TestFlight 配信)の prod プロダクト作成は、このタスクの改名後に行う

---

## Operation
