#!/usr/bin/env python3
"""
PAZAR TAZELEME NÖBETİ — periyodik force-refresh KOŞULSUZ olamaz
(2026-08-23, envanter [13] · Merchant Zone 8 sn timer'ı)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`TerminalCaravanView` her 8 saniyede pazarı zorla yeniliyordu ve tikin TEK
kapısı `!showSearch`ti:

    .onReceive(refreshTimer) { _ in
        guard !showSearch else { return }
        storeItemsVM.gameId = gameIdForCurrentIndex()
        storeItemsVM.loadFirstPage(forceRefresh: true)
    }

`StoreItemsViewModel.loadFirstPage` sayfa 1'i MERGE ETMEZ, ATAR —
`receiveValue` gövdesi düpedüz `self.items = output.items`. `MerchantItems`
ise sonsuz kaydırma yapıyor (kuyruktan 5. satırın `.onAppear`ı → `loadMore()`,
o da `items = dedup(items + output.items)`).

İkisi birleşince zincir şu: oyuncu 30 satıra iner → 8 sn sonra liste sayfa
boyuna (10) KESİLİR → LazyVStack küçülür, kaydırma konumu sıçrar → kuyruk
satırı yeniden görünür → `.onAppear` ateşler → `loadMore()` sayfa 2'yi TEKRAR
çeker → 8 sn sonra yine kesilir. Kendini besleyen bir ağ döngüsü: pil,
sunucu yükü ve oyuncunun yerini kaybetmesi, hepsi bir arada.

Ayrıca `.common` modundaki bir Timer sahne `.inactive` iken de (App Switcher /
Control Center / gelen arama) tik atar ve bir sheet listeyi kapatmışken de
atar — ikisi de oyuncunun GÖRMEDİĞİ ağ isteğidir.

═══ NEDEN NÖBET, NEDEN DÜZ GREP DEĞİL ═══════════════════════════════════════
🔴 Düzeltmenin kendi GEREKÇE YORUMU dört kapının adını da yazıyor:
`onde`, `!showSearch`, `activeSheet == nil`,
`items.count <= pazarSayfaBoyu`. Yani kodu geri alıp yorumu bırakan bir revert
DÜZ GREP'TE YEŞİL KALIRDI ([[feedback_solve_dont_diagnose]] damarı: yorum
kodu taklit eder). Bu nöbet ÖNCE yorumları söker, sonra ölçer — ve kendini
her koşuda, yorumu kapıların adlarını sayan sentetik bir KÖTÜ örnekle sınar.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
H1 🔴 `TerminalCaravanView` içinde `loadFirstPage` çağıran HER `.onReceive`
      gövdesi bir `guard ... else` ile kapatılır ve guard çağrıdan ÖNCE gelir
      (bir korumanın VAR OLMASI doğru aralığı sardığı anlamına gelmez —
      [[feedback_koruma_zamanlamaya_birakilmaz]]).
H2 🔴 Guard yükleminde DÖRT terim de bulunur: `onde` · `showSearch` ·
      `activeSheet` · `items.count`. Bir seviye dolaylılık ÇÖZÜLÜR:
      `guard tazelemeIzni` yeterli değil, `tazelemeIzni` gövdesine bakılır.
H3 🔴 Tazeleme çağrısı sayfa boyunu AÇIKÇA geçirir (`limit:`) — varsayılana
      güvenmek, ölçüyle çağrının sessizce ayrışmasıdır.
H4 🔴 Sayfalama terimindeki sabit, `StoreItemsViewModel.loadFirstPage`in
      varsayılan `limit:`iyle EŞİTTİR. Değilse ölçü, ÇEKİLEN sayfadan başka
      bir sayfayı ölçer ve kapı sessizce sağırlaşır (emsal: cta_fiyat_bosluk
      nöbetinin PLACEHOLDER eşitlik kontrolü).
H5 🔴 Sürücü aralığı ≥ 8 sn. Yükseltmek serbesttir (pil kazancı), DÜŞÜRMEK
      değil — 120Hz/pil bütçesi bu depoda yazılı bir yasak sınıfıdır.
H6 🔴 (Blok 529-d1) Sürücü Timer'ı `@State` içinde tutulur; `private let`
      yayıncı struct her yeniden kurulduğunda yenilenir ve tik hiç dolmaz.
      H2'ye beşinci kapı `gorunur` eklendi; terimler sözcük sınırıyla aranır.

⚠ SÖZLEŞME KOŞULLUDUR, ZORUNLU DEĞİL: periyodik sürücü hiç yoksa (pull-to-
refresh'e / push'a geçilirse) ortada kapatılacak tik de yoktur — nöbet bunu
AYRI ve GÖRÜNÜR bir hükümle söyler, sessiz yeşille değil. Ve `items = ...`
şeklinde bir "bugünün ViewModel'i" çivilenmez: birleştiren (merge eden) bir
loadFirstPage yazılırsa bu nöbet DÜZELTMEYİ CEZALANDIRMAZ.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
HEDEF = KAYNAK / "View" / "Main" / "Terminal" / "TerminalCaravanView.swift"
VM = KAYNAK / "ViewModel" / "StoreItemsViewModel.swift"

# Ağ çağrısı — bu gövdeyi "tazeleme sürücüsü" yapan fiil.
TAZELEME_FIILI = "loadFirstPage"

# Guard yükleminde bulunması ZORUNLU dört terim (her biri bir kapı).
KAPILAR = {
    # Blok 529-d1: gömülü gövde (Item Terminal) başka pile geçince de tik sürüyordu.
    "gorunur": "görünüm EKRANDA mı (onAppear/onDisappear) — görünmeyen ağ isteği",
    # Blok 529: `\.scenePhase` bu UIKit-yaşam-döngülü uygulamada hep `.background`
    # (Blok 527 ölçümü) — kapı hiç açılmıyordu; ön plan `willResign`/`didBecomeActive`.
    "onde": "uygulama ÖNDE mi (App Switcher / Control Center / arka plan)",
    "showSearch": "arama açıkken liste zaten değişiyor (mevcut kural)",
    "activeSheet": "liste bir sheet'in ALTINDA — görünmeyen ağ isteği",
    "items.count": "oyuncu SAYFALADI mı — sayfa 1 ataması listeyi keser",
}

# Pil bütçesi TABANI (saniye). Yükseltmek serbest, düşürmek değil.
ARALIK_TABANI = 8.0


# ─────────────────────────────────────────────────────────────── yardımcılar
def kodu_ayikla(src: str) -> str:
    """Yorumları söker. Dize içindeki `//` korunur.

    🔴 BU NÖBETİN VAR OLMA SEBEBİ BURADA: düzeltmenin gerekçe yorumu dört
    kapının da adını yazıyor. Yorum bırakılıp kod geri alınırsa düz grep
    yeşil kalır; bu ayıklayıcı olmadan nöbet de kalırdı.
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


