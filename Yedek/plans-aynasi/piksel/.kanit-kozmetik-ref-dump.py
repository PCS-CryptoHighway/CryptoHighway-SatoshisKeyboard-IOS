import json, re, sys
d = json.load(open('/Users/ustareader/.claude/plans/piksel/derinlik-ham.json'))
items = d if isinstance(d, list) else (d.get('kalemler') or d.get('items') or list(d.values())[0])
print("ORNEK DOSYA ADLARI:", [it.get('dosya') for it in items[:5]])
want = {'102', '106', '107', '331', '155'}
for it in items:
    f = str(it.get('dosya', ''))
    nums = re.findall(r'(\d+)', f)
    hit = any(n.lstrip('0') in want for n in nums) or any(n in want for n in nums)
    yuzey = str(it.get('yuzey', '')).lower()
    if hit or ('kozmetik' in yuzey or 'cosmetic' in yuzey or 'frame' in yuzey or 'aura' in yuzey or 'skin' in yuzey):
        print("=====", f)
        for k in ('yuzey', 'mod', 'nesneSayisi', 'nesneOrnekleri', 'derinlikIzi', 'altSistemSayisi', 'oyuncuNeYapar', 'ilerleme', 'zaman'):
            v = it.get(k)
            s = json.dumps(v, ensure_ascii=False) if not isinstance(v, str) else v
            print(f"  {k}: {s[:700]}")
