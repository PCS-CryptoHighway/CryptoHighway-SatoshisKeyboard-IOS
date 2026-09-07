#!/usr/bin/env python3
"""
CANLILIK DİLİMİ — İKİ KARDEŞ YÜZEY, TEK DİL (PK-dil-05, 2026-09-07)

═══ KAPATILAN KUSUR ═══════════════════════════════════════════════════════
Aynı bağlantı durumu iki kardeş yüzeyde **iki DİLDE** basılıyordu:

  · `TopNavigatorBar` (tam bar)  → `AppLocale.t("nav.offline.reconnecting")`
    ⇒ Türk oyuncu "ÇEVRİMDIŞI • BAĞLANIYOR — OYUN SÜRÜYOR" görüyordu
  · `HeaderView` (kompakt bar)   → HAM `"RECONNECTING"` / `"LINKING"` /
    `"\\(online) ONLINE"` literalleri ⇒ hemen altında İNGİLİZCE

Tek yerde kapatılan kusur ikizinde yaşar ([[feedback_ikiz_ekran]]).
GEREK-2462 (ikizde tedavisiz bırakılamaz) · GEREK-2276 (tek panelde karışık
dil) · GEREK-2364 ([Ç] chrome çevrilir).

═══ İKİ DURUM TR'DE BİRLEŞTİRİLMEDİ — ve bu kural da burada ══════════════
`HeaderView`in kendi C-02 yorumu `LINKING` ile `RECONNECTING`i AYRI durumlar
olarak tanımlıyor (bağlı-ama-veri-oturmadı ≠ kopuk) ve *"ikisi de yalan"*
diyor. TR'de ikisine birden "BAĞLANIYOR" demek o ayrımı silip yalanı geri
getirirdi. `linking → EŞLENİYOR` · `reconnecting → BAĞLANIYOR` (ikincisi
ikizin kaydıyla birebir). Bu nöbet iki değerin AYRI olduğunu da çiviler.

═══ YORUMLAR AYIKLANIR — ZORUNLU ══════════════════════════════════════════
`HeaderView.swift`in kendi yorumları kusuru ANLATIRKEN literalleri
ALINTILIYOR ("LINKING" ↔ "12 ONLINE" ↔ "RECONNECTING"). Ham metin taraması
bu cümleleri kodun kendisi sanardı ([[feedback_yorum_kodu_taklit_eder]]).

MUTASYON KANITI:
  MI1 HeaderView'e ham `"RECONNECTING"` geri konur   → 🔴
  MI2 ikiz anahtar kullanmayı bırakır                 → 🔴
  MI3 TR'de linking = reconnecting yapılır            → 🔴 (ayrım çöker)
  MI4 dedektör körleştirilir (jeton listesi boşalır)  → 🔴 vakum
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KOMPAKT = KOK / "CryptoHighway/NewComponents/Activity/HeaderView.swift"
IKIZ = KOK / "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# Kompakt barda HAM geçmesi YASAK jetonlar (kod gövdesinde, yorumda değil).
YASAK = ['"RECONNECTING"', '"LINKING"', ' ONLINE"']
# Kompakt barın kullanması ZORUNLU anahtarları.
ANAHTARLAR = [
    "activity.live.online",
    "activity.live.linking",
    "activity.live.reconnecting",
]


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(
        l for l in metin.split("\n")
        if not l.strip().startswith(("//", "///"))
    )


def dize(p: Path, anahtar: str):
    m = re.search(r'^"%s"\s*=\s*"([^"]*)"' % re.escape(anahtar),
                  p.read_text(encoding="utf-8"), re.M)
    return m.group(1) if m else None


def main() -> int:
    hata = []

    # 🔴 VAKUM — kural kümeleri sağlam mı (MI4).
    if len(YASAK) != 3 or len(ANAHTARLAR) != 3:
        print("🔴 VAKUM: kural kümeleri bozulmuş (yasak %d/3 · anahtar %d/3) — "
              "bu nöbet ÖLÇMÜYOR" % (len(YASAK), len(ANAHTARLAR)))
        return 1
    for p in (KOMPAKT, IKIZ, EN, TR):
        if not p.exists():
            print(f"🔴 DOSYA YOK: {p.name}")
            return 1

    kompakt = yorumsuz(KOMPAKT.read_text(encoding="utf-8"))
    ikiz = yorumsuz(IKIZ.read_text(encoding="utf-8"))
    if len(kompakt) < 500 or len(ikiz) < 500:
        print("🔴 VAKUM: yorumsuz gövde şüpheli biçimde küçük — tarama kör olabilir")
        return 1

    # ── 1 · KOMPAKT BAR: ham literal YASAK ────────────────────────────────
    for j in YASAK:
        if j in kompakt:
            hata.append(f"HAM LİTERAL: {KOMPAKT.name} içinde `{j}` — ikizi anahtar "
                        "kullanırken bu yüzey İngilizce basıyor")

    # ── 2 · KOMPAKT BAR: ÜÇ anahtarın ÜÇÜNÜ de okumalı ────────────────────
    # ⚠ Kural SAYIYA bağlı: biri unutulursa o hâl İngilizce kalır ve öteki
    # ikisi jetonu ayakta tutar ([[feedback_varlik_sorgusu_kordur]]).
    eksik = [a for a in ANAHTARLAR if f'"{a}"' not in kompakt]
    if eksik:
        hata.append(f"ANAHTAR EKSİK: {KOMPAKT.name} {len(ANAHTARLAR)-len(eksik)}/3 "
                    f"hâli yerelden okuyor — eksik: {eksik}")

    # ── 3 · İKİZ hâlâ anahtar kullanıyor mu (kural TEK YÖNLÜ değil) ───────
    if "nav.offline.reconnecting" not in ikiz:
        hata.append(f"İKİZ KAYDI: {IKIZ.name} `nav.offline.reconnecting` "
                    "kullanmayı bırakmış — bu kez kusur ÖTEKİ yüzeye geçti")

    # ── 4 · İKİ DURUM TR'DE AYRI KALMALI ──────────────────────────────────
    tr_link = dize(TR, "activity.live.linking")
    tr_recon = dize(TR, "activity.live.reconnecting")
    if tr_link is None or tr_recon is None:
        hata.append("TR dizesi eksik: linking/reconnecting")
    elif tr_link == tr_recon:
        hata.append(
            f"AYRIM ÇÖKTÜ: TR'de linking = reconnecting = `{tr_link}`. "
            "C-02 bu ikisini AYRI durum olarak tanımlıyor (bağlı-ama-veri-"
            "oturmadı ≠ kopuk); birleştirmek kapatılan yalanı geri getirir.")

    # ── 5 · TR gerçekten Türkçe mi (EN kopyası değil) ─────────────────────
    for a in ANAHTARLAR:
        e, t = dize(EN, a), dize(TR, a)
        if e is None or t is None:
            hata.append(f"DİZE EKSİK: `{a}` (EN {e is not None} · TR {t is not None})")
        elif e == t:
            hata.append(f"ÇEVİRİSİZ: `{a}` iki dilde AYNI (`{e}`)")

    if hata:
        print("🔴 CANLILIK DİLİMİ — %d KUSUR" % len(hata))
        for h in hata:
            print(f"   · {h}")
        print("\n   Aynı bağlantı durumu iki kardeş yüzeyde iki DİLDE basılamaz.")
        return 1

    print("✅ canlılık dilimi tek dilde — kompakt bar 3/3 anahtardan okuyor · "
          "ikiz kaydını koruyor · linking≠reconnecting (TR'de de)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
