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
       `closeReason`, `MANIP_KAPANIS_SEBEPLERI` ∋ 'trial-ended' + 'legend-lost'
       (Blok 83 `sk-birlesim-7`; kök yoksa ÖLÇÜLEMEDİ).
  M6 · (tur 15, Server Blok 83 KARAR 75 b) taht kaybında sunucu manip
       pozisyonunu `legend-lost` ile kapatır; iOS düz "CLOSED" yazıyordu.
  M8 · (tur 17, Server Blok 87/95) kapanan satırın adı Server m3 anahtarından
       (`sk.m3.piyasa.pozisyon.denemeBitti` · `.klavyeKaybedildi`); terminal
       sebep çözücüsünden türetme (yerel kopya) 🔴; Server'da anahtar yoksa
       ÖLÇÜLEMEDİ (Blok 87 inmemiş kök).
       Sunucunun koyduğu HER sebep (`MANIP_KAPANIS_SEBEPLERI` − manual −
       liquidation) iOS `SKKapanisSebebi`de var ve DTO'nun
       `sunucuSebebi` kümesinde → etiket terminalin çözücüsünden
       (KEYBOARD LOST / KLAVYE KAYBEDİLDİ, terminal geçmişiyle aynı rol).
  M7 · (tur 15, aynı rol: klavye adı) EQUIPPED KEYBOARD kartı
       (`SKKlavyeYuvasi`) adı da kaldıraçtan türetiyordu
       (`gorunenAd(kademe: kademe, arti: 0)` → Paragon +30 "+0"; RN 82'de
       düzeldi). Kotasyon DTO'su Server `quote.keyboard` (`KlavyeOzeti`) taşır;
       kart adı önce kotasyonun, sonra açık pozisyonun özetinden basar,
       kademe de özetten. Özet yoksa (kotasyon yalnız teminat yazılınca gelir,
       terminal kapalı sunucu) ad "—" — kaldıraç hücresiyle aynı dürüst boşluk;
       bant adı + "+0" uydurmadır (kare `karne/birlesim6-tur15/03-klavye`).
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
SERVIS = APP / "SK/Terminal/SKTerminalServisi.swift"
DURUM = APP / "SK/Terminal/SKTerminalDurumu.swift"
YUVA = APP / "SK/Terminal/SKKlavyeYuvasi.swift"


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


