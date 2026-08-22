#!/usr/bin/env python3
"""
KUTLAMA KANITI NÖBETİ — tören ÖDÜLÜN ARDINDAN gelir, ödülün YERİNE değil
(2026-08-22, kalem PK-doktrin-29)

═══ 🔴 ÖNCE: SİPARİŞ EDİLEN KAPI YANLIŞ YÜZEYİ ÖLÇÜYORDU ════════════════════
Sipariş şuydu: *"dört tören host'unun her birinde `BalanceDeltaWatcher` (ya da
eşdeğeri) aranır; taşımayan host koşulsuz ateşliyor sayılır → exit 1."*

ÖLÇTÜM, ÇÜRÜDÜ. `BalanceDeltaWatcher` bir host bileşeni DEĞİL, **GÖRÜNMEZ TEK
YAPRAK**: `Color.clear` çizer, `userVM.wallet` / `GOLD` adedini `onChange` ile
izler ve artış olursa kanonik `.realizePop`u atar. Depoda TEK montajı vardır —
`View/MainTabView.swift` SEMBOL `.background(BalanceDeltaWatcher())`. Her
host'a bir kopya koymak İKİZ üretirdi: dört ayrı yaprak aynı bakiye artışını
dört kez pop'lardı. Sembolün host'larda YOK olması kusur değil, TASARIM.

Kalemin gerçek endişesi yine de HAKLIYDI: *"kutlama ödülün kendisinden sonra mı
geliyor"* sorusunun tek kanıtı KOD YORUMLARIYDI. Bu nöbet o disiplini yorumdan
alıp ölçülebilir yasaya çevirir — ama DOĞRU yüzeyde.

═══ ENVANTER — DÖRT HOST NEREDEN DOĞRULANIYOR (kod okundu) ══════════════════
Dördü de PAYLOAD-AGNOSTİK gözlemcidir; üçünde doğrulama POST YERİNDEDİR,
dördüncüsü doğrulamayı KENDİ İÇİNDE yapar:

 1. PackRevealHost            tetik `publisher(for: .packReveal)`
                              doğrulama POST YERİNDE (`grantOutcome`,
                              `.nothingGranted` → tören HİÇ oynamaz)
 2. PurchaseAscensionHost     tetik `publisher(for: .purchaseAscension)`
                              doğrulama POST YERİNDE (`verifyPurchase`,
                              `finishTransaction`, SSV `.rewarded`)
 3. AchievementCelebrationHost tetik `publisher(for: .achievementUnlocked)`
                              (+ `onChange(of: lfaStore.omegatsuResult)`)
                              doğrulama POST YERİNDE (`result.rewardP1x`,
                              `data.available`)
 4. DailyReturnSceneHost      tetik `onChange(of: vm.home)`
                              doğrulama HOST İÇİNDE: `home.available`
                              && `claimable` && server `dateKey`

═══ NE ÖLÇER (dört kapı) ════════════════════════════════════════════════════
A) HOST ENVANTERİ — dört host da ADIYLA sayılır: struct sembolü + tetik
   sembolü + (host-içi doğrulama beyanı varsa) doğrulama sembolü. Sayı 4'ün
   ALTINA düşerse exit 1. Ham grep DEĞİL: kaynak YORUM ve DİZE maskelenerek
   okunur, yani bir sembolün yalnız yorumda anılması host'u YEŞİL SAYMAZ.

B) KANAL BÜTÜNLÜĞÜ — üç tören kanalının (`.packReveal`,
   `.purchaseAscension`, `.achievementUnlocked`) her birinde en az bir
   GÖZLEMCİ host ve en az bir POST YERİ bulunmalı. Sıfır taraf = kanal
   sahipsiz ya da regex çürümüş; iki durumda da "ihlal yok" bir YALANDIR.
   AYRICA envanter listesi ÇÜRÜMESİN diye gözlemciler DİSKTEN süpürülür:
   tabloda olmayan bir dosya kanalı dinliyorsa, dinleme gövdesi SUNMAmalı
   (yalnız çekilme/kapanma). Sunuyorsa envantere girmemiş beşinci host
   demektir → exit 1. (Bugün beşinci gözlemci VAR ve meşrudur:
   `Components/DojoReturn/DojoReturnCardHost.swift` achievement gelince
   yalnız `dismiss(reason: "achievement")` der — üst üste iki sunum olmasın
   diye ÇEKİLİR. Ölçüldü, uydurulmadı.)

C) İDDİA UYDURULMAZ — tören payload'ında ödül ALANI (`gold:` · `quantity:` ·
   `amount:`) SABİT SAYIYLA doldurulamaz; sunucudan/katalogdan gelen bir
   değerden türemeli. İstisna allow.txt'e yazılır ve istisna BEDAVA DEĞİLDİR:
   nöbet o satırın gerçekten `#if DEBUG` içinde olduğunu AYRICA doğrular.
   (Bugün tek istisna `-uiProbe packreveal` çekim rotasıdır — `gold: 3_000` +
   dört item uydurur, hiçbir grant tetiklemez. `#if DEBUG` kalkarsa Release'e
   sahte bir "+3,000 GOLD" teslim töreni girer; bu kapı tam onu tutar.)

D) MAKBUZ ÖNCE, TÖREN SONRA — StoreKit `import` eden bir dosyada tören
   post'u, AYNI FONKSİYON içinde ve KENDİNDEN ÖNCE bir arka-uç onayı
   çapası görmelidir. Çapa kümesi deponun KENDİ yazılı kuralından alınmıştır
   (`CaravanTopupsViewModel`: *"finish = backend ACK sonrası"*):
   `finishTransaction` · `verifyPurchase` · `grantOutcome`.
   Sıra TERSİNE dönerse — tören önce, onay sonra — kapı kırılır.

═══ KAPSAM SINIRI (bulunmayan her şey temiz değildir) ═══════════════════════
· D yalnız GERÇEK PARA yollarını (StoreKit `import` eden dosya) ölçer.
  Reklam/streak/sezon gibi sanal ödül yollarında evrensel bir makbuz sembolü
  yoktur; onları A ve C kollar.
· Bu nöbet ANİMASYONA DOKUNMAZ. Tören zamanlaması / spring / ölçek / ses
  ölçülmez, değiştirilmez ([[feedback-celebration-gold-standard]],
  [[feedback-animation-lifecycle]]).
· İKİZ DEĞİL: `toren_sabitligi_guard.py` PAYLOAD FABRİKASININ sayılarını
  (`forSubscription` ↔ `.strings`) ölçer ve POST YERLERİNİ açıkça kapsam
  dışı bırakır; `toren_yaz_oku_guard.py` exclusion BAYRAK protokolünü ölçer.
  Bu nöbet üçüncü yüzeyi — POST YERİ ile ÖDÜLÜN SIRASINI — ölçer.
· Yorum/dize maskeleyici YENİDEN YAZILMADI: `toren_yaz_oku_guard.py`nin
  `maskele()`si içe aktarılır (dört kopya dört ayrı gerçeğe ayrışır).

Kullanım: python3 tools/numbers/kutlama_kanit_guard.py [--kok DIZIN]
          (`--kok` MUTASYON kanıtı içindir: kaynak ağacın bir KOPYASI bozulur,
           gerçek dosyalara dokunmadan kapının kırmızıya döndüğü gösterilir.)
Çıkış   : ihlal 1 · vakum/altyapı hatası 2 · temiz 0
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ALLOW = Path(__file__).with_name("kutlama_kanit_allow.txt")

# ── Yorum/dize maskeleyici İÇE AKTARILIR, yeniden yazılmaz.
# Aynı işi yapan ikinci bir maskeleyici, kaçınılmaz olarak ikinci bir
# "yorum nedir" tanımına ayrışır. İçe aktarma BAŞARISIZ olursa nöbet
# kendi zayıf kopyasını uydurmaz — exit 2 ile DURUR (vakum yasağı).
sys.path.insert(0, str(Path(__file__).parent))
try:
    from toren_yaz_oku_guard import maskele  # noqa: E402
except Exception as hata:  # pragma: no cover - altyapı kapısı
    print(f"🔴 VAKUM: maskele() içe aktarılamadı ({hata}) — ölçüm yapılamaz.")
    sys.exit(2)


# ═══ ENVANTER TABLOSU — kod okunarak kuruldu (yukarıdaki ENVANTER bölümü) ═══
# (yol, struct sembolü, tetik sembolü, host-içi doğrulama | None)
#
# 🔴 HOST-İÇİ DOĞRULAMA "DOSYADA GEÇİYOR MU" DİYE ARANMAZ — ölçüldü:
# `claimable` çıplak alt-dize olarak arandığında mutasyon KAÇTI. Sembol
# `DailyReturnSceneHost.swift` içinde İKİ kez geçiyor; ikincisi (`if
# today.claimable`) AYNI DOSYADAKİ BAŞKA BİR STRUCT'ın (`DailyReturnSceneView`)
# takvim rozeti. Auto-present kapısı silinse bile o ikinci isabet nöbeti yeşil
# tutuyordu ([[feedback-ham-sayi-yaniltir]]). Bu yüzden doğrulama artık
# (DESEN, FONKSİYON) çiftidir: ifade, kapıyı FİİLEN kuran fonksiyonun gövdesi
# içinde bulunmalı.
HOSTLAR = [
    (
        "Components/Animations/PackRevealHost.swift",
        "struct PackRevealHost",
        "publisher(for: .packReveal)",
        None,  # doğrulama POST YERİNDE (kapı D)
    ),
    (
        "Components/Animations/PurchaseAscensionHost.swift",
        "struct PurchaseAscensionHost",
        "publisher(for: .purchaseAscension)",
        None,
    ),
    (
        "Components/Animations/AchievementCelebrationOverlay.swift",
        "struct AchievementCelebrationHost",
        "publisher(for: .achievementUnlocked)",
        None,
    ),
    (
        "Components/DailyReturn/DailyReturnSceneHost.swift",
        "struct DailyReturnSceneHost",
        "onChange(of: vm.home)",
        # host İÇİNDE sunucu doğrulaması yapan tek host: sahne yalnız sunucu
        # "bugün claim edilebilir" derse otomatik açılır.
        (r"home\.today\?\.claimable\s*==\s*true", "tryAutoPresent"),
    ),
]

# Tören kanalı → o kanalı dinleyen host dosyası (kapı B).
KANALLAR = {
    "packReveal": "Components/Animations/PackRevealHost.swift",
    "purchaseAscension": "Components/Animations/PurchaseAscensionHost.swift",
    "achievementUnlocked": "Components/Animations/AchievementCelebrationOverlay.swift",
}

# Post yeri deseni. Kanal adı kanonik — çevrilmez, kısaltılmaz.
POST = re.compile(
    r"NotificationCenter\.default\.post\(\s*name:\s*\.(%s)\b" % "|".join(KANALLAR)
)

# Kapı C — ödül ALANLARI. Bu alanlara yazılan SABİT sayı, oyuncuya sunucunun
# vermediği bir miktarı iddia etme riskidir.
ODUL_ALANI = re.compile(r"\b(gold|quantity|amount)\s*:\s*([0-9][0-9_]*)\b")

# Kapı D — arka-uç onay çapaları (deponun kendi yazılı kuralı).
MAKBUZ_CAPALARI = ("finishTransaction", "verifyPurchase", "grantOutcome")

# Kapı D kapsamı: "gerçek para yolu" ölçüsü. `import StoreKit` TEK BAŞINA
# YETMEZ — ölçüldü: `View/Main/LiveEventDetailView.swift` Event Pack IAP'ını
# uçtan uca koşturuyor (`iapManager.finishTransaction(transaction)`) ama
# StoreKit'i hiç import etmiyor (satın alma `IAPManager` üzerinden). Yalnız
# import'a bakan bir kapsam o dosyayı SESSİZCE dışarıda bırakırdı.
PARA_ISARETLERI = (r"^\s*import StoreKit\b", r"\bfinishTransaction\s*\(", r"\bverifyPurchase\s*\(")

# Kapı B — tabloda olmayan bir gözlemcinin dinleme gövdesinde bulunması
# YASAK olan "sunum" sembolleri. Çekilme (`dismiss`, bayrak söndürme) serbest.
SUNUM_SEMBOLLERI = ("present(", "isPresented = true", ".post(name:")

# Vakum eşikleri — liste sessizce küçülürse "ihlal yok" yalan olur.
ASGARI_POST = 12
ASGARI_SWIFT = 200


def fonksiyon_araliklari(maskeli: str) -> list[tuple[int, int, str]]:
    """Her `func`in gövde aralığını (baş, son, ad) döndürür — parantez eşlemesiyle.

    Satır yakınlığı KULLANILMAZ: tören post'u `.sink { case .finished: ... }`
    gibi üç kapanış derinliğinde durabiliyor (CaravanViewModel'de fiilen öyle);
    "aynı fonksiyon" iddiası ancak gövde eşlemesiyle dürüst olur.
    """
    araliklar: list[tuple[int, int, str]] = []
    for m in re.finditer(r"\bfunc\s+(\w+)", maskeli):
        i = m.end()
        derinlik = 0
        bas = -1
        while i < len(maskeli):
            c = maskeli[i]
            if c == "(":
                derinlik += 1
            elif c == ")":
                derinlik -= 1
            elif c == "{" and derinlik <= 0:
                bas = i
                break
            elif c == "\n" and derinlik <= 0 and bas < 0 and maskeli[i - 1:i] == "\n":
                break  # gövdesiz bildirim (protocol) — atla
            i += 1
        if bas < 0:
            continue
        d, j = 0, bas
        while j < len(maskeli):
            if maskeli[j] == "{":
                d += 1
            elif maskeli[j] == "}":
                d -= 1
                if d == 0:
                    break
            j += 1
        araliklar.append((bas, j, m.group(1)))
    return araliklar


def kapsayan_fonksiyon(araliklar, offset: int):
    """Offset'i saran EN İÇTEKİ fonksiyon aralığı."""
    icten = None
    for bas, son, ad in araliklar:
        if bas <= offset <= son and (icten is None or bas > icten[0]):
            icten = (bas, son, ad)
    return icten


def debug_araliklari(ham: str) -> list[tuple[int, int]]:
    """`#if DEBUG` … `#endif` aralıkları (iç içe `#if`ler sayılır)."""
    araliklar = []
    yigin: list[tuple[int, bool]] = []
    for m in re.finditer(r"^[ \t]*#(if\s+DEBUG\b|if\b|endif\b)", ham, re.M):
        tur = m.group(1)
        if tur.startswith("if"):
            yigin.append((m.start(), tur.startswith("if DEBUG")))
        elif yigin:
            bas, debug_mu = yigin.pop()
            if debug_mu:
                araliklar.append((bas, m.end()))
    return araliklar


def blok_sonu(metin: str, acilis: int) -> int:
    """`(` eşleyip kapanış indeksini döndürür."""
    d = 0
    for j in range(acilis, len(metin)):
        if metin[j] == "(":
            d += 1
        elif metin[j] == ")":
            d -= 1
            if d == 0:
                return j
    return len(metin) - 1


def allow_oku() -> list[tuple[str, str, str]]:
    """`yol | çapa-sembol | gerekçe` — çapa SEMBOLDÜR, satır numarası DEĞİL."""
    if not ALLOW.exists():
        return []
    kayitlar = []
    for satir in ALLOW.read_text(encoding="utf-8").splitlines():
        s = satir.strip()
        if not s or s.startswith("#"):
            continue
        parcalar = [p.strip() for p in s.split("|")]
        if len(parcalar) == 3:
            kayitlar.append((parcalar[0], parcalar[1], parcalar[2]))
    return kayitlar


def main() -> int:
    global KAYNAK
    argv = sys.argv[1:]
    if "--kok" in argv:
        KAYNAK = Path(argv[argv.index("--kok") + 1]).resolve()
    if not KAYNAK.is_dir():
        print(f"🔴 VAKUM: kaynak kökü yok → {KAYNAK}")
        return 2

    swiftler = sorted(KAYNAK.rglob("*.swift"))
    if len(swiftler) < ASGARI_SWIFT:
        print(f"🔴 VAKUM: yalnız {len(swiftler)} .swift tarandı (≥{ASGARI_SWIFT} bekleniyor).")
        return 2

    ihlaller: list[str] = []

    # ── KAPI A — HOST ENVANTERİ ──────────────────────────────────────────
    denetlenen = 0
    host_satirlari = []
    for goreli, struct_sembol, tetik, ic_dogrulama in HOSTLAR:
        yol = KAYNAK / goreli
        ad = Path(goreli).name
        if not yol.exists():
            ihlaller.append(f"A · {ad}: DOSYA YOK — envanter çürümüş.")
            continue
        maskeli = maskele(yol.read_text(encoding="utf-8", errors="replace"))
        eksik = []
        if struct_sembol not in maskeli:
            eksik.append(f"struct `{struct_sembol}` YOK")
        if tetik not in maskeli:
            eksik.append(f"tetik `{tetik}` YOK")
        if ic_dogrulama:
            desen, fonk_ad = ic_dogrulama
            araliklar = [t for t in fonksiyon_araliklari(maskeli) if t[2] == fonk_ad]
            if not araliklar:
                eksik.append(f"doğrulama kapısını kuran `func {fonk_ad}` yok")
            elif not any(
                bas <= m.start() <= son
                for m in re.finditer(desen, maskeli)
                for bas, son, _ in araliklar
            ):
                eksik.append(f"host-içi doğrulama `{desen}` → `func {fonk_ad}` gövdesinde yok")
        if eksik:
            ihlaller.append(
                f"A · {ad}: {' · '.join(eksik)} "
                f"— arama KOD üzerinde (yorum/dize maskeli); bir sembolün yalnız "
                f"yorumda anılması host'u YEŞİL SAYMAZ."
            )
            continue
        denetlenen += 1
        kaynak_ad = (
            f"host-içi `claimable` (func {ic_dogrulama[1]})"
            if ic_dogrulama
            else "POST YERİNDE (kapı D)"
        )
        host_satirlari.append(f"     – {ad}: tetik `{tetik}` · doğrulama {kaynak_ad}")

    print(f"  denetlenen host {denetlenen}/{len(HOSTLAR)}")
    for s in host_satirlari:
        print(s)
    if denetlenen < len(HOSTLAR):
        # Vakum yasağı: eksik host varsa aşağıdaki kapılar "temiz" diyemez.
        for i in ihlaller:
            print(f"  🔴 {i}")
        print(f"🔴 KAPI A: {denetlenen} host denetlendi, {len(HOSTLAR)} gerekiyor.")
        return 1

    # ── POST YERİ SÜPÜRMESİ (disk, elle liste YOK) ───────────────────────
    # (yol, kanal, offset, satır, ham, maskeli, fonksiyon aralıkları)
    postlar = []
    kanal_sayaci = {k: 0 for k in KANALLAR}
    beklenen_gozlemci = {str(Path(v)) for v in KANALLAR.values()}
    yabanci_gozlemci: list[str] = []
    for yol in swiftler:
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "NotificationCenter" not in ham:
            continue
        maskeli = maskele(ham)

        # ── GÖZLEMCİ SÜPÜRMESİ (elle liste ÇÜRÜMESİN) ────────────────────
        goreli_yol = str(yol.relative_to(KAYNAK))
        for kanal in KANALLAR:
            capa = f"publisher(for: .{kanal})"
            if capa not in maskeli or goreli_yol in beklenen_gozlemci:
                continue
            i = maskeli.find(capa)
            acilis = maskeli.find("{", i)
            if acilis < 0:
                continue
            d, j = 0, acilis
            while j < len(maskeli):
                if maskeli[j] == "{":
                    d += 1
                elif maskeli[j] == "}":
                    d -= 1
                    if d == 0:
                        break
                j += 1
            govde = maskeli[acilis:j + 1]
            sunanlar = [s for s in SUNUM_SEMBOLLERI if s in govde]
            if sunanlar:
                yabanci_gozlemci.append(
                    f"B · {goreli_yol}: `.{kanal}` dinliyor ve gövdesinde "
                    f"{', '.join('`'+s+'`' for s in sunanlar)} var — envantere "
                    f"girmemiş bir tören SUNUCUSU. Tablo çürümüş."
                )
            else:
                yabanci_gozlemci.append(
                    f"ⓘ {goreli_yol}: `.{kanal}` dinliyor ama SUNMUYOR (çekilme) — meşru."
                )

        # Post deseni bir satıra sığmayabilir; ara boşlukları normalize etmek
        # yerine maskeli metinde çok-satır arayan desen kullanılır.
        for m in re.finditer(
            r"NotificationCenter\.default\.post\(\s*name:\s*\.(%s)\b" % "|".join(KANALLAR),
            maskeli,
            re.S,
        ):
            kanal = m.group(1)
            kanal_sayaci[kanal] += 1
            postlar.append(
                (yol, kanal, m.start(), maskeli.count("\n", 0, m.start()) + 1, ham, maskeli)
            )

    # ── KAPI B — KANAL BÜTÜNLÜĞÜ ─────────────────────────────────────────
    for kanal, host_goreli in KANALLAR.items():
        host_maskeli = maskele((KAYNAK / host_goreli).read_text(encoding="utf-8", errors="replace"))
        if f"publisher(for: .{kanal})" not in host_maskeli:
            ihlaller.append(f"B · kanal `.{kanal}` SAHİPSİZ — {Path(host_goreli).name} dinlemiyor.")
        if kanal_sayaci[kanal] == 0:
            ihlaller.append(
                f"B · kanal `.{kanal}` için SIFIR post yeri bulundu — "
                f"kanal ölmüş ya da desen çürümüş; 'ihlal yok' burada yalandır."
            )
    if len(postlar) < ASGARI_POST:
        ihlaller.append(
            f"B · VAKUM: yalnız {len(postlar)} tören post'u bulundu "
            f"(≥{ASGARI_POST} bekleniyor) — süpürme sessizce küçülmüş."
        )
    for satir in yabanci_gozlemci:
        if satir.startswith("B ·"):
            ihlaller.append(satir)
        else:
            print(f"  {satir}")
    print(
        "  tören post yeri {} → ".format(len(postlar))
        + " · ".join(f".{k}={v}" for k, v in kanal_sayaci.items())
    )

    # ── KAPI C — İDDİA UYDURULMAZ ────────────────────────────────────────
    allow = allow_oku()
    kullanilan_allow = set()
    for yol, kanal, off, satir, ham, maskeli in postlar:
        son = blok_sonu(maskeli, maskeli.index("(", off))
        blok = maskeli[off:son + 1]
        for m in ODUL_ALANI.finditer(blok):
            alan, deger = m.group(1), m.group(2)
            goreli = str(yol.relative_to(KAYNAK))
            ihlal_satir = maskeli.count("\n", 0, off + m.start()) + 1
            # allow.txt — çapa SEMBOL, en fazla 60 satır yukarıda aranır.
            afli = None
            for a_yol, a_capa, a_gerekce in allow:
                if a_yol != goreli:
                    continue
                pencere = "\n".join(ham.splitlines()[max(0, ihlal_satir - 61):ihlal_satir])
                if a_capa in pencere:
                    afli = (a_capa, a_gerekce)
                    break
            if afli is None:
                ihlaller.append(
                    f"C · {goreli}:{ihlal_satir} `.{kanal}` payload'ında SABİT ödül "
                    f"`{alan}: {deger}` — sunucudan türemiyor, allow.txt'de de yok."
                )
                continue
            # İSTİSNA BEDAVA DEĞİL: gerçekten `#if DEBUG` içinde mi?
            ihlal_off = off + m.start()
            if not any(b <= ihlal_off <= s for b, s in debug_araliklari(ham)):
                ihlaller.append(
                    f"C · {goreli}:{ihlal_satir} allow.txt'de (`{afli[0]}`) AMA "
                    f"`#if DEBUG` İÇİNDE DEĞİL — sabit `{alan}: {deger}` Release'e "
                    f"sahte tören olarak girer. İstisnanın şartı düştü."
                )
                continue
            kullanilan_allow.add((goreli, afli[0]))

    # Ölü af kaydı da bir yalandır: kapı artık ölçmediği bir şeyi susturuyor olur.
    for a_yol, a_capa, a_gerekce in allow:
        if (a_yol, a_capa) not in kullanilan_allow:
            ihlaller.append(
                f"C · allow.txt ÖLÜ KAYIT: {a_yol} | {a_capa} — karşılığı olan "
                f"ihlal yok. Kayıt silinmeli (susturucu birikmez)."
            )
        if len(a_gerekce) < 40:
            ihlaller.append(f"C · allow.txt gerekçesi ETİKET, GEREKÇE değil: {a_yol} | {a_capa}")

    # ── KAPI D — MAKBUZ ÖNCE, TÖREN SONRA ────────────────────────────────
    para_post = 0
    for yol, kanal, off, satir, ham, maskeli in postlar:
        if not any(re.search(p, maskeli, re.M) for p in PARA_ISARETLERI):
            continue  # gerçek-para yolu değil (kapsam sınırı yukarıda yazılı)
        para_post += 1
        araliklar = fonksiyon_araliklari(maskeli)
        kapsayan = kapsayan_fonksiyon(araliklar, off)
        goreli = str(yol.relative_to(KAYNAK))
        if kapsayan is None:
            ihlaller.append(
                f"D · {goreli}:{satir} `.{kanal}` post'unu saran fonksiyon "
                f"bulunamadı — sıra ölçülemiyor, 'temiz' denemez."
            )
            continue
        bas, son, ad = kapsayan
        onceki = maskeli[bas:off]
        if not any(capa in onceki for capa in MAKBUZ_CAPALARI):
            sonraki = maskeli[off:son]
            nerede = (
                "SONRASINDA (sıra ters!)"
                if any(capa in sonraki for capa in MAKBUZ_CAPALARI)
                else "hiç yok"
            )
            ihlaller.append(
                f"D · {goreli}:{satir} `func {ad}` içinde tören post'undan ÖNCE "
                f"arka-uç onayı ({' / '.join(MAKBUZ_CAPALARI)}) {nerede} — "
                f"tören ödülün ARDINDAN geldiğini kanıtlamıyor."
            )
    d_ihlal = [i for i in ihlaller if i.startswith("D ·")]
    kuyruk = "" if d_ihlal else " — hepsi makbuz-önce sırasından geçti"
    print(f"  gerçek-para tören post'u {para_post}{kuyruk}")

    # ── HÜKÜM ────────────────────────────────────────────────────────────
    if ihlaller:
        print()
        for i in ihlaller:
            print(f"  🔴 {i}")
        print(f"🔴 {len(ihlaller)} İHLAL — tören kanıtı eksik.")
        return 1

    print(
        f"✅ {denetlenen} host · {len(postlar)} tören post'u · {para_post} para yolu — "
        f"kutlama ödülün ARDINDAN"
    )
    print("   ⚠ KAPSAM: animasyon/ses/zamanlama ÖLÇÜLMEZ; sanal ödül yollarında")
    print("     evrensel makbuz sembolü yoktur (kapı D yalnız para yolları).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
