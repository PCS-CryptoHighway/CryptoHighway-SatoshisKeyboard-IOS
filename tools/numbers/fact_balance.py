#!/usr/bin/env python3
"""
FACT-BALANCE NÖBETİ — bakiye asla kısaltılmaz (2026-08-21)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`TrueScale.swift` şunu yazıyor (SAYI POLİTİKASI §7b.2, LEDGER LINE):

    "bakiye · fiyat/kotasyon · PnL · maliyet · kullanıcı girdisi · bakiyeye
     yazılan ödül · dışa aktarılan kayıt · güvenlik · uyarı · borç → hepsi
     FACT'tir; ASLA ölçeklenmez, ASLA gizlenmez, ASLA kısaltılmaz."

Kural YAZILIYDI ama UYGULANMIYORDU: 2026-08-21 ölçümünde bakiye gösteren
YEDİ yerde `formatToShortNumber` çağrılıyordu (HeaderView ×2 · ScoreHeading ×2
· ProfileItem ×2 · Profile ×1). Oyuncu "1.9M Gold" görüyordu; o rakamla bir
şey satın alabilir mi bilemezdi.

⚠ İLK SAYIMIM 5'Tİ, GERÇEK 7 — grep filtresi iki bağlamı kaçırmıştı. Bu
nöbet o yüzden var: elle sayım eksilir, nöbet eksilmez.

═══ NE YAPAR ════════════════════════════════════════════════════════════════
Swift kaynağında `formatToShortNumber(...)` çağrılarını tarar ve argümanı bir
BAKİYE alanına dokunuyorsa (p1xBalance / availableQuantity / goldBalance …)
ihlal sayar. Yorum satırları sökülür — kuralı ANLATAN satır ihlal değildir.

Çıkış kodu: ihlal varsa 1, yoksa 0.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"

# Bakiye taşıyan alan adları — bir `formatToShortNumber` çağrısı bunlardan
# birine dokunuyorsa FACT-BALANCE ihlalidir.
BAKIYE_ALANLARI = (
    "p1xBalance",
    "availableQuantity",
    "goldBalance",
    "balance",
    # 🔴 2026-08-21 — NÖBETİN KENDİ YASASI UYGULANMIYORDU.
    # Bu dosyanın başlığı FACT listesini alıntılıyor: "bakiye · fiyat/kotasyon
    # · **PnL** · maliyet …". Ama tarama listesi yalnız dört BAKİYE adı
    # taşıyordu; PnL hiçbir adıyla aranmıyordu. Sonuç: `ActivityPnl` PnL'i
    # `formatToShortNumber` ile kısaltırken nöbet exit 0 diyordu — yasa ile
    # araç ayrışmıştı ve ayrışmayı hiçbir şey ölçmüyordu.
    # ⚠ Bu, aracın BAŞARISIZLIĞININ başarısıyla aynı şekle sahip olmasının
    # bir başka hâli: "temiz" çıktısı "baktım ve yok" değil, "hiç bakmadım"
    # demekti.
    "pnl",  # pnlUsd · pnlValue · totalPnl · realizedPnl (küçük/büyük harf altta)
    "Pnl",
    "PnL",
    "profit",
    "realized",
    "unrealized",
)

CAGRI = re.compile(r"formatToShortNumber\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)")


def kodu_ayikla(src: str) -> str:
    """Yorumları söker — kuralı ANLATAN satır ihlal sayılmasın."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        # Tırnak içindeki "//" (URL vb.) yorum değildir.
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def tara() -> list[tuple[str, int, str]]:
    ihlaller: list[tuple[str, int, str]] = []
    for yol in KOK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "formatToShortNumber" not in ham:
            continue
        kod = kodu_ayikla(ham)
        # Satır numarasını korumak için satır satır bak.
        for no, satir in enumerate(kod.split("\n"), 1):
            for m in CAGRI.finditer(satir):
                arg = m.group(1)
                if any(a in arg for a in BAKIYE_ALANLARI):
                    ihlaller.append(
                        (str(yol.relative_to(KOK.parent)), no, satir.strip()[:110])
                    )
    return ihlaller


