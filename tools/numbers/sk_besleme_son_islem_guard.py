#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SON İŞLEM ≠ OFFLINE — terminal beslemesinin dürüst dördüncü hâli (X135, 2026-11-13).

Ölçülen olay (564 canlı ölçümü, 11-12 gece): seyrek tikli sembolde (SOL: son
60 sn'de 28 tik; BTC 75, ETH 50) 5 sn'lik doğal sessizlik, WS bağlıyken grafik
başlığında «OFFLINE · last seen $81.490 · 5s ago» gösterdi. Canlı dil (plan
§0.3, KARAR 52): bağlantı kopmadıysa OFFLINE yazılmaz.

Kural: OFFLINE yalnız gerçek bağlantı kaybı — adres yok · soket kapalı ·
sunucunun BÜTÜN fiyat akışı (herhangi bir sembol) 5 sn sessiz. Akış canlı ama
bu sembolün son işlemi 5 sn'den eski → `.sonIslem` («LAST TRADE», onaylı CH
sözü `terminal.price.lastKnown`): LIVE değil (para yolu kapalı), OFFLINE değil.

Yasalar:
 Y1  ÇALIŞAN SINAV     — `SKTerminalTazelik.swift` + `tools/besleme/son_islem_sinav.swift`
                          `swiftc` ile derlenir ve koşar; davranış ölçülür (regex değil).
 Y2  BAĞLANTI          — `SKTerminalBesleme.durum` kararı `SKTerminalTazelik.hal`e verir;
                          okuyucu `akisYasiMs`i saatten geçirir; saat her fiyat mesajında
                          `sonAkisMesaji`nı yazar.
 Y3  GRAFİK KATMANI    — `.sonIslem` dalı `baslikSatiri` (OFFLINE'sız) döner, `cevrimdisiSatiri`
                          değil; solma (`cevrimdisi` bağı) yalnız `.cevrimdisi`te.
 Y4  ROZET             — `SKCanliRozeti` `.sonIslem` dalı `terminal.price.lastKnown` okur,
                          OFFLINE anahtarı ve amber yok.
 Y5  GRAFİK BAŞLIĞI    — `SKGrafikBasligi` `.sonIslem` dalında OFFLINE anahtarı
                          (`grafik.canliYok` · `grafik.sonGorulen`) ve iz kodu FK6JTC1W yok.
 Y6  SÖZLER            — `terminal.price.lastKnown` EN «LAST TRADE» · TR «SON İŞLEM»;
                          `.sonIslem`in kullandığı `sk.terminal.sonGorulenOnce` ·
                          `sk.terminal.sonGorulenKisa` EN/TR OFFLINE/ÇEVRİMDIŞI taşımaz.

Örtü (mutasyon sınavı için): `SK_X135_<AD>` ortam değişkeni dosya yolunu değiştirir.
Kullanım: python3 tools/numbers/sk_besleme_son_islem_guard.py
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK))
from tools.ortak.derleyici import on_kontrol  # noqa: E402


def ortu(ad: str, varsayilan: str) -> Path:
    return Path(os.environ.get(f"SK_X135_{ad}", str(KOK / varsayilan)))


CEKIRDEK = ortu("CEKIRDEK", "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift")
SINAV = ortu("SINAV", "tools/besleme/son_islem_sinav.swift")
BESLEME = ortu("BESLEME", "CryptoHighway/SK/Terminal/SKTerminalBesleme.swift")
GRAFIK = ortu("GRAFIK", "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift")
ROZET = ortu("ROZET", "CryptoHighway/SK/Bilesen/SKCanliRozeti.swift")
KOKU = ortu("KOKU", "CryptoHighway/SK/Terminal/SKTerminalKoku.swift")
EN = ortu("EN", "CryptoHighway/Localization/en.lproj/Localizable.strings")
TR = ortu("TR", "CryptoHighway/Localization/tr.lproj/Localizable.strings")


def yorumsuz(kod: str) -> str:
    kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", s) for s in kod.splitlines())


def dal(kod: str, bas: str, son_desen: str) -> str:
    """`bas`tan sonraki ilk `son_desen`e kadar olan metin (yoksa boş)."""
    i = kod.find(bas)
    if i < 0:
        return ""
    m = re.search(son_desen, kod[i + len(bas):])
    return kod[i:i + len(bas) + (m.start() if m else len(kod))]


