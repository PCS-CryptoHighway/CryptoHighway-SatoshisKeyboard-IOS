#!/usr/bin/env python3
"""
SK KABUK SÖZLEŞMESİ NÖBETİ — beş dünyanın rayı plan §0.3'ün rayı mıdır
(M1-B2, 2026-09-21)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Ray listeleri bir ÇİZİM değil, bir KARARDIR: plan §0.3 "Raylar" maddesi 61 çipi
sırasıyla sayıyor (düzeltme 2026-09-22, denetim #39: eski metin "66" diyordu;
plan ve nöbetin kendi sayımı 61). Böyle bir liste koda girdiğinde iki şey olur ve ikisi de
sessizdir: (1) bir çip bir turda düşer ve kimse fark etmez — ekranda bir düğme
eksiktir, "zaten öyleydi" sanılır; (2) sıra değişir — sıra da kararın parçası,
çünkü rayın ilk çipi o dünyanın KÖKÜDÜR.

Bu nöbet kararı METİN olarak taşır ve `SKDunya.swift`i ona vurur. Kararın
kaynağı burada TEK YERDE yazılıdır; plan değişirse bu tablo değişir ve nöbet
o gün kırmızı yanarak "kod da değişmeli" der.

═══ NEDEN KAYNAK OKUR, DERLEMEZ ══════════════════════════════════════════════
`sk_cekirdek_guard` gibi derleyip koşturmak burada FAZLA olurdu: ölçülen şey bir
davranış değil bir LİSTE. Kaynağı okumak hem ucuz (0,05 sn) hem de tam olarak
sorunun şekli. Ama ham `grep` yetmez — bir çip adı bir YORUMDA da geçebilir,
ve o zaman nöbet olmayan bir şeyi var sayardı ([[feedback_ham_sayi_yaniltir]]).
Bu yüzden tarama `kodu_ayikla()`dan geçer ve sökücü kendi sınavını taşır.

═══ YASALAR ════════════════════════════════════════════════════════════════
  Y1 · RAY — beş dünya × pil tarafı = dokuz ray, çip adları ve SIRASI birebir.
  Y2 · PİL — her dünyanın pil seçenekleri ve anahtarları birebir (h.43 KARAR
       2026-09-21, taslaktaki gibi; tablo ile `SKDunya.pil` birlikte değişir.
       Düzeltme 2026-09-22, denetim #39: eski metin "h.43 açık" diyordu).
  Y3 · TUŞ — kendi tuşunun ikinci kademesi: Pro'da coin döngüsü, ötekilerde
       tepeye çık + yenile (`tepeYenile`). Reader KARARI 2026-09-23 (telefonda
       2.0 (2001) denedikten sonra): *"alt navigatörün HİÇBİR tuşu çekmeceyi
       açmaz."* `SKKendiTusu` enum'unda `cekmece` vakası YOKTUR.
       *Eski (tarihçe):* Reader 2026-09-21 · h.49 — ötekilerde çekmece.
  Y4 · TUŞ DAVRANIŞI — `SKKokKabuk.kendiTusu(_:)` gövdesinde `cekmeceAcik`
       GEÇMEZ; `tepeYenile` dalı dünyanın `tekrarBasis` sayacını artırır ve
       sayaç yığına `skTekrarBasis` ile iner. (Y3 tabloyu, Y4 davranışı okur:
       enum doğru kalıp fonksiyon çekmeceyi yeniden açabilirdi.)
  Y5 · ÇEKMECE ÜST ÇUBUKTAN AÇILIR (eksiltme yasak) — kök `skCekmeceAc`i
       `cekmeceAcik = true` ile yayınlar ve `SKUstBar` bir düğmede onu çağırır.
       Tuştan sökülen yol, çekmecenin kendisini söktürmez.

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Sökücü main()'den ÖNCE elde yazılmış bir parçada iki yönden sınanır: yorumdaki
bir çipi kod sayarsa (sahte yeşil) ve gerçek bir çipi yutarsa (sahte kırmızı)
nöbet KENDİ KENDİNİ düşürür. Ayrıca sökülmüş kaynak 2000 karakterden kısaysa
tarama boşa koşmuştur.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKDunya.swift"
KOK_KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKokKabuk.swift"
UST_BAR = KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKUstBar.swift"

# ── KARAR TABLOSU — plan §0.3 "Raylar" (2026-09-19/20) ────────────────────
# Anahtar: (Swift'teki `static let` adı) → çip adları, SIRASIYLA.
RAYLAR = {
    "rayFun":      ["TERMINAL", "ARCADE", "MANIPULATION", "EVENTS"],
    "rayRanked":   ["TERMINAL", "PVP", "LSA"],
    "rayLessons":  ["TRAIN", "LESSONS", "PATHS", "MASTERCLASS", "TRUE MIND",
                    "TUTORIALS", "PROGRESS"],
    "rayDojo":     ["LFA", "LFA PLAY", "LFA EQUIPMENT", "LFA LASER", "PRACTICE"],
    "rayWorkshop": ["KEYBOARD", "LASER", "FORGE", "QUANTUM REFORGE", "PACKS",
                    "INVENTORY"],
    "rayLegend":   ["LEGEND", "COUNCIL", "VOTE", "HALL OF CHAMPIONS"],
    "raySignals":  ["SIGNAL", "SIGNAL BOARD", "ALERTS"],
    "raySkAi":     ["SK·AI", "LIVE FLOW", "TOKEN REPORT"],
    "rayPro":      ["PRO", "ACTIVITY", "ITEM TERMINAL", "QUANTUM REFORGE",
                    "INVENTORY", "LEADERBOARDS", "WALLET", "STREAK",
                    "DAILY CHALLENGE", "ACHIEVEMENTS", "HIGHWAY PASS",
                    "LIVE EVENTS", "VIP", "ORDERS", "CLASH", "FIGHT ARENA",
                    "MINERIFT", "BTC FALL", "SEFER", "HUNT", "TME",
                    "HONEST PART", "GAMES", "TUTORIALS", "SETTINGS",
                    "NOTIFICATIONS"],
}

# ── PİL TABLOSU — §0.3 (Fun/Ranked KARAR) + §0.4 h.43 (KARAR 2026-09-21, taslaktaki gibi) ──
PILLER = {
    "terminal": [("fun", "FUN"), ("ranked", "RANKED")],
    "train":    [("lessons", "LESSONS"), ("dojo", "DŌJŌ")],
    "keyboard": [("workshop", "WORKSHOP"), ("legend", "LEGEND")],
    "signal":   [("signals", "SIGNALS"), ("ai", "SK·AI")],
    "pro":      [("BTC", "BTC"), ("ETH", "ETH"), ("SOL", "SOL")],
}

ASGARI_KAYNAK = 2000


def kodu_ayikla(metin: str) -> str:
    """Yorumları ve dize DIŞI olmayan her şeyi bırakır; `//`yi bir dizenin
    içinde görürse YORUM SAYMAZ (emsalin körlüğü tam oradaydı)."""
    cikti = []
    i, n = 0, len(metin)
    dizede = False
    blok = 0
    while i < n:
        c = metin[i]
        if dizede:
            cikti.append(c)
            if c == "\\" and i + 1 < n:
                cikti.append(metin[i + 1]); i += 2; continue
            if c == '"':
                dizede = False
            i += 1
            continue
        if blok:
            if metin.startswith("/*", i):
                blok += 1; i += 2; continue
            if metin.startswith("*/", i):
                blok -= 1; i += 2; continue
            if c == "\n":
                cikti.append(c)
            i += 1
            continue
        if metin.startswith("//", i):
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if metin.startswith("/*", i):
            blok = 1; i += 2; continue
        if c == '"':
            dizede = True
            cikti.append(c); i += 1; continue
        cikti.append(c); i += 1
    return "".join(cikti)


def sokucu_sinavi() -> str | None:
    """İki yön: körlük (yorumu kod sayma) ve aşırı sökme (kodu yutma)."""
    ornek = (
        'let a = "TERMINAL"\n'
        '// let b = "HAYALET"\n'
        'let c = "https://x/y" // let d = "HAYALET2"\n'
        '/* let e = "HAYALET3" */\n'
        'let f = "SON"\n'
    )
    cikti = kodu_ayikla(ornek)
    for hayalet in ("HAYALET", "HAYALET2", "HAYALET3"):
        if hayalet in cikti:
            return f"körlük — yorumdaki {hayalet} kod sayıldı"
    for gercek in ("TERMINAL", "https://x/y", "SON"):
        if gercek not in cikti:
            return f"aşırı sökme — gerçek içerik yutuldu: {gercek}"
    return None


def liste_oku(kod: str, ad: str) -> list[str] | None:
    """`static let <ad>: [SKCip] = [ … ]` bloğundaki `ad:` değerlerini sırayla."""
    im = re.search(r"static let " + re.escape(ad) + r"\s*:\s*\[SKCip\]\s*=\s*\[", kod)
    if not im:
        return None
    i = im.end() - 1
    derinlik, j = 0, i
    while j < len(kod):
        if kod[j] == "[":
            derinlik += 1
        elif kod[j] == "]":
            derinlik -= 1
            if derinlik == 0:
                break
        j += 1
    govde = kod[i:j]
    return re.findall(r'ad:\s*"([^"]*)"', govde)


def pil_oku(kod: str) -> dict[str, list[tuple[str, str]]]:
    """`var pil: SKPil` switch'indeki her dalın (anahtar, etiket) çiftleri."""
    im = re.search(r"var pil:\s*SKPil\s*\{", kod)
    if not im:
        return {}
    govde = kod[im.end():]
    son = govde.find("\n    }")
    if son > 0:
        govde = govde[:son]
    bulunan: dict[str, list[tuple[str, str]]] = {}
    dallar = re.split(r"case \.", govde)
    for dal in dallar[1:]:
        ad = dal.split(":", 1)[0].strip()
        ciftler = re.findall(r'anahtar:\s*"([^"]*)",\s*etiket:\s*"([^"]*)"', dal)
        if ciftler:
            bulunan[ad] = ciftler
    return bulunan


