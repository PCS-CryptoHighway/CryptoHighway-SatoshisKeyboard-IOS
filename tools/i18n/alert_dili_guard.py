#!/usr/bin/env python3
"""
ALERT + SAYFA BAŞLIĞI DİLİ — chrome metni ÇÖZÜLMEK ZORUNDA.
(2026-09-08, PK-surec-13 · PK-dil-26)

═══ KUSUR NEYDİ (ölçüldü, iddia değil) ════════════════════════════════════════
Kalem: *"Türkçe okunan Ayarlar ekranının ortasında alert BAŞLIĞI ve GÖVDESİ
ham İngilizce — tek ekranda iki dil."*

CANLIYDI ve şekli tam olarak şuydu — `NotificationsSettingsView`:

    .alert("Notifications Disabled", isPresented: $showSettingsAlert) {
        Button(AppLocale.t("common.cancel"), role: .cancel) {}      ← TÜRKÇE
        Button(AppLocale.t("common.settings")) { … }                ← TÜRKÇE
    } message: {
        Text("Please enable notifications in iOS Settings…")        ← İNGİLİZCE
    }

Yani DÜĞMELER Türkçe, BAŞLIK ve GÖVDE İngilizce. Aynı kutunun içinde.

═══ NEDEN GÖZDEN KAÇTI: "ÇÖZÜLÜR GİBİ GÖRÜNEN" LİTERAL ═══════════════════════
SwiftUI'da `.alert(_ titleKey: LocalizedStringKey, …)` ve `Text(_:)` ham bir
dizeyi TABLODAN çözmeye ÇALIŞIR. Tabloda karşılığı VARSA çevrilir; YOKSA
dizenin kendisi basılır — **hata yok, uyarı yok, log yok.** Yani "çevrildi"
ile "çevrilmedi" KODDA AYNI GÖRÜNÜR ([[feedback_vakum_basari]]).

Bu yüzden aynı dosyadaki `"Barbell Strategy"` ve `"Turning off Barbell will
close all open positions. Continue?"` SORUN DEĞİL — ikisi de İKİ tabloda
kayıtlı ve çevrili. Ayıran şey literal olmaları değil, KARŞILIĞININ OLMASI.

⚠ VE BU AYRIM BU NÖBETİN ÖLÇÜMÜNÜ DÜZELTTİ: ilk okumamda `AccountInfo`nun
  iki dizesini de "ham İngilizce" saymıştım. Ölçüm çürüttü — ikisi de
  cümle-anahtar olarak KAYITLIYDI ve çevriliyordu. Gerçekten çevrilmemiş
  olan İKİ dizeydi, dört değil.

═══ NİYE `alert_sozlesme_guard` GÖRMÜYORDU ═══════════════════════════════════
O nöbet alert'in EYLEMİNİ ölçer ("ilerleten aksiyon taşıyor mu") ve bugün de
yeşil: '10 hata alert'i · hepsi ilerleten aksiyon taşıyor'. Dili hiç sormaz.
Yasa küreseldi, KAPSAM dardı — bugün DÖRDÜNCÜ kez aynı desen
([[feedback_arac_kapsami]]).

Kullanım:  python3 tools/i18n/alert_dili_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# `.alert("…"` — ham literal başlık.
ALERT_LITERAL = re.compile(r'\.alert\(\s*"((?:[^"\\]|\\.)*)"')
# `.alert(` toplam — nüfus ölçüsü (vakum kapısı).
ALERT_HEPSI = re.compile(r"\.alert\s*\(")
# `message: { Text("…") }` — gövde literali.
MESAJ_LITERAL = re.compile(
    r"message\s*:\s*\{[^}]*?Text\(\s*\n?\s*\"((?:[^\"\\]|\\.)*)\"", re.S)
# 🔴 `.pageTitle("…")` — SAYFA BAŞLIĞI (PK-dil-26, 2026-09-08).
#    Chrome'un EN GÖRÜNÜR metni ve HİÇBİR nöbet saymıyordu: ölçüldü, 45
#    çağrı yerinin 44'ü `AppLocale.t(…)` kullanıyordu, biri hamdı
#    (`CoinDetailView` → "Item Detail" / "\(symbol) Detail") ve Türkçe
#    okuyan oyuncu üst barda İngilizce görüyordu.
#    ⚠ `sahipsiz_yuzey_dili` bunu SAYMIYOR — mutasyonla ölçüldü (MD26:
#    başlık ham literale geri döndürüldü, o nöbet 24'te YEŞİL kaldı).
#    Yasa aynı yasa: chrome metni çözülmek zorunda; kapsam genişletildi.
PAGETITLE_CAGRI = re.compile(r"\.pageTitle\s*\(")
DIZE = re.compile(r'"((?:[^"\\]|\\.)*)"')


def _pagetitle_literalleri(kod: str):
    """`.pageTitle(...)` çağrısının İÇİNDEKİ tüm dize literalleri.

    🔴 İLK YAZIMIM `\.pageTitle\("` diye arıyordu — yani tırnağı HEMEN
    parantezden sonra. Ama nöbetin yazılma SEBEBİ olan vaka şuydu:

        .pageTitle(isItemContext ? "Item Detail" : "\(symbol) Detail")

    Literal koşulun ARDINDA duruyor ve desen ıskalıyordu. Yani nöbet, kendi
    doğum sebebini yakalayamıyordu ([[feedback_varlik_sorgusu_kordur]] —
    doğru soru 'şu konumda mı' değil, 'çağrının İÇİNDE mi').

    Bu yüzden çağrı ARALIĞI parantez eşleyerek çıkarılır ve içindeki her
    literal sınanır. Enterpolasyonlu parçalar (`\(symbol)`) atlanır: onlar
    bir anahtar değil bir kalıptır ve `%@` ile taşınmaları ayrı yasadır.
    """
    for m in PAGETITLE_CAGRI.finditer(kod):
        d, j, n = 0, m.end() - 1, len(kod)
        while j < n:
            if kod[j] == "(":
                d += 1
            elif kod[j] == ")":
                d -= 1
                if d == 0:
                    break
            j += 1
        arg = kod[m.end():j]
        # 🔴 `AppLocale.t("anahtar")` ARGÜMANLARI AYIKLANIR — yoksa nöbet
        #    anahtarın KENDİSİNİ görünen metin sanar. İlk genişletmemde tam
        #    bunu yaptı ve 10 YANLIŞ ALARM üretti ("page.quantumForge TR
        #    değeri EN ile aynı" — elbette, o bir ANAHTAR, bir cümle değil).
        #    Yanlış alarm veren nöbet bir hafta içinde kapatılır ve geriye
        #    sıfır koruma kalır.
        arg = re.sub(r'AppLocale\.t\(\s*"(?:[^"\\]|\\.)*"', "", arg)
        for lm in DIZE.finditer(arg):
            deger = lm.group(1)
            if deger.strip() and "\\(" not in deger:
                yield deger

# 🔴 KENDİ DESENİNİ YAZMA — ORTAK SÖKÜCÜYE BAĞLAN (2026-09-12).
#
# Buradaki desen `^\s*"` ile başlıyordu ve bu depoda MÜHÜRLÜ satırın kanonik
# yazımı `/* [K] */ "anahtar" = "değer";`tir (NSBundle onu CANLI okur). Desen
# mührü atlamadığı için o satırlar "tabloda YOK" sanıldı ve nöbet YANLIŞ ALARM
# verdi: `hunt.title` iki dilde de yazılıyken "TR tablosunda yok" dedi.
#
# Aynı kusur BUGÜN ÜÇÜNCÜ kez çıktı (`ortak/kaynak.py` · `sefer_icerik_guard`
# · burası). [[feedback_hatirlamak_mekanizma_degil]]: ikinci kez olduysa ilk
# çözüm yorumdu. Dördüncü bir desen yazmak yerine TEK SÖKÜCÜYE bağlanıyoruz.
sys.path.insert(0, str(KOK / 'tools'))
from ortak.kaynak import muhurlu_anahtarlar, strings_kayitlari  # noqa: E402


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU: `AccountInfo`nun bir yorumu eski alert başlığını ALINTILIYOR
    ("Tümleyeni aşağıdaki \"Security Verification\" alert'idir"). Soyulmazsa
    nöbet o kaydı canlı bir alert sanardı ([[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _preview_disi(kod: str) -> str:
    """`#Preview { … }` bloklarını çıkarır — önizleme oyuncunun gördüğü yer
    değildir ([[feedback_nobet_sadakati]])."""
    out, i, n = [], 0, len(kod)
    while True:
        m = re.compile(r"#Preview\b[^{]*\{").search(kod, i)
        if not m:
            out.append(kod[i:])
            break
        out.append(kod[i:m.start()])
        d, j = 0, m.end() - 1
        while j < n:
            if kod[j] == "{":
                d += 1
            elif kod[j] == "}":
                d -= 1
                if d == 0:
                    break
            j += 1
        i = j + 1
    return "".join(out)


def _tablo_oku(yol: Path) -> dict:
    """Tabloyu ORTAK sökücüyle okur — mühürlü satır dahil, yorumlu satır hariç."""
    if not yol.exists():
        return {}
    return strings_kayitlari(yol.read_text(encoding="utf-8"))


def main():
    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift bulundu — çok az.")
        print(f"   Kök: {AGAC}")
        return 2

    tablolar = {a: _tablo_oku(KOK / y) for a, y in TABLOLAR.items()}
    # 🔴 KENDİ TABLOSUNU TAŞIYAN YÜZEYLER (2026-09-10): `Sicil.strings` ·
    #    `Kanit.strings` · `Kunye.strings` … — `Localizable.strings` üstünde
    #    ÖLÇÜLMÜŞ yazma çakışması yüzünden ayrı tablolar doğdu (gerekçe
    #    `KanitMetin.swift` künyesi). Sayfa başlığı `KanitMetin.t("kanit.title")`
    #    ile çözülür ve anahtar O tabloda VAR — nöbet yalnız Localizable'a
    #    bakınca "TR tablosunda YOK → HAM basılır" diye YANLIŞ ALARM verdi
    #    (kanıt kozmetikleri M0, 2026-09-10). Yasa aynı yasa: literal İKİ dilde
    #    çözülmek zorunda; ölçülen şey anahtarın NEREDE durduğu değil, ÇÖZÜLÜP
    #    çözülmediğidir. Localizable önce; kardeş tablolar `setdefault` ile
    #    (Localizable'ı EZMEZ, yalnız boşluğu doldurur).
    # 🔴 [K] MÜHÜRLÜ ANAHTARLAR (2026-09-12). `[K]` şu demektir: bu değer
    #    KANONİK ADDIR ve ÇEVRİLMEZ — TR'de EN ile birebir aynı olması bir
    #    kusur değil MÜHRÜN TA KENDİSİDİR. Kapı bunu tanımazsa DOĞRU yazılmış
    #    her damgayı ihlal sayar (`hunt.title` = "THE HUNT" bugün tam bunu
    #    yaşadı). Muafiyet ELLE YAZILMAZ: mühür satırın kendisinde durur ve
    #    oradan okunur — iki yerde tutulan bir muafiyet bir gün ayrışır.
    muhurlu = set()
    for a, y in TABLOLAR.items():
        for kardes in sorted((KOK / y).parent.glob("*.strings")):
            muhurlu |= muhurlu_anahtarlar(kardes.read_text(encoding="utf-8"))
            if kardes.name == "Localizable.strings":
                continue
            for k, v in _tablo_oku(kardes).items():
                tablolar[a].setdefault(k, v)
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar okundu — çok az.")
            return 2

    ihlal = []
    alert_sayisi = 0
    literal_sayisi = 0

    for dosya in swiftler:
        bagil = dosya.relative_to(KOK).as_posix()
        try:
            kod = _preview_disi(_yorum_soy(dosya.read_text(encoding="utf-8")))
        except (UnicodeDecodeError, OSError):
            continue
        alert_sayisi += len(ALERT_HEPSI.findall(kod))

        adaylar = [(l, "BAŞLIK") for l in
                   (m.group(1) for m in ALERT_LITERAL.finditer(kod))]
        adaylar += [(l, "GÖVDE") for l in
                    (m.group(1) for m in MESAJ_LITERAL.finditer(kod))]
        adaylar += [(l, "SAYFA BAŞLIĞI") for l in _pagetitle_literalleri(kod)]
        for literal, ne in adaylar:
            if True:
                if not literal.strip():
                    continue
                literal_sayisi += 1
                en = tablolar["en"].get(literal)
                tr = tablolar["tr"].get(literal)
                eksik = [d.upper() for d, v in (("en", en), ("tr", tr)) if not v]
                if eksik:
                    ihlal.append(
                        f"`{bagil}` alert {ne} literali {', '.join(eksik)} "
                        f"tablosunda YOK → o dilde HAM basılır: "
                        f"\"{literal[:56]}\". SwiftUI karşılığı olmayan bir "
                        "literali sessizce KENDİSİ olarak basar — 'çevrildi' ile "
                        "'çevrilmedi' kodda AYNI görünür.")
                elif en == tr and literal not in muhurlu:
                    # ⚠ `literal not in muhurlu`: [K] damgalı ad ÇEVRİLMEZ ve
                    #   iki tabloda birebir aynı olmak zorundadır. Onu kopya
                    #   saymak, doğru yazılmış mührü cezalandırmak olurdu.
                    ihlal.append(
                        f"`{bagil}` alert {ne} literalinin TR değeri EN ile "
                        f"BİREBİR AYNI: \"{literal[:48]}\" — kopya çeviri "
                        "değildir; Türkçe ekranda İngilizce cümle görünür.")

    # ── VAKUM: alert nüfusu ──────────────────────────────────────────────
    pagetitle_sayisi = 0
    for dosya in swiftler:
        try:
            k = _preview_disi(_yorum_soy(dosya.read_text(encoding="utf-8")))
        except (UnicodeDecodeError, OSError):
            continue
        pagetitle_sayisi += len(re.findall(r"\.pageTitle\(", k))
    if pagetitle_sayisi < 20:
        print(f"🔴 VAKUM: ağaçta yalnız {pagetitle_sayisi} `.pageTitle(` bulundu "
              "(≥20 beklenir). Desen değişmiş olabilir.")
        return 2

    if alert_sayisi < 10:
        print(f"🔴 VAKUM: ağaçta yalnız {alert_sayisi} `.alert(` bulundu (≥10 "
              "beklenir). Desen değişmiş olabilir; 'ihlal yok' burada "
              "ÖLÇÜLMEMEKTİR.")
        return 2

    if ihlal:
        print(f"🔴 ALERT DİLİ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Bir alert'in düğmeleri Türkçe, başlığı İngilizce olamaz:")
        print("   karışık dilli tek panel o yüzeyin bütün dürüstlük kredisini")
        print("   harcar. Çözüm ya `AppLocale.t(…)` ya İKİ tabloda kayıt.")
        return 1

    print(f"✅ Chrome dili tek: {alert_sayisi} `.alert(` + {pagetitle_sayisi} "
          f"`.pageTitle(` · {literal_sayisi} literal, hepsi EN+TR çözülüyor")
    return 0


sys.exit(main())
