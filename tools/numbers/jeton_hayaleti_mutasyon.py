#!/usr/bin/env python3
"""
JETON HAYALETİ — mutasyon sınavı (2026-09-11)
  nöbet: tools/numbers/jeton_hayaleti_guard.py

  MJ1 · içeriğe UYDURMA bir jeton yazılır                  → Y1 kırmızı
  MJ2 · tarihî hayalet `textSecondary` geri konur           → Y1 kırmızı
  MJ3 · renk defteri yolu bozulur                           → Y2 kırmızı
  MJ4 · hareket sözlüğü yolu bozulur                        → Y2 kırmızı
  MJ5 · varlık kataloğu yolu bozulur                        → Y2 kırmızı
  MJ6 · çözülebilir ad taraması boşaltılır                  → Y2 kırmızı
  MJ7 · içerik kökü bozulur (tarama vakumu)                 → Y3 kırmızı
  MJ8 · nöbetçi listesi hayaleti yutacak kadar genişletilir  → Y5 kırmızı
  KONTROL · yasak adları ANAN bir YORUM eklenir              → yeşil

MJ3-MJ7 nöbetin KENDİ vakum kapılarını sınar: bir aracın BAŞARISIZLIĞI
başarısıyla aynı şekle sahip olabilir (exit 0 · boş liste · "hayalet 0").
Vakum kapısı olmayan bir nöbet, hiçbir şey okuyamadığı gün de yeşil yanar.

Yedek DİSKTE (`tools/numbers/.mutasyon-jeton-hayaleti/`) + SHA karşılaştırması.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parents[2]
NOBET = IOS / "tools/numbers/jeton_hayaleti_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-jeton-hayaleti"


def sunucu_koku():
    tabani = ortak_kok("kardes")
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        for p in sorted(wt.iterdir()):
            if (p / "src" / "content").is_dir():
                return p
    return tabani


ICERIK = sunucu_koku() / "src/content/duzen-defteri/duzen-defteri.icerik.ts"
DOSYALAR = [NOBET, ICERIK]


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    satirlar = (p.stdout + p.stderr).strip().splitlines()
    return p.returncode, (satirlar[1].strip() if len(satirlar) > 1 else (satirlar[0] if satirlar else ""))


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa yok: %r" % eski[:70]
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    if not ICERIK.is_file():
        print("🔴 sunucu içeriği bulunamadı: %s" % ICERIK)
        return 1
    YEDEK.mkdir(parents=True, exist_ok=True)
    orj = {}
    for p in DOSYALAR:
        o = YEDEK / (p.name + ".orijinal")
        shutil.copyfile(p, o)
        orj[p] = o
    ilk = {p: sha(p) for p in DOSYALAR}

    rc, sat = kos()
    print("M0 (temiz)%sexit=%s  %s" % (" " * 44, rc, sat[:74]))
    if rc != 0:
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)
        print("🔴 M0 yeşil değil — mutasyon koşulmaz.")
        return 1

    sonuc = []

    def geri():
        for p in DOSYALAR:
            shutil.copyfile(orj[p], p)

    def adim(ad, uygula, kirmizi=True):
        geri()
        uygula()
        rc, sat = kos()
        geri()
        ok = (rc != 0) == kirmizi
        print("%s %-54s exit=%s (beklenen %s)  %s"
              % ("✅" if ok else "🔴", ad, rc, "≠0" if kirmizi else "0", sat[:66]))
        sonuc.append(ok)

    adim("MJ1 · içeriğe uydurma jeton yazılır",
         lambda: degis(ICERIK, "token: 'notr'", "token: 'uydurmaJetonu9'"))
    adim("MJ2 · tarihî hayalet geri konur",
         lambda: degis(ICERIK, "token: 'notr'", "token: 'textSecondary'"))
    adim("MJ3 · renk defteri yolu bozulur",
         lambda: degis(NOBET, 'RENK = IOS / "CryptoHighway/Extensions&Enums/Color.swift"',
                       'RENK = IOS / "CryptoHighway/Extensions&Enums/Color_YOK.swift"'))
    adim("MJ4 · hareket sözlüğü yolu bozulur",
         lambda: degis(NOBET, 'HAREKET = IOS / "CryptoHighway/Extensions&Enums/RDLMotion.swift"',
                       'HAREKET = IOS / "CryptoHighway/Extensions&Enums/RDLMotion_YOK.swift"'))
    adim("MJ5 · varlık kataloğu yolu bozulur",
         lambda: degis(NOBET, 'VARLIK = IOS / "CryptoHighway/Assets.xcassets"',
                       'VARLIK = IOS / "CryptoHighway/Assets_YOK.xcassets"'))
    adim("MJ6 · çözülebilir tarama boşaltılır",
         lambda: degis(NOBET, 'for sp in (IOS / "CryptoHighway").rglob("*.swift"):',
                       'for sp in (IOS / "CryptoHighway_YOK").rglob("*.swift"):'))
    adim("MJ7 · içerik kökü bozulur (tarama vakumu)",
         lambda: degis(NOBET, 'IOS_ICERIK = IOS / "ContentPacks"',
                       'IOS_ICERIK = IOS / "ContentPacks_YOK"'))
    adim("MJ8 · nöbetçi listesi hayaleti yutar",
         lambda: (degis(ICERIK, "token: 'notr'", "token: 'uydurmaJetonu9'"),
                  degis(NOBET, 'NOBETCI = {"yok", "none", "null", ""}',
                        'NOBETCI = {"yok", "none", "null", "", "uydurmajetonu9"}')))
    adim("KONTROL · yasak adları ANAN yorum eklenir",
         lambda: degis(NOBET, "def main():",
                       "# textSecondary · uydurmaJetonu9 — bu satır bir YORUMDUR, jeton ilanı\n"
                       "# değil (yorum kodu taklit eder; kontrol).\ndef main():"),
         kirmizi=False)

    geri()
    rc, _ = kos()
    ayni = all(sha(p) == ilk[p] for p in DOSYALAR)
    print("\nGERİ → M0 exit=%s · iki dosya bire bir: %s" % (rc, ayni))
    return 0 if all(sonuc) and rc == 0 and ayni else 1


# ⚠ KEŞİF DESENİ TAŞIMAZ: `sys.exit(main())` tek parça yazılırsa `tools/nobetler.sh`
# bu betiği NÖBET sanır ve paralel suitte kaynak ağacını oyar.
# Elle koşum:  python3 tools/numbers/jeton_hayaleti_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