def main() -> int:
    sinav = sokucu_sinavi()
    if sinav:
        print(f"🔴 VAKUM — sökücü kendi sınavını geçemedi: {sinav}")
        return 1

    if not KAYNAK.exists():
        print(f"🔴 KAYNAK YOK: {KAYNAK.relative_to(KOK)}")
        return 1

    kod = kodu_ayikla(KAYNAK.read_text(encoding="utf-8"))
    if len(kod) < ASGARI_KAYNAK:
        print(f"🔴 VAKUM — sökülmüş kaynak {len(kod)} karakter "
              f"(< {ASGARI_KAYNAK}); tarama boşa koştu")
        return 1

    hata = []

    # ── Y1 · RAY ─────────────────────────────────────────────────────────
    toplam_cip = 0
    for ad, beklenen in RAYLAR.items():
        bulunan = liste_oku(kod, ad)
        if bulunan is None:
            hata.append(f"Y1 · `{ad}` listesi kaynakta YOK")
            continue
        toplam_cip += len(bulunan)
        if bulunan != beklenen:
            hata.append(f"Y1 · `{ad}` planın rayı değil:\n"
                        f"        plan : {beklenen}\n"
                        f"        kod  : {bulunan}")

    # ── Y2 · PİL ─────────────────────────────────────────────────────────
    piller = pil_oku(kod)
    for dunya, beklenen in PILLER.items():
        bulunan = piller.get(dunya)
        if bulunan is None:
            hata.append(f"Y2 · `{dunya}` pili kaynakta YOK")
        elif bulunan != beklenen:
            hata.append(f"Y2 · `{dunya}` pili tabloyla aynı değil:\n"
                        f"        tablo: {beklenen}\n"
                        f"        kod  : {bulunan}")

    # ── Y3 · TUŞ ─────────────────────────────────────────────────────────
    im = re.search(r"var kendiTusu:\s*SKKendiTusu\s*\{(.*?)\n    \}", kod, re.S)
    if not im:
        hata.append("Y3 · `kendiTusu` kaynakta YOK")
    else:
        govde = im.group(1)
        if ".pro" not in govde or "coinDongusu" not in govde or "tepeYenile" not in govde:
            hata.append("Y3 · kendi tuşu sözleşmesi eksik "
                        "(Pro → coinDongusu, ötekiler → tepeYenile)")
        if "cekmece" in govde:
            hata.append("Y3 · kendi tuşu ÇEKMECE açıyor — Reader KARARI "
                        "2026-09-23: alt navigatörün hiçbir tuşu çekmece açmaz")
    ie = re.search(r"enum SKKendiTusu\s*\{(.*?)\n\}", kod, re.S)
    if not ie:
        hata.append("Y3 · `enum SKKendiTusu` kaynakta YOK")
    else:
        vakalar = re.findall(r"\bcase\s+(\w+)", ie.group(1))
        if sorted(vakalar) != ["coinDongusu", "tepeYenile"]:
            hata.append(f"Y3 · `SKKendiTusu` vakaları {vakalar} — beklenen "
                        "yalnız [tepeYenile, coinDongusu]")

    # ── Y4 · TUŞ DAVRANIŞI (SKKokKabuk) ──────────────────────────────────
    # ── Y5 · ÇEKMECE ÜST ÇUBUKTAN ────────────────────────────────────────
    if not KOK_KABUK.exists() or not UST_BAR.exists():
        hata.append("Y4/Y5 · `SKKokKabuk.swift` ya da `SKUstBar.swift` YOK (vakum)")
    else:
        kk = kodu_ayikla(KOK_KABUK.read_text(encoding="utf-8"))
        fk = re.search(r"private func kendiTusu\(_ d: SKDunya\)\s*\{(.*?)\n    \}", kk, re.S)
        if not fk:
            hata.append("Y4 · `SKKokKabuk.kendiTusu(_:)` kaynakta YOK (vakum)")
        else:
            fg = fk.group(1)
            if "cekmece" in fg.lower():
                hata.append("Y4 · `SKKokKabuk.kendiTusu` çekmeceye dokunuyor — "
                            "tekrar basış çekmece AÇMAZ (Reader 2026-09-23)")
            if not re.search(r"case \.tepeYenile:.*?tekrarBasis\[d, default: 0\] \+= 1", fg, re.S):
                hata.append("Y4 · `tepeYenile` dalı dünyanın `tekrarBasis` sayacını artırmıyor")
            if "popToRoot()" not in fg:
                hata.append("Y4 · birinci kademe (itilmiş ekran → köke dönüş) kayıp")
            if not re.search(r"case \.coinDongusu:.*?proScrollToTopCounter \+= 1.*?proCoinCycleCounter \+= 1", fg, re.S):
                hata.append("Y4 · Pro'nun tepeye + coin döngüsü kayıp")
        if not re.search(r"\.environment\(\\\.skTekrarBasis,\s*tekrar\)", kk):
            hata.append("Y4 · sayaç yığına inmiyor (`.environment(\\.skTekrarBasis, tekrar)` YOK)")
        if not re.search(r"\.environment\(\\\.skCekmeceAc,\s*\{\s*cekmeceAcik = true\s*\}\)", kk):
            hata.append("Y5 · kök `skCekmeceAc`i yayınlamıyor — çekmece üst çubuktan AÇILAMAZ")
        ub = kodu_ayikla(UST_BAR.read_text(encoding="utf-8"))
        if "@Environment(\\.skCekmeceAc) private var cekmeceAc" not in ub \
                or not re.search(r"Button\s*\{[^}]*?cekmeceAc\(\)", ub, re.S):
            hata.append("Y5 · `SKUstBar` çekmece düğmesi YOK — çekmece üst çubuktan AÇILAMAZ")

    if hata:
        print("🔴 SK KABUK SÖZLEŞMESİ — kod plan §0.3 ile aynı şeyi söylemiyor:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1

    print(f"✅ SK KABUK SÖZLEŞMESİ: 9 ray · {toplam_cip} çip · "
          f"{len(PILLER)} pil · kendi tuşu (tepeye+yenile · Pro coin) · "
          f"çekmece üst çubuktan — hepsi plan §0.3 ile birebir")
    print("   ⓘ h.43 KAPANDI (2026-09-21, taslaktaki gibi): tablo ile `SKDunya.pil`")
    print("     BİRLİKTE değişir; tek başına değişirse nöbet kırmızı yanar.")
    print("   ⚠ KAPSAM: bu nöbet LİSTE ölçer, DAVRANIŞ ölçmez. Bir çipin")
    print("     gerçekten gittiği yer `SKYol` ve karne karesinin işidir.")
    return 0


sys.exit(main())
