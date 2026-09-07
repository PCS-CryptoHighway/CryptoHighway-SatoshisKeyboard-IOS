#!/usr/bin/env python3
"""
MEKANİĞİN ADI: QUANTUM REFORGE — eski varyantlar geri dönemez (T18, 2026-09-07)

═══ HÜKÜM ═══════════════════════════════════════════════════════════════════
The Reader (2026-09-07): **"Onun ismi Quantum Reforge"**

Ölçüm ona getirilmişti (3.14/3.15): aynı mekanik ÜÇ adla anılıyordu —
  · sunucu   : `refinement/` · `POST /refine`
  · oyuncu   : "Forge" (133 anahtar) · "Quantum Forge" (10) · "Refine" (49)
ve İKİ MÜHÜRLÜ KAYNAK ÇELİŞİYORDU (`glossary_naming` "Quantum" ↔ anayasa
"Forge"). Reader üçünü de reddetti ve DÖRDÜNCÜSÜNÜ koydu.

═══ KAPSAM — ÜÇ ŞEY AYRILIR, İKİSİNE DOKUNULMAZ ════════════════════════════
 1. MEKANİĞİN ADI (oyuncunun OKUDUĞU cümle) → **Quantum Reforge** / "reforge"
 2. EŞYA ADLARI (`RefineMaster`, `REFINE FIRE`) → [K] mühürlü, DEĞİŞMEZ:
    bunlar eşyadır, mekanik değil.
 3. ANAHTAR ADLARI (`forge.*`, `errors.refinement.*`) ve cümle-anahtarlar
    (`"Quantum Forge" = "Quantum Reforge"`) → **İÇ KİMLİK**, DEĞİŞMEZ.
    T18/4: oyuncu görmez; toplu yeniden adlandırma oynanan bir şey
    değiştirmez, yalnız risk üretir.

⇒ Bu nöbet DEĞER tarafını denetler. Anahtarın "Forge" demesi serbest;
oyuncuya "Forge" DEMEK yasak.

═══ İKİNCİ ADAY KÜMESİ: HAM SWIFT DİZELERİ (2026-09-07) ════════════════════
🔴 BU BÖLÜM BİR KAÇAKTAN DOĞDU. Nöbet YEŞİL koşuyordu ("5637 değer tarandı")
ama `Onboarding.swift:304` — oyuncunun İLK 60 SANİYESİ — ekrana düpedüz
`Text("Quantum Forge")` basıyordu. Sebep basit ve tanıdık: nöbet YALNIZ iki
`.strings` dosyasını okuyor, ham Swift dizeleri kapsamının DIŞINDAYDI.
Aracın varlığı kapsamı değildir; yeşil, "orada bakmadım"ın da rengidir.

Ölçüldü ve SINIFLANDIRILDI (ham sayı yanıltır): `Quantum Forge` 22 yerde —
  · 10 GÖRÜNÜR (dize içi)  → İHLAL. Onboarding 1 · coachmark/tutorial 4 ·
                              DisclaimerViewModel 4 (EN+TR uyum metni!) …
  · 12 YORUM               → dokunulmaz (mühür oyuncunun GÖRDÜĞÜ addır)
  ·  0 SEMBOL              → dosya/tip adı zaten yeniden adlandırılmaz

⚠ SWIFT TARAFI KASTEN DAR: yalnız `Quantum Forge` / `Quantum Refine` TAM
İFADESİ aranır, `\bforge\w*` gibi bir sezgi DEĞİL. Sebebi bu dosyanın kendi
uyarısıdır: *"yanlış alarm veren nöbet bir hafta içinde kapatılır."* Swift'te
anahtar ("forge.hero"), varlık adı ve tip adı aynı jetonu meşru taşır;
`.strings` tarafında anahtar/değer yapısal olarak ayrılabildiği için geniş
sezgi ORADA güvenlidir, burada değildir. Dar kapsam, 10 kaçağın 10'unu da
yakalar — ölçüldü.

⚠ DÜRÜST SINIR: sözlük tabanlıdır. Yeni bir varyant ("forging" dışında bir
çekim, ya da başka bir dilde) görülürse listeye EKLENİR.

MUTASYON KANITI:
  MQ1 değere "Forge" geri konur       → 🔴
  MQ2 değere "Quantum Forge" konur    → 🔴
  MQ3 değere "refine" konur           → 🔴
  MQ4 dedektör körleştirilir          → 🔴 (vakum)
  MQ5 eşya adı korumasını sınar       → 🟢 KALMALI (RefineMaster ihlal DEĞİL)
  MQ6 bir Swift dizesine "Quantum Forge" konur  → 🔴 (ikinci aday kümesi)
  MQ7 Swift taraması körleştirilir              → 🔴 (vakum)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

# EŞYA ADLARI — [K] mühürlü, mekaniğin adı DEĞİL.
# ⚠ BÜYÜK HARFLİ HÂLLER DE KORUNUR: nöbet ilk koşuda
# "THE REFORGE PATH: REFINE MASTER → KEYBOARD" satırını ihlal saydı —
# oysa "REFINE MASTER" o EŞYANIN adının büyük harflisi. Koruma listesi
# BİÇİMLERİ de kapsamalı; yoksa nöbet yanlış alarm verir ve yanlış alarm
# veren nöbet bir hafta içinde kapatılır.
KORUNAN = [
    "RefineMaster", "Refine Master", "refineMaster",
    "REFINE MASTER", "REFINEMASTER",
    "REFINE FIRE", "RefineFire", "Refine Fire",
]

# Mekaniğin ESKİ adları — oyuncunun okuduğu cümlede geçemez.
ESKI_ADLAR = [
    (r"\bquantum forge\b", "eski ad 'Quantum Forge'"),
    (r"\bforge\w*", "eski ad 'Forge' (mekanik)"),
    (r"\brefine\w*", "sunucunun iç fiili 'refine' oyuncu metnine sızmış"),
    (r"\brefinement\b", "sunucunun iç adı 'refinement' oyuncu metnine sızmış"),
]

YENI_AD = "Quantum Reforge"
KANIT_ORNEGI = '"x" = "Select Item to Forge";'


def deger_of(satir: str):
    """Satırın DEĞER tarafı (anahtar İÇ KİMLİKTİR, denetlenmez)."""
    s = satir.strip()
    if not s or s.startswith(("//", "/*", "*")) or "=" not in s:
        return None
    if '" = "' in s:
        return s.rsplit('" = "', 1)[1]
    return s.split("=", 1)[1]


def ihlal(deger: str):
    temiz = deger
    for k in KORUNAN:
        temiz = temiz.replace(k, "")
    for desen, aciklama in ESKI_ADLAR:
        if re.search(desen, temiz, re.IGNORECASE):
            return aciklama
    return None


# ── İKİNCİ ADAY KÜMESİ: ham Swift dizeleri ─────────────────────────────────
SWIFT_KOK = KOK / "CryptoHighway"
SWIFT_ESKI = re.compile(r"Quantum\s+(?:Forge|Refine)\b")
SWIFT_DIZE = re.compile(r'"(?:[^"\\]|\\.)*"')
# Bilinen-KÖTÜ: düz String başlığı, `Text(entry.title)` ile VERBATİM basılır.
SWIFT_KANIT = '            title: "Quantum Forge",'
# Bilinen-İYİ (KONTROL ÖRNEĞİ): tabloda anahtar + `Text()` sarmalı → çözülür.
SWIFT_KONTROL = '                Text("Quantum Forge")'
# 🔴 KONTROL NUMUNESİ ÜRETİM VERİSİNE BAĞLANAMAZ (2026-09-07 dersi).
# Numune, `"Quantum Forge"`in tabloda ANAHTAR olmasına dayanıyordu. O anahtar
# bugün MEŞRU BİR SEBEPLE yenilendi (anahtarın kendisi emekli addı ve SwiftUI
# ıskada ANAHTARI basar — PK-dil-03) ve numune ÇÜRÜDÜ: kapı, hiçbir şey
# bozulmadığı hâlde kendi öz-sınavında düştü.
# ⇒ Numune artık SENTETİK bir anahtar kümesiyle koşar. Sınadığı şey
#   DEDEKTÖRÜN MANTIĞIDIR ("Text(X) ve X bir anahtar → ihlal değil"),
#   tablonun o gün hangi anahtarı taşıdığı değil. Bir nöbetin öz-sınavı,
#   denetlediği verinin meşru değişimiyle kırılmamalıdır.
SWIFT_KONTROL_ANAHTARI = "Quantum Forge"


def tablo_anahtarlari() -> set:
    """EN tablosunun ANAHTAR kümesi — `Text("X")` çözülür mü sorusunun cevabı."""
    ic = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=', re.M)
    return set(ic.findall(DIZELER[0].read_text(encoding="utf-8")))


def swift_ihlalleri(anahtarlar: set):
    """Yorum OLMAYAN satırlarda oyuncuya VERBATİM ulaşan eski ad var mı."""
    bulgular, taranan = [], 0
    for p in sorted(SWIFT_KOK.rglob("*.swift")):
        for no, satir in enumerate(
                p.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            taranan += 1
            if swift_satir_ihlali(satir, anahtarlar):
                bulgular.append(
                    f"{p.relative_to(SWIFT_KOK)}:{no} — eski ad oyuncuya VERBATİM gidiyor"
                    f"\n      {satir.strip()[:100]}")
    return bulgular, taranan


def swift_satir_ihlali(satir, anahtarlar=None):
    """Bu satırdaki bir dize oyuncuya ESKİ ADI VERBATİM gösteriyor mu?

    🔴 İLK HÂLİM YANLIŞTI ve strings_doctor'u KIRDI. "Dize içinde eski ad
    geçiyorsa ihlal" dedim; oysa SwiftUI'da `Text("Quantum Forge")` argümanı
    bir `LocalizedStringKey`tir ve tabloda `"Quantum Forge" = "Quantum
    Reforge";` SATIRI VARDIR — o site oyuncuya ZATEN doğru adı gösteriyordu.
    Onu "düzeltmek" çözülen anahtarı KIRDI (C9 +1, C10 +3) ve dört yüzey
    çevirisiz kaldı. Dolu alan, doğru değer demek değildir
    ([[feedback_dolu_alan_dogru_deger_degil]]).

    DOĞRU AYRIM — dize oyuncuya VERBATİM mi ulaşıyor:
      · `Text("X")` ve X tabloda ANAHTAR   → çözülür, İHLAL DEĞİL (T18/4)
      · düz `String` (ör. `title: "X"`)     → `Text(entry.title)` çözmez → İHLAL
      · tabloda anahtar OLMAYAN nesir       → İHLAL
    Ölçüldü: TutorialHubView `let title: String` ve `Text(entry.title)` —
    yani kardeş satırların `AppLocale.t(...)` çağırması tesadüf değil, DESEN.
    """
    s = satir.lstrip()
    # Yorum kodu taklit eder — önce ayıkla ([[feedback_yorum_kodu_taklit_eder]]).
    if s.startswith(("//", "///", "*", "/*")):
        return False
    kod = satir.split("//")[0]
    for d in SWIFT_DIZE.findall(kod):
        ic = d[1:-1] if len(d) >= 2 else d
        if not SWIFT_ESKI.search(ic):
            continue
        cozulur = (anahtarlar is not None and ic in anahtarlar
                   and re.search(r"Text\(\s*" + re.escape(d), kod))
        if not cozulur:
            return True
    return False


def main() -> int:
    # VAKUM 1 — dedektör bilinen-kötü örneği yakalıyor mu?
    if ihlal(deger_of(KANIT_ORNEGI) or "") is None:
        print("🔴 VAKUM: dedektör bilinen-kötü örneği YAKALAYAMADI — tarama kör")
        return 1
    # VAKUM 2 — eşya adı koruması ÇALIŞIYOR mu? (yanlış alarm üretmemeli)
    if ihlal('"Your RefineMaster level is too low."') is not None:
        print("🔴 VAKUM: eşya adı koruması ÇALIŞMIYOR — RefineMaster ihlal sayıldı")
        return 1

    # VAKUM 2b — Swift dedektörü bilinen-kötü satırı yakalıyor mu, ve
    # yorumu ihlal SAYMIYOR mu? (iki yön de sınanır: kör de yanlış-alarm da kusur)
    swift_anahtar = tablo_anahtarlari()
    if len(swift_anahtar) < 1000:
        print(f"🔴 VAKUM: tablo anahtarı yalnız {len(swift_anahtar)} — okuma kırık")
        return 1
    if not swift_satir_ihlali(SWIFT_KANIT, swift_anahtar):
        print("🔴 VAKUM: Swift dedektörü bilinen-kötü satırı YAKALAYAMADI")
        return 1
    if swift_satir_ihlali('    // eski ad: Quantum Forge — tarihçe', swift_anahtar):
        print("🔴 VAKUM: Swift dedektörü YORUMU ihlal saydı — yanlış alarm üretir")
        return 1
    # KONTROL ÖRNEĞİ — çözülen anahtar ihlal SAYILMAMALI. Bu satır olmasaydı
    # dedektör "her geçişi yakala"ya geri dönebilir ve dört yüzeyi yeniden
    # çevirisiz bırakırdı (bugün bir kez oldu).
    if swift_satir_ihlali(SWIFT_KONTROL, swift_anahtar | {SWIFT_KONTROL_ANAHTARI}):
        print("🔴 VAKUM: çözülen anahtar (`Text(\"Quantum Forge\")`) ihlal sayıldı — "
              "kapı T18/4'ü çiğniyor ve düzeltmesi çeviriyi KIRAR")
        return 1
    # VE TERSİ: numune, anahtar YOKKEN ihlal SAYILMALI. Bu satır olmasaydı
    # yukarıdaki sınav `swift_satir_ihlali`yi hep-False yapan bir mutasyonla
    # da geçerdi — kontrol numunesi kendi vakumunu da kapatır.
    if not swift_satir_ihlali(SWIFT_KONTROL, set()):
        print("🔴 VAKUM: numune ÇÖZÜLMEYEN hâlde de ihlal sayılmadı — "
              "dedektör hep-YEŞİL, sınav bir şey ölçmüyor")
        return 1

    bulgular = []
    okunan = 0
    yeni_ad_gecti = 0
    for yol in DIZELER:
        if not yol.exists():
            print(f"🔴 DİZE DOSYASI YOK: {yol.name}")
            return 1
        for no, l in enumerate(yol.read_text(encoding="utf-8").split("\n"), 1):
            d = deger_of(l)
            if d is None:
                continue
            okunan += 1
            if YENI_AD.lower() in d.lower():
                yeni_ad_gecti += 1
            a = ihlal(d)
            if a:
                bulgular.append(f"{yol.parent.name}:{no} — {a}\n      {l.strip()[:100]}")

    swift_bulgu, swift_satir = swift_ihlalleri(swift_anahtar)
    if swift_satir < 20000:
        print(f"🔴 VAKUM: yalnız {swift_satir} Swift satırı tarandı — tarama şüpheli")
        return 1
    bulgular.extend(swift_bulgu)

    # VAKUM 3 — gerçekten bir sözlük okuduk mu, ve YENİ AD gerçekten var mı?
    if okunan < 1000:
        print(f"🔴 VAKUM: yalnız {okunan} değer okundu — tarama şüpheli")
        return 1
    if yeni_ad_gecti < 2:
        print(f"🔴 VAKUM: '{YENI_AD}' yalnız {yeni_ad_gecti} kez geçiyor — ad hiç kurulmamış olabilir")
        return 1

    if bulgular:
        print("🔴 MEKANİĞİN ESKİ ADI OYUNCU METNİNDE — %d BULGU" % len(bulgular))
        for b in bulgular[:20]:
            print(f"   · {b}")
        if len(bulgular) > 20:
            print(f"   … ve {len(bulgular) - 20} tane daha")
        print(f"\n   T18 (Reader): \"Onun ismi {YENI_AD}\".")
        print("   Anahtar adları ve EŞYA adları (RefineMaster) bu kuralın DIŞINDADIR.")
        return 1

    # Başarı satırı KAPSAMI da basar: "yeşil" tek başına hangi kümeye
    # bakıldığını söylemez ve tam bu nöbet 10 kaçağı öyle kaçırmıştı.
    print(f"✅ mekaniğin adı tek: {YENI_AD} — {okunan} değer tarandı, ad {yeni_ad_gecti} kez geçiyor")
    print(f"   · ham Swift dizeleri: {swift_satir} satır tarandı, ihlal {len(swift_bulgu)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
