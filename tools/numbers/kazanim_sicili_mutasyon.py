#!/usr/bin/env python3
"""
KAZANIM SİCİLİ — MUTASYON KOŞUCUSU (2026-09-10)

Her mutasyon KENDİ yasasını kırar. Yedek ÖNCE diske yazılır: `finally`
öldürülen süreçte koşmaz, dolayısıyla geri alma bir `try/finally`ye
emanet EDİLEMEZ. Ayrıca her Swift mutasyonu `swiftc -parse`ten geçirilir —
DERLENMEYEN MUTASYON KANIT DEĞİLDİR (`Tests: 0 total` bir körlüktür).

Koşum:  python3 tools/numbers/kazanim_sicili_mutasyon.py
Çıkış:  beklenen davranışı vermeyen mutasyon varsa 1.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SRC = KOK / "CryptoHighway"
NOBET = KOK / "tools" / "numbers" / "kazanim_sicili_guard.py"
YEDEK = KOK / "reports" / "kazanim-sicili-mutasyon-2026-09-10"

D = {
    "model": SRC / "Model" / "KazanimIzi.swift",
    "kaide": SRC / "Components" / "Sicil" / "SicilKaidesi.swift",
    "detay": SRC / "Components" / "Sicil" / "SicilDetaySheet.swift",
    "metin": SRC / "Components" / "Sicil" / "SicilMetin.swift",
    "ekran": SRC / "View" / "Main" / "Profile" / "ProfileSubViews" / "KazanimSiciliView.swift",
    "tr": SRC / "Localization" / "tr.lproj" / "Sicil.strings",
    "en": SRC / "Localization" / "en.lproj" / "Sicil.strings",
    # Y7 / Y8 çapaları — Sicil yüzeyinin dışında duran iki ikiz dosya.
    "koken": SRC / "Components" / "Inventory" / "KokenKapisi.swift",
    "profil": SRC / "View" / "Main" / "Profile" / "Profile.swift",
}
SWIFT = [D["model"], D["kaide"], D["detay"], D["metin"], D["ekran"], D["koken"], D["profil"]]

# (ad, kırdığı yasa, dosya, eski, yeni, beklenen)  beklenen: "KIRMIZI" | "YESIL"
MUTASYONLAR = [
    # 🔴 (2026-10-02 · mutasyon süpürmesi) Y7 artık raf (`KazanimIzi`) ile sahne
    #   (`KokenKapisi`) yazarının EŞİTLİĞİNİ de ölçüyor; yalnız rafı değiştiren
    #   M1 Y1'e ek olarak Y7 YAZAR AYRIŞTI da yakıyordu (tek-yasa=False). Kanal
    #   İKİ yerde birlikte olmayan dosyaya taşınır: yalnız Y1 sorusu kalır.
    ("M1 kanalsız hat", "Y1",
     "model+koken",
     'case .olay:  return "src/features/reward/early-user-reward.service.ts"',
     'case .olay:  return "src/features/sezon/sezon.dilimi.ts"',
     "KIRMIZI"),
    ("M2 nötr satır altın giydi", "Y2",
     "kaide",
     '            Text(SicilMetin.tf("sicil.neutral.count", adet))\n'
     '                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))\n'
     '                .foregroundStyle(Color.brandMuted)',
     '            Text(SicilMetin.tf("sicil.neutral.count", adet))\n'
     '                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))\n'
     '                .foregroundStyle(Color.brandGold)',
     "KIRMIZI"),
    ("M3 istemci etiket uydurdu", "Y3",
     "detay",
     '                    deger: SicilMetin.t("sicil.detail.noLabel"),',
     '                    deger: "Sezon 3 · Rütbe 12",',
     "KIRMIZI"),
    ("M4 hareket RDL dışına kaçtı", "Y5",
     "kaide",
     '                .animation(\n'
     '                    RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),\n'
     '                    value: varildi\n'
     '                )',
     '                .animation(.easeInOut(duration: 0.3), value: varildi)',
     "KIRMIZI"),
    ("M5 yedek aynası çatladı", "Y6",
     "metin",
     '"sicil.empty.title": "NOTHING EARNED YET",',
     '"sicil.empty.title": "NOTHING HERE YET",',
     "KIRMIZI"),
    ("M6 sahte aciliyet girdi", "Y4",
     "tr",
     '"sicil.empty.shelfFree" = "Raf ücretsizdir. Üstündeki satır değil.";',
     '"sicil.empty.shelfFree" = "Raf ücretsizdir. SON ŞANS — süre doluyor!";',
     "KIRMIZI"),
    ("M7 sahne adı raftan koptu", "Y7",
     "koken",
     '        case .rutbe: return "sicil.line.rank"',
     '        case .rutbe: return "sicil.line.drop"',
     "KIRMIZI"),
    ("M8 giriş kapısı yanlış tabloyla çözüldü", "Y8",
     "profil",
     '                itemTitle: SicilMetin.t("sicil.title"),',
     '                itemTitle: AppLocale.t("sicil.title"),',
     "KIRMIZI"),
    ("M9 kapalı kapıya düğme doğdu", "Y9",
     "ekran",
     '        guard kapi.acikMi else { return nil }',
     '        let _ = kapi.acikMi',
     "KIRMIZI"),
    ("M10 perdeyi saat açtı", "Y5",
     "detay",
     '        .padding(normalizeWidth(20))\n'
     '        .frame(maxWidth: .infinity, alignment: .leading)',
     '        .padding(normalizeWidth(20))\n'
     '        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { kapat() } }\n'
     '        .frame(maxWidth: .infinity, alignment: .leading)',
     "KIRMIZI"),
    ("KONTROL hat sırası değişti", "—",
     "model",
     "    case dusus\n    /// EARNED_RANK",
     "    case dusus  // sıra değişti: yasa değil GÖRÜNÜM\n    /// EARNED_RANK",
     "YESIL"),
]


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for ad, yol in D.items():
        shutil.copy2(yol, YEDEK / f"{ad}{yol.suffix}")
    print(f"💾 yedek diske yazıldı → {YEDEK}")


def geri_al() -> None:
    for ad, yol in D.items():
        shutil.copy2(YEDEK / f"{ad}{yol.suffix}", yol)


def nobet() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK,
                       capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def parse_ok() -> bool:
    r = subprocess.run(["xcrun", "swiftc", "-parse", *[str(p) for p in SWIFT]],
                       cwd=KOK, capture_output=True, text=True)
    return r.returncode == 0


def main() -> int:
    yedekle()
    if nobet()[0] != 0:
        print("❌ M0 TABAN KIRMIZI — mutasyon koşulmaz.")
        return 1
    print("✅ M0 taban yeşil\n")

    karne, hatali = [], 0
    for ad, yasa, hedef, eski, yeni, beklenen in MUTASYONLAR:
        # hedef "a+b": aynı çapa her dosyada birlikte değişir (ayna çiftleri)
        yollar = [D[h] for h in hedef.split("+")]
        metinler = [y.read_text(encoding="utf-8") for y in yollar]
        if any(m.count(eski) != 1 for m in metinler):
            print(f"❌ {ad}: çapa BULUNAMADI — mutasyon UYGULANMADI (sıfırıncı soru).")
            hatali += 1
            continue
        for y, m in zip(yollar, metinler):
            y.write_text(m.replace(eski, yeni, 1), encoding="utf-8")

        derlendi = parse_ok() if any(y.suffix == ".swift" for y in yollar) else True
        kod, cikti = nobet()
        sonuc = "KIRMIZI" if kod != 0 else "YESIL"
        geri_al()

        # 🔴 KIRMIZI YETMEZ — DOĞRU YASADAN kırmızı olmalı. Bir mutasyon
        # başka bir yasayı tetikleyerek "işe yaradı" gibi görünebilir.
        satirlar = [s.strip() for s in cikti.splitlines() if s.strip().startswith("•")]
        # Tek bir mutasyon aynı yasayı BİRDEN ÇOK kez tetikleyebilir
        # ("SON ŞANS — süre doluyor" iki yasak kelime taşır); aranan şey
        # satır SAYISI değil, HER satırın AYNI yasadan gelmesidir.
        dogru_yasa = (beklenen == "YESIL") or (
            bool(satirlar) and all(s.startswith(f"• {yasa} ") for s in satirlar)
        )
        tamam = (sonuc == beklenen) and derlendi and dogru_yasa
        hatali += 0 if tamam else 1
        sebep = satirlar[0][2:60] if satirlar else "—"
        karne.append((ad, yasa, beklenen, sonuc, derlendi, dogru_yasa, sebep))
        isaret = "✅" if tamam else "❌"
        print(f"{isaret} {ad} [{yasa}] → {sonuc} (beklenen {beklenen}) · "
              f"derlendi={derlendi} · tek-yasa={dogru_yasa}")
        if satirlar:
            print(f"      ↳ {satirlar[0][2:]}")

    print()
    if nobet()[0] != 0:
        print("❌ GERİ ALMA BAŞARISIZ — nöbet hâlâ kırmızı.")
        return 1
    print("✅ geri alma doğrulandı: nöbet yeniden yeşil")
    (YEDEK / "karne.txt").write_text(
        "\n".join(f"{a}\t{y}\tbeklenen={b}\tsonuc={s}\tderlendi={d}\ttek-yasa={t}\t{r}"
                  for a, y, b, s, d, t, r in karne) + "\n", encoding="utf-8")
    return 1 if hatali else 0


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI (2026-09-10): bu betik KAYNAĞI
# DEĞİŞTİRİR; `tools/nobetler.sh` deseni taşıyan her .py dosyasını nöbet
# sayıp PARALEL koşar ve bu betik öteki nöbetlerin okuduğu ağacı oyardı
# (TestFlight 347 kapısı: EN sözlüğü mutasyondayken 0 anahtar okundu).
# nobetler.sh artık `*_mutasyon.py` deseni taşırsa KIRMIZI yanar.
# Elle koşum:  python3 tools/numbers/kazanim_sicili_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
