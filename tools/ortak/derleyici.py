"""DERLEYİCİ DURUMU — "kod düşmedi, ALET YOK" ayrımı (hüküm 21.244 · 21.247).

🔴 NİYE VAR
Fikstür derleyen 20+ nöbet düştüğünde hep aynı cümleyi kuruyordu:

    🔴 fikstür DERLENMEDİ (derlenmeyen kanıt kanıt değildir)

Cümle DOĞRU ama SINIFI yanlış çağrıştırıyor. "Derlenmedi" İKİ bambaşka şey
olabilir ve ekranda ayırt edilemiyorlar:

    ① KOD düşmedi     → gerçek bir kusur, nöbetin bulduğu şey
    ② DERLEYİCİ YOK   → bir ölçüm değil bir ÖLÇEMEYİŞ

2026-09-15 bunu ÜÇ KEZ kanıtladı, üçü de aynı gün:
  · Xcode 27 lisansı onaylanmamıştı → `xcrun swiftc` "lisansı kabul
    etmediniz" dedi, 4 nöbet "fikstür DERLENMEDİ" diye kırmızı oldu ve
    kod o turdan beri DEĞİŞMEMİŞTİ.
  · Xcode 27 Metal araç zincirini ayırdı → `metal` diye 107 KB'lık bir
    KABUK kaldı; dosya VARDI, kendisi "ben yokum" diyordu.
  · Makinenin isim çözümleme katmanı kapandı → indirmeler de düştü.

Üçünde de doğru cümle "kod bozuk" değil "ölçemedim"di.

⚠ SINIF DEĞİŞİR, RENK DEĞİŞMEZ. Araç yoksa da nöbet KIRMIZI kalır —
  ölçülmemiş bir şey geçmiş sayılamaz. Değişen tek şey SEBEBİN ADI.

⚠ VARLIK ≠ ÇALIŞMA (hüküm 21.247). Bu modül `which swiftc` sormaz;
  derleyiciye GERÇEK bir kaynak verip ÇIKTI üretip üretmediğine bakar.
"""
from __future__ import annotations

import os
import subprocess
import tempfile
from pathlib import Path

__all__ = ["derleyici_hazir_mi", "on_kontrol", "teshis", "ARAC_YOK", "KOD_DUSTU"]

ARAC_YOK = "ARAÇ YOK"
KOD_DUSTU = "KOD DÜŞTÜ"

# Aracın YOKLUĞUNU bildiren imzalar — bunlar KOD kusuru değildir.
_ARAC_IMZALARI = (
    "you have not agreed to the xcode license",
    "requires xcode",
    "missing metal toolchain",
    "cannot execute tool",
    "unable to find utility",
    "no such file or directory: 'swiftc'",
    "xcode-select: error",
    "developer path does not exist",
    "sdk \"iphoneos\" cannot be located",
    "command line tools are not installed",
    "missing developer_dir path",  # 2026-09-15 mutasyonunda canlı görüldü
)

_ORNEK = "print(\"olcum\")\n"


def _kos(argv, girdi_yolu=None, sure=90):
    try:
        return subprocess.run(argv, capture_output=True, text=True, timeout=sure)
    except FileNotFoundError as e:
        return subprocess.CompletedProcess(argv, 127, "", f"unable to find utility: {e}")
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(argv, 124, "", "derleyici zaman aşımı")


def derleyici_hazir_mi(swiftc: str | None = None) -> tuple[bool, str]:
    """Derleyici GERÇEKTEN derliyor mu? (varlığına değil ÇIKTISINA bakar)

    Döner: (hazir_mi, sebep). `hazir_mi` False ise sebep insan cümlesidir.
    """
    with tempfile.TemporaryDirectory(prefix="chw-derleyici-") as d:
        kaynak = Path(d) / "olcum.swift"
        kaynak.write_text(_ORNEK, encoding="utf-8")
        hedef = Path(d) / "olcum.o"
        argv = ([swiftc] if swiftc else ["xcrun", "swiftc"]) + [
            "-typecheck", str(kaynak)
        ]
        c = _kos(argv)
        if c.returncode == 0:
            return True, "derleyici çalışıyor"
        # ÇIKTI ÜRETMEDİ — sebebi sınıflandır
        metin = ((c.stderr or "") + (c.stdout or "")).lower()
        for imza in _ARAC_IMZALARI:
            if imza in metin:
                ilk = (c.stderr or c.stdout or "").strip().splitlines()
                return False, (ilk[0] if ilk else imza)
        # Basit `print` bile derlenmiyorsa bu da bir ARAÇ arızasıdır:
        # bu kaynakta KOD kusuru olamaz.
        ilk = (c.stderr or c.stdout or "").strip().splitlines()
        return False, (ilk[-1] if ilk else f"exit {c.returncode}, çıktı yok")
        # NOT: burada `_ORNEK`in kendisi hatalı olamaz; hatalıysa bu modül
        # bozuktur ve o da bir ARAÇ arızasıdır — konunun kusuru değil.


def teshis(returncode: int, stderr: str = "", stdout: str = "") -> str:
    """Bir derleme düşüşünü sınıflandır: ARAÇ_YOK mu KOD_DUSTU mu?"""
    metin = ((stderr or "") + (stdout or "")).lower()
    for imza in _ARAC_IMZALARI:
        if imza in metin:
            return ARAC_YOK
    if returncode in (126, 127):
        return ARAC_YOK
    return KOD_DUSTU


def on_kontrol(nobet_adi: str, swiftc: str | None = None) -> int | None:
    """Nöbetin BAŞINDA çağrılır. Araç yoksa dürüst cümleyi basar ve 1 döner.

    Kullanım:
        from tools.ortak.derleyici import on_kontrol
        _k = on_kontrol("ANTEROOM KISA LİSTE")
        if _k is not None:
            return _k

    Araç varsa None döner ve nöbet normal akışına devam eder.
    ⚠ `CHW_DERLEYICI_ATLA=1` ile atlanabilir — yalnız bu modülün KENDİ
      sınavı için; nöbet koşumunda KULLANILMAZ.
    """
    if os.environ.get("CHW_DERLEYICI_ATLA") == "1":
        return None
    hazir, sebep = derleyici_hazir_mi(swiftc)
    if hazir:
        return None
    print(f"🔴 {nobet_adi} — ÖLÇÜLEMEDİ: ARAÇ YOK")
    print(f"   Derleyici çalışmıyor: {sebep}")
    print("   ⚠ Bu bir KOD kusuru DEĞİLDİR — kod hakkında hiçbir şey söylenmedi.")
    print("   ⚠ Kırmızı KALIR: ölçülmemiş bir şey geçmiş sayılamaz.")
    print("   Tipik sebepler: Xcode lisansı onaylanmamış · araç zinciri eksik ·")
    print("   xcode-select yanlış yolu gösteriyor.")
    return 1
