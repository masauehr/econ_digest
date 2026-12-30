# econ_digest 運用詳細

README.md の簡略化で省いた詳細情報をここに保管する。

---

## プロジェクト構成

```
econ_digest/
├── README.md                              # 最新記事一覧・クイックリンク
├── SPEC.md                                # 情報収集・記事生成の仕様
├── econ-digest.md                         # このファイル（運用詳細）
├── articles/
│   ├── weekly/YYYY-MMDD.md               # Ollama 週次記事（金曜 09:00 自動生成）
│   ├── haiku_weekly/YYYY-MMDD.md         # Haiku 週次記事（金曜 13:00 自動生成）
│   ├── compare/YYYY-MMDD.md              # モデル比較ページ（13:00 以降 自動生成）
│   ├── monthly/YYYY-MM.md                # Ollama 月次まとめ（第1金曜 自動生成）
│   ├── haiku_monthly/YYYY-MM.md          # Haiku 月次まとめ（第1金曜 自動生成）
│   └── topics/YYYY-MM-DD_slug.md         # トピックス（単発深掘りレポート）
└── scripts/
    ├── local_agent.py                     # Ollama エージェント（09:00 実行）
    ├── haiku_agent.py                     # Claude Haiku エージェント（13:00 実行）
    ├── generate_compare.py                # 比較ページ生成スクリプト
    ├── run_econ_ollama.sh                 # Ollama 実行スクリプト（launchd）
    ├── run_econ_haiku.sh                  # Haiku 実行スクリプト（launchd）
    ├── com.user.econ_digest_ollama.plist  # launchd 設定（09:00）
    └── com.user.econ_digest_haiku.plist   # launchd 設定（13:00）
```

---

## 使用モデル

| 実行タイミング | モデル | 種別 |
|---|---|---|
| 09:00 | `qwen3.6:35b-mlx` | Ollama ローカルLLM（デフォルト） |
| 13:00（事前収集・要約） | `qwen3.6:35b-mlx` | Ollama（agent_orchestrator 経由。下記フェーズ2参照） |
| 13:00（記事執筆） | `haiku` | Claude Code CLI（Pro/Max サブスクリプション） |
| 13:00（比較評価） | `sonnet` | Claude Code CLI（Pro/Max サブスクリプション） |

モデルは環境変数 `ECON_OLLAMA_MODEL` で上書き可能（Ollama 版のみ）。
Haiku は `HAIKU_MODEL`（既定 `claude-haiku-5-5`＝2026-12-23〜。それ以前は `haiku`＝4.5。`claude-haiku-4-*` のフルIDは `haiku` に正規化、5.x はそのまま渡す）。

### 【2026-08-28】Haiku を Claude Code CLI 方式へ変更（API 依存の撤廃）

`haiku_agent.py` は以前 `anthropic.Anthropic()` で Anthropic API を直接叩く tool-loop 実装
だったが、**API クレジット残高切れで自動実行が止まる障害が頻発**したため、
ai_news / weather_digest と同じ **Claude Code CLI（`claude --print --model haiku`、
Pro/Max サブスクリプション）方式**へ全面書き換えた。`ANTHROPIC_API_KEY` は不要。

- CLI には `WebSearch,WebFetch,Write,Read` のみ許可し、**記事執筆だけ**を行わせる。
- README.md / `articles/haiku_weekly(monthly)/index.md` の更新・git commit/push は
  `haiku_agent.py`（Python）が決定論的に実行する（想定外ファイル変更の検知つき）。
- `run_econ_haiku.sh` は `ANTHROPIC_API_KEY` 必須チェックを撤廃し、`~/.local/bin/claude`
  の存在確認に置換した。

---

## フェーズ2: 事前収集＋ローカル要約（agent_orchestrator 連携）

**目的**: 記事執筆モデル（Haiku）のコンテキストに「Web 記事の生本文」を入れず、
ローカル(Ollama)で作った**圧縮サマリ**だけを渡して入力トークンを削減する。

