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

if FAILS:
    print('FAILED:', ', '.join(FAILS))
    sys.exit(1)
print('all tests passed')
