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


def main():
    snap = list(csv.DictReader(open(ROOT / 'data/snapshots.csv', encoding='utf-8')))
    for r in snap:
        r['shares'] = int(float(r['shares']))
        r['weight'] = float(r['weight'])
    etfs = list(csv.DictReader(open(ROOT / 'data/etfs.csv', encoding='utf-8')))
    changes = list(csv.DictReader(open(ROOT / 'data/changes.csv', encoding='utf-8')))
    latest = max(r['date'] for r in snap).replace('-', '/')
    def load(name):
        path = ROOT / 'data' / name
        return list(csv.DictReader(open(path, encoding='utf-8'))) if path.exists() else []
    data = json.dumps({'snap': snap, 'etfs': etfs, 'changes': changes,
                       'info': load('etf_info.csv'), 'div': load('dividends.csv'), 'hold': load('holders.csv'),
                       'sect': load('sectors.csv'), 'perf': load('perf.csv'),
                       'derived': derive(snap), 'stocks': load('stocks.csv'),
                       'voo_ret': load('voo_return.csv'), 'voo_hold': load('voo_holdings.csv')},
                      ensure_ascii=False)
    # keep scraped text from closing the <script> tag or starting markup
    data = data.replace('<', '\\u003c').replace('>', '\\u003e').replace('&', '\\u0026')
    tpl = (ROOT / 'tools/page.tpl').read_text(encoding='utf-8')
    out = tpl.replace('__DATA__', data).replace('__LATEST__', latest).replace('__STATUS__', status_text(latest))
    (ROOT / 'index.html').write_text(out, encoding='utf-8')
    print('built index.html, latest date', latest)


if __name__ == '__main__':
    main()
