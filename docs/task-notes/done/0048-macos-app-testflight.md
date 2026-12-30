---
id: "0048"
status: "done"
priority: "medium"
assignee: null
epic: "🍀 機能追加・改善"
dueDate: null
created: "2026-12-29T05:43:02.000Z"
modified: "2026-12-29T16:37:28.000Z"
completedAt: "2026-12-29T16:37:28.000Z"
labels: ["client"]
order: "a0"
---
# macOS 版アプリを TestFlight で配信する

## Overview

macOS 版のネイティブアプリを用意し、iOS 版と同じく Xcode Cloud → TestFlight で Mac に届くようにする。
機能画面は大幅に改修する予定なので、まずはログインと空のサイドバーだけの状態で、配信の流れを先に通す。

---

## Details

### 方針
- 直接配布ではなく TestFlight で配信する。更新の配布を自前で用意せずに済み、iOS 版の仕組みに乗せられるため。
- iPad 版を Mac で動かす形にはせず、ネイティブで作る。
- 今のアプリターゲットに macOS を追加し、Mac 専用のターゲットは作らない。Bundle ID と Firebase の設定スクリプトを共用するため。
- ログイン後の画面だけ OS で分ける。iOS は今のタブのまま、macOS はサイドバーにする。
- 既存の機能画面は macOS では表示せず、macOS 対応もしない。
- 対象は dev のみ。

### わかっていること
- 共通パッケージは macOS 26 も対象で、Google ログインには macOS 用の分岐がある。
- Debug では Google ログインが無効で、エミュレーターのテストユーザーだけが使える。Google ログインを確認できるのは、dev に接続するビルドから。

---

## Operation

### Task 1: アプリターゲットを macOS に対応させる

- 対応プラットフォームに macOS を追加し、起動処理を macOS でも動く形にする。
- App Sandbox、通信の許可、ログインに必要な Keychain の設定を追加する。
- ウィジェットは Live Activity 用なので、macOS のビルドから外す。
- 完了条件: Mac で起動し、テストユーザーでログインできる。iOS のビルドとテストも通る。

#### 進み具合(2026-12-29 完了、`faacfd6`)

Xcode の GUI でプロジェクト設定を変更した。

- [x] アプリターゲットの対応プラットフォームに macOS を追加
- [x] App Sandbox、Hardened Runtime、外向き通信の許可を Debug / Test / Release に設定。GUI で Mac を追加しただけでは Release に入らなかったので、個別に追加した
- [x] 内向き通信の許可はオフ。アプリが接続を待ち受けることはないため
- [x] ウィジェットの依存と埋め込みを iOS だけに限定
- [x] 対応 macOS の下限を 27.0 に設定。iOS の下限と同じく PROJECT 側に置いた。macOS 26 の Mac では起動できない
- [x] Runpath Search Paths に Mac 用の `@executable_path/../Frameworks` を追加。iOS とアプリ内のフォルダ構造が違うため
- [x] 起動処理(`YouDoYouClientApp.swift`)を iOS / macOS 共通の形に変更
- [x] Keychain Sharing を追加。ない状態では、Mac でのログインが Keychain のエラーで失敗した
- [x] Mac でテストユーザーのログインを確認。iOS のビルドとテストも通った
- `SDKROOT` は `iphoneos` のままで、Mac 向けのビルドも通った

### Task 2: ログイン後のサイドバー画面を作る

- 中身が空のサイドバーを出す。ログインの確認を繰り返せるように、ログアウトだけ置く。
- 完了条件: ログインするとサイドバーが出て、ログアウトするとログイン画面に戻る。

#### 進み具合(2026-12-29 完了、`87a82ff`)

- [x] Mac 用のデザインに合わせ、「記録」(記録一覧、トピック)と「AI」(スレッド、AI会議、模擬面接)の5項目を置いた
- [x] AIメンバーは、デザインでサイドバーの入口が仮の扱いなので入れていない
- [x] ログアウトはデザインに置き場所がないので、右側のダミー画面に仮で置いた
- [x] Mac で動作を確認

### Task 3: 配布に必要なアイコンとアプリカテゴリを追加する

- 完了条件: macOS のアーカイブが通る。

#### 進み具合(2026-12-30 完了、`d5d67d2`)

- [x] アプリカテゴリを Productivity に設定
- [x] アイコンを Icon Composer の `.icon` に移行し、iOS と macOS で共用。PNG のアイコンセットでは、Dock で灰色の台の上に載った表示になった
- [x] ロゴの SVG を、中心と角度が揃った形に作り直した。線のままだと Icon Composer で余計な線が出るので、アウトライン化してから書き出す
- [x] Debug 用のアイコン名を `AppIcon-Local` から `AppIcon-Emu` に変更
- [x] YouDoYou_Dev スキームで macOS のアーカイブが通った。手元でアーカイブする前には、毎回 `make client/firebase-config` が必要

### Task 4: App Store Connect と Xcode Cloud に macOS を追加する(リポジトリの変更なし)

- dev のアプリに macOS プラットフォームを追加する。
- Xcode Cloud の dev ワークフローに macOS のアーカイブと、TestFlight の内部テストへの配信を追加する。
- 完了条件: TestFlight から Mac にインストールし、Google ログインできる。

#### 進み具合(2026-12-30 完了)

- [x] App Store Connect の dev アプリに macOS プラットフォームを追加
- [x] Xcode Cloud の `TestFlight` ワークフローに、macOS のアーカイブと内部テストへの配信を追加
- [x] PR #146 を対象に手動でビルドし、iOS / macOS の両方が TestFlight に届いた(ビルド11)
- [x] TestFlight から Mac にインストールし、Google ログインとログアウトを確認
- 最初の Google ログインは `keychain error` で失敗した。GoogleSignIn 8.0.0 は macOS ではログインキーチェーンに `auth` / `OAuth` という固定の名前で保存するため、別のアプリが作った同名の項目があると保存できない。その項目を削除すれば解決し、コードの変更は不要
- Mac の TestFlight には iOS 版も表示される。インストールする前に、右上の表示が macOS になっているか確認する
