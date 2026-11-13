#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X162: uçuştaki ESKİ yanıt son hâl olmaz (yenileme sırası)

X157 rol taraması: Arcade · Event yenilemesi `yenilemeSurada` kapısıyla uçuşta gelen `sk:*` karesini ATIYORDU (değişiklikten
önce çıkmış yanıt son hâl oluyordu); `gir()`/`al()` kapıyı atlayıp ikinci okumayı çıkarıyor, geç dönen eski yanıt yenisini
eziyordu. Signal pozisyonları + LeaderBoard ilk sayfası `guard !isLoading…` ile `forceRefresh`i (game action · canlı sıralama
sinyali · tahta değişimi) atıyordu; Signal yanıtı istekten SONRA gelen WS PnL'sini eziyordu.
Kural: her istek numara alır, yalnız o alanda EN SON çıkan isteğin yanıtı (başarı da düşüş de) yazar; uçuşta gelen sinyal
biriktirilir (uçuş bitince bir tur daha); istek çıktıktan sonra gelen canlı değer yanıtla ezilmez.

  D  ÇEKİRDEK (swiftc) — `SKYanitSirasi` + `SKYenilemeKapisi` sınavı (`x162_yanit_sirasi_probe.swift`), hepsi tutar.
  E  GERÇEK KOD (swiftc) — `SKEventServisi.swift` sahte ağla (`x162_event_probe*.swift`): kare · al · dusus senaryoları,
     geciktirilmiş eski yanıt son hâl olmaz (entries 2, baglanti hazir). Taban kodda 1 · 1 · offline.
  A  ARCADE — kare kapısı `kapi.iste()` + biriken tur döngüsü; her alan yazımı (liste ×2 · girisler · tahta · sonuc ·
     acik ×2) kendi numarasıyla; `sec` uçuştaki giriş okumasını geçersiz kılar; `kapat` kapıyı sıfırlar.
  V  EVENT — aynı kapı + liste ×2 · pozisyonlar · sonuclar numaralı; `kapat` kapıyı sıfırlar.
  S  SIGNAL — `forceRefresh` uçuşta atılmaz; iki sink kolu yalnız son numarayla yazar; WS PnL damgası + `canliKalir`.
  L  LEADERBOARD — `forceRefresh` uçuşta atılmaz; ilk sayfa iki kolu son numarayla; `loadMore` nesil kapısı (iki kol).
  R  ROL — `yenilemeSurada` kapısı uygulamada yok (sinyali atan eski desen geri gelmez).
  V1 VAKUM — kaynaklar okunur, probe'lar derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/x162_yanit_sirasi_guard.py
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

# `SK_X162_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_X162_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SIRA = UYG / "SK" / "Cekirdek" / "SKYanitSirasi.swift"
ARCADE = UYG / "SK" / "Servis" / "SKArcadeSalonServisi.swift"
EVENT = UYG / "SK" / "Servis" / "SKEventServisi.swift"
SIGNAL = UYG / "ViewModel" / "SignalViewModel.swift"
LIDER = UYG / "ViewModel" / "LeaderBoardViewModel.swift"
ARAC = Path(__file__).resolve().parent
SIRA_PROBE = ARAC / "x162_yanit_sirasi_probe.swift"
EVENT_PROBE = ARAC / "x162_event_probe.swift"
EVENT_STUB = ARAC / "x162_event_probe_stub.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

