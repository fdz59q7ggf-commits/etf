"""One-off probe for the issuer cross-check (read-only). Removed after the check."""
import re, urllib.request

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
def get(u):
    req = urllib.request.Request(u, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read().decode('utf-8', 'replace')

y = get('https://www.yuantaetfs.com/product/detail/0050/ratio')
srcs = re.findall(r'["\'](/_nuxt/[^"\']+\.js)["\']', y)
urls, words = set(), set()
for src in srcs[:30]:
    try:
        js = get('https://www.yuantaetfs.com' + src)
    except Exception:
        continue
    urls.update(re.findall(r'["\'`]((?:https?://[^"\'`\s]*)?/?[A-Za-z]*[Aa]pi[^"\'`\s]{0,120})["\'`]', js))
    words.update(re.findall(r'[A-Za-z]*(?:Performance|Return|NAV|Nav)[A-Za-z]*', js))
print('YUANTA api urls:')
for u in sorted(urls)[:40]:
    print('  U:', u)
print('YUANTA words:', sorted(words)[:60])