def eslesen(kod: str, acik: int, ac: str, kapa: str) -> int:
    """`kod[acik] == ac` varsayar; eşleşen kapanışın indeksi (yoksa -1).
    Dize literalleri ATLANIR."""
    if acik < 0 or acik >= len(kod) or kod[acik] != ac:
        return -1
    derinlik = 0
    i, n = acik, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == "\\" else 1
        elif c == ac:
            derinlik += 1
        elif c == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def onreceive_bloklari(kod: str) -> list[tuple[str, str]]:
    """Her `.onReceive(arg) { gövde }` için (arg, gövde) çifti."""
    bloklar: list[tuple[str, str]] = []
    for m in re.finditer(r"\.onReceive\s*\(", kod):
        ap = kod.index("(", m.end() - 1)
        kp = eslesen(kod, ap, "(", ")")
        if kp < 0:
            continue
        arg = kod[ap + 1 : kp]
        j = kp + 1
        while j < len(kod) and kod[j] in " \t\n":
            j += 1
        if j >= len(kod) or kod[j] != "{":
            continue
        kapanis = eslesen(kod, j, "{", "}")
        if kapanis < 0:
            continue
        bloklar.append((arg, kod[j + 1 : kapanis]))
    return bloklar


def hesaplanan_govde(kod: str, ad: str) -> str | None:
    """`private var <ad>: Bool { ... }` gövdesi — bir seviye dolaylılık."""
    m = re.search(r"\bvar\s+" + re.escape(ad) + r"\s*:\s*Bool\s*\{", kod)
    if not m:
        return None
    ac = kod.index("{", m.end() - 1)
    kapanis = eslesen(kod, ac, "{", "}")
    return None if kapanis < 0 else kod[ac + 1 : kapanis]