**フロー**（`run_econ_haiku.sh` が Haiku 起動前に自動実行）:

```
orchestrator.cli run econ_prefetch
  → search  : ddgs で10クエリ検索・URL重複除去（最大24件）
  → fetch   : trafilatura で本文抽出（並列・失敗は破棄）
  → map     : 各記事を qwen3.6 で220字要約（force_local）
  → join    : 「- 」始まりの箇条書きに連結
  → write   : econ_digest/var/prefetch_YYYY-MMDD.txt
haiku_agent.py --prefetch @econ_digest/var/prefetch_YYYY-MMDD.txt
  → Haiku はこのサマリを起点に不足分だけ WebSearch/WebFetch して記事化
```

- パイプライン定義: `~/projects/agent_orchestrator/config/pipelines/econ_prefetch.toml`
- 事前収集が失敗しても Haiku 単独実行にフォールバックする（`--prefetch` なし）。
- `--prefetch` は本文テキストのほか `@/path/to/file` でファイル指定に対応。
- 全 LLM 呼び出しは agent_orchestrator の台帳 `var/ledger.jsonl` に記録される。
  集計は `python -m orchestrator.cli report`（削減額・課金区分別）。

### 計測（フェーズ1 / 1b）

`local_agent.py`（Ollama）と `haiku_agent.py`（CLI）の LLM 呼び出しは、
`orch_meter`（agent_orchestrator の安全 import シム）経由で共有台帳に
トークン数・所要時間・コストを記録する。import・記録に失敗しても本処理は継続する。

### 【2026-09-09】Sonnet 比較評価を CLI 方式へ＋採点スコアを台帳記録

`generate_compare.py` の `generate_sonnet_eval` は以前 `anthropic.Anthropic()` で
Anthropic API を直接叩いていたが（残高切れで評価が空になる障害）、
**`orchestrator.providers.generate`（Claude Code CLI / サブスク枠）経由へ切替**た。
`import anthropic` と `~/.anthropic_env` からの API キー読み込みは撤去。

あわせて、評価プロンプト末尾に「6 観点（情報の深さ / カバレッジ / 国内経済動向 /
読みやすさ / 情報源の明示 / マーケット分析）を Ollama 記事・Haiku 記事それぞれ
1〜5 で採点し JSON で返す」指示を追加。返ってきた採点を `orch_meter` の
`parse_eval_scores` で抽出し、`record_eval("econ_digest", ...)` で
共有台帳へ `task="evaluate"` の 1 行として記録する（比較ページ本文からは JSON を除去）。

- 判定: Δ = Haiku 総合点 − Ollama 総合点 ≥ −0.3 で合格（`docs/migration.md`）。
- 集計: `python -m orchestrator.cli report --pipeline econ_digest` の「品質評価」節。
- agent_orchestrator を import できない環境ではシムが no-op になり、比較ページ生成は継続（評価はスキップ）。

---

## 手動実行・操作コマンド

```bash
# Ollama 版（09:00 相当）
bash ~/projects/econ_digest/scripts/run_econ_ollama.sh

# Haiku 版（13:00 相当）: 事前収集(orchestrator) → Haiku記事執筆 → 比較ページ自動生成
bash ~/projects/econ_digest/scripts/run_econ_haiku.sh

# 事前収集パイプラインだけ単体実行（デバッグ用）
PYTHONPATH=~/projects/agent_orchestrator /opt/anaconda3/bin/python3 \
  -m orchestrator.cli run econ_prefetch \
  -p out_file=~/projects/econ_digest/var/prefetch_test.txt -p length=220

# 比較ページのみ手動生成（両記事が揃っている場合）
python3 ~/projects/econ_digest/scripts/generate_compare.py \
  --week-file 0704 --week-label "6/28〜7/4" --year 2026

# launchd 手動起動
launchctl start com.user.econ_digest_ollama
launchctl start com.user.econ_digest_haiku

# launchd 登録（初回・再登録）
launchctl load ~/projects/econ_digest/scripts/com.user.econ_digest_ollama.plist
launchctl load ~/projects/econ_digest/scripts/com.user.econ_digest_haiku.plist

# ログ確認
tail -f ~/projects/econ_digest/econ_digest.log        # Ollama
tail -f ~/projects/econ_digest/econ_digest_haiku.log  # Haiku
```

