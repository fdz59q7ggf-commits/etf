"""Fetch the latest holdings of each tracked ETF from MoneyDJ and append new snapshots to data/snapshots.csv.

A (etf, date) pair that is already stored is skipped, so re-running is safe.
"""
import csv
import datetime
import json
import re
import sys
import time
from zoneinfo import ZoneInfo
import urllib.request
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SNAP = ROOT / 'data/snapshots.csv'
STATUS = ROOT / 'data/status.json'
BONDS = ['00864B', '00865B']
ETFS = ['0050', '0056', '00878', '00919', '00929', '00981A', '00403A', '00991A', '009816', '00713',
        '00935', '00418A', '00412A', '009811', '00662', '00830', '00411A', '00401A', '00404A', '00406A']
FIELDS = ['date', 'etf', 'code', 'name', 'type', 'shares', 'weight']
UA = 'Mozilla/5.0 (compatible; etf-holdings-tracker/1.0)'


class TableParser(HTMLParser):
    """Collects the rows of top-level tables as lists of cell text."""

    def __init__(self):
        super().__init__()
        self.tables, self.depth, self.cur, self.row, self.cell = [], 0, None, None, None

    def handle_starttag(self, tag, attrs):
        if tag == 'table':
            self.depth += 1
            if self.depth == 1:
                self.cur = []
        elif self.depth == 1 and tag == 'tr' and self.cur is not None:
            self.row = []
        elif self.depth == 1 and tag in ('td', 'th') and self.row is not None:
            self.cell = []

    def handle_endtag(self, tag):
        if tag in ('td', 'th') and self.cell is not None:
            self.row.append(''.join(self.cell).strip())
            self.cell = None
        elif tag == 'tr' and self.row is not None:
            self.cur.append(self.row)
            self.row = None
        elif tag == 'table':
            self.depth -= 1
            if self.depth == 0 and self.cur is not None:
                self.tables.append(self.cur)
                self.cur = None

    def handle_data(self, data):
        if self.cell is not None:
            self.cell.append(data)


def fetch(etf):
    url = f'https://www.moneydj.com/ETF/X/Basic/Basic0007B.xdjhtm?etfid={etf}.TW'
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=60) as resp:
        raw = resp.read()
    m = re.search(rb'charset=["\']?([\w-]+)', raw[:4000])
    enc = m.group(1).decode() if m else 'utf-8'
    try:
        return raw.decode(enc, 'replace')
    except LookupError:
        return raw.decode('utf-8', 'replace')


def parse(etf, text):
    p = TableParser()
    p.feed(text)
    table = next((t for t in p.tables if any('投資比例' in c for r in t for c in r)), None)
    if table is None:
        raise RuntimeError('holdings table not found')
    m = re.search(r'資料日期[：:]\s*(\d{4})/(\d{1,2})/(\d{1,2})', text)
    if not m:
        raise RuntimeError('data date not found')
    date = f'{m.group(1)}-{int(m.group(2)):02d}-{int(m.group(3)):02d}'
    rows = []
    for r in table:
        if len(r) < 3 or r[0] == '個股名稱':
            continue
        name, weight, shares = r[0], r[1], r[2]
        cm = re.search(r'\(([^)]+)\)\s*$', name)
        if not cm:
            continue
        clean = re.sub(r'\([^)]*\)\s*$', '', name).strip().replace('*', '')
        try:
            w = float(weight.replace(',', ''))
            sh = int(float(shares.replace(',', '')))
        except ValueError:
            continue
        code_full = cm.group(1)
        if code_full.endswith('.TF'):
            rows.append({'code': '台指期', 'name': clean, 'type': '期貨', 'shares': sh, 'weight': w})
        else:
            rows.append({'code': code_full.split('.')[0], 'name': clean, 'type': '股票', 'shares': sh, 'weight': w})
    stocks = [r for r in rows if r['type'] == '股票']
    total = sum(r['weight'] for r in stocks)
    if len(stocks) < 10 or not (50 <= total <= 105):
        raise RuntimeError(f'sanity check failed: {len(stocks)} stocks, weight sum {total:.2f}')
    return date, rows


