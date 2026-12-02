# KeepDriveAwake

DaVinci Resolve の使用中に外付け HDD/RAID がスリープするのを防ぐ macOS 用スクリプトです。

**対象環境**
- macOS（Apple Silicon / Intel 両対応）
- TerraMaster D2 などハードウェア側にスリープタイマーを持つ外付け HDD/RAID
- DaVinci Resolve

---

## 背景

macOS のディスクスリープ設定（`pmset disksleep 0`）をオフにしても、TerraMaster D シリーズなどの外付けドライブはハードウェア側の独自タイマーでスリープします。公式 FAQ でも「休止機能は無効にできない」と明記されています。

このスクリプトは、**DaVinci Resolve が起動しているときだけ定期的にドライブへ書き込み**、ハードウェアタイマーをリセットし続けることでスリープを防ぎます。

---

## 仕組み

- DaVinci Resolve（プロセス名 `Resolve`）が起動中かつドライブがマウントされているときだけ動作
- 10 秒ごとにドライブへタイムスタンプを書き込む（約 30 バイト）
- Resolve を終了するとドライブは通常通りスリープ可能になる

---

## インストール

**1. ドライブのマウントパスを確認する**

```bash
mount | grep Volumes
```

デフォルトのパスは `/Volumes/WD20T_He1` です。異なる場合はスクリプト内の `DRIVE=` を書き換えてください。

**2. スクリプトをインストールする**

```bash
mkdir -p ~/"Library/Application Support/KeepDriveAwake"
curl -fsSL https://raw.githubusercontent.com/jet16/KeepDriveAwake/main/keepdriveawake.sh \
  -o ~/"Library/Application Support/KeepDriveAwake/keepdriveawake.sh"
```

**3. LaunchAgent を設定する**

`local.keepdriveawake.plist` の `YOUR_USERNAME` をあなたのユーザー名に書き換えてから実行してください。

```bash
curl -fsSL https://raw.githubusercontent.com/jet16/KeepDriveAwake/main/local.keepdriveawake.plist \
  | sed "s/YOUR_USERNAME/$(whoami)/g" \
  > ~/Library/LaunchAgents/local.keepdriveawake.plist

launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.keepdriveawake.plist && echo "登録しました"
```

**4. 動作確認**

DaVinci Resolve を起動して 30 秒ほど待ってから：

```bash
cat /Volumes/WD20T_He1/.keepalive
```

現在の時刻が表示されれば成功です。

---

## 削除方法

```bash
launchctl bootout gui/$(id -u)/local.keepdriveawake
osascript -e 'tell application "Finder" to delete {POSIX file (POSIX path of (path to home folder) & "Library/LaunchAgents/local.keepdriveawake.plist"), POSIX file (POSIX path of (path to home folder) & "Library/Application Support/KeepDriveAwake")}'
echo "ゴミ箱へ移動しました"
```

---

## 注意事項

- `sudo` 不要（すべてユーザー領域で動作）
- ログは残りません
- ログイン項目に「bash（開発元を識別できない項目）」と表示されますが正常です
- 書き込みは約 30 バイト／10 秒と非常に小さく、ドライブへの負荷はほぼありません

---

# KeepDriveAwake (English)

A macOS script that prevents external HDD/RAID drives from sleeping while DaVinci Resolve is running.

## Problem

Even with macOS disk sleep disabled (`pmset disksleep 0`), drives like the TerraMaster D-series sleep due to a hardware-level timer that cannot be disabled (confirmed in TerraMaster's official FAQ).

## Solution

This script writes a small timestamp to the drive every 10 seconds **only while DaVinci Resolve is running**, resetting the hardware sleep timer continuously.

## Install

```bash
# 1. Install script
mkdir -p ~/"Library/Application Support/KeepDriveAwake"
curl -fsSL https://raw.githubusercontent.com/jet16/KeepDriveAwake/main/keepdriveawake.sh \
  -o ~/"Library/Application Support/KeepDriveAwake/keepdriveawake.sh"

# 2. Install LaunchAgent
curl -fsSL https://raw.githubusercontent.com/jet16/KeepDriveAwake/main/local.keepdriveawake.plist \
  | sed "s/YOUR_USERNAME/$(whoami)/g" \
  > ~/Library/LaunchAgents/local.keepdriveawake.plist

launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.keepdriveawake.plist
```

Edit `DRIVE=` in `keepdriveawake.sh` if your volume is mounted at a different path.

## Uninstall

```bash
launchctl bootout gui/$(id -u)/local.keepdriveawake
osascript -e 'tell application "Finder" to delete {POSIX file (POSIX path of (path to home folder) & "Library/LaunchAgents/local.keepdriveawake.plist"), POSIX file (POSIX path of (path to home folder) & "Library/Application Support/KeepDriveAwake")}'
```

## License

MIT