ACTIVITY_PNL = KOK / "NewComponents" / "Activity" / "ActivityPnl.swift"


def pnl_cipi_denetle() -> list[tuple[str, int, str]]:
    """
    🔴 SARMALAYICI KÖR NOKTASI (2026-08-21) — alan adı taraması YETMEZ.

    `ActivityPnl` PnL'i `formatPnlShort(value)` ile kısaltıyordu. Yukarıdaki
    tarama bunu göremezdi çünkü (a) çağrı bir SARMALAYICININ içindeydi ve
    (b) argüman `v` gibi jenerik bir addı — hiçbir bakiye adı geçmiyordu.
    Nöbet "temiz" diyordu; "baktım ve yok" değil, "hiç bakamadım" demekti.

    ⚠ "PARA ADI TAŞIYAN DOSYADA `formatToShortNumber` YASAK" kuralı denendi ve
    ÖLÇÜLDÜ: 7 isabetin 7'si de MEŞRU çıktı —
      · VIP `pointsNeeded`/`lifetime` → kodun kendi yorumu: *"VIP puanı efor
        sayacıdır, para değil"*
      · `streak` (gün) · `peakCombo` (efor) · `members` (kişi sayısı)
      · Wallet milestone → eşikler SABİT ve YUVARLAK
        (`[10_000, 100_000, 1_000_000, 10_000_000, 100_000_000]`) →
        "10K"/"100M" kayıpsız gösterim, bilgi kaybı YOK.
    Yani o kural 7 yanlış alarm üretirdi ve nöbeti gürültüye boğardı.
    Bu ölçüm buraya yazılıyor ki bir sonraki denetim aynı kuralı yeniden
    keşfedip koymaya kalkmasın.

    Kalan doğru koruma HEDEFLİ olanıdır: PnL çipinin sözleşmesini kaynaktan
    çivilemek (emsal: `register_law.py`'nin `apsReadout` mührü).
    """
    if not ACTIVITY_PNL.exists():
        return [(str(ACTIVITY_PNL), 0, "ÖLÇÜLEMEDİ: ActivityPnl.swift yok — 'bakamadım' ≠ 'temiz'")]
    ham = ACTIVITY_PNL.read_text(encoding="utf-8", errors="replace")
    yol = str(ACTIVITY_PNL.relative_to(KOK.parent))
    return pnl_kod_denetle(kodu_ayikla(ham), yol)


def pnl_kod_denetle(kod: str, yol: str) -> list[tuple[str, int, str]]:
    """Saf gövde — dosyadan ayrıldı ki dedektörün KENDİSİ sınanabilsin."""
    bulgular: list[tuple[str, int, str]] = []

    # 🔴 VAKUM: dosya gerçekten okundu mu, sökücü her şeyi yemedi mi?
    if len(kod) < 500 or "PnlValueView" not in kod:
        return [(yol, 0, "🔴 VAKUM: ActivityPnl okunamadı ya da ayrıştırılamadı")]

    # dalga-8 (2026-10-03, h.34 + KARAR 52): tam para biçimi artık sanal $ —
    # `P1XSymbol.dolar(value, dil:)` (÷100, `SKSanalDolar.metin`, 2 hane, kısaltmasız).
    if "P1XSymbol.dolar(value," not in kod:
        bulgular.append(
            (yol, 0, "PnL çipi `P1XSymbol.dolar(value, dil:)` (tam sanal $) basmıyor — §7b.5 FACT listesi PnL'i ADIYLA sayar")
        )
    if "formatToShortNumber" in kod or "formatPnlShort" in kod:
        bulgular.append(
            (yol, 0, "PnL çipinde kısaltma geri geldi (`formatToShortNumber`/`formatPnlShort`)")
        )
    # Taşma çözümü: sayıyı kesmek değil. #470 (TF 2017 son tarama 11, AX1 rol kuralı «kesme yok · küçültme yok ·
    # sığmazsa alt alta»): eski çözüm `minimumScaleFactor(0.5)` idi (görsel ölçek); artık değer DOĞAL eninde
    # (`skSatirSarar(dogalEn: true)`) ve satır `ViewThatFits` ile dizilişini değiştirir (dönemler alt alta).
    if "skSatirSarar(dogalEn: true)" not in kod:
        bulgular.append(
            (yol, 0, "PnL değeri doğal eninde değil (`skSatirSarar(dogalEn: true)` yok) — tam sayı taşarsa kırpılır")
        )
    if "ViewThatFits" not in kod:
        bulgular.append(
            (yol, 0, "PnL satırında `ViewThatFits` yok — sığmayan değer için alt alta diziliş yok (#470)")
        )
    if "minimumScaleFactor" in kod:
        bulgular.append(
            (yol, 0, "PnL çipinde `minimumScaleFactor` geri geldi — AX1'de değer küçülür (#470 rol kuralı: küçültme yok)")
        )
    return bulgular


