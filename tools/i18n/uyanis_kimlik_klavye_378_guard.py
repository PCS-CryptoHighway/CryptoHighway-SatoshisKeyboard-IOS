#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
#378 UYANIŞ KİMLİK KLAVYE SATIRI NÖBETİ — satır gerçek klavyeden, soru sunucunun hakkından (2026-11-19)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Blok 455 cüzdan DTO'suna `keyboard.equipped` ve `connectPrompt` eklendi, ama
ekranda hiçbiri okunmuyordu: kimlik kartı sabit «Satoshi's Keyboard Standard +0»
yazıyor, bağlantı sorusu yalnız `connected`a bakıyordu.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 · SATIR       — `SKUyanisBaglantiSahnesi` klavye satırını
                     `SKUyanisKimlikKlavyesi.coz(SKCuzdanServisi.ortak)`dan çizer;
                     sahnede çıplak `SKUyanisMetin.t("uyanis.kimlik.klavye")` yok.
  K2 · HÂLLER      — durum yok → soruluyor · kapalı (404) · hesap · OFFLINE ayrı (kök ailesi
                     metinleri, Blok 208/210/211); `equipped` yok →
                     `.varsayilan` (Server: null = varsayılan yuva Standard +0, 1,0×);
                     kuşanılı → ad `SKKlavyeMerdiveni.gorunenAd`, kaldıraç sunucunun `leverage`ı.
  K3 · SORU        — `.leaderboard` ve `.connect` geçişleri `SKUyanisBaglantiKarari.sor`
                     ile karar verir (`canAsk` okunur).
  D  · ÇEKİRDEK    — karar enum'u + `coz(tier:…)` gövdesi kaynaktan kesilip gerçek
                     `SKKlavyeMerdiveni.swift` ile swiftc'de derlenir; 8 vakanın hepsi tutar.
  V1 · VAKUM       — kaynak/kesit/derleme yoksa 🔴.
