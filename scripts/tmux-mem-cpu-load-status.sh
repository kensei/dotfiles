#!/bin/sh
# バックグラウンドの tmux-mem-cpu-load-cache.sh が作成した値を即時に返す。
# このスクリプトは tmux の毎秒再描画時に呼ばれるため、計測は行わない。
cache_dir="${TMPDIR:-/tmp}/tmux-mem-cpu-load-${USER:-$(id -u)}"
cache_file="$cache_dir/status"

if [ -r "$cache_file" ]; then
    cat "$cache_file"
else
    printf 'CPU/MEM: loading…'
fi
