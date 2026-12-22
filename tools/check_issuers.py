"""One-off check: can issuer and SITCA pages be read from the GitHub runner, and do they show return figures?
Prints a short snippet around the return keywords for each URL. Not used by the page build."""
import re, sys, urllib.request

URLS = [
    'https://www.yuantaetfs.com/product/detail/0050/ratio',
    'https://www.yuantaetfs.com/product/detail/0056/ratio',
    'https://www.cathaysite.com.tw/funds/detail/00878',
    'https://www.capitalfund.com.tw/etf/product/detail/399/basic',
    'https://www.fubon.com/etf',
    'https://www.sitca.org.tw/ROC/Industry/IN2629.aspx?pid=ALL',
    'https://www.sitca.org.tw/ROC/Industry/IN2630.aspx',
]
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
for u in URLS:
    try:
        req = urllib.request.Request(u, headers={'User-Agent': UA})
        with urllib.request.urlopen(req, timeout=30) as r:
            raw = r.read()
            code = r.status
        text = raw.decode('utf-8', 'replace')
        text = re.sub(r'<script.*?</script>|<style.*?</style>|<[^>]+>', ' ', text, flags=re.S)
        text = re.sub(r'\s+', ' ', text)
        hits = [m.start() for m in re.finditer(r'年化|含息|報酬率|三年|3年', text)][:3]
        snips = [text[max(0, h - 60):h + 120] for h in hits]
        print(f'OK {code} {len(raw)}B {u}  hits={len(hits)}')
        for s in snips:
            print('   ', s)
    except Exception as e:
        print(f'FAIL {u}: {type(e).__name__} {e}')
    sys.stdout.flush()
