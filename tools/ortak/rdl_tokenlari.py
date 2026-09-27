#!/usr/bin/env python3
"""
RDL TOKEN ÇÖZÜCÜSÜ — "bu ad kanonda var mı, bugünkü değeri ne" (M1-B1, 2026-09-21)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Token katmanı tema-indeksli olunca (`SKTema` + `TemaYonetici`) kanon
token'larının ŞEKLİ değişti:

    önce:  static let brandCyan = Color(hex: "2DD4A8")
    sonra: static var brandCyanHex: String { TemaYonetici.palet.vurgu }
           static var brandCyan: Color { Color(hex: brandCyanHex) }

Değer aynı kaldı (Pro teması bugünkü görünümdür) ama ALTI AYRI NÖBET aynı anda
kırmızıya döndü — hepsi `static let <ad> = Color(hex: "…")` desenini ARIYORDU
ve her biri o deseni KENDİ İÇİNDE taşıyordu:

    gun_defteri_icerik · kazanim_dolabi_icerik · sefer_icerik ·
    kayit_salonu_icerik · cizim_adi · kare_uyumu

⚠ NÖBETLER YANILMADI: "bu token tanımlı değil" dediler ve KENDİ ölçülerine
  göre haklıydılar — araç körleşmişti. Kusur kuralda değil, kuralın altı kez
  KOPYALANMIŞ olmasındaydı. Tek bir şekil değişikliği altı aracı birden
  kör etti; bu, kopyanın faturasıdır.

⇒ Şekil bilgisi artık TEK yerde. Bir gün token'lar yine değişirse düzeltilecek
  dosya sayısı altı değil bir olur.

═══ NE VERİR ═════════════════════════════════════════════════════════════════
  · `token_tablosu()` → {token adı: PRO hex}  (Pro = bugünkü görünüm)
  · `tanimli_mi(ad)`  → kanonda tanımlı mı (değeri okunamasa bile)
  · `pro_hex(ad)`     → bugünkü hex ya da None

⚠ "BUGÜNKÜ DEĞER" NEDEN PRO: tema-indeksli bir token'ın TEK bir değeri yoktur.
  Nöbetlerin sorduğu soru ("bu hex kanonda mı", "bu token çözülüyor mu") 1.3'ün
  ve bugünkü 2.0 derlemesinin görünümü hakkındadır; o görünüm Pro temasıdır
  (`TemaYonetici.varsayilanTema`). Başka bir tema varsayılan olursa bu dosyanın
  `VARSAYILAN_TEMA` sabiti onunla birlikte güncellenir — ve o gün bu satır
  nöbetlerin neden o temayı ölçtüğünü açıklar.
"""

from __future__ import annotations

import os
import re

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(KOK, "CryptoHighway")
COLOR = os.path.join(KAYNAK, "Extensions&Enums", "Color.swift")
TEMA = os.path.join(KAYNAK, "Extensions&Enums", "SKTema.swift")

YONETICI = os.path.join(KAYNAK, "Extensions&Enums", "TemaYonetici.swift")


def _koddaki_varsayilan() -> str:
    """`TemaYonetici.swift` › `static let varsayilanTema: SKTema = .X` → "X".

    DENETIM-M1B #40 (M1-E · E-0): değer eskiden burada elle "pro" diye
    çiviliydi ve kodla eşliğini hiçbir şey ölçmüyordu — varsayılan Default'a
    döndüğü gün bütün renk nöbetleri sessizce eski temayı ölçerdi. Artık tek
    kaynak kod. Satır bulunamazsa "" döner: `tema_paleti("")` boş sözlük
    verir ve çağıran nöbet onu VAKUM sayar (bulunamadı ≠ temiz).
    """
    if not os.path.isfile(YONETICI):
        return ""
    m = re.search(r"static\s+let\s+varsayilanTema\s*:\s*SKTema\s*=\s*\.(\w+)",
                  _yorumsuz(open(YONETICI, encoding="utf-8").read()))
    return m.group(1) if m else ""


#: Nöbetlerin ölçtüğü tema = `TemaYonetici.varsayilanTema` (koddan okunur, #40).
VARSAYILAN_TEMA = ""


def _yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


VARSAYILAN_TEMA = _koddaki_varsayilan()


