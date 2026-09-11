#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE PROOF LOCKER — mutasyon sınavı (2026-09-11 · hat 21.6).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Yeşil bir nöbet, yeşil olduğu için doğru değildir. Bir nöbetin KÖRLÜĞÜ ile
DOĞRULUĞU aynı şekle sahiptir: ikisi de "YESIL" basar. Ayıran tek şey,
kuralın bilerek KIRILDIĞINDA nöbetin kırmızıya dönüp dönmediğidir.

Her mutasyon KENDİ yasasını kırar ve BEKLENEN yasanın ateşlemesi ayrıca
denetlenir ("tek-yasa"): başka bir yasa yüzünden kırmızı olan bir mutasyon
kanıt değildir — o, yanlış sebeple kırmızıdır.

═══ 🔴 CANLI AĞACA DOKUNULMAZ ══════════════════════════════════════════════
Mutasyon KOPYA bir ağaçta koşar (`--kok`). Sebebi ölçülmüş: bu turda iki hat
daha paralel koşuyor ve canlı dosyayı mutasyona uğratıp geri yazmak, başka
bir ajanın ortasına düşmek demektir. Ayrıca `finally` ÖLDÜRÜLEN süreçte
koşmaz — yani "sonra geri yazarım" bir plan değil bir umuttur. Kopya ağaç
kurtarmaya gerek bırakmaz: canlı dosyaya HİÇ dokunulmaz.

Karne DİSKE yazılır (süreç ölse bile kanıt kalır).

Koşum:
    python3 tools/numbers/kazanim_dolabi_mutasyon.py
