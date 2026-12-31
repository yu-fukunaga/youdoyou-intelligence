---
id: "0049"
status: "done"
created: "2026-12-30T14:55:31.000Z"
modified: "2026-12-31T13:49:53.000Z"
completedAt: "2026-12-31T13:49:53.000Z"
labels: ["client", "firebase", "server"]
epic: "🍀 機能追加・改善"
order: ""
---

# トピックと記録をユーザーごとのデータモデルに移す

## Overview

新しいデザインでアプリを作り直す最初の一歩として、WorkTopic と WorkLog を新しいデータモデルに合わせる。
データはすべて持ち主のものなので `users/{uid}` の下に置く。画面の見た目は変えない。

---

## Details

### 方針
- `users` をスキーマに追加し、WorkTopic と WorkLog をそのサブコレクションにする。generator は今の機能のまま使える。
- フィールド名は Google AIP に合わせる。時刻は `〜Time`(`createTime`、`startTime` など)、ひとことの文章は `comment`。
- Repository は uid を `init` で受け取る。uid はログイン後にしか決まらないので、ログイン後の View で作る。
- 既存データの移行コードは書かない。必要なデータは手で移す。

### 画面の構成

```
RootView               ログイン状態を見る(共通)
└ MainView(uid:)       AppState と Repository を作る(共通)
   ├ IOSMainView      iOS の画面全体(タブ、計測中のバナー、シート)
   └ MacOSMainView    macOS の画面全体(今の SidebarView)
```

- `workLogDraftStore` は `IOSMainView` が持つ。計測の開始と停止は iOS だけのため。

### わかっていること
- generator は古い生成ファイルを消さない。`users` の下に移すと `User.swift` / `user.go` にまとまるので、残った `WorkTopic` / `WorkLog` の生成ファイルは手で消す。
- トピックの編集には、コードを読む限り次の2つの問題がある。
  - 作成時刻が保存のたびに更新される。
  - 説明を空にして保存しても、前の説明が残る。

---

## Operation

### Task 1: ログイン後の画面を MainView に切り出す

- `RootView` はログイン状態による出し分けだけにし、ログイン後のデータは `MainView`、iOS の画面は `IOSMainView` に移す。
- `SidebarView` を `MacOSMainView` に改名し、`MainView` から出す。
- `MainView` は uid を受け取り、uid が変わったら作り直されるようにする。
- 保存先はまだ変えない。
- 完了条件: iOS と macOS で、ログイン、画面の表示、ログアウトが今までどおり動く。

#### 進み具合

- [x] 画面を `RootView` / `MainView` / `IOSMainView` / `MacOSMainView` に分けた。`AppRoot.swift` は `RootView.swift` に改名
- [x] ビルド(iOS / macOS)と、コミット時の `client/test` が通った

### Task 2: WorkTopic を users の下に移す

- スキーマに `User`(`name`、`iconUrl?`、`timeZone`、`createTime`、`updateTime`)と `users` を追加し、`work_topics` をその下に移す。時刻の名前も変える。
- `WorkTopicRepository` が uid を受け取り、`users/{uid}/work_topics` を読み書きするようにする。画像の保存先も `users/{uid}/work_topics/{id}/icon` にする。
- 編集で作成時刻が変わる問題と、空にした説明が残る問題を直す。
- seed は `demo-user-001` の下に入れる。
- 完了条件: seed のトピックが表示され、追加、編集、画像の設定ができる。編集しても作成時刻が変わらず、説明を空にできる。

#### 進み具合

- [x] スキーマ、生成コード、client、seed を変更した (`d0082ea`)
- [x] ビルド(iOS / macOS)と `server/lint` が通った
- [x] エミュレータで、seed のトピック4件が表示され、説明を空にでき、編集しても並び順が変わらないことを確認した

### Task 3: WorkLog を users の下に移す

- スキーマの `work_logs` を `users` の下に移す。
- `content` を `comment`、`startedAt` / `endedAt` を `startTime` / `endTime`、`createdAt` / `updatedAt` を `createTime` / `updateTime` に変える。
- `userId`、`userName`、`userIcon` をなくし、`skillIds` を追加する。Skill を選ぶ画面はまだないので、空のまま保存する。
- `WorkLogRepository` が uid を受け取るようにし、seed とテストも合わせる。
- 編集で作成時刻が変わらないかを、WorkTopic と同じように確認する。
- 完了条件: 記録の計測、保存、編集、削除とレポートの表示が、今までどおり動く。テストも通る。

#### 進み具合

- [x] スキーマ、生成コード、client、テスト、seed を変更した
- [x] 名前とアイコンは、記録に保存せずログイン中のユーザーから表示するようにした
- [x] 保存先が uid で決まるので、`WorkLogDraftStore` のログイン確認と `authRepository` をなくした
- [x] ビルド(iOS / macOS)、`client/test`、`server/lint` が通った
- [x] エミュレータで、記録の表示、計測、保存、編集、削除とレポートの集計を確認した。編集しても `createTime` は変わらない

### Task 4: 計測中の状態をユーザーごとに保存する

- 計測中の状態(開始時刻、トピック、コメント)の保存先が全ユーザー共通なので、計測したままログアウトして別のユーザーでログインすると、計測が引き継がれる。
- 計測の開始時に uid も `UserDefaults` に保存し、ログイン中のユーザーと一致するときだけ復元する。
- 完了条件: 計測したまま別のユーザーに切り替えても、計測が出ない。

#### 進み具合

- [x] `WorkLogDraftStore` に `authRepository` を戻し、計測を始めた人の uid を保存して復元時に比べるようにした (`7225c5f`)
- [x] 前の人のコメントが残らないように、計測の開始時にコメントも保存し直すようにした
- [x] 計測したままアプリを再起動しても、計測とコメントが復元されることを確認した

### Task 5: 計測の復元を画面の表示時に行う

- `restore()` を `WorkLogDraftStore` の `init` で呼ぶと、トピックの更新で `MainView` が再描画されるたびに動き、自分で消した Live Activity が復活する。
- `init` から外し、`IOSMainView` が表示されたときに呼ぶ。
- 完了条件: 計測中に Live Activity を消してトピックを更新しても、復活しない。

#### 進み具合

- [x] `restore()` を `IOSMainView` の `.onAppear` で呼ぶようにした (`4ccb797`)
- [x] Live Activity を消してからトピックのタイトルを変えても、復活しないことを確認した

### Task 6: ログアウトで Live Activity を終わらせる

- 計測したままログアウトすると、トピック名と経過時間がロック画面に残る。
- `IOSMainView` が消えるときに Live Activity を終わらせる。計測は保存したままにし、同じ人がログインし直したら元に戻す。
- 完了条件: ログアウトで Live Activity が消え、ログインし直すと計測と一緒に戻る。

#### 進み具合

- [x] `IOSMainView` の `.onDisappear` で `endLiveActivity()` を呼ぶようにした (`091b0b0`)
- [x] ログアウトで消えること、ログインし直すと戻ること、ホーム画面に戻ってもロックしても消えないことを確認した