def write_status(errors):
    """Record when the last check ran and what failed; the page shows this."""
    now = datetime.datetime.now(ZoneInfo('Asia/Taipei')).strftime('%Y-%m-%d %H:%M')
    STATUS.write_text(json.dumps({'checked_at': now, 'errors': errors}, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


class TextParser(HTMLParser):
    """Collects all visible text, joined with spaces."""

    def __init__(self):
        super().__init__()
        self.parts, self.skip = [], 0

    def handle_starttag(self, tag, attrs):
        if tag in ('script', 'style'):
            self.skip += 1

    def handle_endtag(self, tag):
        if tag in ('script', 'style') and self.skip:
            self.skip -= 1

    def handle_data(self, data):
        if not self.skip:
            self.parts.append(data)


def squash(text):
    p = TextParser()
    p.feed(text)
    return re.sub(r'\s+', ' ', ' '.join(p.parts))


def fetch_page(etf, page):
    """Fetch a MoneyDJ ETF sub-page (e.g. Basic0004) for one ETF."""
    url = f'https://www.moneydj.com/ETF/X/Basic/{page}.xdjhtm?etfid={etf}.TW'
    req = urllib.request.Request(url, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=60) as resp:
        raw = resp.read()
    m = re.search(rb'charset=["\']?([\w-]+)', raw[:4000])
    enc = m.group(1).decode() if m else 'utf-8'
    try:
        return raw.decode(enc, 'replace')
    except LookupError:
        return raw.decode('utf-8', 'replace')


def parse_basic(text):
    t = squash(text)

    def g(pat):
        m = re.search(pat, t)
        return m.group(1) if m else ''
    out = {
        'inception': g(r'成立日期\s*(\d{4}/\d{1,2}/\d{1,2})'),
        'listed': g(r'上市日期\s*(\d{4}/\d{1,2}/\d{1,2})'),
        'constituents': g(r'成分股數\s*(\d+)'),
        'aum': g(r'ETF規模\s*([\d,]+(?:\.\d+)?)').replace(',', ''),
        'mgmt_fee': g(r'經理費\(%\)\s*([\d.]+)'),
        'total_fee': g(r'總管理費用\(%\)\s*([\d.]+)'),
        'yield': g(r'殖利率\(%\)\s*([\d.]+)'),
        'premium_avg': g(r'折溢價\(%\)\s*-?[\d.]+\(月均:\s*(-?[\d.]+)\)'),
        'index': g(r'追蹤指數\s*(\S+)'),
    }
    if not out['inception'] or not out['aum']:
        raise RuntimeError('basic info parse failed')
    return out


def parse_nav(text):
    """Latest NAV, market price and premium from the NAV table (first row = latest)."""
    t = squash(text)
    m = re.search(r'(\d{4}/\d{1,2}/\d{1,2})\s+([\d.]+)\s+([\d.]+)\s+(-?[\d.]+)', t)
    if not m:
        raise RuntimeError('NAV table not found')
    d = f'{m.group(1)}'
    return {
        'date': d.replace('/', '-'),
        'nav': m.group(2), 'price': m.group(3), 'premium': m.group(4),
    }


def parse_dividends(text):
    p = TableParser()
    p.feed(text)
    table = next((t for t in p.tables if t and '除息日' in t[0]), None)
    if table is None:
        return []
    out = []
    for r in table[1:]:
        if len(r) >= 7 and re.match(r'\d{4}/\d{1,2}/\d{1,2}$', r[1]):
            out.append({'ex_date': r[1].replace('/', '-'), 'pay_date': r[3].replace('/', '-'),
                        'amount': r[5], 'annual_yield': r[6]})
    return out


def parse_holders(text):
    p = TableParser()
    p.feed(text)
    table = next((t for t in p.tables if t and '受益人數' in t[0]), None)
    if table is None:
        return []
    out = []
    for r in table[1:]:
        if len(r) >= 4 and re.match(r'\d{4}/\d{1,2}$', r[0]):
            out.append({'month': r[0].replace('/', '-'), 'holders': r[1].replace(',', ''),
                        'growth': r[2], 'aum_mn': r[3].replace(',', '')})
    return out


def parse_sectors(text):
    """Industry split from the 持股分佈(依產業) block: [{'date','sector','pct'}]. Cash rows are kept."""
    t = squash(text)
    i = t.find('持股分佈(依產業)')
    if i < 0:
        return []
    block = t[i:]
    end = block.find('持股明細')
    if end > 0:
        block = block[:end]
    m = re.search(r'資料日期：(\d{4}/\d{1,2}/\d{1,2})', block)
    if not m:
        return []
    date = m.group(1).replace('/', '-')
    body = block[m.end():]
    out = []
    # name, amount (NT$ 萬, two decimals), percentage (two decimals)
    for name, _amt, pct in re.findall(r'([\u4e00-\u9fffA-Za-z]+?)\s*([\d,]+\.\d{2})\s*(\d+\.\d{2})', body):
        out.append({'date': date, 'sector': name, 'pct': pct})
    return out


def parse_perf(text):
    """Period returns from the 報酬 table: market-price row and NAV row."""
    t = squash(text)
    rows = []
    for basis in ('市價', '淨值'):
        mm = re.search(basis + r'\((\d{1,2}/\d{1,2})\)((?:\s+(?:-?[\d,]+\.\d+|N/A)){10})', t)
        if mm:
            vals = ['' if v == 'N/A' else v.replace(',', '') for v in mm.group(2).split()]
            rows.append({'basis': basis, 'md': mm.group(1), 'values': vals})
    return rows


PERF_KEYS = ['p1d', 'p1w', 'p1m', 'p3m', 'p6m', 'p1y', 'p3y', 'p5y', 'p10y', 'since']
SECT = ROOT / 'data/sectors.csv'
PERF = ROOT / 'data/perf.csv'
SECT_FIELDS = ['etf', 'date', 'sector', 'pct']
PERF_FIELDS = ['etf', 'date', 'basis'] + PERF_KEYS


def replace_etf_rows(path, etf, rows, fields):
    """Replace all rows of one ETF in a CSV, keeping the other ETFs."""
    old = list(csv.DictReader(open(path, encoding='utf-8'))) if path.exists() else []
    keep = [r for r in old if r.get('etf') != etf]
    with open(path, 'w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(keep + [{'etf': etf, **r} for r in rows])


INFO = ROOT / 'data/etf_info.csv'
DIVS = ROOT / 'data/dividends.csv'
HOLD = ROOT / 'data/holders.csv'
INFO_FIELDS = ['date', 'etf', 'nav', 'price', 'premium', 'premium_avg', 'aum', 'holders', 'holders_month',
               'mgmt_fee', 'total_fee', 'yield', 'constituents', 'inception', 'listed', 'index']
DIV_FIELDS = ['etf', 'ex_date', 'pay_date', 'amount', 'annual_yield']
HOLD_FIELDS = ['etf', 'month', 'holders', 'growth', 'aum_mn']


def attempt(fn, tries=3):
    """MoneyDJ sometimes returns an incomplete page; fetch and parse again before giving up."""
    last = None
    for i in range(tries):
        try:
            return fn()
        except Exception as e:
            last = e
            if i + 1 < tries:
                time.sleep(4 * (i + 1))
    raise last


def update_fund_info(etf, errors, fund_only=False):
    """Fund-level facts: NAV/premium, AUM, fees, yield, holders, dividends. Failures are reported, not fatal.
    If a page still fails after retries, the previous fund facts stay in place."""
    try:
        basic = attempt(lambda: parse_basic(fetch_page(etf, 'Basic0004')))
        nav = attempt(lambda: parse_nav(fetch_page(etf, 'Basic0003')))
        divs = attempt(lambda: parse_dividends(fetch_page(etf, 'Basic0005')))
        hold = attempt(lambda: parse_holders(fetch_page(etf, 'Basic0019')))
    except Exception as e:
        errors.append(f'{etf} 基金資訊: {e}（沿用上次資料）')
        return
    # Industry split and period returns: optional, a failure here must not drop the other fund facts.
    # Bond ETFs have no stock holdings, so this part is skipped for them.
    try:
        if fund_only:
            raise StopIteration
        sectors = attempt(lambda: parse_sectors(fetch_page(etf, 'Basic0007')))
        perf_rows = attempt(lambda: parse_perf(fetch_page(etf, 'Basic0008')))
        # each row carries its own as-of date (市價 and 淨值 can differ by a trading day)
        year = nav['date'][:4]
        perf = [{'etf': etf, 'date': f"{year}-{int(r['md'].split('/')[0]):02d}-{int(r['md'].split('/')[1]):02d}",
                 'basis': r['basis'], **dict(zip(PERF_KEYS, r['values']))}
                for r in perf_rows if len(r['values']) == 10]
        if sectors:
            replace_etf_rows(SECT, etf, [{k: s[k] for k in ('date', 'sector', 'pct')} for s in sectors], SECT_FIELDS)
        if perf:
            replace_etf_rows(PERF, etf, [{k: r[k] for k in PERF_FIELDS[1:]} for r in perf], PERF_FIELDS)
    except StopIteration:
        pass
    except Exception as e:
        errors.append(f'{etf} 產業與績效: {e}')
    info = list(csv.DictReader(open(INFO, encoding='utf-8'))) if INFO.exists() else []
    if not any(r['etf'] == etf and r['date'] == nav['date'] for r in info):
        row = {'date': nav['date'], 'etf': etf, 'nav': nav['nav'], 'price': nav['price'],
               'premium': nav['premium'], 'premium_avg': basic['premium_avg'], 'aum': basic['aum'],
               'holders': hold[0]['holders'] if hold else '', 'holders_month': hold[0]['month'] if hold else '',
               'mgmt_fee': basic['mgmt_fee'], 'total_fee': basic['total_fee'], 'yield': basic['yield'],
               'constituents': basic['constituents'], 'inception': basic['inception'],
               'listed': basic['listed'], 'index': basic['index']}
        with open(INFO, 'a', newline='', encoding='utf-8') as f:
            csv.DictWriter(f, fieldnames=INFO_FIELDS).writerow(row)
    replace_etf_rows(DIVS, etf, divs, DIV_FIELDS)
    replace_etf_rows(HOLD, etf, hold, HOLD_FIELDS)
    print(f'{etf} fund info: nav {nav["date"]} premium {nav["premium"]}%, aum {basic["aum"]}, '
          f'{len(divs)} dividends, {len(hold)} holder months')


def main():
    existing = list(csv.DictReader(open(SNAP, encoding='utf-8')))
    have = {(r['etf'], r['date']) for r in existing}
    new, errors, ok = [], [], 0
    for etf in ETFS:
        update_fund_info(etf, errors)
        try:
            date, rows = parse(etf, fetch(etf))
        except Exception as e:  # keep going; report at the end
            errors.append(f'{etf}: {e}')
            continue
        ok += 1
        if (etf, date) in have:
            print(f'{etf} {date}: already stored, skipped')
            continue
        for r in rows:
            new.append({'date': date, 'etf': etf, **r})
        print(f'{etf} {date}: {len(rows)} rows')
    if new:
        with open(SNAP, 'a', newline='', encoding='utf-8') as f:
            csv.DictWriter(f, fieldnames=FIELDS).writerows(new)
    print(f'appended {len(new)} rows')
    for e in errors:
        print('ERROR', e, file=sys.stderr)
    # bond ETFs: fund facts only (yield, premium, fees, size, dividends), no holdings
    for etf in BONDS:
        update_fund_info(etf, errors, fund_only=True)
    write_status(errors)
    if errors:
        sys.exit(1)  # the job turns red so a failure is never silent


if __name__ == '__main__':
    main()
