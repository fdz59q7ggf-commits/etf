"""Derive 新進 / 刪除 per ETF from the daily holdings snapshots (data/snapshots.csv).

For each ETF: find the most recent run of consecutive snapshot dates on which the stock list changed,
and compare the latest snapshot with the snapshot just before that run. This way a rebalance spread over
several trading days produces one entry, not one per day. Non-stock rows (futures, cash) are ignored.
A partial scrape (too few stocks) or an implausibly large turnover is skipped rather than shown.
"""

MIN_STOCKS = 10        # below this a snapshot is treated as a partial scrape
MAX_TURNOVER = 0.5     # if more than half of the baseline changes, do not trust it


def stock_sets(rows):
    """{etf: {date: {code: name}}} using stock rows only."""
    out = {}
    for r in rows:
        if r.get('type') != '股票':
            continue
        out.setdefault(r['etf'], {}).setdefault(r['date'], {})[r['code']] = r['name']
    return out


def derive(rows):
    """Return one dict per ETF that changed: etf, from, to, added, removed (lists of 'name(code)')."""
    result = []
    for etf, by_date in sorted(stock_sets(rows).items()):
        dates = sorted(by_date)
        if len(dates) < 2:
            continue
        # walk back from the most recent change over its streak of consecutive changed snapshots
        changed = [i for i in range(1, len(dates))
                   if set(by_date[dates[i]]) != set(by_date[dates[i - 1]])]
        if not changed:
            continue  # the list never changed in the data we have
        start = changed[-1]
        while start - 1 in changed:
            start -= 1
        base_i = start - 1  # snapshot just before the streak
        if base_i < 0:
            continue
        window = dates[base_i:]
        if any(len(by_date[d]) < MIN_STOCKS for d in window):
            continue
        base, latest = by_date[dates[base_i]], by_date[dates[-1]]
        added = {c: n for c, n in latest.items() if c not in base}
        removed = {c: n for c, n in base.items() if c not in latest}
        if len(removed) > MAX_TURNOVER * len(base) or len(added) > MAX_TURNOVER * len(base):
            continue
        result.append({
            'etf': etf, 'from': dates[base_i], 'to': dates[-1],
            'added': [f'{n}({c})' for c, n in sorted(added.items())],
            'removed': [f'{n}({c})' for c, n in sorted(removed.items())],
        })
    return result
