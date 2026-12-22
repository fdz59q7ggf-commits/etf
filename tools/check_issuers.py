"""One-off probe for the SITCA cross-check (read-only queries). Removed after the check."""
import re, urllib.request, urllib.parse, html as H

UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36'
URL = 'https://www.sitca.org.tw/ROC/Industry/IN2629.aspx?pid=ALL'
def get_form():
    req = urllib.request.Request(URL, headers={'User-Agent': UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        cookie = r.headers.get('Set-Cookie', '')
        return r.read().decode('utf-8', 'replace'), cookie.split(';')[0]
html, cookie = get_form()
def hidden(name):
    m = re.search(r'name="%s"[^>]*value="([^"]*)"' % re.escape(name), html)
    return m.group(1) if m else ''
months = re.findall(r'<select name="ctl00\$ContentPlaceHolder1\$ddlQ_YM".*?</select>', html, re.S)[0]
ym = sorted(re.findall(r'value="(\d{6})"', months))[-1]
comps = dict(re.findall(r'value="(A\d{4})"[^>]*>([^<]*)', re.findall(r'name="ctl00\$ContentPlaceHolder1\$ddlQ_Comid".*?</select>', html, re.S)[0]))
print('latest month', ym, 'companies', len(comps))
want = [k for k, v in comps.items() if re.search('元大|國泰|群益|復華|統一', v)]
print('wanted', [(k, comps[k]) for k in want])
KEY = re.compile(r'台灣50|臺灣50|高股息|精選高息|科技優息|永續|00981A|0050|0056|00878|00919|00929')
for cid in want:
    data = {'__EVENTTARGET': '', '__EVENTARGUMENT': '', '__LASTFOCUS': '',
            '__VIEWSTATE': hidden('__VIEWSTATE'), '__VIEWSTATEGENERATOR': hidden('__VIEWSTATEGENERATOR'),
            '__EVENTVALIDATION': hidden('__EVENTVALIDATION'),
            'ctl00$ContentPlaceHolder1$ddlQ_YM': ym, 'ctl00$ContentPlaceHolder1$rdo1': 'rbComid',
            'ctl00$ContentPlaceHolder1$ddlQ_Comid': cid, 'ctl00$ContentPlaceHolder1$BtnQuery': '查詢'}
    req = urllib.request.Request(URL, data=urllib.parse.urlencode(data).encode(), headers={'User-Agent': UA, 'Cookie': cookie, 'Content-Type': 'application/x-www-form-urlencoded'})
    out = urllib.request.urlopen(req, timeout=60).read().decode('utf-8', 'replace')
    rows = [[H.unescape(re.sub(r'<[^>]+>', '', c)).strip() for c in re.findall(r'<t[dh][^>]*>(.*?)</t[dh]>', r, re.S)] for r in re.findall(r'<tr[^>]*>(.*?)</tr>', out, re.S)]
    rows = [r for r in rows if r]
    print('COMP', cid, comps[cid], 'rows', len(rows))
    if rows:
        print('  HDR', rows[0][:14])
    for r in rows:
        line = ' | '.join(r)
        if KEY.search(line):
            print('  ROW', line[:300])
