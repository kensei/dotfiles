#!/bin/sh

### CPU 使用率（%）
CPU=$(top -l 1 | awk '/CPU usage/ {printf "%.0f", $3+$5}')

### 物理メモリ使用率（再利用可能なキャッシュを除く）
MEM=$(vm_stat | awk -v total="$(sysctl -n hw.memsize)" '
/^Mach Virtual Memory Statistics:/ {page_size=$(NF-1)}
/^Anonymous pages:/ {anon=$NF}
/^Pages purgeable:/ {purgeable=$NF}
/^Pages wired down:/ {wired=$NF}
/^Pages occupied by compressor:/ {compressed=$NF}
END {
  if (total <= 0 || page_size <= 0 || anon == "" || purgeable == "" || wired == "" || compressed == "") {
    print "N/A"
    exit
  }
  app = anon - purgeable
  used = (app > 0 ? app : 0) + wired + compressed
  printf "%.0f%%", 100 * used * page_size / total
}')

### ネットワーク種別（lan / wifi / none）
IFACE=$(route get default 2>/dev/null | awk '/interface:/{print $2}')

NET="none"
if [ -n "$IFACE" ]; then
  if networksetup -listallhardwareports | grep -B1 "$IFACE" | grep -qi "Wi-Fi"; then
    NET="wifi"
  else
    NET="lan"
  fi
fi

### VPN 状態（vpn / none）
VPN="none"
#if ifconfig | grep -q "utun"; then
if ifconfig | grep "utun" | awk '{ print $1 }' | grep utun | sed "s/://" | xargs -I{} ifconfig {} | grep -qe "-->"; then
  VPN="vpn"
fi

NETWORK="$NET - $VPN"

### バッテリー状態
PMSET=$(pmset -g batt)
if echo "$PMSET" | grep -q "AC Power"; then
  BAT="adapter"
else
  BAT=$(echo "$PMSET" | awk -F';' '/%/{gsub(/ /,"");print $2}')
fi

### 出力（" / " 区切り）
echo "cpu ${CPU}% / mem ${MEM} / net ${NETWORK} / batt ${BAT}"
