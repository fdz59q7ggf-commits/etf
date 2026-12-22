"""One-off probe for the SITCA cross-check (read-only GET). Removed after the check."""
import re, urllib.request

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
req = urllib.request.Request('https://www.sitca.org.tw/ROC/Industry/IN2629.aspx?pid=ALL', headers={'User-Agent': UA})
html = urllib.request.urlopen(req, timeout=30).read().decode('utf-8', 'replace')
print('FORM count', html.count('<form'))
for m in re.finditer(r'<(select|input|button|a)\b[^>]*>', html):
    tag = m.group(0)
    if re.search(r'name=|id=|href=', tag):
        print('TAG', tag[:200])
sel = re.findall(r'<select[^>]*name="([^"]+)"[^>]*>(.*?)</select>', html, re.S)
for name, body in sel:
    opts = re.findall(r'<option[^>]*value="([^"]*)"[^>]*>([^<]*)', body)
    print('SELECT', name, len(opts), opts[:6])
