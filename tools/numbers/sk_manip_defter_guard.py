#!/usr/bin/env python3
"""
SK MANİP DEFTER NÖBETİ — defter kartı makas birimi + token rozeti sözlüğü
(iOS Blok 237, 2026-10-15; web Blok 220 `w-defter-220` 64b3039 DURUM "iOS farkı")

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
(a) Server `manip-defter.rules.ts` `enIyiFiyatlar`: `spread = ask - bid` —
    DOLAR farkı; `manip.service.ts` `defter()` onu `DefterDto.spread` olarak
    yollar. iOS `SKManipDefterKarti` SPREAD satırı `SKPiyasaBicim.oranYuzde(s…)`
    ile basıyordu → 0.42 $ makas "+42.00%" okunurdu (birim hatası). Aynı
    satırdaki eğri fiyatı `dolarFiyat` basar; web `Manipulation.tsx`
    `${fmtPrice(v.book.spread)}` — aynı rol, dolar fiyat biçimi.
(b) Server `/sk/manip/instruments` `status`u Prisma `SkTokenLaunchDurumu`
    (BÜYÜK: ACTIVE · GRADUATED · RUGGED · EXPIRED); `SKTokenDurum.rozet`
    küçük sözlük okur (lansman kartı `TokenStatus`). Köprü
    `SKEnstrumanDurumu.kucuk` (A-25, 2026-10-01). Web 220 raporu "iOS'ta hepsi
    ON THE CURVE" diyordu — ölçüm: köprü var, kart `enstruman.durum` okuyor;
    bu nöbet köprünün HER Server enum değerini kapsadığını ve kartın köprüden
    okuduğunu çiviler (enum büyürse 🔴).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  D1 · `SKManipDefterKarti` makas satırı (`if let s = d.spread`) değeri
       `SKPiyasaBicim.dolarFiyat(s, dil:)` ile basar; `oranYuzde` · `bps` ·
       `yuzde` o blokta yasak (yüzde = birim hatası).
  D2 · Server sözleşmesi: `enIyiFiyatlar` `spread: … ask - bid` (dolar);
       `DefterDto.spread: number | null`. Kök yoksa ÖLÇÜLEMEDİ.
  D3 · Prisma `SkTokenLaunchDurumu`nun HER değeri `SKEnstrumanDurumu.kucuk`
       içinde açık `case "<DEĞER>"` taşır (default'a düşen değer = rozet
       sessizce ON THE CURVE); eşlenen küçük ad `SKTokenDurum.rozet`te
       açık case'dir (`bonding` default dahil).
  D4 · `SKManipPiyasaKarti` rozeti `enstruman.durum` (köprü) ile çağırır;
       Manipulation klasöründe `enstruman.status` okuyan satır yok.
  D5 · Server `launchpad.rules.ts` `TokenStatus` birliğinin her üyesi
       `SKTokenDurum.rozet`te açık case'dir (lansman kartı sözlüğü).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

APP = KOK / "CryptoHighway"
DEFTER = APP / "SK/Ekranlar/Manipulation/SKManipDefterKarti.swift"
PIYASA = APP / "SK/Ekranlar/Manipulation/SKManipPiyasaKarti.swift"
MANIP_KLASORU = APP / "SK/Ekranlar/Manipulation"
SERVIS = APP / "SK/Servis/SKPiyasaServisi.swift"
PARCALAR = APP / "SK/Bilesen/SKPiyasaParcalari.swift"


def oku(p):
    try:
        return p.read_text(encoding="utf-8")
    except FileNotFoundError:
        return None


def blok(metin, imza):
    i = metin.find(imza)
    if i < 0:
        return None
    j = metin.find("{", i)
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j:k + 1]
    return None


def kodsuz(metin):
    return "\n".join(s for s in metin.splitlines() if not s.lstrip().startswith("//"))


def main():
    ihlal = []

    # D1 · makas satırı dolar biçimi
    defter = kodsuz(oku(DEFTER) or "")
    makas = blok(defter, "if let s = d.spread")
    if makas is None:
        ihlal.append("D1 · `SKManipDefterKarti` makas bloğu (`if let s = d.spread`) yok (VAKUM) — SPREAD çizilmiyor.")
    else:
        if not re.search(r"SKPiyasaBicim\.dolarFiyat\(\s*s\s*,\s*dil:", makas):
            ihlal.append("D1 · makas satırı değeri `SKPiyasaBicim.dolarFiyat(s, dil:)` ile basmıyor — Server `spread = ask - bid` DOLAR.")
        for yasak in ("oranYuzde(", "yuzde(", "bps("):
            if yasak in makas:
                ihlal.append(f"D1 · makas satırı `{yasak}` kullanıyor — birim hatası ($0.42 makas yüzde okunur).")

    # D3 / D4 · enum köprüsü
    kucuk = kodsuz(blok(oku(SERVIS) or "", "enum SKEnstrumanDurumu") or "")
    kucuk_case = dict(re.findall(r'case "([A-Z_]+)":\s*return "([a-z]+)"', kucuk))
    if not kucuk_case:
        ihlal.append("D3 · `SKEnstrumanDurumu.kucuk` köprüsü yok (VAKUM) — rozet Server enum'unu okuyamaz.")
    rozet = kodsuz(blok(oku(PARCALAR) or "", "static func rozet(_ durum: String)") or "")
    rozet_case = set(re.findall(r'case "([a-z]+)":', rozet))
    if "default:" not in rozet:
        ihlal.append("D3 · `SKTokenDurum.rozet` default (ON THE CURVE) dalı yok.")
    for buyuk, k in kucuk_case.items():
        if k != "bonding" and k not in rozet_case:
            ihlal.append(f"D3 · köprü `{buyuk}` → `{k}` veriyor ama `SKTokenDurum.rozet`te `case \"{k}\"` yok — rozet ON THE CURVE'e düşer.")

    piyasa = kodsuz(oku(PIYASA) or "")
    if not re.search(r"SKTokenDurumRozeti\(durum:\s*enstruman\.durum\)", piyasa):
        ihlal.append("D4 · `SKManipPiyasaKarti` rozeti `enstruman.durum` (köprü) ile çağırmıyor — Server BÜYÜK enum'u rozete ham girer.")
    for p in sorted(MANIP_KLASORU.glob("*.swift")):
        for n, satir in enumerate(kodsuz(oku(p) or "").splitlines(), 1):
            if re.search(r"\benstruman\.status\b", satir):
                ihlal.append(f"D4 · {p.name}:{n} `enstruman.status` ham okuyor — köprü `enstruman.durum` tek kapı.")

    # D2 / D3 / D5 · Server sözleşmesi
    sunucu = ortak_kok()
    kural = oku(sunucu / "src/features/sk-piyasa/manip-defter.rules.ts")
    servis = oku(sunucu / "src/features/sk-piyasa/manip.service.ts")
    prisma = oku(sunucu / "prisma/schema.prisma")
    launchpad = oku(sunucu / "src/features/sk-piyasa/launchpad.rules.ts")
    if kural is None or servis is None or prisma is None or launchpad is None:
        ihlal.append(f"D2 · ÖLÇÜLEMEDİ: Server manip/prisma/launchpad dosyaları yok ({sunucu.name}).")
    else:
        if not re.search(r"spread:\s*bid != null && ask != null \? ask - bid : null", kural):
            ihlal.append(f"D2 · Server `enIyiFiyatlar` `spread: … ask - bid` (dolar) değil ({sunucu.name}) — birim sözleşmesi değişti, iOS biçimi yeniden ölçülmeli.")
        dto = blok(servis, "interface DefterDto") or ""
        if not re.search(r"\bspread: number \| null", dto):
            ihlal.append(f"D2 · Server `DefterDto.spread: number | null` yok ({sunucu.name}).")
        enum = blok(prisma, "enum SkTokenLaunchDurumu") or ""
        degerler = re.findall(r"^\s*([A-Z_]+)\s*$", enum, re.M)
        if not degerler:
            ihlal.append(f"D3 · Server Prisma `SkTokenLaunchDurumu` okunamadı ({sunucu.name}) — ÖLÇÜLEMEDİ.")
        for v in degerler:
            if v not in kucuk_case:
                ihlal.append(f"D3 · Server enum `{v}` iOS `SKEnstrumanDurumu.kucuk` köprüsünde açık case değil — rozet default'a (ON THE CURVE) düşer.")
        m = re.search(r"export type TokenStatus = ([^\n]+)", launchpad)
        uyeler = re.findall(r"'([a-z]+)'", m.group(1)) if m else []
        if not uyeler:
            ihlal.append(f"D5 · Server `TokenStatus` birliği okunamadı ({sunucu.name}) — ÖLÇÜLEMEDİ.")
        for u in uyeler:
            if u != "bonding" and u not in rozet_case:
                ihlal.append(f"D5 · Server `TokenStatus` '{u}' `SKTokenDurum.rozet`te açık case değil — lansman rozeti ON THE CURVE'e düşer.")

    if ihlal:
        print("🔴 SK MANİP DEFTER NÖBETİ:")
        for x in ihlal:
            print("  " + x)
        print(f"  ({len(ihlal)} ihlal)")
        return 1
    print(f"✅ SK MANİP DEFTER — makas dolar (`dolarFiyat`) · Server spread = ask − bid · enum köprüsü "
          f"{'/'.join(kucuk_case)} → rozet · kart `enstruman.durum` · TokenStatus {len(rozet_case)} case ({sunucu.name}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
