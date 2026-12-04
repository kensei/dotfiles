#!/bin/sh
# tmux-mem-cpu-load を 2 秒ごとに一度だけ実行し、結果をステータス表示用に保存する

interval=2
cache_dir="${TMPDIR:-/tmp}/tmux-mem-cpu-load-${USER:-$(id -u)}"
cache_file="$cache_dir/status"
lock_dir="$cache_dir/collector.lock"
homebrew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"
binary="${TMUX_MEM_CPU_LOAD:-$homebrew_prefix/bin/tmux-mem-cpu-load}"

if [ ! -x "$binary" ]; then
    binary=$(command -v tmux-mem-cpu-load 2>/dev/null || true)
fi

[ -n "$binary" ] && [ -x "$binary" ] || exit 0
mkdir -p "$cache_dir" || exit 0

# 設定を再読み込みしても収集プロセスは一つだけにする
# 以前のプロセスが異常終了していた場合は、残ったロックを回収する
if ! mkdir "$lock_dir" 2>/dev/null; then
    collector_pid=$(cat "$lock_dir/pid" 2>/dev/null || true)
    if [ -n "$collector_pid" ] && kill -0 "$collector_pid" 2>/dev/null; then
        exit 0
    fi
    rm -f "$lock_dir/pid"
    rmdir "$lock_dir" 2>/dev/null || exit 0
    mkdir "$lock_dir" 2>/dev/null || exit 0
fi
printf '%s\n' "$$" >"$lock_dir/pid"
cleanup() {
    rm -f "$cache_file.$$.tmp"
    rm -f "$lock_dir/pid"
    rmdir "$lock_dir"
}
trap cleanup EXIT
trap 'exit 0' HUP INT TERM

while :; do
    if "$binary" --interval "$interval" --graph-lines 0 --averages-count 0 >"$cache_file.$$.tmp"; then
        mv "$cache_file.$$.tmp" "$cache_file"
    else
        rm -f "$cache_file.$$.tmp"
        sleep "$interval"
    fi
done
