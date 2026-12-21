"""Build index.html from tools/page.tpl and data/*.csv."""
import csv, json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main():
    snap = list(csv.DictReader(open(ROOT / 'data/snapshots.csv', encoding='utf-8')))
    for r in snap:
        r['shares'] = int(float(r['shares']))
        r['weight'] = float(r['weight'])
    etfs = list(csv.DictReader(open(ROOT / 'data/etfs.csv', encoding='utf-8')))
    changes = list(csv.DictReader(open(ROOT / 'data/changes.csv', encoding='utf-8')))
    latest = max(r['date'] for r in snap).replace('-', '/')
    data = json.dumps({'snap': snap, 'etfs': etfs, 'changes': changes}, ensure_ascii=False)
    tpl = (ROOT / 'tools/page.tpl').read_text(encoding='utf-8')
    out = tpl.replace('__DATA__', data).replace('__LATEST__', latest)
    (ROOT / 'index.html').write_text(out, encoding='utf-8')
    print('built index.html, latest date', latest)


if __name__ == '__main__':
    main()
