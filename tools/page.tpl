<!DOCTYPE html>
<html lang="zh-Hant-TW">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>台股 ETF 成分股追蹤</title>
<style>
:root{--fg:#1f1e1c;--muted:#6b6862;--bg:#f6f5f0;--panel:#fff;--line:#e6e3da;--ok:#2f7d4f;--bad:#b3372f;--accent:#c96442;--accent2:#3b6ea8;--new:#2f62a8;--soft:#f1efe8}
@media (prefers-color-scheme:dark){:root{--fg:#ecebe6;--muted:#a19f97;--bg:#1a1917;--panel:#252422;--line:#3a3935;--ok:#6cc08b;--bad:#ec7a70;--accent:#e08a6b;--accent2:#7fa8e6;--new:#7fa8e6;--soft:#2e2d2a}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--fg);font-family:-apple-system,BlinkMacSystemFont,"PingFang TC","Noto Sans TC","Microsoft JhengHei",sans-serif;line-height:1.5}
.wrap{max-width:1120px;margin:0 auto;padding:20px 16px 48px;display:flex;flex-direction:column;gap:20px}
h1{font-family:"Noto Serif TC",serif;font-weight:400;font-size:26px;margin:0}
.sub{color:var(--muted);font-size:13px;margin:4px 0 0}
.modes{display:inline-flex;border:1px solid var(--line);border-radius:999px;background:var(--panel);padding:3px;gap:2px}
.modes button{font:inherit;font-size:14px;border:0;background:none;color:var(--fg);padding:6px 16px;border-radius:999px;cursor:pointer}
.modes button[aria-pressed="true"]{background:var(--fg);color:var(--bg)}
.chips{display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:10px}
.chip{font:inherit;text-align:left;cursor:pointer;background:var(--panel);border:1.5px solid var(--line);border-radius:10px;padding:10px 12px;color:var(--fg);display:flex;flex-direction:column;gap:2px;position:relative}
.chip:hover{border-color:var(--muted)}
.chip:focus-visible{outline:2px solid var(--accent2);outline-offset:2px}
.chip[aria-pressed="true"]{border-color:var(--accent);box-shadow:0 0 0 1px var(--accent) inset}
.chip .code{font-weight:700;font-size:17px}
.chip .nm{font-size:13px}
.chip .meta{font-size:12px;color:var(--muted)}
.is-us .tw-only{display:none}
.chip .ann{font-size:14px;font-weight:600;color:var(--accent)}
.chip .badge{position:absolute;top:8px;right:10px;font-size:11px;padding:0 6px;border-radius:999px;background:var(--soft);color:var(--muted)}
.chip .chk{position:absolute;top:8px;right:10px;width:18px;height:18px;border-radius:4px;border:1.5px solid var(--muted);display:none}
body.cmp .chip .badge{display:none}
body.cmp .chip .chk,body.alloc .chip .chk{display:block}
.chip .chk{overflow:visible}
body.alloc .chip .badge{display:none}
.chip .offnote{display:none;font-size:12px;color:var(--muted)}
.chip.off{opacity:.55;cursor:not-allowed}
.chip.off .offnote{display:block}
body.cmp .chip[aria-pressed="true"] .chk,body.alloc .chip[aria-pressed="true"] .chk{background:var(--accent);border-color:var(--accent)}
.hint{font-size:13px;color:var(--muted);margin:-8px 0 0}
.card{background:var(--panel);border:1px solid var(--line);border-radius:10px;padding:18px}
.card h2{font-size:17px;font-weight:600;margin:0 0 4px}
.note{color:var(--muted);font-size:13px;margin:0 0 12px}
.kpis{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px}
.kpi{background:var(--panel);border:1px solid var(--line);border-radius:10px;padding:12px 14px}
.kpi .l{font-size:12px;color:var(--muted)}
.kpi .v{font-family:"Noto Serif TC",serif;font-size:24px;line-height:1.2;margin-top:2px}
.kpi .s{font-size:12px;color:var(--muted)}
.grid2{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:20px}
@media (max-width:820px){.grid2{grid-template-columns:minmax(0,1fr)}}
.scroll{overflow-x:auto}
.tall{max-height:none}
.more{margin:4px 0;padding:6px 14px;border:1px solid var(--line);background:var(--soft);color:var(--fg);border-radius:8px;font:inherit;font-size:13px;cursor:pointer}
.nmcol{position:sticky;left:0;background:var(--panel);z-index:1}
#cmp-perf td:first-child,#cmp-head th:first-child,.hm th:first-child,#pair td:first-child,#pair th:first-child,#common td:first-child,#cmhead th:first-child{position:sticky;left:0;background:var(--panel);z-index:1}
table{border-collapse:collapse;width:100%;font-size:14px;font-variant-numeric:tabular-nums}
th{text-align:left;font-weight:600;color:var(--muted);font-size:12px;padding:6px 8px;border-bottom:1px solid var(--line);white-space:nowrap;position:sticky;top:0;background:var(--panel)}
td{padding:6px 8px;border-bottom:1px solid var(--line);vertical-align:top}
.num{text-align:right;white-space:nowrap}
.bar{display:inline-block;height:8px;border-radius:2px;vertical-align:middle;margin-right:6px;background:var(--accent)}
.bar.b2{background:var(--accent2)}
.tag{display:inline-block;font-size:12px;padding:0 6px;border-radius:999px;margin-left:6px;border:1px solid currentColor;white-space:nowrap}
.add{color:var(--ok)}.del{color:var(--bad)}.newc{color:var(--new)}
.lot{color:var(--accent);font-weight:700}.fut{font-weight:600}.odd{color:var(--muted);font-size:12px;font-weight:400}
.add .lot,.del .lot{color:inherit}
.fold>summary{cursor:pointer;list-style:none;display:flex;align-items:center;justify-content:space-between}
.fold>summary::-webkit-details-marker{display:none}
.fk{font-size:13px;color:var(--muted);white-space:nowrap;margin-left:8px}
.fold>summary::after{content:"＋";color:var(--muted);font-size:20px;line-height:1}
.fold[open]>summary::after{content:"－"}
.fh{font-size:18px;font-weight:600;margin:0;padding:2px 0 10px;display:block;flex:1}
.fold>*:not(summary){margin-top:12px}
.explain{margin:0 0 8px}.explain summary{cursor:pointer;color:var(--muted);font-size:13px}
.sortbtn{background:none;border:0;color:inherit;font:inherit;cursor:pointer;padding:0;text-decoration:underline dotted}
.ctrl{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin-bottom:12px;font-size:14px}
select,input[type=search]{font:inherit;font-size:14px;padding:6px 10px;border-radius:8px;border:1px solid var(--line);background:var(--panel);color:var(--fg)}
input[type=search]{min-width:200px}
.hbars{display:flex;flex-direction:column;gap:4px}
.hb{display:grid;grid-template-columns:88px minmax(0,1fr) 52px;align-items:center;gap:8px;font-size:13px}
.hb .lab{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.hb .trk{height:14px;background:var(--soft);border-radius:3px;overflow:hidden}
.hb .fill{height:100%;background:var(--accent);border-radius:3px}
.hb .fill.other{background:var(--muted);opacity:.5}
.hb .val{text-align:right;font-variant-numeric:tabular-nums}
.stats{display:flex;gap:8px;flex-wrap:wrap;margin-bottom:12px}
.stat{border:1px solid var(--line);border-radius:8px;padding:4px 10px;font-size:13px}
.stat b{font-size:17px;margin-left:4px}
.empty{color:var(--muted);padding:16px 8px}
.hm td{text-align:center;border:1px solid var(--line);min-width:70px;padding:8px;cursor:pointer}
.hm td.self{cursor:default;color:var(--muted)}
.hm td.sel{outline:2px solid var(--fg);outline-offset:-2px}
.hm th{text-align:center;position:static}
.big{font-weight:600}.small{display:block;font-size:12px;color:var(--muted)}
.list{font-size:13px}
.pills{display:flex;flex-wrap:wrap;gap:6px}
.pill{font-size:13px;border:1px solid var(--line);border-radius:999px;padding:2px 10px;background:var(--soft)}
.legend{display:flex;gap:14px;font-size:12px;color:var(--muted);margin-bottom:8px}
.legend i{display:inline-block;width:10px;height:10px;border-radius:2px;margin-right:4px;vertical-align:middle}
[hidden]{display:none!important}
footer{font-size:12px;color:var(--muted);line-height:1.8}
footer a{color:inherit}
.hf{display:grid;grid-template-columns:repeat(auto-fit,minmax(140px,1fr));gap:10px;align-items:end;font-size:14px}
.hf label{display:flex;flex-direction:column;gap:4px;color:var(--muted);min-width:0}
.hf input,.hf select,.pxin{font:inherit;font-size:16px;padding:6px 8px;border:1px solid var(--line);border-radius:8px;background:var(--bg);color:var(--fg);min-width:0;width:100%}
.pxin{width:96px}
#h-rows td:first-child{white-space:nowrap}
.pie-wrap{display:flex;gap:16px;align-items:center;flex-wrap:wrap;margin-bottom:8px}
.pie-wrap svg{width:150px;height:150px;flex:none}
.legend{font-size:13px;display:flex;flex-direction:column;gap:4px;min-width:0;flex:1 1 180px}
.legend div{display:grid;grid-template-columns:auto minmax(0,1fr) auto;gap:6px;align-items:center}
.legend .sw{width:10px;height:10px;border-radius:2px}
.legend .nm,.pl .lab{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;min-width:0}
.pl{display:grid;grid-template-columns:minmax(80px,150px) minmax(0,1fr) auto;gap:8px;align-items:center;font-size:13px;margin:6px 0}
.pltrk{position:relative;height:12px;background:var(--soft);border-radius:4px}
.pltrk::after{content:"";position:absolute;left:50%;top:-2px;bottom:-2px;width:1px;background:var(--muted)}
.plbar{position:absolute;top:0;bottom:0;border-radius:3px}
.chsub{font-size:13px;color:var(--muted);margin:14px 0 6px}
.chnote{font-size:12px;color:var(--muted);margin:10px 0 0}
.hintrow{display:flex;align-items:center;justify-content:space-between;gap:12px;flex-wrap:wrap;margin:-8px 0 0}
.hintrow .hint{margin:0;flex:1 1 220px}
.abar{position:fixed;left:0;right:0;bottom:0;z-index:20;display:flex;gap:10px;align-items:center;justify-content:space-between;padding:10px 16px calc(10px + env(safe-area-inset-bottom));background:var(--panel);border-top:1px solid var(--line);box-shadow:0 -4px 14px rgba(0,0,0,.08);font-size:14px}
.abar[hidden]{display:none!important}
#ab-txt{min-width:0;font-size:13px;line-height:1.5}
.abar .abtn{display:flex;gap:8px;flex:none}
#v-alloc{padding-bottom:120px}
.modes button{white-space:nowrap}
@media (max-width:600px){.modes button{padding:6px 9px;font-size:13px}body.alloc .chips{grid-template-columns:repeat(2,minmax(0,1fr))}
table.stk thead{display:none}table.stk{font-size:13px}table.stk tr{display:flex;flex-wrap:wrap;gap:4px 14px;padding:10px 0;border-bottom:1px solid var(--line)}table.stk td{border:0;padding:0;text-align:left!important;white-space:normal}table.stk td:first-child{width:100%;font-weight:600;font-size:15px}table.stk td[data-l]::before{content:attr(data-l) ' ';color:var(--muted);font-size:12px}#h-rows td:last-child{display:none}}
.chip .chk::after{content:"";position:absolute;left:5px;top:1px;width:5px;height:10px;border:solid #fff;border-width:0 2px 2px 0;transform:rotate(45deg);display:none}
.chip[aria-pressed="true"] .chk::after{display:block}
.notice{margin:0;padding:10px 14px;border-radius:10px;background:var(--soft);font-size:14px;line-height:1.6}
</style>
</head>
<body>
<div class="wrap">
<header>
<h1>台股 ETF 成分股追蹤</h1>
<p class="sub">最新持股：__LATEST__。<span id="status" class="sub" style="display:block">__STATUS__</span></p>
</header>

<div><div class="modes" role="group" aria-label="檢視模式"><button id="m-single" aria-pressed="true">單檔檢視</button><button id="m-cmp" aria-pressed="false">多檔比較</button><button id="m-alloc" aria-pressed="false">配置範本</button><button id="m-hold" aria-pressed="false">我的持股</button></div></div>
<div class="chips" id="chips"></div>
<section class="card" id="ann-sec" style="margin-top:16px"><h2>含息年化報酬（3 年）一覽</h2><p class="note">各檔淨值含息報酬的三年年化，由高到低。</p><div class="hbars" id="ann-chart"></div></section>
<section class="card" id="div-sec" style="margin-top:16px"><details class="fold"><summary><span class="fh">近期除息與領息</span><span class="fk" id="fk-div"></span></summary><p class="note">只列已公告的日期，還沒公告的不推測。金額為每股配息（元）。</p><div class="scroll"><table class="stk"><thead><tr><th>股票</th><th>除息日</th><th>領息日</th><th class="num">每股（元）</th><th>狀態</th></tr></thead><tbody id="div-rows"></tbody></table></div></details></section>
<div class="hintrow"><p class="hint" id="hint"></p><button type="button" id="alloc-clear" class="more">清除勾選</button></div>

<!-- 單檔 -->
<main id="v-single">
<div style="display:flex;flex-direction:column;gap:20px">
<div class="kpis" id="kpis"></div>
<div class="grid2">
<section class="card tw-only"><details class="fold"><summary><span class="fh">持股異動追蹤</span><span class="fk" id="fk-track"></span></summary>
<details class="explain"><summary>說明</summary><div class="note">增加＝加碼、減少＝減碼；前期沒有＝新進、最新沒有或只剩 0＝刪除。「照比例加碼／減碼」是申購或贖回造成，變動幅度接近全部持股的中位數。期貨另列為期貨部位。權重變動也可能只是股價漲跌。</div></details>
<div class="ctrl"><label>和 <select id="t-prev" aria-label="比較的前期日期"></select> 比</label><span id="t-latest" class="note" style="margin:0"></span><label><input type="checkbox" id="t-only" checked> 只看有變動</label></div>
<div class="stats" id="t-stats"></div>
<div class="scroll tall"><table><thead><tr><th class="nmcol">股票</th><th class="num">前期張</th><th class="num">最新張</th><th class="num">變動</th><th class="num"><button type="button" id="t-pct" class="sortbtn">變動 %</button></th><th class="num">權重 %</th><th></th></tr></thead><tbody id="track"></tbody></table></div>
</details></section>
<section class="card"><details class="fold"><summary><span class="fh">權重最高的 15 檔</span><span class="fk" id="fk-top15"></span></summary><p class="note" id="hb-note"></p><div class="hbars" id="hbars"></div></details></section>
</div>
<section class="card"><details class="fold"><summary><span class="fh">完整持股</span><span class="fk" id="fk-holdings"></span></summary>
<div class="ctrl"><input type="search" id="h-q" placeholder="搜尋股票名稱或代號" aria-label="搜尋持股"><span class="note" style="margin:0" id="h-count"></span></div>
<div class="scroll tall"><table><thead><tr><th class="num">#</th><th>代號</th><th>股票</th><th class="num">張數</th><th class="num">權重 %</th><th class="num">收盤</th><th class="num">漲跌 %</th><th class="num">本益比</th><th class="num">殖利率 %</th><th>也被這些 ETF 持有</th></tr></thead><tbody id="holdings"></tbody></table></div></details></section>
<section class="card tw-only"><details class="fold"><summary><span class="fh">報酬與產業分布</span></summary><p class="note">報酬含息，單位為百分比。產業依每日持股權重計算；「未分類」是查不到產業別的股票。</p><div class="hbars" id="sect-bars" style="margin-bottom:12px"></div><div class="grid2"><div><div class="note" id="perf-t"></div><div class="scroll"><table><thead><tr><th>期間</th><th class="num">市價</th><th class="num">淨值</th><th class="num">含息年化（淨值）</th></tr></thead><tbody id="perf"></tbody></table></div></div><div><div class="note" id="sect-t"></div><div class="scroll tall"><table><thead><tr><th>產業</th><th class="num">比例 %</th></tr></thead><tbody id="sect"></tbody></table></div></div></div></details></section>
<section class="card tw-only"><details class="fold"><summary><span class="fh">基金資訊：配息與受益人數</span><span class="fk" id="fk-fund"></span></summary><div class="note">近 12 次配息（每單位，元）</div><div class="hbars" id="div-bars" style="margin-bottom:12px"></div><div class="grid2"><div><div class="scroll tall"><table><thead><tr><th>除息日</th><th>發放日</th><th class="num">配息</th><th class="num">年化配息率 %</th></tr></thead><tbody id="divs"></tbody></table></div></div><div><div class="note">受益人數（月）</div><div class="scroll tall"><table><thead><tr><th>月份</th><th class="num">受益人數</th><th class="num">月增率 %</th><th class="num">規模（億）</th></tr></thead><tbody id="holdn"></tbody></table></div></div></div></details></section>
<section class="card"><details class="fold"><summary><span class="fh">最近一次成分股調整</span><span class="fk" id="fk-chg"></span></summary><div id="chg"></div></details></section>
<details class="fold"><summary><span class="fh">其他指標</span></summary><div class="kpis" id="kpis-mid"></div>
<div class="kpis tw-only" id="kpis2"></div></details>
<details class="explain"><summary>說明</summary><div class="note">前十大合計超過 60% 為集中度高、45% 至 60% 為中等、低於 45% 為分散（經驗上的粗略標準）。</div></details>
<section class="card"><details class="fold"><summary><span class="fh">基本資料</span></summary><div class="kpis" id="kpis3"></div></details></section>
</div>
</main>

<!-- 比較 -->
<main id="v-alloc" hidden>
<div style="display:flex;flex-direction:column;gap:20px">
<p class="notice" role="note">這是網友分享的配置範本，只供參考，不是投資建議。你實際買的在「我的持股」，可以在那裡和範本比較。</p>
<section class="card" id="sec-look"><details class="fold"><summary><span class="fh">穿透持股</span><span class="fk" id="fk-look"></span></summary><p class="note" id="alloc-cov"></p><p class="note">00428A 申購 2027/1/4–1/6，掛牌日待公告，預計 2027/3 首次除息，掛牌後才納入。00864B 與 00865B 二選一，目前只放 00865B；00864B 僅供參考。</p><div class="scroll tall"><table><thead><tr><th>股票</th><th class="num">占組合 %</th><th class="num">來源 ETF</th></tr></thead><tbody id="look"></tbody></table></div>
<details class="explain"><summary>說明</summary><div class="note"><span id="alloc-note"></span>以各 ETF 最新持股的權重，乘上配置比例後加總，只顯示比例。同一公司跨市場的對應見 data/stock_alias.csv。債券與待募集的 ETF 不穿透。</div></details></details></section>
<section class="card"><details class="fold"><summary><span class="fh">配置比例</span><span class="fk" id="fk-alloc"></span></summary><p class="note" id="alloc-sum"></p><div class="scroll"><table><thead><tr><th></th><th>類別</th><th>ETF</th><th class="num">占比 %</th><th>持股資料</th></tr></thead><tbody id="alloc-rows"></tbody></table></div></details></section>
<section class="card"><details class="fold"><summary><span class="fh">債券 ETF</span><span class="fk" id="fk-bond"></span></summary><div class="scroll"><table><thead><tr><th>代號</th><th class="num">殖利率 %</th><th class="num">折溢價 %</th><th class="num">總費用 %</th><th class="num">規模（億）</th><th>最近配息</th></tr></thead><tbody id="bond-rows"></tbody></table></div><p class="note">匯率與價格波動未接入。資料來自 MoneyDJ。</p></details></section>
<section class="card"><details class="fold"><summary><span class="fh">配息與總報酬（範本圖片）</span><span class="fk">圖片數據，未查證</span></summary>
<p class="note">取自網友分享的「短債與現金流 ETF」2027 配置示例（2026/12/26 更新，數據截至 2026/12/24）。範本與圖片的比例一致，只有債券一格可二選一：00864B 或 00865B，目前預設 00865B。</p>
<div class="scroll"><table><thead><tr><th>代號</th><th class="num">近一年含息總報酬</th><th class="num">年化配息率</th><th>配息方式</th><th class="num">最近每單位配息</th></tr></thead><tbody>
<tr><td>00864B</td><td class="num">+8.52%</td><td class="num">4.67%</td><td>季配</td><td class="num">0.56 元</td></tr>
<tr><td>00865B</td><td class="num">+8.51%</td><td class="num">—</td><td>不配息</td><td class="num">—</td></tr>
<tr><td>00401A</td><td class="num">—</td><td class="num">14.71%</td><td>月配</td><td class="num">0.133 元</td></tr>
<tr><td>00404A</td><td class="num">—</td><td class="num">16.35%</td><td>季配</td><td class="num">0.30 元</td></tr>
<tr><td>00406A</td><td class="num">—</td><td class="num">27.51%</td><td>月配</td><td class="num">0.138 元</td></tr>
<tr><td>00428A</td><td class="num">—</td><td class="num">—</td><td>規劃月配，尚無配息紀錄</td><td class="num">—</td></tr>
</tbody></table></div>
<details class="explain"><summary>說明</summary><div class="note">配息不等於總報酬；總報酬包含價格變動與配息再投入。年化配息率 = 最近一次每單位配息 × 每年配息次數 ÷ 收盤價，單次配息變動會讓數字差很多。圖片算法與網站不同：網站的殖利率是 MoneyDJ 近十二個月配息，例如 00404A 圖片為 16.35%，網站目前為 17.98%。00865B 美元報酬約 +3.38%、美元升值約 4.97%（圖片數據，未查證）。00428A 申購 2027/1/4–1/6，掛牌日待公告，預計 2027/3 首次除息（圖片數據，未查證）。</div></details>
</details></section>

</div>
</main>

<main id="v-hold" hidden>
<div style="display:flex;flex-direction:column;gap:20px">
<p class="notice" role="note">紀錄只存在你這台裝置的瀏覽器，不會上傳，別人看不到。換裝置或清除瀏覽器資料就會看不到，請定期匯出備份。</p>
<section class="card"><details class="fold"><summary><span class="fh">我的持股</span><span class="fk" id="fk-hold"></span></summary>
<div class="ctrl" style="margin:0 0 12px"><label>美元匯率（台幣/美元）<input id="fx-rate" type="number" inputmode="decimal" step="0.001" min="0" style="width:110px"></label><label>匯率日期<input id="fx-date" type="date"></label><span class="note" id="fx-note" style="margin:0"></span></div>
<div class="kpis" id="h-kpis"></div>
<div class="scroll"><table class="stk"><thead><tr><th>股票</th><th class="num">股數</th><th class="num">平均成本</th><th class="num">現價</th><th class="num">現值</th><th class="num">損益（%）</th><th class="num">占比 %</th></tr></thead><tbody id="h-rows"></tbody></table></div>
<p class="note" id="h-unp"></p>
<details class="explain"><summary>說明</summary><div class="note">平均成本含手續費；賣出時按平均成本計算已實現損益。未實現損益已扣除台股的預估賣出手續費與證交稅（債券 ETF 免稅），美元與臺銀金的賣出費用不估。現價取每日更新的 ETF 市價或股票收盤價，沒有時請直接輸入。不含配息。</div></details>
</details></section>
<section class="card"><details class="fold"><summary><span class="fh">圖表分析</span><span class="fk" id="fk-chart"></span></summary><div id="ch-body"></div></details></section>
<section class="card"><details class="fold"><summary><span class="fh">新增或修改紀錄</span></summary>
<div class="hf">
<label>買賣<select id="h-side"><option value="buy">買進</option><option value="sell">賣出</option></select></label>
<label>代號<input id="h-code" list="h-codes" autocomplete="off" placeholder="例 0050"></label>
<label>日期<input id="h-date" type="date"></label>
<label>股數<input id="h-shares" type="number" inputmode="numeric" min="1" step="1" placeholder="例 2000"></label>
<label>每股價格<input id="h-price" type="number" inputmode="decimal" min="0" step="any"></label>
</div>
<p class="note" id="h-est"></p>
<details class="explain"><summary>手動填手續費（一般不用）</summary><div class="hf"><label>手續費（選填）<input id="h-fee" type="number" inputmode="decimal" min="0" step="any" placeholder="不填則用 0.1425%"></label></div><div class="note">預設手續費是成交金額 × 0.1425%（不足 1 元捨去），賣出另估證交稅：股票 0.3%，股票型 ETF 0.1%，債券 ETF 免徵（免徵到 2036 年 12 月 31 日）。</div></details>
<datalist id="h-codes"></datalist>
<div class="ctrl" style="margin:12px 0 0"><button type="button" id="h-add" class="more">新增紀錄</button><button type="button" id="h-cancel" class="more" hidden>取消修改</button><span class="note" id="h-msg" style="margin:0" aria-live="polite"></span></div>
</details></section>
<section class="card"><details class="fold"><summary><span class="fh">配息（依買賣紀錄估算）</span><span class="fk" id="fk-hdiv"></span></summary>
<div class="scroll"><table class="stk"><thead><tr><th>股票</th><th>除息日</th><th>領息日</th><th class="num">股數</th><th class="num">每股（元）</th><th class="num">金額（元）</th><th>狀態</th></tr></thead><tbody id="hdiv-rows"></tbody></table></div>
<p class="note" id="hdiv-note"></p>
<p class="note">金額為稅前估算，未扣二代健保補充保費與匯費。只計除息日之前持有的股數：除息當天買進不算，當天賣出仍可領。本站配息資料從 2025 年初起（部分 ETF 更晚），更早買進的可能少算。</p>
</details></section>
<section class="card"><details class="fold"><summary><span class="fh">買賣紀錄</span><span class="fk" id="fk-recs"></span></summary>
<div class="scroll"><table><thead><tr><th>日期</th><th>股票</th><th>買賣</th><th class="num">股數</th><th class="num">每股價格</th><th class="num">手續費</th><th class="num">證交稅</th><th></th></tr></thead><tbody id="h-recs"></tbody></table></div>
<div class="ctrl" style="margin:12px 0 0"><button type="button" id="h-export" class="more">匯出備份</button><label class="more" style="cursor:pointer">匯入備份<input type="file" id="h-import" accept="application/json,.json" style="display:none"></label></div>
</details></section>
</div></main>
<div id="alloc-bar" class="abar" hidden><span id="ab-txt"></span><span class="abtn"><button type="button" id="ab-look" class="more">看結果</button><button type="button" id="ab-clear" class="more">清除</button></span></div>
<main id="v-cmp" hidden>
<div style="display:flex;flex-direction:column;gap:20px">
<section class="card"><details class="fold"><summary><span class="fh">重疊程度</span><span class="fk" id="fk-overlap"></span></summary><p class="note">重疊權重：兩檔都持有的股票，各取較小的權重加總。越高代表越沒有分散效果。點格子看明細。</p>
<div class="scroll"><table class="hm"><thead id="hmhead"></thead><tbody id="heatmap"></tbody></table></div></details></section>
<section class="card"><details class="fold" open><summary><span class="fh">含息年化報酬排行</span></summary><p class="note">依含息年化由高到低排序；點欄位標題可改排序。</p>
<div class="scroll"><table><thead id="cmp-head"></thead><tbody id="cmp-perf"></tbody></table></div></details></section>
<section class="card"><details class="fold"><summary><span class="fh">兩檔明細</span></summary>
<div class="ctrl"><select id="pa" aria-label="第一檔"></select><span>vs</span><select id="pb" aria-label="第二檔"></select><span id="p-sum" class="note" style="margin:0"></span></div>
<div class="legend"><span><i style="background:var(--accent)"></i><span id="lg-a"></span></span><span><i style="background:var(--accent2)"></i><span id="lg-b"></span></span></div>
<div class="scroll tall"><table><thead><tr><th>共同持股</th><th>權重比較</th><th class="num" id="th-a"></th><th class="num" id="th-b"></th></tr></thead><tbody id="pair"></tbody></table></div>
<div class="grid2" style="margin-top:14px"><div><div class="note" id="only-a-t"></div><div class="pills" id="only-a"></div></div><div><div class="note" id="only-b-t"></div><div class="pills" id="only-b"></div></div></div>
</details></section>
<section class="card"><details class="fold"><summary><span class="fh">個股查詢：哪些 ETF 持有它？</span></summary>
<div class="ctrl"><input type="search" id="s-q" placeholder="例如：台積電、2382" aria-label="查詢個股" list="s-list"><datalist id="s-list"></datalist></div>
<div id="s-res" class="note"></div></details></section>
<section class="card"><details class="fold"><summary><span class="fh">共同持股排行</span></summary><p class="note">被至少 2 檔同時持有的股票。</p>
<div class="scroll tall"><table><thead id="cmhead"></thead><tbody id="common"></tbody></table></div></details></section>
</div>
</main>

<footer>
<div>資料來源：MoneyDJ、SEC（VOO）、證交所與櫃買中心｜收盤後資料，以投信公告為準，不構成投資建議。</div><div class="sub">網頁版本 __BUILT__（台北時間）</div>
<details class="explain"><summary>資料說明</summary><div class="note">
<p>持股與基金資料來自 MoneyDJ 全部持股，皆為各檔最新一期；VOO 持股來自 SEC N-PORT（季末申報），含息年化來自 Yahoo 調整後收盤價。股價與產業別來自證交所、櫃買中心。</p>
<p>00981A 的 12/14、12/18 持股取自自建追蹤表。</p>
<p>換股來源：<a href="https://www.managertoday.com.tw/articles/view/72307">經理人 2026/12/04</a>、<a href="https://ec.ltn.com.tw/article/breakingnews/5674792">自由時報 2026/12/16</a>、<a href="https://www.businesstoday.com.tw/article/category/183013/post/202606270004/">今周刊 2026/06/27</a>。</p>
<p>收盤後公開快照，非盤中即時持股；期貨部位不列入權重排行與重疊。第三方網站數字可能與投信官網有時間差，以投信公告為準。</p>
</div></details>
</footer>
</div>
<script>
(() => {
const DATA = __DATA__;
const $ = id => document.getElementById(id);
const el = (tag, text, cls) => { const e = document.createElement(tag); if (text != null) e.textContent = text; if (cls) e.className = cls; return e; };
const IDS = DATA.etfs.map(e => e.etf);
const META = {}; DATA.etfs.forEach(e => META[e.etf] = e);
const CHG = {}; DATA.changes.forEach(c => CHG[c.etf] = c);
const dates = {}; IDS.forEach(id => dates[id] = [...new Set(DATA.snap.filter(r => r.etf === id).map(r => r.date))].sort());
const latestOf = id => dates[id][dates[id].length - 1];
const snapOf = (id, d) => DATA.snap.filter(r => r.etf === id && r.date === d);
const lots = r => r.type === '期貨' ? r.shares : r.shares / 1000;
const f2 = v => v.toFixed(2);
const fz = v => v.toLocaleString('zh-TW', {maximumFractionDigits: 3});
// shares shown as 「12,554 張 496 股」: whole 張 bold and colored, 零股 small and muted; futures stay in 口
// v is in 張 (shares/1000) for stocks, or contracts for futures; signed adds +/−
const lotNodes = (v, fut, signed) => {
  const sg = v < 0 ? '−' : (signed && v > 0 ? '+' : '');
  if (fut) return [el('b', sg + Math.abs(v).toLocaleString('zh-TW') + ' 口', 'fut')];
  const sh = Math.round(Math.abs(v) * 1000), w = Math.floor(sh / 1000), odd = sh % 1000, out = [];
  if (w || !odd) out.push(el('b', sg + w.toLocaleString('zh-TW') + ' 張', 'lot'));
  if (odd) { if (out.length) out.push(' '); out.push(el('span', (w ? '' : sg) + odd + ' 股', 'odd')); }
  return out;
};
const H = {}; const by = {};
IDS.forEach(id => { H[id] = snapOf(id, latestOf(id)).filter(r => r.type === '股票' && r.weight > 0).sort((a,b) => b.weight - a.weight).map((r,i) => ({...r, w: r.weight, rank: i + 1})); by[id] = new Map(H[id].map(r => [r.code, r])); });
const holders = new Map(); IDS.forEach(id => H[id].forEach(r => { if (!holders.has(r.code)) holders.set(r.code, {code: r.code, name: r.name, list: []}); holders.get(r.code).list.push({etf: id, w: r.w}); }));
const has = (text, code, name) => !!text && (text.includes('(' + code + ')') || text.split(/[、（）()]/).map(s => s.trim()).includes(name));
const overlap = (a, b) => { let c = 0, ov = 0; const common = [];
  by[a].forEach((ra, code) => { const rb = by[b].get(code); if (rb) { c++; ov += Math.min(ra.w, rb.w); common.push({code, name: ra.name, wa: ra.w, wb: rb.w}); } });
  return {common: c, overlap: ov, rows: common}; };

// state
const st = {mode: 'single', etf: '0050', sel: new Set(IDS), pa: '0056', pb: '00878', allocSel: new Set()};
(() => { const p = new URLSearchParams(location.hash.slice(1));
  if (p.get('mode') === 'cmp') st.mode = 'cmp';
  if (p.get('mode') === 'alloc') st.mode = 'alloc';
  if (p.get('mode') === 'hold') st.mode = 'hold';
  if (IDS.includes(p.get('etf'))) st.etf = p.get('etf');
  if (p.get('sel')) { const s = p.get('sel').split(',').filter(x => IDS.includes(x)); if (s.length >= 2) st.sel = new Set(s); } })();
const save = () => { const p = new URLSearchParams(); p.set('mode', st.mode); if (st.mode === 'single') p.set('etf', st.etf); else if (st.mode === 'cmp') p.set('sel', [...st.sel].join(',')); history.replaceState(null, '', '#' + p); };

// chips
IDS.forEach(id => { const e = META[id]; const b = el('button', null, 'chip'); b.dataset.id = id;
  b.append(el('span', id, 'code'), el('span', e.name, 'nm'), el('span', e.style + '・' + H[id].length + ' 檔・' + dates[id].length + ' 期', 'meta'), el('span', null, 'chk'));
  const a3 = annRet(id, 'y3');
  b.append(el('span', a3 == null ? '含息年化 —' : '含息年化 3 年 ' + f2(a3) + '%' + (id === 'VOO' ? '（美元）' : ''), 'ann'));
  if (dates[id].length > 1) b.append(el('span', '有異動', 'badge'));
  b.append(el('span', '未掛牌，不能勾選', 'offnote'));
  b.addEventListener('click', () => {
    if (st.mode === 'single') st.etf = id;
    else if (st.mode === 'alloc') { if (DATA.alloc.rows.some(r => r.etf === id && (r.state === 'ok' || r.state === 'bond'))) { st.allocSel.has(id) ? st.allocSel.delete(id) : st.allocSel.add(id); } }
    else { if (st.sel.has(id)) { if (st.sel.size > 2) st.sel.delete(id); } else st.sel.add(id); }
    render(); });
  $('chips').append(b); });
// template ETFs without a holdings page (bond ETFs and not-yet-listed ones): cards only on the 配置範本 tab
const EXTRA = new Set();
DATA.alloc.rows.filter(r => !IDS.includes(r.etf)).forEach(r => { EXTRA.add(r.etf);
  const b = el('button', null, 'chip'); b.dataset.id = r.etf;
  const bn = ((DATA.alloc.bonds || []).find(x => x.etf === r.etf) || {}).name || '';
  b.append(el('span', r.etf, 'code'), el('span', bn || (r.state === 'pending' ? '待募集的 ETF' : '債券 ETF'), 'nm'),
    el('span', r.group + '・' + (r.state === 'bond' ? '債券，不穿透' : '未掛牌'), 'meta'), el('span', null, 'chk'), el('span', '未掛牌，不能勾選', 'offnote'));
  b.addEventListener('click', () => { if (st.mode !== 'alloc') return;
    if (r.state === 'ok' || r.state === 'bond') { st.allocSel.has(r.etf) ? st.allocSel.delete(r.etf) : st.allocSel.add(r.etf); } render(); });
  $('chips').append(b); });

$('m-single').addEventListener('click', () => { st.mode = 'single'; render(); });
$('m-cmp').addEventListener('click', () => { st.mode = 'cmp'; render(); });
$('m-alloc').addEventListener('click', () => { st.mode = 'alloc'; render(); });
$('m-hold').addEventListener('click', () => { st.mode = 'hold'; render(); });
$('ab-look').addEventListener('click', () => { const d = $('sec-look').querySelector('details'); d.open = true; if ($('sec-look').scrollIntoView) $('sec-look').scrollIntoView({behavior: 'smooth', block: 'start'}); });
$('ab-clear').addEventListener('click', () => { st.allocSel.clear(); render(); });

// ---------- single ----------
function kpi(l, v, s) { const d = el('div', null, 'kpi'); d.append(el('div', l, 'l'), el('div', v, 'v')); if (s) d.append(el('div', s, 's')); return d; }
function renderSingle() {
  const id = st.etf, e = META[id], h = H[id];
  const top10 = h.slice(0,10).reduce((s,r) => s + r.w, 0);
  let best = null; IDS.forEach(o => { if (o === id) return; const x = overlap(id, o); if (!best || x.overlap > best.overlap) best = {...x, o}; });
  const c = CHG[id];
  $('kpis-mid').replaceChildren(
    kpi('最大持股', h[0].name, '權重 ' + f2(h[0].w) + '%'),
    kpi('前十大合計', f2(top10) + '%', top10 > 60 ? '集中度高' : top10 > 45 ? '集中度中等' : '分散'),
    kpi('最近換股', id === 'VOO' ? '無（指數型）' : (c ? (c.effective === '—' ? '主動調整' : c.effective) : '—'), c ? c.review : ''),
    ...(id === 'VOO' ? [] : [kpi('最像哪一檔', best.o, '重疊權重 ' + f2(best.overlap) + '%')]));
  $('kpis').replaceChildren(kpi(id === 'VOO' ? '含息年化（3 年，美元）' : '含息年化報酬（3 年）', annLabel(id, 'y3'), id === 'VOO' ? 'Yahoo 調整後收盤價' : '年化，含配息'), kpi(id === 'VOO' ? '含息年化（成立以來，美元）' : '含息年化報酬（成立以來）', annLabel(id, 'since'), '年化，含配息'));
  $('kpis3').replaceChildren(kpi('持股檔數', h.length + ' 檔', e.index), kpi('追蹤指數', e.index || '—', ''));
  // bars
  const top = h.slice(0, 15); const rest = h.slice(15).reduce((s,r) => s + r.w, 0); const mx = Math.max(top[0].w, rest);
  $('hb-note').textContent = '其餘 ' + Math.max(0, h.length - 15) + ' 檔合計 ' + f2(rest) + '%。';
  $('fk-top15').textContent = '合計 ' + f2(top.reduce((a, r) => a + r.w, 0)) + '%';
  $('fk-holdings').textContent = h.length + ' 檔';
  $('fk-chg').textContent = c && c.effective && c.effective !== '—' ? c.effective : '—';
  const mk = (lab, w, other) => { const d = el('div', null, 'hb'); const t = el('div', null, 'trk'); const f = el('div', null, 'fill' + (other ? ' other' : '')); f.style.width = (w / mx * 100) + '%'; t.append(f); d.append(el('div', lab, 'lab'), t, el('div', f2(w) + '%', 'val')); d.title = lab + ' ' + f2(w) + '%'; return d; };
  $('hbars').replaceChildren(...top.map(r => mk(r.name, r.w)), ...(rest > 0 ? [mk('其他', rest, true)] : []));
  // track prev
  const ds = dates[id].slice(0, -1).reverse();
  $('t-prev').replaceChildren(...(ds.length ? ds.map(d => new Option(d, d)) : [new Option('（尚無前期）', '')]));
  $('t-prev').disabled = !ds.length; $('t-latest').textContent = '最新 ' + latestOf(id);
  drawTrack(); drawHoldings(); drawChg(); renderFund();
}
function r0(p, l) { return ((l || p).type || '') !== '股票'; }
function compare(id, prevD) {
  const P = new Map(snapOf(id, prevD).map(r => [r.code, r])), L = new Map(snapOf(id, latestOf(id)).map(r => [r.code, r]));
  const order = {'新進':0,'刪除':1,'加碼':2,'減碼':3,'照比例加碼':4,'照比例減碼':5,'期貨部位':6,'不變':7};
  const rows = [...new Set([...P.keys(), ...L.keys()])].map(code => { const p = P.get(code), l = L.get(code);
    const pl = p ? lots(p) : 0, ll = l ? lots(l) : 0;
    // 期貨（台指期）不是股票：另列為「期貨部位」，不計入新進、加碼、減碼
    const kind = r0(p, l) ? '期貨部位' : ll === 0 ? (pl === 0 ? '不變' : '刪除') : pl === 0 ? '新進' : ll > pl ? '加碼' : ll < pl ? '減碼' : '不變';
    return {code, name: (l || p).name, pl, ll, d: ll - pl, pw: p ? p.weight : 0, lw: l ? l.weight : 0, kind, type: (l || p).type};
  });
  // fund-wide change: the median share-count ratio of holdings present on both dates.
  // A holding whose change is close to that ratio was bought/sold in proportion (creation/redemption), not by the manager.
  const both = rows.filter(r => r.pl > 0 && r.ll > 0 && r.type === '股票');
  const ratios = both.map(r => r.ll / r.pl).sort((a, b) => a - b);
  const med = ratios.length >= 5 ? ratios[Math.floor(ratios.length / 2)] : null;
  rows.forEach(r => {
    if ((r.kind === '加碼' || r.kind === '減碼') && med && r.pl > 0 && r.ll > 0 && r.type === '股票') {
      const rel = (r.ll / r.pl) / med - 1;
      const tol = r.pl >= 50 ? 0.02 : 0.05;   // small holdings: whole-lot rounding is coarser
      if (Math.abs(rel) <= tol) r.kind = r.kind === '加碼' ? '照比例加碼' : '照比例減碼';
    }
    r.o = order[r.kind];
  });
  return rows.sort((a, b) => a.o - b.o || Math.abs(b.d) - Math.abs(a.d) || b.lw - a.lw);
}
// Long tables show the first LIM rows; a button expands them and collapses back to the table's top.
const LIM = 15;
function capRows(trs, key, tb, redraw) {
  if (trs.length <= LIM) return trs;
  st.expand = st.expand || {};
  const open = !!st.expand[key];
  const tr = el('tr'), td = el('td'); td.colSpan = tb.closest('table').tHead.rows[0].cells.length;
  const btn = el('button', open ? '收合' : '顯示全部 ' + trs.length + ' 檔', 'more'); btn.type = 'button';
  btn.addEventListener('click', () => {
    const sec = tb.closest('section'); st.expand[key] = !open;
    if (redraw) redraw(); else if (key === 'track') drawTrack(); else drawHoldings();
    if (open && sec && sec.scrollIntoView) sec.scrollIntoView({block: 'start'});
  });
  td.append(btn); tr.append(td);
  return [...(open ? trs : trs.slice(0, LIM)), tr];
}
function drawTrack() {
  const id = st.etf, prev = $('t-prev').value, tb = $('track');
  const msg = t => { const tr = el('tr'); const td = el('td', t, 'empty'); td.colSpan = 7; tr.append(td); tb.replaceChildren(tr); };
  if (!prev) { $('t-stats').replaceChildren(); $('fk-track').textContent = ''; return msg('目前只存了 ' + latestOf(id) + ' 一期，下次更新資料後就能比較。'); }
  const rows = compare(id, prev); const cnt = {}; rows.forEach(r => cnt[r.kind] = (cnt[r.kind] || 0) + 1);
  const prop = (cnt['照比例加碼'] || 0) + (cnt['照比例減碼'] || 0);
  $('fk-track').textContent = '加碼 ' + (cnt['加碼'] || 0) + '・減碼 ' + (cnt['減碼'] || 0) + ((cnt['新進'] || cnt['刪除']) ? '・新進 ' + (cnt['新進'] || 0) + '・刪除 ' + (cnt['刪除'] || 0) : '') + (prop ? '・照比例 ' + prop : '');
  $('t-stats').replaceChildren(...[['加碼','add'],['減碼','del'],['照比例加碼',''],['照比例減碼',''],['期貨部位',''],['新進','newc'],['刪除','del'],['不變','']].map(([k,c]) => { const s = el('span', k, 'stat ' + c); s.append(el('b', cnt[k] || 0)); return s; }));
  // 變動 %: change in shares relative to the earlier date; 新進/刪除 have no base, shown as —
  rows.forEach(r => { r.pct = (r.pl > 0 && r.ll > 0) ? (r.ll - r.pl) / r.pl * 100 : null; });
  let show = $('t-only').checked ? rows.filter(r => r.kind !== '不變') : rows;
  if (st.trSort) { const {d} = st.trSort; show = [...show].sort((a, b) => {
    if (a.pct == null || b.pct == null) return (a.pct == null) - (b.pct == null);
    return (a.pct - b.pct) * d; }); }
  $('t-pct').textContent = '變動 %' + (st.trSort ? (st.trSort.d < 0 ? ' ↓' : ' ↑') : '');
  if (!show.length) return msg('這兩期之間沒有張數變動。');
  tb.replaceChildren(...capRows(show.map(r => { const tr = el('tr');
    const cls = {'加碼':'add','減碼':'del','新進':'newc','刪除':'del'}[r.kind] || '';
    const nm = el('td', r.name, 'nmcol'); nm.append(el('span', ' ' + r.code, 'note'));
    const dTd = el('td', '', 'num ' + (r.d > 0 ? 'add' : r.d < 0 ? 'del' : '')); dTd.append(...lotNodes(r.d, r.type === '期貨', true));
    const pc = el('td', r.pct == null ? '—' : (r.pct > 0 ? '+' : '') + f2(r.pct) + '%', 'num ' + (r.pct == null ? '' : r.pct > 0 ? 'add' : r.pct < 0 ? 'del' : ''));
    const w = el('td', f2(r.pw) + ' → ' + f2(r.lw), 'num');
    const k = el('td'); if (r.kind !== '不變') k.append(el('span', r.kind, 'tag ' + cls)); else k.textContent = '不變';
    const pTd = el('td', '', 'num'), lTd = el('td', '', 'num'); pTd.append(...lotNodes(r.pl, r.type === '期貨')); lTd.append(...lotNodes(r.ll, r.type === '期貨'));
    tr.append(nm, pTd, lTd, dTd, pc, w, k); return tr; }), 'track', tb));
}
function drawHoldings() {
  const id = st.etf, c = CHG[id], q = $('h-q').value.trim().toLowerCase();
  const rows = H[id].filter(r => !q || r.name.toLowerCase().includes(q) || r.code.includes(q)); const mx = H[id][0].w;
  const SK = {}; (DATA.stocks || []).forEach(r => SK[r.code] = r);
  const sd = (DATA.stocks || [])[0] ? (DATA.stocks[0].date || '').replace(/-/g, '/') : '';
  $('h-count').textContent = '共 ' + H[id].length + ' 檔' + (q ? '，符合 ' + rows.length + ' 檔' : '') + (sd && id !== 'VOO' ? '；股價資料日期 ' + sd + '（上市、上櫃收盤）' : '') + (id === 'VOO' ? '；持股來自 SEC N-PORT，報告日 ' + (H[id][0] ? (DATA.etfs.find(e => e.etf === 'VOO') || {}).date : '') : '');
  $('holdings').replaceChildren(...capRows(rows.map(r => { const tr = el('tr'); const nt = el('td', r.name);
    if (c && has(c.added, r.code, r.name)) nt.append(el('span', '新增', 'tag add'));
    if (c && has(c.removed, r.code, r.name)) nt.append(el('span', '已刪除・過渡中', 'tag del'));
    const wt = el('td', null, 'num'); const bar = el('span', null, 'bar'); bar.style.width = Math.max(2, Math.round(r.w / mx * 100)) + 'px'; wt.append(bar, el('span', f2(r.w)));
    const others = holders.get(r.code).list.filter(x => x.etf !== id).map(x => x.etf).join('、');
    const q2 = SK[r.code] || {}; const dash = v => (v === '' || v == null || isNaN(Number(v))) ? '—' : null;
    const chgCell = el('td', null, 'num');
    if (dash(q2.chg_pct)) chgCell.textContent = '—'; else { const v = Number(q2.chg_pct); chgCell.textContent = (v > 0 ? '+' : '') + f2(v); chgCell.style.color = v > 0 ? 'var(--bad)' : v < 0 ? 'var(--ok)' : ''; }
    const sTd = el('td', '', 'num'); if (id === 'VOO') sTd.textContent = '—'; else sTd.append(...lotNodes(lots(r), r.type === '期貨'));
    tr.append(el('td', r.rank, 'num'), el('td', r.code), nt, sTd, wt,
      el('td', dash(q2.close) ? '—' : f2(Number(q2.close)), 'num'), chgCell,
      el('td', dash(q2.pe) ? '—' : f2(Number(q2.pe)), 'num'), el('td', dash(q2.yield) ? '—' : f2(Number(q2.yield)), 'num'),
      el('td', others || '—', 'list')); return tr; }), 'holdings', $('holdings')));
}
function drawChgManual(box) {
  const c = CHG[st.etf];
  if (!c) { box.append(el('p', '沒有資料。', 'note')); return; }
  box.append(el('p', c.review + (c.effective && c.effective !== '—' ? '，' + c.effective + ' 生效' : '') + (c.note ? '。' + c.note : ''), 'note'));
  if (c.added) { const g = el('div', null, 'grid2'); const a = el('div'); a.append(el('div', '新增', 'note add')); const pa = el('div', null, 'pills'); c.added.split('、').forEach(s => pa.append(el('span', s, 'pill'))); a.append(pa);
    const d = el('div'); d.append(el('div', '刪除', 'note del')); const pd = el('div', null, 'pills'); c.removed.split('、').forEach(s => pd.append(el('span', s, 'pill'))); d.append(pd); g.append(a, d); box.append(g);
    if (c.source) { const p = el('p', '來源：', 'note'); const a2 = el('a', c.source); if (/^https:\/\//.test(c.url)) a2.href = c.url; a2.style.color = 'inherit'; p.append(a2); p.style.marginTop = '12px'; box.append(p); } }
}
// automatic 新進/刪除 from the daily holdings snapshots (observed dates, not official effective dates)
function drawChgDerived(box) {
  const dv = (DATA.derived || []).find(d => d.etf === st.etf);
  if (!dv) return;
  box.append(el('p', '自動比對（依每日持股資料）：' + dv.from + ' → ' + dv.to + '。這是觀察到的日期，不是官方生效日。', 'note'));
  const g = el('div', null, 'grid2'); const a = el('div'); a.append(el('div', '新進（自動）', 'note add')); const pa = el('div', null, 'pills');
  (dv.added.length ? dv.added : ['無']).forEach(x => pa.append(el('span', x, 'pill'))); a.append(pa);
  const d = el('div'); d.append(el('div', '刪除（自動）', 'note del')); const pd = el('div', null, 'pills');
  (dv.removed.length ? dv.removed : ['無']).forEach(x => pd.append(el('span', x, 'pill'))); d.append(pd); g.append(a, d); box.append(g);
}
function drawChg() { const box = $('chg'); box.replaceChildren(); drawChgManual(box); drawChgDerived(box); }
$('t-prev').addEventListener('change', drawTrack); $('t-only').addEventListener('change', drawTrack);
$('t-pct').addEventListener('click', () => { const c = st.trSort ? st.trSort.d : 0; st.trSort = c === 0 ? {d: -1} : c === -1 ? {d: 1} : null; drawTrack(); }); $('h-q').addEventListener('input', drawHoldings);

// ---------- compare ----------
function renderCmp() {
  const S = IDS.filter(id => st.sel.has(id));
  // annualized-return ranking with sortable columns
  const topSect = id => { const rows = (DATA.sect || []).filter(r => r.etf === id); if (!rows.length) return '—';
    const d = rows.map(r => r.date).sort().pop();
    return rows.filter(r => r.date === d).sort((a, b) => Number(b.pct) - Number(a.pct)).slice(0, 3).map(r => r.sector + ' ' + f2(Number(r.pct)) + '%').join('、'); };
  const COLS = [['y1', '一年'], ['y3', '三年年化'], ['y5', '五年年化'], ['since', '成立以來年化']];
  if (!st.cmpSort) st.cmpSort = {k: 'y3', d: -1};
  const rows = S.map(id => ({id, vals: Object.fromEntries(COLS.map(([k]) => [k, annRet(id, k)]))}));
  const sortKey = st.cmpSort.k, dir = st.cmpSort.d;
  rows.sort((a, b) => { const x = a.vals[sortKey], y = b.vals[sortKey];
    if (x == null && y == null) return a.id < b.id ? -1 : 1; if (x == null) return 1; if (y == null) return -1; return (x - y) * dir; });
  const head = el('tr'); head.append(el('th', '排名'), el('th', 'ETF'));
  COLS.forEach(([k, label]) => { const b = el('button', label + (sortKey === k ? (dir < 0 ? ' ▼' : ' ▲') : ''));
    b.type = 'button'; b.addEventListener('click', () => { st.cmpSort = {k, d: st.cmpSort.k === k ? -st.cmpSort.d : -1}; renderCmp(); });
    const th = el('th', null, 'num'); th.setAttribute('aria-sort', sortKey === k ? (dir < 0 ? 'descending' : 'ascending') : 'none'); th.append(b); head.append(th); });
  head.append(el('th', '前三大產業'));
  $('cmp-head').replaceChildren(head);
  $('cmp-perf').replaceChildren(...rows.map((r, i) => { const tr = el('tr');
    const f = v => v == null ? '—' : f2(v) + '%';
    tr.append(el('td', String(i + 1), 'num'), el('th', r.id + ' ' + (META[r.id] ? META[r.id].name : '')));
    COLS.forEach(([k]) => tr.append(el('td', f(r.vals[k]), 'num')));
    tr.append(el('td', topSect(r.id))); return tr; }));
  if (!st.sel.has(st.pa) || !st.sel.has(st.pb) || st.pa === st.pb) { let best = null; S.forEach((a,i) => S.forEach((b,j) => { if (j <= i) return; const x = overlap(a,b).overlap; if (!best || x > best.x) best = {a, b, x}; })); if (best) { st.pa = best.a; st.pb = best.b; } }
  const P = {}; let mx = 0; S.forEach((a,i) => S.forEach((b,j) => { if (j <= i) return; const x = overlap(a,b); P[a+'|'+b] = P[b+'|'+a] = x; mx = Math.max(mx, x.overlap); }));
  let bp = null; S.forEach((a,i) => S.forEach((b,j) => { if (j <= i) return; const x = overlap(a,b); if (!bp || x.overlap > bp.o) bp = {a, b, o: x.overlap}; }));
  $('fk-overlap').textContent = bp ? '最高 ' + f2(bp.o) + '%（' + bp.a + '・' + bp.b + '）' : '';
  const hr = el('tr'); hr.append(el('th')); S.forEach(id => hr.append(el('th', id))); $('hmhead').replaceChildren(hr);
  $('heatmap').replaceChildren(...S.map(a => { const tr = el('tr'); tr.append(el('th', a));
    S.forEach(b => { const td = el('td');
      if (a === b) { td.textContent = '—'; td.className = 'self'; }
      else { const x = P[a+'|'+b]; td.append(el('span', x.overlap.toFixed(1) + '%', 'big'), el('span', x.common + ' 檔共同', 'small'));
        td.style.background = 'color-mix(in srgb, var(--accent) ' + Math.round(x.overlap / mx * 60) + '%, transparent)';
        if ((a === st.pa && b === st.pb) || (a === st.pb && b === st.pa)) td.classList.add('sel');
        td.title = a + ' 與 ' + b + '：點我看明細';
        const pick = () => { st.pa = a; st.pb = b; renderCmp(); $('pa').scrollIntoView({behavior: 'smooth', block: 'center'}); };
        td.tabIndex = 0; td.setAttribute('role', 'button'); td.setAttribute('aria-label', a + ' 與 ' + b + '，重疊權重 ' + x.overlap.toFixed(1) + '%，點開明細');
        td.addEventListener('click', pick);
        td.addEventListener('keydown', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pick(); } }); }
      tr.append(td); });
    return tr; }));
  ['pa','pb'].forEach(k => { $(k).replaceChildren(...S.map(id => new Option(id + ' ' + META[id].name, id))); $(k).value = st[k]; });
  drawPair(); drawCommon(S);
}
function drawPair() {
  const a = st.pa, b = st.pb; if (a === b) return;
  const x = overlap(a, b); const rows = x.rows.sort((p,q) => Math.min(q.wa,q.wb) - Math.min(p.wa,p.wb));
  $('p-sum').textContent = '共同 ' + x.common + ' 檔，重疊權重 ' + f2(x.overlap) + '%';
  $('lg-a').textContent = a; $('lg-b').textContent = b; $('th-a').textContent = a + ' %'; $('th-b').textContent = b + ' %';
  const mx = Math.max(1, ...rows.map(r => Math.max(r.wa, r.wb)));
  $('pair').replaceChildren(...rows.map(r => { const tr = el('tr'); const bc = el('td');
    const b1 = el('span', null, 'bar'); b1.style.width = Math.max(2, r.wa / mx * 120) + 'px'; const b2 = el('span', null, 'bar b2'); b2.style.width = Math.max(2, r.wb / mx * 120) + 'px';
    const d1 = el('div'); d1.append(b1); const d2 = el('div'); d2.append(b2); bc.append(d1, d2);
    tr.append(el('td', r.name + '（' + r.code + '）'), bc, el('td', f2(r.wa), 'num'), el('td', f2(r.wb), 'num')); return tr; }));
  const only = (p, q) => H[p].filter(r => !by[q].has(r.code));
  const oa = only(a, b), ob = only(b, a);
  $('only-a-t').textContent = '只有 ' + a + ' 有（' + oa.length + ' 檔，合計 ' + f2(oa.reduce((s,r) => s + r.w, 0)) + '%）';
  $('only-b-t').textContent = '只有 ' + b + ' 有（' + ob.length + ' 檔，合計 ' + f2(ob.reduce((s,r) => s + r.w, 0)) + '%）';
  $('only-a').replaceChildren(...oa.map(r => el('span', r.name + ' ' + f2(r.w), 'pill')));
  $('only-b').replaceChildren(...ob.map(r => el('span', r.name + ' ' + f2(r.w), 'pill')));
}
['pa','pb'].forEach(k => $(k).addEventListener('change', () => { st[k] = $(k).value; if (st.pa === st.pb) { const o = [...st.sel].find(i => i !== st[k]); st[k === 'pa' ? 'pb' : 'pa'] = o; } renderCmp(); }));
function drawCommon(S) {
  const ch = el('tr'); ch.append(el('th', '股票'), el('th', '持有檔數', 'num')); S.forEach(id => ch.append(el('th', id, 'num'))); $('cmhead').replaceChildren(ch);
  const rows = [...holders.values()].map(h => ({...h, l: h.list.filter(x => S.includes(x.etf))})).filter(h => h.l.length >= 2)
    .sort((a,b) => b.l.length - a.l.length || b.l.reduce((s,x) => s + x.w, 0) - a.l.reduce((s,x) => s + x.w, 0));
  $('common').replaceChildren(...rows.map(h => { const tr = el('tr'); tr.append(el('td', h.name + '（' + h.code + '）'), el('td', h.l.length, 'num'));
    S.forEach(id => { const x = h.l.find(y => y.etf === id); tr.append(el('td', x ? f2(x.w) : '', 'num')); }); return tr; }));
}
[...holders.values()].sort((a,b) => a.code.localeCompare(b.code)).forEach(h => $('s-list').append(new Option(h.name + ' ' + h.code)));
$('s-q').addEventListener('input', () => {
  const q = $('s-q').value.trim().toLowerCase().split(/\s+/)[0] || ''; const box = $('s-res');
  if (!q) { box.textContent = '輸入股票名稱或代號。'; return; }
  const hit = [...holders.values()].filter(h => h.code === q || h.name.toLowerCase() === q || h.name.toLowerCase().includes(q) || h.code.startsWith(q)).slice(0, 5);
  if (!hit.length) { box.textContent = '這 6 檔 ETF 都沒有持有符合的股票。'; return; }
  box.replaceChildren(...hit.map(h => { const d = el('div'); d.style.marginBottom = '10px'; d.append(el('div', h.name + '（' + h.code + '）：被 ' + h.list.length + ' 檔持有'));
    const mx = Math.max(...h.list.map(x => x.w));
    const hb = el('div', null, 'hbars'); h.list.sort((a,b) => b.w - a.w).forEach(x => { const r = el('div', null, 'hb'); const t = el('div', null, 'trk'); const f = el('div', null, 'fill'); f.style.width = (x.w / mx * 100) + '%'; t.append(f); r.append(el('div', x.etf, 'lab'), t, el('div', f2(x.w) + '%', 'val')); hb.append(r); });
    d.append(hb); return d; }));
});

// annualized return (%) from a cumulative return (%) over `years`; '' when unknown
function annualize(v, years) {
  if (v === '' || v == null || !(years > 0)) return '';
  return (Math.pow(1 + Number(v) / 100, 1 / years) - 1) * 100;
}
// years from the fund's inception date to the NAV date
function yearsSinceInception(id, asOf) {
  const info = (DATA.info || []).filter(r => r.etf === id && r.inception).sort((a, b) => a.date < b.date ? 1 : -1)[0];
  if (!info || !asOf) return 0;
  const a = new Date(info.inception.replace(/\//g, '-')), b = new Date(asOf);
  return (b - a) / (365.25 * 864e5);
}

// annualized total return (%) of one ETF for a key: y1, y3, y5, since
// the annualized figure, or a plain label while the fund is too young for that period
function annLabel(id, key) {
  const v = annRet(id, key); if (v != null) return f2(v) + '%';
  const yrs = yearsSinceInception(id, latestOf(id));
  if (key === 'since' && yrs < 1) return '未滿一年';
  if (key === 'y3' && yrs < 3) return '未滿 3 年';
  return '—';
}
function annRet(id, key) {
  if (id === 'VOO') { const r = (DATA.voo_ret || [])[0]; const v = r ? Number(r[key]) : NaN; return isNaN(v) ? null : v; }
  const nv = (DATA.perf || []).find(r => r.etf === id && r.basis === '淨值');
  if (!nv) return null;
  // no annualized figure unless the fund has existed for the whole period (no short-period 年化)
  const yrs = yearsSinceInception(id, nv.date);
  const spec = {y1: ['p1y', 1], y3: ['p3y', 3], y5: ['p5y', 5], since: ['since', yrs]}[key];
  if (!spec || !(yrs >= spec[1]) || (key === 'since' && yrs < 1)) return null;
  const x = annualize(nv[spec[0]], spec[1]);
  return x === '' ? null : x;
}

// horizontal bars (same look as the holdings chart); items: [{label, value, text}]
function barRows(id, items) {
  const box = $(id); const max = Math.max(0, ...items.map(i => i.value || 0));
  box.replaceChildren(...items.map(it => { const row = el('div', null, 'hb');
    const fill = el('div', null, 'fill'); fill.style.width = (max > 0 ? Math.max(0, it.value || 0) / max * 100 : 0).toFixed(1) + '%';
    const trk = el('div', null, 'trk'); trk.append(fill);
    row.append(el('span', it.label, 'lab'), trk, el('span', it.text, 'num')); return row; }));
}
function drawAnnOverview() {
  const items = IDS.map(id => ({id, v: annRet(id, 'y3')})).filter(x => x.v != null).sort((a, b) => b.v - a.v);
  barRows('ann-chart', items.map(x => ({label: x.id + ' ' + (META[x.id] ? META[x.id].name : ''), value: Math.max(0, x.v), text: f2(x.v) + '%'})));
}

function renderFund() {
  const id = st.etf;
  const info = (DATA.info || []).filter(r => r.etf === id).sort((a,b) => a.date < b.date ? 1 : -1)[0];
  const divs = (DATA.div || []).filter(r => r.etf === id).sort((a,b) => a.ex_date < b.ex_date ? 1 : -1);
  const hold = (DATA.hold || []).filter(r => r.etf === id).sort((a,b) => a.month < b.month ? 1 : -1);
  const pct = v => (v === '' || v == null) ? '—' : f2(Number(v)) + '%';
  $('fk-fund').textContent = info && info.aum ? '規模 ' + (Number(info.aum) / 100).toLocaleString('zh-TW', {maximumFractionDigits: 0}) + ' 億' : '';
  if (info) {
    $('kpis2').replaceChildren(
      kpi('折溢價（最新）', pct(info.premium), '月均 ' + pct(info.premium_avg)),
      kpi('殖利率', pct(info.yield), '依近期配息'),
      kpi('基金規模', info.aum ? (Number(info.aum) / 100).toLocaleString('zh-TW', {maximumFractionDigits: 1}) + ' 億' : '—', '截至 ' + (info.holders_month || info.date)),
      kpi('受益人數', info.holders ? Number(info.holders).toLocaleString('zh-TW') : '—', info.holders_month || ''));
    $('kpis3').append(kpi('總管理費用', pct(info.total_fee), '經理費 ' + pct(info.mgmt_fee)), kpi('成立日', info.inception || '—', '上市 ' + (info.listed || '—')));
  } else { $('kpis2').replaceChildren(); }
  $('divs').replaceChildren(...(divs.length ? divs.map(d => { const tr = el('tr');
    tr.append(el('td', d.ex_date), el('td', d.pay_date), el('td', Number(d.amount).toFixed(4), 'num'), el('td', pct(d.annual_yield), 'num')); return tr; })
    : [(() => { const tr = el('tr'); const td = el('td', '尚無配息資料', 'empty'); td.colSpan = 4; tr.append(td); return tr; })()]));
  const recentDivs = divs.slice(0, 12).reverse();
  barRows('div-bars', recentDivs.map(d => ({label: d.ex_date, value: Number(d.amount), text: Number(d.amount).toFixed(4)})));
  $('holdn').replaceChildren(...(hold.length ? hold.map(h => { const tr = el('tr');
    tr.append(el('td', h.month), el('td', Number(h.holders).toLocaleString('zh-TW'), 'num'), el('td', pct(h.growth), 'num'), el('td', (Number(h.aum_mn) / 100).toLocaleString('zh-TW', {maximumFractionDigits: 1}), 'num')); return tr; })
    : [(() => { const tr = el('tr'); const td = el('td', '尚無受益人數資料', 'empty'); td.colSpan = 4; tr.append(td); return tr; })()]));
  // period returns (market price row and NAV row)
  const perfRows = (DATA.perf || []).filter(r => r.etf === id);
  const PERIODS = [['p1d','一日',0],['p1w','一週',0],['p1m','一個月',0],['p3m','三個月',0],['p6m','六個月',0],['p1y','一年',1],['p3y','三年',3],['p5y','五年',5],['p10y','十年',10],['since','成立以來',-1]];
  const mk = perfRows.find(r => r.basis === '市價'), nv = perfRows.find(r => r.basis === '淨值');
  $('perf-t').textContent = perfRows.length ? '資料日期：市價 ' + (mk ? mk.date.slice(5) : '—') + '，淨值 ' + (nv ? nv.date.slice(5) : '—') : '';
  const pv = v => (v === '' || v == null) ? '—' : f2(Number(v)) + '%';
  const yrs = nv ? yearsSinceInception(id, nv.date) : 0;
  $('perf').replaceChildren(...(perfRows.length ? PERIODS.map(([k, label, y]) => { const tr = el('tr');
    const years = y < 0 ? yrs : y;
    const an = years ? annualize(nv ? nv[k] : '', years) : '';
    tr.append(el('td', label), el('td', mk ? pv(mk[k]) : '—', 'num'), el('td', nv ? pv(nv[k]) : '—', 'num'), el('td', an === '' ? '—' : f2(an) + '%', 'num')); return tr; })
    : [(() => { const tr = el('tr'); const td = el('td', '尚無績效資料', 'empty'); td.colSpan = 4; tr.append(td); return tr; })()]));
  // industry split of the latest date (bars filled after the table is built)
  const sect = (DATA.sect || []).filter(r => r.etf === id);
  const sd = sect.length ? sect.map(r => r.date).sort().pop() : '';
  const srows = sect.filter(r => r.date === sd).sort((a, b) => Number(b.pct) - Number(a.pct));
  $('sect-t').textContent = sd ? '資料日期：' + sd.replace(/-/g, '/') : '';
  barRows('sect-bars', srows.map(r => ({label: r.sector, value: Number(r.pct), text: pv(r.pct)})));
  $('sect').replaceChildren(...(srows.length ? srows.map(r => { const tr = el('tr');
    tr.append(el('td', r.sector), el('td', pv(r.pct), 'num')); return tr; })
    : [(() => { const tr = el('tr'); const td = el('td', '尚無產業資料', 'empty'); td.colSpan = 2; tr.append(td); return tr; })()]));
}

// ---------- render ----------
function renderAlloc() {
  const A = DATA.alloc, pv = v => f2(v) + '%', pend = A.pending;
  const sel = st.allocSel;
  const stateText = {ok: '持股 ', bond: '債券，不穿透', nodata: '尚無持股資料', pending: '待募集，尚未納入'};
  // the mix: pick the ETFs you hold; nothing is selected at first
  $('alloc-rows').replaceChildren(...A.rows.map(r => { const tr = el('tr');
    const cb = el('input'); cb.type = 'checkbox'; cb.checked = sel.has(r.etf); cb.setAttribute('aria-label', r.etf);
    cb.disabled = r.state !== 'ok' && r.state !== 'bond';
    cb.addEventListener('change', () => { cb.checked ? sel.add(r.etf) : sel.delete(r.etf); render(); });
    const c0 = el('td'); c0.append(cb);
    tr.append(c0, el('td', r.group), el('td', r.etf), el('td', pv(r.weight), 'num'),
      el('td', r.state === 'ok' ? stateText.ok + r.date.replace(/-/g, '/') : stateText[r.state] || '')); return tr; }));
  const clr = $('alloc-clear'); clr.disabled = sel.size === 0;
  clr.hidden = false;
  clr.onclick = () => { sel.clear(); render(); };
  // selected ETFs with holdings: look-through of the plan (percent of the whole portfolio)
  const picked = A.rows.filter(r => r.state === 'ok' && sel.has(r.etf));
  const planSel = A.rows.filter(r => (r.state === 'ok' || r.state === 'bond') && sel.has(r.etf)).reduce((a, r) => a + r.weight, 0);
  $('hint').textContent = sel.size ? '已選 ' + sel.size + ' 檔，占範本 ' + pv(planSel) + '。' + (picked.length ? '穿透持股在下方「穿透持股」。' : '債券不穿透。') : '勾選範本中的 ETF，這裡會顯示占範本的比例。';
  const look = {};
  picked.forEach(r => (A.holdings[r.etf] || []).forEach(h => {
    const x = look[h.key] || (look[h.key] = {key: h.key, name: h.name, pct: 0, n: 0});
    x.pct += h.w * r.weight / 100; x.n += 1; }));
  const stocks = Object.values(look).sort((a, b) => b.pct - a.pct);
  const matched = picked.reduce((a, r) => a + r.weight * r.stock_sum / 100, 0);
  $('fk-alloc').textContent = '已選 ' + picked.length + ' 檔';
  const lookSec = $('sec-look'), lookDet = lookSec.querySelector('details');
  if (sel.size && !st.lookAuto) { lookDet.open = true; st.lookAuto = true; } if (!sel.size) st.lookAuto = false;
  $('ab-txt').textContent = '已選 ' + sel.size + ' 檔・占範本 ' + pv(planSel) + (stocks.find(x => x.key === '2330') ? '・台積電 ' + pv(stocks.find(x => x.key === '2330').pct) : '');
  $('alloc-bar').hidden = st.mode !== 'alloc' || sel.size === 0;
  $('fk-bond').textContent = pv(A.rows.filter(r => r.state === 'bond').reduce((a, r) => a + r.weight, 0));
  const tsm = stocks.find(x => x.key === '2330');
  $('fk-look').textContent = tsm ? '台積電 ' + pv(tsm.pct) : (sel.size ? '' : '未勾選');
  const all = A.rows.filter(r => r.state === 'ok').reduce((a, r) => a + r.weight, 0);
  $('alloc-sum').textContent = '合計 100%（含待募集 ' + pv(pend) + '）。';
  const okW = A.rows.filter(r => r.state === 'ok').reduce((a, r) => a + r.weight, 0);
  const matchedAll = A.rows.filter(r => r.state === 'ok').reduce((a, r) => a + r.weight * r.stock_sum / 100, 0);
  $('alloc-note').textContent = '有持股資料的 ETF 占全部配置 ' + pv(okW) + '；依各基金持股權重加總，實際穿透約 ' + pv(matchedAll) + '（部分基金的持股權重合計不到 100%）。';
  $('alloc-cov').textContent = sel.size
    ? '已選 ETF 占範本 ' + pv(planSel) + '；依各基金持股權重加總，穿透占組合 ' + pv(matched) + '。'
    : '勾選上方的 ETF，這裡會顯示所選 ETF 的穿透持股。';
  const dash = v => (v === '' || v == null || isNaN(Number(v))) ? '—' : f2(Number(v));
  $('bond-rows').replaceChildren(...A.bonds.map(b => { const tr = el('tr'); const i = b.info || {}, d = b.last_div || {};
    tr.append(el('td', b.etf + ' ' + b.name + '（' + b.dist + '）'), el('td', dash(i.yield), 'num'), el('td', dash(i.premium), 'num'), el('td', dash(i.total_fee), 'num'),
      el('td', i.aum ? (Number(i.aum) / 100).toLocaleString('zh-TW', {maximumFractionDigits: 1}) : '—', 'num'),
      el('td', d.ex_date ? d.ex_date.replace(/-/g, '/') + ' ' + Number(d.amount).toFixed(3) + ' 元' : '—')); return tr; }));
  const trs = stocks.map(s => { const tr = el('tr'); tr.append(el('td', s.name + (s.key !== s.name ? '（' + s.key + '）' : '')), el('td', pv(s.pct), 'num'), el('td', String(s.n), 'num')); return tr; });
  if (!picked.length) { const tr = el('tr'), td = el('td', sel.size ? '所選的是債券 ETF，不穿透個股。' : '勾選上方的 ETF 後，這裡會列出穿透持股。', 'empty'); td.colSpan = 3; tr.append(td); $('look').replaceChildren(tr); }
  else $('look').replaceChildren(...capRows(trs, 'look', $('look'), renderAlloc));
}
// ---------- 我的持股（只存在這台裝置的瀏覽器，不送出、不進網址）----------
const HK = 'etfMyHoldingsV1';
const holdLoad = () => { let d = null; try { d = JSON.parse(localStorage.getItem(HK) || 'null'); } catch (e) {} const ok = d && Array.isArray(d.records); return {records: ok ? d.records : [], prices: (ok && d.prices) || {}, fx: (ok && d.fx && d.fx.rate > 0) ? d.fx : null}; };
let HOLD = holdLoad();
const holdSave = () => { try { localStorage.setItem(HK, JSON.stringify(HOLD)); return true; } catch (e) { return false; } };
const money = n => Math.round(n).toLocaleString('zh-TW');
const shareText = n => n >= 1000 ? Math.floor(n / 1000).toLocaleString('zh-TW') + ' 張' + (n % 1000 ? ' ' + (n % 1000) + ' 股' : '') : n + ' 股';
const dateText = d => String(d).replace(/-/g, '/');
const nameOf = code => GOLD[code] || (META[code] ? META[code].name : (holders.get(code) ? holders.get(code).name : ''));
const latestInfo = {}; (DATA.info || []).forEach(r => { if (!latestInfo[r.etf] || r.date > latestInfo[r.etf].date) latestInfo[r.etf] = r; });
const stockClose = {}; (DATA.stocks || []).forEach(r => { stockClose[r.code] = r; });
const quoteOf = code => {
  if (isGold(code)) { const g = (DATA.gold || []).find(r => r.code === code); return g && Number(g.last_price) > 0 ? {price: Number(g.last_price), date: g.date, src: '成交價'} : null; }
  const i = latestInfo[code];
  if (i && Number(i.price) > 0) return {price: Number(i.price), date: i.date, src: '市價'};
  const s = stockClose[code];
  if (s && Number(s.close) > 0) return {price: Number(s.close), date: s.date, src: '收盤'};
  return null; };
// fee defaults to 成交金額 × 0.1425% (rounded down to whole NT$); a typed fee overrides it per entry.
// Securities transaction tax on sells: stocks 0.3%, stock ETFs 0.1%, bond ETFs exempt (through 2036-12-31).
const isTW = code => /^\d/.test(code);
// AU9901 臺銀金 (櫃買黃金現貨): quoted in NT$ per 台錢, traded in 台錢 (1 台錢 = 3.75 g); not a stock, not USD
const GOLD = {AU9901: '臺銀金（櫃買黃金現貨）'};
const isGold = code => !!GOLD[code];
const qtyText = (code, n) => isGold(code) ? n + ' 台錢' : shareText(n);
const autoFee = (shares, price) => Math.floor(shares * price * 0.001425);
const taxRate = code => code.endsWith('B') ? 0 : code.startsWith('00') ? 0.001 : 0.003;
const taxOf = r => r.side === 'sell' && isTW(r.code) ? Math.floor(r.shares * r.price * taxRate(r.code)) : 0;
const feeOf = r => r.feeAuto ? autoFee(r.shares, r.price) : r.fee;
// estimated cost of selling a Taiwan stock or ETF today: fee + transaction tax (bond ETFs exempt)
const exitCost = (code, shares, px) => isTW(code) ? Math.floor(shares * px * 0.001425) + Math.floor(shares * px * taxRate(code)) : 0;
function updEst() {
  const code = $('h-code').value.trim().toUpperCase(), shares = Number($('h-shares').value), price = Number($('h-price').value), side = $('h-side').value;
  if (!code || !(shares > 0) || !(price > 0)) { $('h-est').textContent = '填入代號、股數與價格後，這裡會估出手續費。'; return; }
  if (isGold(code)) { $('h-est').textContent = '臺銀金：數量請填台錢數（1 台錢 = 3.75 公克；1 台兩 = 10 台錢），價格請填每台錢的新台幣價。手續費估成交金額 × 0.1425%，證交稅未估（頁面未說明）。'; return; }
  if (!isTW(code)) { $('h-est').textContent = '美元資產（非台股）：價格請填美元，手續費與證交稅不自動估，預設 0，可自行填入。'; return; }
  let t = '手續費估 ' + money(autoFee(shares, price)) + ' 元（成交金額 × 0.1425%）';
  if (side === 'sell') t += '，證交稅估 ' + money(Math.floor(shares * price * taxRate(code))) + ' 元' + (code.endsWith('B') ? '（債券 ETF 免徵）' : '');
  $('h-est').textContent = t + '。實際數字不同可在下方手動改。'; }
// average-cost bookkeeping: buys add shares and cost (fee included); sells take out the average cost
const holdCalc = recs => {
  const map = new Map(), bad = new Set();
  recs.slice().sort((a, b) => a.date < b.date ? -1 : a.date > b.date ? 1 : a.ts - b.ts).forEach(r => {
    const h = map.get(r.code) || {code: r.code, shares: 0, cost: 0, realized: 0}; map.set(r.code, h);
    if (r.side === 'buy') { h.shares += r.shares; h.cost += r.shares * r.price + feeOf(r); }
    else { const avg = h.shares ? h.cost / h.shares : 0; h.realized += r.shares * r.price - feeOf(r) - taxOf(r) - avg * r.shares; h.cost -= avg * r.shares; h.shares -= r.shares; if (h.shares < 0) bad.add(r.code); if (h.shares === 0) h.cost = 0; }
  });
  return {map, bad}; };
const holdCheck = recs => { const {bad} = holdCalc(recs); if (bad.size) { holdMsg('賣出股數超過持有股數：' + [...bad].join('、') + '。未儲存。'); return false; } return true; };
const today = () => { const d = new Date(); return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); };
const holdMsg = t => { $('h-msg').textContent = t || ''; };
let holdEditId = null;
function holdReset() { holdEditId = null; $('h-side').value = 'buy'; $('h-code').value = ''; $('h-date').value = today(); $('h-shares').value = ''; $('h-price').value = ''; $('h-fee').value = ''; $('h-add').textContent = '新增紀錄'; $('h-cancel').hidden = true; updEst(); }
function holdEdit(r) { holdEditId = r.id; $('h-side').value = r.side; $('h-code').value = r.code; $('h-date').value = r.date; $('h-shares').value = r.shares; $('h-price').value = r.price; $('h-fee').value = r.feeAuto ? '' : r.fee; $('h-add').textContent = '儲存修改'; $('h-cancel').hidden = false; holdMsg('修改中，改完按「儲存修改」。'); updEst(); $('h-code').focus(); }
function holdDelete(r) {
  if (!confirm('刪除這筆紀錄？')) return;
  const next = HOLD.records.filter(x => x.id !== r.id);
  if (!holdCheck(next)) return;
  HOLD.records = next; holdSave(); if (holdEditId === r.id) holdReset(); holdMsg('已刪除。'); renderHold(); }
// ---- charts (drawn from local records only) ----
const PAL = ['#c9644a', '#3b6ea5', '#b58b1b', '#7a5ea8', '#2a9d8f', '#e07a5f', '#6b6862', '#8d5524', '#4a4e69', '#9a8c98'];
const sectorsOf = h => {
  if (isGold(h.code)) return [['黃金現貨（無產業）', h.val]];
  if (IDS.includes(h.code)) { const rows = (DATA.sect || []).filter(r => r.etf === h.code); if (!rows.length) return [['其他 ETF（無產業資料）', h.val]];
    const d = rows.map(r => r.date).sort().pop(); return rows.filter(r => r.date === d).map(r => [r.sector, h.val * Number(r.pct) / 100]); }
  if (h.code.endsWith('B')) return [['債券 ETF（不分產業）', h.val]];
  if (h.code.startsWith('00') || h.code === 'VOO') return [['其他 ETF（無產業資料）', h.val]];
  return [[(DATA.ind || {})[h.code] || '未分類', h.val]]; };
function pieChart(items, total) {
  const cx = 75, cy = 75, R = 70, NS = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(NS, 'svg'); svg.setAttribute('viewBox', '0 0 150 150'); svg.setAttribute('role', 'img'); svg.setAttribute('aria-label', '各持股占比圓餅圖');
  let a = -Math.PI / 2;
  items.forEach((it, i) => { const f = it.value / total; const path = document.createElementNS(NS, 'path'); path.setAttribute('fill', PAL[i % PAL.length]);
    if (f >= 0.9999) { const c = document.createElementNS(NS, 'circle'); c.setAttribute('cx', cx); c.setAttribute('cy', cy); c.setAttribute('r', R); c.setAttribute('fill', PAL[i % PAL.length]); svg.append(c); return; }
    const b = a + f * 2 * Math.PI, large = f > 0.5 ? 1 : 0;
    const p = t => (cx + R * Math.cos(t)).toFixed(2) + ' ' + (cy + R * Math.sin(t)).toFixed(2);
    path.setAttribute('d', 'M' + cx + ' ' + cy + ' L' + p(a) + ' A' + R + ' ' + R + ' 0 ' + large + ' 1 ' + p(b) + ' Z'); svg.append(path); a = b; });
  return svg; }
function renderCharts(list) {
  const body = $('ch-body'); const priced = list.filter(h => h.val != null).sort((a, b) => b.val - a.val);
  const unpriced = list.filter(h => h.val == null);
  if (!list.length) { body.replaceChildren(el('p', '新增買進紀錄後，這裡會出現占比、損益與產業圖。', 'empty')); $('fk-chart').textContent = ''; return; }
  $('fk-chart').textContent = priced.length ? priced.length + ' 檔' : '';
  if (!priced.length) { body.replaceChildren(el('p', '持股都沒有現價，無法畫圖。請在「我的持股」表格輸入現價。', 'empty')); return; }
  const total = priced.reduce((s, h) => s + h.val, 0);
  const nodes = [];
  // pie: top 8 holdings, the rest grouped
  const TOP = 8, head = priced.slice(0, TOP), rest = priced.slice(TOP);
  const pie = head.map(h => ({label: h.code + ' ' + nameOf(h.code), value: h.val}));
  if (rest.length) pie.push({label: '其他 ' + rest.length + ' 檔', value: rest.reduce((s, h) => s + h.val, 0)});
  nodes.push(el('p', '各持股占比（依現值）', 'chsub'));
  const wrap = el('div', null, 'pie-wrap'); wrap.append(pieChart(pie, total));
  const lg = el('div', null, 'legend');
  pie.forEach((it, i) => { const row = el('div'); const sw = el('span', null, 'sw'); sw.style.background = PAL[i % PAL.length];
    row.append(sw, el('span', it.label, 'nm'), el('span', (it.value / total * 100).toFixed(1) + '%', 'num')); lg.append(row); });
  wrap.append(lg); nodes.push(wrap);
  // gain / loss per holding; red = gain, green = loss (site convention)
  nodes.push(el('p', '各持股損益（含手續費與證交稅）', 'chsub'));
  const maxP = Math.min(100, Math.max(10, ...priced.map(h => Math.abs((h.net - h.cost) / h.cost * 100))));
  priced.forEach(h => { const d = h.net - h.cost, pc = d / h.cost * 100, w = Math.min(50, Math.abs(pc) / maxP * 50); // bars cap at ±100%; the label shows the real figure
    const row = el('div', null, 'pl'); const trk = el('div', null, 'pltrk'); const bar = el('div', null, 'plbar');
    bar.style.width = w.toFixed(1) + '%'; bar.style.left = d >= 0 ? '50%' : (50 - w).toFixed(1) + '%'; bar.style.background = d >= 0 ? 'var(--bad)' : 'var(--ok)';
    trk.append(bar); row.append(el('span', h.code + ' ' + nameOf(h.code), 'lab'), trk, el('span', (d >= 0 ? '+' : '−') + f2(Math.abs(pc)) + '%（' + (d >= 0 ? '+' : '−') + money(Math.abs(d)) + '）', 'num'));
    nodes.push(row); });
  // industry split, looking ETFs through to their holdings
  const ind = new Map(); priced.forEach(h => sectorsOf(h).forEach(([k, v]) => ind.set(k, (ind.get(k) || 0) + v)));
  const inds = [...ind.entries()].sort((a, b) => b[1] - a[1]);
  nodes.push(el('p', '產業分布（ETF 依持股穿透）', 'chsub'));
  const ibox = el('div', null, 'hbars'); ibox.id = 'ch-ind'; nodes.push(ibox);
  if (unpriced.length) nodes.push(el('p', '未列入圖表（沒有現價或匯率）：' + unpriced.map(h => h.code + ' ' + nameOf(h.code)).join('、'), 'chnote'));
  body.replaceChildren(...nodes);
  const IT = 8, shown = inds.slice(0, IT), restI = inds.slice(IT).reduce((s, [, v]) => s + v, 0);
  if (restI > 0) shown.push(['其他 ' + (inds.length - IT) + ' 類', restI]);
  barRows('ch-ind', shown.map(([k, v]) => ({label: k, value: v, text: f2(v / total * 100) + '%'})));
}
const DIV_NO = new Set(['00865B']); // bond ETF with no distributions, per the user's own holding
// per-event dividends from the holding on each ex-date (buys on the ex-date excluded, sells on it still count)
const holdDivs = recs => {
  const t = today(), rows = [], note = [], early = [];
  [...new Set(recs.map(r => r.code))].forEach(code => {
    if (isGold(code)) { note.push(code + ' 不配息'); return; }
    if (DIV_NO.has(code)) { note.push(code + ' 不配息'); return; }
    const divs = (DATA.div || []).filter(d => d.etf === code).sort((a, b) => a.ex_date < b.ex_date ? -1 : 1);
    if (!divs.length) { note.push(code + ' 無配息資料'); return; }
    if (recs.some(r => r.code === code && r.date < divs[0].ex_date)) early.push(code);
    divs.forEach(d => {
      let sh = 0; recs.forEach(r => { if (r.code === code && r.date < d.ex_date) sh += r.side === 'buy' ? r.shares : -r.shares; });
      if (sh <= 0) return;
      const per = Number(d.amount), status = d.ex_date > t ? 'future' : d.pay_date <= t ? 'paid' : 'pending';
      rows.push({code, ex: d.ex_date, pay: d.pay_date, sh, per, amt: sh * per, status}); });
  });
  rows.sort((a, b) => a.ex < b.ex ? -1 : a.ex > b.ex ? 1 : 0);
  const sum = k => rows.filter(r => r.status === k).reduce((n, r) => n + r.amt, 0);
  return {rows, note, early, paid: sum('paid'), pend: sum('pending'), fut: sum('future')};
};
const DIV_LABEL = {paid: '已領', pending: '待領（已除息）', future: '未除息（已公告）'};
function renderHoldDivs(recs) {
  const dv = holdDivs(recs);
  $('hdiv-rows').replaceChildren(...(dv.rows.length ? dv.rows.map(r => { const tr = el('tr');
    tr.append(el('td', r.code + ' ' + nameOf(r.code)), el('td', dateText(r.ex)), el('td', dateText(r.pay)), el('td', shareText(r.sh), 'num'), el('td', r.per.toFixed(4), 'num'), el('td', money(r.amt), 'num'), el('td', DIV_LABEL[r.status])); ['', '除息', '領息', '股數', '每股', '金額', ''].forEach((l, i) => { if (l) tr.children[i].dataset.l = l; }); return tr; })
    : [(() => { const tr = el('tr'), td = el('td', '還沒有配息紀錄。', 'empty'); td.colSpan = 7; tr.append(td); return tr; })()]));
  $('fk-hdiv').textContent = dv.paid || dv.pend ? '已領 ' + money(dv.paid) + ' 元' : '';
  const msg = [...dv.note, ...dv.early.map(c => c + ' 買進早於本站配息資料，可能少算')];
  $('hdiv-note').textContent = msg.length ? msg.join('；') + '。' : '';
  return dv;
}
// upcoming and recent distributions across all ETFs, only announced dates
function renderDivSec() {
  const t = today();
  const rows = (DATA.div || []).filter(r => r.pay_date >= t || r.ex_date >= t).sort((a, b) => a.ex_date < b.ex_date ? -1 : a.ex_date > b.ex_date ? 1 : 0);
  const next = rows.find(r => r.ex_date >= t);
  $('fk-div').textContent = next ? '下次除息 ' + dateText(next.ex_date) + ' ' + next.etf : '近期無已公告的除息';
  $('div-rows').replaceChildren(...(rows.length ? rows.map(r => { const tr = el('tr');
    tr.append(el('td', r.etf + ' ' + nameOf(r.etf)), el('td', dateText(r.ex_date)), el('td', dateText(r.pay_date)), el('td', Number(r.amount).toFixed(4), 'num'),
      el('td', r.ex_date > t ? '未除息' : r.ex_date === t ? '今日除息' : '已除息，待領息')); ['', '除息', '領息', '每股', ''].forEach((l, i) => { if (l) tr.children[i].dataset.l = l; }); return tr; })
    : [(() => { const tr = el('tr'), td = el('td', '近期沒有已公告的配息。', 'empty'); td.colSpan = 5; tr.append(td); return tr; })()]));
}

function renderHold() {
  const {map} = holdCalc(HOLD.records);
  const list = [...map.values()].filter(h => h.shares > 0);
  const fxRate = HOLD.fx ? HOLD.fx.rate : null;
  let value = 0, unreal = 0, costP = 0, cost = 0, realized = 0, nPrice = 0, nFx = 0;
  map.forEach(h => { const fx = !isTW(h.code) && !isGold(h.code); realized += fx ? (fxRate ? h.realized * fxRate : 0) : h.realized; });
  list.forEach(h => {
    h.q = quoteOf(h.code); h.px = h.q ? h.q.price : (HOLD.prices[h.code] ? Number(HOLD.prices[h.code].price) : null);
    h.avg = h.cost / h.shares; h.fx = !isTW(h.code) && !isGold(h.code); h.mult = h.fx ? (fxRate || 0) : 1; h.val = null;
    if (h.px == null) { nPrice++; if (!h.fx) cost += h.cost; return; }
    if (h.fx && !fxRate) { nFx++; return; }
    h.cost *= h.mult; h.val = h.shares * h.px * h.mult; h.net = h.val - exitCost(h.code, h.shares, h.px); value += h.val; unreal += h.net - h.cost; costP += h.cost; cost += h.cost; });
  const sg = n => (n > 0 ? '+' : n < 0 ? '−' : '');
  const pctOf = (n, base) => base ? sg(n) + f2(Math.abs(n / base * 100)) + '%' : '';
  const subV = [nPrice ? '有 ' + nPrice + ' 檔沒有現價' : '', nFx ? '有 ' + nFx + ' 檔（美元）需要匯率' : ''].filter(Boolean);
  const dv = renderHoldDivs(HOLD.records);
  $('h-kpis').replaceChildren(
    kpi('持有成本', list.length ? money(cost) + ' 元' : '—', '含手續費'),
    kpi('現值', value ? money(value) + ' 元' : '—', subV.length ? subV.join('，') + '，未計入' : '依市價、收盤或你輸入的現價'),
    kpi('未實現損益', value ? sg(unreal) + money(Math.abs(unreal)) + ' 元' : '—', pctOf(unreal, costP)),
    kpi('已實現損益', (map.size ? sg(realized) + money(Math.abs(realized)) : '0') + ' 元', '賣出部分'),
    kpi('含息損益（未實現＋配息）', value ? sg(unreal + dv.paid + dv.pend) + money(Math.abs(unreal + dv.paid + dv.pend)) + ' 元' : '—', '配息已領 ' + money(dv.paid) + '、待領 ' + money(dv.pend) + '（未除息不計）'));
  $('fk-hold').textContent = !list.length ? '尚無持股紀錄' : value ? '現值 ' + money(value) + ' 元' : '尚無現價或匯率，請輸入';
  $('fx-note').textContent = fxRate ? '匯率 ' + fxRate + '（' + (HOLD.fx.date || '日期未填') + '）：美元資產以此換算。美元資產的損益只反映價格變動，不含買入後的匯率變動。' : '未設定匯率，美元資產（例如 VOO）暫不計入總額。';
  const unpNames = list.filter(h => h.val == null).map(h => h.code + ' ' + nameOf(h.code));
  $('h-unp').textContent = unpNames.length ? '未計入總額：' + unpNames.join('、') + '。沒有現價的請在表格輸入現價；美元資產需要上方的匯率。資料只存在這台裝置。' : '';
  list.sort((a, b) => (b.val || 0) - (a.val || 0));
  $('h-rows').replaceChildren(...(list.length ? list.map(h => {
    const tr = el('tr'); tr.append(el('td', h.code + ' ' + nameOf(h.code)), el('td', qtyText(h.code, h.shares), 'num'), el('td', f2(h.avg), 'num'));
    const pTd = el('td', null, 'num');
    if (h.q) pTd.append(f2(h.q.price), el('div', h.q.src + ' ' + dateText(h.q.date), 'note'));
    else { const inp = el('input'); inp.type = 'number'; inp.step = 'any'; inp.min = '0'; inp.className = 'pxin'; inp.setAttribute('aria-label', h.code + (h.fx ? ' 現價（美元）' : ' 現價')); inp.value = h.px == null ? '' : String(h.px);
      inp.addEventListener('change', () => { const v = Number(inp.value); if (v > 0) HOLD.prices[h.code] = {price: v}; else delete HOLD.prices[h.code]; holdSave(); renderHold(); });
      pTd.append(inp); }
    tr.append(pTd);
    if (h.val != null) { const d = h.net - h.cost; tr.append(el('td', money(h.val), 'num'), el('td', sg(d) + money(Math.abs(d)) + '（' + pctOf(d, h.cost) + '）', 'num'), el('td', f2(h.val / value * 100) + '%', 'num')); }
    else tr.append(el('td', h.fx && !fxRate && h.px != null ? '需要匯率' : '—', 'num'), el('td', '—', 'num'), el('td', '—', 'num'));
    ['股數', '平均成本', '現價', '現值', '損益', '占比'].forEach((l, i) => tr.children[i + 1].dataset.l = l); // labels for the phone layout
    return tr; }) : [(() => { const tr = el('tr'), td = el('td', '還沒有持股紀錄。在下方新增買進紀錄。', 'empty'); td.colSpan = 7; tr.append(td); return tr; })()]));
  renderCharts(list);
  const recs = HOLD.records.slice().sort((a, b) => a.date < b.date ? 1 : a.date > b.date ? -1 : b.ts - a.ts);
  $('fk-recs').textContent = recs.length ? recs.length + ' 筆' : '';
  $('h-recs').replaceChildren(...(recs.length ? recs.map(r => {
    const tr = el('tr'), acts = el('td'); const ed = el('button', '編輯', 'more'), dl = el('button', '刪除', 'more');
    ed.type = 'button'; dl.type = 'button'; ed.addEventListener('click', () => holdEdit(r)); dl.addEventListener('click', () => holdDelete(r));
    acts.append(ed, dl);
    tr.append(el('td', dateText(r.date)), el('td', r.code + ' ' + nameOf(r.code)), el('td', r.side === 'buy' ? '買進' : '賣出'), el('td', qtyText(r.code, r.shares), 'num'), el('td', f2(r.price), 'num'), el('td', money(feeOf(r)) + (r.feeAuto ? ' 估' : ''), 'num'), el('td', r.side === 'sell' ? money(taxOf(r)) : '', 'num'), acts);
    return tr; }) : [(() => { const tr = el('tr'), td = el('td', '還沒有紀錄。', 'empty'); td.colSpan = 8; tr.append(td); return tr; })()]));
}

(() => {
  const dl = $('h-codes'); Object.entries(GOLD).forEach(([c, n]) => { const o = document.createElement('option'); o.value = c; o.label = n; dl.append(o); }); IDS.forEach(id => { const o = document.createElement('option'); o.value = id; o.label = META[id].name; dl.append(o); });
  holders.forEach((v, code) => { if (!IDS.includes(code)) { const o = document.createElement('option'); o.value = code; o.label = v.name; dl.append(o); } });
  ['h-side', 'h-code', 'h-date', 'h-shares', 'h-price', 'h-fee'].forEach(x => $(x).addEventListener('input', updEst));
  $('fx-rate').value = HOLD.fx ? HOLD.fx.rate : ''; $('fx-date').value = HOLD.fx ? HOLD.fx.date : today();
  const setFx = () => { const r = Number($('fx-rate').value); HOLD.fx = r > 0 ? {rate: r, date: $('fx-date').value || today()} : null; holdSave(); renderHold(); };
  $('fx-rate').addEventListener('change', setFx); $('fx-date').addEventListener('change', setFx);
  holdReset();
  $('h-add').addEventListener('click', () => {
    const code = $('h-code').value.trim().toUpperCase(), date = $('h-date').value, side = $('h-side').value;
    const shares = Number($('h-shares').value), price = Number($('h-price').value), typed = $('h-fee').value.trim() !== '', fee = typed ? Number($('h-fee').value) : 0;
    if (!code) return holdMsg('請輸入代號。');
    if (!date) return holdMsg('請選擇日期。');
    if (!Number.isInteger(shares) || shares <= 0) return holdMsg('股數請輸入正整數（1 張 = 1,000 股）。');
    if (!(price > 0)) return holdMsg('請輸入每股價格。');
    if (!(fee >= 0)) return holdMsg('手續費請輸入 0 或正數。');
    const old = holdEditId ? HOLD.records.find(r => r.id === holdEditId) : null;
    const rec = {id: holdEditId || Date.now().toString(36) + Math.random().toString(36).slice(2, 8), code, side, date, shares, price, fee, feeAuto: !typed && (isTW(code) || isGold(code)), ts: old ? old.ts : Date.now()};
    const next = holdEditId ? HOLD.records.map(r => r.id === holdEditId ? rec : r) : HOLD.records.concat([rec]);
    if (!holdCheck(next)) return;
    HOLD.records = next;
    if (!holdSave()) return holdMsg('這個瀏覽器無法儲存（可能是無痕模式），紀錄未存。');
    const was = holdEditId ? '已修改。' : '已新增。';
    holdReset(); holdMsg(was); renderHold(); });
  $('h-cancel').addEventListener('click', () => { holdReset(); holdMsg(''); });
  $('h-export').addEventListener('click', () => {
    const blob = new Blob([JSON.stringify({app: 'etf-my-holdings', version: 1, records: HOLD.records, prices: HOLD.prices, fx: HOLD.fx}, null, 2)], {type: 'application/json'});
    const url = URL.createObjectURL(blob), a = document.createElement('a');
    a.href = url; a.download = 'my-holdings-' + today() + '.json'; document.body.append(a); a.click(); a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000); holdMsg('已產生備份檔，請妥善保管。'); });
  $('h-import').addEventListener('change', e => {
    const f = e.target.files[0]; e.target.value = ''; if (!f) return;
    const rd = new FileReader();
    rd.onload = () => {
      let d = null; try { d = JSON.parse(rd.result); } catch (err) { return holdMsg('這不是備份檔（格式錯誤），未匯入。'); }
      const list = d && Array.isArray(d.records) ? d.records : null;
      if (!list || !list.every(r => r && typeof r.id === 'string' && typeof r.code === 'string' && (r.side === 'buy' || r.side === 'sell') && typeof r.date === 'string' && Number.isInteger(r.shares) && r.shares > 0 && Number(r.price) > 0 && Number(r.fee) >= 0 && Number.isFinite(Number(r.ts))))
        return holdMsg('備份檔內容不符，未匯入。');
      const byId = new Map(HOLD.records.map(r => [r.id, r])); list.forEach(r => byId.set(r.id, r));
      const next = [...byId.values()];
      if (!holdCheck(next)) return;
      HOLD.records = next;
      if (d.prices && typeof d.prices === 'object') Object.assign(HOLD.prices, d.prices);
      if (d.fx && d.fx.rate > 0) HOLD.fx = {rate: Number(d.fx.rate), date: String(d.fx.date || '')};
      holdSave(); holdMsg('已匯入 ' + list.length + ' 筆紀錄。'); renderHold(); };
    rd.readAsText(f); });
})();

function render() {
  drawAnnOverview();
  renderDivSec();
  $('div-sec').hidden = st.mode === 'alloc';
  document.body.classList.toggle('is-us', st.etf === 'VOO' && st.mode === 'single');
  document.body.classList.toggle('cmp', st.mode === 'cmp');
  document.body.classList.toggle('alloc', st.mode === 'alloc');
  $('alloc-clear').hidden = st.mode !== 'alloc';
  $('ann-sec').hidden = st.mode === 'alloc';
  $('alloc-bar').hidden = st.mode !== 'alloc' || st.allocSel.size === 0;
  const TPL = new Map(DATA.alloc.rows.map(r => [r.etf, r.state]));
  document.querySelectorAll('.chip').forEach(b => { const stt = TPL.get(b.dataset.id); b.hidden = st.mode === 'alloc' ? !TPL.has(b.dataset.id) : EXTRA.has(b.dataset.id); b.classList.toggle('off', st.mode === 'alloc' && stt === 'pending'); });
  $('m-single').setAttribute('aria-pressed', st.mode === 'single'); $('m-cmp').setAttribute('aria-pressed', st.mode === 'cmp'); $('m-alloc').setAttribute('aria-pressed', st.mode === 'alloc'); $('m-hold').setAttribute('aria-pressed', st.mode === 'hold');
  $('v-single').hidden = st.mode !== 'single'; $('v-cmp').hidden = st.mode !== 'cmp'; $('v-alloc').hidden = st.mode !== 'alloc'; $('v-hold').hidden = st.mode !== 'hold'; $('chips').hidden = st.mode === 'hold';
  document.querySelectorAll('.chip').forEach(b => b.setAttribute('aria-pressed', st.mode === 'single' ? b.dataset.id === st.etf : st.mode === 'alloc' ? st.allocSel.has(b.dataset.id) : st.sel.has(b.dataset.id)));
  $('hint').textContent = st.mode === 'hold' ? '' : st.mode === 'alloc' ? '配置範本（網友分享，僅供參考）：勾選要計算穿透持股的 ETF，預設不勾選。' : st.mode === 'single' ? '目前查看：' + st.etf + ' ' + META[st.etf].name + '。點其他卡片切換。' : '已勾選 ' + st.sel.size + ' 檔（至少 2 檔），點卡片可加入或移除。';
  if (st.mode === 'single') renderSingle(); else if (st.mode === 'cmp') renderCmp(); else if (st.mode === 'hold') renderHold(); else renderAlloc();
  save();
}
render();
})();
</script>
</body>
</html>