def dizeleri_bosalt(kod: str) -> str:
    """Dize literallerinin İÇİNİ boşalt; uzunluğu KORU.

    🔴 SAHTE YEŞİL KAPATILDI (2026-08-23, hasım doğrulamada üretildi).
    H2 alt-dize testi (`terim not in yuklem`) yapıyordu ve `kodu_ayikla`
    dizeleri BİLEREK koruyordu (yorum ayıklarken `"http://"` kesilmesin
    diye). İkisi birleşince şu mutasyon nöbeti YEŞİL geçiyordu:

        guard "scenePhase showSearch activeSheet" != "" &&
              storeItemsVM.items.count <= Self.pazarSayfaBoyu else { return }

    Üç kapı adı YALNIZ bir dize literalinde duruyor — tik arka planda,
    arama açıkken ve sheet altında ATIYOR — ama nöbet "4/4 kapı çözüldü"
    diyordu. Nöbetin kendi gerekçesi *"düz grep'i yendim"* der; bir sınıf
    ötede aynı hastalığa açıktı. Ölçüm YÜKLEMİN KODUNA bakmalı, o kodun
    içindeki METNE değil.

    Uzunluk korunur: yüklem içindeki konum karşılaştırmaları (H1'in
    `g.start() > cagri.start()` sırası) offsete dayanıyor.
    """
    out = list(kod)
    i, n = 0, len(kod)
    while i < n:
        if kod[i] == '"':
            j = i + 1
            while j < n:
                if kod[j] == "\\":
                    j += 2
                    continue
                if kod[j] == '"' or kod[j] == "\n":
                    break
                j += 1
            for k in range(i + 1, min(j, n)):
                if out[k] != "\n":
                    out[k] = " "
            i = j + 1
            continue
        i += 1
    return "".join(out)


def vm_birlestiriyor_mu(vm_kaynak: str | None) -> bool:
    """VM'in ilk sayfası listeyi EZİYOR mu (atama), BİRLEŞTİRİYOR mu (merge)?

    Bu, nöbetin docstring'inde verilen YAZILI SÖZÜN karşılığıdır:
    *"birleştiren bir `loadFirstPage` yazılırsa bu nöbet DÜZELTMEYİ
    CEZALANDIRMAZ."* Söz veriliyordu ama tutulmuyordu — hasım doğrulama
    kanıtladı: VM merge eder yapılıp artık gereksiz kalan `items.count`
    kapısı düşürülünce nöbet KIRMIZI yanıyordu. Yani nöbet, kusurun KÖKÜNÜ
    kapatan düzeltmeyi cezalandırıyordu.

    Artık şekil OKUNUYOR: `receiveValue` gövdesinde `self.items = output.items`
    biçimi bir EZMEDİR; `self.items = <bir şey>(self.items + …)` biçimi
    BİRLEŞTİRMEDİR. Merge ediyorsa `items.count` kapısı ZORUNLU olmaktan
    çıkar (liste zaten kesilmez), diğer üç kapı aynen aranır.
    """
    if not vm_kaynak:
        return False
    kod = dizeleri_bosalt(kodu_ayikla(vm_kaynak))
    m = re.search(r"func\s+loadFirstPage\b", kod)
    if not m:
        return False
    # Fonksiyonun makul bir penceresi; `receiveValue` ataması orada olmalı.
    pencere = kod[m.end() : m.end() + 2500]
    for atama in re.finditer(r"self\.items\s*=\s*([^\n]+)", pencere):
        sag = atama.group(1)
        if re.search(r"self\.items\s*\+|\+\s*self\.items", sag):
            return True
    return False


