#!/usr/bin/env python3
"""
ÖLÜ YÜZEY MÜHÜR NÖBETİ — "yalnız kendi #Preview'undan doğan" ekran mühürsüz kalamaz
(2026-08-22, kalem PK-surec-15)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`CryptoMarket.swift` 387 satır. Gövdesi `VStack { Text("MARKET") }`; altındaki
285 satırlık gerçek ekran YORUMDA. Üretimde SIFIR çağrısı var — `CryptoMarket(`
diye geçtiği TEK yer kendi `#Preview` bloğu. `MainFlowRouter.Screen` enum'unda
`market` / `cryptoMarket` diye bir rota YOK (47 case sayıldı). Yani bu yüzey
oyunda hiçbir yoldan doğmuyor.

Dosyanın başlığında ise yalnız şu vardı:
    //  Created by Mahmut Özkan on 3.09.2025.

Kayıt SIFIR. Bu, "bilerek karanlıkta bırakıldı" ile "unutulmuş ölü kod"u AYNI
ŞEKLE sokar ([[feedback_vakum_basari]]). Bir sonraki denetim ya bunu "bug" diye
açar ya silmeye kalkar — ikisi de yanlış ([[feedback_transform_dont_delete]]:
ölü kod SİLİNMEZ, MÜHÜRLENİR).

Emsal ZATEN depoda: kardeş dosya `Market.swift` 2026-08-14'te mühürlendi ve
mühre 2026-08-22'de üçüncü bir diriliş şartı eklendi. Aynı iki dosyadan biri
kayıtlı, öteki çıplaktı.

═══ 🔴 NEDEN AYRI NÖBET — `muhur_envanter_guard.py` BUNU GÖREMEZ ════════════
İKİZ YARATMA yasağı gereği önce kardeş nöbet okundu. İki nöbet FARKLI EKSENDE
ölçüyor ve biri ötekinin kör noktasıdır:

  · `muhur_envanter_guard.py` → EKSEN: `yuzeyler.json`daki 131 SAYILAN yüzey.
    Sorduğu soru: "bildirimi DIŞINDA ADI geçiyor mu?" — `#Preview` içindeki
    çağrı da, başka dosyadaki salt ad geçişi de orada DOĞUM sayılır.
  · Bu nöbet          → EKSEN: koddaki 458 `struct X: View` (envanterin 3,5
    katı). Sorduğu soru: "tek DOĞDUĞU yer KENDİ önizlemesi mi?"

İKİ KÖR NOKTA DA ÖLÇÜLDÜ, iddia edilmedi. `Market` ve `CryptoMarket`
`yuzeyler.json`da HİÇ YOK — kardeş nöbet onlara zaten bakmıyor. Bakmaya
zorlansa da göremezdi; kendi sınıflandırıcısı çağrıldığında:
    siniflandir({'ad': 'CryptoMarket', …}) → ('CANLI', 'dış=3 içKullanım=1')
    siniflandir({'ad': 'Market',       …}) → ('CANLI', 'dış=12 içKullanım=1')
İkisi de üretimde SIFIR kez doğuyor. O "dış" sayılar yorumlardaki ve
`pageName: "CryptoMarket"` gibi dizelerdeki ad geçişleri; "içKullanım=1" ise
tam da kendi `#Preview`u. Yani kardeş nöbet için ölü yüzey CANLI görünür.
Ölçüm: 458 View yüzeyinin 42'si yalnız kendi `#Preview`undan doğuyor.

MÜHÜRÜN TANIMI ÇOĞALTILMADI: `damgali` / `muhur_bloklari` / `kodu_ayikla`
kardeş nöbetten İTHAL edilir. Dört kopya kaçınılmaz olarak dört farklı gerçeğe
ayrışır; "mühür nedir" sorusunun bu depoda TEK cevabı var.

═══ 🔴 HAM SAYI YANILTTI — ÖNCE SINIFLANDIR ═════════════════════════════════
İlk ölçüm çağrıyı `X(` diye aradı ve **51** ölü yüzey saydı. Dokuzu YANLIŞ
alarmdı: SwiftUI'de bir görünüm PARANTEZSİZ de doğar —
    let splash = SplashVideoView { [weak self] in …   ← AppCoordinator, CANLI
Trailing-closure init `X {` biçimindedir. Düzeltilmiş ölçüm: 51 → **42**.
`ilk_iddia_capasi` dersi: sayıyı nöbete çevirmeden önce sınıflandır.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
`CryptoHighway/` altında bildirilen HER `struct X: View` şu üçünden biri olmalı:
  1. CANLI   — bildirimi dışında, KENDİ `#Preview` bloğu DIŞINDA en az bir
               doğum yeri var (`X(` ya da `X {`).
  2. MÜHÜRLÜ — kendi dosyasında, ADINI anan yorum bloğunda `MÜHÜR` + ISO tarih.
  3. KÜTÜKTE — aşağıdaki tarihli borç listesinde kayıtlı.
Üçüne de girmeyen yüzey → çıkış 1, AD AD listelenir.

Kütük BEDAVA DEĞİL ve BAYATLAMAZ: bir kalem canlanır ya da mühürlenirse nöbet
YİNE kırmızı yanar ve "bu satırı sil" der. Muafiyet sessizce yaşayamaz.
(Kardeş nöbetin `BORC` disiplininin aynısı — iki nöbet iki ayrı ahlak kuramaz.)

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ARAC_KOK = Path(__file__).resolve().parent
sys.path.insert(0, str(ARAC_KOK))

# Mühür TANIMI tek yerden gelir — bkz. başlıktaki İKİZ YARATMA notu.
from muhur_envanter_guard import damgali, kodu_ayikla, muhur_bloklari  # noqa: E402

VARSAYILAN_KOK = ARAC_KOK.parents[1] / "CryptoHighway"

# `struct X: View` / `struct X<T>: View` / `private struct X: Equatable, View`
# Miras listesi `{`e ya da satır sonuna kadar okunur; ilk sürüm `([^{]*)$`
# yazıp `re.M` ile koştu ve `struct Market: View {` satırını KAÇIRDI —
# 458 yüzeyin 458'i görünmez oldu, nöbet 0 ihlalle YEŞİL yandı.
YUZEY = re.compile(
    r"^[ \t]*(?:@\w+[ \t]+)*"
    r"(?:(?:public|private|fileprivate|internal|open)[ \t]+)?"
    r"(?:final[ \t]+)?struct[ \t]+([A-Za-z_]\w*)[ \t]*(?:<[^>]*>)?[ \t]*:([^{\n]*)",
    re.M,  # `^` SATIR başı demek. Bayraksız derlenince tüm dosyada tek eşleşme
    # aranır ve 458 yüzeyin 458'i kaybolur — V2 vakum kapısı bunu yakaladı.
)
# Bildirim satırları doğum DEĞİLDİR: `extension CryptoMarket {` bir çağrı değil.
BILDIRIM = re.compile(
    r"^[ \t]*(?:@\w+[ \t]+)*"
    r"(?:(?:public|private|fileprivate|internal|open)[ \t]+)?"
    r"(?:final[ \t]+)?(?:struct|class|enum|extension|protocol|func|typealias)"
    r"[ \t]+([A-Za-z_]\w*)",
    re.M,
)
# Doğum: `X(` VEYA `X {` (trailing-closure init — 9 yanlış alarmın kaynağı).
DOGUM = re.compile(r"\b([A-Za-z_]\w*)[ \t\n]*[({]")

# ── BORÇ KÜTÜĞÜ ──────────────────────────────────────────────────────────────
KUTUK_TARIH = "2026-08-22"
KUTUK_KALEM = "PK-surec-15"
KUTUK_NEDEN = (
    "Bu turun YAZMA KAPSAMI tek dosyaydı: `View/Main/CryptoHighway/CryptoMarket.swift`. "
    "Aynı anda 17 ajan çalışıyordu; kapsam dışındaki bir dosyaya damga yazmak "
    "başkasının yazdığını EZERDİ. O yüzden kalan ölü yüzeyler MÜHÜRLENMEDİ ama "
    "GÖRÜNMEZ de bırakılmadı: aynı ölçümle AD AD buraya geçirildi ve her koşuda "
    "basılırlar. Liste yalnız KÜÇÜLEBİLİR — yeni bir mühürsüz ölü yüzey doğarsa "
    "nöbet kırmızı yanar. Kapsam acildikca kalemler tek tek muhurlenip silinir.\n\n2026-08-25 - YEDI KALEM MUHURLENDI VE SILINDI (Components/Common). Kapsami acan sey bir karar degil bir OLCUMDU: dokunus hissi circiri 167'de takilmisti ve bolge olcumu Common'u en yuksek kaldirac gosterdi - ama kaldirac sorgusu tersini soyledi: 18 bilesenin DOKUZU cagrisizdi ve o dokuz 13 hissiz tetik tasiyordu. Circirin bir kismi borc degil ULASILAMAYAN KODDU. Muhurler o turda yazildi; kutuk kucudu."
)
# Anahtar = View sembolü · değer = KÖK'e göreli dosya yolu.
KUTUK: dict[str, str] = {
    "Coins": "NewComponents/Crypto/Coins.swift",
    "CryptoHighwayHeader": "Components/Auth/CryptoHighwayHeader.swift",
    "CryptoHighwayHome": "View/Main/CryptoHighway/CryptoHighwayHome.swift",
    # Kardeş nöbet `muhur_envanter_guard.py` bunu ZATEN `BORC` kütüğünde tutuyor
    # (aynı gerekçe: `Components/LFAGame/` bu dalganın kapsamı dışında).
    "CryptoMarketEquipSection": "Components/LFAGame/CryptoMarketEquipSection.swift",
    "CustomAsyncImage": "Components/Common/CustomAsyncImage.swift",
    "CustomBorderButton": "Components/Common/CustomButton.swift",
    "CustomTextButton": "NewComponents/Common/CustomTextButton.swift",
    "EmptyPositionsView": "Components/CryptoMarket/Positions/EmptyPositionsView.swift",
    # Faz A ekranları: prod'da bilerek karanlık, flag Reader kararı bekliyor.
    "FightArena": "View/Main/Game/FightArena.swift",
    "Game": "View/Main/Game/Game.swift",
    "LFAModeSelectionView": "View/Main/Game/LFAModeSelectionView.swift",
    "LFASelectionCard": "Components/LFAGame/LFASelectionCard.swift",
    "MenuSectionHeader": "Components/MainTab/SideMenuView.swift",
    "MergeFall": "View/Main/Game/MergeFall.swift",
    "MineRift": "View/Main/Game/MineRift.swift",
    "NewCustomTabBar": "Components/MainTab/CustomTabBar.swift",
    "NewHeader": "NewComponents/Common/NewHeader.swift",
    "PositionActionButton": "Components/CryptoMarket/Positions/PositionsDataRow.swift",
    "PositionsDataRow": "Components/CryptoMarket/Positions/PositionsDataRow.swift",
    "ProView": "View/Main/Pro/ProView.swift",
    "ProSearchView": "View/Main/Pro/ProSearchView.swift",
    "ProTabs": "NewComponents/Terminal/TerminalTabs.swift",
    "RippleEffect": "Components/Signal/LFAButton.swift",
    "StrokeImageTextPicker": "Components/Common/UnderlineSegmentedPicker.swift",
    "TerminalTabs": "NewComponents/Terminal/TerminalTabs.swift",
    "UnderlineSegmentedImagePicker": "Components/Common/UnderlineSegmentedPicker.swift",
    "UnderlineSegmentedPickerWithoutFrame": "Components/Common/UnderlineSegmentedPicker.swift",
}

# Kontrol ölçümü: kesin CANLI olduğu bilinen yüzey (kardeş nöbet de bunu kullanır).
KONTROL_CANLI = "SelectPairSheet"


def onizleme_araliklari(kod: str) -> list[tuple[int, int]]:
    """`#Preview { … }` bloklarının (başlangıç, bitiş) aralıkları.

    Süslü parantez EŞLEŞTİRİLİR, satır sayılmaz: `#Preview` gövdeleri iç içe
    modifier zincirleri taşır ve "ilk `}`ye kadar" saymak bloğu erken keserdi —
    o zaman preview içindeki çağrı KOD sayılır, her ölü yüzey canlı görünürdü.
    Yorumlar bu noktada zaten sökülmüştür, yani yorumdaki `{` sayıma girmez.
    """
    araliklar: list[tuple[int, int]] = []
    for m in re.finditer(r"#Preview\b", kod):
        acilis = kod.find("{", m.end())
        if acilis < 0:
            continue
        derinlik = 0
        for i in range(acilis, len(kod)):
            if kod[i] == "{":
                derinlik += 1
            elif kod[i] == "}":
                derinlik -= 1
                if derinlik == 0:
                    araliklar.append((m.start(), i + 1))
                    break
    return araliklar


class Tarama:
    """Bir kaynak ağacının tek geçişte çıkarılmış ölçümü."""

    def __init__(self, kok: Path) -> None:
        self.kok = kok
        self.ham: dict[Path, str] = {}
        self.kod: dict[Path, str] = {}
        for yol in sorted(kok.rglob("*.swift")):
            if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
                continue
            ham = yol.read_text(encoding="utf-8", errors="replace")
            self.ham[yol] = ham
            self.kod[yol] = kodu_ayikla(ham)

        self.yuzeyler: dict[str, Path] = {}
        for yol, kod in self.kod.items():
            for m in YUZEY.finditer(kod):
                if re.search(r"\bView\b", m.group(2)):
                    self.yuzeyler.setdefault(m.group(1), yol)

        # (sembol, dosya, onizlemede_mi) → adet. Tek geçiş: sembol×dosya
        # döngüsü 458×573 regex koşusuna çıkıyor ve nöbet dakikalarca sürüyordu.
        self.dogumlar: dict[tuple[str, Path, bool], int] = {}
        self.onizlemeli_dosya = 0
        for yol, kod in self.kod.items():
            araliklar = onizleme_araliklari(kod)
            if araliklar:
                self.onizlemeli_dosya += 1
            bildirimler = {m.start(1) for m in BILDIRIM.finditer(kod)}
            for m in DOGUM.finditer(kod):
                if m.start(1) in bildirimler:
                    continue
                onizlemede = any(a <= m.start() < b for a, b in araliklar)
                anahtar = (m.group(1), yol, onizlemede)
                self.dogumlar[anahtar] = self.dogumlar.get(anahtar, 0) + 1

        self._canli_kume = {
            sym
            for (sym, yol, onizlemede) in self.dogumlar
            if not (onizlemede and self.yuzeyler.get(sym) == yol)
        }

    def canli(self, sym: str) -> bool:
        """Kendi `#Preview`i DIŞINDA en az bir doğum yeri var mı?"""
        return sym in self._canli_kume

    def muhur(self, sym: str) -> str | None:
        """Yüzeyin KENDİ dosyasında, ADINI anan tarihli damga."""
        sahip = self.yuzeyler.get(sym)
        if sahip is None:
            return None
        for blok in muhur_bloklari(self.ham[sahip]):
            # Damga bloğu yüzeyin ADINI anmalı — tek mühür, dosyadaki alakasız
            # sembolleri kapatamaz. Kelime sınırı şart: `Market` damgası
            # `CryptoMarket`i kapatmasın.
            if re.search(r"\b" + re.escape(sym) + r"\b", blok):
                return damgali(blok) or "MÜHÜR"
        return None

    def olu_yuzeyler(self) -> list[str]:
        return sorted(s for s in self.yuzeyler if not self.canli(s))


def vakum_kapilari(t: Tarama) -> list[str]:
    """Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olmasın diye.

    Bu nöbetin her bileşeni SESSİZ YEŞİL üretebilir: kaynak ağacı boş okunursa,
    yüzey regex'i tutmazsa, preview bulucu kırılırsa ya da yorum sökücü çalışmazsa
    ihlal sayısı DOĞAL OLARAK sıfır çıkar. Aşağıdaki sondalar o sıfırı reddeder.
    """
    hata: list[str] = []

    # V1 — ağaç gerçekten okundu mu?
    if len(t.ham) < 400:
        hata.append(
            f"kaynak ağacından yalnız {len(t.ham)} .swift okundu (beklenen 400+). "
            f"Yol yanlış olabilir: {t.kok}"
        )
    # V2 — yüzey regex'i tuttu mu? (ilk sürüm burada 0 verdi ve yeşil yandı)
    if len(t.yuzeyler) < 300:
        hata.append(
            f"yalnız {len(t.yuzeyler)} `struct X: View` bulundu (beklenen 300+). "
            "Yüzey regex'i kaymış — sıfır ihlal, sıfır ölçümün kılığıdır."
        )
    # V3 — preview bulucu kırılırsa HİÇBİR yüzey ölü görünmez.
    if t.onizlemeli_dosya < 50:
        hata.append(
            f"yalnız {t.onizlemeli_dosya} dosyada `#Preview` bloğu bulundu (beklenen 50+). "
            "Süslü parantez eşleştirici kırık olabilir."
        )
    # V4 — yorum sökücü İKİ YÖNDE de doğru olmalı. Yorumdaki çağrı doğum
    # DEĞİLDİR (yoksa mühür metninin kendisi yüzeyi canlı gösterir); gerçek
    # kod satırı ise KESİLMEMELİDİR (yoksa her şey ölü görünür).
    if DOGUM.search(kodu_ayikla("// eski: ZZOluSonda()\nlet a = 1")):
        hata.append("YORUM SÖKÜCÜ ÇALIŞMIYOR: yorumdaki `ZZOluSonda()` doğum sayılıyor.")
    if not DOGUM.search(kodu_ayikla("let x = ZZKodSonda() // yorum")):
        hata.append("YORUM SÖKÜCÜ AŞIRI: gerçek kod satırı da siliniyor.")
    # V5 — trailing-closure sondası: `X {` biçimi doğum sayılmazsa 9 canlı
    # yüzey (SplashVideoView dahil) ölü görünür. Bu tam olarak yaşandı.
    if not DOGUM.search("let s = ZZKapanisSonda { 1 }"):
        hata.append(
            "DOĞUM DEDEKTÖRÜ DAR: `X { … }` trailing-closure init'i görmüyor — "
            "canlı yüzeyler ölü listesine düşer."
        )
    # V6 — preview aralığı sondası: iç içe süslü parantezle.
    ornek = "#Preview {\n  ZZ()\n    .frame { 1 }\n}\nlet son = 1\n"
    ar = onizleme_araliklari(ornek)
    if len(ar) != 1 or not (ar[0][0] <= ornek.index("ZZ()") < ar[0][1]):
        hata.append("PREVIEW BULUCU KIRIK: iç içe blok doğru sarılmıyor.")
    if ar and ar[0][1] >= ornek.index("let son"):
        hata.append("PREVIEW BULUCU TAŞIYOR: blok dosyanın geri kalanını yutuyor.")
    # V7 — `all([])` tuzağı: var olmayan sembol ÖLÜ, bilinen yüzey CANLI olmalı.
    if t.canli("ZZHicVarOlmayanYuzey"):
        hata.append("SINIFLANDIRICI KÖR: var olmayan sembol CANLI sayıldı.")
    if KONTROL_CANLI in t.yuzeyler and not t.canli(KONTROL_CANLI):
        hata.append(
            f"KONTROL ÖLÇÜMÜ ÇÖKTÜ: bilinen canlı yüzey `{KONTROL_CANLI}` ölü göründü."
        )
    # V8 — kütük gerekçesiz/tarihsiz olamaz.
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", KUTUK_TARIH):
        hata.append("KÜTÜK tarihsiz — kayıt değil, niyet beyanı.")
    if len(KUTUK_NEDEN) < 60:
        hata.append("KÜTÜK gerekçesiz — gerekçesiz muafiyet kuralı sessizce deler.")

    return hata


def main() -> int:
    ap = argparse.ArgumentParser(description="Ölü yüzey mühür nöbeti")
    ap.add_argument(
        "--kok",
        default=str(VARSAYILAN_KOK),
        help=(
            "Taranacak kaynak kökü. MUTASYON KANITI için var: nöbetin kendi "
            "kurulumunu değil DOSYAYI ölçtüğü, ağacın kopyası bozularak gösterilir "
            "(eşzamanlı ajanların dosyalarına dokunmadan)."
        ),
    )
    ns = ap.parse_args()
    kok = Path(ns.kok)
    if not kok.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {kok} yok — 'bakamadım' ile 'temiz' aynı değildir.")
        return 1

    t = Tarama(kok)

    vakum = vakum_kapilari(t)
    if vakum:
        print(f"🔴 VAKUM KAPISI: {len(vakum)}\n")
        for v in vakum:
            print(f"   ✕ {v}")
        return 1

    olu = t.olu_yuzeyler()
    muhurlu: list[tuple[str, str]] = []
    ciplak: list[str] = []
    for sym in olu:
        damga = t.muhur(sym)
        if damga:
            muhurlu.append((sym, damga))
        else:
            ciplak.append(sym)

    ihlaller: list[str] = []
    ciplak_kume = set(ciplak)
    for sym in ciplak:
        if sym in KUTUK:
            continue
        yol = t.yuzeyler[sym]
        try:
            goreli = yol.relative_to(kok)
        except ValueError:
            goreli = yol
        ihlaller.append(
            f"`{sym}` ({goreli}) YALNIZ kendi `#Preview`undan doğuyor ve KENDİ "
            "dosyasında tarihli damgası yok. Silme "
            "([[feedback_transform_dont_delete]]) — ya çağıranını/rotasını bağla "
            "ya adını anan tarihli bir damga yaz: `// MÜHÜR <YYYY-AA-GG> — …`."
        )

    # Kütük BAYATLAMAZ: çözülen borç silinmek zorunda, yoksa muafiyet ölümsüzleşir
    # ve bir sonraki gerileme o satırın altında SESSİZCE yaşar.
    for sym, goreli in KUTUK.items():
        if sym in ciplak_kume:
            continue
        if sym not in t.yuzeyler:
            ihlaller.append(
                f"KÜTÜK `{sym}` artık bir `struct …: View` değil (beklenen dosya "
                f"{goreli}) — satır BAYAT, sil."
            )
        elif t.canli(sym):
            # 🔴 DİRİLİŞ KONTROL LİSTESİ — 2026-09-15'te ÖDENMİŞ BİR HATADAN
            #    doğdu. O gün `ProView`i diriltip yan menüye kapı açtım; sonra
            #    probe rota tablosunu okurken PRO SEKMESİNİN ZATEN CANLI
            #    olduğunu (kökü `CryptoView`, 996 satır) ve dirilttiğim şeyin
            #    onun DAHA FAKİR bir kopyası olduğunu gördüm. Kapı aynı gün
            #    kapandı.
            #
            #    Eksik olan soru "çağrılıyor mu?" DEĞİLDİ — onu sormuştum ve
            #    hayır cevabını diriliş gerekçesi saymıştım. Eksik olan
            #    İKİNCİ soruydu: **BU İŞİ BAŞKA KİM YAPIYOR?**
            #
            #    ⚠ BU BİR NÖBET OLAMADI, ÖLÇÜLDÜ: bileşen-örtüşmesiyle ikiz
            #      avlayan bir nöbet denendi ve HER eşikte 60–83 aday verdi;
            #      gerçek vaka %62'de, gürültünün ALTINDA kaldı. Ayırt etmeyen
            #      alet süstür, yazılmadı. Kural bu yüzden BURADA, dirilişin
            #      kırmızı yandığı tek yerde duruyor.
            ihlaller.append(
                f"KÜTÜK `{sym}` CANLANDI — satır BAYAT, sil.\n"
                "      ⚠ DİRİLİŞ KONTROL LİSTESİ — üçü de YAZILI cevaplanmadan silme:\n"
                "        ① BU İŞİ BAŞKA KİM YAPIYOR? (sekme tablosu + probe rota\n"
                "           tablosu + benzer adlı canlı yüzeyler okundu mu?)\n"
                "        ② Ekranın BORÇLARI ödendi mi? (sahte veri · ölü tuş ·\n"
                "           sessiz düşüş · yanlış hata dili · ikinci motor)\n"
                "        ③ Ekranın KİMLİĞİ gerçek bir değere mi dayanıyor?\n"
                "           (yazıcısı olmayan bir bayrak üstüne kurulu ekran\n"
                "            diriltilemez — yüzlerinin bir kısmı asla görünmez)"
            )
        else:
            ihlaller.append(
                f"KÜTÜK `{sym}` MÜHÜRLENDİ ({t.muhur(sym)}) — satır BAYAT, sil."
            )

    olcum = (
        f"   (taranan: {len(t.ham)} .swift · {len(t.yuzeyler)} View yüzeyi · "
        f"{t.onizlemeli_dosya} dosyada #Preview | ölü {len(olu)} = "
        f"mühürlü {len(muhurlu)} + çıplak {len(ciplak)} · kütük {len(KUTUK)})"
    )

    if ihlaller:
        print(f"🔴 MÜHÜRSÜZ ÖLÜ YÜZEY: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print(f"\n{olcum}")
        return 1

    print(
        f"✅ ÖLÜ YÜZEY MÜHRÜ TEMİZ — {len(t.yuzeyler)} View yüzeyinin hepsi hesaplı"
    )
    print(olcum)
    for sym, damga in muhurlu:
        print(f"   · MÜHÜRLÜ {sym} — {damga}")
    # Kütük GÖRÜNÜR kalır: sessiz muafiyet, muafiyetin en kötü hâlidir.
    print(f"   · ⚠ KÜTÜK {len(KUTUK)} mühürsüz ölü yüzey ({KUTUK_TARIH}, {KUTUK_KALEM})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
