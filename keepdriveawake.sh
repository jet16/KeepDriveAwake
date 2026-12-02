# DaVinci Resolve 起動中だけ、外付け RAID（TerraMaster D2）を起こしておく
DRIVE="/Volumes/WD20T_He1"
while true; do
  if pgrep -x Resolve >/dev/null && mount | grep -q " on $DRIVE "; then
    date > "$DRIVE/.keepalive"; sync
  fi
  sleep 10
done