def strings(yol: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', yol.read_text(encoding="utf-8"), re.M))


def sinav_kos() -> tuple[str, str]:
    with tempfile.TemporaryDirectory() as d:
        ikili = Path(d) / "son_islem_sinav"
        derle = subprocess.run(["xcrun", "swiftc", "-O", "-o", str(ikili), str(CEKIRDEK), str(SINAV)],
                               capture_output=True, text=True)
        if derle.returncode != 0:
            return "DERLENMEDI", (derle.stdout + derle.stderr)[-2000:]
        kos = subprocess.run([str(ikili)], capture_output=True, text=True)
        return ("YESIL" if kos.returncode == 0 else "DUSTU"), (kos.stdout + kos.stderr).strip()


def main() -> int:
    _k = on_kontrol("SON İŞLEM ≠ OFFLINE")
    if _k is not None:
        return _k
    ihlal: list[str] = []

    # Y1 — çalışan sınav
    hal, cikti = sinav_kos()
    if hal != "YESIL":
        ihlal.append(f"Y1 ÇALIŞAN SINAV {hal}: {cikti.splitlines()[-1] if cikti else '—'}")

    # Y2 — bağlantı
    b = yorumsuz(BESLEME.read_text(encoding="utf-8"))
    durum = dal(b, "static func durum(", r"\n    \}\n")
    if "SKTerminalTazelik.hal(" not in durum:
        ihlal.append("Y2 `SKTerminalBesleme.durum` kararı `SKTerminalTazelik.hal`e vermiyor")
    if "akisYasiMs: akisYasiMs" not in durum:
        ihlal.append("Y2 `durum` akış yaşını çekirdeğe geçirmiyor")
    if not re.search(r"akisYasiMs:\s*SKTerminalBeslemeSaati\.ortak\.akisYasiMs\(simdi:\s*simdi\)", b):
        ihlal.append("Y2 okuyucu `akisYasiMs`i saatten okumuyor")
    # X381 · #400: akış nabzı fiyatın GERÇEK anından (`SKSonFiyatDefteri`; bayat anlık görüntü canlı akış kanıtı değil).
    if not re.search(r"sonAkisMesaji\s*=\s*max\(sonAkisMesaji \?\? an, an\)", b):
        ihlal.append("Y2 saat fiyat mesajında `sonAkisMesaji`nı yazmıyor (akış nabzı ölü)")

    # Y3 — grafik katmanı
    g = yorumsuz(GRAFIK.read_text(encoding="utf-8"))
    satir = dal(g, "private func satir(_ durum: SKBeslemeDurumu", r"\n    \}\n")
    son_dal = dal(satir, "if durum == .sonIslem", r"\n        \}\n")
    if not son_dal:
        ihlal.append("Y3 grafik katmanında `.sonIslem` dalı yok (sessiz sembol başka dala düşer)")
    else:
        if "baslikSatiri(" not in son_dal:
            ihlal.append("Y3 `.sonIslem` dalı `baslikSatiri` (OFFLINE'sız) dönmüyor")
        if "cevrimdisiSatiri(" in son_dal or "grafik.canliYok" in son_dal:
            ihlal.append("Y3 `.sonIslem` dalı OFFLINE satırı döndürüyor")
    if not re.search(r"\.onChange\(of:\s*durum == \.cevrimdisi,", g):
        ihlal.append("Y3 grafik solması `durum == .cevrimdisi` dışına taştı")

    # Y4 — rozet
    r = yorumsuz(ROZET.read_text(encoding="utf-8"))
    rdal = dal(r, "case .sonIslem:", r"\n        case \.")
    if not rdal:
        ihlal.append("Y4 `SKCanliRozeti`nde `.sonIslem` dalı yok")
    else:
        if '"terminal.price.lastKnown"' not in rdal:
            ihlal.append("Y4 `.sonIslem` rozeti `terminal.price.lastKnown` okumuyor")
        if "sk.rozet.cevrimdisi" in rdal or "rdlAmber" in rdal:
            ihlal.append("Y4 `.sonIslem` rozeti OFFLINE sözü/amber taşıyor")

    # Y5 — grafik başlığı
    k = yorumsuz(KOKU.read_text(encoding="utf-8"))
    baslik = dal(k, "struct SKGrafikBasligi: View", r"\n\}\n")
    # #469: fiyat satırı `fiyatDurumu(…)` yardımcısına taşındı (girinti değişti) — dal sonu girintiden bağımsız.
    kdal = dal(baslik, "case .sonIslem:", r"\n\s*case \.")
    if not kdal:
        ihlal.append("Y5 `SKGrafikBasligi`nde `.sonIslem` dalı yok")
    else:
        for yasak in ("grafik.canliYok", "grafik.sonGorulen", "FK6JTC1W", "sk.rozet.cevrimdisi"):
            if yasak in kdal:
                ihlal.append(f"Y5 `.sonIslem` başlık dalı OFFLINE izi taşıyor: {yasak}")

    # Y6 — sözler
    en, tr = strings(EN), strings(TR)
    if en.get("terminal.price.lastKnown") != "LAST TRADE":
        ihlal.append(f"Y6 EN terminal.price.lastKnown = {en.get('terminal.price.lastKnown')!r} (beklenen 'LAST TRADE')")
    if tr.get("terminal.price.lastKnown") != "SON İŞLEM":
        ihlal.append(f"Y6 TR terminal.price.lastKnown = {tr.get('terminal.price.lastKnown')!r} (beklenen 'SON İŞLEM')")
    for anahtar in ("sk.terminal.sonGorulenOnce", "sk.terminal.sonGorulenKisa"):
        for dil, sozluk in (("EN", en), ("TR", tr)):
            v = sozluk.get(anahtar)
            if v is None:
                ihlal.append(f"Y6 {dil} {anahtar} yok")
            elif re.search(r"offline|çevrimdışı|ÇEVRİMDIŞI", v, re.I):
                ihlal.append(f"Y6 {dil} {anahtar} OFFLINE sözü taşıyor: {v!r}")

    if ihlal:
        print(f"🔴 SON İŞLEM ≠ OFFLINE — {len(ihlal)} ihlal")
        for i in ihlal:
            print("   · " + i)
        return 1
    print(f"🟢 SON İŞLEM ≠ OFFLINE — 6 yasa yeşil · {cikti}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
