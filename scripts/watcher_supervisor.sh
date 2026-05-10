#!/usr/bin/env bash
set -euo pipefail

# Keep inbox watchers alive in a persistent tmux-hosted shell.
# This script is designed to run forever.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SCRIPT_DIR"

mkdir -p logs queue/inbox

ensure_inbox_file() {
    local agent="$1"
    if [ ! -f "queue/inbox/${agent}.yaml" ]; then
        printf 'messages: []\n' > "queue/inbox/${agent}.yaml"
    fi
}

# @agent_id tmux user optionからpaneを動的に特定する
find_pane_by_agent_id() {
    local agent_id="$1"
    tmux list-panes -a -F "#{session_name}:#{window_name}.#{pane_index} #{@agent_id}" 2>/dev/null \
        | awk -v id="$agent_id" '$2 == id {print $1; exit}'
}

start_watcher_if_missing() {
    local agent="$1"
    local log_file="$2"
    local pane cli

    ensure_inbox_file "$agent"

    pane=$(find_pane_by_agent_id "$agent")
    if [ -z "$pane" ]; then
        return 0  # paneが見つからない場合はスキップ
    fi

    if pgrep -f "scripts/inbox_watcher.sh ${agent} " >/dev/null 2>&1; then
        return 0
    fi

    cli=$(tmux show-options -p -t "$pane" -v @agent_cli 2>/dev/null || echo "claude")
    nohup bash scripts/inbox_watcher.sh "$agent" "$pane" "$cli" >> "$log_file" 2>&1 &
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Started watcher: ${agent} → ${pane} (${cli})"
}

while true; do
    start_watcher_if_missing "shogun"    "logs/inbox_watcher_shogun.log"
    start_watcher_if_missing "karo"      "logs/inbox_watcher_karo.log"
    start_watcher_if_missing "ashigaru1" "logs/inbox_watcher_ashigaru1.log"
    start_watcher_if_missing "ashigaru2" "logs/inbox_watcher_ashigaru2.log"
    start_watcher_if_missing "ashigaru3" "logs/inbox_watcher_ashigaru3.log"
    start_watcher_if_missing "ashigaru4" "logs/inbox_watcher_ashigaru4.log"
    start_watcher_if_missing "ashigaru5" "logs/inbox_watcher_ashigaru5.log"
    start_watcher_if_missing "ashigaru6" "logs/inbox_watcher_ashigaru6.log"
    start_watcher_if_missing "ashigaru7" "logs/inbox_watcher_ashigaru7.log"
    start_watcher_if_missing "gunshi"    "logs/inbox_watcher_gunshi.log"
    sleep 5
done
