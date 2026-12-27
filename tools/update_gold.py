"""臺銀金 (AU9901) latest trade price from TPEx's public gold-spot OpenAPI.

Endpoint: https://www.tpex.org.tw/openapi/v1/tpex_gold_latest (黃金現貨當日行情表, JSON list).
Price unit: NT$ per 台錢 (the page's own unit; checked against gold-spot magnitudes, not against a trade slip).
Writes data/gold.csv: date, time, code, name, last_price, buy_price, sell_price, source.
Non-fatal by design: on any failure the previous gold.csv stays and the page keeps showing its date.
"""
import csv, json, sys, urllib.request
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'data/gold.csv'
URL = 'https://www.tpex.org.tw/openapi/v1/tpex_gold_latest'
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
FIELDS = ['date', 'time', 'code', 'name', 'last_price', 'buy_price', 'sell_price', 'source']


def roc_to_iso(s):
    """ROC date like 1151224 (115 = 2026) to 2026-12-24."""
    s = s.strip()
    if not (len(s) == 7 and s.isdigit()):
        raise ValueError('date not ROC yyyymmdd: %r' % s)
    d = datetime(int(s[:3]) + 1911, int(s[3:5]), int(s[5:7]))
    if not (2020 <= d.year <= datetime.now().year + 1):
        raise ValueError('date out of range: %s' % d.date())
    return d.strftime('%Y-%m-%d')


def parse(rows, code='AU9901'):
    """Pick the AU9901 row and check every field the page needs. Raises ValueError if anything is off."""
    hit = [r for r in rows if r.get('GoldCode') == code]
    if len(hit) != 1:
        raise ValueError('expected one %s row, found %d' % (code, len(hit)))
    r = hit[0]
    last = float(r['TradingLatestTradingInfo.LatestPrice'])
    buy = float(r['QuotedBuyingB.Price'])
    sell = float(r['QuotedSellingS.Price'])
    if not (last > 0 and buy > 0 and sell > 0):
        raise ValueError('non-positive price')
    t = r['Time'].strip()
    if not (len(t) == 6 and t.isdigit()):
        raise ValueError('time not hhmmss: %r' % t)
    return {'date': roc_to_iso(r['Date']), 'time': t[:2] + ':' + t[2:4] + ':' + t[4:], 'code': code,
            'name': r.get('GoldShortName', ''), 'last_price': f'{last:g}', 'buy_price': f'{buy:g}',
            'sell_price': f'{sell:g}', 'source': 'TPEx 黃金現貨當日行情'}


def main():
    try:
        req = urllib.request.Request(URL, headers={'User-Agent': UA, 'Accept': 'application/json'})
        raw = urllib.request.urlopen(req, timeout=30).read().decode('utf-8')
        rec = parse(json.loads(raw))
    except Exception as e:  # keep the previous file
        print('update_gold: keeping previous data/gold.csv:', e)
        sys.exit(1)
    with OUT.open('w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, fieldnames=FIELDS)
        w.writeheader(); w.writerow(rec)
    print('update_gold: AU9901', rec['date'], rec['time'], rec['last_price'])


if __name__ == '__main__':
    main()
