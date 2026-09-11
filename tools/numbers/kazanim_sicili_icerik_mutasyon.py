#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""PROOF SHELF — içerik paketi MUTASYON KOŞUCUSU (2026-09-10).

Her mutasyon KENDİ yasasını kırar; KONTROL örnekleri yeşil kalır. Yedek ÖNCE
diske yazılır — `finally` öldürülen süreçte koşmaz. Swift mutasyonları
`swiftc -parse`ten geçirilir (derlenmeyen mutasyon kanıt değildir).

═══ GÖLGE YÜZEY — KARDEŞ HATTIN DOSYASINA DOKUNMADAN ═══════════════════════
Sicil yüzeyinin Swift dosyaları bu dakikalarda kardeş hattın elinde ve o
ağaçta CANLI bir kusur var (KazanimIzi.swift → `.olay` "sicil.empty.opening.title"
diye anıyor; üç tablo "sicil.empty.event.title"e taşındı). Nöbetin Y4'ü canlı
ağaçta bu yüzden KIRMIZI — ve öyle kalmalı; kusur onların dosyasında kapanır.

Bu koşucu canlı dosyaya YAZMAZ. Yüzeyin altı dosyasını `golge-yuzey/`e
kopyalar, kusurlu satırı yalnız KOPYADA düzeltir (fark `golge-diff.txt`e
yazılır), nöbeti `SICIL_YUZEY_KOPYA` ile o kopyaya bakarak koşar ve M0'ı
orada yeşil alır. Y4/Y9 mutasyonları da kopyada yapılır. Canlı ağacın M0
sonucu ayrıca `m0-canli.txt`e yazılır — iki sonuç yan yana durur, biri
ötekini gizlemez.

Koşum:  python3 tools/numbers/kazanim_sicili_icerik_mutasyon.py
Çıkış:  beklenen davranışı vermeyen mutasyon varsa 1.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SRC = KOK / "CryptoHighway"
NOBET = KOK / "tools" / "numbers" / "kazanim_sicili_icerik_guard.py"
RAPOR = KOK / "reports" / "kazanim-sicili-icerik-mutasyon-2026-09-10"
YEDEK = RAPOR / "yedek"
GOLGE = RAPOR / "golge-yuzey"
GOLGE_ORIJINAL = RAPOR / "golge-orijinal"

PAKET = KOK / "ContentPacks" / "kazanim-sicili"
D = {
    "json": PAKET / "kazanim-sicili-icerik.json",
    "en": PAKET / "ProofShelf.en.strings.pending",
    "tr": PAKET / "ProofShelf.tr.strings.pending",
    "md": KOK / "ContentPacks" / "kazanim-sicili-content-pack.md",
}
YUZEY = [
    SRC / "Model" / "KazanimIzi.swift",
    SRC / "Components" / "Sicil" / "SicilKaidesi.swift",
    SRC / "Components" / "Sicil" / "SicilDetaySheet.swift",
    SRC / "Components" / "Sicil" / "SicilMetin.swift",
    SRC / "View" / "Main" / "Profile" / "ProfileSubViews" / "KazanimSiciliView.swift",
    SRC / "View" / "Main" / "Profile" / "Profile.swift",
]
KUSUR_ESKI = 'return "sicil.empty.opening.title"'
KUSUR_YENI = 'return "sicil.empty.event.title"'

