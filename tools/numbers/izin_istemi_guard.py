#!/usr/bin/env python3
"""
İZİN İSTEMİ NÖBETİ — sistem bildirim izni YALNIZ oyuncunun eylemiyle istenir.
(2026-08-22, PK-surec-12)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
`NotificationsSettingsView` içinde `checkAndRequestPermission()` adlı bir
fonksiyon vardı ve adının ikinci yarısını da yapıyordu: durumu okuyor,
`.notDetermined` görünce AYNI BLOKTA `requestAuthorization` çağırıyordu.
Çağrıldığı yerler `.onAppear` (yorumu birebir *"Sayfaya girince izin iste"*)
ve `.onChange(of: scenePhase)` idi. Yani:

  · Ayarlar > Bildirimler ekranı AÇILIR AÇILMAZ sistem izin diyaloğu patlıyordu.
  · Uygulamaya arka plandan GERİ DÖNMEK bile aynı diyaloğu tetikleyebiliyordu.

İkisinde de oyuncu hiçbir şeye BASMAMIŞTI. iOS bu diyaloğu kurulum başına BİR
KEZ gösterir: bağlamsız patlayan istek reddedilirse kanal KALICI kapanır ve tek
dönüş yolu iOS Ayarlar'dır. "Sonra tekrar sorarız" diye bir şey yoktur.

İkinci yarısı da kırıktı: kullanıcı eylemi yolu (`handleBackendToggleChange`)
izni tek bir `Bool` üzerinden okuyordu; `.notDetermined` ile `.denied` o bit'in
içinde AYNI değere çöküyordu ve ikisinde de "Notifications Disabled → Ayarlar"
diyordu. İzin hiç sorulmamış oyuncu, iOS Ayarlar'da bu uygulamanın bildirim
satırı DAHA DOĞMAMIŞKEN oraya yollanıyordu.

═══ NEDEN BU NÖBET, KALEMİN YAZDIĞI GREP DEĞİL ════════════════════════════════
Kalem şunu öneriyordu: *"dosyada `requestAuthorization` YALNIZ
`handleBackendToggleChange` gövdesinde geçmeli"*. Bu kapı iki yerden zayıftır:

 1. Ham metin araması YORUMU da sayar. Bu dosyanın düzeltme gerekçesi
    yorumlarında sembolün adı geçiyor — kapı kendi dokümantasyonuna kırmızı
    yakardı.
 2. "Hangi fonksiyonun gövdesinde" YETMEZ. Önemli olan ORAYA NEREDEN
    GİDİLDİĞİDİR: istek bir yaşam-döngüsü kancasından (`.onAppear`,
    `scenePhase`) ulaşılabiliyorsa, hangi fonksiyonda yazdığının hiçbir önemi
    yoktur. Bu nöbet YOLU ölçer, satırı değil.

═══ NEDEN i18N BURADA DA ÖLÇÜLÜR (kalemin ikinci kapısı VAKUMDU) ══════════════
Kalem *"MUTASYON: bir anahtarın TR karşılığını sil → strings_doctor exit 1"*
diyordu. ÖLÇÜLDÜ: `notifications.primer.cta` satırı TR tablosundan silindi →

    strings_doctor --strict  ⇒  EXIT 0   (C5 KÜME FARKI: 1, ama BLOKLAYICI DEĞİL)

Yani çevirisi silinmiş bir primer sessizce yola çıkardı; aracın başarısızlığı
başarısıyla aynı şekle sahipti ([[feedback-vakum-basari]]). Bu nöbet o boşluğu
kapatır: primer'ın kullandığı HER anahtar iki tabloda da olmalı, değeri boş
olmamalı ve TR değeri EN değerinin kopyası OLMAMALIDIR (kopya = çevrilmemiş).

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Bu aracın da başarısızlığı başarısıyla aynı şekle sahip olabilirdi: yol yanlışsa
dosya okunamaz, hiçbir sembol bulunamaz ve "ihlal yok, tebrikler" derdi. Bu
yüzden ÖNCE çapa sembolleri aranır; biri yoksa çıkış 2 (yeşil DEĞİL).

═══ 🔴 2026-09-08 · KAPSAM YASADAN DARDI (PK-compliance-05) ═══════════════════
Bu nöbet yukarıdaki yasayı doğru yazıyordu ama YALNIZ TEK DOSYAYA bakıyordu.
Ölçüldü: `StartView.swift` — kayıt akışının bitiş kapısı —
`completeSignupFlow()`in HEMEN ARDINDAN, iki dalda da (OAuth · e-posta),
`requestAuthorization` çağırıyordu. Oyuncu daha oyunu GÖRMEDEN, primer YOK,
bağlam YOK. Nöbet o dosyayı hiç açmadığı için 🟢 kalıyordu.

  · Yasa küreseldi ("izin YALNIZ oyuncunun eylemiyle istenir").
  · KAPSAM tek dosyaydı.
  · İkisinin arasındaki boşlukta CANLI bir ihlal yaşıyordu.

⇒ YASA 8 eklendi: TÜM `CryptoHighway/` ağacı taranır. İzin isteğine ulaşan her
  yol adıyla ve GEREKÇESİYLE beyaz-listede olmalıdır. Beyaz-liste gerekçesiz
  satır kabul etmez ve ÖLÜ satır (artık var olmayan yol) da ihlaldir — hem
  sessiz genişleme hem sessiz körelme yakalanır.

⚠ Bu, [[feedback_arac_kapsami]]'nın birebir tekrarıdır: *"kapsamı ölçülmemiş
  araç 'denetleniyor' sandırır."* Nöbetin VARLIĞI kapsamının kanıtı değildir.

Kullanım:  python3 tools/numbers/izin_istemi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum (araç kırık / dosya taşınmış)
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

HEDEF = "CryptoHighway/Components/Settings/NotificationsSettingsView.swift"
TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# İzin isteğinin ÇIKMASINA izin verilen tek sembol. Buraya yeni ad eklemek bir
# KARARDIR: eklenen sembolün de yalnız oyuncu eyleminden çağrıldığı aşağıdaki
# "yol" ölçümüyle kanıtlanır.
ISTEK_SEMBOLU = "requestSystemPermissionAfterPrimer"

# İzin isteğinin ASLA ulaşamayacağı yaşam-döngüsü kancaları.
KANCALAR = [
    (".onAppear", re.compile(r"\.onAppear\s*\{")),
    # Blok 529: `.onChange(of: scenePhase)` bu uygulamada hiç tetiklenmez (Blok 527
    # ölçümü) — öne geliş kancası `didBecomeActive` bildirimidir.
    ("didBecomeActive", re.compile(r"\.onReceive\s*\(\s*NotificationCenter\.default\.publisher\(for:\s*UIApplication\.didBecomeActiveNotification\)\)")),
]

# Primer'ın gerçekten var olduğunu kanıtlayan asgari anahtarlar. Metinler
# değişebilir; primer'ın KENDİSİ sessizce boşaltılamaz.
ZORUNLU_ANAHTARLAR = [
    "notifications.primer.title",
    "notifications.primer.body",
    "notifications.primer.cta",
]

# ═══ YASA 8 · KÜRESEL KAPSAM ═══════════════════════════════════════════════
# Ağaç kökü. Nöbet artık TEK DOSYAYA değil, oyuncunun koştuğu HER Swift
# dosyasına bakar.
AGAC = "CryptoHighway"

# Sistem diyaloğunu ÇAĞIRABİLEN tek iki sembol — her biri GEREKÇESİYLE.
# Gerekçesiz satır bir muafiyet değil bir DELİKTİR; sözlük onu reddeder.
ISTEK_BEYAZ_LISTE = {
    "CryptoHighway/Components/Settings/NotificationsSettingsView.swift": (
        "requestSystemPermissionAfterPrimer",
        "Ayarlar > Bildirimler: oyuncu master toggle'a BASAR → primer açılır → "
        "primer'ın onay düğmesi ister. Yukarıdaki 7 yasa bu yolu satır satır ölçer.",
    ),
    "CryptoHighway/ViewModel/Notifications/NotificationsDevicesViewModel.swift": (
        "askForPermission",
        "Streak ön-kartının (`StreakGuardPrePrompt.accept`) tek varış noktası. "
        "`.notDetermined` iken buraya YALNIZ oyuncu 'accept'e bastığında gelinir; "
        "`onNotDetermined:` verilen çağrılar bu dala HİÇ girmez.",
    ),
}

# `requestPermissionAndRegister()`i ARGÜMANSIZ çağırmak = '.notDetermined ise
# sistem diyaloğunu ŞİMDİ patlat' demektir. Bunu yapabilen tek yer bir
# primer'ın onay eylemidir.
CIPLAK_CAGRI_BEYAZ_LISTE = {
    "CryptoHighway/Components/MainTab/StreakGuardPrePrompt.swift": (
        "Bu dosyanın KENDİSİ primer'dır (GUARD THE STREAK ön-kartı). Çağrı "
        "`accept()` içindedir — oyuncunun niyeti üstüne. `decline()` sistem "
        "diyaloğuna HİÇ dokunmaz, Ayarlar yolu el değmemiş kalır.",
    ),
}

CIPLAK_CAGRI = re.compile(r"requestPermissionAndRegister\s*\(\s*\)")

ANAHTAR_CAGRI = re.compile(r'AppLocale\.t\(\s*"([^"]+)"\s*\)')
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def _yorum_soy(kaynak: str) -> str:
    """Yorumları BOŞLUKLA doldurur; satır yapısı ve uzunluk KORUNUR.

    Neden gerekli: bu depoda yorum bir KAYITTIR ve bu düzeltmenin gerekçe
    yorumları `requestAuthorization` sembolünü adıyla anıyor. Soyulmazsa nöbet
    kendi dokümantasyonunu ihlal sayardı — kapının kendi kurulumunu ölçmesi.

    Neden kendi soyucusu: `rdl_alert_guard.py`in soyucusu daha eksiksizdir ama
    o modül dosya sonunda `sys.exit(main())` çağırır — `import` etmek nöbeti
    ÇALIŞTIRIP süreci öldürür. Ortak bir yardımcıya çıkarmak iki nöbetin
    davranışını tek turda değiştirmek demekti; bu tur onun turu değil.
    """
    cikti = []
    i, n = 0, len(kaynak)
    durum = "normal"
    while i < n:
        ch = kaynak[i]
        ikili = kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum = "satir"
                cikti.append("  ")
                i += 2
                continue
            if ikili == "/*":
                durum = "blok"
                cikti.append("  ")
                i += 2
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append("\n")
            else:
                cikti.append(" ")
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum = "normal"
                cikti.append("  ")
                i += 2
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        # durum == "string"
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"':
            durum = "normal"
        if ch == "\n":
            # Kapanmamış string — kaynak bozuk sayılır, durum sıfırlanır.
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod, desen):
    """`desen`in ilk eşleşmesinden sonraki `{ … }` bloğunu döner (parantez eşli).

    Bulamazsa None — çağıran bunu VAKUM sayar, "ihlal yok" saymaz.
    """
    m = desen.search(kod)
    if not m:
        return None
    baslangic = kod.find("{", m.end() - 1 if kod[m.end() - 1:m.end()] == "{" else m.end())
    if baslangic == -1:
        return None
    derinlik = 0
    for j in range(baslangic, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[baslangic:j + 1]
    return None


def _tablo_oku(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main():
    hedef = KOK / HEDEF
    if not hedef.exists():
        print(f"🔴 VAKUM: hedef dosya yok — {HEDEF}")
        print("   Ekran taşındıysa bu nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
        return 2

    ham = hedef.read_text(encoding="utf-8")
    kod = _yorum_soy(ham)

    # ── VAKUM: çapa sembolleri. Biri yoksa tarama anlamsızdır.
    capalar = [
        "handleBackendToggleChange",
        "refreshPermissionState",
        "permissionPrimerOverlay",
        "getNotificationSettings",
        "masterToggleSection",
        ISTEK_SEMBOLU,
    ]
    eksik = [c for c in capalar if c not in kod]
    if eksik:
        print(f"🔴 VAKUM: çapa sembolleri kayıp → {', '.join(eksik)}")
        print("   Bu dosyada bu semboller yoksa nöbetin ölçtüğü şey artık orada")
        print("   değildir. 'İhlal bulunamadı' bu durumda TEMİZLİK DEĞİLDİR.")
        return 2

    ihlal = []

    # ═══ 1. İSTEK TEK YERDEN ÇIKAR ═══════════════════════════════════════════
    istek_sayisi = len(re.findall(r"requestAuthorization\s*\(", kod))
    if istek_sayisi != 1:
        ihlal.append(
            f"`requestAuthorization(` {istek_sayisi} kez geçiyor — tam 1 olmalı "
            f"(tek çıkış noktası: `{ISTEK_SEMBOLU}`).")

    istek_govde = _govde(kod, re.compile(r"func\s+" + ISTEK_SEMBOLU + r"\s*\("))
    if istek_govde is None:
        print(f"🔴 VAKUM: `{ISTEK_SEMBOLU}` gövdesi ayrıştırılamadı.")
        return 2
    if "requestAuthorization" not in istek_govde:
        ihlal.append(
            f"`{ISTEK_SEMBOLU}` artık izin İSTEMİYOR — istek başka bir yere "
            "taşınmış olabilir; bu nöbetin ölçtüğü yol kopar.")

    # ═══ 2. OKUMA DALI İSTEK YAPMAZ ══════════════════════════════════════════
    oku_govde = _govde(kod, re.compile(r"func\s+refreshPermissionState\s*\("))
    if oku_govde is None:
        print("🔴 VAKUM: `refreshPermissionState` gövdesi ayrıştırılamadı.")
        return 2
    if "getNotificationSettings" not in oku_govde:
        ihlal.append("`refreshPermissionState` durumu OKUMUYOR (getNotificationSettings yok).")
    if "requestAuthorization" in oku_govde:
        ihlal.append(
            "`refreshPermissionState` içinde izin İSTEĞİ var — okuma ile isteme "
            "yeniden birleşmiş. Bu tam olarak geri alınan kusurdur.")

    # ═══ 3. YAŞAM-DÖNGÜSÜ KANCALARI İSTEĞE ULAŞAMAZ ══════════════════════════
    # Kalemin grep'inin göremediği asıl ölçüm: sembolün NEREDE yazdığı değil,
    # ORAYA NEREDEN GİDİLDİĞİ.
    for ad, desen in KANCALAR:
        govde = _govde(kod, desen)
        if govde is None:
            print(f"🔴 VAKUM: `{ad}` bloğu ayrıştırılamadı.")
            return 2
        if "requestAuthorization" in govde:
            ihlal.append(f"`{ad}` bloğundan DOĞRUDAN izin isteniyor.")
        if ISTEK_SEMBOLU in govde:
            ihlal.append(f"`{ad}` bloğu `{ISTEK_SEMBOLU}` çağırıyor — oyuncu basmadan istek çıkar.")
        if "refreshPermissionState" not in govde:
            ihlal.append(
                f"`{ad}` bloğu izin durumunu TAZELEMİYOR — Ayarlar'dan izin verip "
                "dönen oyuncu ekranı bayat bulur.")

    # ═══ 4. İSTEĞİN TEK ÇAĞIRANI PRIMER'IN ONAY DÜĞMESİDİR ═══════════════════
    cagri_sayisi = len(re.findall(ISTEK_SEMBOLU + r"\s*\(", kod))
    # 1 tanımda (func …), kalanı çağrı.
    if cagri_sayisi != 2:
        ihlal.append(
            f"`{ISTEK_SEMBOLU}` toplam {cagri_sayisi} kez anılıyor — beklenen 2 "
            "(1 tanım + 1 çağrı). Fazlası ikinci bir istek yoludur.")
    primer_govde = _govde(kod, re.compile(r"var\s+permissionPrimerOverlay\s*:"))
    if primer_govde is None:
        print("🔴 VAKUM: `permissionPrimerOverlay` gövdesi ayrıştırılamadı.")
        return 2
    if ISTEK_SEMBOLU + "(" not in primer_govde.replace(" ", ""):
        ihlal.append(
            f"Primer'ın onay düğmesi `{ISTEK_SEMBOLU}` çağırmıyor — açıklama "
            "gösteriliyor ama izin hiç istenmiyor (ölü kapı).")

    # ═══ 5. ÜÇ DURUM AYRIŞIR (.notDetermined ≠ .denied) ══════════════════════
    toggle_govde = _govde(kod, re.compile(r"func\s+handleBackendToggleChange\s*\("))
    if toggle_govde is None:
        print("🔴 VAKUM: `handleBackendToggleChange` gövdesi ayrıştırılamadı.")
        return 2
    if "case .notDetermined" not in toggle_govde:
        ihlal.append(
            "`handleBackendToggleChange` `.notDetermined` durumunu AYIRMIYOR — "
            "izin hiç sorulmamış oyuncu yine yanlış yere yollanır.")
    if "case .denied" not in toggle_govde:
        ihlal.append("`handleBackendToggleChange` `.denied` durumunu AYIRMIYOR.")

    # `.notDetermined` dalı primer'ı AÇAR, Ayarlar uyarısını değil. Dalın
    # kapsamı: `case .notDetermined` ile bir sonraki `case`/`default` arası.
    m_nd = re.search(r"case\s+\.notDetermined\s*:", toggle_govde)
    if m_nd:
        kalan = toggle_govde[m_nd.end():]
        m_son = re.search(r"\n\s*(case\s+\.|default\s*:|@unknown)", kalan)
        dal = kalan[:m_son.start()] if m_son else kalan
        if "showPermissionPrimer = true" not in dal:
            ihlal.append("`.notDetermined` dalı primer'ı AÇMIYOR.")
        if "showSettingsAlert" in dal:
            ihlal.append(
                "`.notDetermined` dalı hâlâ Ayarlar uyarısı gösteriyor — iOS "
                "Ayarlar'da o satır henüz YOK; oyuncu boşluğa yollanır.")

    # ═══ 6. İSTEK YOLU OYUNCU EYLEMİNE BAĞLI KALIR ═══════════════════════════
    master_govde = _govde(kod, re.compile(r"var\s+masterToggleSection\s*:"))
    if master_govde is None:
        print("🔴 VAKUM: `masterToggleSection` gövdesi ayrıştırılamadı.")
        return 2
    if "handleBackendToggleChange" not in master_govde:
        ihlal.append(
            "Master toggle artık `handleBackendToggleChange` çağırmıyor — izin "
            "yolunun tek kullanıcı-eylemi girişi koptu.")

    # ═══ 7. PRIMER METİNLERİ EN+TR LOCK-STEP ═════════════════════════════════
    # strings_doctor'un GÖREMEDİĞİ yer: eksik TR karşılığı orada BLOKLAYICI
    # değildir (ölçüldü — C5 bilgilendirici, exit 0). Burası bloklar.
    tablolar = {ad: _tablo_oku(KOK / yol) for ad, yol in TABLOLAR.items()}
    for ad, tablo in tablolar.items():
        if len(tablo) < 500:
            print(f"🔴 VAKUM: {ad} tablosu {len(tablo)} anahtar okundu — çok az.")
            print(f"   Yol: {TABLOLAR[ad]}")
            return 2

    primer_anahtarlar = set(ANAHTAR_CAGRI.findall(primer_govde))
    for zorunlu in ZORUNLU_ANAHTARLAR:
        if zorunlu not in primer_anahtarlar:
            ihlal.append(f"Primer `{zorunlu}` anahtarını KULLANMIYOR (metin sessizce boşaltılmış).")
    for anahtar in sorted(primer_anahtarlar):
        en = tablolar["en"].get(anahtar)
        tr = tablolar["tr"].get(anahtar)
        if not en:
            ihlal.append(f"`{anahtar}` EN tablosunda YOK ya da boş.")
        if not tr:
            ihlal.append(f"`{anahtar}` TR tablosunda YOK ya da boş.")
        if en and tr and en == tr:
            ihlal.append(
                f"`{anahtar}` TR değeri EN ile BİREBİR AYNI — kopya çeviri "
                "değildir; oyuncu Türkçe ekranda İngilizce cümle görür.")

    # ═══ 8. KÜRESEL KAPSAM — YASA TÜM AĞAÇTA GEÇERLİDİR ═════════════════════
    # 🔴 Bu bölüm 2026-09-08'de doğdu çünkü nöbetin kapsamı yasasından dardı ve
    #    `StartView` kayıt akışında çıplak diyalog patlatırken nöbet yeşildi.
    swift_dosyalar = sorted((KOK / AGAC).rglob("*.swift"))
    if len(swift_dosyalar) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swift_dosyalar)} .swift bulundu — çok az.")
        print(f"   Kök: {KOK / AGAC}")
        print("   Kısmi ağaçla 'ihlal yok' demek KÖRLÜKTÜR.")
        return 2

    # Beyaz-listedeki her yol GERÇEKTEN var mı (ölü muafiyet = sessiz körelme).
    for yol in list(ISTEK_BEYAZ_LISTE) + list(CIPLAK_CAGRI_BEYAZ_LISTE):
        if not (KOK / yol).exists():
            ihlal.append(
                f"Beyaz-liste ÖLÜ kayıt taşıyor: `{yol}` artık YOK. Muafiyet "
                "kendi hedefini kaybetmiş — liste bakımsız, kapsam ölçülmemiş.")

    bulunan_istek, bulunan_ciplak = set(), set()
    for dosya in swift_dosyalar:
        bagil = dosya.relative_to(KOK).as_posix()
        try:
            gkod = _yorum_soy(dosya.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, OSError):
            continue

        if re.search(r"requestAuthorization\s*\(", gkod):
            bulunan_istek.add(bagil)
            kayit = ISTEK_BEYAZ_LISTE.get(bagil)
            if kayit is None:
                ihlal.append(
                    f"`{bagil}` sistem izin diyaloğunu İSTİYOR ama beyaz-listede "
                    "DEĞİL. Diyalog kurulum başına TEK ATIŞTIR: bağlamsız "
                    "patlarsa kanal KALICI kapanır.")
            else:
                sembol = kayit[0]
                govde = _govde(gkod, re.compile(r"func\s+" + sembol + r"\s*\("))
                if govde is None:
                    print(f"🔴 VAKUM: `{sembol}` gövdesi ayrıştırılamadı ({bagil}).")
                    return 2
                dis = len(re.findall(r"requestAuthorization\s*\(", gkod)) \
                    - len(re.findall(r"requestAuthorization\s*\(", govde))
                if dis > 0:
                    ihlal.append(
                        f"`{bagil}`: izin isteği `{sembol}` gövdesinin DIŞINDA "
                        f"{dis} kez daha geçiyor — ikinci bir yol açılmış.")

        if CIPLAK_CAGRI.search(gkod) and bagil not in CIPLAK_CAGRI_BEYAZ_LISTE:
            bulunan_ciplak.add(bagil)
            ihlal.append(
                f"`{bagil}` `requestPermissionAndRegister()`i ARGÜMANSIZ "
                "çağırıyor — `.notDetermined` oyuncuda sistem diyaloğu ANINDA "
                "patlar. Primer'ı olan bir yüzey değilse bu bağlamsız istektir; "
                "`onNotDetermined:` ile kendi ön-kartına yönlendir.")
        elif CIPLAK_CAGRI.search(gkod):
            bulunan_ciplak.add(bagil)

    for yol in ISTEK_BEYAZ_LISTE:
        if yol not in bulunan_istek and (KOK / yol).exists():
            ihlal.append(
                f"Beyaz-listedeki `{yol}` artık izin İSTEMİYOR — istek başka bir "
                "yere taşınmış olabilir ve muafiyet boşa dönmüş.")
    for yol in CIPLAK_CAGRI_BEYAZ_LISTE:
        if yol not in bulunan_ciplak and (KOK / yol).exists():
            ihlal.append(
                f"Beyaz-listedeki `{yol}` artık çıplak çağrı yapmıyor — primer'ın "
                "onay düğmesi sistem diyaloğuna ulaşmıyor olabilir (ölü kapı).")

    if ihlal:
        print(f"🔴 İZİN İSTEMİ NÖBETİ KIRILDI — {len(ihlal)} ihlal:")
        for satir in ihlal:
            print(f"   ✕ {satir}")
        print("   Sistem izin diyaloğu kurulum başına TEK ATIŞTIR: yalnız")
        print("   oyuncunun master toggle'ına basmasıyla ve primer onaylandıktan")
        print("   sonra çıkar. Yaşam-döngüsünden çıkan istek kanalı kalıcı kapatır.")
        return 1

    print(f"✅ İzin istemi tek yoldan: oyuncu toggle → primer → "
          f"{len(primer_anahtarlar)} anahtar EN+TR eşli, kanca {len(KANCALAR)}/2 temiz")
    print(f"   KAPSAM: {len(swift_dosyalar)} .swift tarandı · izin isteyen "
          f"{len(bulunan_istek)} dosya (hepsi gerekçeli beyaz-listede) · "
          f"çıplak çağrı {len(bulunan_ciplak)} (primer'lı)")
    return 0


sys.exit(main())
