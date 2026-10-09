#!/usr/bin/env python3
"""
SK ÖRS DENEME ⓘ NÖBETİ — Forge seçicisinin KEYBOARDS başlığında `forge.trial` ⓘ
(iOS Blok 175 `sk-ios-trial-175`; web Blok 173 aynası; DERSLER KARAR 75 a · 88)

═══ NEDEN ═════════════════════════════════════════════════════════════════
`forge.trial` ⓘ sayfası (Reforge trial ↔ trial keyboard farkı) iOS aynasında
EN+TR vardı ama hiçbir düğme onu açmıyordu: seçicide deneme klavyesi
"Trial · can't be reforged" diye listelenir, oyuncu nedenini okuyamazdı.
Web 173 aynı yetimi kapattı: klavye listesi başlığının sağında, yalnız liste
deneme klavyesi tutarken "TRIAL ⓘ" / "DENEME ⓘ". iOS aynı rolü aynı yerde
taşır (KEYBOARDS bölüm başlığı); söz satır rozetinin sözüdür
(`sk.ors.rozet.trial`, Server `ors` aynası) — aynı rol tek söz (KARAR 88).
`forge.nft` BAĞLANMAZ: canlı satırları yerel NFT fiyatı/bakiye okur
(KARAR 75 a); `kaynak-izi/ulasilmaz.tsv` satırı durur.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  T1 ⓘ VAR      — seçicide yorum dışı `SKBilgiDugmesi(kimlik: "forge.trial")`
                  tam bir kez.
  T2 KOŞUL      — ⓘ yalnız liste deneme klavyesi tutarken çizilir:
                  `keyboards.contains(where: \\.trial)` koşulu KEYBOARDS
                  bölüm çağrısına bağlı; MASTER bölümü bu bayrağı taşımaz.
  T3 TEK SÖZ    — ⓘ'nin etiketi `AppLocale.t("sk.ors.rozet.trial"` (satır
                  rozetiyle aynı anahtar); seçicide çıplak "TRIAL"/"DENEME"
                  `Text` sabiti yok; EN TRIAL · TR DENEME.
  T4 SAYFA      — `forge.trial` EN ve TR katalogda (`icerik/forge.icerik.json`
                  · `icerik-tr/forge.icerik.tr.json`), baslik + nedir dolu.
  T5 FORGE.NFT  — Swift'te yorum dışı forge.nft ⓘ ÇAĞRISI 0 (kapsam
                  nöbetinin üç deseni + `SKBilgiIstegi(kimlik:`; üretilmiş
                  kaynak izi tablosu çağrı değildir) ve `ulasilmaz.tsv`
                  satırı duruyor (KARAR 75 a).
  V1 VAKUM      — seçici dosyası okunur, KEYBOARDS + MASTER bölüm çağrısı 2.
"""
from __future__ import annotations

import json
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SECICI = UYG / "SK" / "Ors" / "SKOrsKlavyeSecici.swift"
EN_STR = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR_STR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
EN_SAYFA = UYG / "SK" / "Bilgi" / "icerik" / "forge.icerik.json"
TR_SAYFA = UYG / "SK" / "Bilgi" / "icerik-tr" / "forge.icerik.tr.json"
NFT_CAGRI = re.compile(r'(?:bilgiKimligi:|SKBilgiDugmesi\(\s*kimlik:|\bbilgi:|SKBilgiIstegi\(\s*kimlik:)\s*"forge\.nft"')
ULASILMAZ = KOK / "tools" / "kaynak-izi" / "ulasilmaz.tsv"

sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # type: ignore  # noqa: E402


