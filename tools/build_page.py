"""Build index.html from tools/page.tpl and data/*.csv."""
import csv, datetime, json
import sys
from pathlib import Path
from zoneinfo import ZoneInfo

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from derive_changes import derive  # noqa: E402


def status_text(latest):
    """Last-check line, plus warnings for failures and for data older than 4 days."""
    path = ROOT / 'data/status.json'
    if not path.exists():
        return '尚未檢查'
    st = json.loads(path.read_text(encoding='utf-8'))
    parts = [f"最後檢查：{st['checked_at']}"]
    today = datetime.datetime.now(ZoneInfo('Asia/Taipei')).date()
    age = (today - datetime.date.fromisoformat(latest.replace('/', '-'))).days
    if age > 4:
        parts.append(f'⚠ 資料已 {age} 天沒有更新，請確認')
    if st.get('errors'):
        parts.append('⚠ 本次有 ' + str(len(st['errors'])) + ' 檔抓取失敗，顯示的是上一期資料')
    return '；'.join(parts)


def load_csv(name):
    path = ROOT / 'data' / name
    return list(csv.DictReader(open(path, encoding='utf-8'))) if path.exists() else []


def derive_sectors(snap, imap):
    """Industry split of each Taiwan ETF from its own holdings on its latest date.

    Stock weights are summed by 產業別 (from data/industry_map.csv). Stocks with no industry go to 未分類.
    Futures and cash are not stocks: they are shown as 期貨與現金 (100 minus the stock total), kept separate.
    """
    out = []
    for etf in sorted({r['etf'] for r in snap if r['etf'] != 'VOO'}):
        rows = [r for r in snap if r['etf'] == etf]
        d = max(r['date'] for r in rows)
        cur = [r for r in rows if r['date'] == d]
        tot = {}
        for r in cur:
            if r.get('type') != '股票':
                continue
            ind = imap.get(r['code'], '未分類')
            tot[ind] = tot.get(ind, 0.0) + r['weight']
        stock = sum(tot.values())
        rest = round(100 - stock, 2)
        for ind, w in tot.items():
            out.append({'etf': etf, 'date': d, 'sector': ind, 'pct': f'{w:.2f}'})
        if abs(rest) >= 0.005:
            out.append({'etf': etf, 'date': d, 'sector': '期貨與現金', 'pct': f'{rest:.2f}'})
    return out


def derive_alloc(snap, rows, alias):
    """「我的配置」: the planned mix (percent of the portfolio) and the look-through stock exposure.

    Each ETF's stock weights are multiplied by its planned weight. Only ETFs with holdings data count;
    pending ETFs (not yet listed) and ETFs without data are reported as not covered.
    Percentages only, never amounts.
    """
    latest = {}
    for r in snap:
        latest[r['etf']] = max(latest.get(r['etf'], ''), r['date'])
    out_rows, look, names, srcs = [], {}, {}, {}
    planned = covered = 0.0
    for a in rows:
        w = float(a['weight'])
        if a.get('status') == 'pending':
            out_rows.append({**a, 'weight': w, 'state': 'pending', 'date': ''})
            continue
        planned += w
        if a.get('status') == 'bond':
            out_rows.append({**a, 'weight': w, 'state': 'bond', 'date': ''})
            continue
        held = [r for r in snap if r['etf'] == a['etf'] and r['date'] == latest.get(a['etf'])]
        if not held:
            out_rows.append({**a, 'weight': w, 'state': 'nodata', 'date': ''})
            continue
        covered += w
        out_rows.append({**a, 'weight': w, 'state': 'ok', 'date': latest[a['etf']]})
        for r in held:
            if r.get('type') != '股票':
                continue
            key = alias.get(r['code'], (r['code'], r['name']))[0]
            name = alias.get(r['code'], (r['code'], r['name']))[1]
            look[key] = look.get(key, 0.0) + float(r['weight']) * w / 100
            names[key] = name
            srcs.setdefault(key, set()).add(a['etf'])
    stocks = [{'key': k, 'name': names[k], 'pct': round(v, 3), 'n': len(srcs[k])} for k, v in look.items()]
    stocks.sort(key=lambda x: -x['pct'])
    return {'rows': out_rows, 'stocks': stocks, 'planned': round(planned, 2), 'covered': round(covered, 2)}


