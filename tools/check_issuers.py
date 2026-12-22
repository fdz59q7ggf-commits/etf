"""One-off probe for the issuer cross-check (read-only). Removed after the check."""
import re, urllib.request, json

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
def get(u, data=None, ctype=None):
    h = {'User-Agent': UA}
    if ctype: h['Content-Type'] = ctype
    req = urllib.request.Request(u, data=data, headers=h)
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode('utf-8', 'replace')

y = get('https://www.yuantaetfs.com/product/detail/0050/ratio')
srcs = re.findall(r'["\'](/_nuxt/[^"\']+\.js)["\']', y)
ctx = []
for src in srcs[:30]:
    try:
        js = get('https://www.yuantaetfs.com' + src)
    except Exception:
        continue
    for pat in [r'api/bridge', r'NAVhistory', r'isPerformance']:
        for m in list(re.finditer(pat, js))[:2]:
            ctx.append(f'[{pat}] ' + js[max(0, m.start() - 220):m.end() + 220].replace('\n', ' '))
for c in ctx[:6]:
    print('CTX', c[:480])
