# econ_digest — 経済週次ダイジェスト

毎週金曜日に経済・マーケット情報を自動収集・要約し、GitHub Pages で公開するプロジェクト。

ローカルLLM（Ollama: qwen3.6 と、2026-12-23 追加の muse-glimmer-1.5）と Claude Haiku が同じ週の記事を生成し、Claude Sonnet が比較評価を行う（比較は2〜3モデル。muse の記事がある週は3枚を同じグリッドに並べる）。

> 詳しい運用情報（構成・モデル・コマンド等）は [econ-digest.md](./econ-digest.md) を参照。

---

## 公開サイト

| | リンク |
|---|---|
| 🔬 モデル比較（トップ） | https://masauehr.github.io/econ_digest/ |
| 🖥️ Ollama 週次まとめ | https://masauehr.github.io/econ_digest/articles/weekly/ |
| ⚡ Haiku 週次まとめ | https://masauehr.github.io/econ_digest/articles/haiku_weekly/ |
| 📅 月次まとめ | https://masauehr.github.io/econ_digest/articles/monthly/ |

---

## 自動実行スケジュール

| 時刻（毎週金曜） | 処理 |
|---|---|
| 09:00 JST | Ollama（qwen3.6:35b-mlx）が週次記事を生成・push |
| 11:00 JST | Ollama（muse-glimmer-1.5・比較用サブモデル）が `articles/weekly_muse/` に週次記事を生成・push（README・index は更新しない。要 Ollama v0.40.25 以上）【2026-12-23 追加】 |
| 13:00 JST | Claude Haiku が同じ週の記事を生成 → Claude Sonnet が比較評価ページを作成・push |
| 第1金曜のみ | 09:00 に月次まとめも追加生成 |

launchd（macOS）で自動起動。手動実行は下記参照。

---

## 最新記事

### 週次まとめ（Ollama / qwen3.6:35b-mlx）

- [12/25〜1/1](./articles/weekly/2027-0101.md)
- [12/25〜1/1](./articles/weekly/2027-0101.md)
- [12/18〜12/25](./articles/weekly/2026-1225.md)
- [12/11〜12/18](./articles/weekly/2026-1218.md)
- [12/4〜12/11](./articles/weekly/2026-1211.md)
- [11/27〜12/4](./articles/weekly/2026-1204.md)
- [11/27〜12/4](./articles/weekly/2026-1204.md)
- [11/20〜11/27](./articles/weekly/2026-1127.md)
- [11/13〜11/20](./articles/weekly/2026-1120.md)
- [11/6〜11/13](./articles/weekly/2026-1113.md)
- [10/30〜11/6](./articles/weekly/2026-1106.md)
- [10/30〜11/6](./articles/weekly/2026-1106.md)
- [10/23〜10/30](./articles/weekly/2026-1030.md)
- [10/16〜10/23](./articles/weekly/2026-1023.md)
- [10/9〜10/16](./articles/weekly/2026-1016.md)
- [10/2〜10/9](./articles/weekly/2026-1009.md)
- [9/25〜10/2](./articles/weekly/2026-1002.md)
- [9/25〜10/2](./articles/weekly/2026-1002.md)
- [9/25〜10/2](./articles/weekly/2026-1002.md)
- [9/18〜9/25](./articles/weekly/2026-0925.md)
- [9/11〜9/18](./articles/weekly/2026-0918.md)
- [9/4〜9/11](./articles/weekly/2026-0911.md)
- [8/28〜9/4](./articles/weekly/2026-0904.md)
- [8/28〜9/4](./articles/weekly/2026-0904.md)
- [8/21〜8/28](./articles/weekly/2026-0828.md)
- [8/14〜8/21](./articles/weekly/2026-0821.md)
- [8/7〜8/14](./articles/weekly/2026-0814.md)
- [7/31〜8/7](./articles/weekly/2026-0807.md)
- [7/31〜8/7](./articles/weekly/2026-0807.md)
- [7/24〜7/31](./articles/weekly/2026-0731.md)
- [7/17〜7/24](./articles/weekly/2026-0724.md)
- [7/10〜7/17](./articles/weekly/2026-0717.md)
- [7/3〜7/10](./articles/weekly/2026-0710.md)
- [6/26〜7/3](./articles/weekly/2026-0703.md)
- [6/26〜7/3](./articles/weekly/2026-0703.md)
- [6/22〜6/29](./articles/weekly/2026-0629.md)

