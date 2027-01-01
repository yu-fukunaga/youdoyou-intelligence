---
id: "0051"
status: "done"
created: "2027-01-01T07:55:45.000Z"
modified: "2027-01-01T09:04:33.000Z"
completedAt: "2027-01-01T09:04:33.000Z"
labels: ["client"]
epic: "🐤 リファクタリング"
order: ""
---

# 共有している状態を Store に移す

## Overview

アプリ全体で共有している状態を、`WorkLogDraftStore` と同じ `@Observable` の Store に揃える。
外枠（0050）と、続くトピックと記録の画面を、この Store の上に作れるようにする。

---

## Details

### 方針

- 0050 より先にやる。
- 見た目と動作は変えない。
- View には `.environment(_:)` で渡し、`@Environment(型.self)` で受け取る。

### このノートでやらないこと

- `ReportViewModel`。集計をサーバーに移し、画面を作り直すときになくす。
- `WorkLogDetailViewModel`。記録の詳細と編集を作り直すときになくす。`AppState` を受け取っている部分だけ直す。

### わかっていること

- `AppState` の中身はトピックの一覧と `WorkTopicRepository` だけ。
- 記録の3つの ViewModel（`WorkLogViewModel` / `WorkLogQuickStartViewModel` / `WorkLogStatsViewModel`）は、それぞれ同じ一覧を監視している。違うのは一覧からの計算だけ。
- `StopWatch` はどこからも使われていない。
- `@Environment(型.self)` は、渡し忘れてもビルドは通り、画面を開いたときにクラッシュする。シートを含めて、画面を実際に開いて確認する。

---

## Operation

各 Task の完了条件には、`make client/build-package`（iOS と macOS）と `make client/test-ios` が通ることを含む。

### Task 1: AppState を WorkTopicStore にする

- `AppState` を `WorkTopicStore` に改名し、`@Observable` にする。使っている View をすべて切り替える。
- 完了条件: トピックの一覧、追加、編集、削除が今と同じように動く。

### Task 2: MainView をなくし、OS 別の View で Store を作る

- `RootView` で OS を分岐し、`IOSMainView(uid:)` か `MacOSMainView(uid:)` を直接出す。`MainView` は削除する。
- Store は、使う側の OS 別の View が `@State` で作る。macOS はまだどの Store も使っていないので作らない。
- `.id(user.id)` は `RootView` で OS 別の View に付ける。ユーザーが変わったときに Store を作り直すため。
- 完了条件: iOS の表示と動作が今と同じ。サインアウトしてログインし直しても、トピックが表示される。

### Task 3: 記録の3つの ViewModel を WorkLogStore と Domain に分ける

- `WorkLogStore` を作る。持つのは記録の一覧と監視だけにする。監視は画面ごとではなく、`WorkTopicStore` と同じく `IOSMainView` で始めて止める。
- 計算は Domain に移す。記録1件の長さ、ある日の記録の絞り込み、合計時間、時間帯ごとの長さ、最近使ったトピック。日付とカレンダーは引数で受け取り、テストを書く。
- 見せ方は View に置く。時間の表示の形、時間帯ごとの長さから濃さへの変換、今の時刻の線。
- 3つの ViewModel と `StopWatch` を削除する。
- 完了条件: Home と記録一覧の表示が今と同じで、記録を追加すると両方に反映される。Domain の計算のテストが通る。

### Task 4: AuthState を AuthStore にする

- `AuthState` を `AuthStore` に改名し、`@Observable` にする。使っている View をすべて切り替える。
- 完了条件: サインインとサインアウトで画面が切り替わる。`make client/test-ios-ui` が通る。

### Task 5: NavigationState をなくす

- 記録シートの開閉は `IOSMainView` の `@State` で持つ。
- 設定シートの開閉は `UserIconButton` の `@State` で持つ。
- 完了条件: 計測中のバナーから記録シートが、ユーザーアイコンから設定シートが開く。