def yuklemi_coz(kod: str, yuklem: str) -> str:
    """Yüklemdeki her çıplak tanıtıcıyı, varsa hesaplanan gövdesiyle
    genişletir. `guard tazelemeIzni else` → `tazelemeIzni` gövdesi.

    ⚠ Dönen metinde dize literalleri BOŞALTILMIŞTIR (yukarıdaki sahte-yeşil).
    """
    parcalar = [yuklem]
    for ad in set(re.findall(r"\b([a-zA-Z_]\w*)\b", yuklem)):
        govde = hesaplanan_govde(kod, ad)
        if govde:
            parcalar.append(govde)
    return dizeleri_bosalt("\n".join(parcalar))


def sabit_degeri(kod: str, ad: str) -> int | None:
    m = re.search(r"\blet\s+" + re.escape(ad) + r"\s*(?::\s*Int\s*)?=\s*(\d+)", kod)
    return int(m.group(1)) if m else None


# ─────────────────────────────────────────────────────────────────── analiz
def kod_analizi(
    ham_view: str, vm_limit: int | None, vm_merge: bool = False
) -> tuple[int, list[str]]:
    """(ölçülen sürücü sayısı, ihlaller). Saf — sentetik girdiyle sınanır.

    `vm_merge=True` ise `items.count` kapısı ZORUNLU olmaktan çıkar: VM ilk
    sayfayı listeye BİRLEŞTİRİYORsa sayfalanmış kuyruk kesilmez, yani o
    kapının koruduğu kusur kökünden kapanmıştır. Nöbetin yazılı sözü budur
    ve artık ÖLÇÜLEREK tutuluyor (bkz. `vm_birlestiriyor_mu`).
    """
    kod = kodu_ayikla(ham_view)
    ihlaller: list[str] = []
    surucu = 0

    # ── H0: SÜRÜCÜ KAÇIŞI — periyodik tazeleme `.onReceive` DIŞINA taşınırsa
    #
    # 🔴 SESSİZ BYPASS KAPATILDI (2026-08-23, hasım doğrulamada üretildi).
    # Nöbet yalnız `.onReceive` bloklarını tarıyordu. Sürücü
    # `.onChange(of: tikSayaci)` içine taşınıp `loadFirstPage(forceRefresh:
    # true)` KOŞULSUZ çağrılınca nöbet *"periyodik force-refresh sürücüsü
    # YOK"* deyip **exit 0** basıyordu: kusur taşındı, kapı sustu — ve
    # `nobetler.sh` çıkış koduna baktığı için CI'da tamamen sessizdi.
    #
    # Artık `loadFirstPage` çağıran HER yer sayılır; `.onReceive` dışında
    # kalan bir çağrı, kendi guard'ıyla birlikte ölçülür. `.onAppear` ve
    # kullanıcı tetikli yollar (pull-to-refresh) MEŞRUDUR ve dışarıda
    # bırakılır — aksi hâlde kapı, düzeltmenin kendisini cezalandırırdı.
    KULLANICI_TETIKLI = ("onAppear", "refreshable", "Button", "onTapGesture")
    for m in re.finditer(r"\b" + TAZELEME_FIILI + r"\s*\(", kod):
        onceki = kod[max(0, m.start() - 600) : m.start()]
        if ".onReceive" in onceki[-260:]:
            continue                        # H1 zaten ölçüyor
        if any(t in onceki[-260:] for t in KULLANICI_TETIKLI):
            continue                        # kullanıcı tetikledi — meşru
        # Periyodik bir kaynağa bağlı mı? (timer/tik sayacı/TimelineView)
        if re.search(r"onChange\s*\(\s*of:\s*\w*(?i:tik|tick|timer|refresh)", onceki[-300:]) or \
           re.search(r"\b(Timer|TimelineView)\b", onceki[-300:]):
            surucu += 1
            g = re.search(r"\bguard\b", onceki[-300:])
            if not g:
                ihlaller.append(
                    f"`{TAZELEME_FIILI}` periyodik bir sürücüden çağrılıyor ama "
                    "`.onReceive` DIŞINDA ve guard YOK — kusur taşınmış, kapı "
                    "susturulmuş olurdu (sessiz bypass)."
                )

    for arg, govde in onreceive_bloklari(kod):
        cagri = re.search(r"\b" + TAZELEME_FIILI + r"\s*\(", govde)
        if not cagri:
            continue
        surucu += 1
        etiket = arg.strip()[:32]

        # ── H1: guard VAR MI ve çağrıdan ÖNCE Mİ
        g = re.search(r"\bguard\b([\s\S]*?)\belse\b", govde)
        if not g:
            ihlaller.append(
                f"`.onReceive({etiket})` gövdesi `{TAZELEME_FIILI}` çağırıyor "
                "ama hiçbir `guard` yok — tik KOŞULSUZ. Sayfalanmış liste her "
                "tikte sayfa 1'e kesilir, kuyruk `.onAppear`ı `loadMore()`u "
                "yeniden ateşler: kendini besleyen ağ döngüsü."
            )
            continue
        if g.start() > cagri.start():
            ihlaller.append(
                f"`.onReceive({etiket})` gövdesinde `guard` var ama "
                f"`{TAZELEME_FIILI}` çağrısından SONRA geliyor — koruma yanlış "
                "aralığı sarıyor ([[feedback_koruma_zamanlamaya_birakilmaz]])."
            )
            continue

        yuklem = yuklemi_coz(kod, g.group(1))

        # ── H2: DÖRT KAPI  (`items.count` VM birleştiriyorsa aranmaz)
        for terim, niye in KAPILAR.items():
            if terim == "items.count" and vm_merge:
                continue                    # kök kapandı — vaat tutuluyor
            # Sözcük sınırıyla: `ondeX`/`gorunurMu` gibi başka bir ad kapı sayılmaz.
            if not re.search(r"\b" + re.escape(terim) + r"\b", yuklem):
                ihlaller.append(
                    f"`.onReceive({etiket})` kapısında `{terim}` YOK — {niye}."
                )

        # ── H3: sayfa boyu AÇIKÇA geçiliyor mu
        ap = govde.index("(", cagri.end() - 1)
        kp = eslesen(govde, ap, "(", ")")
        arglar = govde[ap + 1 : kp] if kp > 0 else ""
        if "limit:" not in arglar:
            ihlaller.append(
                f"`{TAZELEME_FIILI}` çağrısı `limit:` geçirmiyor — sayfa boyu "
                "varsayılandan gelirse, ölçüm (`items.count <= sabit`) ile "
                "ÇEKİLEN sayfa sessizce ayrışabilir."
            )

        # ── H4: sabit ↔ ViewModel varsayılanı EŞİTLİĞİ (sağırlık koruması)
        sm = re.search(r"items\.count\s*<=?\s*(?:Self\.)?([A-Za-z_]\w*)", yuklem)
        if not sm:
            if "items.count" in yuklem:
                ihlaller.append(
                    "Sayfalama terimi bir SABİTLE karşılaştırılmıyor — "
                    "`items.count <= <sabit>` beklenir; ölçülemeyen eşik, "
                    "eşik değildir."
                )
        else:
            sabit_ad = sm.group(1)
            deger = sabit_degeri(kod, sabit_ad)
            if deger is None:
                ihlaller.append(
                    f"Sayfa boyu sabiti `{sabit_ad}` sayısal bir `let` olarak "
                    "çözülemedi — nöbet burada SAĞIR kalır."
                )
            elif vm_limit is not None and deger != vm_limit:
                ihlaller.append(
                    f"İKİ AYRI SAYFA GERÇEĞİ: `{sabit_ad}` = {deger} ama "
                    f"`StoreItemsViewModel.{TAZELEME_FIILI}` varsayılan "
                    f"`limit:` = {vm_limit}. Ölçüm, çekilen sayfadan başka bir "
                    "sayfayı ölçüyor."
                )

    # ── H6: sürücü Timer'ı görünüm ömrünce SABİT (Blok 529-d1)
    # `private let t = Timer.publish(...).autoconnect()` struct her yeniden
    # kurulduğunda yeni yayıncı doğurur; üst görünüm aralıktan sık çizilirse
    # `.onReceive` yeniden abone olur ve tik HİÇ ateşlemez (ölçüldü: 80 sn 0 tik).
    if surucu:
        for m in re.finditer(r"(?m)^[^\n]*\bTimer\.publish\s*\([^\n]*\.autoconnect\(\)", kod):
            if "@State" not in m.group(0):
                ihlaller.append(
                    "Tik Timer'ı `@State` değil — struct her yeniden kurulduğunda "
                    "yeni yayıncı, `.onReceive` yeniden abone olur, tik hiç dolmaz."
                )

    # ── H5: aralık tabanı (sürücü varsa)
    if surucu:
        for m in re.finditer(r"Timer\.publish\s*\(\s*every:\s*([\d.]+)", kod):
            sn = float(m.group(1))
            if sn < ARALIK_TABANI:
                ihlaller.append(
                    f"Tik aralığı {sn}s — {ARALIK_TABANI}s tabanının ALTINDA. "
                    "Yükseltmek serbest, düşürmek değil (pil bütçesi)."
                )

    return surucu, ihlaller


