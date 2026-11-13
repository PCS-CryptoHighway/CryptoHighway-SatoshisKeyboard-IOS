#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X160 (X157/X162 ailesi · «yanıt yerel yeniyi ezer»): Terminal pozisyon/işlem listesi, istek uçuştayken görülen
canlı olayı (açılış · tetik · kapanış) ezmez

`SKTerminalServisi` listeleri her yanıtta baştan yazıyordu (`yenile` · `pozisyonlar()` · `islemler()`). Server kapanışta
`positionClosedDetail`i hemen, `positionsDirty`yi 100 ms sonra yollar (`wssOnline`). Kapanıştan önce çıkmış yavaş bir
liste yanıtı dirty tazelemesinden SONRA gelirse kapanmış pozisyonu geri getirip yeni işlemi siliyordu — bir sonraki
olaya dek yapışık (açılışta ve tetik güncellemesinde aynı yarış). Server'da sıra/sürüm alanı yok, gerekmiyor.

  D  DAVRANIŞ (swiftc probe, `SKTerminalServisi.swift` TERMINAL-CANLI-LISTE bloğu) — bayat yanıt kapanmış pozisyonu
     geri getirmez, işlemi silmez · yanıt olayı içeriyorsa çift yok · olay yoksa yanıt aynen · açılış/tetik bayat yanıtta
     korunur · tetik yanıtta olmayan pozisyonu geri getirmez · aç→kapat sırası · işlemsiz kapanış (gözcü 409) · iki
     kapanışta en yeni üstte.
  G  SARMALAYICI — DEBUG dışındaki HER `acikPozisyonlar =` / `islemler =` ataması `SKCanliListe.pozisyonlar(` /
     `.islemler(` ile ve `olaylarSonra(bas)` ile; `bas = olaySirasi` isteğin ÖNÜNDE (yenile · pozisyonlar · islemler);
     `olaylarSonra` kesin büyük (`sira > bas`); `olayYaz` sırayı yazımdan önce artırır ve defteri tavanla kırpar.
  R  ROL YASASI — listeyi yerelde değiştiren HER işlev olayı deftere yazar: `acikPozisyonlar.insert` → `.acildi` ·
     `acikPozisyonlar[i] =` → `.guncellendi` · `acikPozisyonlar.removeAll` / `islemler.insert` → `.kapandi` (yeni yazıcı
     defteri unutursa kırmızı). Asgari 5 yazıcı (ac · tetikler · kapat · karneGoster · karneyiKayittanAl).
  V1 VAKUM — kaynak okunur, saf blok bulunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/sk_terminal_liste_x160_guard.py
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

# `SK_TRAIN_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_TRAIN_KOK") or Path(__file__).resolve().parents[2])
SERVIS = KOK / "CryptoHighway" / "SK" / "Terminal" / "SKTerminalServisi.swift"
PROBE = Path(__file__).resolve().parent / "sk_terminal_liste_x160_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
ASGARI_YAZICI = 5


def kap(i, t=None):
    return {"tur": "kapandi", "id": i, "islem": t}


VAKALAR = [
    dict(p=[["A", 1], ["B", 1]], t=["X"], olaylar=[kap("A", "A")]),                 # bayat yanıt: A kapandı
    dict(p=[["B", 1]], t=["A", "X"], olaylar=[kap("A", "A")]),                       # yanıt kapanışı zaten içeriyor
    dict(p=[["A", 1]], t=["X"], olaylar=[]),                                          # olay yok → aynen
    dict(p=[["A", 1], ["B", 1]], t=[], olaylar=[{"tur": "acildi", "id": "C", "v": 1}]),   # açılış bayat yanıtta yok
    dict(p=[["A", 1], ["C", 2]], t=[], olaylar=[{"tur": "acildi", "id": "C", "v": 1}]),   # yanıtta var → çift yok
    dict(p=[["A", 1], ["B", 1]], t=[], olaylar=[{"tur": "guncellendi", "id": "B", "v": 2}]),  # tetik bayat yanıtı ezer
    dict(p=[["A", 1]], t=[], olaylar=[{"tur": "guncellendi", "id": "B", "v": 2}]),    # tetik kapanmışı geri getirmez
    dict(p=[["A", 1]], t=["X"], olaylar=[{"tur": "acildi", "id": "C", "v": 1}, kap("C", "C")]),  # aç → kapat
    dict(p=[["A", 1], ["B", 1]], t=["X"], olaylar=[kap("A")]),                        # gözcü 409: işlem bilinmiyor
    dict(p=[["A", 1], ["B", 1]], t=["X"], olaylar=[kap("A", "A"), kap("B", "B")]),    # iki kapanış: en yeni üstte
]
BEKLENEN = [
    dict(p=[["B", 1]], t=["A", "X"]),
    dict(p=[["B", 1]], t=["A", "X"]),
    dict(p=[["A", 1]], t=["X"]),
    dict(p=[["C", 1], ["A", 1], ["B", 1]], t=[]),
    dict(p=[["A", 1], ["C", 2]], t=[]),
    dict(p=[["A", 1], ["B", 2]], t=[]),
    dict(p=[["A", 1]], t=[]),
    dict(p=[["A", 1]], t=["C", "X"]),
    dict(p=[["B", 1]], t=["X"]),
    dict(p=[], t=["B", "A", "X"]),
]


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def debugsuz(t: str) -> str:
    return re.sub(r"#if DEBUG.*?#endif", "", t, flags=re.S)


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