def strings(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', yol.read_text(encoding="utf-8"), re.M):
        d[m.group(1)] = m.group(2)
    return d


def sayfa(yol: pathlib.Path, kimlik: str) -> dict | None:
    try:
        veri = json.loads(yol.read_text(encoding="utf-8"))
    except Exception:
        return None
    if isinstance(veri, dict) and kimlik in veri:
        return veri[kimlik]
    if isinstance(veri, dict):
        for v in veri.values():
            if isinstance(v, dict) and kimlik in v and isinstance(v[kimlik], dict):
                return v[kimlik]
    return None


def main() -> int:
    bulgu: list[str] = []
    if not SECICI.exists():
        print(f"🔴 sk_ors_trial_bilgi_guard: seçici yok\n   V1 {SECICI.relative_to(KOK)}")
        return 1
    kod = yorumsuz(SECICI.read_text(encoding="utf-8"))

    # V1 — iki bölüm çağrısı
    bolumler = re.findall(r'\bbolum\(\s*AppLocale\.t\("(sk\.ors\.secici\.(?:master|klavyeler))"', kod)
    if sorted(bolumler) != ["sk.ors.secici.klavyeler", "sk.ors.secici.master"]:
        bulgu.append(f"V1 bölüm çağrıları beklenen 2 değil: {bolumler}")

    # T1 — ⓘ tam bir kez
    n = len(re.findall(r'SKBilgiDugmesi\(\s*kimlik:\s*"forge\.trial"', kod))
    if n != 1:
        bulgu.append(f"T1 SKBilgiDugmesi(kimlik: \"forge.trial\") {n} kez (beklenen 1)")

    # T2 — koşul KEYBOARDS çağrısında, MASTER'da değil
    klavye = re.search(r'bolum\(\s*AppLocale\.t\("sk\.ors\.secici\.klavyeler".*?\)\s*\n', kod, re.S)
    master = re.search(r'bolum\(\s*AppLocale\.t\("sk\.ors\.secici\.master".*?\)\s*\n', kod, re.S)
    kosul = re.compile(r'denemeBilgisi:\s*e\.keyboards\.contains\(where:\s*\\\.trial\)')
    if not klavye or not kosul.search(klavye.group(0)):
        bulgu.append("T2 KEYBOARDS bölümü `denemeBilgisi: e.keyboards.contains(where: \\.trial)` taşımıyor")
    if master and "denemeBilgisi" in master.group(0):
        bulgu.append("T2 MASTER bölümü deneme ⓘ bayrağı taşıyor")
    if not re.search(r'if\s+denemeBilgisi\s*\{[^}]*SKBilgiDugmesi\(\s*kimlik:\s*"forge\.trial"', kod, re.S):
        bulgu.append("T2 forge.trial ⓘ `if denemeBilgisi { … }` içinde değil (koşulsuz çizilir)")

    # T3 — tek söz
    if not re.search(r'if\s+denemeBilgisi\s*\{[^}]*AppLocale\.t\("sk\.ors\.rozet\.trial"', kod, re.S):
        bulgu.append("T3 ⓘ etiketi `sk.ors.rozet.trial` okumuyor (rozetle tek söz)")
    for sabit in re.findall(r'Text\(\s*(?:verbatim:\s*)?"(TRIAL|DENEME|Trial|Deneme)"', kod):
        bulgu.append(f"T3 seçicide çıplak \"{sabit}\" sabiti")
    en, tr = strings(EN_STR), strings(TR_STR)
    if en.get("sk.ors.rozet.trial") != "TRIAL":
        bulgu.append(f"T3 EN sk.ors.rozet.trial = {en.get('sk.ors.rozet.trial')!r} (beklenen TRIAL)")
    if tr.get("sk.ors.rozet.trial") != "DENEME":
        bulgu.append(f"T3 TR sk.ors.rozet.trial = {tr.get('sk.ors.rozet.trial')!r} (beklenen DENEME)")

    # T4 — sayfa EN + TR
    for ad, yol in (("EN", EN_SAYFA), ("TR", TR_SAYFA)):
        s = sayfa(yol, "forge.trial")
        if not s or not str(s.get("baslik", "")).strip() or not str(s.get("nedir", "")).strip():
            bulgu.append(f"T4 {ad} forge.trial sayfası yok ya da baslik/nedir boş ({yol.relative_to(KOK)})")

    # T5 — forge.nft kapalı
    taranan = 0
    for swift in sorted(UYG.rglob("*.swift")):
        taranan += 1
        if NFT_CAGRI.search(yorumsuz(swift.read_text(encoding="utf-8", errors="ignore"))):
            bulgu.append(f"T5 forge.nft Swift'te çağrılıyor: {swift.relative_to(KOK)} (KARAR 75 a)")
    if not re.search(r'^forge\.nft\t\S', ULASILMAZ.read_text(encoding="utf-8"), re.M):
        bulgu.append("T5 ulasilmaz.tsv forge.nft satırı düştü")

    if bulgu:
        ozet = " · ".join(sorted({b.split()[0] for b in bulgu}))
        print(f"🔴 sk_ors_trial_bilgi_guard: {len(bulgu)} yer (Forge seçicisi forge.trial ⓘ) [{ozet}]")
        for b in bulgu:
            print("   " + b)
        return 1
    print(f"✅ sk_ors_trial_bilgi_guard: KEYBOARDS başlığında TRIAL/DENEME ⓘ forge.trial 1 kez, yalnız deneme klavyesi "
          f"listelenirken · {len(bolumler)} bölüm · söz rozetle tek · sayfa EN+TR 2 · forge.nft çağrısı 0/{taranan} Swift")
    return 0


if __name__ == "__main__":
    sys.exit(main())