# ═══ VAKUM — nöbet kendini İKİ SENTETİK örnekle sınar ═══════════════════════
# Çapa sentetik girdiye kurulur: kapı BUGÜNÜN dosyasına değil, kusurun ve
# düzeltmenin ŞEKLİNE bakar.
_IYI = """
struct V: View {
  @State private var onde = true
  @State private var gorunur = false
  @State private var showSearch = false
  @State private var activeSheet: A? = nil
  private static let sayfaBoyu = 10
  @State private var refreshTimer = Timer.publish(every: 8, on: .main, in: .common).autoconnect()
  private var tazelemeIzni: Bool {
    gorunur && onde && !showSearch && activeSheet == nil
      && storeItemsVM.items.count <= Self.sayfaBoyu
  }
  var body: some View {
    Z()
      .onReceive(storeItemsVM.$buyStoreError) { e in routePurchaseError(e) }
      .onReceive(refreshTimer) { _ in
          guard tazelemeIzni else { return }
          storeItemsVM.loadFirstPage(forceRefresh: true, limit: Self.sayfaBoyu)
      }
  }
}
"""

# 🔴 KÖTÜ = DÜZELTME ÖNCESİ ŞEKİL. Dikkat: gerekçe yorumu DÖRT KAPININ DA
# adını sayıyor ve `guard` sözcüğü kodda duruyor — düz grep burada yeşil
# kalır. Nöbet BAĞIRMALI.
_KOTU = """
struct V: View {
  // Tik dört kapıdan geçer: onde, !showSearch,
  // activeSheet == nil, storeItemsVM.items.count <= Self.sayfaBoyu.
  @State private var showSearch = false
  private static let sayfaBoyu = 10
  private let refreshTimer = Timer.publish(every: 8, on: .main, in: .common).autoconnect()
  var body: some View {
    Z()
      .onReceive(refreshTimer) { _ in
          guard !showSearch else { return }
          storeItemsVM.loadFirstPage(forceRefresh: true)
      }
  }
}
"""

