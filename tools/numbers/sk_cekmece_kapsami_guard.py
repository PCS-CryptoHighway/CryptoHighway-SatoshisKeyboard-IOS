#!/usr/bin/env python3
"""
SK ÇEKMECE KAPSAMI NÖBETİ — her `SKYol` bir rayda ya da çekmecede (M3 I4-K, 2026-09-28)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
`SKCekmeceIcerigi.swift`in başlığı 2026-09-21'den beri şunu söylüyordu:
*"`sk_cekmece_kapsami_guard` her `SKYol` durumunun ya bir RAYDA ya da bu
listelerde geçtiğini sayar."* Ölçüldü (2026-09-28): bu adla bir nöbet
DİSKTE YOKTU. Söz verilmiş ama hiç kurulmamış bir kapı, kapının kendisinden
daha tehlikelidir — okuyan korunduğunu sanar. M3 dokuz yeni `SKYol` açarken
kapı kuruldu.

═══ YASALAR ════════════════════════════════════════════════════════════════
  C1 · KAPSAM — `enum SKYol`un her vakası `SKDunya.swift` raylarında ya da
       `SKCekmeceIcerigi.swift`te en az bir `.yol(.<vaka>)` ile geçer.
       Hiçbir yere bağlanmayan yol = oyuncunun ulaşamadığı ekran (plan §0.3:
       *"eksiltme yasak … rayda olmayan her şey çekmecede"*).
       C1b · KÖK OLARAK ÇİZİLEN — ilk koşuda ölçüldü: `.signal` ve `.lfa` hiçbir
       `.yol(` ile geçmiyor, çünkü ekranları bir DÜNYANIN KÖKÜ olarak
       `SKDunyaKoku`da çiziliyor (Signal · Signals → `Signal(`, Train · Dōjō →
       `LFAPlayView()`). Bu istisna değil ölçümdür: `KOK_OLARAK` tablosundaki
       her yol için `SKDunyaKoku.swift`te çizim ifadesi aranır; yoksa KIRMIZI.
  C2 · HAYALET YOK — iki dosyadaki her `.yol(.x)` gerçekten `SKYol`da var.
  C3 · SK FAZLASI — `skFazlasi` satırlarının adı ve SIRASI tabloyla birebir.
  C4 · M3 VARIŞI — çekmecedeki M3 satırları (TOKEN LAUNCH · INVITE & GIFT ·
       TRANSPARENCY) tablodaki yola bağlı; `henuzYok`a geri düşerse KIRMIZI.
       Raydaki M3 çipleri `sk_kabuk_sozlesme_guard` Y7'de.
  C5 · M4 VARIŞI (I5-0 2026-09-29) — çekmecedeki M4 satırları (LFK · PVP
       ROYALE · MERGE FALL) tablodaki yola bağlı; PVP ROYALE Arena'dır, M4'ün
       (M4 notu §1.2 G1). Raydaki dört M4 çipi `sk_kabuk_sozlesme_guard` Y8'de.
       C4b · M2 VARIŞI (I3-k 2026-09-29, M2 notu §9 D2 "tek ekran, iki kapı") —
       BOARDS · STREAK & QUESTS · SK WALLET · SK INVENTORY mevcut ekrana bağlı;
       `henuzYok`a geri düşerse ya da başka yola bağlanırsa KIRMIZI.

═══ VAKUM ════════════════════════════════════════════════════════════════════
Yorumlar sökülür (`sk_kabuk_sozlesme_guard.kodu_ayikla`, kendi sınavıyla).
`SKYol` < 60 vaka ya da `.yol(` isabeti < 60 ise tarama boşa koşmuştur.
"""
from __future__ import annotations

import importlib.util
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
YOL = KABUK / "SKYol.swift"
DUNYA = KABUK / "SKDunya.swift"
CEKMECE = KABUK / "SKCekmeceIcerigi.swift"

# plan §0.3 "Raydan çıkanlar çekmecede" + M0 `chrome.js` MORE_SK — sıra karardır.
SK_FAZLASI = ["LFK", "TOKEN LAUNCH", "PVP ROYALE", "MERGE FALL", "BOARDS",
              "STREAK & QUESTS", "INVITE & GIFT", "TRANSPARENCY", "SK WALLET",
              "SK INVENTORY"]
# M3-MIMARI-NOTU §2 · §8 I4-K
M3_CEKMECE = {"TOKEN LAUNCH": ".yol(.tokenLaunch)",
              "INVITE & GIFT": ".yol(.inviteGift)",
              "TRANSPARENCY": ".yol(.transparency)"}
# M4-MIMARI-NOTU §2.5 · §8.1 I5-0
M4_CEKMECE = {"LFK": ".yol(.lfk)",
              "PVP ROYALE": ".yol(.arenaRoyale)",
              "MERGE FALL": ".yol(.mergeFall)"}
# M2-MIMARI-NOTU §8.2 I3-k · §9 D2
M2_CEKMECE = {"BOARDS": ".yol(.leaderboards)",
              "STREAK & QUESTS": ".yol(.streakHub)",
              "SK WALLET": ".yol(.wallet)",
              "SK INVENTORY": ".yol(.inventory)"}