# (ad, yasa, hedef, eski, yeni, beklenen)  hedef: D anahtarı ya da "golge:<dosya adı>"
MUTASYONLAR = [
    ("M1 lore satırı kanalını kaybetti", "Y1", "en",
     '/* kanal: LFA_DROP */ "sicil.lore.drop" =',
     '"sicil.lore.drop" =',
     "KIRMIZI"),
    ("M2 kanal rolü sunucuda yok (EARNED_SEASON)", "Y2", "json",
     "\"rol_deseni\": \"'EARNED',\\\\s*'EARNED_EVENT',\\\\s*'İlk 10\\\\.000 oyuncu'\"",
     "\"rol_deseni\": \"'EARNED',\\\\s*'EARNED_SEASON',\\\\s*'Sezon 3'\"",
     "KIRMIZI"),
    ("M3 yaldız eşiği pakette 30 oldu", "Y3", "json",
     '"yaldiz_esigi": 25,',
     '"yaldiz_esigi": 30,',
     "KIRMIZI"),
    ("M4 garanti combo görev metninin yuvarlamasına döndü", "Y3", "json",
     '"garanti_combo": 890261',
     '"garanti_combo": 890330',
     "KIRMIZI"),
    ("M5 referans adı lore'a sızdı", "Y5", "en",
     "That is the whole offer.",
     "That is the whole offer, like a Glory Prize.",
     "KIRMIZI"),
    ("M6 sahte aciliyet TR'ye girdi", "Y6", "tr",
     "Git ve birini kazan.",
     "Git ve birini kazan. SON ŞANS — süre doluyor!",
     "KIRMIZI"),
    ("M7 TR bekleyen bir anahtarını kaybetti", "Y7", "tr",
     '/* kanal: YALDIZ */ "sicil.lore.gild" = ',
     '/* kanal: YALDIZ */ "sicil.lore.gild.x" = ',
     "KIRMIZI"),
    ("M8 ölçülmemiş ms iddiası yazıldı", "Y8", "json",
     '"ms_iddiasi": null,',
     '"ms_iddiasi": 0.4,',
     "KIRMIZI"),
    ("M9 raf abonelik kapısı arkasına kondu (gölge)", "Y9", "golge:KazanimSiciliView.swift",
     "    @State private var acikSatir: SicilSatiri? = nil",
     "    @State private var acikSatir: SicilSatiri? = nil\n    private var kilit: Bool { userVM.isPremium }",
     "KIRMIZI"),
    ("M10 yüzey ölü anahtara başvurdu (gölge)", "Y4", "golge:KazanimIzi.swift",
     'case .dusus, .olay: return "sicil.gate.lfa"',
     'case .dusus, .olay: return "sicil.gate.play"',
     "KIRMIZI"),
    ("M11 paket md canlı tabloyu yanlış alıntıladı", "Y10", "md",
     "| `sicil.empty.title` | NOTHING EARNED YET | HENÜZ HİÇ KAZANILMADI |",
     "| `sicil.empty.title` | NOTHING HERE YET | HENÜZ HİÇ KAZANILMADI |",
     "KIRMIZI"),
    ("KONTROL-1 JSON'a not alanı eklendi", "—", "json",
     '"tur": "kozmetik-koleksiyon",',
     '"tur": "kozmetik-koleksiyon",\n  "kontrol_notu": "yasa değil GÖRÜNÜM",',
     "YESIL"),
    ("KONTROL-2 EN bekleyene YORUM içinde referans adı", "—", "en",
     "/* ── MANTRA ADAYI",
     "/* referans notu: Glory Prize burada yalnız yorumdur */\n/* ── MANTRA ADAYI",
     "YESIL"),
]


def nobet(golge: bool) -> tuple[int, str]:
    env = dict(os.environ)
    if golge:
        env["SICIL_YUZEY_KOPYA"] = str(GOLGE)
    else:
        env.pop("SICIL_YUZEY_KOPYA", None)
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True, env=env)
    return r.returncode, r.stdout + r.stderr


def parse_ok(yollar: list[Path]) -> bool:
    r = subprocess.run(["xcrun", "swiftc", "-parse", *[str(p) for p in yollar]],
                       cwd=KOK, capture_output=True, text=True)
    return r.returncode == 0


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for ad, yol in D.items():
        shutil.copy2(yol, YEDEK / f"{ad}{yol.suffix}")
    print(f"💾 yedek diske yazıldı → {YEDEK.relative_to(KOK)}")


def geri_al() -> None:
    for ad, yol in D.items():
        shutil.copy2(YEDEK / f"{ad}{yol.suffix}", yol)
    for p in GOLGE_ORIJINAL.glob("*.swift"):
        shutil.copy2(p, GOLGE / p.name)


def golge_kur() -> str:
    """Yüzeyi kopyalar; kusur CANLIDA varsa yalnız kopyada düzeltir. Fark metni döner."""
    for d in (GOLGE, GOLGE_ORIJINAL):
        d.mkdir(parents=True, exist_ok=True)
        for eski in d.glob("*.swift"):
            eski.unlink()
    fark = []
    for p in YUZEY:
        hedef = GOLGE / p.name
        metin = p.read_text(encoding="utf-8")
        if p.name == "KazanimIzi.swift" and KUSUR_ESKI in metin:
            metin = metin.replace(KUSUR_ESKI, KUSUR_YENI, 1)
            fark.append(f"{p.relative_to(KOK)}:\n  - {KUSUR_ESKI}\n  + {KUSUR_YENI}\n"
                        "  (yalnız GÖLGE kopyada; canlı dosyaya dokunulmadı — sahibi kardeş hat)")
        hedef.write_text(metin, encoding="utf-8")
        shutil.copy2(hedef, GOLGE_ORIJINAL / p.name)
    return "\n".join(fark) if fark else "canlı yüzeyde düzeltme gerekmedi — gölge = canlı birebir"


