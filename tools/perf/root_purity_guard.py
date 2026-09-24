#!/usr/bin/env python3
"""
KÖK SAFLIĞI NÖBETİ — AttributeGraph donma deseni KÖKTE YASAK
(2026-08-22, PK-teknik-11)

═══ KAPATILAN KUSUR — YAŞANMIŞ, SİMÜLATÖRDE GÖRÜNMEZ ════════════════════════
2026-07-15, build 71-78. Coachmark motorunun ilk tasarımı `Anchor<CGRect>` +
`.overlayPreferenceValue` idi: overlay içeriği preference'ı SENKRON okuyordu.
GERÇEK CİHAZDA (iOS 26.5.1, iPhone Air) bu kombinasyon kalıcı bir
AttributeGraph döngüsü doğurdu ("cycle detected" ×2 sabit attribute).
Sonuç kabul dosyasına şöyle geçti: *"Select Pair açılmıyor"* — TabView
içindeki herhangi bir ekran gövdesine reaktif bir modifier (`.sheet` /
`.onChange` zinciri) eklendiği anda o ekran aynı update transaction'a katılıp
SONSUZA DEK donuyordu. Simülatör aynı grafı TOLERE EDİYORDU.

Yani kusurun şekli şuydu: derleme geçer, testler yeşildir, simülatör açılır,
CİHAZ DONAR. Bu, bir kapının kapatabileceği en pahalı kusur sınıfıdır
([[feedback_vakum_basari]] — aracın başarısızlığı başarısıyla aynı şekle sahip).

Bugünkü GÜVENLİ mimari (kanıt: CoachmarkEngine.swift SEMBOL
`CoachmarkAnchorKey` başlığı + MainTabView.swift SEMBOL `CoachmarkBridge`):
GeometryReader → global CGRect preference → MainTabView'da **ASENKRON**
`.onPreferenceChange` → koordinatörde yayınsız saklama. Overlay içeriği
preference'a senkron bağlı değildir; döngü yapısal olarak oluşamaz.

Bu nöbet o mimariyi ÇİVİLER. Aynı satırlar `TraumaShake.swift` başlığında da
"GÜVENLİ MİMARİ" gerekçesi olarak anılır — yani karar tek dosyanın değil,
deponun kararıdır.

═══ 🔴 BU NÖBET HAM SAYARSA İLK KOŞUDA SAHTE KIRMIZI DOĞAR ══════════════════
Ölçüldü: `grep -c 'overlayPreferenceValue\\|anchorPreference'` MainTabView'da
2, depo genelinde 5 isabet döndürür — ve **5'inin 5'i de YORUMDUR** (yasağı
ANLATAN doktrin yorumları). Gerçek çağrı sayısı SIFIR.

Yorum sökmeyen bir kapı doğduğu gün kırmızı yanar, "çok hassas" denip
gevşetilir ve ölür. [[feedback_ham_sayi_yaniltir]] — kalem "N tane" diyorsa
N'i ÖNCE sınıflandır. Bir yorum kodu TAKLİT EDEBİLİR.

Bu yüzden tarama `kodu_ayikla()`dan geçer. Sökücü emsalden alındı
(41 nöbette aynı ad) ama TEK YERDE düzeltildi ve nedeni şudur: emsal, satırda
`//` bir dize literalinin İÇİNDE geçtiğinde (örn. `"https://…"`) satırın
TAMAMINI kod sayar — o satırın SONUNDAKİ gerçek yorum da kod olur. Yani
emsalin körlüğü SAHTE KIRMIZI yönündedir. Buradaki sökücü dize durumunu
karakter karakter izler; üç-tırnaklı çok satırlı literalleri ve iç içe `/* /* */ */`
blokları dahil.

═══ NEDEN SİLEREK DÜZELTİLEMEZ ══════════════════════════════════════════════
Yasağı yeşile boyamanın en ucuz yolu coachmark tesisatını TAMAMEN SÖKMEKTİR:
`.onPreferenceChange(CoachmarkAnchorKey.self)` gider, nöbet yeşil yanar,
tutorial turu hiç açılmaz. [[feedback_transform_dont_delete]]. O yüzden nöbet
İKİ şeyi birden ister: yasak desen YOK **ve** güvenli ikamesi DURUYOR.

═══ VAKUM ÇAPASI SENTETİKTİR, GÜNÜN DURUMU DEĞİL ════════════════════════════
"Bugün MainTabView'da 2 yorum-isabeti var" bir çapa DEĞİLDİR: o yorumlar
yarın silinirse çapa sessizce kopar. Sökücü, main()'den ÖNCE ELDE YAZILMIŞ
bir Swift parçasında sınanır ve İKİ YÖNÜ birden ölçülür:
  · KÖRLÜK   — yorumdaki çağrıyı kod sayarsa (sahte kırmızı) → nöbet düşer
  · AŞIRI SÖKME — gerçek çağrıyı ya da dize içeriğini yutarsa (sahte yeşil,
    çok daha tehlikelisi) → nöbet düşer
Ayrıca sökülmüş kök gövde kökün eşiğinden kısaysa tarama boşa koşmuştur
(eşikler `KOKLER` tablosunda, kök başına).

⚠ İKİZ DEĞİL: `tools/numbers/kok_gozlem_guard.py` (PK-teknik-02) AYNI dosyayı
okur ama BAŞKA bir gerçeği ölçer — kökteki her `@EnvironmentObject`un en az
bir property OKUMASI olup olmadığını. O nöbet, "kökte en fazla N abonelik
olsun" biçiminde HAM SAYI kapısının yanıltıcı olduğunu gerekçesinde açıkça
yazar. Bu nöbet bu yüzden abonelik SAYMAZ; yalnız donma DESENİNİ yasaklar.

═══ ÜÇ KÖK, TEK KURAL (bulgu #54, 2026-09-22) ═══════════════════════════════
Bu nöbet doğduğunda uygulamanın TEK kökü vardı: `MainTabView`. M1-B2 ile iki
kök daha doğdu — `SKKabukKapisi` (hangi kabuğun kurulacağına karar veren
kapı, TabView'ın ÜSTÜNDE) ve `SKKokKabuk` (SK'nin beş dünyalı TabView'ı).
Nöbet tek yola bakmaya devam etseydi SK kökü yasak desenin `Anchor<` yarısına
ve kök-düzeyi hükme hiç girmezdi (depo ratchet'i yalnız iki jetonu tarar):
yeni kökte donma deseni doğsa nöbet YEŞİL kalırdı. Artık `KOKLER` listesindeki
HER kök aynı yasağı taşır ve her kökün sökülmüş GÖVDE boyu basılır.
  · kök dosyası yoksa                     → 🔴 VAKUM
  · `struct <Kök>: View {` bulunamazsa     → 🔴 ÖLÇEMEDİM
  · gövde kökün kendi eşiğinden kısaysa    → 🔴 ÖLÇEMEDİM
Eşikler bugünkü boyun yaklaşık yarısıdır: "küçüldü" değil "sökücü/dilim
boşa koştu" demek içindir. Güvenli ikame (`CoachmarkAnchorKey` köprüsü)
yalnız `MainTabView`da istenir: SK kökünde coachmark host'u BUGÜN YOK ve bu
`SKKokKabuk.swift` başlığında "BEDELİ YAZILI" diye kayıtlı (M1-E kararı).

Çıkış kodu: ihlal ya da ölçememe varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = IOS_KOK / "CryptoHighway"

# ── KÖK LİSTESİ (bulgu #54) ──────────────────────────────────────────────
# (struct adı, dosya, sökülmüş struct gövdesi için asgari karakter, ikame şart mı)
# Ölçüm günü (2026-09-22) sökülmüş gövde: MainTabView 50.7k · SKKokKabuk 5.3k ·
# SKKabukKapisi 0.6k karakter. MainTabView eşiği nöbetin doğuş eşiği (2000);
# SK eşikleri bugünkü boyun ~%40-50'si. Eşik bir KALİTE çıtası değil, "dilim
# boşa koştu" alarmıdır.
KOKLER = (
    ("MainTabView", SWIFT_KOK / "View" / "MainTabView.swift", 2000, True),
    ("SKKokKabuk", SWIFT_KOK / "SK" / "Kabuk" / "SKKokKabuk.swift", 2000, False),
    ("SKKabukKapisi", SWIFT_KOK / "SK" / "Kabuk" / "SKKabukKapisi.swift", 300, False),
    # Dördüncü kök (M1-C): uyanış, `MainTabView`den ÖNCE kurulan ikinci kök.
    # Ölçüm günü (2026-09-24) sökülmüş gövde ~0.3k karakter; eşik ~%50.
    ("SKUyanisRoot", SWIFT_KOK / "SK" / "Uyanis" / "SKUyanisRoot.swift", 150, False),
)
KOK_YOLLARI = {yol for _, yol, _, _ in KOKLER}

# 2026-07-15 cihaz donmasının İKİ yarısı. Biri bile kökte yeter.
YASAK = (
    (
        "overlayPreferenceValue",
        "preference'ı SENKRON okur — döngünün kapandığı yer burasıdır. "
        "ASENKRON `.onPreferenceChange` + düz `.overlay` kullan.",
    ),
    (
        "anchorPreference",
        "Anchor tabanlı preference — donma kombinasyonunun öbür yarısı. "
        "Görünmez `GeometryReader` + global CGRect preference kullan "
        "(emsal: SEMBOL `coachmarkAnchor`).",
    ),
    (
        "Anchor<",
        "`Anchor<CGRect>` tipi — eski tasarımın taşıyıcısı. Frame'ler global "
        "CGRect olarak taşınır.",
    ),
)

# Yasağın güvenli ikamesi. Bu gitmişse yasak "silinerek" sağlanmış demektir.
IKAME = ".onPreferenceChange(CoachmarkAnchorKey.self)"

# Sökülmüş kök DOSYA bunun altına düşerse tarama boşa koşmuştur (her kökte).
ASGARI_DOSYA = 300

# Dosya seviyesinde (sütun 0) yeni bir bildirimin başlangıcı.
UST_DUZEY = re.compile(
    r"^(?:@\w+[^\n]*\n)?(?:public\s+|internal\s+|private\s+|fileprivate\s+)?"
    r"(?:final\s+)?(?:struct|class|enum|extension|protocol|actor)\s",
    re.MULTILINE,
)


def kok_govdesi(kod: str, ad: str) -> str | None:
    """`struct <ad>: View {` satırından dosya seviyesindeki bir sonraki
    bildirime (yoksa dosya sonuna) kadar olan bölge. Bulunamazsa None.
    Süslü parantez sayılmaz: dize içindeki `{` sayacı sessizce kaydırır."""
    bas = re.search(rf"^struct\s+{re.escape(ad)}\s*:\s*View\s*\{{", kod, re.MULTILINE)
    if not bas:
        return None
    kalan = kod[bas.end():]
    son = UST_DUZEY.search(kalan)
    return kalan[: son.start()] if son else kalan


def kodu_ayikla(src: str) -> str:
    """Yorumları düşürür; DİZE LİTERALLERİ olduğu gibi korunur.

    Emsal (41 nöbette aynı ad) satır bazlıydı ve `//` bir dizenin içinde
    geçtiğinde satırın tamamını kod sayıyordu; bu, satır sonundaki GERÇEK
    yorumu da kod yapıyordu (sahte kırmızı). Burası tek geçişli bir tarayıcı:
    dize durumu, kaçış karakteri, üç-tırnaklı çok satırlı literal ve İÇ İÇE
    `/* … /* … */ … */` blokları izlenir. Satır sayısı korunur (blok yorumun
    `\\n`leri geri konur) — bulgular satır numarasıyla bildirilebilsin diye.
    """
    out: list[str] = []
    i, n = 0, len(src)
    dizede = False
    coklu = False
    while i < n:
        c = src[i]
        if dizede:
            out.append(c)
            if c == "\\" and i + 1 < n:      # kaçış: sıradaki karakter yutulmaz
                out.append(src[i + 1])
                i += 2
                continue
            if coklu and src.startswith('"""', i):
                out.append(src[i + 1 : i + 3])
                dizede = coklu = False
                i += 3
                continue
            if not coklu and (c == '"' or c == "\n"):
                dizede = False              # tek satırlık literal satırda kapanır
            i += 1
            continue
        if src.startswith('"""', i):
            out.append(src[i : i + 3])
            dizede = coklu = True
            i += 3
            continue
        if c == '"':
            out.append(c)
            dizede, coklu = True, False
            i += 1
            continue
        if src.startswith("//", i):
            while i < n and src[i] != "\n":
                i += 1
            continue                        # `\n` dış döngüde eklenir
        if src.startswith("/*", i):
            derinlik = 1
            i += 2
            while i < n and derinlik:
                if src.startswith("/*", i):
                    derinlik += 1
                    i += 2
                elif src.startswith("*/", i):
                    derinlik -= 1
                    i += 2
                else:
                    if src[i] == "\n":
                        out.append("\n")
                    i += 1
            continue
        out.append(c)
        i += 1
    return "".join(out)


