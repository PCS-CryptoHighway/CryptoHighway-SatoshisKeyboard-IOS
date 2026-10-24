"""
KÖK ⓘ BAĞI — törenler katmanındaki her host ⓘ'yi GERÇEK açıcıdan okur ve
sayfa törenin ÜSTÜNDE çizilir (iOS Blok 463 · IOS-OVERLAY-TI3D-PLAN Dilim 0).

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════
`SKKokKabuk` ⓘ açıcısını (`.environment(\\.skBilgiAc, { bilgiIstegi = $0 })`)
yalnız TabView'a, `SKBilgiSayfasi`ni iç `ZStack`e koyuyordu; bütün törenleri
takan `.skKokKatmani(...)` o `ZStack`in DIŞINDAYDI. Sonuç: bir törenin
içindeki `SKBilgiDugmesi` varsayılan açıcıyı (no-op) okurdu; açsa bile sayfa
törenin ALTINDA kalırdı. Plan §1'in 14 overlay-üstü ⓘ'si bu bağı bekliyor.

═══ YASALAR (yorumlar sökülmüş kaynakta) ══════════════════════════════════
  Y1 AÇICI KATMANIN DIŞINDA  `SKKokKabuk`ta gerçek açıcı, `.skKokKatmani(`
                             ile AYNI zincirde ve ONDAN SONRA takılı; ondan
                             önce aynı zincirde açıcı yok (yalnız TabView'a
                             bağlanmış hâl = kusur).
  Y2 SAYFA KATMANIN ÜSTÜNDE  `SKBilgiSayfasi(istek: $bilgiIstegi)` kaynakta
                             `.skKokKatmani(`den SONRA (iç ZStack'te değil);
                             dosyada tek sayfa.
  Y3 İZ BALONU SAYFANIN ÜSTÜNDE  `SKIzBalonKatmani(` sayfadan sonra (KAYNAK
                             İZİ balonu ⓘ sayfasının önünde açılır, :122-128).
  Y4 HOST GÖLGESİ YOK        `SKKokKatmani.swift` ve onun taktığı her host
                             dosyası `skBilgiAc` yazıyorsa aynı dosyada kendi
                             `SKBilgiSayfasi`ni da kurar (emsal `SKDenemeToreni`);
                             sayfasız yazım kök açıcıyı no-op'la gölgeler.
  Vakum: katmandan ≥ 20 host okunur ve ≥ 1 kendi-sayfalı host tanınır.

Classic (`MainTabView`) `skBilgiAc` yazmıyor; bu nöbet onu ölçmez, yalnız
sayıyı basar (Dilim 0 kapsamı SK kökü).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IOS = KOK / "CryptoHighway"
KOK_KABUK = IOS / "SK" / "Kabuk" / "SKKokKabuk.swift"
KATMAN = IOS / "SK" / "Kabuk" / "SKKokKatmani.swift"
CLASSIC = IOS / "View" / "MainTabView.swift"

ACICI = re.compile(r"\.environment\(\s*\\\.skBilgiAc\s*,\s*\{\s*bilgiIstegi\s*=\s*\$0\s*\}\s*\)")
HER_YAZIM = re.compile(r"\.environment\(\s*\\\.skBilgiAc\b")
SAYFA = re.compile(r"SKBilgiSayfasi\(\s*istek:\s*\$bilgiIstegi\s*\)")
KATMAN_CAGRI = ".skKokKatmani("
HOST = re.compile(r"\b([A-Z][A-Za-z0-9]*(?:Host|View|Toreni|Yuvasi|Watcher))\(\s*\)")


def kodu_ayikla(metin: str) -> str:
    """Yorumları söker; dize içindeki `//`yi yorum saymaz."""
    out, i, n, dizede, blok = [], 0, len(metin), False, 0
    while i < n:
        c = metin[i]
        if dizede:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(metin[i + 1]); i += 2; continue
            if c == '"':
                dizede = False
            i += 1; continue
        if blok:
            if metin.startswith("/*", i):
                blok += 1; i += 2; continue
            if metin.startswith("*/", i):
                blok -= 1; i += 2; continue
            if c == "\n":
                out.append(c)
            i += 1; continue
        if metin.startswith("//", i):
            while i < n and metin[i] != "\n":
                i += 1
            continue
        if metin.startswith("/*", i):
            blok = 1; i += 2; continue
        if c == '"':
            dizede = True
        out.append(c); i += 1
    return "".join(out)


def derinlikler(s: str) -> list[int]:
    d, out = 0, []
    for c in s:
        if c in "{(":
            d += 1
        out.append(d)
        if c in "})":
            d -= 1
    return out


def ayni_zincirde_sonra(s: str, der: list[int], bas: int, adaylar: list[int]) -> list[int]:
    """`bas` ile aynı derinlikte, araya daha sığ bir kapanış girmeden gelen adaylar."""
    d0, out = der[bas], []
    for a in adaylar:
        if a <= bas or der[a] != d0:
            continue
        if min(der[bas:a + 1]) < d0:
            continue
        out.append(a)
    return out


def ayni_zincirde_once(s: str, der: list[int], bas: int, adaylar: list[int]) -> list[int]:
    d0, out = der[bas], []
    for a in adaylar:
        if a >= bas or der[a] != d0:
            continue
        if min(der[a:bas + 1]) < d0:
            continue
        out.append(a)
    return out


def sokucu_sinavi() -> str | None:
    o = kodu_ayikla('let a = "x//y"\n// SKBilgiSayfasi(istek: $bilgiIstegi)\n/* .skKokKatmani( */ let b = 1\n')
    if "SKBilgiSayfasi" in o or "skKokKatmani" in o:
        return "sökücü yorumu kod sayıyor"
    if '"x//y"' not in o or "let b = 1" not in o:
        return "sökücü kodu yutuyor"
    return None


def main() -> int:
    if (h := sokucu_sinavi()):
        print(f"🔴 KÖK ⓘ BAĞI — sökücü sınavı: {h}"); return 1
    for p in (KOK_KABUK, KATMAN):
        if not p.exists():
            print(f"🔴 KÖK ⓘ BAĞI — kaynak yok: {p.relative_to(KOK)}"); return 1
    kk = kodu_ayikla(KOK_KABUK.read_text(encoding="utf-8"))
    der = derinlikler(kk)
    hata: list[str] = []

    k = kk.find(KATMAN_CAGRI)
    if k < 0:
        print("🔴 KÖK ⓘ BAĞI — `SKKokKabuk` `.skKokKatmani(` takmıyor (vakum)"); return 1
    acicilar = [m.start() for m in ACICI.finditer(kk)]
    sonra = ayni_zincirde_sonra(kk, der, k, acicilar)
    once = ayni_zincirde_once(kk, der, k, acicilar)
    if not sonra:
        hata.append("Y1 gerçek ⓘ açıcı `.skKokKatmani(` ile aynı zincirde ondan SONRA takılı değil "
                    "— törenlerdeki ⓘ varsayılan no-op'u okur")
    if once:
        hata.append(f"Y1 aynı zincirde `.skKokKatmani(`den ÖNCE {len(once)} açıcı var — "
                    "bağ yalnız iç ağaca gidiyor")

    sayfalar = [m.start() for m in SAYFA.finditer(kk)]
    if len(sayfalar) != 1 or kk.count("SKBilgiSayfasi(") != 1:
        hata.append(f"Y2 `SKKokKabuk`ta tek ⓘ sayfası beklenir, {kk.count('SKBilgiSayfasi(')} var")
    elif sayfalar[0] < k:
        hata.append("Y2 `SKBilgiSayfasi` `.skKokKatmani(`den ÖNCE — sayfa törenin ALTINDA çizilir")

    iz = kk.find("SKIzBalonKatmani(")
    if iz < 0:
        hata.append("Y3 `SKIzBalonKatmani` yok")
    elif sayfalar and iz < sayfalar[-1]:
        hata.append("Y3 KAYNAK İZİ balonu ⓘ sayfasının ALTINDA — sayfadaki kodun balonu arkada açılır")

    km = kodu_ayikla(KATMAN.read_text(encoding="utf-8"))
    if HER_YAZIM.search(km):
        hata.append("Y4 `SKKokKatmani.swift` `skBilgiAc` yazıyor — katman kök açıcıyı gölgeler")
    hostlar = sorted({m.group(1) for m in HOST.finditer(km)})
    tanimlar: dict[str, Path] = {}
    for p in IOS.rglob("*.swift"):
        try:
            t = p.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        for h in hostlar:
            if h not in tanimlar and re.search(rf"\bstruct\s+{h}\b", t):
                tanimlar[h] = p
    kendi_sayfali = 0
    for h, p in sorted(tanimlar.items()):
        t = kodu_ayikla(p.read_text(encoding="utf-8"))
        if HER_YAZIM.search(t):
            if "SKBilgiSayfasi(" in t:
                kendi_sayfali += 1
            else:
                hata.append(f"Y4 `{h}` ({p.relative_to(KOK)}) `skBilgiAc` yazıyor ama kendi sayfasını "
                            "kurmuyor — kök açıcıyı gölgeler")
    if len(tanimlar) < 20 or kendi_sayfali < 1:
        print(f"🔴 VAKUM — katmandan {len(tanimlar)} host tanımı · {kendi_sayfali} kendi-sayfalı host "
              "okundu; beklenen ≥20 / ≥1. Desen ya da kaynak kaydı.")
        return 1

    if hata:
        print("🔴 KÖK ⓘ BAĞI — törenlerdeki ⓘ açılmaz ya da sayfa törenin altında kalır:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    classic = kodu_ayikla(CLASSIC.read_text(encoding="utf-8")) if CLASSIC.exists() else ""
    print(f"✅ KÖK ⓘ BAĞI: açıcı `.skKokKatmani` zincirinde ondan sonra · sayfa katmanın üstünde · "
          f"iz balonu sayfanın üstünde · {len(tanimlar)} host gölgesiz ({kendi_sayfali} kendi-sayfalı) · "
          f"Classic skBilgiAc {len(HER_YAZIM.findall(classic))}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
