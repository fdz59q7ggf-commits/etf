"""One-off probe for VOO sources (read-only). Removed after the check."""
import re, urllib.request
UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36 research@example.org'
def get(u):
    with urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': UA}), timeout=60) as r:
        return r.read().decode('utf-8', 'replace')
h = get('https://stockanalysis.com/etf/voo/history/')
tables = re.findall(r'<table.*?</table>', h, re.S)
t = tables[0]
ths = [re.sub(r'<[^>]+>', '', x).strip() for x in re.findall(r'<th[^>]*>(.*?)</th>', t, re.S)]
trs = re.findall(r'<tr.*?</tr>', t, re.S)
print('HIST headers', ths[:12], 'rows', len(trs))
for r in trs[1:3]:
    print('HIST row', re.sub(r'\s+', ' ', re.sub(r'<[^>]+>', ' | ', r))[:200])
print('HIST last row', re.sub(r'\s+', ' ', re.sub(r'<[^>]+>', ' | ', trs[-1]))[:200])
x = get('https://www.sec.gov/Archives/edgar/data/36405/000003640526000663/xslFormNPORT-P_X01/primary_doc.xml')
print('NPORT len', len(x))
print('NPORT series', re.findall(r'<(?:[a-zA-Z]+:)?seriesName>([^<]+)<', x)[:3], re.findall(r'<(?:[a-zA-Z]+:)?repPdDate>([^<]+)<', x)[:1])
print('NPORT sample', re.sub(r'\s+', ' ', x[x.find('invstOrSec') - 40: x.find('invstOrSec') + 500]) if 'invstOrSec' in x else 'no invstOrSec')
