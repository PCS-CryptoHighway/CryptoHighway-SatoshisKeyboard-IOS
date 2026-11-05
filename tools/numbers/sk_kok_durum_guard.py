#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
BOŞ KÖK DURUM NÖBETİ — sormayan kök "çevrimdışı" diyemez (TF 2009 K1, 2026-10-03)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
TF 2009 ön kontrolü: `SKM3KokIskeleti.durum` varsayılanı `.offline`tı ve dokuz
kökün (SK Envanteri · Legend · Konsey · Oylama · Şampiyonlar Salonu · Boards ·
Davet & Hediye · Şeffaflık · Uyarılar) hiçbiri durum vermiyordu. Sunucu açıkken
istek atılmadan "ÇEVRİMDIŞI · BAĞLI DEĞİL" yazıldı — "her şey gerçek" ihlali.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  D1 · VARSAYILAN — `SKM3KokIskeleti.durum` varsayılansız `let`.
  D2 · ÇAĞIRAN    — her `SKM3KokIskeleti(` çağrısı `durum:` verir; değer bir
                    yoklamanın `.durum`udur, sabit hâl (`.offline` vb.) DEĞİL.
  D3 · YOKLAMA    — çağıran dosya `SKM3KokYoklamasi(.<uç>)` kurar ve
                    `.task { await <ad>.yokla() }` ile sorar.
  D4 · SINIF      — yoklama `.soruluyor` doğar; 404 → `.kapali`; `.offline`
                    yalnız `SKM3Istemci.istenebilir` değilken ya da hata sınıfında.
                    (`yokla()` → `sorBirKez()` + 429'da tek yeniden sorma; yazım `sorBirKez`te, sk-m3-sinirli d1)
  D5 · UÇ         — her `SKM3KokUcu` yolu Server'da gerçek bir GET'tir
                    (bağlama + route dosyası, aşağıdaki tablo).
VAKUM: 9'dan az çağıran ya da Server kökü yoksa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_kok_durum_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

UYG = KOK / "CryptoHighway"
ISKELET = UYG / "SK/Ekranlar/SKM3KokIskeleti.swift"
YOKLAMA = UYG / "SK/Ekranlar/SKM3KokYoklamasi.swift"
ASGARI_CAGIRAN = 9

# iOS yolu → (Server bağlama satırı `sk.kimlikli.route.ts`te ya da None, route dosyası, GET yolu)
SUNUCU_UCLARI = {
    "/sk/keyboard/equipped": ("router.use('/keyboard'", "src/features/sk-klavye/kusanma.route.ts", "'/equipped'"),
    "/sk/legend": ("router.use(efsaneRouter)", "src/features/sk-efsane/efsane.route.ts", "'/legend'"),
    "/sk/council": ("router.use(efsaneRouter)", "src/features/sk-efsane/efsane.route.ts", "'/council'"),
    "/sk/vote": ("router.use(efsaneRouter)", "src/features/sk-efsane/efsane.route.ts", "'/vote'"),
    "/sk/hall": ("router.use(efsaneRouter)", "src/features/sk-efsane/efsane.route.ts", "'/hall'"),
    "/sk/boards/me": ("router.use('/', kesimRouter)", "src/features/sk-kesim/kesim.route.ts", "'/boards/me'"),
    "/sk/invite": ("router.use('/invite'", "src/features/sk-buyume/davet.route.ts", "'/'"),
    "/sk/gifts": ("router.use(hediyeRouter)", "src/features/sk-buyume/hediye.route.ts", "'/gifts'"),
    "/sk/transparency": ("router.use('/transparency'", "src/features/sk-seffaflik/seffaflik.route.ts", "'/'"),
    "/sk/agent": ("router.use('/agent'", "src/features/sk-ajan/ajan.route.ts", "'/'"),
}
BAGLAMA = "src/features/sk/sk.kimlikli.route.ts"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def cagri_argumanlari(t: str, i: int) -> str:
    j = t.find("(", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "("
        d -= t[k] == ")"
        if d == 0:
            return t[j + 1:k]
    return ""


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def main() -> int:
    for p in (ISKELET, YOKLAMA):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []

    iskelet = yorumsuz(ISKELET.read_text(encoding="utf-8"))
    if re.search(r"\b(var|let)\s+durum\s*:\s*SKM3KokDurumu\s*=", iskelet):
        kirmizi.append("D1 VARSAYILAN: `SKM3KokIskeleti.durum` yine varsayılan değer taşıyor")
    elif not re.search(r"\blet\s+durum\s*:\s*SKM3KokDurumu\s*\n", iskelet):
        kirmizi.append("D1 VARSAYILAN: `SKM3KokIskeleti` içinde `let durum: SKM3KokDurumu` yok")

    cagiran = 0
    for p in sorted(UYG.rglob("*.swift")):
        if p == ISKELET:
            continue
        t = yorumsuz(p.read_text(encoding="utf-8"))
        for m in re.finditer(r"\bSKM3KokIskeleti\(", t):
            cagiran += 1
            arg = cagri_argumanlari(t, m.start())
            dm = re.search(r"\bdurum\s*:\s*([^,\n)]+)", arg)
            if not dm:
                kirmizi.append(f"D2 ÇAĞIRAN: {p.name} `SKM3KokIskeleti(...)` durum vermiyor")
                continue
            deger = dm.group(1).strip()
            ym = re.fullmatch(r"(\w+)\.durum", deger)
            if not ym:
                kirmizi.append(f"D2 ÇAĞIRAN: {p.name} durum `{deger}` — yoklamanın `.durum`u değil (sabit hâl yasak)")
                continue
            ad = ym.group(1)
            if not re.search(rf"\b{ad}\s*=\s*SKM3KokYoklamasi\(\s*\.\w+\s*\)", t):
                kirmizi.append(f"D3 YOKLAMA: {p.name} `{ad}` bir `SKM3KokYoklamasi(.<uç>)` değil")
            if not re.search(rf"\.task\s*\{{\s*await\s+{ad}\.yokla\(\)\s*\}}", t):
                kirmizi.append(f"D3 YOKLAMA: {p.name} `{ad}.yokla()` `.task` içinde çağrılmıyor — kök hiç sormuyor")

    yok = yorumsuz(YOKLAMA.read_text(encoding="utf-8"))
    if not re.search(r"private\(set\)\s+var\s+durum\s*:\s*SKM3KokDurumu\s*=\s*\.soruluyor", yok):
        kirmizi.append("D4 SINIF: yoklama `.soruluyor` doğmuyor (sorulmadan hüküm)")
    sinif = govde(yok, "static func durum(_ cevap:")
    if not re.search(r"status\s*==\s*404\s*:\s*return\s+\.kapali", sinif):
        kirmizi.append("D4 SINIF: 404 → `.kapali` eşlemesi yok (modül kapalı 'çevrimdışı' sanılır)")
    basari = re.search(r"case\s+\.success[^\n]*", sinif)
    if not basari or ".offline" in basari.group(0):
        kirmizi.append("D4 SINIF: 200 cevabı `.offline`a düşebiliyor (sunucu cevap verdi)")
    # sk-m3-sinirli d1 (Onay 219 Z1): `yokla()` = tek soru `sorBirKez()` + 429'da tek yeniden sorma; `.offline` yazımı
    # tek sorunun gövdesindedir. `yokla()` ikisini de çağırır ve kendisi hâl YAZMAZ.
    yokla_dis = govde(yok, "func yokla()")
    if "await sorBirKez()" not in yokla_dis or re.search(r"\bdurum = ", yokla_dis):
        kirmizi.append("D4 SINIF: `yokla()` tek soruyu (`sorBirKez()`) çağırmıyor ya da hâli kendisi yazıyor")
    yokla = govde(yok, "func sorBirKez()")
    offline = [s for s in yokla.splitlines() if ".offline" in s]
    if len(offline) != 1 or "SKM3Istemci.istenebilir" not in offline[0]:
        kirmizi.append("D4 SINIF: `yokla()` `.offline`ı istek-atılamaz kapısı dışında da yazıyor")

    yollar = set(re.findall(r'"(/sk/[^"]+)"', govde(yok, "var yollar:")))
    if not yollar:
        print("🔴 VAKUM: `SKM3KokUcu.yollar` okunamadı")
        return 2
    for y in sorted(yollar - SUNUCU_UCLARI.keys()):
        kirmizi.append(f"D5 UÇ: `{y}` nöbetin Server tablosunda yok — Server'da GET olduğu kanıtlanmadı")
    sunucu = ortak_kok("ev")
    baglama = sunucu / BAGLAMA
    if not baglama.is_file():
        print(f"🔴 VAKUM: Server {BAGLAMA} okunamadı ({sunucu}) — D5 ÖLÇÜLEMEDİ")
        return 2
    bt = baglama.read_text(encoding="utf-8")
    for y in sorted(yollar & SUNUCU_UCLARI.keys()):
        bag, dosya, get = SUNUCU_UCLARI[y]
        rt = sunucu / dosya
        if bag not in bt:
            kirmizi.append(f"D5 UÇ: `{y}` — Server bağlaması `{bag}` yok ({BAGLAMA})")
        if not rt.is_file() or not re.search(r"router\.get\(\s*" + re.escape(get), rt.read_text(encoding="utf-8")):
            kirmizi.append(f"D5 UÇ: `{y}` — Server `{dosya}` içinde `router.get({get}` yok")

    if cagiran < ASGARI_CAGIRAN:
        print(f"🔴 VAKUM: `SKM3KokIskeleti(` çağıranı {cagiran} < {ASGARI_CAGIRAN}")
        return 2
    if kirmizi:
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1
    print(f"✅ SK KÖK DURUMU: {cagiran} kök gerçek uca soruyor · varsayılan yok · 404=kapalı · "
          f"{len(yollar)} uç Server'da GET")
    return 0


if __name__ == "__main__":
    sys.exit(main())
