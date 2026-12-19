---
id: "0047"
status: "done"
created: "2026-12-19T11:03:27.000Z"
modified: "2026-12-19T13:15:41.000Z"
completedAt: "2026-12-19T13:15:41.000Z"
labels: ["client"]
epic: "🦔 品質基盤整備"
order: ""
---

# 接続先の Firebase をスキームで選べるようにする

## Overview

`.local`のbundleID運用を停止する。そして`.dev`bundle IDのみで、エミュレーター環境、dev環境接続を切り替え可能とする。

今までは、`.dev`, `.local`のbundleIDを用意して、以下のように接続環境を分けていた。

- `.dev`はfirebaseのdev用リアルプロジェクトに接続
- `.local`は、fireabase エミュレーターに接続

有線接続の実機での動作確認は、`.local`を使い、エミュレーターに接続できるように、firebaseエミュレーターの起動ホストを `0.0.0.0` にしていたが、これは同じネットワーク内であれば誰でもアクセス可能であり、低リスクながらもセキュリティの懸念があった。
そのため、firebaseエミュレーターの起動ホストを`127.0.0.1`に変更し、有線接続の実機でエミュレーターを利用することは諦めた。

代わりに、`.dev`バンドルで、シミュレーターで接続先を、エミュレーターかdevを選べるようにする。
dev接続時のみ、有線接続の実機が利用可能となる。



## Details

- エミュレーター用スキーム`YouDoYou_Emu`を作成する。
- Test用スキーム`YouDoYou_Test`を`YouDoYou_Dev`にリネームする。
- `YouDoYou_Dev`でDebugを使っていたところはTestに変更する
- Debug capabilityのBundle IDを`.dev`に変更する
- `copy-google-service-Info-plist.sh` で、
  - Debugの際は`GoogleService-Info-emu.plist`を選択するように変更。
  - Testの際は`GoogleService-Info-dev.plist`を選択するように変更。
- Debug.xcconfigは削除。プロジェクトの Debug 構成から参照を外し、Debug.xcconfig.example も消す。
- ウィジェットの Bundle ID も .dev にする
- make test-ios では`YouDoYou_Emu`を利用するように変更
- EnvUtils.isSimulatorの判定を無くす。
- Xcode Cloud の Dev ワークフローのスキーム名を直す