# 🔴 ÜÇÜNCÜ sentetik: sürücü HİÇ YOK (pull-to-refresh'e geçilmiş). Nöbet
# burada SUSMALI ama sürücü sayısını 0 saymalı — "kapılı" ile "ölçülecek tik
# yok" aynı yeşil olamaz.
_SURUCUSUZ = """
struct V: View {
  var body: some View { Z().refreshable { storeItemsVM.refresh() } }
}
"""


def vakum_kontrolu() -> str | None:
    n, iyi = kod_analizi(_IYI, 10)
    if n != 1:
        return f"bilinen-İYİ örnekte sürücü {n} sayıldı (1 olmalı)."
    if iyi:
        return "bilinen-İYİ örnek İHLAL üretti — yanlış kırmızı: " + iyi[0]

    n, kotu = kod_analizi(_KOTU, 10)
    if n != 1:
        return f"bilinen-KÖTÜ örnekte sürücü {n} sayıldı (1 olmalı)."
    metin = " | ".join(kotu)
    eksik = [k for k in ("gorunur", "onde", "activeSheet", "items.count") if k not in metin]
    if eksik:
        return (
            "bilinen-KÖTÜ örnek (düzeltme öncesi şekil) YAKALANMADI — eksik "
            f"uyarı: {', '.join(eksik)}. Yorum ayıklayıcı ölü ya da kapı kendi "
            "kurulumunu ölçüyor."
        )
    if "limit:" not in metin:
        return "bilinen-KÖTÜ örnekte `limit:` eksikliği yakalanmadı."
    if "`@State` değil" not in metin:
        return "bilinen-KÖTÜ örnekte `private let` Timer (H6) yakalanmadı."
    # `\bonde\b`: kapıda yalnız `ondeX` varsa kapı YOK sayılır.
    _, benzer = kod_analizi(_IYI.replace("gorunur && onde &&", "gorunur && ondeX &&"), 10)
    if not any("kapısında `onde` YOK" in i for i in benzer):
        return "`onde` sözcük sınırıyla aranmıyor — `ondeX` kapı sayıldı."

    n, bos = kod_analizi(_SURUCUSUZ, 10)
    if n != 0 or bos:
        return f"sürücüsüz örnek 0 sürücü vermedi (n={n}, ihlal={len(bos)})."

    # Eşitlik (H4) gerçekten ölçülüyor mu: İYİ örnek + AYRIŞIK VM varsayılanı.
    _, ayrisik = kod_analizi(_IYI, 20)
    if not any("İKİ AYRI SAYFA GERÇEĞİ" in i for i in ayrisik):
        return "sabit ↔ ViewModel eşitliği ÖLÇÜLMÜYOR — nöbet sağırlaşabilir."

    # Yorum ayıklayıcı canlı mı (dize içindeki `//` korunmalı).
    if "//" in kodu_ayikla('let a = 1 // yorum'):
        return "yorum ayıklayıcı ÖLÜ — yorumlar koda karışıyor."
    if '"http://x"' not in kodu_ayikla('let u = "http://x"'):
        return "yorum ayıklayıcı dize içindeki `//` işaretini kesiyor."
    return None