### 週次まとめ（Claude Haiku）

- [12/25〜1/1](./articles/haiku_weekly/2027-0101.md)
- [12/18〜12/25](./articles/haiku_weekly/2026-1225.md)
- [12/11〜12/18](./articles/haiku_weekly/2026-1218.md)
- [12/4〜12/11](./articles/haiku_weekly/2026-1211.md)
- [11/27〜12/4](./articles/haiku_weekly/2026-1204.md)
- [11/20〜11/27](./articles/haiku_weekly/2026-1127.md)
- [11/13〜11/20](./articles/haiku_weekly/2026-1120.md)
- [11/6〜11/13](./articles/haiku_weekly/2026-1113.md)
- [10/23〜10/30](./articles/haiku_weekly/2026-1030.md)
- [10/16〜10/23](./articles/haiku_weekly/2026-1023.md)
- [10/9〜10/16](./articles/haiku_weekly/2026-1016.md)
- [10/2〜10/9](./articles/haiku_weekly/2026-1009.md)
- [9/25〜10/2](./articles/haiku_weekly/2026-1002.md)
- [9/18〜9/25](./articles/haiku_weekly/2026-0925.md)
- [9/11〜9/18](./articles/haiku_weekly/2026-0918.md)
- [9/4〜9/11](./articles/haiku_weekly/2026-0911.md)
- [8/28〜9/4](./articles/haiku_weekly/2026-0904.md)
- [6/22〜6/29](./articles/haiku_weekly/2026-0629.md)

### モデル比較（Ollama vs Haiku + Sonnet評価）

- [6/22〜6/29](./articles/compare/2026-0629.md)

### 月次まとめ（Ollama）

- [2027年1月](./articles/monthly/2027-01.md)
- [2027年1月](./articles/monthly/2027-01.md)
- [2026年12月](./articles/monthly/2026-12.md)
- [2026年12月](./articles/monthly/2026-12.md)
- [2026年12月](./articles/monthly/2026-12.md)
- [2026年12月](./articles/monthly/2026-12.md)
- [2026年12月](./articles/monthly/2026-12.md)
- [2026年11月](./articles/monthly/2026-11.md)
- [2026年11月](./articles/monthly/2026-11.md)
- [2026年11月](./articles/monthly/2026-11.md)
- [2026年11月](./articles/monthly/2026-11.md)
- [2026年11月](./articles/monthly/2026-11.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年10月](./articles/monthly/2026-10.md)
- [2026年9月](./articles/monthly/2026-09.md)
- [2026年9月](./articles/monthly/2026-09.md)
- [2026年9月](./articles/monthly/2026-09.md)
- [2026年9月](./articles/monthly/2026-09.md)
- [2026年9月](./articles/monthly/2026-09.md)
- [2026年8月](./articles/monthly/2026-08.md)
- [2026年8月](./articles/monthly/2026-08.md)
- [2026年8月](./articles/monthly/2026-08.md)
- [2026年8月](./articles/monthly/2026-08.md)
- [2026年8月](./articles/monthly/2026-08.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)
- [2026年7月](./articles/monthly/2026-07.md)

---

## 手動実行

```bash
# Ollama 版
bash ~/projects/econ_digest/scripts/run_econ_ollama.sh

# muse 版（比較用サブモデル。11:00 相当）
bash ~/projects/econ_digest/scripts/run_econ_muse.sh

# Haiku 版（完了後に比較ページも自動生成）
bash ~/projects/econ_digest/scripts/run_econ_haiku.sh

# 比較ページのみ（Ollama と Haiku の記事が揃っている場合。muse があれば3枚で並ぶ）
python3 ~/projects/econ_digest/scripts/generate_compare.py \
  --week-file 0704 --week-label "6/28〜7/4" --year 2026

# ログ確認
tail -f ~/projects/econ_digest/econ_digest.log        # Ollama
tail -f ~/projects/econ_digest/econ_digest_muse.log   # muse
tail -f ~/projects/econ_digest/econ_digest_haiku.log  # Haiku
```

---

## 収集トピック

日経平均・ドル円・日銀/FRB金融政策・GDP/CPI・企業決算・海外経済（米中欧）
