---
id: "0044"
status: "done"
created: "2026-11-03T14:56:28.000Z"
modified: "2026-12-19T01:55:13.000Z"
completedAt: "2026-12-19T01:55:13.000Z"
labels: ["firebase", "client"]
epic: "🦔 品質基盤整備"
order: ""
---

# エミュレーターを Mac の中だけで受け付けるようにする

## Overview

エミュレーターが `0.0.0.0` で受け付けていて、同じネットワークから入れる。実機で使うのは諦めて、シミュレーターだけにする。

---

## Details

- [x] `firebase.json` の `host` を `127.0.0.1` にする
- [x] 実機用の `MAC_IP_ADDRESS` をなくす

---

## Operation
