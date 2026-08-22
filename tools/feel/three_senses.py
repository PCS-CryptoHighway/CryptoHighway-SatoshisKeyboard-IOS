#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ÜÇ-DUYU DOKTORU — her ses çağrısının haptik eşliği var mı, yoksa NEDEN yok.

    python3 tools/feel/three_senses.py            # rapor
    python3 tools/feel/three_senses.py --strict   # yeni istisna varsa exit 1

═══════════════════════════════════════════════════════════════════════════════
NEDEN VAR (2026-08-17)

Plan `KATMAN 1.5 §3 (c)` kalemini *"üç-duyu tek tablosu + uyum turu"* diye AÇIK
taşıyordu. Tablo çıkarıldı ve **borç bulunamadı**: 208 ses çağrısının uyumu
zaten tamdı. Ama asıl bulgu tabloda değil, TABLOYU ÇIKARMA DENEMESİNDEYDİ —

🔴 **NAİF GREP BU KALEMDE DÖRT KEZ YANILTTI.** `playEnhanced(...)` çağrılarını
"haptic: parametresi var mı" diye taramak **107 sahte boşluk** üretti. Çünkü
haptik bu depoda ALTI ayrı yoldan gelebiliyor:

  1. `playEnhanced(x, haptic: .y)`          — aynı çağrıda
  2. `playEnhanced(x, haptic: kosul ? a : b)` — ternary (regex'i kaçırır)
  3. bir SONRAKİ satırda `HapticManager.fire(.heavy)`
  4. adlandırılmış yardımcı: `signatureHaptic(for: line)`
  5. buton sarmalayıcısı: `NewActionButton(emitDefaultHaptic: true)`
  6. AYRI bir döngüde, saniyeler sonra: Primal zirvesinde
     `for i in 1...5 { asyncAfter(1.5 + i*0.3) { UIImpactFeedbackGenerator... } }`

(6) tek başına pencereli taramayı bile yanıltır — bu yüzden aşağıdaki tarama
**dosya-içi bağlam** kullanır, tek satır değil.

Bu alet o denemenin kalıcı hâlidir: bir sonraki tur aynı sahte 107'yi yeniden
keşfetmesin ve GERÇEK bir gerileme olduğunda sussun diye. `strings_doctor`
neyse bu da odur — denetim değil CIRCIR.

═══════════════════════════════════════════════════════════════════════════════
NE **DEĞİL**

Bu alet "her sese haptik" demez. Söylemesi yanlış olurdu ve RDL bunu açıkça
yasaklıyor: **ŞERİT katmanı (tab bar / navigatör) titremez.** Sekme sesi
haptiksizdir ve öyle KALMALIDIR. Alet yalnız şunu sorar:

    "Haptiksiz bir ses çağrısı EKLENDİ mi ve gerekçesi YAZILDI mı?"

Gerekçe `three_senses_allow.txt`e yazılır. Boş gerekçe kabul edilmez.

İZİN BİÇİMİ (üç parça, satır numarası YOK):

    <dosya yolu> | <çağrının kendisi> | gerekçe

⚠ TEK İZİN DOSYASI, İKİ SINIF (2026-08-22). Aynı biçim ÖMÜR DÖNGÜSÜ sınıfını
da kapsar; satırın orta parçası orada ses çağrısı yerine `withAnimation(…
repeatForever …)` satırıdır. İKİNCİ BİR İZİN DOSYASI AÇILMAZ — "dört kopya
kaçınılmaz olarak dört farklı gerçeğe ayrışır". Bayatlık ölçümü bu yüzden
İKİ kümenin BİRLEŞİMİNE bakar (bkz. `canli_anahtarlar`).

⚠ DÜRÜST SINIR: anahtar imza-tabanlı olduğu için AYNI dosyadaki BİREBİR AYNI
çağrı tek anahtara iner. Yani `TerminalMerchantsCard`taki iki `.tab` çağrısı
tek satırla kapanır — ve o dosyaya eklenecek ÜÇÜNCÜ bir aynı çağrı da sessizce
kapsanır. Bu bilinçli bir takas: satır-tabanlı anahtar iki turda iki kez
bayatladı (yorum eklemek bile kaydırıyordu) ve sürekli yanlış-sebeple kırılan
bir kapı, görmezden gelinen bir kapıya dönüşür. Hassasiyetten bir tutam verip
SAĞLAMLIK alındı.
"""

import io
import os
import re
import sys

KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "CryptoHighway")
IZIN = os.path.join(os.path.dirname(os.path.abspath(__file__)), "three_senses_allow.txt")

# 🔴 KÖR NOKTA KAPANDI (2026-08-17): regex yalnız `play(` ve `playEnhanced(`
# arıyordu; `SFXManager` DÖRT ayrı çalma ailesi sunuyor ve alet ikisini HİÇ
# görmüyordu — en çok da `playAttackThrottled`ı, yani OYUNUN EN SIK ÇALAN SESİNİ
# (tap yolu). V12 landing'inde yakalandı: yeni bir ses çağrısı eklendi ama sayı
# 208'de KALDI. Ölçemediği şeyi ölçtüğünü sanan alet, en tehlikeli alettir.
SES = re.compile(r"SFXManager\.shared\.play\w*\(")

# Haptiğin gelebileceği ALTI yol (yukarıdaki gerekçede sayıldı).
HAPTIK = re.compile(
    r"haptic:"                                   # 1 + 2 (ternary dâhil)
    r"|HapticManager\.fire"                      # 3
    r"|hapticFeedback\("                         # 3
    r"|signatureHaptic\("                        # 4
    r"|emitDefaultHaptic:\s*true"                # 5
    r"|UIImpactFeedbackGenerator"                # 6
    r"|UINotificationFeedbackGenerator"          # 6
    r"|SFXManager\.shared\.haptic\("
    # 7 — ÖNCEDEN YARATILMIŞ generator ÖRNEĞİ üzerinden çağrı. 2026-08-17'de
    #     bulundu: `haptic.impactOccurred()` · `heavyHaptic` · `lightFeedback` ·
    #     `heavyFeedback`. Tip adını (UIImpact...) aramak YETMİYOR çünkü
    #     örnek başka yerde kurulup burada YALNIZ çağrılıyor.
    r"|\.impactOccurred\(|\.notificationOccurred\(|\.selectionChanged\("
    # 8 — HAPTİĞİ KENDİ İÇİNDE TAŞIYAN ses API'si: `playEquip` tier'a göre
    #     yükselen seremoni çalıyor (Standard klik → Primal "üçlü titreşim
    #     kaskadı"). Çağrı yerinde ayrı haptik BEKLENMEZ.
    r"|SFXManager\.shared\.playEquip\("
)

# Pencere DEĞİL, BLOK: ses çağrısını çevreleyen kapanış/fonksiyon gövdesi
# kabaca ±BAGLAM satırdır. Primal kaskadı (6) bu yüzden geniş tutuldu.
BAGLAM = 24


# ── YORUM SÖKÜCÜ
#
# 🔴 KUSUR (2026-08-22): eski sökücü YALNIZ satır-BAŞI `//` `*` `/*` atıyordu.
# Satır-İÇİ yorum ölçüme giriyordu ve şöyle görünüyordu: ömür-döngüsü sütunu
# `repeatForever 13 isabet` basıyordu, gerçek çağrı sayısı ise 10'du. Üç sahte
# isabetin üçü de FocusChamberEnvironment'ın kendi ALAN YORUMLARIYDI —
#     @State private var breath: CGFloat = 0     // ambient nefes (repeatForever)
# yani alet, kodun KENDİSİNİ ANLATAN cümlesini kod sanıyordu. Bu, bu oturumun
# demir kuralının tam örneği: **BİR YORUM, KODU TAKLİT EDEBİLİR.**
#
# ÇÖZÜM: bu depoda ZATEN kanıtlanmış tırnak-farkında sökücü
# (`tools/numbers/misafir_odeme_koprusu_guard.py` SEMBOL `kodu_ayikla`). İKİZ
# YAZMIYORUZ — aynı sözleşme, aynı biçim. Tek fark: blok yorumu SİLİNMEZ, aynı
# sayıda `\n` ile DEĞİŞTİRİLİR; çünkü bu aletin haptik ve ışık sütunları satır
# indeksi ile konum basıyor ve satır kaydırmak raporu yalancı yapardı.
def _blok_yorumlarini_sok(src):
    return re.sub(r"/\*[\s\S]*?\*/", lambda m: "\n" * m.group(0).count("\n"), src)


def kodu_ayikla(src):
    """Yorumlar ölçüme girmez: bu depo kararlarını yorumda uzun uzun yazıyor ve
    o yorumlar hem haptik çağrılarını hem `repeatForever`ı ALINTILIYOR.
    Yorumu kanıt saymak, olmayan bir haptiği var göstermek olurdu.

    Tırnak farkındalığı: `//` bir dize literalinin İÇİNDEYSE (ondan önceki
    tırnak sayısı TEK ise) satır olduğu gibi bırakılır — yoksa `"http://…"`
    taşıyan gerçek kod satırları sessizce yutulurdu."""
    src = _blok_yorumlarini_sok(src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def kod_satirlari(metin):
    """Satır indeksi KORUNUR (haptik/ışık sütunları konum basıyor)."""
    return kodu_ayikla(metin).split("\n")


# ── İZİN ANAHTARI: dosya + ÇAĞRININ KENDİSİ, satır numarası DEĞİL.
#
# 🔴 İLK TASARIM SATIR NUMARASINA ÇİVİLİYDİ VE İKİ TURDA İKİ KEZ BAYATLADI
# (2026-08-17): yalnızca bir YORUM eklemek `LFAPlayView`in satırlarını kaydırdı,
# izin satırı geçersizleşti, kapı kırıldı. Kapı doğru şeyi söylüyordu ama
# YANLIŞ SEBEPLE — ve böyle bir kapı zamanla "görmezden gelinen kapı" olur.
# Anahtar artık taşınmaya dayanıklı: aynı dosyada aynı ses çağrısı.
def izin_anahtari(rel_yol, cagri_metni):
    return f"{rel_yol}|{cagri_metni.strip()}"


def izinleri_oku():
    izin = {}
    if not os.path.exists(IZIN):
        return izin
    for satir in io.open(IZIN, encoding="utf-8"):
        s = satir.strip()
        if not s or s.startswith("#"):
            continue
        # Biçim: <dosya> | <çağrı> | gerekçe   (üç parça)
        parcalar = [p.strip() for p in s.split("|")]
        if len(parcalar) < 3:
            continue
        yol, cagri, gerekce = parcalar[0], parcalar[1], "|".join(parcalar[2:]).strip()
        if not gerekce:
            continue
        izin[izin_anahtari(yol, cagri)] = gerekce
    return izin


def tara():
    sesli = 0
    hapticsiz = []
    for d, _, fs in os.walk(KOK):
        for f in sorted(fs):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(d, f)
            satirlar = kod_satirlari(io.open(p, encoding="utf-8").read())
            for i, l in enumerate(satirlar):
                if not SES.search(l):
                    continue
                sesli += 1
                blok = "\n".join(satirlar[max(0, i - BAGLAM):i + BAGLAM + 1])
                if not HAPTIK.search(blok):
                    rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
                    cagri = l.strip()
                    # (anahtar, gösterilecek konum, çağrı metni)
                    hapticsiz.append((izin_anahtari(rel, cagri), f"{rel}:{i + 1}", cagri[:78]))
    return sesli, hapticsiz


# ═══════════════════════════════════════════════════════════════════════════════
# SINIF 2 — ÖMÜR DÖNGÜSÜ (kapı)
#
# 🔴 KAPATILAN KUSUR (2026-08-22). Eski kapı DOSYA seviyesindeydi; gövdesi tek
# bir soruydu:  `(saglam if "onDisappear" in tam else kirik)`.  Yani şu üçünü
# BİRBİRİNDEN AYIRT ETMİYORDU — üçü de YEŞİL geçiyordu:
#
#   · dosyada 3 sonsuz animasyon + 1 ALAKASIZ `.onDisappear { … }`
#   · `.onDisappear`ın çağırdığı temizleyiciden `disablesAnimations` SİLİNSE
#   · snap BAŞKA bir değişkeni sıfırlasa, sürücü dönmeye DEVAM etse
#
# Üçü de gerçek bir pil vergisidir ([[feedback-animation-lifecycle]]): ekrandan
# çıkan view'ın `repeatForever` döngüsü SwiftUI ağacında yaşamaya devam eder,
# hızlı sekme geçişlerinde hayalet döngüler birikir (LFAPlayView'in kendi
# 2026-05-10 yorumu bunu ölçmüş). Ve `Transaction(disablesAnimations)` snap'i
# eski kapıda HİÇ SORULMUYORDU — oysa ara kareyi yiyen tek şey odur.
#
# 🔴 NEDEN "±N SATIR PENCERESİ" DEĞİL: ölçüldü — bugünkü 10 SAĞLAM çağrının
# 5'ini KIRMIZI yapıyor. Çünkü doğru kod ÇİFT hâlinde yazılıyor:
# `.onDisappear { stopAmbient() }` çağrıdan 384 satır uzakta, snap ise
# `stopAmbient()` GÖVDESİNDE (aynı desen CoachmarkEngine `stopPulse`). 5 sahte
# alarmla doğan kapı ya geri alınır ya izin listesi 5 DOĞRU satırla şişer;
# ikisi de kapıyı değersizleştirir.
#
# ÇÖZÜM — FONKSİYON ÇİFTİ, üç ayaklı, ÇAĞRI seviyesinde:
#   (1) `repeatForever`ı SARAN `withAnimation(…) { … }` bulunur; kapanıştaki
#       atamalar o çağrının SÜRÜCÜLERİdir.
#   (2) dosyadaki her `.onDisappear { … }` okunur; blok bir temizleyici
#       ÇAĞIRIYORSA aynı dosyadaki `func <ad>` gövdesi BİR SEVİYE çözülür —
#       384 satırlık mesafeyi kapatan tek şey budur.
#   (3) o kapsamda `disablesAnimations` var mı VE `withTransaction { … }`
#       içinde SÜRÜCÜNÜN KENDİSİ sıfırlanıyor mu.
# Üçünden biri düşerse O ÇAĞRI kırıktır — dosya değil.


def swift_yollari():
    """Yalnız ./CryptoHighway altı. Türetilmiş kopyalar (build/ altındaki
    ~20.900 .swift) KÖK'ün dışındadır; yine de savunma amaçlı elenir."""
    yollar = []
    for d, _, fs in os.walk(KOK):
        if any(x in d for x in (os.sep + "build" + os.sep, "DerivedData",
                                os.sep + "Pods" + os.sep)):
            continue
        for f in sorted(fs):
            if f.endswith(".swift"):
                yollar.append(os.path.join(d, f))
    return yollar


def _metinleri_maskele(kod):
    """Dize literallerinin İÇİ boşluğa çevrilir (uzunluk ve satır sayısı AYNEN
    korunur). Yapısal tarama parantez/ayraç dengesine dayanıyor ve tek bir
    `Text("{")` o dengeyi bozup taramayı sessizce kaydırırdı."""
    out = list(kod)
    icinde = False
    i, n = 0, len(kod)
    while i < n:
        c = kod[i]
        if icinde and c == "\\":
            if i + 1 < n and out[i + 1] != "\n":
                out[i] = " "
                out[i + 1] = " "
            i += 2
            continue
        if c == '"':
            icinde = not icinde
        elif icinde and c != "\n":
            out[i] = " "
        i += 1
    return "".join(out)


def _kapali_blok(kod, i, ac="{", kap="}"):
    """i = AÇILIŞ karakterinin indeksi. (gövde, kapanış indeksi) döner."""
    d = 0
    for k in range(i, len(kod)):
        if kod[k] == ac:
            d += 1
        elif kod[k] == kap:
            d -= 1
            if d == 0:
                return kod[i:k + 1], k
    return "", -1


# `x = …` (atama). `==` `>=` `+=` gibi ikili işleçler DIŞARIDA: onlardan önce
# gelen karakter tanımlayıcı ya da boşluk değildir.
ATAMA = re.compile(r"(?:^|[\s{;(,])((?:self\.)?[A-Za-z_]\w*(?:\.\w+)*)\s*=(?![=~])")


def _atananlar(govde):
    return {m.group(1).split(".")[-1] for m in ATAMA.finditer(govde)}


def _fonksiyon_govdeleri(yapi):
    """Aynı dosyadaki `func <ad>(…) { … }` gövdeleri (aşırı yükleme birikir)."""
    govdeler = {}
    for m in re.finditer(r"\bfunc\s+([A-Za-z_]\w*)\s*(?:<[^>{]*>)?\s*(?=\()", yapi):
        j = yapi.find("(", m.end() - 1)
        if j < 0:
            continue
        _, pson = _kapali_blok(yapi, j, "(", ")")
        if pson < 0:
            continue
        k = yapi.find("{", pson)
        # İmza kuyruğu KISADIR (`-> some View`, `async throws`, `where …`).
        # GÖVDESİZ bildirim (protokol gereği) uzağa sıçrar ve BAŞKASININ
        # gövdesini bu ada yazardı — o yüzden aralık sınırlı ve `}` içeremez.
        if k < 0 or k - pson > 200 or "}" in yapi[pson + 1:k]:
            continue
        govde, _ = _kapali_blok(yapi, k)
        if govde:
            govdeler[m.group(1)] = govdeler.get(m.group(1), "") + "\n" + govde
    return govdeler


def _bitisik_kapanis(kod, pson):
    """`)`den HEMEN sonra gelen sondaki kapanış `{ … }`. Aradaki tek şey boşluk
    olabilir.

    🔴 SINIRSIZ `find("{")` YANLIŞ ÇİFT KURAR: kapanışı OLMAYAN bir
    `withAnimation(.spring())` ifadesinde arama İLERİ SIÇRAYIP alakasız bir
    bloğu yakalar ve o dev aralık, ilerideki bir `repeatForever`ı YANLIŞ
    sürücüye bağlardı — kapı doğru şeyi YANLIŞ SEBEPLE söylerdi."""
    k = kod.find("{", pson)
    if k < 0 or kod[pson + 1:k].strip():
        return "", -1
    return _kapali_blok(kod, k)


def _gecis_govdeleri(kapsam):
    """`withTransaction(t) { … }` / `withAnimation(nil) { … }` kapanışları —
    yani ANİMASYONSUZ snap'in gerçekten değer bastığı yer."""
    for m in re.finditer(r"withTransaction\s*\(|withAnimation\s*\(\s*nil\s*\)", kapsam):
        j = kapsam.find("(", m.start())
        _, pson = _kapali_blok(kapsam, j, "(", ")")
        if pson < 0:
            continue
        govde, _ = _bitisik_kapanis(kapsam, pson)
        if govde:
            yield govde


def dosya_omru(kod):
    """Bir Swift KAYNAĞININ her `repeatForever` ÇAĞRISINI hükme bağlar.

    Dosya yolundan BAĞIMSIZ — bu yüzden SENTETİK girdiyle sınanabilir. Vakum
    çapası GÜNÜN DURUMUNA değil DEDEKTÖRÜN ÇALIŞTIĞINA bakmalı; bu oturumda
    bir nöbet `expect(KONUM).toBe(-1)` yazıp düzeltmeyi CEZALANDIRMIŞTI.

    Döner: [(cagri_metni, saglam_mi, sebep)]
    """
    if "repeatForever" not in kod:      # ucuz eleme: maskeleme yalnız aday dosyada
        return []
    yapi = _metinleri_maskele(kod)
    if "repeatForever" not in yapi:     # yalnız bir dize literalinin İÇİNDEYMİŞ
        return []

    fonks = _fonksiyon_govdeleri(yapi)

    # (2) + (3a) — onDisappear kapsamları ve GERÇEK snap'ler
    ond_sayisi, snap_sayisi = 0, 0
    snap_baglari = set()
    # İKİ BİÇİM de sayılır. `.onDisappear(perform: handleOnDisappear)` bu depoda
    # GERÇEKTEN kullanılıyor (Market.swift) ve yalnız `\.onDisappear\s*\{` arayan
    # bir dedektör onu GÖRMEZ — o dosyaya bir gün `repeatForever` girdiğinde
    # nöbet SAHTE ALARM verirdi. Sahte alarmla doğan kapı geri alınır.
    for m in re.finditer(r"\.onDisappear\s*(?=[({])", yapi):
        ond_sayisi += 1
        if yapi[m.end()] == "{":
            govde, _ = _kapali_blok(yapi, m.end())
        else:
            govde, _ = _kapali_blok(yapi, m.end(), "(", ")")
        kapsam = govde
        # BİR seviye çözüm: temizleyici. Çıplak ad da kabul edilir —
        # `stopAmbient()` kadar `perform: handleOnDisappear` de bir çağrıdır.
        for ad in set(re.findall(r"\b[A-Za-z_]\w*", govde)):
            if ad in fonks:
                kapsam += "\n" + fonks[ad]
        if "disablesAnimations" not in kapsam:
            continue
        snap_sayisi += 1
        for g in _gecis_govdeleri(kapsam):
            snap_baglari |= _atananlar(g)

    # (1) — `withAnimation(…) { … }` aralıkları
    araliklar = []
    for m in re.finditer(r"withAnimation\s*\(", yapi):
        j = m.end() - 1
        _, pson = _kapali_blok(yapi, j, "(", ")")
        if pson < 0:
            continue
        govde, kson = _bitisik_kapanis(yapi, pson)
        if govde:
            araliklar.append((j, kson, govde))

    satirlar = kod.split("\n")
    hukumler = []
    for m in re.finditer(r"repeatForever", yapi):
        i = m.start()
        saran = None
        for j, kson, govde in araliklar:
            if j < i < kson and (saran is None or j > saran[0]):
                saran = (j, kson, govde)          # iç içeyse EN İÇTEKİ
        cagri = satirlar[kod.count("\n", 0, i)].strip()[:110]

        if saran is None:
            hukumler.append((cagri, False,
                             "saran `withAnimation(…)` YOK — `.animation(…)` biçimindeki "
                             "sonsuz döngünün onDisappear snap'i olamaz (sürücü çözülemedi)."))
            continue
        surucular = _atananlar(saran[2])
        if not surucular:
            hukumler.append((cagri, False,
                             "`withAnimation` kapanışında ATAMA okunamadı — sürücü çözülemedi."))
        elif ond_sayisi == 0:
            hukumler.append((cagri, False, "dosyada `.onDisappear` YOK."))
        elif snap_sayisi == 0:
            hukumler.append((cagri, False,
                             "`.onDisappear` VAR ama hiçbiri `Transaction(disablesAnimations)` "
                             "snap'ine ulaşmıyor (çağırdığı temizleyici gövdesi dâhil)."))
        else:
            acik = sorted(surucular - snap_baglari)
            if acik:
                hukumler.append((cagri, False,
                                 "sürücü " + ", ".join("`%s`" % a for a in acik) +
                                 " hiçbir snap kapanışında sıfırlanmıyor — ekrandan "
                                 "çıkınca DÖNMEYE DEVAM EDER."))
            else:
                hukumler.append((cagri, True, ""))
    return hukumler


def omur_dongusu():
    """(toplam_cagri, kirik, dosya_sayisi, taranan) — kirik: (anahtar, rel, cagri, sebep)."""
    toplam, dosya_sayisi, kirik = 0, 0, []
    yollar = swift_yollari()
    for p in yollar:
        kod = kodu_ayikla(io.open(p, encoding="utf-8", errors="replace").read())
        hukumler = dosya_omru(kod)
        if not hukumler:
            continue
        dosya_sayisi += 1
        toplam += len(hukumler)
        rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
        for cagri, saglam, sebep in hukumler:
            if not saglam:
                kirik.append((izin_anahtari(rel, cagri), rel, cagri, sebep))
    return toplam, kirik, dosya_sayisi, len(yollar)


# ── 🔴 VAKUM ÇAPASI — sentetik girdi, GÜNÜN DURUMU DEĞİL.
#    "Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olabilir": yol yanlışsa,
#    sökücü körse ya da desen bozuksa bu alet 0 çağrı bulur ve "temiz" der.
#    Aşağıdaki yedi iddia depo TERTEMİZ olsa bile kırılabilir — kanıtladıkları
#    şey deponun hâli değil, DEDEKTÖRÜN GÖRÜYOR OLMASIDIR.
_S_GOVDE = """
struct ZzzSentetik: View {
    @State private var sentetikNefes: CGFloat = 0
    var body: some View {
        Color.clear
            .onAppear { startZzz() }
%s
    }
    private func startZzz() {
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            sentetikNefes = 1
        }
    }
%s
}
"""
_S_SNAP = """    private func stopZzz() {
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) { %s = 0 }
    }
"""


def _sentetik(onder, snap_hedefi):
    return _S_GOVDE % (onder, "" if snap_hedefi is None else _S_SNAP % snap_hedefi)


def _kendini_sina():
    ond = "            .onDisappear { stopZzz() }"
    iddialar = [
        ("sağlam çift (384 satır uzaktaki temizleyici çözülüyor)",
         _sentetik(ond, "sentetikNefes"), 1, 0),
        ("snap'ten `disablesAnimations` sökülünce KIRMIZI",
         _sentetik(ond, "sentetikNefes").replace("t.disablesAnimations = true", ""), 1, 1),
        ("snap BAŞKA değişkeni sıfırlıyorsa KIRMIZI",
         _sentetik(ond, "baskaBirSey"), 1, 1),
        ("`.onDisappear` hiç yoksa KIRMIZI",
         _sentetik("", "sentetikNefes"), 1, 1),
        ("YORUM içindeki `repeatForever` ÇAĞRI SAYILMAZ",
         _sentetik(ond, "sentetikNefes").replace(
             "    var body: some View {",
             "    // withAnimation(.linear.repeatForever(autoreverses: true)) { hayalet = 1 }\n"
             "    var body: some View {"), 1, 0),
    ]
    for ad, kaynak, beklenen_cagri, beklenen_kirik in iddialar:
        h = dosya_omru(kodu_ayikla(kaynak))
        k = [x for x in h if not x[1]]
        if len(h) != beklenen_cagri or len(k) != beklenen_kirik:
            print(f"🔴 VAKUM: dedektör sentetik iddiayı kaçırdı — {ad}"
                  f"\n     bulunan çağrı {len(h)} (beklenen {beklenen_cagri}),"
                  f" kırık {len(k)} (beklenen {beklenen_kirik})")
            return 1
    # Emsal `rail`/`misafir_odeme_koprusu_guard.py` dedektör-kör kapısı.
    if kodu_ayikla("// let x = 1").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    if not kodu_ayikla('let u = "http://x"  ').strip():
        print("🔴 DEDEKTÖR KÖR: sökücü dize içindeki `//`yi yorum sandı, KODU YUTTU.")
        return 1
    if "{" in _metinleri_maskele('let s = "{ }"'):
        print("🔴 DEDEKTÖR KÖR: dize maskeleyici bozuk — ayraç dengesi yalan söyler.")
        return 1
    return 0


# ── SINIF 3: IŞIK sütunu — BİLGİ, kapı DEĞİL.
#    "Görsel var mı" mekanik olarak kesin cevaplanamaz (her SwiftUI değişikliği
#    bir şeyi görsel olarak oynatır). O yüzden bu sütun RAPORLANIR, build
#    KIRMAZ — ölçemediğim şeye kapı koymak, kapıyı değersizleştirir.
GORSEL = re.compile(
    r"withAnimation|showInAppToast|RealizePop|realizePop|Celebration"
    r"|Overlay|Popup|doctrineStrike|NotificationCenter\.default\.post"
)


def isik_sutunu():
    ile, ilesiz = 0, []
    for d, _, fs in os.walk(KOK):
        for f in sorted(fs):
            if not f.endswith(".swift"):
                continue
            p = os.path.join(d, f)
            satirlar = kod_satirlari(io.open(p, encoding="utf-8").read())
            for i, l in enumerate(satirlar):
                if not SES.search(l):
                    continue
                blok = "\n".join(satirlar[max(0, i - BAGLAM):i + BAGLAM + 1])
                if GORSEL.search(blok):
                    ile += 1
                else:
                    rel = os.path.relpath(p, os.path.join(KOK, "..")).replace("CryptoHighway/", "")
                    ilesiz.append(f"{rel}:{i + 1}")
    return ile, ilesiz


def main():
    strict = "--strict" in sys.argv

    # 🔴 HER NÖBETİN İLK TESTİ VAKUM KORUMASIDIR — ölçüm başlamadan önce.
    if _kendini_sina():
        return 1

    sesli, hapticsiz = tara()
    izin = izinleri_oku()
    omur_toplam, omur_kirik, omur_dosya, omur_taranan = omur_dongusu()

    print(f"\n═══ ÜÇ-DUYU DOKTORU")
    print(f"    ses çağrısı: {sesli}  ·  haptik eşlikli: {sesli - len(hapticsiz)}"
          f"  ·  haptiksiz: {len(hapticsiz)}")

    gerekcesiz = [x for x in hapticsiz if x[0] not in izin]
    # İzin dosyası TEK'tir (ikiz yaratılmaz): hem haptiksiz ses çağrıları hem
    # ömür-döngüsü çağrıları aynı üç-parçalı biçimi kullanır. Bayatlık ölçümü
    # bu yüzden İKİ kümenin BİRLEŞİMİNE bakar — yoksa ömür izinleri doğdukları
    # gün "bayat" ilan edilirdi.
    canli_anahtarlar = {x[0] for x in hapticsiz} | {x[0] for x in omur_kirik}
    kayip_izin = [k for k in izin if k not in canli_anahtarlar]

    if hapticsiz:
        print("\n─── HAPTİKSİZ SES ÇAĞRILARI\n")
        for anahtar, konum, cagri in hapticsiz:
            g = izin.get(anahtar)
            isaret = "✅" if g else "🔴"
            print(f"  {isaret} {konum}")
            print(f"      {cagri}")
            if g:
                print(f"      gerekçe: {g}")

    if kayip_izin:
        print("\n─── ⚠ BAYAT İZİN SATIRI (o site artık haptiksiz değil ya da silindi)\n")
        for k in kayip_izin:
            print(f"  {k.replace('|', '  →  ')}")
        print("  → `tools/feel/three_senses_allow.txt`ten düşülmeli (bayat izin,"
              "\n    gerçek bir gerilemeyi gizleyebilir).")

    if gerekcesiz:
        print(f"\n🔴 GEREKÇESİZ {len(gerekcesiz)} SİTE — her biri ya haptik alacak ya"
              "\n   `tools/feel/three_senses_allow.txt`e GEREKÇESİYLE yazılacak.")
        print("   'Her sese haptik' KURAL DEĞİLDİR (şerit titremez); kural şudur:"
              "\n   haptiksizlik bir KARAR olmalı, kaza değil.")
        if strict:
            return 1
    else:
        print("\n✅ Gerekçesiz haptiksiz ses çağrısı yok.")

    # ── SINIF 2 — ÖMÜR DÖNGÜSÜ (kapı, ÇAĞRI seviyesi)
    print(f"\n─── ÖMÜR DÖNGÜSÜ  ·  repeatForever {omur_toplam} ÇAĞRI /"
          f" {omur_dosya} dosya  ·  {omur_taranan} Swift dosyası tarandı"
          f"\n     ÇAĞRI seviyesi (dosya DEĞİL)")

    # 🔴 VAKUM: 0 "temiz" DEĞİLDİR — yol yanlışsa ya da desen bozuksa tarama da
    #    TAM OLARAK böyle görünür (`all([])` şekli). Emsal eşiği
    #    `misafir_odeme_koprusu_guard.py`den: bu depo 400'ün ÇOK üstünde.
    if omur_taranan < 400:
        print(f"🔴 VAKUM: yalnız {omur_taranan} Swift dosyası tarandı — yol yanlış"
              f"\n   (KÖK: {KOK}).")
        return 1
    if omur_toplam == 0:
        print("🔴 VAKUM: hiç `repeatForever` ÇAĞRISI bulunamadı — tarama boşa koştu.")
        return 1

    omur_gerekcesiz = [x for x in omur_kirik if x[0] not in izin]
    if omur_kirik:
        print("\n🔴 ÖMÜR DÖNGÜSÜ KIRIK ÇAĞRILAR — üç ayak: onDisappear ·"
              " Transaction(disablesAnimations) · SÜRÜCÜ BAĞI\n")
        for anahtar, rel, cagri, sebep in omur_kirik:
            g = izin.get(anahtar)
            print(f"  {'✅' if g else '🔴'} {rel}")
            print(f"      {cagri}")
            print(f"      → {sebep}")
            if g:
                print(f"      gerekçe: {g}")
    else:
        print(f"   ✅ {omur_toplam}/{omur_toplam} çağrı: sarmalayan `withAnimation`"
              " sürücüsü, `.onDisappear`ın ulaştığı"
              "\n      `Transaction(disablesAnimations)` snap'inde ADIYLA sıfırlanıyor.")

    if omur_gerekcesiz:
        print(f"\n🔴 GEREKÇESİZ {len(omur_gerekcesiz)} SONSUZ ANİMASYON — her biri ya"
              " snap alacak ya\n   `tools/feel/three_senses_allow.txt`e GEREKÇESİYLE"
              " yazılacak (boş gerekçe kabul edilmez).")

    # ── SINIF 3 — IŞIK (bilgi)
    isikli, isiksiz = isik_sutunu()
    print(f"\n─── IŞIK SÜTUNU (bilgi, kapı değil)  ·  görsel eşlikli {isikli}"
          f" · eşliksiz {len(isiksiz)}")
    if isiksiz:
        print("   ⓘ Eşliksiz sayılanların çoğu MEŞRUDUR (sekme sesi görsel istemez);"
              "\n     bu sütun kapı DEĞİL çünkü 'görsel var mı' mekanik olarak kesin"
              "\n     cevaplanamaz. Ölçemediğim şeye kapı koymak kapıyı değersizleştirir.")

    if strict and (kayip_izin or omur_gerekcesiz):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
