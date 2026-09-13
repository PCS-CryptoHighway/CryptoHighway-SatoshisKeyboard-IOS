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
# 22 sessiz düşüş dalı GERÇEKTEN var (ilk ölçüm 26'ydı; ④. konuşma yolu
# eklenince DÜŞTÜ — aşağıdaki PARA YOLU ölçümü onu doğurdu). İki grup:
#
#   ⓐ ALTYAPI / TAŞIYICI — 14
#     AppDelegate ×2 · PulseKit · GuestSession · SiwaIptal ×2 ·
#     RealTimeService ×6 · SessionManager ×2
#     Bir kısmı DOĞRU sessizdir (bozuk WS karesi yok sayılır); mandal
#     ayrım ölçülene kadar sayıyı çiviler.
#
#   ⓑ OKUNMAYAN KANAL — 8
#     AppInfoViewModel · IdentityClaimViewModel · LFAViewModel ·
#     NotificationsPreferencesViewModel · PnlStatsViewModel ·
#     SignalViewModel · StoreItemsViewModel · UserViewModel
#     Düşüş bir alana yazılıyor ve o alanı HİÇBİR görünür dosya okumuyor.
#
# 🔴 PARA YOLU ÖLÇÜLDÜ VE AKLANDI — ilk rapor `IAPManager`i "muhtemelen
#   gerçek kusur (PARA YOLU)" diye işaretlemişti. Dördü de okundu:
#     · `loadProducts` catch'i sessiz AMA YÜZEY KONUŞUYOR: fiyat gelmezse
#       `SubscriptionTierCard.isPurchaseBlocked` butonu KAPATIYOR ve
#       `offer.fault.storeNotReady` satırını basıyor (2026-08-12'de tam
#       bu kusur için kapatılmış).
#     · `AppStore.sync` düşüşü `syncOK`u düşürüyor ve `RestoreOutcome`la
#       çağırana gidiyor.
#     · `checkVerified` düşüşü `return .unverified` — tipli sonuç.
#     · 409 dalının kendi mantığı var.
#   ⇒ Paywall YALAN SÖYLEMİYOR. Bu, ölçümün beni durdurduğu BEŞİNCİ
#     yanlış iddia; ve aynı ölçüm nöbete ④. konuşma yolunu kazandırdı.
#
# ⚠ NÖBETİN KENDİ SINIRI — sayı 22 "22 kusur" DEMEK DEĞİLDİR:
#   nöbet DALI ölçer, YÜZEYİ değil. Bir dal sessiz olabilir ve yüzey
#   yokluğu dürüstçe anlatabilir (yukarıdaki paywall tam böyle). Sayı bir
#   ARAŞTIRMA LİSTESİDİR; her kalem ayrıca sınıflandırılır.
#
# ⚠ ÖLÇÜM BENİ İKİ KEZ YANLIŞ İDDİADAN DÖNDÜRDÜ:
#   1. İlk kalıbım `$buyStoreError` biçimini (Combine yayıncısı) görmedi
#      ve "satın alma hatası hiç okunmuyor" diyecektim. `TerminalCaravanView`
#      onu `.onReceive(storeItemsVM.$buyStoreError)` ile okuyor ve tam
#      bir hata dili kuruyor. Kalıba `$` eklendi.
#   2. `acceptBid`/`rejectBid`/`cancelBid` kanalları da "okunmuyor" çıktı —
#      doğru, ama hata `onFailure:` ile söyleniyor (ses + haptik + toast).
#      ⇒ ②. yol (YUKARI TAŞIMA) bu yüzden nöbetin yasasıdır.
TABAN = 22

# ⚠ KONUŞAN dal sayısı da ölçüldü: 49. Sıfıra düşerse kalıp çürümüştür.
KONUSAN_TABANI = 34

# ① ALGILANAN EYLEM + ② YUKARI TAŞIMA
SESLI = re.compile(
    r"SFXManager|HapticManager|hapticFeedback\(|playEnhanced|"
    r"showInAppToast|realizePop|\.alert\(|ErrorSheet|ChartErrorView|"
    r"onFailure\??\(|onError\??\(|completion\(\s*\.failure|"
    r"\bthrow\b|return\s+\.failure|promise\(\s*\.failure|Fail\(\s*error:|"
    r"handleFailure\(|resume\(\s*throwing:|\.send\(\s*completion:|"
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
        elif d == 0 and g.startswith("case ", j):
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
    gorunur = [p for p in dosyalar
               if "/View/" in str(p) or "/Components/" in str(p)
               or "/NewComponents/" in str(p)]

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
    print(f"   ⚠ BU 'SIFIR' DEĞİL: {len(sessiz)} sessiz dal GERÇEKTEN var")
    print("     (14 altyapı/taşıyıcı + 8 okunmayan kanal, başlıkta gruplu).")
    print("   ⚠ VE BU '22 KUSUR' DA DEĞİL: nöbet DALI ölçer, YÜZEYİ değil.")
    print("     Dal sessizken yüzey yokluğu dürüstçe anlatıyor olabilir —")
    print("     paywall tam böyle ölçüldü. Sayı bir ARAŞTIRMA LİSTESİDİR.")
    return 0


sys.exit(main())