def main():
    snap = list(csv.DictReader(open(ROOT / 'data/snapshots.csv', encoding='utf-8')))
    for r in snap:
        r['shares'] = int(float(r['shares']))
        r['weight'] = float(r['weight'])
    etfs = list(csv.DictReader(open(ROOT / 'data/etfs.csv', encoding='utf-8')))
    changes = list(csv.DictReader(open(ROOT / 'data/changes.csv', encoding='utf-8')))
    voo_hold = load_csv('voo_holdings.csv')
    voo_ret = load_csv('voo_return.csv')
    if voo_hold:
        # VOO (USD) is shown like the other ETFs: one holdings snapshot at the SEC report date
        vdate = voo_hold[0]['date']
        for i, h in enumerate(voo_hold):
            snap.append({'date': vdate, 'etf': 'VOO', 'code': h['cusip'] or f"{h['name'][:12]}#{i}", 'name': h['name'],
                         'type': '股票', 'shares': 0, 'weight': float(h['pct'])})
        etfs.append({'etf': 'VOO', 'name': 'Vanguard S&P 500 ETF（美元）', 'issuer': 'Vanguard', 'index': 'S&P 500',
                     'style': '美股・美元', 'date': vdate, 'source': 'SEC N-PORT（季末申報）',
                     'url': 'https://www.sec.gov/cgi-bin/browse-edgar?action=getcompany&CIK=0000036405&type=NPORT'})
        changes.append({'etf': 'VOO', 'review': '指數型基金，無定期換股公告；持股以季末申報為準', 'effective': '—',
                        'note': '', 'added': '', 'removed': '', 'source': 'SEC N-PORT', 'url': ''})
    # an ETF shows up only once it has holdings data, so a failed first scrape never leaves an empty card
    have = {r['etf'] for r in snap}
    etfs = [e for e in etfs if e['etf'] in have]
    latest = max(r['date'] for r in snap).replace('-', '/')
    imap = {r['code']: r['industry'] for r in load_csv('industry_map.csv')}
    sect = derive_sectors(snap, imap)
    bonds = []
    info_all = load_csv('etf_info.csv'); div_all = load_csv('dividends.csv')
    for bd in load_csv('bonds.csv'):
        inf = sorted([r for r in info_all if r['etf'] == bd['etf']], key=lambda r: r['date'])
        dv = sorted([r for r in div_all if r['etf'] == bd['etf']], key=lambda r: r.get('ex_date', ''))
        bonds.append({**bd, 'info': inf[-1] if inf else {}, 'last_div': dv[-1] if dv else {}})
    alias = {r['alias_code']: (r['canonical_code'], r['canonical_name']) for r in load_csv('stock_alias.csv')}
    alloc = derive_alloc(snap, load_csv('allocation.csv'), alias)
    alloc['bonds'] = bonds
    def load(name):
        path = ROOT / 'data' / name
        return list(csv.DictReader(open(path, encoding='utf-8'))) if path.exists() else []
    data = json.dumps({'snap': snap, 'etfs': etfs, 'changes': changes,
                       'info': load('etf_info.csv'), 'div': load('dividends.csv'), 'hold': load('holders.csv'),
                       'sect': sect, 'perf': load('perf.csv'),
                       'derived': derive(snap), 'stocks': load('stocks.csv'),
                       'voo_ret': voo_ret, 'alloc': alloc},
                      ensure_ascii=False)
    # keep scraped text from closing the <script> tag or starting markup
    data = data.replace('<', '\\u003c').replace('>', '\\u003e').replace('&', '\\u0026')
    tpl = (ROOT / 'tools/page.tpl').read_text(encoding='utf-8')
    out = tpl.replace('__DATA__', data).replace('__LATEST__', latest).replace('__STATUS__', status_text(latest))
    (ROOT / 'index.html').write_text(out, encoding='utf-8')
    print('built index.html, latest date', latest)


if __name__ == '__main__':
    main()
