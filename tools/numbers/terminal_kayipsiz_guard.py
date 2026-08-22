#!/usr/bin/env python3
"""
TERMINAL KAYIPSIZ NÖBETİ — takas yüzeyinde likidasyon YOKTUR (2026-08-23, GEREK-0869)

═══ ÇİVİLENEN YASA ══════════════════════════════════════════════════════════
`glossary_naming.md` iki ekranı AYIRIYOR ve kullanıcı bu ayrımı bir kez ELLE
düzeltti (2026-07-24):

  Terminal     = Gold↔item takas PAZARI (Merchant Zone / Caravan / Silkroad).
                 Tab `MainTabView → NewTerminalView()`; `MarketPlaceViewModel`.
                 **Likidasyon/kayıp YOK** — burası ticaret/edinim.
  CryptoMarket = kaldıraçlı TRADING (pozisyon/PnL/**likidasyon**).
                 Tab `MainTabView → CryptoView()`; `PositionsViewModel`.

İhlali şöyle görünür: *"Oyuncu takas ekranında bakiyesinin eridiğini görür;
hiçbir yerde uyarılmamıştır."*

═══ 🔴 DOSYA YOLU KAPSAM DEĞİLDİR — ÖLÇÜLDÜ ═════════════════════════════════
Bu nöbetin ilk tasarımı "`View/Main/Terminal/` altını tara" idi. ÖLÇÜLDÜ ve
YANLIŞ ÇIKTI; bu bölüm bir sonraki denetim aynı tuzağa düşmesin diye duruyor:

  · `View/Main/Terminal/CryptoView.swift` — sözlüğün KENDİ cümlesi:
    *"(Terminal klasöründe olsa da CryptoMarket ekranı)"*. Dosya 13 kod
    isabetiyle pozisyon/PnL taşır ve bu MEŞRUDUR.
  · `NewComponents/Terminal/LongShortSheet/` — kaldıraçlı EMİR sayfası;
    `CryptoView` açar. Klasör Terminal, ekran CryptoMarket.

Yani "Terminal klasöründe likidasyon var" ham bir sayıdır ve YANILTIR
([[feedback-ham-sayi-yaniltir]]). Kapsam SÖZLÜĞÜN ayrımına göre kurulur,
dışlananların her biri GEREKÇESİYLE yazılır ve HER KOŞUDA basılır.

═══ İKİ SÖZLEŞME ════════════════════════════════════════════════════════════
1. 🔴 MEKANİK: kapsam içindeki hiçbir dosya CryptoMarket kayıp mekaniğinin
   sembollerini OKUMAZ (`PositionsViewModel` · `openPositions` ·
   `unrealizedPnl` · `liquidationPrice` · `closePosition` …).
   ⚠ "kayıp"/"loss" KELİMESİ yasak DEĞİLDİR: `NewTerminalView.notifySignalLoss`
   bir AĞ sinyali kaybıdır, para kaybı değil. Kelimeye değil MEKANİĞE bakılır.

2. 🔴 METİN: kapsamdan çağrılan hiçbir yerelleştirme anahtarının EN/TR
   değeri likidasyon sözlüğü taşımaz; kapsam içinde HAM dize olarak da
   geçmez. Oyuncunun GÖRDÜĞÜ şey budur ve kural onun hakkındadır.

═══ VAKUM — KAPI KENDİ KÖRLÜĞÜNÜ ÖNCE SINAR ═════════════════════════════════
"Kapsamda 0 isabet" iki şeyin İKİSİNE de benzer: *baktım ve yok* ile
*hiç bakmadım*. Bu yüzden aynı desen, likidasyonun MEŞRU yaşadığı yerde
(CryptoMarket tanıkları) ateşlemek ZORUNDADIR. Ateşlemiyorsa tarama yola
çıkmamıştır ve çıkış 1'dir.

⚠ KAPSAM (aşırı iddia edilmez): bu kapı İSTEMCİ yüzeyini ölçer. Sunucunun
Terminal işlemlerinde para eritmediğini söylemez.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"

# ── KAPSAM: sözlüğün Terminal tanımı (takas pazarı + merchant zone).
KAPSAM_KOKLERI = (
    "View/Main/Terminal",
    "NewComponents/Terminal",
    "Components/Silkroad",
)
# 🔴 KAPSAM DELİĞİ KAPATILDI (2026-08-23, hasım doğrulama).
#
# Kapsam KLASÖRE çapalanmıştı; oysa bir yüzeyin "Terminal yüzeyi" olması
# nerede YAŞADIĞIYLA değil nerede MOUNT OLDUĞUYLA belirlenir.
# `PulseCollectStrip` `NewComponents/Common/` altında duruyor ama planın kendi
# kararıyla YALNIZ `NewTerminalView`a konuluyor ("LFAPlayView'a BİLEREK
# konmaz; ActivityView'a da konmaz — çifte sayım"). Yani Terminal'in
# ekranında yaşayan, kapsamın dışında kalmış bir yüzeydi: oraya bir kayıp
# mekaniği sızarsa nöbet susardı.
#
# ⚠ Bu bir yama değil, kapsam tanımının düzeltilmesi. Klasör tabanlı kapsam
# her zaman böyle delikler taşır; tekil eklemeler GEREKÇELİ olmak zorundadır.
KAPSAM_TEKIL = (
    "ViewModel/MarketPlaceViewModel.swift",
    "NewComponents/Common/PulseCollectStrip.swift",
)

# ── DIŞLAMA: Terminal KLASÖRÜNDE yaşayan ama CryptoMarket olan yüzeyler.
#    Her satır GEREKÇELİDİR ve her koşuda basılır — sessiz dışlama yok.
DISLAMA = {
    "View/Main/Terminal/CryptoView.swift":
        "sözlük: \"Terminal klasöründe olsa da CryptoMarket ekranı\" (PositionsViewModel)",
    "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift":
        "kaldıraçlı EMİR sayfası — CryptoView açar; takas pazarının parçası değil",
}

# ── CryptoMarket kayıp mekaniğinin SEMBOLLERİ (kelime değil, mekanik).
MEKANIK = (
    "PositionsViewModel",
    "positionsVM",
    "openPositions",
    "unrealizedPnl",
    "realizedPnl",
    "liquidationPrice",
    "liqPrice",
    "closePosition",
    "PositionsCard",
    "PositionsListCore",
    "PnLCelebrationOverlay",
    "marginCall",
)

# ── Likidasyon SÖZLÜĞÜ (EN + TR). Tek anlamlı; yanlış pozitif üretmez.
SOZLUK = re.compile(r"liquidat|likidas|likide|tasfiye|margin call|marj çağrısı", re.I)

# CryptoMarket tanıkları: desen BURADA ateşlemek zorunda.
TANIKLAR = (
    "View/Main/Terminal/CryptoView.swift",
    "ViewModel/PositionsViewModel.swift",
)


def kodu_ayikla(src: str) -> str:
    """Yorumları söker. Bir yorum kodu TAKLİT EDEBİLİR; ayıklamadan sayılmaz."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def tablo_oku(yol: Path) -> dict[str, str]:
    """`"anahtar" = "değer";` → sözlük."""
    if not yol.exists():
        return {}
    d: dict[str, str] = {}
    for m in re.finditer(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;',
                         yol.read_text(encoding="utf-8"), re.M):
        d[m.group(1)] = m.group(2)
    return d


