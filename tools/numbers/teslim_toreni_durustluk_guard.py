#!/usr/bin/env python3
"""
TESLİM TÖRENİ DÜRÜSTLÜĞÜ — oyunun EN PAHALI anı nöbetsizdi (PK-compliance-33)

═══ KUSUR NEYDİ ═════════════════════════════════════════════════════════════
`PurchaseAscensionHost` + `PackRevealHost` + `PurchaseSuccessBadge` — oyuncunun
PARA ÖDEDİKTEN sonra gördüğü üç yüzey — **hiçbir compliance gereği tarafından
sahiplenilmemişti**. Davranış bugün DOĞRU, ama onu tutan tek şey bir YORUMDU:

    "Rigged reveal yok, sahte rarity yok, şans yok — oyuncu tam olarak
     ödediği şeyin indiğini görür."

Yorum bir kapı değildir. Bir gerileme burada **sessiz** kalırdı.

═══ NE ÖLÇÜLÜYOR — VE NEYİ ÖLÇMEDİĞİ ═══════════════════════════════════════
Bu nöbet ÜÇ değişmezi tutar:

  K1 ŞANS YOK      — üç tören yüzeyinde rastgelelik çağrısı olamaz.
  K2 GERÇEK YOL    — `forPack`/`forGrant` (sunucu gerçeğini aynalayan iki
                     fabrika) içindeki her `PackRevealItem` alanı KAYNAK
                     NESNEDEN okunmalı; literal olamaz.
  K3 YEDEK YEDEKTE — temsilî `forSubscription` YALNIZ `.unreported` dalında
                     kullanılabilir. Sunucu grant özetini DÖNDÜRDÜĞÜNDE
                     (`.granted`) tören `forGrant`ten kurulmalıdır.

🔴 K3 BU NÖBETİN ASIL SEBEBİDİR ve niye onu ayrı yazdığım şudur: ilk
yazdığım hâli `forSubscription`ın `quantity: 1, tier: .standard` satırını
KUSUR sandı ve **yanlış alarm** verdi. Ölçünce o satırın bilinçli olduğu
görüldü — eski sunucu sürümü grant özeti döndüremediğinde tören hiç
oynamasın diye konmuş, belgeli bir yedek. Yanlış alarm veren nöbet
düzeltilmezse bir hafta içinde kapatılır ([[feedback_nobet_sadakati]]).
⇒ Kural "hiçbir yerde sabit olmasın"dan "**yedek yedekte kalsın**"a çekildi:
tehlike sabitin VARLIĞI değil, sunucu gerçeği elimizdeyken TEMSİLİ basmaktır.

⚠ NE ÖLÇMÜYOR: `forSubscription`ın Gold sayılarının `subs.*.fp1` ile
hizası — onu `toren_sabitligi_guard.py` ölçüyor (44× fazla-iddia kusuru
orada kapandı). İki nöbet çakışmaz, tamamlar.

═══ NİYE YORUMLAR AYIKLANIYOR ══════════════════════════════════════════════
Bu üç dosyanın başlıkları kusuru ANLATIYOR ve metnini ALINTILIYOR ("şans
yok", "her item .standard, adet 1"). Ham tarama bu cümleleri kodun kendisi
sanardı ([[feedback_yorum_kodu_taklit_eder]]). Önce yorum düşer, sonra ölçüm.

MUTASYON KANITI:
  MT1 `.granted` dalı `forGrant` yerine temsili basar   → 🔴 K3 (asıl kusur)
  MT2 `forGrant` içinde `quantity: $0.quantity` → `1`   → 🔴 K2
  MT3 törene `Int.random(in:)` sokulur                   → 🔴 K1
  MT4 `forPack` içinde `tier:` sabit `.standard` olur    → 🔴 K2
  MT5 dedektör körleştirilir (dosya listesi boşalır)     → 🔴 vakum
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
# Satın alma töreninin ÜÇ yüzeyi. Liste boşalırsa MT5 yakalar.
TOREN = [
    "CryptoHighway/Components/Animations/PurchaseAscensionHost.swift",
    "CryptoHighway/Components/Animations/PackRevealHost.swift",
    "CryptoHighway/Components/Common/PurchaseSuccessBadge.swift",
]
SATIN_ALMA = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
# Sunucu gerçeğini aynalayan İKİ fabrika — burada literal olamaz.
GERCEK_FABRIKALAR = ["forPack", "forGrant"]
# Şans üreten çağrılar. Parantez ZORUNLU: `randomAccess` gibi adlar yenmesin.
SANS = re.compile(r"\.random\(|\.randomElement\(|\.shuffled\(|\.shuffle\(")


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(
        l for l in metin.split("\n")
        if not l.strip().startswith(("//", "///"))
    )


def fabrika_govdesi(kaynak: str, ad: str):
    """`static func <ad>` gövdesini SÜSLÜ PARANTEZ sayarak alır.

    🔴 İki kez yanlış yazdım, ikisini de vakum kapısı (K2) yakaladı — "0
    kontrol"ü "temiz" saymasaydı ikisi de SESSİZ geçerdi:
      1. `^(\\s*)static func` — `\\s` yeni satırı da yutuyor, girinti şişiyor,
         gövde ilk satırda kapanıyordu.
      2. girinti tabanlı kapanış — `forGrant` imzası ÇOK SATIRLI ve kapanış
         `    ) -> PackRevealPayload {` girintisi imzayla AYNI, gövde daha
         başlamadan bitiyordu.
    Parantez sayımı ikisinden de bağımsızdır.
    """
    m = re.search(r"^[ \t]*static func %s\b" % re.escape(ad), kaynak, re.M)
    if not m:
        return None
    kalan = kaynak[m.start():]
    acildi = False
    derinlik = 0
    for i, ch in enumerate(kalan):
        if ch == "{":
            acildi = True
            derinlik += 1
        elif ch == "}":
            derinlik -= 1
            if acildi and derinlik == 0:
                return kalan[:i + 1]
    return kalan if acildi else None


def kaynaktan_mi(deger: str) -> bool:
    """Değer bir NESNEDEN mi okunuyor, yoksa yerinde mi uyduruluyor?

    Kabul: `pack.gold` · `$0.quantity` · `item.itemCode` ·
           `TierDisplayInfo.from(internalLevel: $0.level).tier` (türetim —
           içinde kaynak okuması VAR).
    Ret  : `1` · `.standard` · `"ITM_001"` — literal.
    """
    d = deger.strip()
    return bool(d) and bool(re.search(r"(\$\d+|\b[a-z][A-Za-z0-9]*)\.[a-zA-Z]", d))


def main() -> int:
    hata = []

    # 🔴 VAKUM — NÖBET ÖNCE KENDİNİ SINAR (MT5). Liste boşalırsa aşağıdaki
    # döngü hiç dönmez ve "kusur yok" der; boş kümede her iddia doğrudur
    # ([[feedback_vakum_basari]]).
    if len(TOREN) != 3 or len(GERCEK_FABRIKALAR) != 2 or not SANS.pattern:
        print("🔴 VAKUM: kural kümeleri bozulmuş (tören %d/3 · fabrika %d/2) — "
              "bu nöbet ÖLÇMÜYOR" % (len(TOREN), len(GERCEK_FABRIKALAR)))
        return 1

    govde = {}
    for rel in TOREN + [SATIN_ALMA]:
        p = KOK / rel
        if not p.exists():
            print(f"🔴 DOSYA YOK: {rel}")
            return 1
        g = yorumsuz(p.read_text(encoding="utf-8"))
        if len(g) < 300:
            print(f"🔴 VAKUM: {Path(rel).name} yorumsuz gövdesi {len(g)} bayt — "
                  "tarama kör olabilir")
            return 1
        govde[rel] = g

    # ── K1 · ŞANS YOK ─────────────────────────────────────────────────────
    for rel in TOREN:
        for i, l in enumerate(govde[rel].split("\n"), 1):
            if SANS.search(l):
                hata.append(f"K1 ŞANS: {Path(rel).name}:{i} — satın alma töreni "
                            f"bir kumar değildir → {l.strip()[:66]}")

    # ── K2 · GERÇEK YOL: iki fabrikada her alan kaynaktan ────────────────
    host = govde["CryptoHighway/Components/Animations/PackRevealHost.swift"]
    n_alan = 0
    for fab in GERCEK_FABRIKALAR:
        g = fabrika_govdesi(host, fab)
        if g is None:
            hata.append(f"K2 VAKUM: `{fab}` fabrikası bulunamadı — sunucu "
                        "gerçeğini aynalayan yol sökülmüş olabilir")
            continue
        cagri = re.search(r"PackRevealItem\(([^)]*(?:\([^)]*\)[^)]*)*)\)", g, re.S)
        if not cagri:
            hata.append(f"K2 VAKUM: `{fab}` içinde `PackRevealItem(` yok — "
                        "0 kontrol bir başarı değil bir KÖRLÜKTÜR")
            continue
        for alan in ("code", "quantity", "tier"):
            am = re.search(r"\b%s\s*:\s*([^,\n]+)" % alan, cagri.group(1))
            n_alan += 1
            if not am:
                hata.append(f"K2 ALAN EKSİK: `{fab}` → `{alan}` yok")
            elif not kaynaktan_mi(am.group(1)):
                hata.append(
                    f"K2 SABİT ALAN: `{fab}.{alan}` = `{am.group(1).strip()[:30]}` "
                    "— sunucu gerçeğini aynalaması gereken fabrika DEĞER UYDURUYOR. "
                    "Eksik-iddia da bir yanlış beyandır.")

    # ── K3 · YEDEK YEDEKTE: `.granted` dalı temsili basamaz ──────────────
    # ⚠ Kural ROLE bağlı, varlığa değil: `forSubscription`ın VAR OLMASI kusur
    # değildir (belgeli bir yedektir). Kusur, sunucu GERÇEĞİ VERMİŞKEN temsili
    # basmaktır ([[feedback_varlik_sorgusu_kordur]] — kaç kez · nerede · hangi rolle).
    ps = govde[SATIN_ALMA]
    m = re.search(r"case \.granted\(([^)]*)\):(.*?)case \.nothingGranted", ps, re.S)
    if not m:
        hata.append("K3 VAKUM: `.granted` dalı bulunamadı — abonelik teslim "
                    "töreninin yolu değişmiş, kural artık ÖLÇMÜYOR")
    else:
        dal = m.group(2)
        if "forGrant(" not in dal:
            hata.append("K3 YEDEK ÖNE GEÇTİ: `.granted` dalı `forGrant(` "
                        "KURMUYOR — sunucu ne verdiğini söylemişken oyuncuya "
                        "TEMSİL gösteriliyor. Bu 2026-08-12'de kapatılan kusurdur: "
                        "ödeyene aldığından AZI gösterilir.")
        if re.search(r"object:\s*representative\b", dal):
            hata.append("K3 YEDEK ÖNE GEÇTİ: `.granted` dalı temsilî payload'ı "
                        "doğrudan post ediyor.")

    if hata:
        print("🔴 TESLİM TÖRENİ DÜRÜSTLÜĞÜ — %d KUSUR" % len(hata))
        for h in hata:
            print(f"   · {h}")
        print("\n   Oyuncu para ödedi. Gördüğü şey ödediğinin BİREBİR kendisi olmalı:")
        print("   şans yok · sahte rarity yok · eksik-iddia yok.")
        return 1

    print("✅ teslim töreni dürüst — 3 yüzeyde şans 0 · %d fabrika alanının "
          "hepsi kaynaktan · yedek yalnız `.unreported` dalında" % n_alan)
    return 0


if __name__ == "__main__":
    sys.exit(main())
