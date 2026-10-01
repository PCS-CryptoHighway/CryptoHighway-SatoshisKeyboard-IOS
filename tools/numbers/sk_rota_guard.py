#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — SK M4 ROTALARI (yedi yol uçtan uca) · M4 · I5-a (2026-10-01)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
M4 notu §7 bu nöbeti planladı ("`sk_rota_guard` 7 yeni yol: probe rotası,
`.pageTitle`, canlı çağıran, kare") ama I5-0 onu yazmadı; yol sözleşmesinin
parçaları dört dosyaya dağılmış durumda (SKYol · MainFlowRouter · kök ·
kare kapısı) ve biri kopunca ekran sessizce açılmaz ya da başlıksız açılır.

═══ YASALAR (yol başına) ═══════════════════════════════════════════════════
  R1  `SKYol`da vaka var ve `yurut` onu kendi itme fonksiyonuna bağlar
      (`case .<yol>: router.pushSk<Ad>()`).
  R2  `MainFlowRouter`da ekran vakası (`case sk<Ad>Koku`), itme fonksiyonu
      (`activePath.append(.sk<Ad>Koku)`) ve hedef eşlemesi
      (`case .sk<Ad>Koku: SK<Ad>Koku()`) var.
  R3  Kök (`struct SK<Ad>Koku`) bir dosyada tanımlı ve İTİLDİĞİNDE başlık
      yazar: ya kendi `.pageTitle(` çağrısı ya da başlığı yazan iskelet
      (`SKM3KokIskeleti`). İstisna tablosu gerekçelidir (`BASLIKSIZ`).
  R4  CANLI ÇAĞIRAN: kök iskelet DEĞİL (gerçek ekranı çağırır) — yalnız
      `ISKELET_KALAN`daki yollar hâlâ iskelet olabilir. Tablodaki yol gerçek
      ekrana kavuştuysa satır BAYAT (KIRMIZI): tablo yalnız küçülür.
  R5  KARE KAPISI: `-sk_yol` argümanı `SKYol(rawValue:)` ile çözülür ve
      vakanın ham değeri yolun adıdır (kare `-sk_yol <yol>` ile çekilir).

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Yedi yolun yedisi de görüldü (tablo boş geçemez).
  V2  ÇIPA: başlıksız sahte bir kök R3'te, iskelet bir kök R4'te YAKALANIR.

⚠ NE ÖLÇMEZ: kareyi (karne/ gitignore'lu — her makinede yok); ekranın
  doğruluğunu. Kare kanıtı DURUM'dadır.

Koşum: python3 tools/numbers/sk_rota_guard.py
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

# `SK_ROTA_KOK`: mutasyon sınavının geçici kopyası (yalnız `sk_rota_mutasyon.py`).
KOK = Path(os.environ.get("SK_ROTA_KOK") or Path(__file__).resolve().parents[2])
KAYNAK = KOK / "CryptoHighway"
SKYOL = KAYNAK / "SK/Kabuk/SKYol.swift"
ROUTER = KAYNAK / "Routing/MainFlowRouter.swift"
KABUK = KAYNAK / "SK/Kabuk/SKKokKabuk.swift"

# yol (SKYol ham değeri) → ad (SK<Ad>Koku · pushSk<Ad>)
YOLLAR = {
    "lfk": "Lfk",
    "laser": "Laser",
    "lsa": "Lsa",
    "mergeFall": "MergeFall",
    "arenaDuel": "ArenaDuel",
    "arenaRoyale": "ArenaRoyale",
    "btcFall": "BtcFall",
}

# R4 — gerçek ekranı henüz gelmemiş yollar (sahipleri: sk-arena · sk-btc-fall).
# Ekran gelince satır SİLİNİR (silinmezse nöbet bayat der).
ISKELET_KALAN = {
    "arenaDuel": "I5 Arena düello ekranı (sk-arena)",
    "arenaRoyale": "I5 Arena royale ekranı (sk-arena)",
    "btcFall": "I5 BTC Fall SpriteKit ekranı (sk-btc-fall)",
}

# R3 — itilince başlık yazmayan kökler (gerekçeli; kapanınca satır silinir).
BASLIKSIZ = {
    "lsa": "LSA kökü (SK/Lsa, I5-b'nin dosyası) yalnız dünya İÇİNDE (Ranked rayı) "
           "açılır diye yazıldı; LASER'ın FOCUS SESSION → tuşu onu iter. "
           "Sahibi LSA dilimi; I5-a o dosyaya yazmaz (DURUM açık kalemi).",
}


def kod(p: Path) -> str:
    """Yorumları atar (satır yapısı korunur)."""
    t = p.read_text(encoding="utf-8")
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def kok_govdesi(ad: str, dosyalar: dict[Path, str]) -> tuple[Path | None, str]:
    desen = re.compile(r"\bstruct\s+SK" + ad + r"Koku\s*:\s*View\b")
    for p, t in dosyalar.items():
        m = desen.search(t)
        if m:
            # struct gövdesi: ilk `{`den dengeli kapanışa kadar.
            i = t.index("{", m.end())
            d = 0
            for j in range(i, len(t)):
                if t[j] == "{":
                    d += 1
                elif t[j] == "}":
                    d -= 1
                    if d == 0:
                        return p, t[i:j + 1]
            return p, t[i:]
    return None, ""


def basligi_var(govde: str) -> bool:
    return ".pageTitle(" in govde or "SKM3KokIskeleti(" in govde


def iskelet_mi(govde: str) -> bool:
    return "SKM3KokIskeleti(" in govde


def denetle(skyol: str, router: str, kabuk: str, dosyalar: dict[Path, str]) -> tuple[list[str], int]:
    hata: list[str] = []
    gorulen = 0
    if not re.search(r'firstIndex\(of:\s*"-sk_yol"\)', kabuk) or "SKYol(rawValue:" not in kabuk:
        hata.append("R5 kare kapısı: `-sk_yol` → `SKYol(rawValue:)` çözümü SKKokKabuk'ta yok")
    for yol, ad in YOLLAR.items():
        if not re.search(r"\bcase\s+" + yol + r"\b", skyol):
            hata.append(f"R1 {yol}: SKYol vakası yok")
            continue
        gorulen += 1
        if not re.search(r"case\s+\." + yol + r"\s*:\s*router\.pushSk" + ad + r"\(\)", skyol):
            hata.append(f"R1 {yol}: `yurut` → `router.pushSk{ad}()` bağı yok")
        if not re.search(r"\bcase\s+sk" + ad + r"Koku\b", router):
            hata.append(f"R2 {yol}: MainFlowRouter.Screen `sk{ad}Koku` yok")
        if not re.search(r"func\s+pushSk" + ad + r"\(\)\s*\{[^}]*activePath\.append\(\.sk" + ad + r"Koku\)", router):
            hata.append(f"R2 {yol}: `pushSk{ad}()` yığına `sk{ad}Koku` itmiyor")
        if not re.search(r"case\s+\.sk" + ad + r"Koku\s*:\s*SK" + ad + r"Koku\(\)", router):
            hata.append(f"R2 {yol}: hedef eşlemesi `case .sk{ad}Koku: SK{ad}Koku()` yok")
        p, govde = kok_govdesi(ad, dosyalar)
        if p is None:
            hata.append(f"R3 {yol}: `struct SK{ad}Koku` tanımı yok")
            continue
        if not basligi_var(govde) and yol not in BASLIKSIZ:
            hata.append(f"R3 {yol}: {p.relative_to(KOK)} itildiğinde başlık yazmıyor (`.pageTitle(` yok)")
        if basligi_var(govde) and yol in BASLIKSIZ:
            hata.append(f"R3 {yol}: BASLIKSIZ satırı BAYAT — kök artık başlık yazıyor, satırı sil")
        if iskelet_mi(govde) and yol not in ISKELET_KALAN:
            hata.append(f"R4 {yol}: {p.relative_to(KOK)} hâlâ iskelet (`SKM3KokIskeleti`) — canlı çağıran yok")
        if not iskelet_mi(govde) and yol in ISKELET_KALAN:
            hata.append(f"R4 {yol}: ISKELET_KALAN satırı BAYAT — kök gerçek ekrana kavuştu, satırı sil")
    return hata, gorulen


def cipa() -> list[str]:
    """V2 — sahte kökler: başlıksız gerçek kök R3'te, iskelet kök R4'te yakalanmalı."""
    sahte_yol = "\n".join(f"case {y}\ncase .{y}: router.pushSk{a}()" for y, a in YOLLAR.items())
    sahte_router = "\n".join(
        f"case sk{a}Koku\nfunc pushSk{a}() {{ activePath.append(.sk{a}Koku) }}\ncase .sk{a}Koku: SK{a}Koku()"
        for a in YOLLAR.values())
    sahte_kabuk = 'a.firstIndex(of: "-sk_yol") SKYol(rawValue: x)'
    dosyalar = {KOK / f"Sahte{a}.swift": (f"struct SK{a}Koku: View {{ var body: some View {{ "
                                         + ("SKM3KokIskeleti()" if a == "Lfk" else "Ekran()") + " } }")
                for a in YOLLAR.values()}
    hata, _ = denetle(sahte_yol, sahte_router, sahte_kabuk, dosyalar)
    eksik = []
    if not any(h.startswith("R3 laser") for h in hata):
        eksik.append("V2a başlıksız kök (laser) R3'te görülmedi")
    if not any(h.startswith("R4 lfk") for h in hata):
        # Lfk iskeleti başlığı iskelet yazar (R3 geçer) ama R4'te yakalanmalı.
        eksik.append("V2b iskelet kök (lfk) R4'te görülmedi")
    return eksik


def main() -> int:
    for p in (SKYOL, ROUTER, KABUK):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    vakum = cipa()
    if vakum:
        print("🔴 VAKUM — araç kör:")
        for v in vakum:
            print(f"   ✕ {v}")
        return 1
    dosyalar = {p: kod(p) for p in (KAYNAK / "SK").rglob("*.swift")}
    hata, gorulen = denetle(kod(SKYOL), kod(ROUTER), kod(KABUK), dosyalar)
    if gorulen < len(YOLLAR):
        hata.append(f"V1 VAKUM: {gorulen}/{len(YOLLAR)} yol görüldü")
    if hata:
        print(f"🔴 SK M4 ROTALARI — {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK M4 ROTALARI: {gorulen}/{len(YOLLAR)} yol · SKYol → router → kök → başlık · "
          f"iskelet kalan {len(ISKELET_KALAN)} ({', '.join(ISKELET_KALAN)}) · başlıksız istisna {len(BASLIKSIZ)} · çıpa yeşil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
