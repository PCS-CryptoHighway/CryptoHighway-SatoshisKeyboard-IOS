#!/usr/bin/env python3
"""x260_bildirim_konu_etiketi_guard — bildirim satırı konuyu oyuncunun dilinde yazar.

X260 (TF 2017 öncesi, dil artıkları): bildirim satırı (`NotificationsItem`)
sunucunun ham konu kodunu (`SYSTEM` · `TRADE`) basıyordu — TR ekranda
İngilizce kalıyordu. Onarım: `NotificationType.satirEtiketi(_:)` konuyu
Ayarlar › Bildirimler konu satırlarının anahtarlarıyla çözer ve uygulama
dilinde büyütür (EN `TRADE` aynen, TR `İŞLEM`).

═══ DENETİMLER ═══
  B1 Satırı kuran her çağrı yeri `notificationName:`e ham `item.topic` vermez;
     `NotificationType.satirEtiketi(item.topic)` verir.
  B2 `satirEtiketi` sunucu konularının her birini (`marketPlace` · `trade` ·
     `social` · `system` · `marketing` · `signal`) bir dil anahtarına bağlar.
  B3 B2'nin anahtarları EN ve TR katalogda var; TR değeri EN değerinden farklı.
  B4 Sonuç `buyukHarf(.dil)` ile büyür (`.kod` TR'de İ'yi bozar).
  V  VAKUM — çağrı yeri ≥ 2, anahtar 6.
"""
import os
import re
import sys

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TUR = os.path.join(KOK, "CryptoHighway/Extensions&Enums/NotificationType.swift")
CAGRI = [
    os.path.join(KOK, "CryptoHighway/View/Main/Profile/ProfileSubViews/Notifications.swift"),
    os.path.join(KOK, "CryptoHighway/Components/Profile/ProfileItem.swift"),
]
KAT = {d: os.path.join(KOK, f"CryptoHighway/Localization/{d}.lproj/Localizable.strings") for d in ("en", "tr")}
KONULAR = ["marketPlace", "trade", "social", "system", "marketing", "signal"]


def oku(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def katalog(p):
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', oku(p), re.M))


def denetle(tur_metni, cagri_metinleri, kat):
    kirmizi = []
    cagri_say = 0
    for ad, m in cagri_metinleri.items():
        for satir in m.splitlines():
            if "notificationName:" in satir and "item." in satir:
                cagri_say += 1
                if "NotificationType.satirEtiketi(item.topic)" not in satir:
                    kirmizi.append(f"B1 · {ad}: ham konu → {satir.strip()[:90]}")
    g = re.search(r"static func satirEtiketi\(_ konu: String\) -> String \{(.*?)\n    \}", tur_metni, re.S)
    if not g:
        kirmizi.append("B2 · satirEtiketi bulunamadı")
        return kirmizi, cagri_say, 0
    govde = g.group(1)
    anahtarlar = {}
    for k in KONULAR:
        a = re.search(r"case \." + k + r":\s*metin = AppLocale\.t\(\"([^\"]+)\"\)", govde)
        if not a:
            kirmizi.append(f"B2 · .{k} bir dil anahtarına bağlı değil")
        else:
            anahtarlar[k] = a.group(1)
    for k, a in anahtarlar.items():
        en, tr = kat["en"].get(a), kat["tr"].get(a)
        if en is None or tr is None:
            kirmizi.append(f"B3 · {a} katalogda eksik (EN {en is not None} · TR {tr is not None})")
        elif en == tr:
            kirmizi.append(f"B3 · {a} TR değeri EN ile aynı: {tr}")
    if "return metin.buyukHarf(.dil)" not in govde:
        kirmizi.append("B4 · sonuç buyukHarf(.dil) ile büyümüyor")
    return kirmizi, cagri_say, len(anahtarlar)


def main():
    kat = {d: katalog(p) for d, p in KAT.items()}
    cagri = {os.path.relpath(p, KOK): oku(p) for p in CAGRI}
    kirmizi, cagri_say, anahtar_say = denetle(oku(TUR), cagri, kat)
    if cagri_say < 2:
        kirmizi.append(f"V · çağrı yeri {cagri_say} < 2 (dedektör kör)")
    if anahtar_say != len(KONULAR) and not any(k.startswith("B2") for k in kirmizi):
        kirmizi.append(f"V · anahtar {anahtar_say} ≠ {len(KONULAR)}")
    if kirmizi:
        for k in kirmizi:
            print("  · " + k)
        print(f"🔴 X260 BİLDİRİM KONU ETİKETİ — {len(kirmizi)} bulgu")
        return 1
    print(f"✅ X260 BİLDİRİM KONU ETİKETİ — {cagri_say} çağrı yeri · {anahtar_say} konu anahtarı EN+TR")
    return 0


if __name__ == "__main__":
    sys.exit(main())
