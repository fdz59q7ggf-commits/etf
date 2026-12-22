"""One-off probe for the issuer cross-check. Not used by the page build."""
import re, urllib.request

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
def get(u):
    req = urllib.request.Request(u, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode('utf-8', 'replace')
def plain(t):
    t = re.sub(r'<script.*?</script>|<style.*?</style>|<[^>]+>', ' ', t, flags=re.S)
    return re.sub(r'\s+', ' ', t)

# 1) Yuanta: which API does the page call?
y = get('https://www.yuantaetfs.com/product/detail/0050/ratio')
print('YUANTA api refs:', sorted(set(re.findall(r'https?://[^"\' ]*api[^"\' ]*', y)))[:8])
print('YUANTA script srcs:', [s for s in re.findall(r'src="([^"]+\.js[^"]*)"', y)][:6])
# 2) SITCA IN2629: is there a performance table? print the table area
s = get('https://www.sitca.org.tw/ROC/Industry/IN2629.aspx?pid=ALL')
t = plain(s)
print('SITCA IN2629 len', len(t))
i = t.find('基金')
print('SITCA snippet:', t[i:i + 700] if i >= 0 else t[:500])
print('SITCA table count', s.count('<table'), 'tr count', s.count('<tr'))
# 3) Cathay 00878: find JSON/API endpoints
c = get('https://www.cathaysite.com.tw/funds/detail/00878')
print('CATHAY api refs:', sorted(set(re.findall(r'["\'](/[^"\' ]*(?:api|Api|json|Json)[^"\' ]*)["\']', c)))[:8])
