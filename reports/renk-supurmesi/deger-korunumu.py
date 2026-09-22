#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
DEĞER KORUNUMU DENETİMİ — M1-B1 ham renk süpürmesinin GÖRSEL OLMAYAN kanıtı.
(2026-09-22)

NEDEN VAR: süpürmenin kabul ölçütü "renk DEĞİŞMEMİŞ olmalı"ydı. Bunun görsel
kanıtı (simülatör karesi) bu depoda GÜRÜLTÜLÜDÜR — kabuk ekranlarının yörünge
halkaları ve perspektif ızgarası animasyonludur, aynı derlemenin iki karesi bile
yüzde onlarca fark verir. Yani kare, renk değişmediğini KANITLAYAMAZ; olsa olsa
desteklerf.

Bu betik kanıtın ölçülebilir yarısıdır ve ŞUNU sorar:
    değiştirilen her literal için, yerine geçen token'ın KANONDAKİ değeri
    eskisiyle BİREBİR aynı mı?

Token değerleri ELLE YAZILMAZ — `Color.swift`ten çözülür (takma ad zinciri
dahil: `dropNormal = madalyaGumus = "C0C0C0"`). Yani betik kendi varsayımını
değil deponun kendi kanonunu ölçer.

⚠ SINIR, YAZILI: bu betik `git diff`e bakar, yani YALNIZ bu turun değişimlerini
  denetler. Kalıcı bir nöbet DEĞİLDİR (o iş `rdl_token_guard` + `kanon_hex_guard`
  ikilisinde). Süpürme commit'lendikten sonra `git diff` boşalır ve betik
  "0 değişim" der — bu bir başarı değil bir BOŞLUKTUR; o yüzden çıktısı
  `deger-korunumu.txt` olarak yanına donduruldu.

Kullanım:  python3 reports/renk-supurmesi/deger-korunumu.py
Çıkış   :  0 hepsi korunmuş · 1 en az bir değer değişmiş
"""
import re, subprocess, sys

KANON = 'CryptoHighway/Extensions&Enums/Color.swift'

def kanon_degerleri():
    cs = open(KANON, encoding='utf-8').read()
    val = {}
    for ad, hx in re.findall(r'static let (\w+)\s*=\s*Color\(hex: "(#?[0-9A-Fa-f]{6,8})"\)', cs):
        val[ad] = hx.lstrip('#').upper()
    for ad, hx in re.findall(r'static let (\w+Hex)\s*=\s*"(#?[0-9A-Fa-f]{6,8})"', cs):
        val[ad] = hx.lstrip('#').upper()
    # Takma ad zinciri: `static let a = Color(hex: bHex)` ve `static let a = b`
    for _ in range(5):
        for ad, ref in re.findall(r'static let (\w+)\s*=\s*Color\(hex: (\w+)\)', cs):
            if ref in val: val.setdefault(ad, val[ref])
        for ad, ref in re.findall(r'static let (\w+)\s*=\s*(\w+)\s*$', cs, flags=re.M):
            if ref in val: val.setdefault(ad, val[ref])
    val['white'] = 'FFFFFF'   # SwiftUI sabiti — hex taşımaz
    return val

HEX = re.compile(r'"(#?[0-9A-Fa-f]{6,8})"')
TOK = re.compile(r'(?:Color\.|(?<![\w.])\.)(\w+)')
kod = lambda l: re.sub(r'//.*$', '', l)

def main() -> int:
    val = kanon_degerleri()
    if len(val) < 20:
        print(f"🔴 VAKUM: kanondan yalnız {len(val)} token çözüldü — ölçüm yok."); return 1
    diff = subprocess.run(['git', 'diff', '-U0', '--', 'CryptoHighway'],
                          capture_output=True, text=True).stdout
    per, cur = {}, None
    for ln in diff.splitlines():
        if ln.startswith('+++ b/'): cur = ln[6:]; per.setdefault(cur, ([], []))
        elif ln.startswith('-') and not ln.startswith('---') and cur: per[cur][0].append(kod(ln[1:]))
        elif ln.startswith('+') and not ln.startswith('+++') and cur: per[cur][1].append(kod(ln[1:]))

    top, hata, dosya = 0, [], 0
    for f, (be, by) in per.items():
        if KANON in f or not f.startswith('CryptoHighway/'): continue
        dosya += 1
        eski = [m.lstrip('#').upper() for l in be for m in HEX.findall(l)]
        yeni = [m.lstrip('#').upper() for l in by for m in HEX.findall(l)]
        tokdeg = {val[t] for l in by for t in TOK.findall(l) if t in val}
        for h in eski:
            if h in yeni: continue          # yerinde kalmış (ikinci-derece tablo)
            top += 1
            if h not in tokdeg: hata.append((f, h, sorted(tokdeg)))

    print(f"ⓘ {dosya} dosya · {top} değiştirilen literal/dize · {len(val)} kanon token çözüldü")
    if hata:
        print(f"🔴 DEĞER DEĞİŞMİŞ — {len(hata)} kalem:")
        for f, h, d in hata[:20]: print(f"   ✕ {f}: {h} → aday değerler {d}")
        return 1
    print("✅ DEĞER KORUNDU: her değişimde eski hex == yeni token'ın kanondaki değeri.")
    return 0

if __name__ == '__main__':
    sys.exit(main())