# ═══ SENTETİK VAKUM ÇAPASI ═══════════════════════════════════════════════════
# Deponun bugünkü hâlinden BAĞIMSIZ. Tek parça, dört tuzak:
#   1) yorumdaki çağrı            → kod SAYILMAMALI
#   2) blok yorumdaki çağrı       → kod SAYILMAMALI
#   3) URL dizesinden SONRAKİ yorum → kod SAYILMAMALI (emsalin kör noktası)
#   4) gerçek çağrı + dize içeriği → KORUNMALI
SENTETIK = (
    "// .overlayPreferenceValue(CoachmarkAnchorKey.self) { _ in EmptyView() }\n"
    "/* .anchorPreference(key: K.self, value: .bounds) { $0 } */\n"
    "let yol = \"https://ornek.test/a\"   // asil yorum: overlayPreferenceValue\n"
    "let etiket = \"anchorPreference bir DIZE icinde — kod degil, veri\"\n"
    ".anchorPreference(key: K.self, value: .bounds) { $0 }\n"
)


def sokucu_sinavi() -> str:
    """Sökücü iki yönde de sınanır; biri bile kayarsa nöbetin kendisi sağırdır."""
    k = kodu_ayikla(SENTETIK)
    # KÖRLÜK yönü — yorumdaki çağrı koda sızmamalı (sahte kırmızı üretir)
    if "overlayPreferenceValue" in k:
        return (
            "sökücü KÖR — yorumdaki `overlayPreferenceValue` kod sayıldı; "
            "bu nöbet ilk koşusunda SAHTE KIRMIZI verirdi."
        )
    # AŞIRI SÖKME yönü — gerçek çağrı ve dize içeriği yaşamalı (sahte yeşil üretir)
    if k.count("anchorPreference") != 2:
        return (
            f"sökücü AŞIRI — sentetikte 1 gerçek çağrı + 1 dize içeriği beklenirken "
            f"{k.count('anchorPreference')} kaldı; gerçek ihlaller yutulabilir."
        )
    if "https://ornek.test/a" not in k:
        return "sökücü dize literalini yuttu — `//` içeren her URL kaybolur."
    return ""


