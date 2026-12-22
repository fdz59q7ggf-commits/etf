"""One-off probe for VOO sources (read-only). Removed after the check."""
import urllib.request
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36 research@example.org'
URLS = [
    'https://data.sec.gov/submissions/CIK0000036405.json',
    'https://www.sec.gov/cgi-bin/browse-edgar?action=getcompany&CIK=0000036405&type=NPORT&count=5',
    'https://investor.vanguard.com/investment-products/etfs/profile/voo',
    'https://www.vanguard.com/pub/Pdf/VOO_holdings.csv',
    'https://companiesmarketcap.com/vanguard-s-and-p-500-etf/holdings/',
    'https://stockanalysis.com/etf/voo/holdings/',
]
for u in URLS:
    try:
        req = urllib.request.Request(u, headers={'User-Agent': UA})
        with urllib.request.urlopen(req, timeout=40) as r:
            body = r.read(400000).decode('utf-8', 'replace')
            print('OK', r.status, len(body), u, '|', body[:160].replace('\n', ' '))
    except Exception as e:
        print('FAIL', u, type(e).__name__, str(e)[:120])