Kök: `SK_378_KOK`. Mutasyon: `uyanis_kimlik_klavye_378_mutasyon.py`.
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_378_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAHNE = UYG / "SK/Uyanis/SKUyanisBaglantiSahnesi.swift"
AKIS = UYG / "SK/Uyanis/SKUyanisAkisi.swift"
MERDIVEN = UYG / "SK/Cekirdek/SKKlavyeMerdiveni.swift"
PROBE = Path(__file__).resolve().with_name("uyanis_kimlik_klavye_378_probe.swift")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
VAKA = 8


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def blok(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[i:k + 1]
    return None


def main() -> int:
    for p in (SAHNE, AKIS, MERDIVEN, PROBE):
        if not p.is_file():
            print(f"🔴 V1 VAKUM: {p} yok")
            return 1
    sahne_ham, akis_ham = SAHNE.read_text(encoding="utf-8"), AKIS.read_text(encoding="utf-8")
    sahne, akis = yorumsuz(sahne_ham), yorumsuz(akis_ham)
    h: list[str] = []

    # K1
    if "SKUyanisKimlikKlavyesi.coz(SKCuzdanServisi.ortak)" not in sahne:
        h.append("K1 SATIR: kimlik kartı klavye satırını cüzdan durumundan çözmüyor")
    enum_metni = blok(sahne, "enum SKUyanisKimlikKlavyesi: Equatable {") or ""
    sahne_disi = sahne.replace(enum_metni, "")
    if 'SKUyanisMetin.t("uyanis.kimlik.klavye")' in sahne_disi:
        h.append("K1 SATIR: sahne sabit «Standard +0» anahtarını hâlâ doğrudan basıyor")

    # K2
    coz_durum = blok(enum_metni, "static func coz(_ servis: SKCuzdanServisi)") or ""
    for desen, neden in ((r"if servis\.acik == nil \{ return \.soruluyor \}", "cevap yoldayken `.soruluyor`"),
                         (r"if servis\.kapali \{ return \.kapali \}", "404'te `.kapali` (OFFLINE değil, Blok 208)"),
                         (r"if servis\.hesap \{ return \.hesap \}", "hesap isteyen cevapta `.hesap` (Blok 210)"),
                         (r"return \.offline\n\s*\}", "yalnız kalan düşüşte `.offline`")):
        if not re.search(desen, coz_durum):
            h.append(f"K2 HÂLLER: durum yokken {neden} yok")
    if not re.search(r"guard let k = durum\.keyboard\?\.equipped else \{ return \.varsayilan \}", coz_durum):
        h.append("K2 HÂLLER: `equipped` yokken `.varsayilan` dönmüyor")
    for hal in ("soruluyor", "kapali", "hesap", "offline"):
        if not re.search(rf"case \.{hal}: return SKM3KokDurumu\.{hal}\.metin", enum_metni):
            h.append(f"K2 HÂLLER: `.{hal}` satırı kök ailesinin onaylı metni değil")
    if not re.search(r"case \.kusanili\(_, let x\): return SKSayi\.kaldirac\(x, dil: dil\)", enum_metni):
        h.append("K2 HÂLLER: kaldıraç sunucunun `leverage`ından `SKSayi.kaldirac` ile yazılmıyor")

    # K3
    lb = blok(akis, "case .leaderboard:") or ""
    m = re.search(r"case \.leaderboard:(.*?)case \.connect:(.*?)case \.identity:", akis, flags=re.S)
    if not m:
        h.append("K3 SORU: `.leaderboard` / `.connect` dalları okunamadı")
    else:
        for ad, govde in (("leaderboard", m.group(1)), ("connect", m.group(2))):
            if "SKUyanisBaglantiKarari.sor(bagli:" not in govde or "connectPrompt?.canAsk" not in govde:
                h.append(f"K3 SORU: `.{ad}` geçişi sunucunun soru hakkına (`canAsk`) bakmıyor")
    del lb

    # D
    karar = blok(akis_ham, "enum SKUyanisBaglantiKarari {")
    cekirdek = blok(sahne_ham, "static func coz(tier: String")
    if not karar or not cekirdek:
        h.append("V1 VAKUM: karar enum'u ya da `coz(tier:…)` kesilemedi")
    else:
        sarmal = ("import Foundation\n\nenum K378: Equatable {\n    case kusanili(ad: String, kaldirac: Double)\n"
                  + cekirdek.replace("-> Self", "-> K378") + "\n}\n\n" + karar + "\n")
        kaynaklar = [MERDIVEN.read_text(encoding="utf-8"), sarmal, PROBE.read_text(encoding="utf-8")]
        hs = hashlib.sha256("".join(kaynaklar).encode()).hexdigest()[:16]
        b = Path(tempfile.gettempdir()) / f"sk-378-{hs}"
        if not b.is_file():
            with tempfile.TemporaryDirectory(prefix="sk-378-") as d:
                yollar = []
                for n, k in enumerate(kaynaklar):
                    p = Path(d) / f"k{n}.swift"
                    p.write_text(k, encoding="utf-8")
                    yollar.append(str(p))
                try:
                    r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *yollar, "-o", str(Path(d) / "p")],
                                       capture_output=True, text=True, timeout=900,
                                       env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR))
                except (OSError, subprocess.TimeoutExpired) as e:
                    print(f"🔴 V1 VAKUM: swiftc koşmadı: {e}")
                    return 1
                if r.returncode != 0:
                    hl = [l for l in r.stderr.splitlines() if "error:" in l] or ["?"]
                    h.append(f"D ÇEKİRDEK: probe derlenmedi: {hl[0][-200:]}")
                else:
                    (Path(d) / "p").replace(b)
        if b.is_file():
            k = subprocess.run([str(b)], capture_output=True, text=True, timeout=60)
            try:
                v = json.loads(k.stdout)
            except json.JSONDecodeError:
                v = None
            if v is None:
                h.append(f"D ÇEKİRDEK: probe çöktü ({k.returncode})")
            else:
                if len(v) != VAKA:
                    h.append(f"D ÇEKİRDEK: {len(v)} vaka · beklenen {VAKA}")
                h += [f"D ÇEKİRDEK: tutmadı — {x['ad']}" for x in v if not x["tuttu"]]

    if h:
        print(f"🔴 uyanis_kimlik_klavye_378_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ UYANIŞ KİMLİK KLAVYE (#378): satır cüzdan DTO'sundan · OFFLINE/varsayılan/kuşanılı ayrı · "
          f"soru `canAsk`a bakar · çekirdek {VAKA}/{VAKA}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