ASGARI_YOL = 60
DUNYA_KOKU = KABUK / "SKDunyaKoku.swift"
# yol → SKDunyaKoku'daki çizim ifadesi (kodda, yorumda değil)
KOK_OLARAK = {"signal": "Signal(onOpenMarket:", "lfa": "LFAPlayView()"}


def _sokucu():
    spec = importlib.util.spec_from_file_location(
        "sk_kabuk_sozlesme_guard_sokucu", Path(__file__).with_name("sk_kabuk_sozlesme_guard.py"))
    # Nöbet modülü içe aktarılınca `sys.exit(main())` koşar; yalnız sökücüyü al.
    metin = Path(spec.origin).read_text(encoding="utf-8")
    bas = metin.index("def kodu_ayikla(")
    son = metin.index("\ndef ", bas + 1)
    alan: dict = {}
    exec(metin[bas:son], alan)
    return alan["kodu_ayikla"]


def main() -> int:
    for f in (YOL, DUNYA, CEKMECE):
        if not f.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {f.relative_to(KOK)} yok")
            return 1
    ayikla = _sokucu()
    ornek = ayikla('.yol(.a)\n// .yol(.hayalet)\n/* .yol(.hayalet2) */\n"x // y"\n')
    if "hayalet" in ornek or ".yol(.a)" not in ornek or '"x // y"' not in ornek:
        print("🔴 VAKUM — sökücü kendi sınavını geçemedi")
        return 1

    yol_kod = ayikla(YOL.read_text(encoding="utf-8"))
    m = re.search(r"enum SKYol\b[^{]*\{(.*?)@MainActor", yol_kod, re.S)
    if not m:
        print("🔴 VAKUM — `enum SKYol` gövdesi bulunamadı")
        return 1
    vakalar = re.findall(r"^\s*case\s+(\w+)\s*$", m.group(1), re.M)
    if len(vakalar) < ASGARI_YOL:
        print(f"🔴 VAKUM — `SKYol` {len(vakalar)} vaka (≥ {ASGARI_YOL} beklenir)")
        return 1

    dunya = ayikla(DUNYA.read_text(encoding="utf-8"))
    cekmece = ayikla(CEKMECE.read_text(encoding="utf-8"))
    baglar = re.findall(r"\.yol\(\.(\w+)\)", dunya) + re.findall(r"\.yol\(\.(\w+)\)", cekmece)
    if len(baglar) < ASGARI_YOL:
        print(f"🔴 VAKUM — `.yol(` isabeti {len(baglar)} (≥ {ASGARI_YOL} beklenir)")
        return 1

    hata: list[str] = []
    vs = set(vakalar)
    kok_kod = ayikla(DUNYA_KOKU.read_text(encoding="utf-8")) if DUNYA_KOKU.exists() else ""
    for v, cizim in KOK_OLARAK.items():
        if cizim not in kok_kod:
            hata.append(f"C1b · `SKYol.{v}` kök olarak sayılıyor ama `SKDunyaKoku` `{cizim}` çizmiyor")
    for v in vakalar:
        if v in KOK_OLARAK:
            continue
        if v not in baglar:
            hata.append(f"C1 · `SKYol.{v}` hiçbir rayda ve çekmecede yok — ekran ULAŞILAMAZ")
    for b in sorted(set(baglar) - vs):
        hata.append(f"C2 · `.yol(.{b})` `SKYol`da yok (hayalet yol)")

    fm = re.search(r"static let skFazlasi\s*:\s*\[SKCekmeceSatiri\]\s*=\s*\[(.*?)\n    \]", cekmece, re.S)
    if not fm:
        hata.append("C3 · `skFazlasi` listesi bulunamadı")
        fazla = {}
    else:
        satirlar = re.findall(r'ad:\s*"([^"]*)",\s*hedef:\s*(\.[^\n]*?)\),?\s*$', fm.group(1), re.M)
        adlar = [a for a, _ in satirlar]
        fazla = {a: re.sub(r"\s+", "", h) for a, h in satirlar}
        if adlar != SK_FAZLASI:
            hata.append(f"C3 · `skFazlasi` tabloyla aynı değil:\n        tablo: {SK_FAZLASI}\n        kod  : {adlar}")
    for ad, beklenen in M3_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C4 · çekmece › {ad} varışı `{fazla.get(ad)}` — M3 sözleşmesi `{beklenen}`")
    for ad, beklenen in M4_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C5 · çekmece › {ad} varışı `{fazla.get(ad)}` — M4 sözleşmesi `{beklenen}`")
    for ad, beklenen in M2_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C4b · çekmece › {ad} varışı `{fazla.get(ad)}` — M2 sözleşmesi `{beklenen}`")

    if hata:
        print("🔴 SK ÇEKMECE KAPSAMI:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK ÇEKMECE KAPSAMI: {len(vakalar)} `SKYol` vakasının hepsi rayda ya da çekmecede "
          f"(C1; {len(KOK_OLARAK)}'si dünya kökü C1b) · hayalet yol 0 (C2) · skFazlasi {len(SK_FAZLASI)} satır sırasıyla (C3) · "
          f"M3 çekmece varışı {len(M3_CEKMECE)} (C4) · M2 çekmece varışı {len(M2_CEKMECE)} (C4b) · M4 çekmece varışı {len(M4_CEKMECE)} (C5)")
    return 0


sys.exit(main())