def ihlal_satirlari(kod: str, jeton: str) -> list[int]:
    """Sökülmüş gövdede jetonun geçtiği satır numaraları (satır sayısı korunur)."""
    return [i for i, s in enumerate(kod.split("\n"), 1) if jeton in s]


def main() -> int:
    # ── 0. Nöbetin kendi sağırlık sınavı (durumdan bağımsız)
    hata = sokucu_sinavi()
    if hata:
        print(f"🔴 NÖBET SAĞIR: {hata}")
        return 1

    ihlaller: list[str] = []
    olcum: list[str] = []
    yutulan = 0

    # ── 1. HER KÖK: dosya var mı, gövde ölçülebildi mi, yasak desen sıfır mı
    for ad, yol, asgari, ikame_sart in KOKLER:
        if not yol.exists():
            print(f"🔴 VAKUM: kök `{ad}` dosyası yok ({yol.relative_to(IOS_KOK)}) — "
                  "kök taşınmış ya da yol yanlış. Bakılamayan kök TEMİZ sayılmaz.")
            return 1
        ham = yol.read_text(encoding="utf-8", errors="replace")
        kod = kodu_ayikla(ham)
        if len(kod.strip()) < ASGARI_DOSYA:
            print(f"🔴 ÖLÇEMEDİM: `{ad}` sökülmüş dosya {len(kod.strip())} karakter "
                  f"(< {ASGARI_DOSYA}) — sökücü dosyayı yutmuş olabilir.")
            return 1
        govde = kok_govdesi(kod, ad)
        if govde is None:
            print(f"🔴 ÖLÇEMEDİM: `struct {ad}: View {{` {yol.name} içinde bulunamadı — "
                  "kök yeniden adlandırılmış ya da regex eşleşmedi. 'İhlal yok' burada "
                  "iyi haber DEĞİLDİR.")
            return 1
        g_kar, g_sat = len(govde.strip()), govde.count("\n")
        if g_kar < asgari:
            print(f"🔴 ÖLÇEMEDİM: `{ad}` sökülmüş gövde {g_kar} karakter / {g_sat} satır "
                  f"(< {asgari}) — gövde beklenmedik biçimde küçük ya da boş; dilim "
                  "boşa koşmuş olabilir.")
            return 1
        olcum.append(f"{ad}: gövde {g_sat} satır · {g_kar} karakter "
                     f"(eşik {asgari}) · dosya {len(kod.strip())} karakter")

        for jeton, cozum in YASAK:
            yutulan += ham.count(jeton) - kod.count(jeton)
            for sn in ihlal_satirlari(kod, jeton):
                ihlaller.append(
                    f"{yol.name}:{sn} — kök `{ad}` dosyasında `{jeton}` ÇAĞRISI var. "
                    f"2026-07-15 cihaz donması (build 71-78) tam bu desenden doğdu; "
                    f"simülatör tolere eder, cihaz SONSUZA DEK donar. {cozum}"
                )

        # ── 2. DÖNÜŞTÜR-SİLME: güvenli ikame hâlâ ayakta mı (Classic kökü)
        if ikame_sart and IKAME not in kod:
            ihlaller.append(
                f"Güvenli ikame `{IKAME}` `{ad}` kökünde YOK — yasak, deseni "
                "kaldırarak değil coachmark tesisatını SÖKEREK sağlanmış olabilir. "
                "O zaman bu nöbet yeşil yanar ve tutorial turu hiç açılmaz."
            )

    # ── 3. DEPO GENELİ RATCHET: bugün gerçek çağrı SIFIR — sıfır kalsın.
    #    Ucuz eleme: yalnız jetonu HAM olarak taşıyan dosya sökülür (bugün 3).
    disarida: list[str] = []
    taranan = 0
    for p in sorted(SWIFT_KOK.rglob("*.swift")):
        if p in KOK_YOLLARI:
            continue
        taranan += 1
        s = p.read_text(encoding="utf-8", errors="replace")
        if not any(j in s for j, _ in YASAK[:2]):   # `Anchor<` tip ratchet'e girmez
            continue
        sk = kodu_ayikla(s)
        for jeton, _ in YASAK[:2]:
            n = sk.count(jeton)
            if n:
                disarida.append(f"{p.relative_to(IOS_KOK)} → `{jeton}` ×{n}")
    if disarida:
        ihlaller.append(
            "Depo genelinde gerçek çağrı SIFIRDI; artık değil — preference kökte "
            "çözülür, yani yeni bir anchor kökün grafına girer: "
            + "; ".join(disarida)
        )

    # 🔴 VAKUM: depo taraması boşa koştuysa "sıfır ihlal" bir ölçüm DEĞİLDİR.
    #    Eşik bugünkü 573 sayısına değil, "bir uygulamanın büyüklük mertebesine"
    #    çapalanır — kalem sayısına çapalanan kapı, kalem sayısı değişince ölür.
    if taranan < 100:
        print(
            f"🔴 VAKUM: depo taramasında yalnız {taranan} swift dosyası görüldü — "
            "yol yanlış ya da ağaç taşınmış. 'İhlal yok' burada iyi haber DEĞİLDİR."
        )
        return 1

    # ── HÜKÜM
    if ihlaller:
        print(f"🔴 KÖK SAFLIĞI KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ KÖK SAFLIĞI TEMİZ — {len(KOKLER)} kök")
    for o in olcum:
        print(f"   · {o}")
    print(
        f"   · {len(KOKLER)} kökte `overlayPreferenceValue` · `anchorPreference` "
        "· `Anchor<` ÇAĞRISI: 0"
    )
    print(f"   · sökücü {yutulan} yorum-isabetini yuttu (ham sayı yanıltırdı)")
    print(f"   · güvenli ikame ayakta (MainTabView): `{IKAME}`")
    print(f"   · depo geneli ({taranan} swift) gerçek çağrı: 0 — ratchet korunuyor")
    print(
        "   ⚠ KAPSAM: donma DESENİ. Kökteki abonelik/okuma dengesi ayrı nöbetin "
        "işidir (tools/numbers/kok_gozlem_guard.py)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
