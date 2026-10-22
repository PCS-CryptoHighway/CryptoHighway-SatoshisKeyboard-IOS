#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
OMEGATSU GÖSTERİMİ = MOTOR (iOS Blok 315 · KARAR 109 · Server Blok 313)

═══ KUSUR (ölçüldü) ═══════════════════════════════════════════════════════════
Server motoru Omegatsu çarpanını `max(1, seviye)` uygular:
`lfa.service.ts` `effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level)`
→ `lfa.redis.ts` `BigInt(Math.max(1, omegatsuItemMul))`. iOS yerel taslağı
(`ItemBlueprint.omegatsuMaster`, taban 1) `1 + seviye` basıyordu: Forge kazanç
satırı, kuşanma seçicisi, yük şeridi (LFAViewModel → TasinanYuk) ve Anteroom
sırası motordan +1 yüksek sayı gördü (+5'te 6x, motor 5x). Künye bunu kendi
özel dalında `max(1, lvl)` ile düzeltiyordu → aynı eşya iki ekranda iki sayı.

KARAR 109: oyuncuya gösterilen her eşya sayısı motorun uyguladığı sayıdır;
motor değişmez, istemci tabana hizalanır (Server blueprint `minStats`).

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  O1  MOTOR ÇAPASI   Server'da iki satır yerinde (lfa.service + lfa.redis);
                     motor değişirse bu nöbet ölçümü yeniden ister.
  O2  SERVER AYNASI  beş taslağın base · standardScaling · paragonScaling ·
                     minStat değeri Server `ITEM_BLUEPRINTS` ile BİREBİR
                     (OMEGATSU taban 0 + minStats 1).
  O3  FİKSTÜR        gerçek `LFAEquipment.swift` derlenir ve koşar:
                     L0=1 · L1=1 · L2=2 … = max(1, L); "L+1" geri gelirse 🔴.
  O4  TEK KAYNAK     LFAViewModel `mugetsuMultiplier` ve künye `sayi` OMEGATSU'yu
                     taslaktan (`computeStat`) okur — kendi formülü yok;
                     Forge `statDeltaMetni`, Anteroom `computeStat` okur.
  O5  VAKUM          çapa ayrıştırılamazsa KIRMIZI (çıkış 2), yeşil değil.

Ortam: iOS kökü `OMEGATSU_KOK` (mutasyon kopyası için), sunucu kökü
`SK_SUNUCU_WORKTREE` / `CHW_SERVER` (`tools/ortak/sunucu_kok.py`).
Kullanım:  python3 tools/numbers/omegatsu_gosterim_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""
from __future__ import annotations

import os
import pathlib
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_kok  # noqa: E402

BURASI = pathlib.Path(__file__).resolve().parent
IOS_KOK = pathlib.Path(os.environ.get("OMEGATSU_KOK") or BURASI.parents[1])
UYG = IOS_KOK / "CryptoHighway"
MODEL = UYG / "Model/LFAEquipment.swift"
VM = UYG / "ViewModel/LFAViewModel.swift"
KUNYE = UYG / "Components/Inventory/KunyeUcBlok.swift"
FORGE = UYG / "View/Main/Forge/QuantumForgeView.swift"
ANTEROOM = UYG / "Components/LFAGame/Anteroom/AnteroomShortlist.swift"
STUB = BURASI / "anteroom_kisa_liste_probe_stub.swift"
PROBE = BURASI / "omegatsu_gosterim_probe.swift"

SRV = ortak_kok("ev")
BLUEPRINT = SRV / "src/features/items/item.blueprint.ts"
LFA_SERVICE = SRV / "src/features/lfa/lfa.service.ts"
LFA_REDIS = SRV / "src/features/lfa/lfa.redis.ts"

MOTOR_CAPALARI = (
    (LFA_SERVICE, "effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level)"),
    (LFA_REDIS, "BigInt(Math.max(1, omegatsuItemMul))"),
)
# Swift taslak adı → Server kodu
KODLAR = {"ultimateMaster": "ULTIMATE_MASTER", "apsMaster": "APS_MASTER",
          "omegatsuMaster": "OMEGATSU_MASTER", "fireMaster": "FIRE_MASTER",
          "atackMaster": "ATACK_MASTER"}
TABAN_IDDIA = 27   # fikstür bundan az iddia koşarsa kördür (Blok 315 ölçümü: 27)


def vakum(m: str) -> int:
    print("🔴 VAKUM: " + m + " — ölçülemedi, temiz DEĞİL")
    return 2


def _es(metin: str, i: int) -> int:
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return j
    return -1


def govde(kod: str, desen: str) -> str | None:
    m = re.search(desen, kod)
    if m is None:
        return None
    ac = kod.find("{", m.end() - 1)
    son = _es(kod, ac) if ac >= 0 else -1
    return None if son == -1 else kod[ac + 1:son]


def swift_tablo(model: str, uye: str, tip: str) -> dict[str, float] | None:
    g = govde(model, r"var\s+" + uye + r"\s*:\s*" + re.escape(tip) + r"\s*\{")
    if g is None:
        return None
    t: dict[str, float] = {}
    for m in re.finditer(r"case\s+([^:]+):\s*return\s+([-\d.]+|nil)\b", g):
        for ad in re.findall(r"\.(\w+)", m.group(1)):
            if m.group(2) != "nil":
                t[ad] = float(m.group(2))
    return t


def server_tablo(ts: str) -> dict[str, dict] | None:
    sonuc: dict[str, dict] = {}
    for kod in KODLAR.values():
        m = re.search(r"\b" + kod + r"\s*:\s*\{", ts)
        if m is None:
            return None
        g = govde(ts, r"\b" + kod + r"\s*:\s*\{")
        if g is None:
            return None
        base = re.search(r"baseStats\s*:\s*\{\s*(\w+)\s*:\s*([-\d.]+)\s*\}", g)
        std = re.search(r"standardScaling\s*:\s*([-\d.]+)", g)
        par = re.search(r"paragonScaling\s*:\s*([-\d.]+)", g)
        if not (base and std and par):
            return None
        mn = re.search(r"minStats\s*:\s*\{\s*(\w+)\s*:\s*([-\d.]+)\s*\}", g)
        if mn and mn.group(1) != base.group(1):
            return None
        sonuc[kod] = {"base": float(base.group(2)), "standardScaling": float(std.group(1)),
                      "paragonScaling": float(par.group(1)),
                      "minStat": float(mn.group(2)) if mn else None}
    return sonuc


def fikstur() -> tuple[str, int, str]:
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-omegatsu-315-") as d:
        ikili = pathlib.Path(d) / "probe"
        r = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library",
             str(MODEL), str(STUB), str(PROBE), "-o", str(ikili)],
            capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": dev}, timeout=600)
        if r.returncode != 0:
            return "DERLENMEDI", r.returncode, (r.stderr or r.stdout)[-2000:]
        k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        return "KOSTU", k.returncode, k.stdout + k.stderr