---

## 収集対象トピック

| カテゴリ | 内容 |
|---|---|
| 📈 マーケット動向 | 日経平均・TOPIX・ドル円・米国市場・金利の週次動向 |
| 🏦 金融政策 | 日銀・FRB・ECBの金融政策・政策金利・量的緩和 |
| 📊 経済指標 | GDP・CPI・雇用統計・貿易統計・機械受注等の主要統計 |
| 🏢 企業動向 | 主要企業の決算・業績修正・M&A・設備投資 |
| 🇯🇵 国内経済・政策 | 財務省・内閣府・経産省の政策・産業動向 |
| 🌐 海外経済 | 米国・中国・欧州の経済指標・政策・地政学リスク |

---

## 公開サイト リンク一覧

| | リンク |
|---|---|
| 🌐 公開サイト（GitHub Pages） | https://masauehr.github.io/econ_digest/ |
| 📰 Ollama 週次まとめ | https://masauehr.github.io/econ_digest/articles/weekly/ |
| ⚡ Haiku 週次まとめ | https://masauehr.github.io/econ_digest/articles/haiku_weekly/ |
| 🔬 モデル比較 | https://masauehr.github.io/econ_digest/articles/compare/ |
| 📅 月次まとめ一覧 | https://masauehr.github.io/econ_digest/articles/monthly/ |
| ⚙️ 収集・生成仕様 | [SPEC.md](./SPEC.md) |

## 比較用サブモデル muse-glimmer-1.5 を3枚目として追加（2026-12-23追記）

- **背景**: 経済ダイジェストは「ローカル qwen3.6 vs Claude Haiku」の2モデル固定だった。星評価の平均は qwen3.6 が ★3.47、Haiku が ★3.67（17週）。qwen3.6 は唯一のローカル基準で、ニュースの記事量も muse より多いため、**交代ではなく muse-glimmer-1.5 を3枚目として追加**した。
- **muse の実行**: `run_econ_muse.sh` → `local_agent.py --variant muse`、金曜 11:00（qwen3.6 の09:00とHaikuの13:00の間）。保存先 `articles/weekly_muse/YYYY-MMDD.md`。README・index.md は更新せず、月次も生成しない（ai_news の比較用サブモデルと同じ方式を `local_agent.py` に持ち込んだ）。**Ollama v0.40.25 以上が必須**。
- **launchd**: `com.user.econ_digest_muse`。plist は公開リポジトリに載せず非公開の `local_configs/econ_digest/scripts/` に置き、`scripts/` へシンボリックリンク（`.gitignore` 済み）。
- **比較ページ**: `generate_compare.py` が muse の記事があれば Ollama / muse / Haiku の3枚を同じ2列グリッドに並べ、Sonnet 評価も3本で行う（無ければ従来どおり2枚）。台帳（agent_orchestrator）への採点記録は従来どおり qwen3.6 対 Haiku のみ。

## Haiku を claude-haiku-5-5 に変更（2026-12-23）
- 実行スクリプトの `HAIKU_MODEL` 既定値・`haiku_agent.py` の `DEFAULT_MODEL` を `haiku`（Claude Code CLI のエイリアス＝Haiku 4.5 に解決）から `claude-haiku-5-5` に変更。比較ページ・採点プロンプト・記事先頭行の表記も 5.5 に更新。
- 確認: `claude -p --model claude-haiku-5-5` が実際に `claude-haiku-5-5` で応答（サブスクのCLI経由で利用可）。Claude Code 2.1.282 では未認識モデルの警告が出ていたが、2.1.357 への更新で解消（下記）。
- 注意: 比較ページの過去分・過去の採点（4.5）と文体・評価が変わる可能性。戻すときは `HAIKU_MODEL=claude-haiku-4-5` を環境変数で指定（Claude Code 2.1.357 以降はエイリアス `haiku` も 5.5 に解決されるため、4.5 に戻すには明示が必要）。