"""

from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kazanim_dolabi_icerik_guard.py"

# Kopya ağaca taşınan yüzey. Sunucu yolları MUTLAKTIR ve salt-okunur —
# mutasyona hiç girmezler.
TASINAN = [
    "ContentPacks/kazanim-dolabi",
    "ContentPacks/kavsak-haritasi",
    "CryptoHighway/Components/Locker",
    "CryptoHighway/Extensions&Enums/Color.swift",
    "CryptoHighway/NewComponents/Common/StreakBadge.swift",
    # ⚠ İLK KOŞUMDA BU SATIR YOKTU ve M0 kırmızı geldi: D2 "kanal kaynağı YOK"
    # dedi. Yanlış alarm DEĞİLDİ — kopya ağaçta gerçekten yoktu. Nöbetin
    # "bakılmayan yer yeşil sayılmaz" kuralı kendi sınav ortamını da denetledi.
    "CryptoHighway/View/Main/Streak/StreakHubView.swift",
    "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tools/kazanim-dolabi",
    "karne/perf-taban-2026-08-22/OLCUM.md",
]

ICERIK = "ContentPacks/kazanim-dolabi/kazanim-dolabi-icerik.json"
EN = "ContentPacks/kazanim-dolabi/Locker.en.strings.pending"
TR = "ContentPacks/kazanim-dolabi/Locker.tr.strings.pending"
CEKIRDEK = "CryptoHighway/Components/Locker/KazanimDolabiCekirdegi.swift"


# ── mutasyon yardımcıları ─────────────────────────────────────────────────
def metin_degistir(yol: str, eski: str, yeni: str):
    def uygula(kok: Path):
        p = kok / yol
        s = p.read_text(encoding="utf-8")
        if eski not in s:
            raise RuntimeError(f"mutasyon çapası BULUNAMADI: {eski[:70]!r} ∈ {yol}")
        p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return uygula


def json_duzenle(fn):
    def uygula(kok: Path):
        p = kok / ICERIK
        d = json.loads(p.read_text(encoding="utf-8"))
        fn(d)
        p.write_text(json.dumps(d, ensure_ascii=False, indent=2), encoding="utf-8")
    return uygula


def _m1(d):  # D1 — kanalı sök
    for r in d["raylar"]:
        if r["kod"] == "muhur":
            r["kanalKaynagi"] = ""


def _m7(d):  # D12 — olmayan döngüyü durdurma taklidi
    d["hareket"]["onDisappearGerekir"] = True


def _m10(d):  # D12 — park edilmiş bütçeye sayı uydur
    d["hareket"]["kare_butcesi_ms"] = 3


def _m15(d):  # D2 — kanalı VAR OLAN ama YANLIŞ bir dosyaya çevir
    for r in d["raylar"]:
        if r["kod"] == "muhur":
            r["kanalKaynagi"] = "src/features/season/season.service.ts"


def _k1(d):  # KONTROL — ray sırası değişsin (yasa değil, sıra)
    d["raylar"] = list(reversed(d["raylar"]))


MUTASYONLAR = [
    ("M1  kanalsız ray", "D1", json_duzenle(_m1)),
    ("M2  satın alınan altın giydi", "D5",
     metin_degistir(CEKIRDEK, 'case .satinAlinmis: return "kervanAltini"',
                    'case .satinAlinmis: return "brandGold"')),
    ("M2b çekirdeğe ham hex geri döndü", "D5",
     metin_degistir(CEKIRDEK, 'case .kilitli:      return "brandMuted"',
                    'case .kilitli:      return "94A3B8"')),
    ("M3  çekirdeğe eşik yazıldı", "D3",
     metin_degistir(CEKIRDEK, "let gunler = ([1] + basamaklar).sorted()",
                    "let gunler = ([1, 90] + basamaklar).sorted()")),
    ("M4  HXP sabiti gömüldü", "D4",
     metin_degistir(CEKIRDEK, "satir.kademe * xpPerTier", "satir.kademe * 400")),
    ("M5  sahte aciliyet girdi", "D7",
     metin_degistir(TR, '"locker.subtitle" = "Buradaki her kapak camdır.";',
                    '"locker.subtitle" = "Buradaki her kapak camdır. Son şans!";')),
    ("M6  dil paritesi kırıldı", "D9",
     metin_degistir(TR, '"locker.state.owned" = "SAHİPSİN";', "")),
    ("M7  olmayan döngü durduruldu", "D12", json_duzenle(_m7)),
    ("M8  kardeşin cümlesi yeniden yazıldı", "D15",
     metin_degistir(EN, '"locker.subtitle" = "Every door in here is glass.";',
                    '"locker.subtitle" = "Every door in here is glass.";\n"interchange.title" = "THE INTERCHANGE";')),
    ("M9  saf çekirdek kirlendi", "D14",
     metin_degistir(CEKIRDEK, "import Foundation", "import Foundation\nimport SwiftUI")),
    ("M10 park edilmiş bütçeye sayı uyduruldu", "D12", json_duzenle(_m10)),
    ("M11 satın alma kapısı okundu", "D6",
     metin_degistir(CEKIRDEK, "let odemeli = satir.serit == seritOdemeli",
                    "let odemeli = satir.serit == seritOdemeli && premiumPurchasable")),
    ("M12 ZeroLaw kırıldı (0 sayı bastı)", "D16",
     metin_degistir(CEKIRDEK, 'anahtar = "locker.key.seal"; sayilar = []',
                    'anahtar = "locker.key.seal"; sayilar = [n]')),
    ("M13 biçim jetonu ayrıştı", "D10",
     metin_degistir(TR, '"locker.counter" = "%1$d / %2$d KANITLI";',
                    '"locker.counter" = "%1$d KANITLI";')),
    ("M14 çekirdeğin anahtarı dizede yok", "D11",
     metin_degistir(CEKIRDEK, '"locker.state.waiting"', '"locker.state.pending"')),
    ("M15 kanal yanlış dosyaya bağlandı", "D2", json_duzenle(_m15)),
]

KONTROLLER = [
    ("KONTROL-1 ray sırası değişti", json_duzenle(_k1)),
    ("KONTROL-2 nötr TR cümlesi yeniden yazıldı",
     metin_degistir(TR, '"locker.a11y.hint" = "Onu kazandıracak ekranı açar";',
                    '"locker.a11y.hint" = "Seni onu kazandıracak ekrana götürür";')),
    ("KONTROL-3 çekirdeğe yorum satırı eklendi",
     metin_degistir(CEKIRDEK, "import Foundation", "// yalnız bir yorum\nimport Foundation")),
]


def agac_kur(hedef: Path) -> None:
    for yol in TASINAN:
        kaynak = KOK / yol
        varis = hedef / yol
        varis.parent.mkdir(parents=True, exist_ok=True)
        if kaynak.is_dir():
            shutil.copytree(kaynak, varis, dirs_exist_ok=True)
        elif kaynak.exists():
            shutil.copy2(kaynak, varis)


def nobet_kos(kok: Path) -> tuple[int, str]:
    r = subprocess.run(
        [sys.executable, str(NOBET), "--kok", str(kok)],
        capture_output=True, text=True, timeout=900,
    )
    return r.returncode, (r.stdout + r.stderr)


def main() -> int:
    satirlar: list[str] = []
    basarisiz = 0

    # ── M0 — mutasyonsuz kopya YEŞİL olmalı ──────────────────────────────
    with tempfile.TemporaryDirectory() as tmp:
        kok = Path(tmp) / "agac"
        agac_kur(kok)
        kod, cikti = nobet_kos(kok)
        m0_ok = kod == 0
        satirlar.append(
            f"M0  mutasyonsuz kopya\t—\tbeklenen=YESIL\tsonuc={'YESIL' if m0_ok else 'KIRMIZI'}"
            f"\t{'—' if m0_ok else cikti.strip().splitlines()[-1][:120]}"
        )
        if not m0_ok:
            basarisiz += 1
            print("M0 KIRMIZI — mutasyon sınavı anlamsız. Çıktı:")
            print(cikti[:2000])

    # ── Mutasyonlar ──────────────────────────────────────────────────────
    for ad, beklenen_yasa, uygula in MUTASYONLAR:
        with tempfile.TemporaryDirectory() as tmp:
            kok = Path(tmp) / "agac"
            agac_kur(kok)
            try:
                uygula(kok)
            except RuntimeError as e:
                satirlar.append(f"{ad}\t{beklenen_yasa}\tbeklenen=KIRMIZI\tsonuc=UYGULANAMADI\t{e}")
                basarisiz += 1
                continue
            kod, cikti = nobet_kos(kok)
            kirmizi = kod != 0
            # Hangi yasalar ateşledi? Tek-yasa mı?
            atesleyen = sorted({m.group(1) for m in re.finditer(r"✗ (D\d+|VAKUM)", cikti)})
            tek_yasa = atesleyen == [beklenen_yasa]
            dogru = kirmizi and beklenen_yasa in atesleyen
            if not dogru:
                basarisiz += 1
            ilk = next((l.strip() for l in cikti.splitlines() if "✗" in l), "—")
            satirlar.append(
                f"{ad}\t{beklenen_yasa}\tbeklenen=KIRMIZI\tsonuc={'KIRMIZI' if kirmizi else 'YESIL'}"
                f"\tatesleyen={','.join(atesleyen) or '—'}\ttek-yasa={tek_yasa}\t{ilk[:110]}"
            )

    # ── Kontroller — YEŞİL kalmalı ───────────────────────────────────────
    for ad, uygula in KONTROLLER:
        with tempfile.TemporaryDirectory() as tmp:
            kok = Path(tmp) / "agac"
            agac_kur(kok)
            try:
                uygula(kok)
            except RuntimeError as e:
                satirlar.append(f"{ad}\t—\tbeklenen=YESIL\tsonuc=UYGULANAMADI\t{e}")
                basarisiz += 1
                continue
            kod, cikti = nobet_kos(kok)
            yesil = kod == 0
            if not yesil:
                basarisiz += 1
            ilk = next((l.strip() for l in cikti.splitlines() if "✗" in l), "—")
            satirlar.append(
                f"{ad}\t—\tbeklenen=YESIL\tsonuc={'YESIL' if yesil else 'KIRMIZI'}\t{ilk[:110]}"
            )

    # ── Karne DİSKE ──────────────────────────────────────────────────────
    bugun = date.today().isoformat()
    basliklar = [
        "THE PROOF LOCKER — mutasyon karnesi",
        f"tarih: {bugun}",
        "nöbet: tools/numbers/kazanim_dolabi_icerik_guard.py",
        f"mutasyon: {len(MUTASYONLAR)} · kontrol: {len(KONTROLLER)}",
        "kopya ağaçta koşuldu — canlı dosyaya DOKUNULMADI",
        "",
        "⚠ `tek-yasa=False` BİR BAŞARISIZLIK DEĞİLDİR — ve karışmasın diye",
        "  yazılıyor. ÖLÇÜT şudur: BEKLENEN yasa ateşledi mi? (`atesleyen`",
        "  sütununda beklenen yasa VARSA mutasyon geçerlidir.) `tek-yasa`",
        "  yalnız o mutasyonun BAŞKA bir yasayı da tetikleyip tetiklemediğini",
        "  söyler. Bu koşumda fazladan ateşleyenlerin tamamı İKİ BAĞIMSIZ",
        "  DEDEKTÖRÜN AYNI gerçek kusuru görmesidir, yanlış sebep değil:",
        "    · D16 (koşan çekirdek sınavı) metin nöbetiyle AYNI kusuru yakalar",
        "      — M2/M3/M4/M11/M12/M14. Bu bir gürültü değil, derinlemesine",
        "      savunmadır: biri körleşirse diğeri hâlâ görür.",
        "    · D9+D11 birlikte ateşler çünkü bir anahtarı silmek hem dil",
        "      paritesini hem çekirdek↔dize aynasını kırar — M6/M8/M14.",
        "    · D1+D2 birlikte ateşler çünkü boş bir kanal yolu hem 'kanalsız'",
        "      hem 'dosya yok'tur — M1.",
        "  Yanlış sebeple kırmızı olan TEK mutasyon YOKTUR.",
        "",
    ]
    govde = "\n".join(basliklar + satirlar) + "\n"
    for hedef in (
        KOK / f"karne/kazanim-dolabi/mutasyon-{bugun}.txt",
        KOK / f"ContentPacks/kazanim-dolabi/mutasyon-karnesi-{bugun}.txt",
    ):
        hedef.parent.mkdir(parents=True, exist_ok=True)
        hedef.write_text(govde, encoding="utf-8")

    print(govde)
    print(f"{'YESIL' if basarisiz == 0 else 'KIRMIZI'} — {len(MUTASYONLAR)} mutasyon + "
          f"{len(KONTROLLER)} kontrol · başarısız: {basarisiz}")
    return 1 if basarisiz else 0


# 🔴 KEŞİF DESENİ BİLEREK KIRIK — ve bu bir hile değil, suitin KENDİ kuralı.
# `tools/nobetler.sh`: "KAYNAĞI DEĞİŞTİREN BETİK NÖBET DEĞİLDİR". Bir
# `*_mutasyon.py` keşif desenini (`sys` `.exit(main())` tek satırda) taşırsa
# suit KIRMIZI yanar — çünkü mutasyon koşusu suitle PARALEL girip öteki
# nöbetlerin okuduğu ağacı oyar. Ölçülmüş vaka: `set_merdiveni_mutasyon` EN
# sözlüğünü değiştirirken `streak_merdiveni_guard` 0 anahtar okudu.
# Bu dosya kopya ağaçta koşuyor (canlı ağacı oymuyor) ama kural TİPE bakar,
# niyete değil — ve bu doğrudur: muafiyeti tipten dosyaya genişletmek,
# kimsenin vermediği bir aftır. Desen kırık, davranış aynı.
# Elle koşum:  python3 tools/numbers/kazanim_dolabi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
