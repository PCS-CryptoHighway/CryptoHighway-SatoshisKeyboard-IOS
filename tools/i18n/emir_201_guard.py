#!/usr/bin/env python3
"""
EMİR 201 NÖBETİ — emir panelinin "isteğe bağlı" cümlesi (iOS Blok 201
`sk-ios-emir-201`; eksiltme yasağı · KARAR 81)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Web (`CryptoHighwayApp` `src/screens/terminal/OrderPanel.tsx`, iki emir
 formu da) ve local SK (`SatoshisKeyboardApp` `OrderPanel.tsx`) TRAILING STOP
 alanının hemen altında, maliyet listesinden önce tek bir dipnot satırı basar:
 «Stop-loss, take-profit and trailing stop are optional» + ⓘ `terminal.orders`
 (web anahtarı `terminalScreen:order.optional`). iOS `SKEmirPaneli` bu satırı
 hiç basmıyordu ve tabloda karşılığı yoktu → eksiltme. ⓘ `terminal.orders`
 iOS'ta TRAILING STOP etiketine asılıydı; web'de etiket ⓘ'sizdir, ⓘ cümlenin
 yanındadır — aynı yer, aynı rol.
 Anahtar iOS-yerlidir (`terminal.order.optional`): `sk.*` Server kataloğunun
 aynasıdır (ayna.py), Server'da bu satır yok; `sk.terminal.*`e yazmak
 `sk_i18n_ayna`yı "fazla" kırmızısına düşürürdü.
 TR: web'in TR'si yok (`tr-pending.json` › terminalScreen `order.optional`,
 EN'e düşer). TR satırı etiketlerin kendi TR sözleriyle yazıldı
 (`sk.terminal.sl/tp/trail` ZARAR DURDUR · KÂR AL · İZLEYEN STOP; web SOZLUK
 satırı aynı) ve onaysız defterde durur (KARAR 81: yazan onaylamaz).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  E1 EN — `terminal.order.optional` web EN ile bayt bayt aynı.
  E2 TR — beklenen değerde; Blok 212'de ONAY (TR onay 4 §A) → `emir201_onaysiz_tr.txt`de kalmaz.
  E3 SÖZ — EN cümle üç etiketin adını taşır (Stop-loss · take-profit ·
     trailing stop); TR cümle üç etiketin TR sözünü küçük harfle taşır
     (`sk.terminal.sl/tp/trail` TR'den türetilir; etiket değişirse cümle de).
  Y1 YER — `SKEmirPaneli` çağrıyı `AppLocale.t("terminal.order.optional")`
     ile yapar, TRAILING STOP alanından (`equals: .trail`) SONRA, kotasyon
     listesinden (ilk `SKKotasyonSatiri`; gövdede `tetikler` →
     `SKKotasyonListesi` sırası) ÖNCE; çağrının
     satırında ya da sonraki 3 satırda `SKBilgiDugmesi(kimlik: "terminal.orders")`.
  Y2 TEK ⓘ — `SKEmirPaneli`de `terminal.orders` tam 1 kez (etiket + cümle
     ikilemesi yok; web etiketi ⓘ'siz).
  Y3 ROL — cümle `SKYuzeyDurumu` (satır metni · soluk) ile basılır, sabit
     dize değil.
  V1 VAKUM — EN/TR tablo satırı ≥ 4000 · panel satırı ≥ 200 · etiket TR 3.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN_TABLO = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR_TABLO = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
PANEL = UYG / "SK" / "Terminal" / "SKEmirPaneli.swift"
DEFTER = KOK / "tools" / "i18n" / "emir201_onaysiz_tr.txt"

ANAHTAR = "terminal.order.optional"
# Web `src/i18n/en/terminalScreen.json` › "order.optional" (bayt bayt).
EN_BEKLENEN = "Stop-loss, take-profit and trailing stop are optional"
TR_BEKLENEN = "Zarar durdur, kâr al ve izleyen stop isteğe bağlıdır"
ETIKETLER = ("sk.terminal.sl", "sk.terminal.tp", "sk.terminal.trail")
EN_SOZLER = ("Stop-loss", "take-profit", "trailing stop")
CAGRI = f'AppLocale.t("{ANAHTAR}")'
BILGI = 'SKBilgiDugmesi(kimlik: "terminal.orders")'

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    if not yol.exists():
        return d
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def kodsuz(metin: str) -> list[str]:
    """Satır yorumları atılmış satırlar (dize içi `//` korunur); satır numarası = indeks + 1."""
    cikti = []
    for s in metin.splitlines():
        if s.lstrip().startswith("//"):
            cikti.append("")
            continue
        parca, i, dizede = [], 0, False
        while i < len(s):
            c = s[i]
            if c == "\\" and dizede:
                parca.append(s[i:i + 2]); i += 2; continue
            if c == '"':
                dizede = not dizede
            if not dizede and s.startswith("//", i):
                break
            parca.append(c); i += 1
        cikti.append("".join(parca))
    return cikti


def main() -> int:
    bulgu: list[str] = []
    en, tr = tablo(EN_TABLO), tablo(TR_TABLO)

    # E1 EN
    if en.get(ANAHTAR) != EN_BEKLENEN:
        bulgu.append(f"E1 EN {ANAHTAR} «{en.get(ANAHTAR)}» ≠ web «{EN_BEKLENEN}» — iOS cümleyi basmıyor (eksiltme)")
    # E2 TR + defter
    if tr.get(ANAHTAR) != TR_BEKLENEN:
        bulgu.append(f"E2 TR {ANAHTAR} «{tr.get(ANAHTAR)}» ≠ «{TR_BEKLENEN}»")
    defter = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    # Blok 212: E1 ONAY (DENETIM-TR-ONAY-4 §A) → satır defterden çıktı; değer yukarıda sabit.
    if ANAHTAR in defter:
        bulgu.append(f"E2 {ANAHTAR} onaylı (TR onay 4 §A) ama {DEFTER.name}'de kalmış")
    for a in defter - {ANAHTAR}:
        bulgu.append(f"E2 defterde beklenmeyen satır {a}")

    # E3 söz
    en_c = en.get(ANAHTAR) or ""
    for s in EN_SOZLER:
        if s not in en_c:
            bulgu.append(f"E3 EN cümlede «{s}» yok")
    tr_c = tr_kucuk(tr.get(ANAHTAR) or "")
    etiket_tr = [tr.get(a) for a in ETIKETLER]
    for a, t in zip(ETIKETLER, etiket_tr):
        if not t:
            bulgu.append(f"E3 TR etiket {a} tabloda yok")
        elif tr_kucuk(t) not in tr_c:
            bulgu.append(f"E3 TR cümle etiket sözünü taşımıyor: {a} «{t}»")

    # Y1–Y3 yer, tek ⓘ, rol
    satirlar = kodsuz(PANEL.read_text(encoding="utf-8")) if PANEL.exists() else []
    cagri = [i for i, s in enumerate(satirlar) if CAGRI in s]
    trail = [i for i, s in enumerate(satirlar) if "equals: .trail" in s]
    kotasyon = [i for i, s in enumerate(satirlar) if "SKKotasyonSatiri(" in s]
    if len(cagri) != 1:
        bulgu.append(f"Y1 SKEmirPaneli «{CAGRI}» {len(cagri)} kez (beklenen 1)")
    else:
        c = cagri[0]
        if not trail or c < trail[0]:
            bulgu.append(f"Y1 cümle (satır {c + 1}) TRAILING STOP alanından önce — web'de alanın altında")
        if not kotasyon or c > kotasyon[0]:
            bulgu.append(f"Y1 cümle (satır {c + 1}) kotasyon listesinden sonra — web'de maliyetlerden önce")
        if not any(BILGI in s for s in satirlar[c:c + 4]):
            bulgu.append(f"Y1 cümlenin yanında «{BILGI}» yok (web: ⓘ terminal.orders cümlenin yanında)")
        if "SKYuzeyDurumu(" not in satirlar[c]:
            bulgu.append(f"Y3 cümle SKYuzeyDurumu ile basılmıyor (satır {c + 1}: {satirlar[c].strip()[:70]})")
    govde = next((i for i, s in enumerate(satirlar) if "var body: some View" in s), None)
    sira = [next((i for i in range(govde or 0, len(satirlar)) if a in satirlar[i]), None)
            for a in ("tetikler", "SKKotasyonListesi(")] if govde is not None else [None, None]
    if None in sira or sira[0] > sira[1]:
        bulgu.append("Y1 gövdede tetikler → SKKotasyonListesi sırası okunamadı ya da ters")
    ordersay = sum(s.count('"terminal.orders"') for s in satirlar)
    if ordersay != 1:
        bulgu.append(f"Y2 SKEmirPaneli ⓘ terminal.orders {ordersay} kez (beklenen 1; web TRAILING STOP etiketi ⓘ'siz)")

    vakum = [("EN satır", len(en), 4000), ("TR satır", len(tr), 4000),
             ("panel satırı", len(satirlar), 200), ("etiket TR", sum(1 for t in etiket_tr if t), 3)]
    for ad, sayi, alt in vakum:
        if sayi < alt:
            bulgu.append(f"V1 VAKUM: {ad} {sayi} < {alt}")
    ozet = " · ".join(f"{ad} {sayi}" for ad, sayi, _ in vakum)
    if bulgu:
        print(f"🔴 emir_201_guard: {len(bulgu)} yer (emir paneli 'isteğe bağlı' cümlesi) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ emir_201_guard: emir paneli cümlesi web yerinde (TRAILING STOP altı · ⓘ terminal.orders) · "
          f"EN web ile aynı · TR etiket sözleriyle, onaylı (TR onay 4 §A) [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
