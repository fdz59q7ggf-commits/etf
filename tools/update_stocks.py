"""Stock-level quotes for the holdings table: close, daily change %, P/E and dividend yield.

Sources (public exchange data): TWSE for 上市, TPEx for 上櫃. Non-fatal by design: any failure leaves the
previous data/stocks.csv in place (or no file) and the page shows '—'. Holdings and fund data are unaffected.
"""
import csv, json, re, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SNAP = ROOT / 'data/snapshots.csv'
OUT = ROOT / 'data/stocks.csv'
FIELDS = ['date', 'code', 'close', 'chg_pct', 'pe', 'yield', 'source']
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'


def get_json(url):
    last = None
    for _ in range(3):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': UA}), timeout=60) as r:
                return json.loads(r.read().decode('utf-8', 'replace'))
        except Exception as e:  # retry, then report
            last = e
            time.sleep(2)
    raise last


def num(v):
    try:
        return float(str(v).replace(',', '').strip())
    except (TypeError, ValueError):
        return None


def roc_iso(s):
    s = str(s or '')
    if re.fullmatch(r'\d{7}', s):  # 1151221 -> 2026-12-21
        return f'{int(s[:3]) + 1911}-{s[3:5]}-{s[5:7]}'
    return ''


def pick(row, *needles):
    """First value whose key contains one of the needles (TPEx field names differ from TWSE's)."""
    for k, v in row.items():
        if any(n in k for n in needles):
            return v
    return None


def twse():
    out = {}
    day = get_json('https://openapi.twse.com.tw/v1/exchangeReport/STOCK_DAY_ALL')
    pe = get_json('https://openapi.twse.com.tw/v1/exchangeReport/BWIBBU_ALL')
    date = ''
    for r in day:
        close = num(r.get('ClosingPrice')); chg = num(r.get('Change'))
        date = date or roc_iso(r.get('Date'))
        chg_pct = round(chg / (close - chg) * 100, 2) if close and chg is not None and close != chg else None
        out[r['Code']] = {'close': close, 'chg_pct': chg_pct}
    for r in pe:
        out.setdefault(r['Code'], {}).update({'pe': num(r.get('PEratio')), 'yield': num(r.get('DividendYield'))})
    return out, date


def tpex():
    out = {}
    quotes = get_json('https://www.tpex.org.tw/openapi/v1/tpex_mainboard_quotes')
    for r in quotes:
        code = pick(r, 'Code')
        close = num(pick(r, 'Close'))
        chg = num(pick(r, 'Change'))
        out[code] = {'close': close, 'chg_pct': round(chg / (close - chg) * 100, 2) if close and chg is not None and close != chg else None}
    try:
        pe = get_json('https://www.tpex.org.tw/openapi/v1/tpex_mainboard_peratio_analysis')
        for r in pe:
            code = pick(r, 'Code')
            out.setdefault(code, {}).update({'pe': num(pick(r, 'Earning', 'PER')), 'yield': num(pick(r, 'Yield'))})
    except Exception as e:
        print('WARN tpex pe:', e, file=sys.stderr)
    return out


def main():
    codes = {}
    snap = list(csv.DictReader(open(SNAP, encoding='utf-8')))
    latest = max(r['date'] for r in snap)
    # each ETF's own latest holdings: ETFs publish on different days
    last = {}
    for r in snap:
        last[r['etf']] = max(last.get(r['etf'], ''), r['date'])
    for r in snap:
        if r['type'] == '股票' and r['date'] == last[r['etf']]:
            codes.setdefault(r['code'], r['name'])
    rows, errors = {}, []
    date = latest
    try:
        t, d = twse(); date = d or date
        for c in codes:
            if c in t:
                rows[c] = {**t[c], 'source': 'TWSE'}
    except Exception as e:
        errors.append(f'TWSE: {e}')
    try:
        u = tpex()
        for c in codes:
            if c not in rows and c in u:
                rows[c] = {**u[c], 'source': 'TPEx'}
    except Exception as e:
        errors.append(f'TPEx: {e}')
    for e in errors:
        print('WARN', e, file=sys.stderr)
    if not rows:
        print('no stock quotes; keeping previous file', file=sys.stderr)
        return 0
    with open(OUT, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=FIELDS)
        w.writeheader()
        for c in sorted(rows):
            r = rows[c]
            w.writerow({'date': date, 'code': c, 'close': r.get('close') or '', 'chg_pct': r.get('chg_pct') if r.get('chg_pct') is not None else '',
                        'pe': r.get('pe') if r.get('pe') is not None else '', 'yield': r.get('yield') if r.get('yield') is not None else '',
                        'source': r['source']})
    print(f'stocks: {len(rows)} of {len(codes)} holdings priced, date {date}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
