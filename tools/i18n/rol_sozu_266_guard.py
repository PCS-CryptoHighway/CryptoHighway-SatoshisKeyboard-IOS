#!/usr/bin/env python3
"""
ROL SÖZÜ NÖBETİ — KARAR 98 · 99 · 101 · DENETIM-ROL-SOZU-2026-10-15.md §A · §B · §D
(iOS Blok 266 eki L2 `sk-ios-feda-266`; KARAR 57 · 81 c · 94)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Aynı rol TR'de birden çok sözle çiziliyordu: tap'ın sayı birimi «TIK» ↔
 «VURUŞ»; adlı denetime tap «Reforge'a bas» ↔ «Yola Çık'a dokun»; EN button
 «buton» · «tuş» · «düğme» (tuş bu üründe klavye tuşu ve aksiyon tuşudur —
 ikinci anlam yüklenmez); EN «didn't settle» «yerleşmedi» · «tamamlanamadı» ·
 «kaldırılamadı» ↔ komşu aile «tamamlanmadı». KARAR 98: tap = dokun, birim =
 vuruş · KARAR 99: button = düğme, «buton» 0 · KARAR 101: didn't settle =
 «tamamlanmadı». EN değişmez.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  R1 BEKLENEN — 29 Localizable satırı denetim metninde bayt bayt; EN anahtar var.
  R2 SÖZ — tr.lproj (.strings + .stringsdict) değerlerinde «buton» (butonu ·
     Buton …) 0 · «yerleşmedi» 0 · «tamamlanamadı» 0. Yorum satırı sayılmaz.
  R3 TIK — «tık» (tık · TIK · tıkla …) 0; ISTISNA adıyla (ses taklidi · EN
     «TICKS» ayrı sözcük, ölçüldü hüküm yok). İstisna sözü kaybederse BAYAT 🔴.
  R4 DÜĞME — EN değeri «button» taşıyan her anahtarın TR'sinde «tuş» 0.
  R7 ÜÇ NOKTA — TR değerlerinde «...» 0 (kanon «…», Onay 15 §L) · «TEKLİF/SOR» 0
     (BID/ASK = eşyaya teklif «TEKLİF VER», KARAR 104 b; Silkroad düğmesi ve yetersiz
     bakiye düğmesi aynı rol — emir defterinin Alış/Satış'ı ayrı rol).
  R8 REALIZE (KARAR 104 c) — TR değerlerde «realize» 0; EN «Realize» taşıyan satırın
     TR'sinde fiil «gerçekleştir» 0 (realize rolünün sözü «kapat»; «Gerçekleşmiş PnL» ad,
     fiil değil). Server aynası bekleyen `sk.pro.tus.realizeAll` ADIYLA; düzelirse BAYAT 🔴.
  R5 HUKUKİ — `accept_terms_and_privacy` (Reader) dokunulmaz: değer bayt bayt.
  R6 DEFTER — `rolsozu266_onaysiz_tr.txt` = onay bekleyen 3 satır (Onay 17 §B DÜZELT;
     KARAR 81 c). 26 ONAY satırı çıktı: ters kural — deftere dönerse 🔴.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · EN button anahtarı ≥ 10 · BEKLENEN 29.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
DEFTER = KOK / "tools" / "i18n" / "rolsozu266_onaysiz_tr.txt"

# DENETIM-ROL-SOZU-2026-10-15.md §A (b)(d) 4 · §B (b) 3 + 8 · §D (a) 7 + Onay 15 §L 7 (tr.lproj/Localizable.strings).
BEKLENEN: dict[str, str] = {
    "The gate didn't open. Check your connection and tap Start again.": "Kapı açılmadı. Bağlantını kontrol et ve Başla'ya tekrar dokun.",
    'Left button glows 1.9 s. Tap to fire Ultimate — consumes combo.': 'Sol düğme 1,9 sn parlar. Ultimate için dokun — komboyu tüketir.',
    'Right button glows after Ultimate. Tap to enter the 3.7 s boss phase.': "Ultimate'tan sonra sağ düğme parlar. 3,7 sn'lik boss fazına girmek için dokun.",
    'Hit the glowing left button.': 'Parlayan sol düğmeye bas.',
    'Right button glows. Tap fast.': 'Sağ düğme parlar. Hızlı dokun.',
    'trade.fault.rejectBid': 'Ret tamamlanmadı',
    'orders.mine.fault.cancel': 'Geri çekme tamamlanmadı',
    'trade.fault.cancelBid': 'Geri çekme tamamlanmadı',
    'trade.fault.acceptBid': 'Satış tamamlanmadı',
    'forge.tut.gate.desc': "Refine Master'ın, eşyanın mevcut seviyesinde ya da üstünde olmalı — +0'dan itibaren. Altındaysa Reforge düğmesi ölü kalır ve istediği seviyeyi söyler. Refine Master, Omegatsu'dan düşer.",
    'forge.tut.transparency.rate.desc': 'Etkin yüzde, denemeyi kurarken Reforge düğmesinin üstünde durur.',
    'tier.tut.rule.max.desc': 'MAX. Reforge, bedel panelini kapanış kartıyla değiştirir ve Reforge düğmesi ölür.',
    'lfa.rank.above.line': 'ÜSTÜNDEKİ · %1$@ · %2$d VURUŞ ÖNDE',
    'lfa.rank.above.you': 'SEN · #%1$d · %2$d VURUŞ',
    'forge.status.scroll.ready': "Copy Scroll hazır — Reforge'a dokun",
    'lfa.tut.chain.ulti.d': 'Sol düğme 1,9 sn parlar. Ultimate için dokun — komboyu tüketir.',
    'lfa.tut.chain.omeg.d': "Ultimate'tan sonra sağ düğme parlar. 3,7 sn'lik boss fazına girmek için dokun.",
    'lfa.tut.flow.s2.d': 'Parlayan sol düğmeye bas.',
    'lfa.tut.flow.s3.d': 'Sağ düğme parlar. Hızlı dokun.',
    'market.err.list': 'İlan tamamlanmadı',
    'market.err.delist': 'İlan kaldırma tamamlanmadı',
    'market.err.trade': 'İşlem tamamlanmadı',
    # Onay 15 §L (Blok 266 ekine ek): üç nokta kanonu «…» (53 satır).
    # Onay 17 §B DÜZELT (KARAR 104 b · c): `bidStoreItem` = eşyaya teklif → «TEKLİF VER» (emir defteri
    # Alış/Satış ayrı rol; 266 ekinin «ALIŞ/SATIŞ»ı yanlış roldü) · realize = «kapat» («Kapatılıyor…»).
    'Search...': 'Ara…',
    'Loading more...': 'Daha fazlası yükleniyor…',
    'market.harvest.cta.busy': 'Hasat ediliyor…',
    'terminal.priceLoading': 'Fiyat bilgisi yükleniyor…',
    'etiket.realizing': 'Kapatılıyor…',
    'BID/ASK': 'TEKLİF VER',
    'silkroad.insufficient.bidAsk': 'TEKLİF VER',
    # Onay 17 §D-2 kuyruğu (KARAR 104 c): realize = «kapat» (aynı EN `wallet.realizeAll`).
    'terminal.realizeAll': 'Tüm Pozisyonları Kapat',
}
# Onay 17 §B ONAY 26 — ters kural: metin BEKLENEN'de sabit, satır deftere DÖNMEZ (dönerse 🔴).
# Onay 18 §B: kalan 4 satır da ONAY (market.harvest.cta.busy · BID/ASK · silkroad.insufficient.bidAsk ·
# terminal.realizeAll) → defter boş, 30 satırın hepsi ters kuralda.
ONAY_BEKLEYEN: set[str] = set()
ONAYLI = set(BEKLENEN) - ONAY_BEKLEYEN
# R3 dar istisna: (tablo, anahtar) → neden. Boşaltmak serbest; eklemek karar.
ISTISNA = {
    ("ParallelLanes.strings", "boards.reward.taps"): "EN «TICKS» ayrı sözcük (tik/çentik) — §A A2 ölçüldü, hüküm yok",
    ("Localizable.strings", "sk.ajan.tesekkur"): "ses taklidi «Tuşlar tıklar» (EN «Keys click») — §A (a) istisnası",
}
# R8 dar istisna: EN «Realize» satırında TR fiil «gerçekleştir» — yalnız adıyla; düzelirse BAYAT 🔴.
REALIZE_ISTISNA = {
}
HUKUKI = ("Localizable.strings", "accept_terms_and_privacy",
          # Blok 391: yalnız kesme işareti düz ' (KARAR 91; Reader 10-22 15:2x hukuki metni orkestraya verdi). Söz aynı.
          # Blok 448: hitap «sen» + gereksiz «;» kalktı (DENETIM-SOR-S-2026-10-15 S07; orkestra «ilerle»). Söz aynı.
          # Blok 485: belge adı tek «Kullanım Şartları» (onay 125 Y-4; Server /terms başlığı, 482).
          "Başla tuşuna basarak CryptoHighway'in **Kullanım Şartları** ve **Gizlilik Sözleşmesi**'ni kabul etmiş sayılırsın.")

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
SINIR = r"(?<![\wçğıöşü])"
BUTON = re.compile(SINIR + "buton")
TIK = re.compile(SINIR + "tık")
TUS = re.compile(SINIR + "tuş")
BUTTON_EN = re.compile(r"\bbuttons?\b", re.I)
REALIZE_EN = re.compile(r"\brealiz", re.I)
REALIZE_TR = re.compile(r"(?<![\wçğıöşü])realiz")


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    if not yol.exists():
        return d
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def sd_other(yol) -> dict[str, str]:
    """`.stringsdict`in tek değişkenli girişlerinin `other` biçimi (E8 triyajı 2026-11-01: çoğula taşınan anahtar
    `.strings`ten çıkar — en_cogul E3; metni `other`dır, nöbet onu okur)."""
    import plistlib
    out: dict[str, str] = {}
    if not yol.exists():
        return out
    for k, g in plistlib.loads(yol.read_bytes()).items():
        dg = [v for a, v in g.items() if a != "NSStringLocalizedFormatKey" and isinstance(v, dict)] if isinstance(g, dict) else []
        if len(dg) == 1 and "other" in dg[0]:
            out[k] = dg[0]["other"]
    return out


def main() -> int:
    bulgu: list[str] = []
    tr_dir = LOC / "tr.lproj"
    tablolar = {p: tablo(p) for p in sorted(tr_dir.glob("*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8")) for p in sorted(tr_dir.glob("*.stringsdict"))}
    tr_loc = {**sd_other(tr_dir / "Localizable.stringsdict"), **tablolar.get(tr_dir / "Localizable.strings", {})}
    en_loc = {**sd_other(LOC / "en.lproj" / "Localizable.stringsdict"), **tablo(LOC / "en.lproj" / "Localizable.strings")}

    # R1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"R1 TR {a[:50]} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"R1 EN {a[:50]} tabloda yok (anahtar silinmez — eksiltme yasak)")

    # R2 · R3
    taranan = 0
    istisna_goruldu: set[tuple[str, str]] = set()
    degerler = [(p.name, a, v) for p, t in tablolar.items() for a, v in t.items()]
    degerler += [(p.name, "<stringsdict>", v) for p, l in sozluk.items() for v in l]
    for ad, a, v in degerler:
        taranan += 1
        k = tr_kucuk(v)
        if BUTON.search(k):
            bulgu.append(f"R2 {ad} {a[:50]} «{v[:70]}» «buton» (KARAR 99: button = düğme)")
        for soz in ("yerleşmedi", "tamamlanamadı"):
            if soz in k:
                bulgu.append(f"R2 {ad} {a[:50]} «{v[:70]}» «{soz}» (KARAR 101: didn't settle = tamamlanmadı)")
        if "..." in v:
            bulgu.append(f"R7 {ad} {a[:50]} «{v[:70]}» «...» (kanon «…», Onay 15 §L)")
        if "teklif/sor" in k:
            bulgu.append(f"R7 {ad} {a[:50]} «{v[:70]}» «TEKLİF/SOR» (BID/ASK = ALIŞ/SATIŞ)")
        if TIK.search(k):
            if (ad, a) in ISTISNA:
                istisna_goruldu.add((ad, a))
            else:
                bulgu.append(f"R3 {ad} {a[:50]} «{v[:70]}» «tık» (KARAR 98: tap = dokun, birim = vuruş)")
    for (ad, a), neden in ISTISNA.items():
        if (ad, a) not in istisna_goruldu:
            bulgu.append(f"R3 İSTİSNA BAYAT: {ad} {a[:50]} artık «tık» taşımıyor — sil ({neden[:40]}…)")

    # R4
    button_sayi = 0
    for p in sorted((LOC / "en.lproj").glob("*.strings")):
        en = tablo(p)
        tr = tablolar.get(tr_dir / p.name, {})
        for a, v in en.items():
            if BUTTON_EN.search(v) and a in tr:
                button_sayi += 1
                if TUS.search(tr_kucuk(tr[a])):
                    bulgu.append(f"R4 {p.name} {a[:50]} EN button → TR «{tr[a][:60]}» «tuş» (KARAR 99: düğme)")

    # R8 — realize = «kapat» (KARAR 104 c): TR'de «realize» 0; EN «Realize» satırının TR'sinde fiil «gerçekleştir» 0.
    realize_sayi = 0
    realize_goruldu: set[tuple[str, str]] = set()
    for ad, a, v in degerler:
        if REALIZE_TR.search(tr_kucuk(v)):
            bulgu.append(f"R8 {ad} {a[:50]} «{v[:70]}» İngilizce «Realize» (KARAR 104 c: kapat)")
    for p in sorted((LOC / "en.lproj").glob("*.strings")):
        en = tablo(p)
        tr = tablolar.get(tr_dir / p.name, {})
        for a, v in en.items():
            if REALIZE_EN.search(v) and a in tr:
                realize_sayi += 1
                if "gerçekleştir" in tr_kucuk(tr[a]):
                    if (p.name, a) in REALIZE_ISTISNA:
                        realize_goruldu.add((p.name, a))
                    else:
                        bulgu.append(f"R8 {p.name} {a[:50]} EN Realize → TR «{tr[a][:60]}» «gerçekleştir» (KARAR 104 c: kapat)")
    for (ad, a), neden in REALIZE_ISTISNA.items():
        if (ad, a) not in realize_goruldu:
            bulgu.append(f"R8 İSTİSNA BAYAT: {ad} {a[:50]} artık «gerçekleştir» taşımıyor — sil ({neden[:40]}…)")

    # R5
    if tr_loc.get(HUKUKI[1]) != HUKUKI[2]:
        bulgu.append(f"R5 {HUKUKI[1]} değişmiş — Reader hukuki metni dokunulmaz")

    # R6
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.startswith("#"):
                continue
            s = s.strip()
            if s:
                defter.add(s)
    for a in sorted(ONAY_BEKLEYEN - defter):
        bulgu.append(f"R6 {a[:50]} {DEFTER.name}'de yok (yazan çıkaramaz — KARAR 81 c)")
    for a in sorted(defter & ONAYLI):
        bulgu.append(f"R6 onaylı satır deftere döndü {a[:50]} (Onay 17 ONAY — ters kural)")
    for a in sorted(defter - set(BEKLENEN)):
        bulgu.append(f"R6 defterde beklenmeyen satır {a[:50]}")

    # V1
    for ad, sayi, alt in (("TR değer", taranan, 5000), ("TR tablo", len(tablolar), 20),
                          ("EN button", button_sayi, 10), ("EN realize", realize_sayi, 10), ("BEKLENEN", len(BEKLENEN), 30)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = f"değer {taranan} · tablo {len(tablolar)} · EN button {button_sayi} · EN realize {realize_sayi} · BEKLENEN {len(BEKLENEN)} · defter {len(defter)}"
    if bulgu:
        print(f"🔴 rol_sozu_266_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ rol_sozu_266_guard: buton 0 · yerleşmedi 0 · tamamlanamadı 0 · tık yalnız adıyla · EN button = TR düğme · realize = kapat · "
          f"hukuki metin sabit · {len(ONAYLI)} onaylı sabit · {len(ONAY_BEKLEYEN)} satır onay bekliyor [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
