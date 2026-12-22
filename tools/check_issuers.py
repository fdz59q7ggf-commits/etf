"""One-off probe for VOO sources (read-only). Removed after the check."""
import re, urllib.request
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36 research@example.org'
def get(u, n=None):
    with urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': UA}), timeout=90) as r:
        return r.read(n).decode('utf-8', 'replace') if n else r.read().decode('utf-8', 'replace')
for u in ['https://stooq.com/q/d/l/?s=voo.us&i=d', 'https://query1.finance.yahoo.com/v8/finance/chart/VOO?range=5y&interval=1mo']:
    try:
        b = get(u, 300)
        print('PRICE', u, '|', b[:200].replace('\n', ' / '))
    except Exception as e:
        print('PRICEFAIL', u, str(e)[:120])
try:
    x = get('https://www.sec.gov/Archives/edgar/data/36405/000003640526000663/primary_doc.xml', 3000)
    print('RAW', x[:900].replace('\n', ' '))
except Exception as e:
    print('RAWFAIL', str(e)[:120])
