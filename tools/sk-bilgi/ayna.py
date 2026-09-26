#!/usr/bin/env python3
"""
SK BİLGİ AYNASI — 191 EN bilgi sayfası Server'dan uygulamanın içine (M1-B3)

═══ NİYE AYNA, NİYE KOPYA ════════════════════════════════════════════════════
Kararı Reader verdi (2026-09-22, K1=A): ⓘ sayfaları uygulamanın İÇİNDE durur
ve ağsız okunur. İki seçenek elendi ve sebepleri ölçüldü: Swift'e çevirmek
(191 × 8 alan) M1-B2'de ölçülen tip denetleyicisi riskini büyütür; sunucudan
çekmek ⓘ'yi internete borçlandırır — oysa ⓘ bir AÇIKLAMADIR, canlı veri değil.

Kopya iki yönde de tehlikelidir ve bu betik iki yönü de ölçer:
  · kaynak değişip kopya kalırsa → uygulama BAYAT metin gösterir,
  · kopya elle düzeltilip kaynağa işlenmezse → iki gerçek doğar.
Bu yüzden ayna bir DOSYA LİSTESİ değil, ÖZET (sha256) listesidir.

═══ İKİ CİNS DOSYA, VE AYRIMI YAZILI ════════════════════════════════════════
  · AYNALI  : prototipten üretilen 34 grup (`Server/src/content/sk/info`).
              Kaynağı Server'dır; burada ELLE DÜZENLENMEZ.
  · YERLİ   : `kabuk.*.json` — M0'da doğan, prototipte KARŞILIĞI OLMAYAN
              sayfalar (ray pilleri). Kaynağı burasıdır.
YERLİ dosyalar Server'a KONMADI ve sebebi ölçüldü: `cikar.mjs` katalog
klasörünü kendi çıktısıyla yeniden yazıyor (index.json dahil), ve
`sk_tr_parite_guard` her EN dosyasına bir TR eşi arıyor. Prototipten
gelmeyen bir dosya o iki aracı kırar. Karar kendi kaynağının yanında durur.

Kullanım:
  python3 tools/sk-bilgi/ayna.py --yaz        # Server'dan kopyalar, manifest yazar
  python3 tools/sk-bilgi/ayna.py --denetle    # yazmaz; fark varsa çıkış 1
"""
from __future__ import annotations

import hashlib
import json
import shutil
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik"
MANIFEST = HEDEF / "AYNA.json"
KOPRU = KOK / "tools" / "ortak" / "sunucu_koprusu.sh"


