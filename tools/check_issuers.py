"""One-off probe for the issuer cross-check (read-only). Removed after the check."""
import re, urllib.request

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
def get(u):
    req = urllib.request.Request(u, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode('utf-8', 'replace')

y = get('https://www.yuantaetfs.com/product/detail/0050/ratio')
srcs = re.findall(r'["\'](/_nuxt/[^"\']+\.js)["\']', y)
hits = set()
for src in srcs[:30]:
    try:
        js = get('https://www.yuantaetfs.com' + src)
    except Exception:
        continue
    for m in re.finditer(r'.{0,80}(etfapi|/api/|erformance|etValue|eturn).{0,80}', js):
        hits.add(m.group(0)[:200])
print('YUANTA js hits:', len(hits))
for h in sorted(hits)[:30]:
    print('  Y:', h)
