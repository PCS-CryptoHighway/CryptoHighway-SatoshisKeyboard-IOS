#!/usr/bin/env python3
"""DOKTRİN SESİ — katalog TEK ağızdan konuşur (D1 vaat · D2 konum · D3 kuyruk).

═══ NİYE TEK DOSYA ════════════════════════════════════════════════════════
Üç kural da aynı şeyi ölçer: *aynı iddia iki farklı ağızdan söylenemez.*
Her sınıfın KENDİ tabanı ve KENDİ mutasyonu var; ortak olan yalnız katalog
okuma. Ayrı ayrı üç dosya yazmak nöbet değil kalabalık üretirdi.

─── D1 · VAAT DİLİ (PK-dil-09 · GEREK-2412/2417/2223) ─────────────────────
"Coming soon" bir SÖZDÜR ve tarihi yoktur: oyuncuya bekleyiş satar, karşılığı
yoktur — *tarih verilemeyen vaat bir BORÇTUR.* Doktrinin karşılığı bir gecikme
değil bir HÂLDİR: `Sealed. / Mühürlü.` (canlı emsal: `caravan.sealed.body` ·
`vip.sealed.body` · `orders.sealed.title`).

⚠ YANLIŞ POZİTİF TUZAĞI — ve ilk taslağım ona düşecekti: TR'de `yakında`
KAPANIŞ uyarısında da geçer (`orders.closingSoon.title` = "The Convergence
yakında kapanıyor"; Sezon 1 satırları). O cümlelerin ARKASINDA gerçek bir
sezon bitişi var — yani vaat değil UYARI. Ayrım: **açılış vaadi yasak,
kapanış uyarısı serbest.** Kapanış fiili taşıyan değer muaftır.

Kapsam DEĞERLER ve ANAHTARLAR — çünkü cümle-anahtar arama ıskasında EKRANA
BASILIR (PK-dil-03): yasaklı ifadeyi anahtarda saklamak onu gizlemez.

─── D2 · KONUM CÜMLESİ (PK-dil-10 · GEREK-2268/2220/2365) ─────────────────
Konum cümlesi ÜÇ varyanttaydı ve `wallet.barbell.positioning` AYNI ANAHTARDA
iki dilde İKİ FARKLI İDDİA söylüyordu (EN "Simulated money" ↔ TR "Sahte para").
Kanon Reader'ın ONAYLADIĞI planda yazılı (`continue-nifty-pnueli.md` ×8) ve
mağaza paketinde aynen geçiyor (`play-listeleme-uyum-paketi.md`):
  EN "Real prices. Fake money. Real discipline."
  TR "Gerçek fiyatlar. Sahte para. Gerçek disiplin."
⇒ Hizalama TR'ye değil **EN'e** uygulandı; kayıtlı karar üzerine yazılmadı
([[feedback_karar_kaydi_once]]).

⚠ `SIMULATED` çipi/filigranı BU KURALIN DIŞINDA ve MÜHÜRLÜ
(`SimulatedChartWatermark:26` — "kanonik EN", F3.1 [K]). Kural yalnız KONUM
CÜMLESİNİ tanır: "Real prices." / "Gerçek fiyatlar." bir CÜMLE olarak
(nokta ile) geçen değer. `account.seatShare.message` ("gerçek fiyatlar,
sanal para" — VİRGÜL) bilerek dışarıda.

─── D3 · KUYRUK SIRASI (PK-dil-11 · GEREK-2286/2287/2244) ─────────────────
🔴 KALEMİN ÖNCÜLÜ YANLIŞ OKUNABİLİR: "P1X ALTI formda" bir YAZIM sayımı
değildir — `P1X` katalogda 232 kez ve TEK yazımda geçer (+Türkçe ekleri
`P1X'i/'in/'ini/'inin` ve çift sembolü `P1XUSDT`). Kalemin saydığı şey
KUYRUK CÜMLESİDİR ("earned in play"), ve o gerçekten 7+ farklı cümle.

Ama 7 cümlenin hepsini tek mantraya indirmek nesri düzleştirirdi. ÖLÇÜLEN
gerçek kusur SIRADIR: baskın kanon 4 yerde **yasağı önce** söylüyor
("P1X is never sold — earned in play."), iki PARA yüzeyi ise tersine
çevirmişti. Para harcanan ekranda cümle ÖDÜLLE başlarsa "oyunda kazanılır"
satın alınanın bir ÖZELLİĞİ gibi okunur.

⇒ Kural yalnız PARA yüzeylerinde: yasak ifadesi kazanım ifadesinden ÖNCE.
⚠ `vip.guardrail` ters ama MÜHÜRLÜ — katalog yorumu onu "oyunun ADALET
cümlesi" ilan edip kuyruğunu adıyla çiviliyor. Muafiyet her koşumda
GEREKÇESİYLE basılır ([[feedback_muhur_kapsami_tiptir]]: muafiyet sessiz
olamaz).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
SATIR = re.compile(r'^\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*=\s*"([^"\\]*(?:\\.[^"\\]*)*)"\s*;')

# ── D1 ────────────────────────────────────────────────────────────────────
VAAT_EN = re.compile(r"coming soon|opens? soon|launching soon|not open yet|available soon", re.I)
VAAT_TR = re.compile(r"yakında", re.I)
KAPANIS_TR = re.compile(r"kapan|bit(iyor|ecek)|sona er|son gün", re.I)
D1_MUAF = {
    "events.cal.startingSoon": "TARİHLİ — sunucudan gelen `cal.soon` listesinin BAŞLIĞI; "
                               "altındaki her satırın gerçek başlangıç saati var "
                               "(LiveEventCalendarView.swift, section events: cal.soon). "
                               "Vaat değil ETİKET.",
}

# ── D2 ────────────────────────────────────────────────────────────────────
KONUM = re.compile(r"\b(Real prices|Gerçek fiyatlar)\s*\.", re.I)
KANON_PARA = {"en": "fake money", "tr": "sahte para"}

# ── D3 ────────────────────────────────────────────────────────────────────
PARA_YUZEYI = re.compile(r"^(purchase|subs|caravan|store|pack|gold|vip|offer|paywall)\.")
YASAK = re.compile(r"never sold|never bought|asla satılmaz|asla satın alınmaz", re.I)
KAZANIM = re.compile(r"earned in play|oyunda kazanılır|oynayarak kazanılır", re.I)
D3_MUAF = {
    "vip.guardrail": "MÜHÜR — katalog yorumu: \"oyunun ADALET cümlesidir\"; "
                     "kuyruğu adıyla çivili (\"earned in play\" → \"oynayarak KAZANILIR\")",
}

TABAN = {"D1": 0, "D2": 0, "D3": 0}


def oku(yol: Path):
    ciftler = []
    if not yol.exists():
        return ciftler
    for no, satir in enumerate(yol.read_text(encoding="utf-8").splitlines(), 1):
        m = SATIR.match(satir)
        if m:
            ciftler.append((no, m.group(1), m.group(2)))
    return ciftler


def d1(dil, ciftler):
    """Tarihsiz AÇILIŞ vaadi — anahtarda da değerde de."""
    out = []
    for no, k, v in ciftler:
        if k in D1_MUAF:
            continue
        for rol, metin in (("ANAHTAR", k), ("DEĞER", v)):
            if VAAT_EN.search(metin):
                out.append((dil, no, k, rol, metin, "EN vaat"))
            elif dil == "tr" and VAAT_TR.search(metin) and not KAPANIS_TR.search(v):
                out.append((dil, no, k, rol, metin, "TR vaat (kapanış fiili YOK)"))
    return out


def d2(dil, ciftler):
    """Konum cümlesi kanonik para kelimesini taşır."""
    out = []
    for no, k, v in ciftler:
        if KONUM.search(v) and KANON_PARA[dil] not in v.lower():
            out.append((dil, no, k, "DEĞER", v, f"kanon '{KANON_PARA[dil]}' yok"))
    return out


def d3(dil, ciftler):
    """Para yüzeyinde YASAK, KAZANIM'dan önce gelir."""
    out = []
    for no, k, v in ciftler:
        if not PARA_YUZEYI.match(k) or k in D3_MUAF:
            continue
        my, mk = YASAK.search(v), KAZANIM.search(v)
        if my and mk and my.start() > mk.start():
            out.append((dil, no, k, "DEĞER", v, "kazanım YASAKTAN önce geliyor"))
    return out


