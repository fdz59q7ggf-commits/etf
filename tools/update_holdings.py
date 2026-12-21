"""Fetch the latest holdings of each tracked ETF from MoneyDJ and append new snapshots to data/snapshots.csv.

A (etf, date) pair that is already stored is skipped, so re-running is safe.
"""
import csv
import datetime
import json
import re
import sys
from zoneinfo import ZoneInfo
import urllib.request
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SNAP = ROOT / 'data/snapshots.csv'
STATUS = ROOT / 'data/status.json'
ETFS = ['0050', '0056', '00878', '00919', '00929', '00981A']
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


def main():
    existing = list(csv.DictReader(open(SNAP, encoding='utf-8')))
    have = {(r['etf'], r['date']) for r in existing}
    new, errors, ok = [], [], 0
    for etf in ETFS:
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
    write_status(errors)
    if errors:
        sys.exit(1)  # the job turns red so a failure is never silent


if __name__ == '__main__':
    main()