# Server manip kapanış sebebi → m3 anahtarı (Server `manip-kapanis-anahtari.test.ts`).
M3_KAPANIS_ANAHTARI = {"trial-ended": "denemeBitti", "legend-lost": "klavyeKaybedildi"}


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
    if not re.search(r"closeReason|sunucuSebebi", kartlar) or not re.search(r"SKKapanisSebebi\.trialEnded|SKIslemSebebi\.metin|sk\.m3\.piyasa\.pozisyon\.denemeBitti", kartlar):
        ihlal.append("M4 · manip kapanan satırı `closeReason` `trial-ended`i terminalin sebep çözücüsüyle adlandırmıyor.")

    kot = blok(oku(SERVIS) or "", "struct SKKotasyonDTO") or ""
    if not re.search(r"\bkeyboard: SKKlavyeOzetiDTO\?", kot):
        ihlal.append("M7 · `SKKotasyonDTO` `keyboard: SKKlavyeOzetiDTO?` taşımıyor — Server `quote.keyboard` düşer.")
    if not re.search(r"\bklavye: SKKlavyeOzetiDTO\?", oku(DURUM) or ""):
        ihlal.append("M7 · `SKTerminalDurumu` kotasyonun klavye özetini (`klavye`) tutmuyor.")
    yuva = kodsuz(oku(YUVA) or "")
    if not yuva:
        ihlal.append("M7 · `SKKlavyeYuvasi.swift` yok (VAKUM).")
    else:
        if not re.search(r"durum\.klavye\b", yuva) or not re.search(r"pozisyon\?\.keyboard\b", yuva):
            ihlal.append("M7 · EQUIPPED KEYBOARD kartı adı kotasyonun (`durum.klavye`) ve pozisyonun (`pozisyon?.keyboard`) özetinden okumuyor.")
        if re.search(r"SKKlavyeMerdiveni\.gorunenAd\(", yuva):
            ihlal.append("M7 · EQUIPPED KEYBOARD kartı adı kaldıraç bandından türetiyor (`gorunenAd(kademe:…, arti: 0)`) — "
                         "özet yokken (teminat yazılmadan, terminal kapalı) Paragon +30 'Standard +0' okunur; özet yoksa ad '—'.")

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

        if not re.search(r"keyboard: klavyeOzeti\(kb\)", oku(sunucu / "src/features/sk-terminal/terminal.service.ts") or ""):
            ihlal.append(f"M7 · Server kotasyonu `keyboard: klavyeOzeti(kb)` dönmüyor ({sunucu.name}).")
        if not re.search(r"MANIP_KAPANIS_SEBEPLERI\s*=\s*\[[^\]]*'legend-lost'", kural):
            ihlal.append(f"M5 · Server `MANIP_KAPANIS_SEBEPLERI` 'legend-lost' taşımıyor ({sunucu.name}) — Blok 83 inmemiş kök.")
        m = re.search(r"MANIP_KAPANIS_SEBEPLERI\s*=\s*\[([^\]]*)\]", kural)
        sebepler = re.findall(r"'([^']+)'", m.group(1)) if m else []
        enum = blok(oku(TERMINAL) or "", "enum SKKapanisSebebi") or ""
        vakalar = dict((v, k) for k, v in re.findall(r"case (\w+) = \"([^\"]+)\"", enum))
        kume = blok(dto, "var sunucuSebebi") or ""
        if not sebepler:
            ihlal.append(f"M6 · VAKUM: Server `MANIP_KAPANIS_SEBEPLERI` okunamadı ({sunucu.name}).")
        for r in sebepler:
            if r in ("manual", "liquidation"):
                continue
            if r not in vakalar:
                ihlal.append(f"M6 · iOS `SKKapanisSebebi` '{r}' sebebini tanımıyor — manip satırı ham kod basar.")
            elif not re.search(rf"\.{vakalar[r]}\b", kume):
                ihlal.append(f"M6 · manip `sunucuSebebi` '{r}' sebebini adlandırmıyor — kapanan satır düz CLOSED okunur (Server sebebi kaybolur).")
        etiket = blok(bilet, "private func kapanisEtiketi") or ""
        etiket_kodu = kodsuz(etiket)
        if "sunucuSebebi" not in etiket_kodu:
            ihlal.append("M6 · `kapanisEtiketi` sunucu sebebini (`sunucuSebebi`) okumuyor.")
        # M8 (tur 17, Server Blok 87/95): kapanan manip satırının adı Server m3
        # anahtarındadır (`piyasa.pozisyon.denemeBitti` · `.klavyeKaybedildi`;
        # Server `tests/sk/manip-kapanis-anahtari.test.ts` eşlemi). iOS adı
        # terminal sebep çözücüsünden türetip büyütüyordu (yerel kopya).
        m3_en = oku(sunucu / "src/content/sk/i18n/en/m3.json")
        m3_tr = oku(sunucu / "src/content/sk/i18n/tr/m3.json")
        if m3_en is None or m3_tr is None:
            ihlal.append(f"M8 · ÖLÇÜLEMEDİ: Server m3.json yok ({sunucu.name}).")
        else:
            for r in sebepler:
                if r in ("manual", "liquidation"):
                    continue
                ad = M3_KAPANIS_ANAHTARI.get(r)
                if ad is None:
                    ihlal.append(f"M8 · Server sebebi '{r}' için m3 anahtar eşlemi yok — yeni sebep, eşlemi yaz.")
                    continue
                if f'"piyasa.pozisyon.{ad}"' not in m3_en or f'"piyasa.pozisyon.{ad}"' not in m3_tr:
                    ihlal.append(f"M8 · Server m3 `piyasa.pozisyon.{ad}` taşımıyor ({sunucu.name}) — Blok 87 inmemiş kök.")
                elif f'"sk.m3.piyasa.pozisyon.{ad}"' not in etiket_kodu:
                    ihlal.append(f"M8 · `kapanisEtiketi` '{r}' adını Server anahtarından (`sk.m3.piyasa.pozisyon.{ad}`) okumuyor.")
            if "SKIslemSebebi.metin" in etiket_kodu:
                ihlal.append("M8 · `kapanisEtiketi` adı terminal sebep çözücüsünden türetiyor (yerel kopya) — Server m3 anahtarı tek kaynak.")

    if ihlal:
        print("🔴 SK MANİP KLAVYE NÖBETİ:")
        for x in ihlal:
            print("  " + x)
        print(f"  ({len(ihlal)} ihlal)")
        return 1
    print(f"✅ SK MANİP KLAVYE — DTO keyboard+closeReason · manip satırı + terminal kartı + EQUIPPED KEYBOARD klavye adı sunucudan · trial-ended + legend-lost adlı · Server sözleşmesi ({sunucu.name}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