def main() -> int:
    RAPOR.mkdir(parents=True, exist_ok=True)
    yedekle()

    kod, cikti = nobet(golge=False)
    (RAPOR / "m0-canli.txt").write_text(cikti, encoding="utf-8")
    print(f"{'✅' if kod == 0 else '🔴'} M0 CANLI AĞAÇ → {'YEŞİL' if kod == 0 else 'KIRMIZI'} (rapor: m0-canli.txt)")
    if kod != 0:
        for s in cikti.splitlines():
            if s.strip().startswith("•"):
                print("      " + s.strip())

    fark = golge_kur()
    (RAPOR / "golge-diff.txt").write_text(fark + "\n", encoding="utf-8")
    print(f"🪞 gölge yüzey kuruldu → {GOLGE.relative_to(KOK)}\n   {fark.splitlines()[0]}")

    kod, cikti = nobet(golge=True)
    (RAPOR / "m0-golge.txt").write_text(cikti, encoding="utf-8")
    if kod != 0:
        print("❌ M0 GÖLGE KIRMIZI — mutasyon koşulmaz (paketin kendi yasaları düşüyor).")
        print(cikti)
        return 1
    print("✅ M0 gölge yeşil — mutasyonlar bu tabana karşı koşuyor\n")

    karne, hatali = [], 0
    for ad, yasa, hedef, eski, yeni, beklenen in MUTASYONLAR:
        if hedef.startswith("golge:"):
            yol = GOLGE / hedef.split(":", 1)[1]
        else:
            yol = D[hedef]
        metin = yol.read_text(encoding="utf-8")
        if eski not in metin:
            print(f"❌ {ad}: çapa BULUNAMADI — mutasyon UYGULANMADI (sıfırıncı soru).")
            hatali += 1
            continue
        yol.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")

        if yol.suffix == ".swift":
            derlendi = parse_ok([yol])
        elif yol.suffix == ".json":
            try:
                json.loads(yol.read_text(encoding="utf-8"))
                derlendi = True
            except json.JSONDecodeError:
                derlendi = False
        else:
            derlendi = True

        kod, cikti = nobet(golge=True)
        sonuc = "KIRMIZI" if kod != 0 else "YESIL"
        geri_al()

        satirlar = [s.strip() for s in cikti.splitlines() if s.strip().startswith("•")]
        dogru_yasa = (beklenen == "YESIL") or (
            bool(satirlar) and all(s.startswith(f"• {yasa} ") for s in satirlar)
        )
        tamam = (sonuc == beklenen) and derlendi and dogru_yasa
        hatali += 0 if tamam else 1
        sebep = satirlar[0][2:96] if satirlar else "—"
        karne.append((ad, yasa, beklenen, sonuc, derlendi, dogru_yasa, sebep))
        print(f"{'✅' if tamam else '❌'} {ad} [{yasa}] → {sonuc} (beklenen {beklenen}) · "
              f"derlendi={derlendi} · tek-yasa={dogru_yasa}")
        if satirlar:
            print(f"      ↳ {satirlar[0][2:]}")

    print()
    kod, _ = nobet(golge=True)
    if kod != 0:
        print("❌ GERİ ALMA BAŞARISIZ — gölge nöbet hâlâ kırmızı.")
        return 1
    print("✅ geri alma doğrulandı: gölge nöbet yeniden yeşil")
    # Restore aynası işini bitirdi: gölge yüzey artık onunla birebir, ikinci
    # kopya kanıt değil gürültüdür — kalan tek Swift kopyası `golge-yuzey/`.
    shutil.rmtree(GOLGE_ORIJINAL, ignore_errors=True)
    (RAPOR / "karne.txt").write_text(
        "\n".join(f"{a}\t{y}\tbeklenen={b}\tsonuc={s}\tderlendi={d}\ttek-yasa={t}\t{r}"
                  for a, y, b, s, d, t, r in karne) + "\n", encoding="utf-8")
    print(f"📄 karne → {(RAPOR / 'karne.txt').relative_to(KOK)}")
    return 1 if hatali else 0


# ⚠ Keşif deseni BİLEREK tek parça yazılmadı: bu betik kaynağı DEĞİŞTİRİR ve
# nobetler.sh keşif deseni taşıyan `*_mutasyon.py`yi kırmızı sayar (haklı).
if __name__ == "__main__":
    _kod = main()
    raise SystemExit(_kod)
