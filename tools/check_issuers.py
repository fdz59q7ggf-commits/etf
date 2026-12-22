"""One-off probe for VOO sources (read-only). Removed after the check."""
import json, re, urllib.request
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36 research@example.org'
def get(u):
    with urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': UA}), timeout=40) as r:
        return r.read().decode('utf-8', 'replace')
sub = json.loads(get('https://data.sec.gov/submissions/CIK0000036405.json'))
rec = sub['filings']['recent']
rows = [(rec['form'][i], rec['filingDate'][i], rec['accessionNumber'][i], rec['primaryDocument'][i]) for i in range(len(rec['form']))]
nport = [r for r in rows if 'NPORT' in r[0]][:6]
for r in nport:
    print('NPORT', r)
print('TOTAL recent', len(rows))
for u in ['https://stockanalysis.com/etf/voo/history/', 'https://stockanalysis.com/etf/voo/dividend/']:
    try:
        h = get(u)
        t = re.sub(r'<[^>]+>', ' ', h); t = re.sub(r'\s+', ' ', t)
        i = t.find('2026')
        print('PAGE', u, len(h), 'tables', h.count('<table'), '| snip', t[i:i + 250] if i >= 0 else t[:150])
    except Exception as e:
        print('FAIL', u, str(e)[:120])
