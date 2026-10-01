"""SUNUCU KÖKÜ — iOS nöbetlerinin sunucu deposunu TEK kapıdan bulması.
(2026-10-01, iOS-KOPRU-18)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Paralel bir Server dalgasına karşı süit `SK_SUNUCU_WORKTREE=<kardeş klasör>`
(+ `CHW_SERVER=<tam yol>`) ile koşulur. Ama nöbetlerin bir kısmı sunucuyu
SABİT yoldan okuyordu — `~/Documents/CryptoH1/CryptoHighwayServer` ya da
`<kök>/CryptoH1/CryptoHighwayServer`; ikisi de ana `Server/`e symlink
(`sunucu_koprusu.sh`). O nöbetlerin yeşili hedef dalganın değil ANA sunucunun
yeşiliydi: "Server-dalga-s2'ye karşı yeşil" cümlesi onlar için ölçüm değildi
(ORKESTRA.md › Tuzaklar, 10-01 dalga4). Bu modül yolu tek yere toplar;
nöbet sabit yolu kendisi yazmaz (`sunucu_koku_guard.py` grep'le bekler).

═══ KURAL ════════════════════════════════════════════════════════════════════
  · `SK_SUNUCU_WORKTREE=<kardeş klasör ADI>` → `sunucu_koprusu.sh --yol` çözer
    (köprünün kuralı tek kaynak: yol ayırıcısı reddedilir, hedef git kopyası
    olmalı).
  · `CHW_SERVER=<tam yol>` → o dizin.
  · İkisi birden verilip FARKLI yeri gösteriyorsa → ÖLÇÜLEMEDİ (çıkış 2).
  · Değişken verilmiş ama çözülmüyorsa → ÖLÇÜLEMEDİ (çıkış 2). Sessizce ana
    Server'a DÖNMEZ: "bakamadım" ile "temiz" aynı şekle giremez.
  · Hiçbiri yoksa → bugünkü varsayılan, YOLU YOLUNA (davranış değişmez):
        "ev"     → ~/Documents/CryptoH1/CryptoHighwayServer
        "kardes" → <iOS kökü>/../CryptoH1/CryptoHighwayServer
        "kok"    → <iOS kökü>/../CryptoHighwayServer
  · Süreç başına BİR kez tek satır basılır:  `ⓘ kök <klasör> · <kaynak>` — STDERR'e:
    nöbetin stdout'u (ilk satırı mutasyon sınavlarında ve vakum sınavında
    hüküm olarak okunur) değişmez; süit `2>&1` ile ikisini de görür.

Kullanım (nöbetin başında):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
    from sunucu_kok import ortak_kok, ortak_adaylar
    SUNUCU = ortak_kok("ev")
    SUNUCU_ADAYLARI = ortak_adaylar("kardes", "kok")
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KOPRU = Path(__file__).resolve().parent / "sunucu_koprusu.sh"

VARSAYILAN = {
    "ev": Path.home() / "Documents" / "CryptoH1" / "CryptoHighwayServer",
    "kardes": IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer",
    "kok": IOS_KOK.parent / "CryptoHighwayServer",
}

_cozum: tuple[Path, str] | None = None
_basildi = False


def _olculemedi(neden: str) -> None:
    print(f"🔴 SUNUCU KÖKÜ ÇÖZÜLEMEDİ: {neden} — ölçülemedi, temiz DEĞİL", flush=True)
    sys.exit(2)


def ortam_koku() -> tuple[Path, str] | None:
    """Ortam değişkeniyle verilen kök (yoksa None). Bir kez çözülür."""
    global _cozum
    if _cozum is not None:
        return _cozum
    wt = os.environ.get("SK_SUNUCU_WORKTREE", "")
    chw = os.environ.get("CHW_SERVER", "")
    if not wt and not chw:
        return None
    yol_wt = yol_chw = None
    if wt:
        r = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True)
        cikti = r.stdout.strip()
        if r.returncode != 0 or not cikti:
            _olculemedi(f"SK_SUNUCU_WORKTREE={wt} köprüden çözülmedi ({r.stderr.strip() or 'çıktı yok'})")
        yol_wt = Path(cikti)
    if chw:
        yol_chw = Path(chw).expanduser()
        if not yol_chw.is_dir():
            _olculemedi(f"CHW_SERVER={chw} bir dizin değil")
    if yol_wt and yol_chw and yol_wt.resolve() != yol_chw.resolve():
        _olculemedi(f"iki değişken iki ayrı kök gösteriyor: SK_SUNUCU_WORKTREE → {yol_wt} · CHW_SERVER → {yol_chw}")
    kaynak = "+".join(a for a, v in (("SK_SUNUCU_WORKTREE", wt), ("CHW_SERVER", chw)) if v)
    _cozum = (yol_wt or yol_chw, kaynak)
    return _cozum


def _goster(p: Path) -> str:
    ev = str(Path.home())
    s = str(p)
    return "~" + s[len(ev):] if s.startswith(ev + os.sep) else s


def _bas(kok: Path, kaynak: str) -> None:
    global _basildi
    if _basildi:
        return
    _basildi = True
    gercek = Path(os.path.realpath(kok))
    durum = "" if gercek.is_dir() else " (YOK)"
    print(f"ⓘ kök {gercek.name}{durum} · {kaynak}", file=sys.stderr, flush=True)


def ortak_kok(bicim: str = "ev") -> Path:
    """Nöbetin okuyacağı sunucu kökü: ortam değişkeni varsa o, yoksa `bicim` varsayılanı."""
    o = ortam_koku()
    if o:
        _bas(*o)
        return o[0]
    p = VARSAYILAN[bicim]
    _bas(p, f"varsayılan {_goster(p)}")
    return p


def ortak_adaylar(*bicimler: str) -> list[Path]:
    """Aday listesi taşıyan nöbetler için: ortam değişkeni varsa YALNIZ o kök
    (geri düşüş yok), yoksa varsayılanlar verilen sırayla."""
    o = ortam_koku()
    if o:
        _bas(*o)
        return [o[0]]
    adaylar = [VARSAYILAN[b] for b in (bicimler or ("ev",))]
    ilk = next((a for a in adaylar if a.is_dir()), adaylar[0])
    _bas(ilk, "varsayılan " + " | ".join(_goster(a) for a in adaylar))
    return adaylar
