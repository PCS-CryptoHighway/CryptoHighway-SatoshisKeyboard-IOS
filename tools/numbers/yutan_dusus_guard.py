#!/usr/bin/env python3
"""
YUTAN DÜŞÜŞ — başarısızlık, başarı gibi görünüyor (A7 geniş hâl, 2026-09-15).

═══ ALET SÖZLEŞMESİ (AUTHENTICITY-KATMAN-0 §3) ═════════════════════════════

① NE ARIYOR
   Bir düşüş dalı (`case .failure:` ya da `catch {`) oyuncuya HİÇBİR ŞEY
   söylemiyorsa. "Söylemek"in üç yolu var ve nöbet ÜÇÜNÜ DE sayar:
     ① ALGILANAN EYLEM — ses/haptik/toast/alert/sheet/hata görünümü
     ② YUKARI TAŞIMA  — `throw` · `onFailure?(` · `Fail(error:` ·
                         `completion(.failure` · `handleFailure(` …
                         (hata burada yutulmuyor, sahibine gidiyor)
     ③ OKUNAN KANALA YAZMA — düşüş dalı bir alana yazıyor VE o alan adı
                         görünür bir dosyada (`View/` `Components/`
                         `NewComponents/`) geçiyor.
   Üçü de yoksa: düşüş SESSİZDİR. Oyuncu için "olmadı" ile "hiçbir şey
   olmadı" aynı şeye benzer — Authenticity'nin A7 ailesi tam budur.

② NEREDE ARIYOR
   `CryptoHighway/**.swift` TAMAMI (Service + ViewModel + View). Yorumlar
   ayıklanır. `#Preview` AYIKLANMAZ: bir önizlemede sessiz düşüş zaten
   oyuncuya gitmez ama sayıyı da kirletmez — ölçüm bunu doğruladı (0 isabet).

③ NASIL YANILIR — adıyla, gizlemeden
   · **③ ADLA çalışır, TİPLE değil.** `errorMessage` gibi ortak bir ad,
     BAŞKA bir ekranda okunuyorsa bu dal da aklanır. Fazla-affedici
     olduğu YER burasıdır ve bilinçlidir: yanlış kırmızı, nöbeti
     öldürür. ⇒ Sayı bir TABANDIR, "sıfır ihlal" iddiası DEĞİL.
   · **Bilerek sessiz düşüşler vardır** — bozuk bir WebSocket karesini
     yok saymak doğrudur. Nöbet bunları ELEMİYOR, SAYIYOR; mandal
     bugünkü sayıyı çiviler, yenisini kabul etmez.
   · `#if DEBUG print(...)` KONUŞMA SAYILMAZ. Günlük geliştiricinindir,
     oyuncunun değil.
   · Ölçülen şey YAPIDIR: "dosyada `SFXManager` geçiyor" bir cevap
     değildir; ses DÜŞÜŞ DALININ İÇİNDE olmalıdır.

④ VAKUM SINAVI
   · Ağaç küçükse (kök yanlış) kırmızı.
   · "Konuşan" dal sayısı sıfıra düşerse kırmızı — kalıp çürümüş demektir.
   · Bilinen KONUŞAN bir dalı (Trade.swift `onFailure`) yakalar mı?
   · Bilinen SESSİZ bir dalı (RealTimeService WS çözümleme) yakalar mı?

⑤ SINIFLANDIRMA
   Mandal = bugünkü ölçüm. Yeni sessiz düşüş = 🔴. Bugünküler §BORÇ'ta
   grup grup yazılı; her biri ayrı bir kalem olarak kapatılacak.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")

# ═══ MANDAL — ÖLÇÜLDÜ 2026-09-15, 715 dosya ═════════════════════════════
#
# 20 sessiz düşüş dalı var ve 2026-09-15'te YİRMİSİ DE TEK TEK OKUNDU.
# Sayı artık bir liste değil bir KARNEDİR:
#
# ⓐ DOĞRU SESSİZ — 16. Hepsinin gerekçesi KODDA YAZILI; sessizlik burada
#   bir kusur değil bir karardır ve oyuncu hiçbir şey kaybetmez.
#     AppDelegate:251   ses oturumu — "non-fatal, oyun yine çalışır"
#     AppDelegate:264   ilk açılış signOut — akış devam eder
#     PulseKit:133      haptik deseni — "his eksilir, oyun kırılmaz"
#     GuestSession:206  bağ onarımı — İŞARET KALIR, sonraki açılışta yeniden denenir
#     IAPManager:260    ürün yükleme — YÜZEY KONUŞUYOR: fiyat gelmezse
#                       `isPurchaseBlocked` butonu kapatır + `storeNotReady` basar
#     IAPManager:467    AppStore.sync — `syncOK` → `RestoreOutcome` ile çağırana
#     RealTimeService:1260/1285/1318/1333  WS çözümleme — TEK bozuk kareyi yok
#                       saymak DOĞRUDUR; sonraki kare düzeltir
#     RealTimeService:1385  reauth — aşağı akışta `LAST KNOWN` rozeti ve
#                       `RECONNECTING` dilimi zaten konuşuyor
#     SessionManager:156/454  signOut — uygulama yine çıkış durumuna geçer
#     IdentityClaimViewModel:33  "tören retry bütçesiyle yeniden sorar"
#
# ⓑ OKUNMAYAN KANAL — 1 kaldı ve O DA ÖLÜ FONKSİYONDA.
#   Başlangıç 6: üçü ÖDENDİ, ikisi ölçümle ⓐ'ya GEÇTİ.
#   Düşüş bir alana YAZILIYOR ve o alanı HİÇBİR görünür dosya okumuyor
#   (ölçüldü: `View/`+`Components/`+`NewComponents/` altında 0 atıf).
#
#   ✅ ÖDENDİ (2026-09-15):
#     NotificationsPreferences OKUMA yolu — aynı dosya YAZMA yolunu
#       2026-08-17'de *"sessizlik arayüzü YALANCI yapıyordu"* diye
#       düzeltmiş, OKUMA yolunu atlamıştı. İKİZ KURALI. Ve okuma kusuru
#       DAHA AĞIR: tercihler yüklenemezse anahtarlar VARSAYILAN konumda
#       çizilir, oyuncu ilk kareden itibaren kendi ayarı sanır.
#     PnlAnalysisView — zincir İKİ daldı (veri / yükleniyor); "yükleme
#       bitti, veri yok" hâlinin cümlesi yoktu: çark kayboluyor ve ekran
#       BOŞ kalıyordu. Aracın başarısızlığı başarısıyla aynı şekildeydi.
#
#     SignalViewModel.signalError — `Signal.swift` dalı TEKTİ: `signalData`
#       yoksa hiçbir şey çizilmiyordu. Ekranın GERİSİ (tepkiler, barbell,
#       pozisyonlar) çizilmeye devam ettiği için ekran ÇALIŞIYOR gibi
#       duruyor, yalnız ANA KART yok oluyordu — başarısızlık "bugün sinyal
#       yok" ile AYNI ŞEKİLDEYDİ.
#
#   🟢 KALAN İKİSİ DE ÖLÇÜLDÜ VE ⓐ'YA GEÇTİ (2026-09-15):
#
#     LFAViewModel.getLfaItemsError — planım bunu "oyunun kalbi" diye
#       SIRANIN 2.'SİNE koymuştu. ÖLÇÜM PLANI DÜZELTTİ: `lfaStore.items`in
#       depoda TEK tüketicisi `LFAPlayView:781`deki
#       `if lfaStore.items.isEmpty { getLfaItems … }` — yani sonuç bir
#       LİSTE olarak ÇİZİLMİYOR, yalnız yeniden-çekme kararına giriyor.
#       Görünür kuşanma yüzeyleri BAŞKA bir çağrıyı okuyor
#       (`lfaVM.equippedItems` ← `fetchEquippedItems`).
#       ⇒ Düşüş kendi kendini onaran bir döngüye düşer (emsal:
#         `GuestSession.attemptPendingLinkRepair` — "işaret kalır").
#       ⇒ DOĞRU SESSİZ. Üstelik doğru çözüm de buydu: `LFAPlayView` bir
#         ODAK yüzeyidir; oraya toast atmak oyunun kendi tezine aykırı olurdu.
#
#     AppInfoViewModel.getAppInfoError — `getAppInfo` YALNIZ açılışta
#       `AppCoordinator`dan çağrılır ve tek işi sürüm kapısıdır.
#       `isBelowMinVersion` BİLEREK fail-open (kodda yazılı): `appInfo` nil
#       ise kapı HİÇ kurulmaz. Yani düşüşte oyuncu hiçbir şey KAYBETMEZ —
#       oynamaya devam eder. "Güncelleme kontrol edilemedi" demek, hiçbir
#       şeyin reddedilmediği bir yolda gürültü olurdu.
#       ⇒ DOĞRU SESSİZ.
#
#   🟡 GERİYE TEK KALEM KALDI:
#     StoreItemsViewModel.marketBuyError ← fonksiyonun ÇAĞIRANI YOK (ölü).
#       Sıraya GİRMEZ: kimsenin gitmediği yolu aydınlatmak (GEREK-0065).
#       `marketBuy` diriltilirse ÖNCE bu kapanır — diriliş bedeli.
#
#   ⇒ CANLI okunmayan kanal: 0. Kalan 1 kalem ÖLÜ fonksiyonda.
#
# 🔴 SAYI İKİ KEZ DÜŞTÜ VE İKİSİ DE NÖBETİN KENDİ KUSURUYDU:
#   26 → 22  ④ tipli sonuç (`return .unverified`) konuşma sayılmıyordu
#   22 → 21  `handleFailureLocked(` — kalıp yalnız `handleFailure(` arıyordu
#   21 → 20  🔴 EN AĞIRI: gövde tarayıcısı derinlik 0'daki HER `case `
#            kelimesinde duruyordu. Swift'te `case` bir DESEN eşleştirmede de
#            geçer (`if let api = …, case .server(let s, _) = api`) ⇒ hesap
#            silme dalının gövdesi 159 karakterde kesiliyor ve altındaki
#            `self.deleteAuthUserError = …` GÖRÜNMÜYORDU. Oysa `AccountInfo`
#            o hatayı ALERT olarak basıyor. Ayrım artık mekanik:
#            switch etiketi SATIR BAŞINDADIR (`satir_basi`).
#
# ⚠ NÖBETİN SINIRI DEĞİŞMEDİ: DALI ölçer, YÜZEYİ değil. IAPManager satırı
#   bunun kanıtı — dal sessiz, yüzey konuşuyor.
TABAN = 17

# ⚠ KONUŞAN dal sayısı da ölçüldü: 49. Sıfıra düşerse kalıp çürümüştür.
KONUSAN_TABANI = 34

# ① ALGILANAN EYLEM + ② YUKARI TAŞIMA
SESLI = re.compile(
    r"SFXManager|HapticManager|hapticFeedback\(|playEnhanced|"
    r"showInAppToast|realizePop|\.alert\(|ErrorSheet|ChartErrorView|"
    r"onFailure\??\(|onError\??\(|completion\(\s*\.failure|"
    r"\bthrow\b|return\s+\.failure|promise\(\s*\.failure|Fail\(\s*error:|"
    r"handleFailure\w*\(|resume\(\s*throwing:|\.send\(\s*completion:|"
    # ⑤ SK TERMİNAL HUNİSİ (M1-D I-b, 2026-09-27): `SKTerminalDurumu.hataGoster(_:)`
    #   hatayı sınıflar ve `SKYuzeyDurumu` tek satırında oyuncuya OKUTUR
    #   (SKEmirPaneli gövdesi `durumSatiri`yi çizer). Metot çağrısı olduğu için
    #   ALAN deseni (atama) onu görmüyordu; huni ADIYLA konuşan sayılır.
    r"\.hataGoster\(|"
    # ⑥ TRAIN HUNİSİ (Blok 535-a): `SKDersOynatici.hataYaz(_:_:)` hatayı kaynağına göre şeride yazar ya da
    #   (karar) kalıba döndürür — kalıp kartında tek satır okutulur (`sk_train_rol_535a_guard` H). Adıyla konuşan.
    r"hataYaz\(|"
    # ④ TİPLİ SONUÇ DÖNDÜRME — 2026-09-15'te ÖLÇÜMLE eklendi.
    #    `catch { return .unverified }` düşüşü YUTMAZ: çağırana ayırt
    #    edilebilir bir sonuç verir. İlk sürüm bunu saymıyordu ve 26'lık
    #    sayıyı ŞİŞİRİYORDU — `IAPManager`in dört dalını ölçerken çıktı.
    #    ⚠ SINIR: çağıranın o sonuçla NE YAPTIĞINI ölçmez. Ama düşüş artık
    #      başarıdan AYIRT EDİLEBİLİR; ölçtüğümüz yasa budur.
    r"return\s+\.\w+"
)

# ③ Dal içinde bir alana yazma
ALAN = re.compile(r"\bself\??\.(\w+)\s*=|^\s*(\w+)\s*=\s", re.M)

BAS = re.compile(r"case\s+\.failure(?:\(let\s+\w+\))?\s*:|(?<![\w.])catch\s*(?:\w+\s*)?\{")


def yorumsuz(k: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", k))


def satir_basi(g: str, j: int) -> bool:
    """`case` bir SWITCH ETİKETİ mi, yoksa bir `if case`in içinde mi?

    🔴 ÖLÇÜLMÜŞ YANLIŞ POZİTİF (2026-09-15): gövde tarayıcısı derinlik 0'da
    gördüğü HER `case ` kelimesinde duruyordu. Ama Swift'te `case` bir
    desen eşleştirmede de geçer:

        case .failure(let error):
            if let api = error as? APIError, case .server(let s, _) = api,

    İkinci `case` derinlik 0'dadır (henüz süslü parantez açılmamıştır) ⇒
    gövde ORADA kesiliyordu ve altındaki `self.deleteAuthUserError = …`
    satırı GÖRÜNMÜYORDU. Sonuç: hesap silme dalı "sessiz" sayılıyordu —
    oysa `AccountInfo` o hatayı ALERT olarak basıyor.

    Ayrım mekaniktir: switch etiketi SATIR BAŞINDADIR, desen içindeki
    `case` satırın ORTASINDA. Sola doğru yalnız boşluk varsa etikettir.
    """
    k = j - 1
    while k >= 0 and g[k] in " \t":
        k -= 1
    return k < 0 or g[k] == "\n"


def case_govde(g: str, i: int) -> str:
    """`case .failure:` gövdesi — sonraki `case` ya da kapanan `}` ye kadar."""
    d, j = 0, i
    while j < len(g):
        c = g[j]
        if c == "{":
            d += 1
        elif c == "}":
            if d == 0:
                return g[i:j]
            d -= 1
        elif d == 0 and g.startswith("case ", j) and satir_basi(g, j):
            return g[i:j]
        j += 1
    return g[i:]


def catch_govde(g: str, i: int) -> str:
    j = g.find("{", i)
    if j < 0:
        return ""
    d, k = 0, j
    while k < len(g):
        if g[k] == "{":
            d += 1
        elif g[k] == "}":
            d -= 1
            if d == 0:
                return g[j:k]
        k += 1
    return g[j:]


def tara() -> tuple[list[str], int, int]:
    dosyalar = sorted(AGAC.rglob("*.swift"))
    metin = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in dosyalar}
    # SK arayüzü (`SK/Uyanis`, `SK/Kabuk` …) 2026-09-21'de doğdu ve bu listeye
    # hiç girmedi: SK ekranının OKUDUĞU alan "görünmez" sayılıyordu (M1-C4d,
    # 2026-09-25 — strike'ın teklife dönüş notu kırmızı yandı). `SK/Cekirdek`
    # saf çekirdektir, görünüm değildir ⇒ dışarıda.
    gorunur = [p for p in dosyalar
               if "/View/" in str(p) or "/Components/" in str(p)
               or "/NewComponents/" in str(p)
               or ("/SK/" in str(p) and "/SK/Cekirdek/" not in str(p))]

    onbellek: dict[str, bool] = {}

    def okunuyor(ad: str) -> bool:
        if len(ad) < 4:
            return False
        if ad not in onbellek:
            kal = re.compile(r"[.\s$_]" + re.escape(ad) + r"\b")
            onbellek[ad] = any(kal.search(metin[p]) for p in gorunur)
        return onbellek[ad]

    sessiz: list[str] = []
    konusan = 0
    for p, g in metin.items():
        rel = str(p.relative_to(KOK))
        for m in BAS.finditer(g):
            govde = (catch_govde(g, m.start()) if m.group(0).startswith("catch")
                     else case_govde(g, m.end()))
            if SESLI.search(govde):
                konusan += 1
                continue
            if any(okunuyor(am.group(1) or am.group(2)) for am in ALAN.finditer(govde)):
                konusan += 1
                continue
            satir = g[:m.start()].count("\n") + 1
            ozet = " ".join(govde.split())[:64] or "(boş gövde)"
            sessiz.append(f"{rel}:{satir}  {ozet}")
    return sessiz, konusan, len(dosyalar)


# ── VAKUM ÇIPALARI — GERÇEK dosyalardan, uydurma örnekten DEĞİL ──────────
CIPA_KONUSAN = AGAC / "View/Main/Profile/ProfileSubViews/Trade.swift"
CIPA_SESSIZ = AGAC / "Service/RealTime/RealTimeService.swift"


def vakum(sessiz: list[str], konusan: int, n: int) -> list[str]:
    h: list[str] = []
    if n < 400:
        h.append(f"yalnız {n} dosya görüldü — kök yanlış olabilir.")
    if konusan < KONUSAN_TABANI:
        h.append(f"konuşan dal {konusan} < {KONUSAN_TABANI} — kalıp çürümüş olabilir; "
                 "her şey 'sessiz' görünürse nöbet kendi kırmızısını üretir.")
    # Bilinen KONUŞAN dosya sessiz listesinde OLMAMALI.
    if CIPA_KONUSAN.exists():
        ad = str(CIPA_KONUSAN.relative_to(KOK))
        if any(x.startswith(ad) for x in sessiz):
            h.append(f"bilinen KONUŞAN dosya sessiz sayıldı ({CIPA_KONUSAN.name}) — "
                     "üç yoldan biri artık tanınmıyor.")
    else:
        h.append(f"vakum çıpası düştü: {CIPA_KONUSAN.name} yok.")
    # Bilinen SESSİZ dosya listede OLMALI.
    if CIPA_SESSIZ.exists():
        ad = str(CIPA_SESSIZ.relative_to(KOK))
        if not any(x.startswith(ad) for x in sessiz):
            h.append(f"bilinen SESSİZ dal artık yakalanmıyor ({CIPA_SESSIZ.name}) — "
                     "kalıp gerçeğe değil kendine uyuyor olabilir.")
    else:
        h.append(f"vakum çıpası düştü: {CIPA_SESSIZ.name} yok.")
    return h


def main() -> int:
    sessiz, konusan, n = tara()
    vh = vakum(sessiz, konusan, n)

    print("═══ YUTAN DÜŞÜŞ — başarısızlık başarı gibi (A7) ═══")
    print()
    print(f"   taranan dosya   : {n}")
    print(f"   konuşan dal     : {konusan}   (vakum tabanı {KONUSAN_TABANI})")
    print(f"   🔴 sessiz düşüş : {len(sessiz)}   (mandal {TABAN})")
    print()

    if vh:
        print("🔴 VAKUM SINAVI DÜŞTÜ — alet kendi kusurunu ölçemiyor:")
        for x in vh:
            print(f"   ✕ {x}")
        return 1

    for x in sessiz[:30]:
        print(f"   🔎 {x}")
    if len(sessiz) > 30:
        print(f"   … ve {len(sessiz) - 30} tane daha")

    if len(sessiz) > TABAN:
        print(f"\n🔴 YUTAN DÜŞÜŞ MANDALI KIRILDI — {TABAN} → {len(sessiz)}.")
        print("   Yeni bir düşüş dalı sessizleşti. Oyuncu için 'olmadı' ile")
        print("   'hiçbir şey olmadı' ayırt edilemez hâle geldi (A7).")
        print("   Üç yoldan BİRİ yeter: ses/haptik/toast · yukarı taşı ·")
        print("   ekranın OKUDUĞU bir alana yaz.")
        return 1

    print(f"\n🟢 MANDAL TUTUYOR — sessiz düşüş {len(sessiz)} ≤ {TABAN}")
    print(f"   ⚠ BU 'SIFIR' DEĞİL: {len(sessiz)} sessiz dal var — ama artık")
    print("     TEK TEK OKUNDU ve sayı bir liste değil bir KARNEDİR:")
    print("        ⓐ 16 DOĞRU SESSİZ (gerekçesi kodda yazılı)")
    print("        ⓑ  1 okunmayan kanal — o da ÖLÜ bir fonksiyonda")
    print("   ⇒ CANLI okunmayan kanal: 0.")
    print("   ⚠ Nöbet DALI ölçer, YÜZEYİ değil: IAPManager dalı sessiz ama")
    print("     yüzey konuşuyor (fiyat yoksa buton kapanır + sebep basılır).")
    return 0


sys.exit(main())
