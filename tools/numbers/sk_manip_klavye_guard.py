#!/usr/bin/env python3
"""
SK MANİP KLAVYE NÖBETİ — manip pozisyonu terminalle aynı klavye kuralı, iOS ucu
(sk-k6-birlesim-6 tur 14, 2026-10-08; Server Blok 73 `sk-manip-klavye`;
KARAR-NOTU-MINT-2026-10-08 iOS (d))

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Server Blok 73 manip pozisyonunun kaldıracını kuşanılmış klavyeden alır,
`PozisyonDto.keyboard` (terminalin `KlavyeOzeti`) ve `closeReason`
(`manual · liquidation · trial-ended`) yollar. iOS ikisini de çözmüyordu:
manip satırı klavye adını basmıyor, deneme bitişinde kapanan pozisyon düz
"CLOSED" görünüyordu (prototip `Manipulation.tsx` "TRIAL ENDED").

Aynı rol, ölçülerek bulundu: terminal pozisyon kartı (`SKPozisyonKarti`)
klavye adını SUNUCUDAN değil KALDIRAÇTAN türetiyordu
(`gorunenAd(kademe: SKAjan.kademe(kaldirac:), arti: 0)`) → Paragon +30
"Paragon +0" okunurdu; `pozisyon.keyboard` çözülüyor ama hiç çizilmiyordu.
Prototip `PositionPanel.tsx`: `keyboard ? displayName(keyboard) : …`.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
  M1 · `SKManipPozisyonDTO` `keyboard: SKKlavyeOzetiDTO?` + `closeReason: String?`.
  M2 · manip açık satırı klavye adını `p.keyboard` özetinden basar; yoksa ad yok.
  M3 · terminal kartı klavye adını `pozisyon.keyboard` özetinden basar; kaldıraçtan
       ad türetmek yasak (uydurma ad).
  M4 · manip kapanan satırı `trial-ended`i terminalin sebep çözücüsüyle adlandırır.
  M5 · Server sözleşmesi: `PozisyonDto.keyboard: KlavyeOzeti | null`,
       `closeReason`, `MANIP_KAPANIS_SEBEPLERI` ∋ 'trial-ended' (kök yoksa ÖLÇÜLEMEDİ).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

APP = KOK / "CryptoHighway"
DTO = APP / "SK/Servis/SKPiyasaServisi.swift"
BILET = APP / "SK/Ekranlar/Manipulation/SKManipBileti.swift"
TERMINAL = APP / "SK/Terminal/SKPozisyonPaneli.swift"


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

    dto = blok(oku(DTO) or "", "struct SKManipPozisyonDTO") or ""
    if not re.search(r"\bkeyboard: SKKlavyeOzetiDTO\?", dto):
        ihlal.append("M1 · `SKManipPozisyonDTO` `keyboard: SKKlavyeOzetiDTO?` taşımıyor — Server `PozisyonDto.keyboard` düşer.")
    if not re.search(r"\bcloseReason: String\?", dto):
        ihlal.append("M1 · `SKManipPozisyonDTO` `closeReason: String?` taşımıyor — `trial-ended` kapanışı görünmez.")

    bilet = oku(BILET) or ""
    satir = kodsuz(blok(bilet, "private struct SKManipPozisyonSatiri") or "")
    if not re.search(r"p\.keyboard\b", satir) or ".name" not in satir:
        ihlal.append("M2 · manip açık satırı klavye adını `p.keyboard` özetinden basmıyor.")
    if "SKAjan.kademe(kaldirac" in satir or "gorunenAd(" in satir:
        ihlal.append("M2 · manip satırı klavye adını kaldıraçtan TÜRETİYOR (uydurma ad).")

    kart = kodsuz(blok(oku(TERMINAL) or "", "private func baslik(_ m: SKPozisyonIsareti?)") or "")
    if not kart:
        ihlal.append("M3 · `SKPozisyonKarti.baslik` bulunamadı (VAKUM).")
    else:
        if not re.search(r"pozisyon\.keyboard\b", kart):
            ihlal.append("M3 · terminal kartı klavye adını `pozisyon.keyboard` özetinden basmıyor.")
        if re.search(r"gorunenAd\(\s*kademe:\s*SKAjan\.kademe\(kaldirac", kart):
            ihlal.append("M3 · terminal kartı klavye adını KALDIRAÇTAN türetiyor (`gorunenAd(kademe: SKAjan.kademe(kaldirac:…), arti: 0)`) — Paragon +30 '+0' okunur.")

    kartlar = kodsuz(blok(bilet, "struct SKManipPozisyonlarKarti") or "")
    if not re.search(r"closeReason", kartlar) or not re.search(r"SKKapanisSebebi\.trialEnded|SKIslemSebebi\.metin", kartlar):
        ihlal.append("M4 · manip kapanan satırı `closeReason` `trial-ended`i terminalin sebep çözücüsüyle adlandırmıyor.")

    sunucu = ortak_kok()
    servis = oku(sunucu / "src/features/sk-piyasa/manip.service.ts")
    kural = oku(sunucu / "src/features/sk-piyasa/manip-market.rules.ts")
    if servis is None or kural is None:
        ihlal.append(f"M5 · ÖLÇÜLEMEDİ: Server manip dosyaları yok ({sunucu.name}).")
    else:
        dtos = blok(servis, "interface PozisyonDto") or ""
        if not re.search(r"\bkeyboard: KlavyeOzeti \| null", dtos):
            ihlal.append(f"M5 · Server `PozisyonDto.keyboard: KlavyeOzeti | null` yok ({sunucu.name}) — Blok 73 inmemiş kök.")
        if not re.search(r"\bcloseReason:", dtos):
            ihlal.append(f"M5 · Server `PozisyonDto.closeReason` yok ({sunucu.name}).")
        if not re.search(r"MANIP_KAPANIS_SEBEPLERI\s*=\s*\[[^\]]*'trial-ended'", kural):
            ihlal.append(f"M5 · Server `MANIP_KAPANIS_SEBEPLERI` 'trial-ended' taşımıyor ({sunucu.name}).")

    if ihlal:
        print("🔴 SK MANİP KLAVYE NÖBETİ:")
        for x in ihlal:
            print("  " + x)
        print(f"  ({len(ihlal)} ihlal)")
        return 1
    print(f"✅ SK MANİP KLAVYE — DTO keyboard+closeReason · manip satırı + terminal kartı klavye adı sunucudan · trial-ended adlı · Server sözleşmesi ({sunucu.name}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