def sunucu_koku() -> Path:
    """Sunucu deposunun kökü — köprünün `--yol` kipi (tek kural, tek yer):
    paralel sunucu dalında `SK_SUNUCU_WORKTREE=<kardeş klasör>`; yoksa `Server`.
    (2026-09-26: `Server` sabitti; `Server-m1c`deki içerik düzeltmesi aynaya
    alınamıyor, nöbet ana klasöre bakıyordu.) Köprü düşerse eski sabit."""
    import subprocess
    if KOPRU.is_file():
        r = subprocess.run(["bash", str(KOPRU), "--yol"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip():
            return Path(r.stdout.strip())
    return KOK.parent / "Server"


KAYNAK = sunucu_koku() / "src" / "content" / "sk" / "info"

YERLI_ONEK = "kabuk."
EN_AZ_SAYFA = 150          # katalog bir turda yarılanırsa nöbet görsün


def ozet(yol: Path) -> str:
    return hashlib.sha256(yol.read_bytes()).hexdigest()


def kaynak_dosyalari() -> list[Path]:
    return sorted(p for p in KAYNAK.glob("*.icerik.json"))


def sayfa_say(yol: Path) -> int:
    return len(json.loads(yol.read_text(encoding="utf-8")).get("sayfalar", {}))


def olculemedi(m: str) -> int:
    print(f"🔴 ÖLÇÜLEMEDİ: {m}")
    return 2


def yaz() -> int:
    if not KAYNAK.is_dir():
        return olculemedi(f"kaynak katalog yok: {KAYNAK}")
    HEDEF.mkdir(parents=True, exist_ok=True)
    dosyalar = kaynak_dosyalari()
    if not dosyalar:
        return olculemedi("kaynak katalogda tek dosya yok")

    aynali = {}
    toplam = 0
    for src in dosyalar:
        shutil.copyfile(src, HEDEF / src.name)
        aynali[src.name] = ozet(src)
        toplam += sayfa_say(src)

    yerli = {}
    for p in sorted(HEDEF.glob(f"{YERLI_ONEK}*.json")):
        yerli[p.name] = ozet(p)
        toplam += sayfa_say(p)

    MANIFEST.write_text(
        json.dumps(
            {
                "ne": "SK bilgi kataloğunun uygulama içi aynası (M1-B3, K1=A)",
                "kaynak": "Server/src/content/sk/info",
                "aynali": aynali,
                "yerli": yerli,
                "sayfa": toplam,
                "dil": "en",
            },
            ensure_ascii=False,
            indent=1,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"✅ ayna yazıldı: {len(aynali)} aynalı + {len(yerli)} yerli dosya · {toplam} sayfa")
    return 0


def denetle() -> int:
    if not MANIFEST.is_file():
        return olculemedi(f"manifest yok: {MANIFEST}")
    if not KAYNAK.is_dir():
        return olculemedi(f"kaynak katalog yok: {KAYNAK}")

    man = json.loads(MANIFEST.read_text(encoding="utf-8"))
    aynali = man.get("aynali", {})
    yerli = man.get("yerli", {})
    hatalar: list[str] = []

    kaynaklar = {p.name: p for p in kaynak_dosyalari()}
    for ad in sorted(set(aynali) | set(kaynaklar)):
        if ad not in kaynaklar:
            hatalar.append(f"kaynakta YOK, aynada var: {ad}")
            continue
        if ad not in aynali:
            hatalar.append(f"kaynakta var, aynaya ALINMAMIŞ: {ad}")
            continue
        kopya = HEDEF / ad
        if not kopya.is_file():
            hatalar.append(f"kopya dosya kayıp: {ad}")
            continue
        k_ozet = ozet(kaynaklar[ad])
        if k_ozet != aynali[ad]:
            hatalar.append(f"KAYNAK DEĞİŞMİŞ, ayna bayat: {ad}")
        if ozet(kopya) != aynali[ad]:
            hatalar.append(f"KOPYA ELLE DEĞİŞMİŞ (ayna kaynağın kopyasıdır): {ad}")

    for ad, beklenen in sorted(yerli.items()):
        p = HEDEF / ad
        if not p.is_file():
            hatalar.append(f"yerli dosya kayıp: {ad}")
        elif ozet(p) != beklenen:
            hatalar.append(f"yerli dosya değişmiş, manifest tazelenmemiş: {ad}")

    diskteki_yerli = {p.name for p in HEDEF.glob(f"{YERLI_ONEK}*.json")}
    for ad in sorted(diskteki_yerli - set(yerli)):
        hatalar.append(f"yerli dosya manifeste YAZILMAMIŞ: {ad}")

    toplam = 0
    for ad in list(aynali) + list(yerli):
        p = HEDEF / ad
        if p.is_file():
            toplam += sayfa_say(p)
    if toplam < EN_AZ_SAYFA:
        hatalar.append(f"katalog küçülmüş: {toplam} sayfa (< {EN_AZ_SAYFA})")

    if hatalar:
        print("🔴 AYNA BOZUK")
        for h in hatalar:
            print(f"   · {h}")
        return 1
    print(f"✅ ayna taze: {len(aynali)} aynalı + {len(yerli)} yerli · {toplam} sayfa")
    return 0


if __name__ == "__main__":
    if "--yaz" in sys.argv:
        sys.exit(yaz())
    sys.exit(denetle())