SIRA_VAKA = 18
EVENT_BEKLENEN = {"kare": (2, "hazir"), "al": (2, "hazir"), "dusus": (2, "hazir")}


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def derle(yasa: dict[str, list[str]], ad: str, kaynaklar: list[Path], yasa_adi: str) -> Path | None:
    """swiftc ile derler; içerik özetine göre önbellekler. Derlenmeyen = 🔴 (mutant ölü sayılmaz değil — kırmızıdır)."""
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    h = hashlib.sha256()
    for p in kaynaklar:
        h.update(p.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-x162-{ad}-{h.hexdigest()[:16]}"
    if onbellek.is_file():
        return onbellek
    with tempfile.TemporaryDirectory(prefix="sk-x162-") as d:
        cikti = Path(d) / ad
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, kaynaklar), "-o", str(cikti)],
                               capture_output=True, text=True, env=env, timeout=900)
        except (OSError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşmadı ({ad}): {e}")
            return None
        if r.returncode != 0:
            hl = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
            yasa[yasa_adi].append(f"{ad} derlenmedi: {hl[0][-220:]}")
            return None
        cikti.replace(onbellek)
    return onbellek


def cekirdek(yasa: dict[str, list[str]], sira: str) -> None:
    if re.search(r"^\s*import (?!Foundation\b)", yorumsuz(sira), re.M):
        yasa["D"].append("SKYanitSirasi Foundation dışı içe aktarma taşıyor")
    b = derle(yasa, "sira", [SIRA, SIRA_PROBE], "D")
    if b is None:
        return
    k = subprocess.run([str(b)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"çekirdek sınavı çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    v = json.loads(k.stdout)
    if len(v) != SIRA_VAKA:
        yasa["D"].append(f"çekirdek sınavı {len(v)} vaka · beklenen {SIRA_VAKA}")
    for x in v:
        if not x.get("tuttu"):
            yasa["D"].append(f"tutmadı: {x.get('ad')}")


def gercek_event(yasa: dict[str, list[str]]) -> None:
    b = derle(yasa, "event", [EVENT, SIRA, EVENT_STUB, EVENT_PROBE], "E")
    if b is None:
        return
    for senaryo, (e, bag) in EVENT_BEKLENEN.items():
        try:
            k = subprocess.run([str(b), senaryo], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired:
            yasa["E"].append(f"{senaryo}: probe asılı kaldı (120 sn)")
            continue
        try:
            c = json.loads(k.stdout.strip().splitlines()[-1])
        except (ValueError, IndexError):
            yasa["E"].append(f"{senaryo}: çıktı okunamadı ({k.returncode}): {k.stdout[-120:]} {k.stderr[-120:]}")
            continue
        if "hata" in c:
            yasa["E"].append(f"{senaryo}: {c['hata']}")
        elif (c.get("entries"), c.get("baglanti")) != (e, bag):
            yasa["E"].append(f"{senaryo}: son hâl entries {c.get('entries')} · {c.get('baglanti')} — beklenen {e} · {bag} "
                             "(geciktirilmiş eski yanıt son hâl oldu)")


def kare_kapisi(yasa: list[str], t: str, ad: str) -> None:
    k = govde(t, "private func kareGeldi(")
    if k is None or not re.search(
            r"guard\s+acik,\s*kapi\.iste\(\)\s+else\s*\{\s*return\s*\}\s*Task\s*\{\s*await\s+yenile\(\)\s*"
            r"while\s+kapi\.bitti\(\)\s*\{\s*guard\s+acik\s+else\s*\{\s*kapi\.sifirla\(\);\s*return\s*\}\s*await\s+yenile\(\)\s*\}",
            k):
        yasa.append(f"{ad} `kareGeldi`: uçuşta gelen kare biriktirilip bir tur daha okunmuyor (ya da kapı kilitli kalabiliyor)")
    kp = govde(t, "func kapat(")
    if kp is None or "kapi.sifirla()" not in kp:
        yasa.append(f"{ad} `kapat`: kapı sıfırlanmıyor")


def numarali(yasa: list[str], t: str, ad: str, imza: str, anahtar: str, yazim: int, basla: int = 1) -> None:
    g = govde(t, imza)
    if g is None:
        yasa.append(f"{ad} `{imza}` bulunamadı")
        return
    a = re.escape(anahtar)
    nb = len(re.findall(rf"let\s+n\s*=\s*sira\.basla\({a}\)", g))
    ny = len(re.findall(rf"sira\.yazar\({a},\s*n\)", g))
    if nb != basla or ny != yazim:
        yasa.append(f"{ad} `{imza}`: numara {nb}/{basla} · yazma kapısı {ny}/{yazim} ({anahtar})")


def arcade(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["A"]
    kare_kapisi(l, t, "Arcade")
    numarali(l, t, "Arcade", "func yenile()", '"liste"', 2)
    numarali(l, t, "Arcade", "private func girisleriOku()", '"girisler"', 1)
    numarali(l, t, "Arcade", "private func tahtayiOku()", '"tahta"', 1)
    numarali(l, t, "Arcade", "private func sonuclariOku(", '"sonuc:" + poolId', 1)
    numarali(l, t, "Arcade", "private func acikGirisiOku()", '"acik"', 1)
    numarali(l, t, "Arcade", "func gir(", '"acik"', 1)
    a = govde(t, "private func acikGirisiOku()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"acik\"\)", a):
        l.append("Arcade `acikGirisiOku`: numara ilk satırda değil (erken dönen dal eski okumayı geçersiz kılmaz)")
    s = govde(t, "func sec(") or ""
    if not re.search(r"acikGirisId\s*=\s*nil\s*sira\.basla\(\"acik\"\)", s):
        l.append("Arcade `sec`: önceki havuzun uçuştaki giriş okuması geçersiz kılınmıyor")
    y = govde(t, "func yenile()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"liste\"\)", y):
        l.append("Arcade `yenile`: numara ilk satırda değil")
    for alan in ("havuzlar", "girisler", "tahta", "acikGiris", "baglanti"):
        sayi = len(re.findall(rf"(?<![\w.]){alan}\s*=(?!=)", t))
        beklenen = {"havuzlar": 1, "girisler": 1, "tahta": 1, "acikGiris": 6, "baglanti": 4}[alan]
        if sayi != beklenen:
            l.append(f"Arcade `{alan}` atama sayısı {sayi} · beklenen {beklenen} (numarasız yeni yazım yolu?)")


def event(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["V"]
    kare_kapisi(l, t, "Event")
    numarali(l, t, "Event", "func yenile()", '"liste"', 2)
    numarali(l, t, "Event", "private func pozisyonlariOku()", '"pozisyonlar"', 1)
    numarali(l, t, "Event", "private func sonuclariOku()", '"sonuclar"', 1)
    y = govde(t, "func yenile()") or ""
    if not re.match(r"\{\s*let\s+n\s*=\s*sira\.basla\(\"liste\"\)", y):
        l.append("Event `yenile`: numara ilk satırda değil")
    for alan, beklenen in (("piyasalar", 1), ("pozisyonlar", 1), ("sonuclar", 1), ("baglanti", 4)):
        sayi = len(re.findall(rf"(?<![\w.]){alan}\s*=(?!=)", t))
        if sayi != beklenen:
            l.append(f"Event `{alan}` atama sayısı {sayi} · beklenen {beklenen} (numarasız yeni yazım yolu?)")


def signal(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["S"]
    f = govde(t, "func fetchSignalPositions(") or ""
    if not re.search(r"guard\s+!isPositionsLoading\s*\|\|\s*forceRefresh\s+else\s*\{\s*return\s*\}\s*let\s+n\s*=\s*pozSira\.basla\(\)", f):
        l.append("`fetchSignalPositions`: uçuşta `forceRefresh` atılıyor ya da numara alınmıyor")
    if len(re.findall(r"guard\s+let\s+self,\s*self\.pozSira\.yazar\(\"\",\s*n\)\s+else\s*\{\s*return\s*\}", f)) != 2:
        l.append("`fetchSignalPositions`: iki sink kolu (bitiş + değer) yalnız son numarayla yazmıyor")
    if not re.search(r"SKYanitSirasi\.canliKalir\(canliDamga:\s*c\.damga,\s*yanitNo:\s*n\)\s*\{\s*liste\[i\]\.pnlUsd\s*=\s*c\.pnl", f):
        l.append("`fetchSignalPositions`: istekten sonra gelen WS PnL'si yanıtla eziliyor")
    if not re.search(r"self\.signalPositions\s*=\s*liste\b", f) or re.search(r"signalPositions\s*=\s*response", f):
        l.append("`fetchSignalPositions`: yanıt canlı PnL korunmadan yazılıyor")
    a = govde(t, "func applyPnL(") or ""
    if not re.search(r"canliPnl\[update\.positionId\]\s*=\s*\(deger,\s*pozSira\.sonNo\(\)\)", a):
        l.append("`applyPnL`: WS PnL'si istek damgasıyla saklanmıyor")
    if len(re.findall(r"(?:(?<=self\.)|(?<![\w.]))signalPositions\s*=(?!=)", t)) != 1:
        l.append("`signalPositions` numarasız başka bir yoldan yazılıyor")


def lider(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    l = yasa["L"]
    f = govde(t, "func loadFirstPage(") or ""
    if not re.search(r"guard\s+!isLoadingFirstPage\s*\|\|\s*forceRefresh\s+else\s*\{\s*return\s*\}\s*let\s+n\s*=\s*ilkSira\.basla\(\)", f):
        l.append("`loadFirstPage`: uçuşta `forceRefresh` atılıyor ya da numara alınmıyor")
    if len(re.findall(r"guard\s+let\s+self,\s*self\.ilkSira\.yazar\(\"\",\s*n\)\s+else\s*\{\s*return\s*\}", f)) != 2:
        l.append("`loadFirstPage`: iki sink kolu yalnız son numarayla yazmıyor")
    m = govde(t, "func loadMore(") or ""
    if not re.search(r"let\s+nesil\s*=\s*ilkSira\.sonNo\(\)", m):
        l.append("`loadMore`: hangi ilk sayfanın devamı olduğu tutulmuyor")
    if not re.search(r"self\.isLoadingMore\s*=\s*false\s*guard\s+self\.ilkSira\.yazar\(\"\",\s*nesil\)\s+else\s*\{\s*return\s*\}", m):
        l.append("`loadMore` bitiş kolu: kapı açılmadan dönüyor ya da eski sayfanın hatası yazılıyor")
    if not re.search(r"guard\s+let\s+self,\s*self\.ilkSira\.yazar\(\"\",\s*nesil\)\s+else\s*\{\s*return\s*\}", m):
        l.append("`loadMore` değer kolu: arada yeni ilk sayfa çıktıysa da eski sayfa ekleniyor")
    if len(re.findall(r"(?:(?<=self\.)|(?<![\w.]))items\s*=(?!=)", t)) != 2:
        l.append("`items` numarasız başka bir yoldan yazılıyor")


def rol(yasa: dict[str, list[str]]) -> None:
    for p in sorted(UYG.rglob("*.swift")):
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"{p.name} okunamadı: {e}")
            continue
        if re.search(r"\byenilemeSurada\b", t):
            yasa["R"].append(f"{p.relative_to(KOK)}: `yenilemeSurada` kapısı (uçuşta gelen sinyali atar)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "E", "A", "V", "S", "L", "R", "V1")}
    sira = oku(SIRA, yasa)
    a, e, s, l = oku(ARCADE, yasa), oku(EVENT, yasa), oku(SIGNAL, yasa), oku(LIDER, yasa)
    for p in (SIRA_PROBE, EVENT_PROBE, EVENT_STUB):
        if not p.is_file():
            yasa["V1"].append(f"{p.name} yok")
    if sira and not yasa["V1"]:
        cekirdek(yasa, sira)
        if e:
            gercek_event(yasa)
    if a:
        arcade(yasa, a)
    if e:
        event(yasa, e)
    if s:
        signal(yasa, s)
    if l:
        lider(yasa, l)
    rol(yasa)
    if any(yasa.values()):
        print("🔴 X162 YANIT SIRASI")
        for k, ll in yasa.items():
            for h in ll:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ x162_yanit_sirasi: D çekirdek {SIRA_VAKA} vaka · E gerçek SKEventServisi geciktirilmiş eski yanıt 3 senaryo · "
          "A Arcade · V Event · S Signal (WS PnL korunur) · L LeaderBoard: yalnız EN SON çıkan istek yazar · "
          "R `yenilemeSurada` yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
