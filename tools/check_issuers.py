"""One-off probe for the SITCA cross-check (read-only GET). Removed after the check."""
import re, urllib.request, html as H

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
for page in ['IN2630.aspx', 'IN2631.aspx', 'IN2632.aspx']:
    try:
        req = urllib.request.Request('https://www.sitca.org.tw/ROC/Industry/' + page, headers={'User-Agent': UA})
        h = urllib.request.urlopen(req, timeout=60).read().decode('utf-8', 'replace')
    except Exception as e:
        print('PAGE', page, 'FAIL', e); continue
    title = re.search(r'<title>(.*?)</title>', h, re.S)
    txt = H.unescape(re.sub(r'<[^>]+>', ' ', h)); txt = re.sub(r'\s+', ' ', txt)
    i = txt.find('績效')
    print('PAGE', page, 'title', title.group(1).strip()[:80] if title else '', '| 績效 at', i)
    print('  SNIP', txt[max(0, i - 40):i + 160] if i >= 0 else txt[:200])
    print('  SELECTS', re.findall(r'name="(ctl00\$ContentPlaceHolder1\$[^"]+)"', h)[:12])
