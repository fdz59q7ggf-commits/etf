"""VOO (US, USD): total return (dividend-adjusted, Yahoo Finance) and holdings (SEC N-PORT, Vanguard filing).

Kept separate from the Taiwan ETF pipeline. Non-fatal: failures keep the previous files and log a warning.
Returns are USD and must not be compared directly with the TWD returns of the Taiwan ETFs.
"""
import csv, datetime as dt, json, re, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RET = ROOT / 'data/voo_return.csv'
HOLD = ROOT / 'data/voo_holdings.csv'
UA = 'etf-dashboard-bot research@example.org'  # SEC asks for a name plus contact address in the User-Agent
VOO_SERIES = 'S000002839'   # Vanguard S&P 500 ETF (series id in SEC filings)
CIK = '0000036405'          # Vanguard Index Funds


def get(url, n=None, retries=3):
    last = None
    for _ in range(retries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': UA}), timeout=120) as r:
                raw = r.read(n) if n else r.read()
                return raw.decode('utf-8', 'replace')
        except Exception as e:
            last = RuntimeError(f'{url[:90]}: {e}')
            time.sleep(3)
    raise last


def ann(cum, years):
    return ((1 + cum) ** (1 / years) - 1) * 100 if years > 0 and cum > -1 else None


def returns():
    j = json.loads(get('https://query1.finance.yahoo.com/v8/finance/chart/VOO?range=max&interval=1d'))
    r = j['chart']['result'][0]
    adj = r['indicators']['adjclose'][0]['adjclose']
    pts = [(dt.date.fromtimestamp(t), a) for t, a in zip(r['timestamp'], adj) if a is not None]
    end_d, end_p = pts[-1]
    def start_for(years):
        target = end_d.replace(year=end_d.year - years)
        cands = [p for p in pts if p[0] <= target]
        return cands[-1] if cands else None
    out = {'date': str(end_d)}
    for key, years in [('y1', 1), ('y3', 3), ('y5', 5)]:
        s = start_for(years)
        if s is None:
            out[key] = ''; continue
        out[key] = round(ann(end_p / s[1] - 1, (end_d - s[0]).days / 365.25), 2)
    first_d, first_p = pts[0]
    out['since'] = round(ann(end_p / first_p - 1, (end_d - first_d).days / 365.25), 2)
    out['since_date'] = str(first_d)
    return out


def holdings():
    sub = json.loads(get(f'https://data.sec.gov/submissions/CIK{CIK}.json'))
    rec = sub['filings']['recent']
    items = [(rec['filingDate'][i], rec['accessionNumber'][i]) for i in range(len(rec['form'])) if rec['form'][i] == 'NPORT-P']
    for filed, acc in items[:150]:
        time.sleep(0.3)  # stay well under SEC's request-rate limit
        url = f'https://www.sec.gov/Archives/edgar/data/{int(CIK)}/{acc.replace("-", "")}/primary_doc.xml'
        head = get(url, n=6000)
        if f'<seriesId>{VOO_SERIES}</seriesId>' not in head:
            continue
        x = get(url)
        date = re.search(r'<repPdDate>([^<]+)</repPdDate>', x)
        rows = []
        for blk in re.findall(r'<invstOrSec>(.*?)</invstOrSec>', x, re.S):
            name = re.search(r'<name>([^<]*)</name>', blk)
            pct = re.search(r'<pctVal>([^<]*)</pctVal>', blk)
            val = re.search(r'<valUSD>([^<]*)</valUSD>', blk)
            cusip = re.search(r'<cusip>([^<]*)</cusip>', blk)
            ticker = re.search(r'<ticker value="([^"]*)"', blk)
            if not name or not pct:
                continue
            rows.append({'name': name.group(1).strip(), 'ticker': ticker.group(1) if ticker else '',
                         'cusip': cusip.group(1) if cusip else '', 'pct': float(pct.group(1)),
                         'value_usd': float(val.group(1)) if val else ''})
        rows.sort(key=lambda r: -r['pct'])
        return (date.group(1) if date else filed), acc, rows
    raise RuntimeError('no VOO N-PORT filing found in recent filings')


def main():
    errors = []
    try:
        r = returns()
        with open(RET, 'w', newline='', encoding='utf-8') as f:
            w = csv.DictWriter(f, fieldnames=['date', 'y1', 'y3', 'y5', 'since', 'since_date', 'source'])
            w.writeheader(); w.writerow({**r, 'source': 'Yahoo Finance adjclose（含息、含分割）'})
        print('VOO returns', r)
    except Exception as e:
        errors.append(f'returns: {e}')
    try:
        date, acc, rows = holdings()
        with open(HOLD, 'w', newline='', encoding='utf-8') as f:
            w = csv.DictWriter(f, fieldnames=['date', 'accession', 'name', 'ticker', 'cusip', 'pct', 'value_usd'])
            w.writeheader()
            for x in rows:
                w.writerow({'date': date, 'accession': acc, **x})
        print(f'VOO holdings {len(rows)} rows, report date {date}, filing {acc}')
    except Exception as e:
        errors.append(f'holdings: {e}')
    for e in errors:
        print('WARN', e, file=sys.stderr)
    return 0


if __name__ == '__main__':
    sys.exit(main())
