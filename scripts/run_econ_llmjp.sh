#!/bin/bash
# run_econ_llmjp.sh — LLM-jp-4.2 8B（llama-server＋変換サーバー経由）による経済週次まとめ（比較用サブモデル）自動実行スクリプト
# 【2026-12-30 試行用】手動実行のみ（launchd 未登録）。LOCAL_AGENT_NO_PUSH=1 を付けると git push しない。
# 【2026-12-23 追加】比較用サブモデル。記事は articles/weekly_muse/ に保存し、README・index.md は更新しない
# （月次も生成しない）。比較ページは Haiku 完了後に generate_compare.py が自動生成する。

set -euo pipefail

VARIANT="llmjp"
# スクリプトの位置（scripts/ の1つ上）をプロジェクトディレクトリとする（絶対パスを埋め込まない）
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_FILE="${PROJECT_DIR}/econ_digest_${VARIANT}.log"
PYTHON_BIN="/opt/anaconda3/bin/python3"
OLLAMA_MODEL="${ECON_LLMJP_MODEL:-llm-jp-4.2-8b}"
export OLLAMA_BASE="${OLLAMA_BASE:-http://127.0.0.1:11500}"  # ollama_shim の既定ポート
TODAY=$(TZ=Asia/Tokyo date +%Y-%m-%d)
YEAR=$(TZ=Asia/Tokyo date +%Y)
MONTH=$(TZ=Asia/Tokyo date +%m)
WEEK_FILE_MMDD=$(TZ=Asia/Tokyo date +%m%d)
WEEK_END=$(TZ=Asia/Tokyo date +%-m/%-d)
WEEK_START=$(TZ=Asia/Tokyo date -v-7d +%-m/%-d)
WEEK_LABEL="${WEEK_START}〜${WEEK_END}"
WEEKLY_FILE="${PROJECT_DIR}/articles/weekly_${VARIANT}/${YEAR}-${WEEK_FILE_MMDD}.md"

log() {
  echo "[$(TZ=Asia/Tokyo date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "${LOG_FILE}"
}

log "=== econ_digest ${VARIANT} 起動チェック ==="
log "今日: ${TODAY} / ファイル: ${YEAR}-${WEEK_FILE_MMDD} / 対象期間: ${WEEK_LABEL} / モデル: ${OLLAMA_MODEL}"

cd "${PROJECT_DIR}"

if [ -f "${WEEKLY_FILE}" ]; then
  log "今週分の${VARIANT}記事（${YEAR}-${WEEK_FILE_MMDD}）は生成済み。スキップします。"
  exit 0
fi

# Ollama 疎通確認
if ! "${PYTHON_BIN}" -c "import urllib.request; urllib.request.urlopen('${OLLAMA_BASE}/api/tags', timeout=5)" > /dev/null 2>&1; then
  log "ERROR: Ollama が起動していません。Ollama を起動してから再実行してください。"
  exit 1
fi

log "=== econ_digest ${VARIANT} 自動実行開始 ==="

MAX_RETRY=2
RETRY=0
SUCCESS=false

while [ ${RETRY} -lt ${MAX_RETRY} ]; do
  RETRY=$((RETRY + 1))
  log "Ollamaエージェントを起動します... model=${OLLAMA_MODEL} variant=${VARIANT} (試行 ${RETRY}/${MAX_RETRY})"

  if "${PYTHON_BIN}" "${PROJECT_DIR}/scripts/local_agent.py" \
      --mode "weekly" \
      --week-file "${WEEK_FILE_MMDD}" \
      --week-label "${WEEK_LABEL}" \
      --year "${YEAR}" \
      --month "${MONTH}" \
      --model "${OLLAMA_MODEL}" \
      --variant "${VARIANT}" \
      2>&1 | tee -a "${LOG_FILE}"; then
    SUCCESS=true
    break
  else
    EXIT_CODE=$?
    log "Ollamaエージェントが終了コード ${EXIT_CODE} で失敗しました。"
    if [ ${RETRY} -lt ${MAX_RETRY} ]; then
      log "30秒後にリトライします..."
      sleep 30
    fi
  fi
done

if [ "${SUCCESS}" = false ]; then
  log "ERROR: ${MAX_RETRY}回試行しましたがすべて失敗しました。"
  exit 1
fi

log "=== econ_digest ${VARIANT} 自動実行完了 ==="
