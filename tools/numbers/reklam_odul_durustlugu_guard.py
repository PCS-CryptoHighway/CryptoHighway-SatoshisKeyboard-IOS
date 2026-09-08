#!/usr/bin/env python3
"""
REKLAM ÖDÜL DÜRÜSTLÜĞÜ — taç, ÖLÇÜLEN bakiye artışından sonra atılır.
(2026-09-08, indeks:3.0 / ADIM 0 kalem 0.4 · Ç12)

═══ KUSUR NEYDİ (ölçüldü, iddia değil) ════════════════════════════════════════
İKİ AYRI DELİK, ikisi de canlı ve ikisi de oyuncunun dikkatini karşılıksız
bırakıyordu:

① RAY, SUNUCUNUN HÜKMÜNÜ HİÇ SORMUYORDU.
   `caravan.route.ts:24` `GET /caravan/ad-reward/status` yayınlıyor ve
   `getAdPlacementStatuses` GRANT yolunun kullandığı kapıların AYNISINI okuyup
   `remainingToday` · `suppressed` · `available` döndürüyor. iOS'ta bu uca
   yapılan çağrı sayısı ÖLÇÜLDÜ: **SIFIR**. `refreshAvailability()` yalnız
   `ADS_ENABLED` bayrağına ve SDK'nın `isReady`ine bakıyordu.
   ⇒ Günlük hakkını doldurmuş oyuncu ve `subscriberSuppressed` bir
     placement'ta ABONE oyuncu kartı görüyor, reklamı sonuna kadar izliyor,
     hiçbir şey almıyordu. Sunucunun kendi sözleşmesi bunu yasaklıyordu:
     *"İstemci sözleşmesi: cevap gelmezse KART RENDER EDİLMEZ. Sayı uydurmak
     yasak, susmak serbest."*

② TAÇ, ÖDÜLDEN ÖNCE ATILIYORDU.
   `RewardedAdManager.handle(.rewarded)` `.purchaseAscension` post'unu
   KOŞULSUZ atıyordu. Ama ödül orada DOĞMAZ: sunucuda doğar ve üç kapıdan
   geçer (SSV doğrulaması · günlük hak · abone bastırma). Yani yukarıdaki
   oyuncu bir TAÇ TÖRENİ görüyor ve bakiyesi kıpırdamıyordu.
   Ç12'nin hükmü tektir: **kutlama = bakiye deltası.**

═══ NİYE MEVCUT KUTLAMA NÖBETİ YETMİYORDU ════════════════════════════════════
`kutlama_kanit_guard`ın D kapısı ("makbuz önce, tören sonra") kapsamını
`import StoreKit` eden dosyalarla SINIRLIYOR — ve doğru yapıyor, çünkü orada
ölçtüğü şey gerçek-para makbuzu. Reklam yolu StoreKit'e dokunmaz; yasa
küreseldi, KAPSAM dardı ([[feedback_arac_kapsami]]). Bu nöbet o boşluktur.

═══ NİYE "SAYI" DEĞİL "SAHİPLİK" ÖLÇÜLÜYOR ══════════════════════════════════
Töreni kimin attığı bir üslup meselesi değil bir DOĞRULUK meselesidir: taç
ancak bakiyeyi GÖREN taraf tarafından atılabilir. `RewardedAdManager`
bakiyeyi görmez — orada atılan her taç, tanımı gereği ölçülmemiş bir
kutlamadır. Nöbet bu yüzden "kaç post var" diye sormaz; **hangi dosyanın
atmaya HAKKI var** diye sorar.

═══ VAKUM KORUMASI ═══════════════════════════════════════════════════════════
Sembol taşınırsa hiçbir şey bulunmaz ve "ihlal yok" denirdi. Üç çapa (yönetici
· ray · servis) ÖNCE aranır; biri yoksa çıkış 2. Tablolar sayılır.

Kullanım:  python3 tools/numbers/reklam_odul_durustlugu_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]

YONETICI = "CryptoHighway/Service/Ads/RewardedAdManager.swift"
RAY = "CryptoHighway/Service/Ads/RewardedAdsRail.swift"
SERVIS = "CryptoHighway/Service/BackendService/AdRewardStatusService.swift"

TAC = ".purchaseAscension"
IZIN = "sunucuIzinVeriyor"
TOREN_FN = "toreniAt"

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
COPY = ["ads.tribute.title", "ads.tribute.sub",
        "ads.reward.pending.title", "ads.reward.pending.body"]

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
BICIM = re.compile(r"%(?:\d+\$)?[@dfsu]")


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU: bu nöbetin koruduğu dosyaların gerekçe yorumları yasakladığı
    sembolleri ALINTILIYOR (`RewardedAdManager`ın kendi notu
    `.purchaseAscension`ı adıyla anıyor). Soyulmazsa nöbet kendi
    dokümantasyonunu ihlal sayardı ([[feedback_yorum_kodu_taklit_eder]]).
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


def _govde(kod, desen):
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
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
    kod = {}
    for ad, bagil in (("yonetici", YONETICI), ("ray", RAY), ("servis", SERVIS)):
        p = KOK / bagil
        if not p.exists():
            print(f"🔴 VAKUM: dosya yok — {bagil}")
            print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
            return 2
        kod[ad] = _yorum_soy(p.read_text(encoding="utf-8"))

    tablolar = {a: _tablo_oku(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · TAÇ YÖNETİCİDE ATILAMAZ (bakiyeyi görmeyen taraf) ══════════
    n_tac = kod["yonetici"].count(TAC)
    if n_tac:
        ihlal.append(
            f"`{YONETICI}` `{TAC}` töreni atıyor ({n_tac} kez). O dosya BAKİYEYİ "
            "GÖRMEZ; orada atılan taç tanımı gereği ölçülmemiş bir kutlamadır. "
            "Ödülden önce atılan kutlama kanıtlanmış bir yalandır (Ç12).")

    # ═══ Y2 · RAY SUNUCUNUN HÜKMÜNÜ SORAR ════════════════════════════════
    if IZIN not in kod["yonetici"]:
        ihlal.append(
            f"`{IZIN}` YOK — ray sunucunun `available` hükmünü sormuyor. "
            "Günlük hakkı dolmuş ya da bastırılmış oyuncuya kart çizilir ve "
            "dikkati karşılıksız kalır.")
    else:
        hazirlik = _govde(kod["yonetici"],
                          re.compile(r"func\s+refreshAvailability\s*\("))
        if hazirlik is None:
            print("🔴 VAKUM: `refreshAvailability` gövdesi ayrıştırılamadı.")
            return 2
        if IZIN not in hazirlik:
            ihlal.append(
                f"`refreshAvailability` `{IZIN}` kapısını KULLANMIYOR — sunucu "
                "durumu okunuyor ama görünürlük kararına girmiyor (ölü ölçüm).")

        izin_govde = _govde(kod["yonetici"],
                            re.compile(r"func\s+" + IZIN + r"\s*\("))
        if izin_govde is None:
            print(f"🔴 VAKUM: `{IZIN}` gövdesi ayrıştırılamadı.")
            return 2
        # ═══ Y3 · FAIL-CLOSED: durum yoksa cevap HAYIR ═══════════════════
        if "return false" not in izin_govde:
            ihlal.append(
                f"`{IZIN}` durum YOKKEN kapanmıyor (fail-closed değil) — cevap "
                "gelmeden kart çizilirse istemci sunucunun bilmediği bir söz verir.")
        if "available" not in izin_govde:
            ihlal.append(
                f"`{IZIN}` sunucunun `available` hükmünü OKUMUYOR — kuralı "
                "istemcide yeniden hesaplamak, birinin sessizce bayatlaması demektir.")

    # 🔴 TAM EŞLEŞME (MR7 ilk turda kaçtı): `"/caravan/ad-reward/statusMUT"`
    #    alt dize olarak doğru yolu İÇERİYOR ve alt-dize araması yeşil kalıyordu.
    #    Yol bir ÖNEK değil bir ADRESTİR ([[feedback_varlik_sorgusu_kordur]]).
    if '"/caravan/ad-reward/status"' not in kod["servis"]:
        ihlal.append(
            f"`{SERVIS}` `/caravan/ad-reward/status` ucunu çağırmıyor — sunucu "
            "sözleşmesi tüketilmiyor.")

    # ═══ Y4 · TÖREN YALNIZ ÖLÇÜLEN DELTADAN SONRA ════════════════════════
    if TAC not in kod["ray"]:
        ihlal.append(
            f"`{RAY}` töreni HİÇ atmıyor — ödül gerçekten düştüğünde oyuncu "
            "hiçbir şey görmez (sessiz kazanım da bir kayıptır).")
    else:
        toren = _govde(kod["ray"], re.compile(r"func\s+" + TOREN_FN + r"\s*\("))
        if toren is None:
            print(f"🔴 VAKUM: `{TOREN_FN}` gövdesi ayrıştırılamadı.")
            return 2
        dis = kod["ray"].count(TAC) - toren.count(TAC)
        if dis > 0:
            ihlal.append(
                f"`{RAY}` töreni `{TOREN_FN}` DIŞINDA da atıyor ({dis} kez) — "
                "delta ölçülmeden atılan ikinci bir tören yolu açılmış.")
        # Delta karşılaştırması gerçekten var mı
        gozlem = _govde(kod["ray"], re.compile(r"\.onChange\s*\(\s*of:\s*goldMiktari\s*\)"))
        if gozlem is None:
            ihlal.append(
                "`goldMiktari` gözlemi YOK — tören bakiye artışına bağlı değil; "
                "'izleme bitti' ile 'Gold düştü' aynı şeye indirgenmiş.")
        elif ">" not in gozlem or "oncekiGold" not in gozlem:
            ihlal.append(
                "Gold gözlemi ARTIŞI karşılaştırmıyor — bakiyenin değişmesi "
                "artması demek değildir (harcama da bir değişimdir).")

    # ═══ Y5 · ZAMAN AŞIMI SUSMAZ AMA KUTLAMAZ ════════════════════════════
    kur = _govde(kod["ray"], re.compile(r"func\s+bekleyeniKur\s*\("))
    if kur is None:
        ihlal.append(
            "`bekleyeniKur` YOK — ödül gecikirse (SSV sunucudan sunucuya gelir) "
            "oyuncuya hiçbir şey söylenmez. Sessiz no-op yasak.")
    else:
        if TAC in kur:
            ihlal.append(
                "Zaman aşımı dalı TÖREN atıyor — 'henüz düşmedi' bir kutlama "
                "sebebi değildir.")
        # 🔴 "Post var mı" YETMEZ (MR5 ilk turda kaçtı): `userInfo` anahtarı
        #    bozulunca post ayakta kalıyor ama toast HİÇBİR ŞEY göstermiyor.
        #    Ölçülen şey postun VARLIĞI değil, CÜMLENİN taşınmasıdır.
        if "showInAppToast" not in kur:
            ihlal.append(
                "Zaman aşımı dalı SUSUYOR — reklamı sonuna kadar izleyip hiçbir "
                "şey görmemek, oyuncunun dikkatini karşılıksız bırakmaktır.")
        for zorunlu in ("ads.reward.pending.title", "ads.reward.pending.body"):
            if zorunlu not in kur:
                ihlal.append(
                    f"Zaman aşımı dalı `{zorunlu}` cümlesini TAŞIMIYOR — post "
                    "ayakta olsa bile oyuncu boş bir bildirim görür.")
        if '"title"' not in kur or '"message"' not in kur:
            ihlal.append(
                "Zaman aşımı toast'ının `title`/`message` alanları eksik — "
                "gövde doğru cümleyi taşısa da ekrana çıkmaz.")

    # ═══ Y6 · COPY EN+TR, BİÇİM BELİRTEÇLERİ EŞİT ════════════════════════
    for anahtar in COPY:
        en, tr = tablolar["en"].get(anahtar), tablolar["tr"].get(anahtar)
        if not en:
            ihlal.append(f"`{anahtar}` EN tablosunda YOK ya da boş.")
        if not tr:
            ihlal.append(f"`{anahtar}` TR tablosunda YOK ya da boş.")
        if en and tr:
            if en == tr:
                ihlal.append(
                    f"`{anahtar}` TR değeri EN ile BİREBİR AYNI — oyuncu ödül "
                    "cümlesini yabancı dilde okur.")
            if sorted(BICIM.findall(en)) != sorted(BICIM.findall(tr)):
                ihlal.append(
                    f"`{anahtar}` biçim belirteçleri AYRIŞIYOR (EN "
                    f"{BICIM.findall(en)} · TR {BICIM.findall(tr)}) — bir dilde "
                    "sayı basılmaz ya da çöp basılır.")
    # Tören alt satırı GELEN MİKTARI söylemeli.
    for dil in ("en", "tr"):
        d = tablolar[dil].get("ads.tribute.sub") or ""
        if d and not BICIM.search(d):
            ihlal.append(
                f"`ads.tribute.sub` {dil.upper()} değeri hiçbir SAYI taşımıyor — "
                "kutlama bakiye deltasıysa cümlesi o deltayı söylemelidir.")

    if ihlal:
        print(f"🔴 REKLAM ÖDÜL DÜRÜSTLÜĞÜ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Oyuncu dikkatini veriyor; karşılığı ya DÜŞER ve tören dürüsttür,")
        print("   ya düşmez ve söylenecek şey bir kutlama değil bir AÇIKLAMADIR.")
        return 1

    print(f"✅ Reklam ödülü dürüst: taç yalnız `{TOREN_FN}`de (ölçülen delta) · "
          f"ray sunucunun `available` hükmüne bağlı (fail-closed) · "
          f"gecikme dalı konuşuyor · {len(COPY)} anahtar EN+TR biçim-eşli")
    return 0


sys.exit(main())