SINIFLAR = (("D1", "VAAT DİLİ", d1), ("D2", "KONUM CÜMLESİ", d2), ("D3", "KUYRUK SIRASI", d3))


def main() -> int:
    tablolar = {d: oku(y) for d, y in TABLOLAR.items()}
    toplam = sum(len(c) for c in tablolar.values())
    # VAKUM: katalog okunamazsa "0 ihlal" İYİ HABER DEĞİLDİR.
    if toplam < 2000:
        print(f"🔴 VAKUM: yalnız {toplam} satır okundu — katalog okuma kırık. "
              "'Sıfır ihlal' burada ÖLÇÜLMEMEKTİR.")
        return 1

    # MUAFİYET SESSİZ OLAMAZ — ve ÖLÜ de olamaz. Kataloğunda karşılığı kalmamış
    # bir muafiyet kimsenin vermediği bir aftır: bugün hiçbir şeyi örtmez, yarın
    # aynı adla doğan başka bir dizeyi sessizce örter ([[feedback_vakum_basari]]).
    kirmizi = 0
    mevcut = {k for c in tablolar.values() for _, k, _ in c}
    for etiket, muaf in (("D1", D1_MUAF), ("D3", D3_MUAF)):
        for anahtar, gerekce in sorted(muaf.items()):
            if anahtar in mevcut:
                print(f"⚪ {etiket} MUAF · {anahtar} — {gerekce}")
            else:
                kirmizi = 1
                print(f"🔴 {etiket} ÖLÜ MUAFİYET · {anahtar} katalogda YOK — "
                      "muafiyet kaldırılmalı (kimsenin vermediği af)")

    for kod, ad, fn in SINIFLAR:
        bulgular = [b for dil, c in tablolar.items() for b in fn(dil, c)]
        if len(bulgular) > TABAN[kod]:
            kirmizi = 1
            print(f"\n🔴 {kod} · {ad}: {len(bulgular)} > taban {TABAN[kod]}")
            for dil, no, k, rol, metin, neden in bulgular[:12]:
                print(f"   · {dil}:{no} [{rol}] {k[:44]!r} — {neden}")
                print(f"       {metin[:96]!r}")
        else:
            print(f"✅ {kod} · {ad}: {len(bulgular)} (taban {TABAN[kod]})")
    print(f"   kapsam: {toplam} katalog satırı")
    return kirmizi


if __name__ == "__main__":
    sys.exit(main())
