#!/bin/sh
# tmux-mem-cpu-load を 2 秒ごとに一度だけ実行し、結果をステータス表示用に保存する

interval=2
restart_requested=false
[ "${1:-}" = "--restart" ] && restart_requested=true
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

# 通常起動では収集プロセスを一つだけにする
# --restart 指定時は、設定を再読み込みした際に既存プロセスを新しい設定で置き換える
if ! mkdir "$lock_dir" 2>/dev/null; then
    collector_pid=$(cat "$lock_dir/pid" 2>/dev/null || true)
    if [ -n "$collector_pid" ] && kill -0 "$collector_pid" 2>/dev/null; then
        "$restart_requested" || exit 0
        kill "$collector_pid" 2>/dev/null || exit 0
        # 子プロセスが終了するのを待つ（最大 3 秒）。
        attempt=0
        while kill -0 "$collector_pid" 2>/dev/null && [ "$attempt" -lt 3 ]; do
            sleep 1
            attempt=$((attempt + 1))
        done
    fi
    # 既存プロセスの終了処理が先にロックを削除している場合がある
    if [ -d "$lock_dir" ]; then
        rm -f "$lock_dir/pid"
        rmdir "$lock_dir" 2>/dev/null || exit 0
    fi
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
    # --averages-count 0 は末尾に NUL を出力するため、tmux へ渡す前に除去する
    if "$binary" --interval "$interval" --graph-lines 0 --averages-count 0 | tr -d '\000' >"$cache_file.$$.tmp"; then
        mv "$cache_file.$$.tmp" "$cache_file"
    else
        rm -f "$cache_file.$$.tmp"
        sleep "$interval"
    fi
done
