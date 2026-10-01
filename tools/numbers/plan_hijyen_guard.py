#!/usr/bin/env python3
"""
PLAN HİJYEN NÖBETİ — belge koda karşı BAYATLAYAMAZ (2026-08-21, envanter [212])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`docs/uzlastirilmis-plan-2026-08-11.md` §10 ("[ARAŞTIRILMADI] KALANLAR")
2026-08-11'de donmuştu. Kod 08-12 → 08-21 dalgalarıyla ilerledi ve 22 kalemin
10'u kapandı — ama belge hâlâ "araştırılmadı" diyordu. Yani belge her okuyanı
BİTMİŞ İŞE gönderiyordu; planın kendi kayıtlı en pahalı kusuru budur:
*"plan beni sürekli BİTMİŞ işe gönderiyordu."*

🔴 TEK SEFERLİK TEMİZLİK YETMEZ. Belge bir kez ayıklandı ve İKİ HAFTA sonra
yeniden bayatlar — çünkü onu bayatlatan şey kodun ilerlemesidir ve kod
ilerlemeye devam eder. Bu nöbet, belgedeki ÖLÇÜLEBİLİR iddiaları koda karşı
YENİDEN ÖLÇER: kod değişip belge değişmediyse KIRILIR ve hangi satırın
güncelleneceğini söyler.

⚠ Nöbetin işi belgeyi DOĞRU YAZMAK değil; belgenin SESSİZCE yanlışlaşmasını
önlemek. Kalemin kapanması iyi haberdir — ama yazıya geçmeden iyi haber değil.

═══ ÇİVİLENEN İDDİALAR (§10'da yazılı olanlar) ══════════════════════════════
Her biri belgede bir HÜKÜM olarak duruyor; burada karşılığı ölçülür.

Çıkış kodu: ihlal varsa 1.

═══ İKİNCİ GÖREV — TABAN FPS OKUMASI (2026-08-22 eklendi) ═══════════════════
Aynı kusurun performans hattındaki ikizi: GEREK-1878 *"taban FPS okuması
alınmadan hiçbir chrome ya da hareket dokunuşu land edilemez"* diyor, ama bu
kuralın hiçbir kapısı yoktu (anayasa: `mevcutKapi: "YOK"`). Sonuç ölçüldü:
`karne/` altında 32 dizin vardı ve `find karne -name 'OLCUM*'` BOŞ dönüyordu —
yani taban HİÇ alınmamışken 2026-07-23'ten bu yana iOS deposuna **479 commit**
indi. Kural sessizce çiğnendi çünkü ihlali GÖREN bir alet yoktu.

Bu nöbet artık `karne/perf-taban-*/OLCUM.md` dosyasını da okur ve eksikliği/
bayatlığı HER koşumda basar. 🔴 UYARIR, BLOKLAMAZ (çıkış kodunu DEĞİŞTİRMEZ):
bloklayıcı olsaydı her build bir cihaz oturumu ister ve MONEY IN dururdu.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)
KAYNAK = IOS_KOK / "CryptoHighway"

SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
PLAN_REL = Path("docs/uzlastirilmis-plan-2026-08-11.md")


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def kodu_ayikla(src: str) -> str:
    """Yorumları söker.

    ⚠ BU NÖBET İLK YAZIMDA HAM SAYIYORDU ve bu, deponun KAYITLI dersinin
    ihlaliydi: *"`grep -c repeatForever` yalancıdır; bu depo yasağı yorumda
    tekrar tekrar yazdığı için sayım şişer."* Aynı tuzak burada da patladı —
    `NSLocalizedString` için 19 isabet çıktı ve **19'unun 19'u YORUMDU**
    (çoğu *"NSLocalizedString KULLANILMAZ"* diyen kurallardı). Gerçek çağrı: 0.
    """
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


def isabet(desen: str, dosyalar: list[Path] | None = None, kod_only: bool = True) -> int:
    d = re.compile(desen)
    n = 0
    for y in dosyalar if dosyalar is not None else swift_dosyalari():
        g = y.read_text(encoding="utf-8", errors="replace")
        n += len(d.findall(kodu_ayikla(g) if kod_only else g))
    return n


def dosya(ad: str) -> Path | None:
    for y in swift_dosyalari():
        if y.name == ad:
            return y
    return None


# ═══ TABAN FPS OKUMASI ═══════════════════════════════════════════════════════
#
# ⚠ GLOB PYTHON'DA ÇÖZÜLÜR, KABUKTA DEĞİL. Bu kalemin ilk ölçümü tam olarak
#   burada tuzağa düştü: `ls -d karne/perf-taban*` zsh'te tırnaksız yazılınca
#   `no matches found` ile ÖLDÜ — komut hiç koşmadı, çıktı boştu ve "boş" ile
#   "bakamadım" aynı şekle sahipti. `Path.glob` böyle bir kabuk davranışı
#   taşımaz; eşleşme yoksa boş liste döner ve bunu AYIRT EDEBİLİRİZ.
#
# ⚠ `karne/` .gitignore'da (satır SEMBOL `karne/`) — bu ağacın TEK bir izlenen
#   dosyası yok. Yani taban dosyası YEREL yaşar ve başka bir makinede/temiz
#   klonda YOK görünür. Bu nöbet için tehlikesizdir çünkü "dosya yok" hâli
#   YEŞİLE değil UYARIYA gider (aşağıdaki TABAN YOK dalı); yanlış yeşil
#   üretmesi imkânsızdır. Ama Reader cihazda ölçümü aldığında sayılar
#   depoya girmez: `karne/perf-taban-*/OLCUM.md` için bir negatif desen
#   (`!karne/perf-taban-*/OLCUM.md`) gerekir. .gitignore bu turda BAŞKA bir
#   ajanın dosyası olduğu için burada değiştirilmedi.
TABAN_GLOB = "karne/perf-taban-*/OLCUM.md"
MIN_FPS_ESIK = 110.0      # kriterin birinci yarısı
HITCH_ESIK = 5.0          # ikinci yarısı (Apple'ın sabit ms/s eşiği)
BEKLENEN_OKUMA = 9        # 3 sahne (LFA Play · Terminal · Side Navigator) × 3 tekrar


def taban_olcumu_ayristir(metin: str) -> dict:
    """`OLCUM.md`yi okur: build no + ölçülen/eksik/kırmızı okumalar.

    🔴 "DOSYA VAR" ≠ "ÖLÇÜM VAR". Bu ayrıştırıcının bütün varlık sebebi budur:
    dosyanın varlığını ölçümün varlığı sanmak, deponun kayıtlı dersinin
    (*"var olmak anlamlı olmak değildir"*) bu hattaki hâli olurdu — taban
    dosyası bugün DOĞDU ama içindeki dokuz satırın dokuzu `OLCULEMEDI`.
    Bir satır ancak min fps VE hitch birlikte SAYI ise ölçülmüş sayılır.
    """
    build = None
    m = re.search(r"^BUILD:\s*(\d+)\s*$", metin, re.M)
    if m:
        build = int(m.group(1))

    olculen: list[str] = []
    eksik: list[str] = []
    kirmizi: list[str] = []
    for satir in metin.split("\n"):
        s = satir.strip()
        if not s.startswith("|"):
            continue
        h = [c.strip() for c in s.strip("|").split("|")]
        # Ölçüm satırı: ilk hücre SIRA NUMARASI. Başlık (`| # | Sahne |`),
        # ayraç (`|---|`) ve belgedeki diğer tablolar böyle elenir — sayıyı
        # nereden aldığımızı bilmeden sayı toplamak, yanlış tabloyu ölçmenin
        # sessiz yoludur.
        if len(h) < 6 or not re.fullmatch(r"\d+", h[0]):
            continue
        ad = f"{h[1]} #{h[2]}"
        try:
            mn = float(h[3])
            ht = float(h[4])
        except ValueError:
            eksik.append(ad)
            continue
        olculen.append(ad)
        if mn < MIN_FPS_ESIK or ht > HITCH_ESIK:
            kirmizi.append(f"{ad} (min {mn:g} · hitch {ht:g})")
    return {"build": build, "olculen": olculen, "eksik": eksik, "kirmizi": kirmizi}


# Ayrıştırıcının KENDİ sınavı — bilerek üç farklı hâl taşır: geçen okuma,
# eşiği düşen okuma, hiç alınmamış okuma. (VAKUM 4'te koşulur.)
TABAN_ORNEK = (
    "BUILD: 999\n"
    "| # | Sahne | Tekrar | min fps | hitch ms/s | Hüküm |\n"
    "|---|---|---|---|---|---|\n"
    "| 1 | LFA Play | 1 | 118.4 | 1.2 | PASS |\n"
    "| 2 | Terminal | 1 | 97.0 | 9.5 | FAIL |\n"
    "| 3 | Side Navigator | 1 | OLCULEMEDI | OLCULEMEDI | cihaz yok |\n"
)


def mevcut_build() -> int | None:
    """Xcode projesindeki CURRENT_PROJECT_VERSION — tabanın bayatlığı buna göre."""
    pb = IOS_KOK / "CryptoHighway.xcodeproj" / "project.pbxproj"
    if not pb.exists():
        return None
    n = [int(x) for x in re.findall(r"CURRENT_PROJECT_VERSION\s*=\s*(\d+)", pb.read_text(encoding="utf-8", errors="replace"))]
    return max(n) if n else None


def taban_uyarilari() -> list[str]:
    """UYARI üretir — İHLAL değil. Çıkış koduna DOKUNMAZ (bkz. modül başlığı)."""
    uyarilar: list[str] = []
    adaylar = sorted(IOS_KOK.glob(TABAN_GLOB))
    if not adaylar:
        uyarilar.append(
            f"TABAN YOK: `{TABAN_GLOB}` hiç yok — GEREK-1878 'taban alınmadan chrome/hareket "
            "dokunuşu land edilemez' diyor. Kural şu an ÖLÇÜSÜZ çiğneniyor.")
        return uyarilar

    y = adaylar[-1]   # en yeni tarihli dizin (ad sıralaması = tarih sıralaması)
    rel = y.relative_to(IOS_KOK)
    d = taban_olcumu_ayristir(y.read_text(encoding="utf-8", errors="replace"))

    if not d["olculen"]:
        uyarilar.append(
            f"TABAN BOŞ: `{rel}` VAR ama içinde tek bir SAYI yok ({len(d['eksik'])} satır "
            "OLCULEMEDI). Dosyanın varlığı ölçümün varlığı DEĞİLDİR — cihaz oturumu bekliyor.")
    elif len(d["olculen"]) < BEKLENEN_OKUMA:
        uyarilar.append(
            f"TABAN EKSİK: `{rel}` {len(d['olculen'])}/{BEKLENEN_OKUMA} okuma taşıyor. "
            "Eksik sahne 'sorun yok' sayılmaz; tek okuma kararsızlığı gizler.")

    if d["kirmizi"]:
        uyarilar.append(
            f"TABAN KAPISI KIRMIZI ({len(d['kirmizi'])} okuma): {', '.join(d['kirmizi'])} — "
            f"kapı min fps ≥ {MIN_FPS_ESIK:g} VE hitch ≤ {HITCH_ESIK:g} ms/s istiyor.")

    guncel = mevcut_build()
    if guncel is None:
        uyarilar.append(
            "BUILD ÖLÇÜLEMEDİ: `project.pbxproj` içinde CURRENT_PROJECT_VERSION okunamadı — "
            "tabanın bayat olup olmadığı SÖYLENEMEZ. (Bu satır 'taban taze' demek DEĞİLDİR.)")
    elif d["build"] is None:
        uyarilar.append(
            f"TABAN BUILDSİZ: `{rel}` içinde `BUILD:` satırı yok — hangi build'de ölçüldüğü "
            "bilinmeden 'sonra' okuması ile karşılaştırılamaz.")
    elif d["build"] < guncel:
        uyarilar.append(
            f"TABAN BAYAT: ölçüm build {d['build']}'te alınmış, mevcut build {guncel}. "
            f"Aradaki {guncel - d['build']} build ölçüsüz indi — hangisinin hitch ürettiği "
            "belirsiz. Taban yeniden alınmalı.")
    return uyarilar


def uyarilari_bas(uyarilar: list[str]) -> None:
    """Hükümden ÖNCE ve HER İKİ çıkış yolunda basılır.

    Yalnız temiz yolda basılsaydı, plan ihlali olan bir turda taban uyarısı
    görünmez olurdu — yani kusur kusuru gizlerdi.
    """
    if not uyarilar:
        return
    print(f"⚠ TABAN FPS OKUMASI — {len(uyarilar)} UYARI (bloklamaz, çıkış kodu değişmez)\n")
    for u in uyarilar:
        print(f"   ⚠ {u}")
    print("\n   REÇETE: `karne/perf-taban-<tarih>/OLCUM.md` içindeki ADIM ADIM bölümü.")
    print("   Cihaz oturumu gerekir (iPhone Air · Release); simülatör okuması KABUL EDİLMEZ.\n")


def main() -> int:
    hepsi = swift_dosyalari()

    # ── 🔴 VAKUM 1: kaynak ağacı gerçekten okundu mu?
    # (Bu nöbetin ilk ölçümünde `grep --include=*.swift` zsh'te tırnaksız
    #  yazıldı, `no matches found` verdi ve HER KALEM 0 döndü. "0" o an
    #  "temiz" ile "bakamadım"ın aynı şekle sahip olduğu andı.)
    if len(hepsi) < 400:
        print(f"🔴 VAKUM: yalnız {len(hepsi)} swift dosyası görüldü (beklenen 500+) — yol yanlış.")
        return 1

    # ── 🔴 VAKUM 2: sayaç gerçekten sayıyor mu?
    if isabet(r"\bstruct\b") < 100:
        print("🔴 DEDEKTÖR KÖR: `struct` bile sayılamıyor.")
        return 1
    # 🔴 VAKUM 3: yorum ayıklayıcı gerçekten söküyor mu?
    if kodu_ayikla('// NSLocalizedString("x")').strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk — sayımlar yorumla şişer.")
        return 1
    # 🔴 VAKUM 4: taban ayrıştırıcısı gerçekten ayrıştırıyor mu?
    #
    # Bu kontrol İHLAL sayılır (return 1) — oysa tabanın KENDİSİ yalnız uyarı
    # üretir. Fark bilinçli: eksik taban bir DURUMDUR, kör ayrıştırıcı ise bu
    # nöbetin YALAN SÖYLEMESİDİR. Regex tek harf kayarsa "0 uyarı" basılır ve
    # bu, "taban tamam"la aynı şekle sahiptir — kalemin ilk ölçümünde ölen
    # tırnaksız globun ta kendisi. Üç hâl birden sınanır: geçen okuma, eşiği
    # düşen okuma, hiç alınmamış okuma.
    _t = taban_olcumu_ayristir(TABAN_ORNEK)
    if (_t["build"], len(_t["olculen"]), len(_t["eksik"]), len(_t["kirmizi"])) != (999, 2, 1, 1):
        print(f"🔴 DEDEKTÖR KÖR: taban ayrıştırıcısı örneği okuyamadı → {_t}")
        return 1

    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / PLAN_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposundaki plan dosyası bulunamadı.")
        return 1
    plan = (sunucu / PLAN_REL).read_text(encoding="utf-8")

    b10 = plan[plan.index("## §10"):] if "## §10" in plan else ""
    if len(b10) < 2000:
        print("🔴 VAKUM: §10 bölümü bulunamadı ya da çok kısa — belge yeniden düzenlenmiş.")
        return 1

    ihlaller: list[str] = []

    def kural(no: str, kosul: bool, mesaj: str) -> None:
        if not kosul:
            ihlaller.append(f"§10 madde {no}: {mesaj}")

    # ── 6 · v3.mp4 gözlemci sızıntısı KAPALI kalmalı
    sv = dosya("SplashVideoView.swift")
    if sv is None:
        ihlaller.append("§10 madde 6: `SplashVideoView.swift` YOK — belge onu KAPANDI sayıyor.")
    else:
        g = sv.read_text(encoding="utf-8")
        # ⚠ "dosyada `removeObserver` GEÇİYOR MU" YETMEZ — mutasyon kaçtı:
        # `removeObserverXX` de o alt-dizeyi taşır. Kural, gözlemcinin
        # GERÇEKTEN kaldırıldığını görmeli: kurulan token ile kaldırılan
        # token EŞLEŞMELİ. (Aynı sınıf bu programda defalarca çıktı —
        # "gölgelenen kural = sınanmamış kural".)
        kurulan = re.search(r"(\w+)\s*=\s*NotificationCenter\.default\.addObserver", g)
        kural("6", kurulan is not None,
              "`addObserver` sonucu bir token'a atanmıyor — kaldırılacak bir tutamak kalmaz.")
        if kurulan:
            token = kurulan.group(1)
            kural("6", re.search(r"NotificationCenter\.default\.removeObserver\(\s*" + re.escape(token), g) is not None,
                  f"`{token}` gözlemcisi `removeObserver({token})` ile KALDIRILMIYOR → "
                  "sızıntı geri geldi, belge hâlâ '✅ KAPANDI' diyor.")
        kural("6", "object: nil" not in g,
              "joker `object: nil` gözlemcisi geri geldi; belge '✅ KAPANDI' diyor.")

    # ── 7 · `pushMaintenance` rotası ÖLÜ (çağıran 0). Çağıran doğarsa belge yanlışlaşır.
    cagri = isabet(r"pushMaintenance\(") - isabet(r"func pushMaintenance\(")
    kural("7", cagri == 0,
          f"`pushMaintenance` artık {cagri} yerden çağrılıyor — belge 'rota ÖLÜ' diyor. "
          "Rota canlandıysa N-11'in düzeltmesi de artık ulaşılabilir demektir; ikisi de güncellenmeli.")

    # ── 8 · SE taşma turu: belge iki sheet'i AÇIK sayıyor. Düzeltilirlerse belge güncellenmeli.
    for ad, yuk in (("SwitchAccountSheet.swift", "280"), ("DeleteItemSheet.swift", "380")):
        y = dosya(ad)
        if y is None:
            continue
        varmi = yuk in y.read_text(encoding="utf-8")
        kural("8", not varmi,
              f"{ad} artık {yuk}pt taşıyor — SE taşma kalemi kapanmış ama belge hâlâ '🔴 AÇIK' diyor.")

    # ── 13 · "IN 14 DAYS" rozeti SÖKÜLÜ kalmalı
    kural("13", isabet(r"IN 14 DAYS") == 0,
          "`IN 14 DAYS` rozeti geri geldi — belge '✅ KAPANDI' diyor. "
          "Rozet, oyunda karşılığı olmayan bir rampayı vaat ediyordu.")

    # ── 15 · RelicLore [K] mührü YERİNDE kalmalı
    rl = dosya("RelicLore.swift")
    if rl is None:
        ihlaller.append("§10 madde 15: `RelicLore.swift` YOK — belge [K] mührünü KAPANDI sayıyor.")
    else:
        g = rl.read_text(encoding="utf-8")
        kural("15", ("ÇEVRİLMEZ" in g) or ("[K]" in g),
              "`RelicLore` [K] mührü silinmiş — sınıflandırma kaydı yoksa kalem yeniden açılır.")

    # ── 17 · `lfa:state_update` TAP BAŞINA gidiyor (batch/throttle YOK).
    #    Bir throttle eklenirse 120Hz hesabı DEĞİŞİR ve belge yanlışlaşır.
    # 🔴 YORUMSUZ OKUMA (2026-08-24) — bu iki kural HAM metinde koşuyordu ve
    # İKİ YÖNLÜ kırılgandı:
    #   · yayın silinip YORUMDA kalırsa  → sahte YEŞİL (sessiz kayıp: frekans
    #     iddiası bayatlar ama nöbet susar)
    #   · yoruma "throttle" yazılırsa    → sahte KIRMIZI (doğru kod suçlanır)
    # Ölçüm (2026-08-24): bugün ikisi de hizalı, yani nöbet DOĞRU sonuç
    # veriyordu — ama YANLIŞ SEBEPLE doğru olmak, mekanizmayı güvenli yapmaz.
    # Aynı gün `dokunus_hissi_guard` tam bu şekilde 9 tetiği yanlış saydı.
    sock = sunucu / "src/features/lfa/lfa.socket.ts"
    if not sock.exists():
        ihlaller.append("§10 madde 17: `lfa.socket.ts` YOK — frekans iddiası doğrulanamıyor.")
    else:
        g = yorumsuz(sock.read_text(encoding="utf-8", errors="replace"))
        kural("17", "lfa:state_update" in g,
              "`lfa:state_update` yayını `lfa.socket.ts`ten kalkmış — frekans iddiası bayat.")
        kural("17", not re.search(r"\bthrottle\b|\bdebounce\b|setInterval", g),
              "`lfa.socket.ts`e throttle/debounce/interval girmiş — belge 'TAP BAŞINA, batch yok' diyor. "
              "120Hz bütçesinin girdisi değişti, sayı güncellenmeli.")

    # ── 18 · ScrollView + non-lazy ForEach: KRİTERİ AŞAN YOK.
    #
    # Kalemin ölçütü ">20 elemanlı non-lazy ForEach LazyVStack'e". Ölçüldü:
    # 25 blok var, hiçbirinin kaynağı 20'yi aşmıyor (allCases 3 · prefix(3) ·
    # yasal sections 12-15 · games.count+1 · sabit çip dizileri).
    #
    # Bu kural kapanışı KALICI kılar: sabit boyutu 20'yi AŞAN bir dizi üstünde
    # non-lazy ForEach doğarsa yakalanır. (Dinamik kaynakları statik olarak
    # sayamayız — orayı kural KAPSAMAZ ve bunu açıkça söylüyoruz; kapsamadığını
    # bilmek, kapsadığını sanmaktan iyidir.)
    buyuk_sabit = []
    for y in hepsi:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if "ScrollView" not in kod:
            continue
        for m in re.finditer(r"ScrollView", kod):
            blok = kod[m.start() : m.start() + 2500]
            if not re.search(r"\bForEach\s*[({]", blok):
                continue
            if re.search(r"\bLazy(VStack|HStack|VGrid|HGrid)\b", blok):
                continue
            # `ForEach(0..<N` ya da `ForEach(1...N` — sabit üst sınır.
            for r2 in re.finditer(r"ForEach\s*\(\s*\d+\s*\.\.[.<]\s*(\d+)", blok):
                if int(r2.group(1)) > 20:
                    buyuk_sabit.append(f"{y.name}(0..<{r2.group(1)})")
    kural("18", not buyuk_sabit,
          f"20'den büyük SABİT aralıklı non-lazy `ForEach` doğmuş ({', '.join(buyuk_sabit)}) — "
          "belge '25 blok var, kriteri aşan YOK' diyor. `LazyVStack`e alınmalı ya da belge güncellenmeli.")

    # ── 19 · `TransparentBlurView` canlı site sayısı = 3 (belge bu sayıyı yazıyor)
    #
    # ⚠ İLK YAZIMDA ÇIKARMA YANLIŞTI ve nöbet TABANDA KIRMIZI verdi:
    # `TransparentBlurView(` sayısından `struct TransparentBlurView` sayısını
    # düşüyordum — ama BİLDİRİM SATIRINDA PAREN YOK, yani hiç sayılmamıştı.
    # Fazla düşürüp 3'ü 2 gösteriyordu. (`func pushMaintenance(` çıkarması
    # AYNI ŞEKLİ taşır ama DOĞRUDUR: orada paren var.) Doğrusu: bildiren
    # dosyayı kapsam dışı bırakmak.
    tanim = dosya("TransparentBlurView.swift")
    kullanim = isabet(r"TransparentBlurView\(", [y for y in hepsi if y != tanim])
    kural("19", kullanim == 3,
          f"`TransparentBlurView` artık {kullanim} yerde (belge 3 diyor). "
          "Sayı değiştiyse hitch ölçümünün kapsamı da değişti.")

    # ── 20 · `Text(AttributedString)+strokeWidth` kullanımı YOK (premis askıda)
    kural("20", isabet(r"AttributedString[\s\S]{0,80}strokeWidth") == 0,
          "`Text(AttributedString)+strokeWidth` kullanılmaya başlanmış — "
          "belge 'premis askıda' diyor; R5-B yeniden açıldıysa kalem de açılmalı.")

    # ── 10 · DİL DEĞİŞİMİ TAM — "yeniden açılana kadar bayat kalır" ARTIK YOK.
    #
    # §7.3 *"`NSLocalizedString` `Bundle.main` tablosunu önbelleğe alır →
    # 135 çağrı yeniden açılana kadar BAYAT kalır"* diyordu. ÖLÇÜLDÜ
    # (yorumlar sökülerek): gerçek `NSLocalizedString(` çağrısı **0**,
    # `Bundle.main.localizedString` **0**, `AppLocale.t(` **1509**.
    # `AppLocale.code` her erişimde `UserDefaults`tan OKUNUYOR ve bundle
    # önbelleği DİL KODUYLA anahtarlı → bayat kalamaz. Yani mekanizma
    # iddiası tümüyle geçersiz ve dil değişimi TAM.
    #
    # Bu kural o kazanımı çivileyip geri gidişi yakalar.
    kural("10", isabet(r"NSLocalizedString\s*\(") == 0,
          "`NSLocalizedString(` geri gelmiş — o çağrı `Bundle.main` tablosunu önbelleğe alır ve "
          "dil değişince YENİDEN AÇILANA KADAR bayat kalır. Belge dil değişiminin TAM olduğunu "
          "söylüyor; tek bir çağrı bile o cümleyi yalanlar. Yerine `AppLocale.t` kullanılır.")
    kural("10", isabet(r"Bundle\.main\.localizedString") == 0,
          "`Bundle.main.localizedString` doğrudan çağrılmış — aynı bayatlama, farklı kapı.")
    al = dosya("AppLocale.swift")
    if al is None:
        ihlaller.append("§10 madde 10: `AppLocale.swift` YOK — dil çözümünün tek kaynağı kaybolmuş.")
    else:
        g = al.read_text(encoding="utf-8")
        kural("10", re.search(r"static var code: String\s*\{", g) is not None,
              "`AppLocale.code` artık HESAPLANAN bir özellik değil — depolanmış olursa dil "
              "değişimi o değeri güncellemez ve çözüm bayat kalır.")
        kural("10", re.search(r"cache\[code\]", g) is not None,
              "`AppLocale` bundle önbelleği artık DİL KODUYLA anahtarlı değil — anahtarsız "
              "önbellek ilk dili sonsuza dek döndürür.")

    # ── SAYIM SATIRI: VARLIĞI + KENDİ İÇİNDE TUTARLILIĞI
    #
    # ⚠ İLK YAZIMDA SAYIYI DONDURUYORDU (`✅ 10 kapandı` birebir aranıyordu) ve
    # kalem kapanır kapanmaz TABANDA KIRMIZI verdi. Yanlış çivi: ilerleme
    # meşrudur, ONU yakalamak nöbetin işi değil. Doğru çivi, satırın VAR olması
    # ve dört hükmün TOPLAMININ kalem sayısını tutmasıdır — böylece bir kalem
    # sessizce düşürülürse ya da iki kez sayılırsa yakalanır, ilerleme ise geçer.
    m = re.search(r"(\d+) kalem → ✅ \*\*(\d+) kapandı\*\* · 🔴 \*\*(\d+) açık\*\* · "
                  r"⚪ \*\*(\d+) premisi[^*]*\*\* · 👤 \*\*(\d+) Reader", b10)
    if m is None:
        ihlaller.append("§10 madde sayım: sayım satırı bulunamadı ya da biçimi değişmiş — "
                        "hüküm dağılımı belgeden okunamıyor.")
    else:
        toplam, *dagitim = (int(x) for x in m.groups())
        kural("sayım", sum(dagitim) == toplam,
              f"§10 sayımı KENDİ İÇİNDE tutmuyor: {'+'.join(map(str, dagitim))} = {sum(dagitim)} "
              f"ama toplam {toplam} deniyor. Bir kalem düşürülmüş ya da iki kez sayılmış.")

    # ── TABAN FPS OKUMASI: uyarı hattı. Hükümden ÖNCE basılır ve çıkış kodunu
    #    DEĞİŞTİRMEZ (GEREK-1878'in kapısı uyarıcıdır, bloklayıcı değil).
    uyarilar = taban_uyarilari()
    uyarilari_bas(uyarilar)

    if ihlaller:
        print(f"🔴 PLAN HİJYENİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   YAPILACAK: `docs/uzlastirilmis-plan-2026-08-11.md` §10'daki ilgili")
        print("   maddeyi ÖLÇÜLEN gerçeğe göre güncelle. Belge kodun gerisinde kalamaz.")
        return 1

    print("✅ PLAN HİJYENİ TEMİZ")
    print(f"   · {len(hepsi)} swift dosyası okundu (vakum korumalı)")
    print("   · §10'un ölçülebilir 8 iddiası koda karşı doğrulandı")
    print("   · kapanan kalemler kapalı, açık kalemler açık — belge kodla aynı şeyi söylüyor")
    # 🔴 YEŞİL SATIR TABANI KAPSAMAZ. Uyarı varken sessiz kalmak, "PLAN HİJYENİ
    #    TEMİZ" cümlesini taban için de geçerliymiş gibi okutur.
    if uyarilar:
        print(f"   · ⚠ TABAN FPS OKUMASI AYRI: {len(uyarilar)} uyarı yukarıda (bu satır onları KAPSAMAZ)")
    else:
        print("   · taban FPS okuması mevcut build'de alınmış ve kapıyı geçiyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