def main() -> int:
    # 🔴 VAKUM KORUMASI: hiç dosya taranmadıysa "temiz" demek YALANDIR.
    swift_sayisi = sum(
        1
        for y in KOK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    )
    print(f"taranan .swift dosyası: {swift_sayisi}")
    if swift_sayisi < 100:
        print("🔴 VAKUM: beklenenden az dosya tarandı — sonuç güvenilmez.")
        return 1

    # Dedektör kör mü? Üç şey birden sınanır — biri bile kayarsa nöbet
    # sessizce "temiz" demeye başlar ve bu, nöbetin OLMAMASINDAN kötüdür.
    ornek_ihlal = 'let x = formatToShortNumber(wallet.p1xBalance)'
    ornek_kod = kodu_ayikla(ornek_ihlal)
    ornek_yorum = kodu_ayikla('// ' + ornek_ihlal)
    if "formatToShortNumber" not in ornek_kod or "formatToShortNumber" in ornek_yorum:
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — tarama geçersiz.")
        return 1
    # ⚠ BU KONTROL BİR MUTASYON TURUNDAN DOĞDU: `BAKIYE_ALANLARI` listesini
    # boşaltan mutasyon nöbeti YEŞİL bıraktı. Dedektörün "ne aradığı" da
    # doğrulanmalı, yalnız "nasıl baktığı" değil.
    if not any(a in ornek_ihlal for a in BAKIYE_ALANLARI):
        print("🔴 DEDEKTÖR KÖR: BAKIYE_ALANLARI bilinen bir bakiyeyi tanımıyor.")
        return 1
    if not CAGRI.search(ornek_ihlal):
        print("🔴 DEDEKTÖR KÖR: çağrı deseni eşleşmiyor.")
        return 1

    # 🔴 PnL DENETİMİNİN KENDİSİ SINANIR — mutasyon turunun bulgusu.
    # `BAKIYE_ALANLARI`ndan PnL adlarını çıkaran ve PnL çipi denetimini
    # tamamen söken iki mutasyon nöbeti YEŞİL bıraktı: bugün kodda hiç PnL
    # ihlali olmadığı için, denetimin VAR OLUP OLMADIĞINI davranış
    # cevaplayamıyordu. "Var ama koşmuyor" tam bu şekle sahiptir.
    # Aşağıdaki sentinel, dedektörün bilinen-kötü bir gövdede GERÇEKTEN
    # ihlal ürettiğini doğrular.
    # ⚠ Dolgu satırları KOD olmalı, yorum DEĞİL: `kodu_ayikla` yorumu siler ve
    # gövde vakum eşiğinin (500) altına düşer → denetim "okunamadı" der.
    # İlk yazımda dolgu yorum satırıydı ve sentinel'in İYİ örneği yanlış alarm
    # verdi; yani "kötü örnek yakalandı" iddiası da YANLIŞ SEBEPLE geçiyordu.
    dolgu = "        let dolguDegeri = 0\n" * 30
    BAS = "struct X { @ViewBuilder func PnlValueView(value: Double) -> some View {\n" + dolgu
    govde = BAS + "        ViewThatFits(in: .horizontal) { }\n"
    TAM = "        Text(P1XSymbol.dolar(value, dil: AppLocale.paraDili))\n"
    OLCEK = "            .skSatirSarar(dogalEn: true)\n"
    KISA = "        Text(formatToShortNumber(value))\n"

    # ⚠ HER VAKA TEK BİR KURALI İHLAL EDER. İlk yazımda tek bir "kötü örnek"
    # üç kuralı birden ihlal ediyordu; o yüzden herhangi bir kuralı sökmek
    # sentinel'i kırmıyordu — kalan iki kural onu YAKALIYORDU. Gölgelenen
    # kural sınanmamış kuraldır (bu turda marketplace fiyat kapısında da
    # aynı şey çıktı). Vakalar ayrıldı ki her kuralın sökülmesi görünsün.
    vakalar = [
        ("kısaltma serbest kaldı", govde + KISA + TAM + OLCEK + "    } }"),
        ("tam sanal $ yok", govde + "        Text(String(v))\n" + OLCEK + "    } }"),
        ("doğal en yok", govde + TAM + "    } }"),
        ("ViewThatFits yok", BAS + TAM + OLCEK + "    } }"),
        ("minimumScaleFactor geri geldi", govde + TAM + OLCEK + "            .minimumScaleFactor(0.5)\n" + "    } }"),
    ]
    for ad, ornek in vakalar:
        bulgu = pnl_kod_denetle(kodu_ayikla(ornek), "<sentinel>")
        if not bulgu:
            print(f"🔴 DEDEKTÖR KÖR: '{ad}' vakası ihlal ÜRETMEDİ — o kural ölü.")
            return 1
        if any("VAKUM" in b[2] for b in bulgu):
            print(f"🔴 SENTINEL GEÇERSİZ: '{ad}' VAKUM'a takıldı, kural sınanmadı.")
            return 1

    iyi_ornek = govde + TAM + OLCEK + "    } }"
    if pnl_kod_denetle(kodu_ayikla(iyi_ornek), "<sentinel>"):
        print("🔴 DEDEKTÖR AŞIRI HASSAS: doğru gövdeyi ihlal saydı — yanlış alarm üretir.")
        return 1
    # Vakum eşiğinin kendisi de sınanır. ⚠ "bulgu döndü mü" SORMAK YETMEZ:
    # boş gövde diğer kuralları da ihlal ettiği için vakum sökülse bile bulgu
    # döner — eşik gölgelenir ve sınanmamış kalır. Bu yüzden MESAJIN KENDİSİ
    # aranır: "okunamadı" ile "kural ihlali" farklı teşhislerdir ve birini
    # diğerinin arkasına saklamak, nöbetin bakamadığı yeri temiz göstermesidir.
    bos_bulgu = pnl_kod_denetle("", "<sentinel>")
    if not any("VAKUM" in b[2] for b in bos_bulgu):
        print("🔴 DEDEKTÖR KÖR: boş gövde VAKUM olarak işaretlenmedi — okunamayan dosya 'kural ihlali' diye raporlanır.")
        return 1

    ihlaller = tara()
    ihlaller += pnl_cipi_denetle()
    if not ihlaller:
        print("✅ FACT-BALANCE temiz — bakiye hiçbir yerde kısaltılmıyor.")
        return 0

    print(f"\n🔴 FACT-BALANCE İHLALİ: {len(ihlaller)}")
    print("   Kural (TrueScale.swift §7b.2): bakiye ASLA kısaltılmaz.")
    print("   Düzeltme: TrueScale.exact(Int) / TrueScale.exactAmount(String?)\n")
    for dosya, no, satir in ihlaller:
        print(f"   {dosya}:{no}")
        print(f"      {satir}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
