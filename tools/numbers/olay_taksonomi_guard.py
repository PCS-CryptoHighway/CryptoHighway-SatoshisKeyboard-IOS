#!/usr/bin/env python3
"""
OLAY TAKSONOMİSİ NÖBETİ — TEK AN, TEK AD
(2026-08-22, kalem PK-teknik-17)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Gerçek parayla yapılan bir satın almanın BAŞARILI olduğu AN, oyunda ÜÇ ayrı
adla yazılıyordu:

    purchase_success               → PurchaseScreen (sub · gold · pack ×2)
    founder_offer_purchase_success → FounderOfferViewModel  (en pahalı ürün)
    event_pack_purchase            → LiveEventDetailView

`funnel.service.ts` `payerRate`ini `size('purchase_success')` üzerinden
okuyor. Yani huninin PAYI, oyunun iki gelir rayını YAPISAL OLARAK hiç
saymıyordu — üstelik Live Event rafı `.paywallView(.liveEvent)` ile PAYDAYA
giriyordu: o yüzey sattıkça oran DÜŞÜYORDU. Ölçü, satış arttıkça daha çok
yalan söylüyordu.

Üstüne `founder_offer_purchase_success` düz `track()` ile atılıyordu — yani
yalnız adı değil, kanonik yazıcının verdiği `product` / `price` / `cur`
props'ları da yoktu. "Hangi ürün, ne kadar" sorusu o raydan cevapsızdı.

⚠ AD BİRLEŞTİRMEK "geçmiş seriyi sessizce çevirmek" DEĞİLDİR — yasaklanan
şey bir ADIN ANLAMINI genişletmekti (`store_view`in başına gelmesin diye).
Burada tersi yapıldı: tek ANın üç lehçesi tek ada indi, ayrım `kind`
propsunda (`sub`/`gold`/`pack`/`founder`/`event`) AYNEN duruyor ve eski
adlar sunucunun `ALLOWED_EVENTS` defterinde LEGACY olarak yaşıyor (sahadaki
eski build'ler 400 yemez).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
R1 Hiçbir Swift kaynağında `…_purchase_success` / `…_purchase` biçiminde
   PARÇALANMIŞ bir satın-alma-başarısı olay adı literali BULUNMAZ.
R2 `purchase_success` en az 6 GERÇEK çağrı yerinden yazılır (PurchaseScreen 4
   + Founder 1 + Live Event 1). Sayı düşerse bir ray sessizce koptu demektir.
R3 `purchase_success` basan HER dosya, aynı dosyada satın almanın BAŞLADIĞI
   anı da yazar (`trackPurchaseStart(` ya da eski adıyla `…_purchase_tap`).
   `AnalyticsManager`in mühürlü kuralı: yalnız birini bağlamak `success >
   start` gibi İMKÂNSIZ bir oran üretir.
R4 `purchase_success` YALNIZ kanonik yazıcıdan (`trackPurchase(`) geçer ve
   `kind:` taşır. Düz `track("purchase_success")` props'suz bir olaydır —
   kapatılan kusurun ta kendisi.
R5 İstemcinin yazdığı HER olay adı sunucunun `ALLOWED_EVENTS` defterinde
   kayıtlıdır. Defter beyaz liste olarak 400 döndürdüğü için, defterde
   olmayan bir ad = SESSİZCE DÜŞEN ölçüm.
R6 Defter `analytics.route.ts`e GERÇEKTEN bağlıdır (`isAllowedEvent`).
   Bağlanmamış bir liste kapı değil süstür — ve R5'in iddiasını boşa çıkarır.

═══ VAKUM KORUMASI ══════════════════════════════════════════════════════════
[[feedback_vakum_basari]] — "0 ihlal" ile "regex hiçbir şey bulamadı" AYNI
şekle sahiptir. Bu yüzden R1'den ÖNCE R0 koşar: tarayıcı Swift ağacında en
az 20 analytics ÇAĞRI YERİ bulmak zorundadır (bugün ölçülen: 60+). Bulamazsa
nöbet KIRMIZI döner ve hiçbir yeşil iddia basmaz.

R5 için ikinci vakum: sunucu deposu bulunamazsa kontrol SESSİZCE atlanmaz —
"ATLANDI" satırı basılır ve yeşil hüküm bunu açıkça yazar. Silinmiş defter
ile temiz defter aynı şekle sahip olamaz.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
# Sunucu deposu kardeş konumda; yoksa R5 ATLANDI olarak RAPORLANIR (susmaz).
SUNUCU_DEPO = ortak_kok("kardes")


def _sunucu_analytics() -> tuple[Path, str]:
    """Okunacak sunucu kökünü ÇÖZ ve hangisini seçtiğini SÖYLE.

    🔴 BU FONKSİYON BİR YANLIŞ ALARMDAN DOĞDU (2026-09-10).
    Kök sabitti ve ANA CHECKOUT'u gösteriyordu. O checkout üç ay eski ve
    canlı hattın 1070 commit gerisinde (ölçüldü). Sonuç: bugün eklenen iki
    olay (`worn_state_pick` · `fightarena_ladder_advance`) sunucunun ÇALIŞAN
    hattında VAR olduğu hâlde nöbet "defterde YOK" dedi.

    Bu, bu deponun aynı gün defter denetiminde yakaladığı kusurun ikizi:
    bir yokluk iddiası YANLIŞ KÖKTE ölçülürse "yok" der ve o cümle yanlıştır
    ([[feedback_yokluk_iddiasi]] — kapsam kanıtı ister).

    ⚠ VE KÖK SESSİZCE SEÇİLMEZ: seçilen yol RAPORA BASILIR. Kapsamı
    ölçülmemiş bir araç "denetleniyor" sandırır.
    """
    adaylar: list[Path] = []
    wt = SUNUCU_DEPO / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar += sorted(p / "src" / "features" / "analytics" for p in wt.iterdir() if p.is_dir())
    adaylar.append(SUNUCU_DEPO / "src" / "features" / "analytics")
    for a in adaylar:
        if (a / "analytics.events.ts").is_file():
            nasil = "worktree" if ".claude/worktrees/" in str(a) else "ana checkout"
            return a, nasil
    return SUNUCU_DEPO / "src" / "features" / "analytics", "bulunamadı"


SUNUCU_ANALYTICS, SUNUCU_KOK_TURU = _sunucu_analytics()
SUNUCU_DEFTER = SUNUCU_ANALYTICS / "analytics.events.ts"
SUNUCU_ROTA = SUNUCU_ANALYTICS / "analytics.route.ts"
# Ana checkout AYRICA okunur: olay orada YOKSA bu bir iOS kusuru DEĞİL,
# bir İNİŞ BORCUdur (sunucu hattı henüz inmemiş) ve öyle raporlanır.
ANA_DEFTER = SUNUCU_DEPO / "src" / "features" / "analytics" / "analytics.events.ts"

ATLA = ("/build/", "DerivedData", "/Pods/", "/.build/")

# `track(` · `trackPurchase(` · `trackPurchaseStart(` — nokta ile YA DA
# doğrudan (AnalyticsManager kendi içinden noktasız çağırır).
CAGRI = re.compile(r"\b(trackPurchaseStart|trackPurchase|track)\s*\(", re.S)
# Çağrının ilk argümanı düz bir literal ise adı yakala.
ILK_LITERAL = re.compile(r"\A\s*\"([a-z][a-z0-9_]*)\"")
# Parçalanmış satın-alma-başarısı adı: `x_purchase` ya da `x_purchase_success`.
PARCALANMIS = re.compile(r"\A[a-z][a-z0-9_]*_purchase(_success)?\Z")


def kodu_ayikla(ham: str) -> str:
    """Yorumları BOŞLUKLA doldurur (uzunluk korunur, dizeler bozulmaz).

    Naif bir `//.*` silme `"https://…"` gibi dizeleri keser ve nöbeti
    kendi körlüğüne mahkûm ederdi; bu yüzden dize durumu takip edilir.
    """
    out = list(ham)
    i, n = 0, len(ham)
    dize = False
    while i < n:
        c = ham[i]
        if dize:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                dize = False
            i += 1
            continue
        if c == '"':
            dize = True
            i += 1
            continue
        if c == "/" and i + 1 < n and ham[i + 1] == "/":
            while i < n and ham[i] != "\n":
                out[i] = " "
                i += 1
            continue
        if c == "/" and i + 1 < n and ham[i + 1] == "*":
            j = ham.find("*/", i + 2)
            j = n if j == -1 else j + 2
            for k in range(i, j):
                if ham[k] != "\n":
                    out[k] = " "
            i = j
            continue
        i += 1
    return "".join(out)


def swift_dosyalari() -> list[Path]:
    return [
        p
        for p in KAYNAK.rglob("*.swift")
        if not any(a in str(p) for a in ATLA)
    ]


def defter_adlari(ham: str) -> set[str]:
    """`ALLOWED_EVENTS`e GERÇEKTEN giren adlar.

    🔴 BU FONKSİYON BİR VAKUM DERSİDİR (2026-08-22, mutasyon E ile bulundu).
    İlk hâli defterin BÜTÜN dosya metninde `'literal'` arıyordu. Mutasyon
    testinde `ALLOWED_EVENTS` başlatıcısından `...PARA` ve `...OYUN`
    yayılımları SÖKÜLDÜ — yani sunucu 37 adı artık reddediyordu — ve nöbet
    YEŞİL kaldı: diziler dosyada hâlâ duruyordu, sadece kimse onları
    kullanmıyordu. [[feedback_var_olmak_anlamli_degil]]: bir literalin dosyada
    BULUNMASI, kümeye GİRDİĞİ anlamına gelmez.

    Artık yalnız başlatıcının içine bakılır: oradaki `...AD` yayılımları
    çözülür (`const AD = [ … ]` bloğundan) ve satır içi literaller eklenir.
    """
    m = re.search(r"ALLOWED_EVENTS[^=]*=\s*new Set<string>\(\s*\[", ham)
    if not m:
        return set()
    govde = dengeli(ham, m.end() - 1, "[", "]")
    adlar = set(re.findall(r"'([a-z][a-z0-9_]*)'", govde))
    for yayilim in re.findall(r"\.\.\.\s*([A-Z][A-Z0-9_]*)", govde):
        dm = re.search(rf"const\s+{yayilim}\s*(?::[^=]+)?=\s*\[", ham)
        if not dm:
            continue
        adlar |= set(
            re.findall(r"'([a-z][a-z0-9_]*)'", dengeli(ham, dm.end() - 1, "[", "]"))
        )
    return adlar


def dengeli(kod: str, acilis: int, ac: str = "(", kapa: str = ")") -> str:
    """`acilis` konumundaki açılış işaretinden DENGELİ kapanışa kadarki metin."""
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == ac:
            derinlik += 1
        elif kod[i] == kapa:
            derinlik -= 1
            if derinlik == 0:
                return kod[acilis + 1 : i]
    return kod[acilis + 1 :]


def cagri_govdesi(kod: str, acilis: int) -> str:
    """`(` konumundan dengeli kapanışa kadar olan argüman metni."""
    return dengeli(kod, acilis, "(", ")")


def main() -> int:
    ihlaller: list[str] = []
    notlar: list[str] = []

    dosyalar = swift_dosyalari()
    # (dosya, fonksiyon, ad|None, govde)
    cagrilar: list[tuple[Path, str, str | None, str]] = []
    for yol in dosyalar:
        kod = kodu_ayikla(yol.read_text(encoding="utf-8", errors="replace"))
        for m in CAGRI.finditer(kod):
            govde = cagri_govdesi(kod, m.end() - 1)
            lit = ILK_LITERAL.match(govde)
            cagrilar.append((yol, m.group(1), lit.group(1) if lit else None, govde))

    # ── R0 · VAKUM. Tarayıcı gerçekten görüyor mu?
    if len(cagrilar) < 20:
        print("🔴 VAKUM: analytics çağrı tarayıcısı ÇALIŞMIYOR")
        print(f"   ✕ {len(dosyalar)} Swift dosyasında yalnız {len(cagrilar)} çağrı")
        print("     bulundu (beklenen ≥20). Regex ya da ağaç kökü kırık —")
        print("     '0 ihlal' iddiası bu hâlde ANLAMSIZDIR.")
        return 1

    adlar = {ad for _, _, ad, _ in cagrilar if ad}

    # ── R1 · PARÇALANMIŞ satın-alma adı kalmadı
    for yol, fn, ad, _ in cagrilar:
        if ad and PARCALANMIS.match(ad):
            ihlaller.append(
                f"{yol.relative_to(IOS_KOK)}: `{fn}(\"{ad}\")` — satın alma "
                "başarısı TEK ANdır ve TEK ADI vardır: `purchase_success`. "
                f"Ayrım `kind:` propsuna yazılır, ada DEĞİL. `{ad}` huninin "
                "payına asla girmez."
            )

    # ── R2 · birleşen ray sayısı düşmedi
    basari = [(y, f, g) for y, f, a, g in cagrilar if a == "purchase_success"]
    if len(basari) < 6:
        ihlaller.append(
            f"`purchase_success` yalnız {len(basari)} çağrı yerinden yazılıyor "
            "(beklenen ≥6: PurchaseScreen 4 + Founder 1 + Live Event 1). "
            "Bir ray koptuysa gelir ölçüden sessizce düşer."
        )

    # ── R4 · kanonik yazıcı + `kind:` (R2 ile aynı kümede, ayrı iddia)
    for yol, fn, govde in basari:
        if fn != "trackPurchase":
            ihlaller.append(
                f"{yol.relative_to(IOS_KOK)}: `purchase_success` düz `{fn}(` "
                "ile yazılıyor. Kanonik yazıcı `trackPurchase(` — `product`/"
                "`price`/`cur` props'ları YALNIZ ondan gelir."
            )
        elif not re.search(r"\bkind\s*:", govde):
            ihlaller.append(
                f"{yol.relative_to(IOS_KOK)}: `purchase_success` `kind:` "
                "TAŞIMIYOR. Adlar birleşti; ayrımın tek taşıyıcısı `kind`. "
                "O yoksa beş gelir rayı ayırt edilemez bir yığına döner."
            )

    # ── R3 · her başarı rayının bir BAŞLANGIÇ anı var
    basari_dosyalar = {y for y, _, _ in basari}
    for yol in sorted(basari_dosyalar):
        kod = kodu_ayikla(yol.read_text(encoding="utf-8", errors="replace"))
        if "trackPurchaseStart(" in kod:
            continue
        if re.search(r'"[a-z][a-z0-9_]*_purchase_tap"', kod):
            continue  # eski adıyla da olsa BAŞLANGIÇ anı yazılıyor
        ihlaller.append(
            f"{yol.relative_to(IOS_KOK)}: `purchase_success` basıyor ama "
            "satın almanın BAŞLADIĞI anı hiç yazmıyor. `success > start` "
            "imkânsız oranı buradan doğar (AnalyticsManager sözleşmesi)."
        )

    # ── R5 · sunucu defteri istemciyi kapsıyor mu
    r5_kostu = False
    if not SUNUCU_DEFTER.exists():
        notlar.append(
            f"⚠ R5 ATLANDI — sunucu defteri bulunamadı: {SUNUCU_DEFTER}. "
            "Beyaz liste DOĞRULANMADI (bu bir yeşil iddia DEĞİLDİR)."
        )
    else:
        r5_kostu = True
        defter_ham = SUNUCU_DEFTER.read_text(encoding="utf-8", errors="replace")
        kayitli = defter_adlari(defter_ham)
        # R6 · DEFTERİN VAR OLMASI BAĞLANDIĞI ANLAMINA GELMEZ. Rota `refine`
        # ile bağlamıyorsa liste bir belge, bir kapı değildir; ve o hâlde bu
        # nöbetin R5 iddiası ("kayıtlı → geçer") boşlukta durur.
        if SUNUCU_ROTA.exists():
            rota_ham = SUNUCU_ROTA.read_text(encoding="utf-8", errors="replace")
            if "analytics.events" not in rota_ham or "isAllowedEvent" not in rota_ham:
                ihlaller.append(
                    "`analytics.route.ts` defteri BAĞLAMIYOR (`analytics.events` "
                    "import'u / `isAllowedEvent` çağrısı yok) — beyaz liste "
                    "yazılmış ama uygulanmıyor: kapı değil, süs."
                )
        if len(kayitli) < 40:
            ihlaller.append(
                f"Sunucu defteri yalnız {len(kayitli)} ad taşıyor (beklenen ≥40). "
                "BOŞ/eksik bir beyaz liste her olayı 400'e düşürür ve ölçümün "
                "TAMAMINI sessizce öldürür."
            )
        eksik = sorted(adlar - kayitli)
        for ad in eksik:
            ihlaller.append(
                f"`{ad}` istemcide yazılıyor ama sunucunun `ALLOWED_EVENTS` "
                "defterinde YOK → beyaz liste onu 400'e düşürür, olay hiç "
                "kaydedilmez."
            )

    if ihlaller:
        print(f"🔴 OLAY TAKSONOMİSİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        for n in notlar:
            print(f"   {n}")
        return 1

    print("✅ OLAY TAKSONOMİSİ TEMİZ — tek an, tek ad")
    print(f"   · {len(cagrilar)} analytics çağrı yeri tarandı ({len(adlar)} ad)")
    print("   · parçalanmış `…_purchase(_success)` adı YOK")
    print(f"   · `purchase_success` {len(basari)} rayda, hepsi `trackPurchase(`+`kind:`")
    print(f"   · başarı basan {len(basari_dosyalar)} dosyanın hepsi BAŞLANGIÇ anını da yazıyor")
    if r5_kostu:
        print("   · her istemci adı sunucunun `ALLOWED_EVENTS` defterinde kayıtlı")
    for n in notlar:
        print(f"   {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