def vm_varsayilan_limit(ham_vm: str) -> int | None:
    kod = kodu_ayikla(ham_vm)
    m = re.search(
        r"\bfunc\s+" + TAZELEME_FIILI + r"\s*\([^)]*\blimit:\s*Int\s*=\s*(\d+)", kod
    )
    return int(m.group(1)) if m else None


def main() -> int:
    for y in (HEDEF, VM):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    kor = vakum_kontrolu()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        return 1

    vm_kaynak = VM.read_text(encoding="utf-8")
    vm_limit = vm_varsayilan_limit(vm_kaynak)
    if vm_limit is None:
        print(
            f"🔴 ÖLÇÜLEMEDİ: `StoreItemsViewModel.{TAZELEME_FIILI}` varsayılan "
            "`limit:` okunamadı — sayfa boyu eşitliği kanıtlanamaz."
        )
        return 1

    # VM'in ŞEKLİ okunur: ilk sayfa listeyi EZİYOR mu, BİRLEŞTİRİYOR mu.
    # Bu, docstring'deki yazılı sözün karşılığıdır (bkz. `vm_birlestiriyor_mu`).
    vm_merge = vm_birlestiriyor_mu(vm_kaynak)

    surucu, ihlaller = kod_analizi(
        HEDEF.read_text(encoding="utf-8"), vm_limit, vm_merge
    )

    if ihlaller:
        print(f"🔴 PAZAR TAZELEME İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print(
            "\n  Emsal kapı: TerminalCaravanView.tazelemeIzni "
            "(gorunur · onde · showSearch · activeSheet · items.count)."
        )
        return 1

    if surucu == 0:
        # "Kapılı" ile "ölçülecek tik yok" AYNI yeşil olamaz.
        print(
            "✅ PAZAR TAZELEME: periyodik force-refresh sürücüsü YOK "
            "(ölçülecek tik yok) — sayfa boyu ViewModel'de "
            f"{vm_limit}."
        )
        return 0

    print(
        f"✅ PAZAR TAZELEME TEMİZ: {surucu} sürücü, {len(KAPILAR)}/{len(KAPILAR)} "
        f"kapı çözüldü · sayfa boyu {vm_limit} (view ↔ ViewModel eşit)"
    )
    return 0


sys.exit(main())
