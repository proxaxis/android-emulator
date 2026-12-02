# Waydroid Headless (Weston + Waydroid)

Linux サーバー上で仮想 Wayland コンポジタ（Weston）を動かし、その上で Waydroid を起動するための `Dockerfile` と `entrypoint.sh` をまとめたリポジトリです。Agent サーバー等から SSH トンネルや VPN 経由で RDP / ADB 接続して利用する構成を想定しています。

> **注意:** Waydroid はホスト側のカーネル機能（`binder`、`ashmem`、`psi`、`/dev/dri`、cgroup 設定など）に依存します。Docker コンテナ内での動作はホスト環境・カーネル・権限設定に左右されるため、前提条件を確認のうえ運用してください。

---

## ディレクトリ構成

```text
.
├── Dockerfile
├── entrypoint.sh
└── README.md