### Claude Code を 2.1.357 に更新（2026-12-23）
- `claude update` で 2.1.282 → 2.1.357。`claude-haiku-5-5` の「未認識モデル」警告（stderr）と200k想定が解消。
- CLI エイリアス `haiku` が **Haiku 5.5 に解決される**ようになった（旧版は 4.5）。`agent_orchestrator` の CLI 経由 Haiku（`name = "haiku"`）も同様に 5.5 になる。API版の非常用（`claude-haiku-4-5-20251001`）は固定のまま。

## muse-glimmer-1.5 の 500 エラー修正（2026-12-29）
- 症状: `-muse` のジョブが定期実行で `500 Server Error`（`/api/chat`）になり失敗（12/25〜27）。
- 原因: ツール結果にツール名がなかった。サーバーログ `/opt/homebrew/var/log/ollama.log` に `glimmer: tool message has no name or call ID`。
- 対処: `scripts/local_agent.py` のツール結果に `"tool_name": name` を追加。ツールを使うローカルモデルを足すときは、この形で返す。

## LLM-jp-4.2 8B の本番入力での試行（2026-12-30）
Ollama に載らない国産モデル LLM-jp-4.2 8B（Q4_K_M・公式 GGUF）を、econ_digest の本番パイプライン（検索＋記事保存のエージェント）で試した。llama-server（`-c 65536 --jinja`）＋変換サーバー `local_agent/code_gen_bench/muse_bench_2026-12/ollama_shim.py`（Ollama 形式→OpenAI 互換）経由。手順の一般化は `local_agent/HF_MODEL_TEST.md`。
- **追加した仕組み（既定の動作は変えない）**: 環境変数 `OLLAMA_BASE`（`local_agent.py` の接続先。既定 `http://localhost:11434`）と `LOCAL_AGENT_NO_PUSH=1`（`git_commit_push` を実行せず記事生成だけで終える。試行用）。実行は `scripts/run_econ_llmjp.sh`（`--variant llmjp`・`OLLAMA_BASE` の既定は変換サーバー）。
- **結果（同じ日の検索入力で muse-glimmer-1.5 と比較）**:
  - LLM-jp: **失敗**（2回試行とも、記事本文をチャットに出力しただけで保存ツール `write_article` を呼ばず、記事ファイルができなかった）。muse: 生成できた（約4分30秒・8トピック・市場動向表つき）。
- **Haiku の比較**: LLM-jp の記事が無いため比較できない。
- **所見**: LLM-jp は速いが、ツール呼び出しの手順を守れない（経済は記事をチャットに書いただけで保存ツールを呼ばず失敗）。出典のない断定、古い検索結果（夏の台風・7〜9月予報）を今週の話題として扱う、固有名詞の取り違え（Anthropic と DeepMind の混同）が目立った。**本番へ入れる根拠はなく、muse を維持**。
- 参考: 12/25〜27 の muse 定期実行の 500 エラーは、上記「ツール結果に tool_name が無かった」修正済みの件。同じ条件で 12/30 に muse が3本とも完走した（修正の確認）。
- 試行で生成した記事（`articles/weekly_muse/`）は検証用で、**結果を上に記録したうえで 2026-12-30 に削除した**（コミットしていない。muse の定期実行はこの保存先に記事を作る）。定期実行（launchd）は LLM-jp 用には登録していない。
- **最終結論（12/30）**: OpenClaw の並行運用でも経済は要注意（比較は muse 優位）だったため、LLM-jp-4.2 8B は使わない方針にし、モデルも削除した。