def tema_paleti(tema: str = VARSAYILAN_TEMA) -> dict[str, str]:
    """`SKTema.swift`ten bir temanın rol → hex tablosu.

    Boş sözlük dönerse ÇAĞIRAN VAKUM SAYMALIDIR: "rol bulunamadı" ile
    "rol yok" aynı şey değildir.
    """
    if not os.path.isfile(TEMA):
        return {}
    kod = _yorumsuz(open(TEMA, encoding="utf-8").read())
    # ⚠ `case .pro:` dosyada ÜÇ KEZ geçer (ad · palet · ölçü switch'leri).
    #   İlk isabeti almak `var ad`ın gövdesini okumak olurdu ve tablo BOŞ
    #   dönerdi — ilk yazımda tam bu oldu, `__main__` çıktısı 0 rol gösterdi.
    #   Doğru blok SKPalet(...) İÇERENDİR; hepsine bakılır.
    blok = ""
    for m in re.finditer(r"case \.%s:(.*?)(?=\n        case |\n        \}\n)" % re.escape(tema),
                         kod, flags=re.S):
        if "SKPalet(" in m.group(1):
            blok = m.group(1)
            break
    if not blok:
        return {}
    return {ad: hx.upper()
            for ad, hx in re.findall(r'(\w+):\s*"([0-9A-Fa-f]{6})"', blok)}


def token_tablosu() -> dict[str, str]:
    """Kanon token adı → PRO hex.

    Üç şekli de okur:
      1. `static let X = Color(hex: "AABBCC")`        — temasız sabit
      2. `static let XHex = "AABBCC"`                 — temasız dize
      3. `static var X…{ … TemaYonetici.palet.<rol> }` — TEMAYA BAĞLI
         (`static var X: Color { Color(hex: XHex) }` zinciri de izlenir)
    """
    if not os.path.isfile(COLOR):
        return {}
    kod = _yorumsuz(open(COLOR, encoding="utf-8").read())
    palet = tema_paleti()
    tablo: dict[str, str] = {}

    # 1 + 2 — temasız sabitler (eski şekil, hâlâ çoğunluk)
    for ad, hx in re.findall(r'static let (\w+)\s*=\s*Color\(hex:\s*"([0-9A-Fa-f]{6})"\)', kod):
        tablo[ad] = hx.upper()
    for ad, hx in re.findall(r'static let (\w+Hex)\s*=\s*"([0-9A-Fa-f]{6})"', kod):
        tablo[ad] = hx.upper()

    # 3a — doğrudan role bağlı: `static var X…{ … TemaYonetici.palet.<rol> … }`
    for ad, rol in re.findall(
            r"static var (\w+)\s*:\s*\w+\s*\{[^{}]*?TemaYonetici\.palet\.(\w+)", kod):
        if rol in palet:
            tablo[ad] = palet[rol]

    # 3b — takma ad zinciri: `static var X: Color { Color(hex: YHex) }`
    #      (iki tur yeter: zincir bu depoda en fazla iki halka — ölçüldü)
    for _ in range(2):
        for ad, hedef in re.findall(
                r"static var (\w+)\s*:\s*Color\s*\{\s*Color\(hex:\s*(\w+)\s*\)", kod):
            if hedef in tablo and ad not in tablo:
                tablo[ad] = tablo[hedef]
        # `static var X: Color { <başka token> }` (rol kestirmeleri) ve
        # `static var XHex: String { YHex }` (dize takma adı — `tierBasicHex`)
        for ad, hedef in re.findall(
                r"static var (\w+)\s*:\s*(?:Color|String)\s*\{\s*(\w+)\s*\}", kod):
            if hedef in tablo and ad not in tablo:
                tablo[ad] = tablo[hedef]
    return tablo


def tanimli_mi(ad: str, kod: str | None = None) -> bool:
    """Ad kanonda TANIMLI mı — değeri çözülemese bile.

    `kod` verilirse (nöbet Color.swift'i zaten okumuşsa) yeniden okunmaz.
    """
    if ad in token_tablosu():
        return True
    kod = kod if kod is not None else (
        open(COLOR, encoding="utf-8").read() if os.path.isfile(COLOR) else "")
    return bool(re.search(r"static (?:let|var) %s\b" % re.escape(ad), kod))


def pro_hex(ad: str) -> str | None:
    """Token'ın bugünkü (Pro) hex'i; bilinmiyorsa None."""
    return token_tablosu().get(ad)


if __name__ == "__main__":  # elle bakmak için: python3 tools/ortak/rdl_tokenlari.py
    t = token_tablosu()
    print("palet rolleri (%s):" % VARSAYILAN_TEMA, len(tema_paleti()))
    print("token:", len(t))
    for ad in ("brandCyan", "brandCyanHex", "brandRed", "brandMuted",
               "brandAmber", "brandGreen", "tierBasicHex", "coinBTC"):
        print("   %-14s %s" % (ad, t.get(ad, "—")))
