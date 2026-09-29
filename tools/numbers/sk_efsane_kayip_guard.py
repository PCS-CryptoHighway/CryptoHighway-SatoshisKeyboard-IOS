#!/usr/bin/env python3
"""
SK EFSANE KAYBI — kaybedilen Satoshi's Keyboard deneme DEĞİLDİR
(2026-09-29 · DERSLER KARAR 28 (b) · Server `sk-efsane-onarim`)

═══ HÜKÜM ═══════════════════════════════════════════════════════════════════
Sunucu `SkKeyboard.status = EMBER`ı iki şeye verir: biten deneme (`!legend`) ve
kaybedilen Satoshi's Keyboard (`legend`). Bir ad, bir anlam: Forge ekranı
kaybedileni TRIAL rozetiyle, "Trial · can't be reforged" satırıyla ya da
"Primal Ancient Legendary" adıyla GÖSTERMEZ; "Satoshi's Keyboard" + "Lost to
Keeper No. N" + LOST rozeti gösterir. Koruyucunun elindeki de "Satoshi's
Keyboard" adıyla görünür (yanmış PAL, PAL diye yazılmaz).

═══ DENETİM (yorum dışı kod) ═════════════════════════════════════════════════
 K1 · DTO `legend` · `lost` · `lostToKeeperNo` alanlarını okur.
 K2 · `trial` kaybedileni dışlar (`!kayip`); `kayip` = efsane + EMBER.
 K3 · Seçim ve merdiven işareti `elde`den; `SK/Ors`ta `!$0.trial` / `!n.trial` YOK.
 K4 · Ad: `SKOrsMetin.ad` ve örs başlığı efsaneyi `efsaneAdi` ile yazar;
      `efsaneAdi == "Satoshi's Keyboard"`.
 K5 · Rozet ve alt satır: kayıp dalı deneme dalından ÖNCE.
 K6 · Yerel engel `LEGEND_LOST` `TRIAL`dan ÖNCE; engel haritası `LEGEND_LOST`u
      kendi anahtarına (`sk.ors.engel.kayip`) çevirir.
 K7 · Katalog EN+TR 4 anahtar; kayıp metinlerinde "Trial"/"deneme" YOK.
 K8 · Vakum: dosyalar var.

MUTASYON: tools/numbers/sk_efsane_kayip_mutasyon.py
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ORS = KOK / "CryptoHighway/SK/Ors"
SERVIS = ORS / "SKOrsServisi.swift"
SECICI = ORS / "SKOrsKlavyeSecici.swift"
TARIF = ORS / "SKOrsTarif.swift"
VURUS = ORS / "SKOrsVurusu.swift"
KAT = {d: KOK / f"CryptoHighway/Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
ANAHTARLAR = ["sk.ors.engel.kayip", "sk.ors.rozet.kayip", "sk.ors.secici.kayip", "sk.ors.secici.kayipnosuz"]


def satir_kodu(l):
    """`//` yorumunu atar; dize İÇİNDEKİ `//`e dokunmaz (önündeki tırnak sayısı çift olmalı)."""
    i = l.find("//")
    while i >= 0:
        if l[:i].count('"') % 2 == 0:
            return l[:i]
        i = l.find("//", i + 2)
    return l


def kod(p):
    s = re.sub(r"/\*.*?\*/", "", p.read_text(encoding="utf-8"), flags=re.S)
    return "\n".join(satir_kodu(l) for l in s.splitlines())


def govde(s, bas):
    i = s.find(bas)
    if i < 0:
        return ""
    j, d = s.find("{", i), 0
    for k in range(j, len(s)):
        d += s[k] == "{"
        d -= s[k] == "}"
        if d == 0:
            return s[j:k + 1]
    return ""


def once(s, a, b):
    i, j = s.find(a), s.find(b)
    return i >= 0 and j >= 0 and i < j


KOD_DENETIMI = 18  # K1 3 · K2 2 · K3 6 · K4 3 · K5 2 · K6 2 (K7 katalog satırı başına ayrı sayılır)


def main():
    hata = []
    for p in [SERVIS, SECICI, TARIF, VURUS, *KAT.values()]:
        if not p.exists():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 1
    sv, se, ta, vu = kod(SERVIS), kod(SECICI), kod(TARIF), kod(VURUS)
    for alan in ["let legend: Bool?", "let lost: Bool?", "let lostToKeeperNo: Int?"]:
        if alan not in sv:
            hata.append(f"K1 DTO alanı yok: {alan}")
    tr_ = re.search(r"var trial: Bool \{([^\n]*)\}", sv)
    if not tr_ or "!kayip" not in tr_.group(1):
        hata.append("K2 `trial` kaybedileni dışlamıyor (`!kayip` yok)")
    ky = re.search(r"var kayip: Bool \{([^\n]*)\}", sv)
    if not ky or "efsane" not in ky.group(1) or "EMBER" not in ky.group(1):
        hata.append("K2 `kayip` = efsane + EMBER değil")
    for p, s in [(SECICI, se), (TARIF, ta), (VURUS, vu), (ORS / "SKOrsPaneli.swift", kod(ORS / "SKOrsPaneli.swift")),
                 (ORS / "SKOrsKancalari.swift", kod(ORS / "SKOrsKancalari.swift"))]:
        if re.search(r"!\s*(\$0|n)\.trial\b", s):
            hata.append(f"K3 {p.name}: seçim/işaret `trial`dan okunuyor (`elde` olmalı)")
    if "guard n.elde" not in se:
        hata.append("K3 seçici `guard n.elde` taşımıyor")
    if 'static let efsaneAdi = "Satoshi\'s Keyboard"' not in se:
        hata.append("K4 `efsaneAdi` kanonik ad değil")
    if "if n.efsane { return efsaneAdi }" not in govde(se, "static func ad("):
        hata.append("K4 `SKOrsMetin.ad` efsaneyi `efsaneAdi` ile yazmıyor")
    if "if nesne.efsane { return SKOrsMetin.efsaneAdi }" not in govde(vu, "private var baslik"):
        hata.append("K4 örs başlığı efsaneyi `efsaneAdi` ile yazmıyor")
    for fn in ["static func rozet(", "static func altSatir("]:
        g = govde(se, fn)
        if not once(g, "n.kayip", "n.trial"):
            hata.append(f"K5 {fn.split()[-1]} kayıp dalı denemeden önce değil")
    if not once(ta, 'if nesne.kayip { return "LEGEND_LOST" }', 'if nesne.trial { return "TRIAL" }'):
        hata.append("K6 yerel engel LEGEND_LOST, TRIAL'dan önce değil")
    if 'case "LEGEND_LOST": return "sk.ors.engel.kayip"' not in sv:
        hata.append("K6 engel haritasında LEGEND_LOST yok")
    for d, p in KAT.items():
        s = p.read_text(encoding="utf-8")
        for a in ANAHTARLAR:
            m = re.search(r'^"%s" = "(.*)";$' % re.escape(a), s, flags=re.M)
            if not m:
                hata.append(f"K7 {d}: {a} yok")
            elif re.search(r"trial|deneme", m.group(1), flags=re.I):
                hata.append(f"K7 {d}: {a} denemeyi anıyor")
    if hata:
        for h in hata:
            print("🔴", h)
        print(f"🔴 SK EFSANE KAYBI: {len(hata)} ihlal")
        return 1
    print(f"✅ SK EFSANE KAYBI: kaybedilen Satoshi's Keyboard deneme değil — {KOD_DENETIMI} kod denetimi · "
          f"6 Swift dosyası · {len(ANAHTARLAR) * len(KAT)} katalog satırı (K1–K8)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
