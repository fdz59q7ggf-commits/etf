"""One-off: run the VOO updater on the runner and print results (removed after)."""
import subprocess, sys
r = subprocess.run([sys.executable, 'tools/update_voo.py'], capture_output=True, text=True)
print('RC', r.returncode)
print(r.stdout[-1500:])
print('STDERR', r.stderr[-1500:])
import pathlib
for p in ['data/voo_return.csv', 'data/voo_holdings.csv']:
    f = pathlib.Path(p)
    if f.exists():
        lines = f.read_text(encoding='utf-8').splitlines()
        print('FILE', p, len(lines), lines[:4])