def islevler(t: str) -> list[tuple[str, str]]:
    """(ad, gövde) — sınıf içindeki her `func` (iç içe kapanış gövdesi dahil)."""
    cikti = []
    for m in re.finditer(r"\bfunc\s+(\w+)\s*(?:<[^>]*>)?\s*\(", t):
        g = govde(t, t[m.start():m.end()])
        if g is not None:
            cikti.append((m.group(1), g))
    return cikti


def davranis(yasa: dict[str, list[str]], saf: str) -> None:
    kesim = "import Foundation\n" + saf
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(kesim.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-terminal-liste-x160-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x160-") as d:
        if not onbellek.is_file():
            (Path(d) / "saf.swift").write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "saf.swift"), str(PROBE),
                                    "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps(VAKALAR), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    out = json.loads(k.stdout)
    if len(out) != len(BEKLENEN):
        yasa["D"].append(f"{len(out)} cevap · {len(BEKLENEN)} vaka")
        return
    for i, (c, b) in enumerate(zip(out, BEKLENEN)):
        if c != b:
            yasa["D"].append(f"vaka {i}: çıkan {c!r} · beklenen {b!r}")


def sarmalayici(yasa: dict[str, list[str]], t: str) -> None:
    u = debugsuz(yorumsuz(t))
    for alan, islev in (("acikPozisyonlar", "pozisyonlar"), ("islemler", "islemler")):
        for m in re.finditer(rf"\b{alan}\s*=(?!=)\s*([^\n;]*)", u):
            sag = m.group(1)
            if not sag.startswith(f"SKCanliListe.{islev}(") or "olaylar: olaylarSonra(bas)" not in sag:
                yasa["G"].append(f"`{alan} = {sag[:60]}…` canlı olayları yeniden uygulamadan yazıyor (`SKCanliListe.{islev}(…, "
                                 "olaylar: olaylarSonra(bas)…)` değil)")
    for imza in ("func yenile() async", "func pozisyonlar() async throws", "func islemler(cursor: String? = nil"):
        g = govde(u, imza)
        if g is None:
            yasa["V1"].append(f"`{imza}` gövdesi bulunamadı")
            continue
        b, i = g.find("let bas = olaySirasi"), g.find("istek(")
        if b < 0 or i < 0 or b > i:
            yasa["G"].append(f"`{imza}…`: `let bas = olaySirasi` isteğin ÖNÜNDE değil (uçuştaki olay kaçar)")
    g = govde(u, "private func olaylarSonra(")
    if g is None or not re.search(r"\$0\.sira\s*>\s*bas\b", g):
        yasa["G"].append("`olaylarSonra`: isteğin çıkışından SONRAKİ olaylar (`sira > bas`) değil")
    g = govde(u, "private func olayYaz(")
    if g is None:
        yasa["G"].append("`olayYaz` yok")
    else:
        a, e = g.find("olaySirasi += 1"), g.find("olaylar.append((olaySirasi, o))")
        if a < 0 or e < 0 or a > e:
            yasa["G"].append("`olayYaz`: sıra yazımdan ÖNCE artmıyor (isteğin `bas`ı ile aynı sıra uygulanmaz)")
        if "SKCanliListe.defterTavani" not in g or "removeFirst" not in g:
            yasa["G"].append("`olayYaz`: defter tavanla kırpılmıyor")


def rol(yasa: dict[str, list[str]], t: str) -> None:
    u = debugsuz(yorumsuz(t))
    yazici = 0
    for ad, g in islevler(u):
        gerekler = []
        if "acikPozisyonlar.insert(" in g:
            gerekler.append(".acildi(")
        if re.search(r"acikPozisyonlar\[[^\]]+\]\s*=(?!=)", g):
            gerekler.append(".guncellendi(")
        if "acikPozisyonlar.removeAll" in g or "islemler.insert(" in g:
            gerekler.append(".kapandi(")
        if not gerekler:
            continue
        yazici += 1
        for gr in gerekler:
            if f"olayYaz({gr}" not in g:
                yasa["R"].append(f"`{ad}` listeyi yerelde değiştiriyor ama olayı deftere yazmıyor (`olayYaz({gr}…)`)")
    if yazici < ASGARI_YAZICI:
        yasa["V1"].append(f"yerel liste yazıcısı {yazici} < {ASGARI_YAZICI} (tarayıcı kör mü?)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "G", "R", "V1")}
    try:
        t = SERVIS.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{SERVIS.name} okunamadı: {e}")
        t = ""
    if not PROBE.is_file():
        yasa["V1"].append(f"{PROBE.name} yok")
    if t:
        s = re.search(r"// TERMINAL-CANLI-LISTE:BAS\n(.*?)// TERMINAL-CANLI-LISTE:SON", t, re.S)
        if not s:
            yasa["V1"].append("SKTerminalServisi: TERMINAL-CANLI-LISTE:BAS…SON bloğu yok")
        elif PROBE.is_file():
            davranis(yasa, s.group(1))
        sarmalayici(yasa, t)
        rol(yasa, t)
    if any(yasa.values()):
        print("🔴 SK TERMINAL LİSTE X160")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ sk_terminal_liste_x160: D swiftc {len(VAKALAR)} vaka · G her liste yanıtı uçuştaki olayları yeniden uygular · "
          "R yerel liste yazıcısı olayı deftere yazar")
    return 0


if __name__ == "__main__":
    sys.exit(main())