def kapsam_dosyalari() -> list[Path]:
    bulunan: list[Path] = []
    for kok in KAPSAM_KOKLERI:
        d = KAYNAK / kok
        if not d.is_dir():
            continue
        bulunan.extend(sorted(d.rglob("*.swift")))
    for tek in KAPSAM_TEKIL:
        y = KAYNAK / tek
        if y.exists():
            bulunan.append(y)
    return [
        y for y in bulunan
        if str(y.relative_to(KAYNAK)) not in DISLAMA
    ]


def main() -> int:
    # ══ VAKUM 0 — ARAÇ SINAVI ══════════════════════════════════════════════
    if kodu_ayikla("// positionsVM.openPositions").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    if kodu_ayikla('let s = "// değil"').strip() != 'let s = "// değil"':
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı dize içindeki `//`yi kesti.")
        return 1
    if not SOZLUK.search("LİKİDE OLDUN") or SOZLUK.search("Live pricing stalled"):
        print("🔴 DEDEKTÖR KÖR: likidasyon sözlüğü regex'i yanlış eşleşiyor.")
        return 1

    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok.")
        return 1

    # ══ VAKUM 1 — DIŞLANANLAR GERÇEKTEN VAR MI ═════════════════════════════
    # Dışlanan bir dosya taşınırsa dışlama sessizce ANLAMSIZLAŞIR ve o dosya
    # (ya da haleﬁ) kapsama girmeden kaybolur.
    for rel in DISLAMA:
        if not (KAYNAK / rel).exists():
            print(f"🔴 VAKUM: dışlanan `{rel}` artık yok — dışlama listesi bayat.")
            print("   Dosya taşındıysa yeni yolu (ve gerekçesi) yazılmalı.")
            return 1

    # ══ VAKUM 2 — DESEN TANIKTA ATEŞLİYOR MU ═══════════════════════════════
    # Likidasyonun MEŞRU yaşadığı yerde hiç isabet yoksa, kapsamdaki "0"
    # bir ölçüm değil bir SESSİZLİKTİR.
    tanik_isabet = 0
    for rel in TANIKLAR:
        y = KAYNAK / rel
        if not y.exists():
            print(f"🔴 VAKUM: CryptoMarket tanığı `{rel}` yok — desen sınanamıyor.")
            return 1
        kod = kodu_ayikla(y.read_text(encoding="utf-8"))
        tanik_isabet += sum(1 for s in MEKANIK if s in kod)
    if tanik_isabet < 3:
        print(f"🔴 VAKUM: mekanik deseni CryptoMarket tanıklarında yalnız {tanik_isabet} kez")
        print("   ateşledi (beklenen 3+). Semboller yeniden adlandırıldıysa bu kapı")
        print("   artık hiçbir şey ölçmüyor — 'kapsamda 0' bir kanıt değildir.")
        return 1

    # ══ VAKUM 3 — SÖZLÜK TABLOLARDA GERÇEKTEN ARANABİLİYOR MU ══════════════
    en, tr = tablo_oku(EN), tablo_oku(TR)
    if len(en) < 500 or len(tr) < 500:
        print(f"🔴 VAKUM: dil tabloları okunamadı (EN {len(en)} · TR {len(tr)} anahtar).")
        return 1
    tablo_taniklari = [k for k, v in en.items() if SOZLUK.search(v)]
    if not tablo_taniklari:
        print("🔴 VAKUM: EN tablosunda likidasyon sözlüğü HİÇ geçmiyor — arama")
        print("   yöntemi bozuk olabilir (oyunda CryptoMarket metinleri var).")
        return 1

    dosyalar = kapsam_dosyalari()
    if len(dosyalar) < 15:
        print(f"🔴 VAKUM: kapsamda yalnız {len(dosyalar)} dosya — kökler kaymış.")
        return 1

    ihlaller: list[str] = []
    anahtar_sayisi = 0

    # 🔴 SAHTE YEŞİL KAPATILDI (2026-08-23, hasım doğrulama).
    #
    # Desen yalnız `AppLocale.t` ve `LocalizedStringKey` tanıyordu. Doğrulayıcı
    # TEK bir değişiklik yaptı — aynı anahtarı `NSLocalizedString(...)` ile
    # çağırdı — ve kapı **exit 0** verdi. Oyuncunun GÖRDÜĞÜ metin BİREBİR
    # aynıydı; değişen yalnız ÇAĞRI BİÇİMİYDİ. Ve bu bir uydurma kaçış değil,
    # projenin kendi deyimi: depo `NSLocalizedString`i 20 kez kullanıyor.
    #
    # ⚠ VAKUM 4 (`anahtar_sayisi < 20`) bunu GÖREMEZ: eksik olan bir ANAHTAR
    # değil bütün bir çağrı biçimidir — sayı değişmeden kapsam daralır.
    # Bir metin taraması, o metnin YAZILABİLECEĞİ her biçimi tanımalıdır.
    ANAHTAR = re.compile(
        r'(?:AppLocale\.t|LocalizedStringKey|NSLocalizedString)\(\s*"([A-Za-z0-9_.]+)"'
    )
    HAM_DIZE = re.compile(r'"((?:[^"\\\n]|\\.)*)"')

    for yol in dosyalar:
        rel = str(yol.relative_to(KAYNAK))
        kod = kodu_ayikla(yol.read_text(encoding="utf-8"))

        # ── SÖZLEŞME 1 — MEKANİK
        for s in MEKANIK:
            if s in kod:
                ihlaller.append(
                    f"{rel} · CryptoMarket kayıp mekaniği `{s}` okunuyor. Terminal "
                    "takas/edinim yüzeyidir; oyuncu burada bakiyesinin eridiğini görmez."
                )

        # ── SÖZLEŞME 2a — ÇAĞRILAN ANAHTARLARIN METNİ
        for m in ANAHTAR.finditer(kod):
            k = m.group(1)
            anahtar_sayisi += 1
            for dil, tablo in (("EN", en), ("TR", tr)):
                v = tablo.get(k)
                if v and SOZLUK.search(v):
                    ihlaller.append(
                        f"{rel} · `{k}` anahtarının {dil} metni likidasyon sözlüğü "
                        f"taşıyor: \"{v[:70]}\""
                    )

        # ── SÖZLEŞME 2b — HAM DİZE
        for m in HAM_DIZE.finditer(kod):
            ham = m.group(1)
            if SOZLUK.search(ham):
                ihlaller.append(
                    f"{rel} · ham dizede likidasyon sözlüğü: \"{ham[:70]}\""
                )

    # ══ VAKUM 4 — ANAHTAR ÇIKARICI ÇALIŞTI MI ══════════════════════════════
    if anahtar_sayisi < 20:
        print(f"🔴 VAKUM: kapsamda yalnız {anahtar_sayisi} yerelleştirme anahtarı")
        print("   bulundu — çağrı deseni değişmişse metin sözleşmesi ÖLÇÜLMÜYOR.")
        return 1

    if ihlaller:
        print(f"🔴 TERMINAL KAYIPSIZLIK İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ TERMINAL KAYIPSIZ")
    print(f"   · kapsam {len(dosyalar)} dosya · {anahtar_sayisi} yerelleştirme anahtarı")
    print(f"   · mekanik deseni CryptoMarket tanıklarında {tanik_isabet} kez ateşledi")
    print(f"   · EN tablosunda likidasyon metni {len(tablo_taniklari)} anahtar (hiçbiri kapsamdan çağrılmıyor)")
    for rel, neden in DISLAMA.items():
        print(f"   ⓘ dışlandı: {rel}")
        print(f"       └ {neden}")
    print("   ⚠ KAPSAM: istemci yüzeyi. Sunucunun Terminal işlemlerinde para")
    print("     eritmediğini SÖYLEMEZ.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
