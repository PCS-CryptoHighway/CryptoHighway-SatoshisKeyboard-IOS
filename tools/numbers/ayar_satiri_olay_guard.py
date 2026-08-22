#!/usr/bin/env python3
"""
AYAR SATIRI OLAYI NÖBETİ — ölçülmeyen satır "ölü" SANILIR
(2026-08-22, kalem PK-surec-19)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`Settings.swift` 14 dokunulabilir satır taşıyor ve HİÇBİRİ ölçülmüyor:

    grep -rn "settings_row_tap" CryptoHighway/   → 0 isabet
    grep -rn "AnalyticsManager"  .../Settings/   → 0 isabet

Ölçüm yokken "hangi satır ölü" sorusunun cevabı yok; satır ya sonsuza dek
taşınır ya da TAHMİNLE silinir. Kalemin işi bu hattı kurmak.

═══ 🔴 BU NÖBETİN İŞİ, KALEMİN SAYDIĞI SAYIYI DÜZELTMEKTİR ══════════════════
Kalem *"12 SATIR SINIFLANDIRILDI (ham sayı doğrulandı)"* diyordu ve 12 ad
sayıyordu. Sayım `router.push*` çağrılarını + `Toggle`ları + çıplak `Button`u
topluyordu — yani SATIRI DEĞİL, SATIRIN İÇİNDEKİ ÇAĞRIYI sayıyordu.

Yapısal sayım (aşağıdaki `satir_yuzeyleri`) **14** veriyor. Kalemin listesinde
OLMAYAN iki satır, aksiyonu `router.push*` ÇAĞIRMADIĞI için görünmezdi:

    SettingsSectionRow(title: "Disclaimer")        → disclaimerVM.presentDisclaimerAgain()
    SettingsSectionRow(title: "Check for Updates") → UIApplication.shared.open(itms-apps://…)

Kalemin önerdiği kapı ("push çağrısı + Toggle + Button sayısı == olay sayısı")
12'de YEŞİL yanardı ve bu iki satır ÖLÇÜLMEDEN kalırdı — tam da nöbetin
engellemesi gereken şey. [[feedback-ham-sayi-yaniltir]]: *"kalem 'N tane'
diyorsa N'i ÖNCE sınıflandır."*

═══ 🔴 NEDEN HAT BUGÜN KURULMADI — ZEHİRLİ HAP ══════════════════════════════
Kalemin kanıtı *"Sunucu şeması engel DEĞİL"* diyor ve YALNIZ regex'i gösteriyor.
O kanıt BAYAT. `analytics.route.ts` şemasında regex'in BİR ALT SATIRINDA:

    .regex(/^[a-z][a-z0-9_]*$/, 'event name must be snake_case')
    .refine(isAllowedEvent, { message: 'event name is not in the analytics taxonomy' })

`isAllowedEvent` = `ALLOWED_EVENTS` Set'inde TAM EŞLEŞME. `settings_row_tap`
defterde YOK. Zinciri sonuna kadar ölçtük:

  1. `batchSchema.parse()` TEK gövdeyi doğrular → bir ad kaçaksa
     **50 olayın TAMAMI** `HttpError(400, 'Invalid analytics batch')`.
  2. `APIClient`: `guard (200..<300).contains(http.statusCode) else { throw }`
     → 400 bir `.failure`dır.
  3. `AnalyticsManager.flush()`: `if case .failure { buffer.insert(batch, at: 0) }`
     → zehirli batch kuyruğun ÖNÜNE geri konur, üstelik `persistPending()`
     ile DİSKE yazılır.
  4. Sonraki `flush()` yine `buffer.prefix(50)` alır → aynı batch → yine 400.

Yani Ayarlar'ı bir kez açan oyuncunun TÜM telemetrisi (satın alma dahil:
`purchase_success`, `trade_submit`, `paywall_view`) KALICI olarak ölür ve
uygulama yeniden başlasa da ölü kalır. 400 KALICI bir hatadır; yeniden
denemek onu düzeltmez.

⚠ Bu yüzden SIRA ZORUNLUDUR: ÖNCE sunucu defterine `settings_row_tap`
kaydı + deploy, SONRA iOS yazımı. Ters sıra ölçümü kurmaz, ÖLDÜRÜR —
ve 30 gün sonraki okuma "tüm satırlar ölü" gibi görünür
([[feedback-var-olmak-anlamli-degil]]: veri yokluğu, satırın ölülüğü DEĞİLDİR).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
R0 VAKUM — satır tarayıcısı `settingsContent()` gövdesinde EN AZ 10 satır
   yüzeyi bulmak zorunda. Dosya yeniden yapılandırılıp desen kaçarsa
   "0 satır = 0 ihlal" YEŞİLİ üretilmez. [[feedback-vakum-basari]]
R1 PARİTE — hat kurulmuşsa (≥1 çağrı), `settings_row_tap` çağrı sayısı satır
   yüzeyi sayısına EŞİT olmalı. İki sayı AYRI desenlerden okunur.
R2 ADLANDIRMA — her çağrı `"row": "<snake_case>"` taşır. Adsız olay
   kırılamaz, yani ölçülemez.
R3 TEKİLLİK — iki çağrı aynı `row` adını paylaşamaz. Kopyala-yapıştır bir ad
   tekrar ederse İKİ satır TEK sayıda birleşir ve biri sonsuza dek "canlı"
   görünür.
R4 DEFTER DEVRİ — defter kaydı kontrolü `olay_taksonomi_guard.py` R5'e
   DEVREDİLİR (ikiz kurulmaz). Ama devir ancak devralan AYAKTAYSA geçerlidir:
   o nöbet yoksa ya da içinde `ALLOWED_EVENTS`/`isAllowedEvent` kontrolü
   kalmamışsa BU nöbet kırmızı döner — yoksa devir sessiz bir DELİK olurdu.

═══ NEDEN BUGÜN YEŞİL (VE YEŞİLİ NE DİYOR) ══════════════════════════════════
Bu kapı GÜNÜN DURUMUNA çapalanmaz — *"bugün 0 olay var"* diye yazılmış bir
`toBe(0)` düzeltmeyi CEZALANDIRIRDI. Kapı bir GEREKTİRME çiviler:

    yazılıyorsa → EKSİKSİZ ve ADLI yazılır.

Bugünün durumu (0 çağrı) güvenli durumdur: zehir yok. Ama ✅ satırı bunu
AÇIKÇA söyler ("HAT KURULMADI 0/14") — yeşil, hiçbir zaman "ölçülüyor" diye
okunamaz. Kısmi yazım (14'ün 12'si — kalemin listesi) KIRMIZI döner.

Kendi kendini doğrulama: `--selftest` sentetik kaynaklarla HER kuralın
ateşlendiğini kanıtlar (dedektörün çalıştığını, günün durumunu değil).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
AYARLAR = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Settings" / "Settings.swift"
# Devralan nöbet — defter (ALLOWED_EVENTS) kontrolü ORADA yaşar, burada DEĞİL.
TAKSONOMI_NOBETI = Path(__file__).resolve().parent / "olay_taksonomi_guard.py"

OLAY = "settings_row_tap"

# 🔴 YORUM KODU TAKLİT EDEBİLİR — `kodu_ayikla` yorumları BOŞLUKLA doldurur.
# Settings.swift'in kendi yorumlarında `pushAccountInfo` ve `.onTapGesture`
# geçiyor; ham metinde saymak sayıyı şişirirdi. Ayıklayıcı EMSALDİR, ikizi
# yazılmaz: `olay_taksonomi_guard.kodu_ayikla`.
try:
    from olay_taksonomi_guard import kodu_ayikla  # type: ignore
except Exception as exc:  # pragma: no cover - import kırılırsa sessiz kalmaz
    print(f"🔴 AYAR SATIRI OLAYI: yorum ayıklayıcı alınamadı ({exc}).")
    print("   olay_taksonomi_guard.kodu_ayikla EMSALDİR; ikizi yazılmaz.")
    sys.exit(1)

# Satır YÜZEYLERİ — dokunulabilir her birim. `router.push*` DEĞİL: aksiyonu
# push olmayan satırlar (Disclaimer · Check for Updates) o sayımda kaybolur.
SATIR_DESENLERI: tuple[tuple[str, str], ...] = (
    ("SettingsSectionRow", r"SettingsSectionRow\("),
    ("Toggle", r"Toggle\(isOn:"),
    ("Button", r"Button\s*\{"),
    ("UpgradeBadge", r"UpgradeBadge\("),
)

CAGRI = re.compile(r'track\(\s*"' + OLAY + r'"')
# Çağrının `props` sözlüğündeki `row` değeri.
ROW_DEGERI = re.compile(r'"row"\s*:\s*"([a-z][a-z0-9_]*)"')


def govde(code: str, imza: str) -> str:
    """`imza`dan sonraki ilk `{` ile eşleşen `}` arasını döndürür.

    Konumla ("dosyanın şu satırından sonrası") değil PARANTEZ DENGESİYLE
    çalışır: bileşen `struct`ları yeniden sıralansa da kapsam kaymaz.
    [[feedback-satir-referansi-curur]]
    """
    i = code.find(imza)
    if i < 0:
        return ""
    j = code.find("{", i)
    if j < 0:
        return ""
    derinlik = 0
    for k in range(j, len(code)):
        if code[k] == "{":
            derinlik += 1
        elif code[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return code[j + 1 : k]
    return ""


def satir_yuzeyleri(govde_kodu: str) -> list[tuple[str, int]]:
    return [(ad, len(re.findall(desen, govde_kodu))) for ad, desen in SATIR_DESENLERI]


def denetle(ham: str, taksonomi_ham: str | None) -> tuple[list[str], list[str], int, int]:
    """(ihlaller, notlar, satir_sayisi, cagri_sayisi)"""
    ihlaller: list[str] = []
    notlar: list[str] = []

    code = kodu_ayikla(ham)
    g = govde(code, "func settingsContent()")

    if not g:
        ihlaller.append(
            "`settingsContent()` gövdesi bulunamadı — satır tarayıcısı KÖR. "
            "Bu bir 'ihlal yok' hâli DEĞİL, nöbetin kendi körlüğüdür."
        )
        return ihlaller, notlar, 0, 0

    dagilim = satir_yuzeyleri(g)
    satir = sum(n for _, n in dagilim)

    # ── R0 · VAKUM
    if satir < 10:
        ihlaller.append(
            f"Yalnız {satir} satır yüzeyi bulundu (beklenen ≥10). Desenler "
            "kaçmış ya da dosya yeniden yapılandırılmış olabilir; DÜŞÜK sayı "
            "'temiz' değil KÖR demektir — bu hâlde parite iddiası kurulamaz."
        )
        return ihlaller, notlar, satir, 0

    # Çağrılar TÜM dosyadan sayılır (bileşen içinden de yazılabilir), ama
    # yorumlar ayıklanmış metinden — yorumdaki örnek kod SAYILMAZ.
    cagri = len(CAGRI.findall(code))
    adlar = ROW_DEGERI.findall(code)

    if cagri == 0:
        notlar.append(
            f"HAT KURULMADI — `{OLAY}` hiç yazılmıyor ({satir} satır ölçüsüz). "
            "Bu YEŞİL 'satırlar ölçülüyor' DEMEK DEĞİLDİR."
        )
        notlar.append(
            "ÖNKOŞUL (sıra zorunlu): sunucu `analytics.events.ts` → "
            f"`ALLOWED_EVENTS` defterine `{OLAY}` eklenip DEPLOY edilmeden "
            "iOS yazımı yapılamaz; defterde olmayan ad batch'in TAMAMINI "
            "400'e düşürür ve `flush()` onu kuyruğun önüne geri koyar "
            "(kalıcı telemetri kaybı)."
        )
    else:
        # ── R1 · PARİTE
        if cagri != satir:
            dokum = " + ".join(f"{ad}:{n}" for ad, n in dagilim if n)
            ihlaller.append(
                f"PARİTE KIRIK — {satir} satır yüzeyi ({dokum}) ama "
                f"`{OLAY}` {cagri} kez yazılıyor. Fark = ÖLÇÜLMEYEN satır: "
                "prod'da 0 görünür ve 'ölü' sanılıp silinir."
            )
        # ── R2 · ADLANDIRMA
        if len(adlar) != cagri:
            ihlaller.append(
                f"{cagri} `{OLAY}` çağrısına karşılık {len(adlar)} adet "
                '`"row": "<ad>"` var — adsız olay kırılamaz, yani ölçülemez.'
            )
        # ── R3 · TEKİLLİK
        tekrar = sorted({a for a in adlar if adlar.count(a) > 1})
        for a in tekrar:
            ihlaller.append(
                f'`row: "{a}"` BİRDEN ÇOK çağrıda kullanılıyor — iki satır tek '
                "sayıda birleşir ve biri sonsuza dek 'canlı' görünür."
            )

    # ── R4 · DEFTER DEVRİ (ikiz kurulmaz, ama devir DOĞRULANIR)
    if taksonomi_ham is None:
        ihlaller.append(
            "`olay_taksonomi_guard.py` bulunamadı — defter (ALLOWED_EVENTS) "
            "kontrolü DEVREDİLMİŞTİ; devralan yoksa devir bir DELİKTİR."
        )
    elif not ("ALLOWED_EVENTS" in taksonomi_ham and "isAllowedEvent" in taksonomi_ham):
        ihlaller.append(
            "`olay_taksonomi_guard.py` artık defter kaydını (ALLOWED_EVENTS / "
            "isAllowedEvent) denetlemiyor — bu nöbetin devri boşlukta kaldı. "
            "Kayıtsız bir olay adı 400 üretir ve batch'i kalıcı zehirler."
        )
    else:
        notlar.append(
            "defter kaydı `olay_taksonomi_guard.py` R5'e devredildi (ikiz yok) "
            "— devralan ayakta ve ALLOWED_EVENTS/isAllowedEvent denetliyor."
        )

    return ihlaller, notlar, satir, cagri


# ═══ SENTETİK KENDİNİ-DOĞRULAMA ══════════════════════════════════════════════
# Kapı GÜNÜN DURUMUNU değil DEDEKTÖRÜN ÇALIŞTIĞINI kanıtlar. Aşağıdaki
# kaynaklar UYDURMA; gerçek dosyaya bağlı değiller, bu yüzden Settings.swift
# düzeldiğinde ya da değiştiğinde bu testler kaymaz.

_TAKSONOMI_SAHTE = "ALLOWED_EVENTS isAllowedEvent"


def _sentetik(satir_sayisi: int, cagrilar: list[str]) -> str:
    govde_ic = "".join(f"SettingsSectionRow(title: \"r{i}\")\n" for i in range(satir_sayisi))
    govde_ic += "".join(cagrilar)
    return "func settingsContent() -> some View {\n" + govde_ic + "\n}\n"


def _selftest() -> int:
    iyi_cagri = (
        'AnalyticsManager.shared.track("settings_row_tap", props: ["row": "%s"])\n'
    )
    vakalar: list[tuple[str, str, bool]] = []

    # 1) Hat kurulmamış (bugünkü hâl) → TEMİZ
    vakalar.append(("hat kurulmadı", _sentetik(12, []), False))

    # 2) Tam parite → TEMİZ
    vakalar.append(
        ("tam parite", _sentetik(12, [iyi_cagri % f"r{i}" for i in range(12)]), False)
    )

    # 3) EKSİK yazım (kalemin 12/14 senaryosu) → İHLAL
    vakalar.append(
        ("eksik yazım", _sentetik(14, [iyi_cagri % f"r{i}" for i in range(12)]), True)
    )

    # 4) Adsız çağrı → İHLAL
    adsiz = ['AnalyticsManager.shared.track("settings_row_tap", props: [:])\n']
    vakalar.append(
        (
            "adsız çağrı",
            _sentetik(12, [iyi_cagri % f"r{i}" for i in range(11)] + adsiz),
            True,
        )
    )

    # 5) Tekrar eden ad → İHLAL
    vakalar.append(
        (
            "tekrar eden ad",
            _sentetik(12, [iyi_cagri % f"r{i}" for i in range(11)] + [iyi_cagri % "r0"]),
            True,
        )
    )

    # 6) VAKUM: gövde yok → İHLAL (sessiz yeşil olmamalı)
    vakalar.append(("gövde yok", "struct Bos {}\n", True))

    # 7) VAKUM: satır sayısı düşük → İHLAL
    vakalar.append(("düşük satır", _sentetik(3, []), True))

    # 8) YORUM KODU TAKLİT EDİYOR — yorumdaki çağrı SAYILMAMALI → TEMİZ
    yorumlu = _sentetik(12, []).replace(
        "}", '// AnalyticsManager.shared.track("settings_row_tap", props: ["row": "x"])\n}'
    )
    vakalar.append(("yorumdaki çağrı sayılmaz", yorumlu, False))

    # 9) DEVİR KIRIK: taksonomi nöbeti defteri denetlemiyor → İHLAL
    ozel = ("devir kırık", _sentetik(12, []), True)

    hata = 0
    for ad, kaynak, ihlal_bekleniyor in vakalar:
        ihl, _, _, _ = denetle(kaynak, _TAKSONOMI_SAHTE)
        oldu = bool(ihl)
        if oldu != ihlal_bekleniyor:
            hata += 1
            print(f"   ✕ selftest '{ad}': beklenen ihlal={ihlal_bekleniyor}, olan={oldu}")
            for i in ihl:
                print(f"       {i}")
        else:
            print(f"   ✓ selftest '{ad}'")

    ad, kaynak, ihlal_bekleniyor = ozel
    ihl, _, _, _ = denetle(kaynak, "boş dosya, defter kontrolü YOK")
    if bool(ihl) != ihlal_bekleniyor:
        hata += 1
        print(f"   ✕ selftest '{ad}': devir kırıkken ihlal ÜRETİLMEDİ")
    else:
        print(f"   ✓ selftest '{ad}'")

    ihl, _, _, _ = denetle(kaynak, None)
    if not ihl:
        hata += 1
        print("   ✕ selftest 'devralan yok': ihlal ÜRETİLMEDİ")
    else:
        print("   ✓ selftest 'devralan yok'")

    if hata:
        print(f"🔴 SELFTEST KIRIK: {hata}")
        return 1
    print("✅ SELFTEST TEMİZ — dedektör her kuralda ateşliyor")
    return 0


def main() -> int:
    if "--selftest" in sys.argv:
        return _selftest()

    if not AYARLAR.exists():
        print(f"🔴 AYAR SATIRI OLAYI: kaynak yok — {AYARLAR}")
        print("   Dosyanın YOKLUĞU 'ihlal yok' değildir; nöbet ölçemedi.")
        return 1

    taksonomi_ham = (
        TAKSONOMI_NOBETI.read_text(encoding="utf-8", errors="replace")
        if TAKSONOMI_NOBETI.exists()
        else None
    )

    ihlaller, notlar, satir, cagri = denetle(
        AYARLAR.read_text(encoding="utf-8", errors="replace"), taksonomi_ham
    )

    if ihlaller:
        print(f"🔴 AYAR SATIRI OLAYI KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        for n in notlar:
            print(f"   · {n}")
        return 1

    if cagri == 0:
        print(f"✅ AYAR SATIRI OLAYI: HAT KURULMADI (0/{satir}) — zehir yok")
    else:
        print(f"✅ AYAR SATIRI OLAYI TEMİZ — {cagri}/{satir} satır adlı olayla ölçülüyor")
    for n in notlar:
        print(f"   · {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
