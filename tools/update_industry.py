"""Industry (產業別) for each listed/OTC company, from the exchanges' public company tables.

Writes data/industry_map.csv (code, industry). Used by build_page.py to compute each ETF's industry split
from its own daily holdings weights, so the split's date always matches the holdings.
Non-fatal by design: on any failure the previous industry_map.csv stays and the page shows unclassified stocks.
"""
import csv, json, sys, time, urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'data/industry_map.csv'
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'

# TWSE / TPEx industry codes (2-digit) and their names
NAMES = {
    '01': '水泥工業', '02': '食品工業', '03': '塑膠工業', '04': '紡織纖維', '05': '電機機械', '06': '電器電纜',
    '08': '玻璃陶瓷', '09': '造紙工業', '10': '鋼鐵工業', '11': '橡膠工業', '12': '汽車工業', '14': '建材營造',
    '15': '航運業', '16': '觀光餐旅', '17': '金融保險', '18': '貿易百貨', '20': '其他', '21': '化學工業',
    '22': '生技醫療業', '23': '油電燃氣業', '24': '半導體業', '25': '電腦及週邊設備業', '26': '光電業',
    '27': '通信網路業', '28': '電子零組件業', '29': '電子通路業', '30': '資訊服務業', '31': '其他電子業',
    '32': '文化創意業', '33': '農業科技', '34': '電子商務', '35': '綠能環保', '36': '數位雲端',
    '37': '運動休閒', '38': '居家生活', '91': '存託憑證',
}
NAME_TO_CODE = {v: k for k, v in NAMES.items()}


def get_json(url):
    last = None
    for _ in range(3):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={'User-Agent': UA}), timeout=60) as r:
                return json.loads(r.read().decode('utf-8', 'replace'))
        except Exception as e:
            last = e
            time.sleep(2)
    raise last


def industry_code(row):
    """Read the industry field; accept a code ('24') or a name ('半導體業')."""
    for k, v in row.items():
        if '產業' in k or 'Industry' in k:
            v = str(v or '').strip()
            if v in NAMES:
                return v
            if v in NAME_TO_CODE:
                return NAME_TO_CODE[v]
            if v.zfill(2) in NAMES:
                return v.zfill(2)
    return ''


def code_of(row):
    for k, v in row.items():
        if '代號' in k or 'Code' in k and 'Industry' not in k:
            return str(v or '').strip()
    return ''


def collect(url):
    out = {}
    for r in get_json(url):
        code = code_of(r)
        ind = industry_code(r)
        if code and ind:
            out[code] = ind
    return out


def main():
    twse = collect('https://openapi.twse.com.tw/v1/opendata/t187ap03_L')
    if len(twse) < 900:
        raise SystemExit(f'TWSE industry table looks short ({len(twse)} rows); keeping the previous file')
    tpex = {}
    try:
        tpex = collect('https://www.tpex.org.tw/openapi/v1/mopsfin_t187ap03_O')
    except Exception as e:  # OTC table is optional; unclassified stocks show as 未分類
        print('TPEx industry table unavailable:', e, file=sys.stderr)
    rows = {**tpex, **twse}
    with OUT.open('w', encoding='utf-8', newline='') as f:
        w = csv.writer(f)
        w.writerow(['code', 'industry'])
        for code in sorted(rows):
            w.writerow([code, NAMES[rows[code]]])
    print(f'industry map: {len(twse)} TWSE, {len(tpex)} TPEx')


if __name__ == '__main__':
    main()
