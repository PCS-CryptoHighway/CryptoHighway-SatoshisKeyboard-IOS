#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — SK PAKET ORANLARI YALNIZ SUNUCUDAN (M2 · I3-b, 2026-09-28)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
M2-MIMARI-NOTU §1.4 G5: `PurchaseScreen` drop oranları kodda SABİT, sunucuyla
ELLE aynalanıyor (`drop_merdiveni_aynasi_guard` o aynayı bekliyor). SK
paketlerinde aynı kusur DOĞMAYACAK: oranlar yalnız `GET /sk/packs`
cevabındaki `weightBps` alanından gelir (§4.3 "oranlar yalnız buradan").
Oyuncuya gösterilen oran ile zarın kullandığı oran TEK kaynaktan okunmazsa
"açık oran" vaadi bir süstür (§9 D4).

═══ YASALAR ════════════════════════════════════════════════════════════════
  O1  LİTERAL ORAN YOK. Hiçbir Swift dosyasında `weightBps:` / `weightBps =`
      bir SAYIYLA kurulmaz (DTO'yu elle doldurmak = uydurma oran tablosu).
  O2  PROTOTİP TABLOSU YOK. `SK/Paket/**` içinde prototip oranlarının baz
      puanı (5500 · 2200 · 1800 · 450 · 50 · 6200 · 2800 · 850 · 150) ya da
      yüzde metni ("55%" · "4.5%" …) sayı olarak geçemez (≥ 100 tek başına;
      100'ün altı ancak ikinci bir oranla birlikte — tablo deseni). Sayılar sunucu
      kural dosyasından (`packs.rules.ts`) OKUNUR, burada yazılı değildir.
  O3  YÜZDE DTO'DAN TÜRER. `SKOranTablosu` yüzdeyi `SKOranBicimi.yuzde(`
      çağrısıyla ve argümanı `.weightBps` olarak üretir; satırlar
      `ForEach(oranlar)` ile DTO dizisinden gelir.
  O4  DTO TEL TİPİDİR. `SKPaketOranDTO` `Decodable` ve `let weightBps: Int`
      taşır; `SKPaketDTO` `let odds: [SKPaketOranDTO]` taşır.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  `SK/Paket` klasörü, DTO ve tablo dosyası bulunmalı; sunucu kural
      dosyası (O2'nin sayı kaynağı) okunamazsa KIRMIZI — ölçülmeyen şey
      geçmiş sayılmaz.
  V2  O2 kümesi boş çıkarsa (sunucu dosyasının biçimi değişti) KIRMIZI.

Kullanım:  python3 tools/numbers/sk_paket_oran_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYGULAMA = KOK / "CryptoHighway"
PAKET = UYGULAMA / "SK" / "Paket"
SERVIS = PAKET / "SKPaketServisi.swift"
TABLO = PAKET / "SKOranTablosu.swift"
SUNUCU_KURAL = pathlib.Path("src/features/sk-klavye/packs.rules.ts")

LITERAL = re.compile(r"\bweightBps\s*[:=]\s*[0-9_]+")


def vakum(mesaj):
    print("🔴 VAKUM: " + mesaj)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def sunucu_kokleri():
    """Sunucu deposu — ortak köprü (`sunucu_koprusu.sh --yol`) ne derse."""
    try:
        yol = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                             capture_output=True, text=True, timeout=30).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        yol = ""
    adaylar = [pathlib.Path(yol)] if yol else []
    adaylar.append(KOK.parent / "Server")
    return [a for a in adaylar if (a / SUNUCU_KURAL).exists()]


def prototip_oranlari():
    kokler = sunucu_kokleri()
    if not kokler:
        return None
    metin = (kokler[0] / SUNUCU_KURAL).read_text(encoding="utf-8")
    return sorted({int(m.replace("_", "")) for m in re.findall(r"weightBps:\s*([0-9_]+)", metin)})


def yuzde(bps):
    return ("%d%%" % (bps // 100)) if bps % 100 == 0 else ("%.1f%%" % (bps / 100))


def main():
    for ad, p in (("SK/Paket klasörü", PAKET), ("paket servisi", SERVIS), ("oran tablosu", TABLO)):
        if not p.exists():
            return vakum("%s yok — %s" % (ad, p))
    oranlar = prototip_oranlari()
    if oranlar is None:
        return vakum("sunucu kural dosyası `%s` okunamadı (köprü + ../Server) — O2'nin "
                     "sayı kümesi ölçülemiyor." % SUNUCU_KURAL)
    if not oranlar:
        return vakum("`packs.rules.ts` içinde `weightBps` bulunamadı — biçim değişmiş.")

    ihlal = []
    dosyalar = sorted(UYGULAMA.rglob("*.swift"))
    if not dosyalar:
        return vakum("Swift dosyası yok.")

    # O1 — uygulamanın tamamı
    for p in dosyalar:
        kod = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for m in LITERAL.finditer(kod):
            ihlal.append("O1 %s → `%s` — oran elle yazılmış." % (p.relative_to(KOK), m.group(0)))

    # O2 — SK/Paket içinde prototip sayıları ve yüzde metinleri
    paket_dosyalari = sorted(PAKET.rglob("*.swift"))
    sayi_desen = re.compile(r"(?<![\w.])(%s)(?![\w.])" % "|".join(
        "%s|%s" % (b, "{:_}".format(b)) for b in oranlar))
    yuzde_desen = re.compile("|".join(re.escape('"' + yuzde(b)) for b in oranlar))
    for p in paket_dosyalari:
        kod = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        bulunan = [(int(m.group(0).replace("_", "")), kod[:m.start()].count("\n") + 1)
                   for m in sayi_desen.finditer(kod)]
        # ⚠ İKİ BASAMAKLI TEK SAYI (50) oran DEĞİL, sıradan bir sayı olabilir
        #   (ölçüldü: sandık töreninin prototip parçacık sayısı 50). Hüküm:
        #   ≥ 100 olan her prototip baz puanı TEK BAŞINA kırmızı; 100'ün
        #   altındaki değer ancak dosyada İKİNCİ bir prototip oranıyla
        #   birlikte geçerse (tablo deseni) kırmızı.
        tablo_deseni = len({v for v, _ in bulunan}) >= 2
        for v, satir in bulunan:
            if v >= 100 or tablo_deseni:
                ihlal.append("O2 %s:%d → `%d` bir prototip oranının baz puanı." % (p.relative_to(KOK), satir, v))
        for m in yuzde_desen.finditer(kod):
            ihlal.append("O2 %s → `%s…` sabit yüzde metni." % (p.relative_to(KOK), m.group(0)))

    # O3 — tablo yüzdeyi DTO'dan türetir
    tablo = yorumsuz(TABLO.read_text(encoding="utf-8"))
    if not re.search(r"SKOranBicimi\.yuzde\(\s*\w+\.weightBps\s*,\s*dil:\s*AppLocale\.paraDili\s*\)", tablo):
        ihlal.append("O3 `SKOranTablosu` yüzdeyi `SKOranBicimi.yuzde(<satır>.weightBps, dil: AppLocale.paraDili)` ile üretmiyor.")
    if not re.search(r"ForEach\(\s*oranlar\s*\)", tablo):
        ihlal.append("O3 `SKOranTablosu` satırları DTO dizisinden (`ForEach(oranlar)`) gelmiyor.")

    # O4 — DTO tel tipi
    servis = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    if not re.search(r"struct\s+SKPaketOranDTO\s*:[^{]*\bDecodable\b", servis):
        ihlal.append("O4 `SKPaketOranDTO` Decodable değil — oran ağdan gelmiyor.")
    if not re.search(r"let\s+weightBps\s*:\s*Int\b", servis):
        ihlal.append("O4 `SKPaketOranDTO.weightBps: Int` alanı yok.")
    if not re.search(r"let\s+odds\s*:\s*\[\s*SKPaketOranDTO\s*\]", servis):
        ihlal.append("O4 `SKPaketDTO.odds: [SKPaketOranDTO]` alanı yok.")

    if ihlal:
        print("🔴 SK PAKET ORANI SUNUCUDAN GELMİYOR — %d ihlal:" % len(ihlal))
        for s in ihlal:
            print("   ✕ " + s)
        return 1
    print(f"✅ SK paket oranları yalnız sunucudan: {len(dosyalar)} Swift dosyasında literal oran 0 · "
          f"SK/Paket {len(paket_dosyalari)} dosyada prototip baz puanı ({len(oranlar)} değer) 0 · "
          f"yüzde DTO'dan türetiliyor")
    return 0


sys.exit(main())
