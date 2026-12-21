# 台股熱門 ETF 成分股、權重與重疊比較

網址：https://fdz59q7ggf-commits.github.io/etf/

整理 0050、0056、00878、00919、00929、00981A 的完整成分股與權重、持股異動追蹤（兩期快照比較加碼／減碼／新進／刪除）、最近一次換股名單，以及兩兩之間的持股重疊。

- 持股資料日期：2026/12/21
- 來源：元大投信官網（0050、0056）、MoneyDJ 全部持股（00878、00919、00929）；換股名單整理自經理人、自由時報、今周刊報導
- 原始資料：`data/snapshots.csv`（每期快照一列一檔股票：日期、ETF、代號、名稱、類型、股數、權重%），新的一期直接加在最下面

本頁為資料整理，不構成投資建議。

## 自動更新

`.github/workflows/update.yml` 每個交易日（台北時間 15:40）執行：

1. `tools/update_holdings.py`：從 MoneyDJ 抓六檔 ETF 最新持股，新的一期附加到 `data/snapshots.csv`（同一檔同一天已存在就略過）
2. `tools/build_page.py`：用 `tools/page.tpl` 與 `data/*.csv` 重新產生 `index.html`
3. 有變動才 commit 並 push，GitHub Pages 自動上線

換股名單（`data/changes.csv`）仍需人工補上。手動執行：GitHub 的 Actions 頁面選「每日更新 ETF 持股」→ Run workflow。