def main() -> int:
    for ad, p in (("taslak", MODEL), ("LFAViewModel", VM), ("künye", KUNYE), ("Forge", FORGE),
                  ("Anteroom", ANTEROOM), ("stub", STUB), ("fikstür", PROBE),
                  ("Server blueprint", BLUEPRINT), ("Server lfa.service", LFA_SERVICE),
                  ("Server lfa.redis", LFA_REDIS)):
        if not p.is_file():
            return vakum(f"{ad} dosyası yok: {p}")
    ihlal: list[str] = []

    # ── O1 · motor çapası ────────────────────────────────────────────────
    for yol, satir in MOTOR_CAPALARI:
        if satir not in yorumsuz(yol.read_text(encoding="utf-8")):
            ihlal.append(f"O1 motor satırı yok ({yol.name}): `{satir}` — motor değişti mi? "
                         "gösterim yeniden ölçülmeden yeşil olamaz")

    # ── O2 · Server aynası ───────────────────────────────────────────────
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    ios = {}
    for uye, tip in (("base", "Double"), ("standardScaling", "Double"),
                     ("paragonScaling", "Double"), ("minStat", "Double?")):
        t = swift_tablo(model, uye, tip)
        if t is None and uye == "minStat":
            t = {}   # taban tablosu yok = hiçbir taslakta taban yok (O2 Server'la kıyaslar)
        if t is None:
            return vakum(f"`var {uye}: {tip} {{…}}` çapası yok (LFAEquipment.swift)")
        ios[uye] = t
    if not ios["base"]:
        return vakum("taslak `base` tablosu boş")
    srv = server_tablo(BLUEPRINT.read_text(encoding="utf-8"))
    if srv is None:
        return vakum("Server `ITEM_BLUEPRINTS` beş kodu ayrıştırılamadı")
    for ad, kod in KODLAR.items():
        for alan in ("base", "standardScaling", "paragonScaling", "minStat"):
            i, s = ios[alan].get(ad), srv[kod][alan]
            if i != s:
                ihlal.append(f"O2 {kod}.{alan}: iOS {i} ≠ Server {s}")

    # ── O4 · tek kaynak ──────────────────────────────────────────────────
    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    mg = govde(vm, r"var\s+mugetsuMultiplier\s*:\s*Double\s*\{")
    if mg is None:
        return vakum("LFAViewModel `mugetsuMultiplier` çapası yok")
    if "ItemBlueprint.omegatsuMaster.computeStat(level: level)" not in mg or \
            re.search(r"level\s*\+\s*1|1\s*\+\s*level", mg):
        ihlal.append("O4 LFAViewModel `mugetsuMultiplier` taslağı (`computeStat`) okumuyor ya da kendi formülü var")
    kunye = yorumsuz(KUNYE.read_text(encoding="utf-8"))
    sy = govde(kunye, r"func\s+sayi\s*\(\s*level\s*:\s*Int\s*\)\s*->\s*Int\?\s*\{")
    if sy is None:
        return vakum("künye `KunyeEtkiDali.sayi(level:)` çapası yok")
    dallar = re.split(r"\n\s*case\s+", sy)
    omg = [d for d in dallar if re.match(r"[^:]*\.omegatsuMaster\b", d)]
    if len(omg) != 1:
        ihlal.append(f"O4 künye `sayi` içinde OMEGATSU dalı {len(omg)} kez (1 olmalı)")
    elif "computeStat(" not in omg[0]:
        ihlal.append("O4 künye OMEGATSU sayısını taslaktan (`computeStat`) okumuyor — kendi formülü "
                     "(`max(1, lvl)`) ikinci kaynak olur")
    forge = yorumsuz(FORGE.read_text(encoding="utf-8"))
    if "taslak.statDeltaMetni(from: preview.currentLevel" not in forge:
        ihlal.append("O4 Forge kazanç satırı `statDeltaMetni` okumuyor")
    if "kind.computeStat(level: $0.level ?? 0)" not in yorumsuz(ANTEROOM.read_text(encoding="utf-8")):
        ihlal.append("O4 Anteroom sırası `computeStat` okumuyor")

    # ── O3 · fikstür ─────────────────────────────────────────────────────
    asama, rc, cikti = fikstur()
    if asama == "DERLENMEDI":
        print(cikti)
        ihlal.append("O3 fikstür DERLENMEDİ (derlenmeyen kanıt kanıt değildir)")
    else:
        yesil, kirmizi = cikti.count("  ✓ "), cikti.count("  ✕ ")
        for s in cikti.splitlines():
            if s.startswith("  ✕ "):
                ihlal.append("O3 " + s.strip())
        if yesil + kirmizi < TABAN_IDDIA:
            return vakum(f"fikstür {yesil + kirmizi} iddia koştu (< {TABAN_IDDIA})")
        if rc != 0 and not kirmizi:
            ihlal.append(f"O3 fikstür rc={rc}")

    if ihlal:
        print(f"🔴 OMEGATSU GÖSTERİMİ ≠ MOTOR — {len(ihlal)} ihlal (KARAR 109):")
        for s in ihlal:
            print("   ✕ " + s)
        return 1
    print(f"✅ OMEGATSU gösterimi = motor max(1, L): Server motor çapası {len(MOTOR_CAPALARI)}/2 · "
          f"{len(KODLAR)} taslak Server blueprint ile birebir · fikstür {yesil} iddia "
          f"(L0=1 · L1=1 · L2=2) · LFAViewModel/künye/Forge/Anteroom tek kaynak")
    return 0


if __name__ == "__main__":
    sys.exit(main())
