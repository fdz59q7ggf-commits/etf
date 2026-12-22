"""Quick tests for the parsers and the page builder. Run: python3 tools/test_tools.py"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
import update_holdings as u  # noqa: E402

FAILS = []


def check(name, cond):
    print(('PASS ' if cond else 'FAIL ') + name)
    if not cond:
        FAILS.append(name)


basic = ('<table><tr><td>成立日期 2020/07/10（已成立6年）</td><td>上市日期 2020/07/20</td></tr>'
         '<tr><td>成分股數 32</td><td>ETF規模 584,588.58(百萬台幣)</td></tr>'
         '<tr><td>折溢價(%) 0.32(月均:0.28)</td><td>殖利率(%) 11.81（12/21）</td></tr>'
         '<tr><td>經理費(%) 0.25</td><td>總管理費用(%) 0.53 (含 0.28 非管理費用)</td></tr></table>')
b = u.parse_basic(basic)
check('basic: aum', b['aum'] == '584588.58')
check('basic: fees', b['mgmt_fee'] == '0.25' and b['total_fee'] == '0.53')
check('basic: yield', b['yield'] == '11.81')

nav = ('<table><tr><th>日期</th><th>淨值</th><th>市價</th><th>折溢價(%)</th></tr>'
       '<tr><td>2026/12/21</td><td>28.1800</td><td>28.2700</td><td>0.32</td></tr></table>')
n = u.parse_nav(nav)
check('nav: premium row', n['date'] == '2026-12-21' and n['premium'] == '0.32')

html = ('<table><tr><td>個股名稱</td><td>投資比例(%)</td><td>持有股數 / 口數</td></tr>'
        + ''.join(f'<tr><td>股{i}(%d.TW)</td><td>5.00</td><td>1,000</td></tr>' % (2300 + i) for i in range(12))
        + '<tr><td>台股期貨 2027/01(FITXN01.TF)</td><td>2.34</td><td>1,714</td></tr></table>資料日期：2026/12/21')
d, rows = u.parse('t', html)
check('holdings: date', d == '2026-12-21')
check('holdings: futures typed', any(r['type'] == '期貨' for r in rows))
check('holdings: stock count', sum(r['type'] == '股票' for r in rows) == 12)

sect = ('<div>持股分佈(依區域) 資料日期：2026/11/30 顏色區域投資金額(台幣)以萬元為單位比例(%) 台灣257,814,677.2099.81 現金490,780.400.19 '
        '持股分佈(依產業) 資料日期：2026/11/30 顏色產業投資金額(台幣)以萬元為單位比例(%) 半導體業183,061,077.8070.87 '
        '金融保險22,730,880.308.80 現金490,780.400.19 持股明細 資料日期：2026/12/21</div>')
sc = u.parse_sectors(sect)
check('sectors: count and first', len(sc) == 3 and sc[0]['sector'] == '半導體業' and sc[0]['pct'] == '70.87')
check('sectors: date', sc[0]['date'] == '2026-11-30')

perf = ('<div>項目(單位: %) 一日 一週 一個月 三個月 六個月 一年 三年 五年 十年 成立日 '
        '市價(12/21) 3.50 7.01 10.30 -16.34 -12.66 52.06 201.06 203.10 609.44 2,004.42 '
        '淨值(12/21) 3.06 6.88 9.78 -16.70 -12.91 52.41 200.22 202.51 610.60 1,987.84 附註：</div>')
pr = u.parse_perf(perf)
check('perf: two rows of 10', len(pr) == 2 and all(len(r['values']) == 10 for r in pr))
check('perf: since inception nav', pr[1]['basis'] == '淨值' and pr[1]['values'][-1] == '1987.84')

import derive_changes as dc  # noqa: E402
_base = [str(1000 + i) for i in range(12)]
_s2 = _base[1:] + ['9001']
def _rows(d, codes):
    return [{'date': d, 'etf': 'X', 'code': c, 'name': 'N' + c, 'type': '股票'} for c in codes]
_d = dc.derive(_rows('2026-12-14', _base) + _rows('2026-12-15', _base) + _rows('2026-12-16', _s2) + _rows('2026-12-17', _s2))
check('derive: one entry, baseline before streak', len(_d) == 1 and _d[0]['from'] == '2026-12-15' and _d[0]['to'] == '2026-12-17')
check('derive: added and removed', _d and _d[0]['added'] == ['N9001(9001)'] and _d[0]['removed'] == ['N1000(1000)'])
check('derive: partial scrape skipped', dc.derive(_rows('2026-12-14', _base) + _rows('2026-12-15', ['1', '2'])) == [])
check('derive: no change, nothing', dc.derive(_rows('2026-12-14', _base) + _rows('2026-12-15', _base)) == [])
check('derive: full turnover skipped', dc.derive(_rows('2026-12-14', _base) + _rows('2026-12-15', ['x%d' % i for i in range(12)])) == [])

if FAILS:
    print('FAILED:', ', '.join(FAILS))
    sys.exit(1)
print('all tests passed')
