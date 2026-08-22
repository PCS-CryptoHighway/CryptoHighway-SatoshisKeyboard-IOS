#!/usr/bin/env python3
"""
MÜHÜR SÖZLÜĞÜ NÖBETİ — aynı ekranda mühür hem "var" hem "yok" olamaz
(2026-08-21, envanter [107])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`SEALED` bu oyunda ÜÇ ayrı anlamda kullanılıyor ve ikisi birbirinin TERSİ
(ölçüldü: 18 anahtar + 3 Swift literali):

  A · MÜHÜR = KAZANILDI, ARTIK KALICI
     `identity.claim.sealed` ("The board carries this name from now on")
     `activity.dailyReturn.sealed` ("Sealed for today — gate reopens at …")

  B · MÜHÜR = HENÜZ AÇILMADI (kapı)
     `menu.sealed` · `events.sealed` · `caravan.sealed` · `vip.sealed` ·
     `guest.entry.disabledBody` · `Text("SEALED")`
     Kelime BİLİNÇLİ: `SideMenuView` yorumu *"'SOON' zımni vaatti — mühür
     bugünün gerçeği"*.

  C · MÜHÜRSÜZ = HENÜZ YOK
     `ZeroLaw.unsealed` · `a11y.rank.zero` ("No rank yet, unsealed")

🔴 CANLI ÇAKIŞMA (bulundu ve düzeltildi): `OrderHubView` hem
`ZeroLaw.rank()` → "UNSEALED" hem *"the week is almost sealed"* basıyordu.
Oyuncu aynı ekranda mührü hem YOKLUK hem TAMAMLANMA olarak okuyordu.
O dize "the week closes soon" oldu.

⚠ B KOVASI DEĞİŞTİRİLMEDİ: ana planın sözlük kararı yazılı — *"'Sealed'
çift anlamı kayıt altında, KOD DEĞİŞMEZ."* Bu nöbet o kararı silmez;
EKSİĞİNİ kapatır: karar A ve B'yi kabul etmişti, C ile A'nın çakışması
hiç ele alınmamıştı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `ZeroLaw.rank()`/`unsealed` KULLANAN bir yüzey, aynı dosyada A-kovası
   ("sealed" = tamamlandı) metni BASAMAZ.
2. 🔴 Üç kovanın tanımı `ZeroLaw.swift`te YAZILI kalır (silinirse bir
   sonraki geliştirici dördüncü bir anlam ekler).
3. B kovasının `SEALED` etiketleri korunur — karar gereği.

═══ EK BÖLÜM (2026-08-22, kalem PK-doktrin-31): REJECTED-BY-DESIGN KÜTÜĞÜ ═══
🔴 KAPATILAN KUSUR — "mühür vardı ama KAPI yoktu".
`Components/Identity/SetCompletionHost.swift` içinde 2026-08-12 tarihli,
gerekçeli bir REJECTED-BY-DESIGN bloğu duruyordu: bir denetim "5/5 töreni
SAHİPLİKTEN tetikleniyor, kuşanmadan değil → yalan" demişti; iddia sunucu
kodu (`leaderboard.service.ts` → `IDENTITY_SETS` / `set.codes.every(...)`)
ile ÇÜRÜTÜLDÜ ve karar KALICI yazıldı.

NASIL GÖRÜNÜYORDU: ölçüldü — `grep -rn 'SetCompletionHost' tools/` TEK
isabet veriyordu, o da `tools/i18n/strings_doctor.py` içinde alakasız bir
yorum; `grep -rni 'REJECTED' tools/` yalnız `register_law.py`nin apsReadout
mührünü buluyordu. Yani bu karar SADECE bir kod yorumuydu. Yorum silinirse
ya da tetikleyici sessizce `kuşanma`ya kayarsa HİÇBİR ARAÇ kırmızıya dönmez;
bir sonraki denetim aynı kalemi ÜÇÜNCÜ kez açar ve bir tur daha harcar.
Kararın "kazandığı" hâl ile "unutulduğu" hâl AYNI ŞEKLE sahipti
([[feedback_vakum_basari]]).

NİYE BU ÇÖZÜM: İKİ ŞEY birden korunmalı, biri yetmez —
  (a) MÜHÜR YORUMUNUN VARLIĞI → denetimin kalemi yeniden açmasını keser,
  (b) DAVRANIŞIN KENDİSİ      → tören SAHİPLİKTEN tetiklenir, kuşanmadan
                                değil; unvan DEPOLANMAZ, gerçeğe bakar.
Yalnız (a) korunursa yorum durur ama tetikleyici kayabilir; yalnız (b)
korunursa kalem yine açılır. Bu yüzden nöbet ikisini de ölçer ve ÇİFT
MUTASYONA duyarlıdır.

Çapa SATIR DEĞİL SEMBOLDÜR ([[feedback_satir_referansi_curur]]): `REJECTED-
BY-DESIGN` literali + `.isComplete(in: userVM.userItems)` çağrısı + tanımın
sahiplik türevi (`quantity > 0` … `codes.allSatisfy`).

⚠ AYRI `reports/` DİZİNİ AÇILMADI: iOS deposunda böyle bir dizin yok ve boş
bir dizin hiçbir nöbete bağlanamaz — kütük nöbetin İÇİNDE (`REJECTED_KALEMLER`)
yaşar, çünkü yalnız orada KIRMIZIYA dönebilir.
⚠ İKİZ YAZILMADI: `apsReadout` mührünü `tools/numbers/register_law.py` zaten
UÇTAN UCA ölçüyor (hem "REJECTED" literali hem `Text("\\(liveAPS)")` rakamı).
O kayıt burada DEVREDİLMİŞ olarak durur; içeriği YENİDEN ölçülmez, yalnız
bekçisinin hâlâ diskte olduğu doğrulanır — iki kütük kaçınılmaz olarak iki
farklı gerçeğe ayrışırdı.

4. 🔴 `REJECTED_KALEMLER` kütüğü BOŞALAMAZ ve sahipli kaydı sıfırlanamaz
   (`all([])` tuzağı: boş kütük "ihlal yok" gibi görünür).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ZEROLAW = KAYNAK / "Extensions&Enums" / "ZeroLaw.swift"
SETCOMPLETION = KAYNAK / "Components" / "Identity" / "SetCompletionHost.swift"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"

# ── REJECTED-BY-DESIGN kütüğünün dedektörleri (SEMBOL çapaları) ──────────────
# TOPLAMA ekseni: tören sahipliğe bakar. `userVM.userItems` = sunucudan gelen
# GERÇEK envanter; unvan buradan TÜRETİLİR, ayrı bir alanda DEPOLANMAZ.
SAHIPLIK_CAGRISI = re.compile(r"\.isComplete\(\s*in:\s*userVM\.userItems\s*\)")
# `isComplete` TANIMI da sahiplikten türemeli — çağrı yerinde bırakılıp tanım
# içi kuşanmaya çevrilirse çağrı çapası tek başına YEŞİL kalırdı.
SAHIPLIK_TUREVI = re.compile(r"quantity\s*>\s*0")
SAHIPLIK_TAMLIGI = re.compile(r"codes\.allSatisfy")
# KUŞANMA ekseni: bu tetikleyicilerin İÇİNDE görünmemeli. Ek koşul olarak
# eklenen (`&& equipped…`) bir mutasyon, literal çapayı kırmadan davranışı
# kaydırırdı — bu yüzden "gerekli" kadar "yasak" da ölçülür.
KUSANMA_EKSENI = re.compile(r"\b(?:un)?equip|\bworn\b|\bactiveLine\b", re.I)

# ═══ REJECTED-BY-DESIGN KÜTÜĞÜ ═══════════════════════════════════════════════
# Bir denetim iddiası ÇÜRÜTÜLDÜĞÜNDE karar koda yorum olarak yazılıyordu ve
# orada YALNIZ KALIYORDU. Kütük tek kanonik listedir: her kayıt DOSYA + SEMBOL
# taşır, SATIR NUMARASI TAŞIMAZ (satır sessizce kayar).
#
# `sahip` alanı ikiz üretmeyi engeller:
#   · "muhur_sozlugu_guard" → kaydı BU nöbet uçtan uca ölçer.
#   · başka bir yol         → kaydı O nöbet ölçer; burada yalnız bekçinin
#                             diskte durduğu doğrulanır (içerik ÇİFTLENMEZ).
REJECTED_KALEMLER: tuple[dict, ...] = (
    {
        "kalem": "SetCompletionHost · 5/5 set töreni TOPLAMADAN (sahiplik) doğar",
        "sahip": "muhur_sozlugu_guard",
        "dosya": SETCOMPLETION,
        # (a) MÜHRÜN VARLIĞI — denetim kalemi üçüncü kez açılmasın.
        "muhurler": (
            "REJECTED-BY-DESIGN",
            "Unvan kazanılır, satılamaz",
        ),
        # (b) DAVRANIŞIN KENDİSİ — mühür neyi savunuyorsa o hâlâ doğru olmalı.
        "kapsamlar": (
            {
                "fonksiyon": "tryPresent",
                "gerekli": ((SAHIPLIK_CAGRISI, "set.isComplete(in: userVM.userItems)"),),
                "yasak": ((KUSANMA_EKSENI, "kuşanma (equip/worn/activeLine) ekseni"),),
            },
            {
                "fonksiyon": "isComplete",
                "gerekli": (
                    (SAHIPLIK_TUREVI, "quantity > 0 → sahiplik kümesi"),
                    (SAHIPLIK_TAMLIGI, "codes.allSatisfy → 5/5 tamlığı"),
                ),
                "yasak": ((KUSANMA_EKSENI, "kuşanma (equip/worn/activeLine) ekseni"),),
            },
        ),
        "gerekce": (
            "İddia: 'kuşanmamış oyuncu tören görüyor → yalan'. ÇÜRÜTÜLDÜ: sunucu "
            "da unvanı sahiplikle veriyor (leaderboard.service.ts `IDENTITY_SETS` / "
            "`set.codes.every(...)`). TOPLAMA → unvan + tören; KUŞANMA → atmosfer. "
            "İki eksen ayrıdır."
        ),
    },
    {
        "kalem": "apsReadout · canlı APS rakamı R0 MUTE edilmez",
        "sahip": "tools/numbers/register_law.py",
        "gerekce": (
            "Envanter [418] rakamın susturulmasını istedi; REJECTED — 'canlı bir "
            "göstergedir, sayıyı silmek göstergeyi bozuk gibi gösterirdi'. Bekçisi "
            "ayrı nöbette; burada YALNIZ kayıt + bekçinin varlığı doğrulanır."
        ),
    },
)

# A kovası — "mühür = kazanıldı/tamamlandı" anlamı taşıyan anahtarlar.
A_KOVASI = (
    "identity.claim.sealed",
    "activity.dailyReturn.sealed",
)

# C kovası — "mühürsüz = henüz yok" üreten çağrılar.
C_CAGRI = re.compile(r"ZeroLaw\.(rank|rankVoice|unsealed)\b")


def kodu_ayikla(src: str) -> str:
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


def dize(dosya: Path, anahtar: str) -> str | None:
    d = re.compile(r'^"' + re.escape(anahtar) + r'" = "((?:[^"\\]|\\.)*)";$', re.M)
    m = d.search(dosya.read_text(encoding="utf-8"))
    return m.group(1) if m else None


def fonksiyon_govdesi(kod: str, ad: str) -> str | None:
    """Adı verilen Swift fonksiyonunun GÖVDESİ (süslü parantez eşlemeli).

    Neden dosyanın tamamına bakmıyoruz: `kuşanma` kelimesi dosyanın başka bir
    yerinde meşru olarak geçebilir (mühür yorumunun kendisi 'KUŞANMA (equip)'
    diyor). Yasak-eksen ölçümü TETİKLEYİCİNİN İÇİNE hapsedilmezse ya kör olur
    ya da yalancı kırmızı üretir. Dosya-geneli arama burada YANLIŞ ÖLÇÜMDÜR.
    """
    m = re.search(r"func\s+" + re.escape(ad) + r"\s*\(", kod)
    if not m:
        return None
    i = kod.find("{", m.end())
    if i < 0:
        return None
    derinlik = 0
    for j in range(i, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i + 1 : j]
    return None


def rejected_kutugu_ihlalleri() -> list[str]:
    """REJECTED-BY-DESIGN kütüğünü ölçer: (a) mühür duruyor mu, (b) mührün
    savunduğu davranış hâlâ doğru mu. İkisi de gerekli — biri yeterli değil."""
    ihlaller: list[str] = []

    # ── 🔴 VAKUM 1: kütük BOŞSA "ihlal yok" bir YALANDIR (`all([])` tuzağı).
    sahipli = [k for k in REJECTED_KALEMLER if k["sahip"] == "muhur_sozlugu_guard"]
    devredilen = [k for k in REJECTED_KALEMLER if k["sahip"] != "muhur_sozlugu_guard"]
    if not REJECTED_KALEMLER:
        return ["🔴 VAKUM: REJECTED kütüğü BOŞ — 'ihlal yok' burada iyi haber değildir."]
    if not sahipli:
        return [
            "🔴 VAKUM: kütükte bu nöbetin ÖLÇTÜĞÜ tek kayıt kalmamış "
            f"({len(REJECTED_KALEMLER)} kayıt, 0'ı sahipli) — kütük küçülmüş."
        ]

    # ── 🔴 VAKUM 2: dedektörler gerçekten görüyor mu? Hem POZİTİF hem MUTASYON
    # örneğiyle sınanır; yalnız pozitife bakan bir öz-test körlüğü gizler.
    ornek_dogru = "where !shown(set) && set.isComplete(in: userVM.userItems) {"
    ornek_mutasyon = "where !shown(set) && userVM.equippedItems.contains(set.rawValue) {"
    if not SAHIPLIK_CAGRISI.search(ornek_dogru) or SAHIPLIK_CAGRISI.search(ornek_mutasyon):
        return ["🔴 DEDEKTÖR KÖR: sahiplik çağrısı deseni doğru/mutant örneği ayırt edemiyor."]
    if not KUSANMA_EKSENI.search(ornek_mutasyon) or KUSANMA_EKSENI.search(ornek_dogru):
        return ["🔴 DEDEKTÖR KÖR: kuşanma ekseni deseni doğru/mutant örneği ayırt edemiyor."]

    for kayit in sahipli:
        yol: Path = kayit["dosya"]
        if not yol.exists():
            ihlaller.append(
                f"ÖLÇÜLEMEDİ: `{yol.name}` yok — kütükteki '{kayit['kalem']}' kaydı "
                "bakılamadı; 'bakamadım' ile 'temiz' aynı değildir."
            )
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        rel = yol.relative_to(IOS_KOK)

        # (a) MÜHRÜN VARLIĞI — yorum olduğu için HAM metinde aranır.
        for muhur in kayit["muhurler"]:
            if muhur not in ham:
                ihlaller.append(
                    f"{rel}: REJECTED mührü `{muhur}` SİLİNMİŞ. O blok bir denetim "
                    f"iddiasının çürütüldüğü KALICI karardır — {kayit['gerekce']}"
                )

        # (b) DAVRANIŞIN KENDİSİ — yorumlar ayıklanmış KOD üzerinde.
        kod = kodu_ayikla(ham)
        for kapsam in kayit["kapsamlar"]:
            govde = fonksiyon_govdesi(kod, kapsam["fonksiyon"])
            if govde is None:
                ihlaller.append(
                    f"{rel}: `{kapsam['fonksiyon']}` fonksiyonu bulunamadı — mührün "
                    "savunduğu davranış ölçülemedi (yeniden adlandırıldıysa kütük "
                    "de güncellenmeliydi)."
                )
                continue
            for desen, ad in kapsam["gerekli"]:
                if not desen.search(govde):
                    ihlaller.append(
                        f"{rel} · `{kapsam['fonksiyon']}`: SEMBOL `{ad}` kayboldu. "
                        "Mühür 'tören TOPLAMADAN (sahiplik) doğar' diyor; bu sembol "
                        "gidince mühür duruyor ama SAVUNDUĞU ŞEY gitmiş olur."
                    )
            for desen, ad in kapsam["yasak"]:
                m = desen.search(govde)
                if m:
                    ihlaller.append(
                        f"{rel} · `{kapsam['fonksiyon']}`: {ad} sızmış (`{m.group(0)}`). "
                        "İki eksen ayrıdır: TOPLAMA → unvan + tören, KUŞANMA → atmosfer. "
                        "Tetikleyiciyi kuşanmaya bağlamak REJECTED edilmiş iddiadır."
                    )

    # ── Devredilen kayıtlar: içerik ÇİFTLENMEZ, bekçinin varlığı ölçülür.
    for kayit in devredilen:
        bekci = IOS_KOK / str(kayit["sahip"])
        if not bekci.exists():
            ihlaller.append(
                f"'{kayit['kalem']}' kaydının bekçisi `{kayit['sahip']}` diskte YOK — "
                "kütük kaydı duruyor ama onu kırmızıya çevirecek nöbet kalmamış."
            )

    return ihlaller


def main() -> int:
    for y in (ZEROLAW, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    zl_ham = ZEROLAW.read_text(encoding="utf-8")
    ihlaller: list[str] = []

    # ── 🔴 VAKUM: dedektör gerçekten çalışıyor mu?
    if not C_CAGRI.search("let x = ZeroLaw.rank(3)"):
        print("🔴 DEDEKTÖR KÖR: C-kovası deseni eşleşmiyor.")
        return 1
    if "unsealed" not in zl_ham:
        print("🔴 VAKUM: ZeroLaw okunamadı.")
        return 1

    # ── 2. Üç kovanın tanımı YAZILI kalmalı
    for kova in ("A · MÜHÜR = KAZANILDI", "B · MÜHÜR = HENÜZ AÇILMADI", "C · MÜHÜRSÜZ = HENÜZ YOK"):
        if kova not in zl_ham:
            ihlaller.append(
                f"`ZeroLaw.swift`te mühür sözlüğünün '{kova[:14]}…' kovası silinmiş — "
                "yazılı olmayan ayrım, dördüncü bir anlamın kapısıdır."
            )

    # ── 1. 🔴 A ve C AYNI DOSYADA BULUŞAMAZ
    # A-kovası metinlerinin İÇERİĞİNİ ara (anahtar adı değil): bir yüzey
    # anahtarı kullanmadan aynı cümleyi literal de basabilir.
    a_metin = [t for t in (dize(EN, k + ".title") or dize(EN, k) for k in A_KOVASI) if t]
    for yol in KAYNAK.rglob("*.swift"):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "ZeroLaw" not in ham:
            continue
        kod = kodu_ayikla(ham)
        if not C_CAGRI.search(kod):
            continue
        # Bu yüzey C kovasını kullanıyor. A kovasına dokunuyor mu?
        capraz = [k for k in A_KOVASI if k in kod]
        # Ve "sealed" kelimesini TAMAMLANMA anlamında basan literal:
        if re.search(r'"[^"]*\balmost sealed\b[^"]*"', kod, re.I):
            capraz.append("literal:'almost sealed'")
        if re.search(r'"[^"]*\bsealed for\b[^"]*"', kod, re.I):
            capraz.append("literal:'sealed for …'")
        if capraz:
            ihlaller.append(
                f"{yol.relative_to(IOS_KOK)}: aynı yüzey hem C kovasını "
                f"(`ZeroLaw.rank`/`unsealed` → 'henüz YOK') hem A kovasını "
                f"({', '.join(capraz)} → 'mühürlendi/TAMAMLANDI') basıyor. "
                "Oyuncu mührü aynı ekranda iki zıt anlamda okur."
            )

    # ── 3. B kovası korunuyor mu (karar gereği)
    for anahtar in ("menu.sealed.title", "events.sealed.title", "vip.sealed.body"):
        if dize(EN, anahtar) is None:
            ihlaller.append(
                f"B kovası anahtarı `{anahtar}` kaybolmuş — ana planın 'kod değişmez' "
                "kararı ihlal ediliyor (mühür=kapı anlamı bilinçli seçildi)."
            )

    # ── EK: düzeltilen dize geri gelmesin
    gap = dize(EN, "orderhub.gap.ahead") or ""
    if re.search(r"almost sealed", gap, re.I):
        ihlaller.append(
            "`orderhub.gap.ahead` yine 'almost sealed' diyor — o ekran "
            "`ZeroLaw.rank()` ile 'UNSEALED' de basıyor (canlı çakışma)."
        )
    gap_tr = dize(TR, "orderhub.gap.ahead") or ""
    if re.search(r"mühürlen", gap_tr, re.I):
        ihlaller.append("`orderhub.gap.ahead` TR ikizi yine 'mühürlendi' diyor.")

    # ── 4. REJECTED-BY-DESIGN kütüğü (mühür + savunduğu davranış)
    ihlaller.extend(rejected_kutugu_ihlalleri())

    if ihlaller:
        print(f"🔴 MÜHÜR SÖZLÜĞÜ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    sahipli = sum(1 for k in REJECTED_KALEMLER if k["sahip"] == "muhur_sozlugu_guard")
    print("✅ MÜHÜR SÖZLÜĞÜ TEMİZ")
    print("   · üç kova ZeroLaw'da yazılı")
    print("   · hiçbir yüzey A (tamamlandı) ile C (henüz yok) kovasını birlikte basmıyor")
    print("   · B kovası (mühür=kapı) korunuyor — 'kod değişmez' kararı gereği")
    # 🔴 Kütüğün DOLU olduğu AYRICA basılır: boş bir kütükle koşan nöbet de
    # "temiz" derdi; sayı basılmadan bu iki hâl ayırt edilemez.
    print(
        f"   · REJECTED kütüğü: {len(REJECTED_KALEMLER)} kayıt "
        f"({sahipli} tanesi bu nöbetin ölçümünde, kalanı devredilmiş bekçilerde)"
    )
    for kayit in REJECTED_KALEMLER:
        nerede = "burada" if kayit["sahip"] == "muhur_sozlugu_guard" else kayit["sahip"]
        print(f"       – {kayit['kalem']}  [{nerede}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
