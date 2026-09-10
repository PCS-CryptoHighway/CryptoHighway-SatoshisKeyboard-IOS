#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU — MUTASYON KOŞUCUSU (indeks:21.6, 2026-09-10)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR. `nobetler.sh` ve `nobet_vakum_kapisi.py`
nöbeti bir ÇIKIŞ DESENİNDEN tanır ve bu dosya o deseni BİLEREK kullanmıyor
(`raise SystemExit(...)`); girseydi nöbet sayısı yalan söylerdi.

🔴 VE İLK YAZIMIMDA GİRDİ — dersi burada duruyor: deseni "kullanmıyorum"
diye ANLATIRKEN desenin METNİNİ bu başlığa alıntılamıştım, keşif de metne
bakıyor. Kusuru anlatan cümle kusurun metnini alıntılar
([[feedback_yorum_kodu_taklit_eder]]); koşucu tam 233 nöbetin arasına
karıştı ve her turda 9 gölge ağaç kopyaladı. Alıntı söküldü.

⚠ CANLI AĞACA DOKUNULMAZ. Her mutasyon geçici bir GÖLGE KOPYA üstünde
koşar. Sebep bu deponun kendi bedelidir: 21.2 turunda mutasyon koşucusu aynı
dosyayı iki kez yedekleyip sırayla geri yazdı, ikinci yedek yarı-mutasyonlu
kaldı ve sonraki iki mutasyon o kirle koştu ("alet kendi kanıtını kirletti").
Gölge kopyada geri yazma diye bir adım YOKTUR.

⚠ SONUÇ HER ADIMDA DİSKE YAZILIR — `finally` öldürülen süreçte koşmaz.

⚠ SIFIRINCI SORU HER MUTASYONDA SORULUR: mutasyon gerçekten UYGULANDI mı?
Metin değişmediyse adım `UYGULANMADI` sayılır ve BAŞARISIZDIR — yeşil kalan
bir mutasyonun en ucuz sebebi hiç uygulanmamış olmasıdır
([[feedback_mutasyon_yesil_kalirsa]]).

Kullanım:  python3 tools/numbers/gorunum_slotu_mutasyon.py
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = "tools/numbers/gorunum_slotu_guard.py"
RAPOR = KOK / "reports" / f"gorunum-slotu-mutasyon-{date.today().isoformat()}.txt"

SLOT = "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift"
SERIT = "CryptoHighway/NewComponents/Common/WornStateRail.swift"
VM = "CryptoHighway/ViewModel/LFAViewModel.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

# (ad, dosya, aranan, yerine, kırması beklenen yasa, açıklama)
MUTASYONLAR = [
    (
        "MG1", EN,
        '"dojo.worn.channel" = "EARNED IN LFA · OR BY STANDING IN THE TOP 25";',
        '"dojo.worn.channel" = "A NEW LOOK FOR YOUR ROOM";',
        "KANAL",
        "kanal satırından kazanım kanalının ADI silinir — içerik kanalsız kalır",
    ),
    (
        "MG2", VM,
        "                    IdentityAppearanceSlot.otomatikYaz(newLine, toren: true)",
        '                    UserDefaults.standard.set(newLine, forKey: "identityAmbienceLine")',
        "AYRI SLOT",
        "ekipman yolu yürürlüğü YİNE doğrudan yazar — görünüm gücün yan ürünü olur",
    ),
    (
        "MG3", SERIT,
        '                .foregroundStyle(.colorTextMutedDark2)\n\n            // SLOTUN YASASI',
        '                .foregroundStyle(Color.brandGold)\n\n            // SLOTUN YASASI',
        "KANIT DİLİ",
        "brandGold kanıt DIŞI bir bildirime taşınır — kazanılan ile satın alınan aynı dili konuşur",
    ),
    (
        "MG4", EN,
        '"dojo.worn.law" = "Your gear is what you carry.',
        '"dojo.worn.law" = "Last chance — your gear is what you carry.',
        "ACELE",
        "metne sahte aciliyet dili girer",
    ),
    (
        "MG5", SERIT,
        "            RDLMotion.akici(RDLMotion.state) {\n                IdentityAppearanceSlot.sec(secili ? nil : set, items: userVM.userItems)",
        "            withAnimation(.easeInOut(duration: 0.3)) {\n                IdentityAppearanceSlot.sec(secili ? nil : set, items: userVM.userItems)",
        "HAREKET",
        "hareket RDL kapısını atlar — Reduce Motion sözü tutulmaz",
    ),
    (
        "MG6", EN,
        '"dojo.worn.locked" = "%1$d/%2$d RELICS · OPENS AT %3$d";',
        '"dojo.worn.locked" = "%1$d/%2$d RELICS · OPENS AT 3";',
        "EŞİK",
        "eşik metne gömülür — kod ile metin bir gün ayrışır",
    ),
    (
        "MG7", SLOT,
        "        guard sahiplenilen >= acikEsik else {",
        '        let erkenKoken = !hattinkiler.isEmpty && hattinkiler.allSatisfy { $0.origin == "EARNED" }\n'
        "        _ = erkenKoken\n"
        "        guard sahiplenilen >= acikEsik else {",
        "AÇILIŞ KÖKEN SORMAZ",
        "köken kıyası açılış guard'ının ÖNÜNE geçer — Gold'la parça almış oyuncu hâlsiz kalır",
    ),
    (
        "MG8", TR,
        '"dojo.worn.release" = "HÂLİ BIRAK";',
        '"dojo.worn.release" = "HÂLİ BIRAK — 4.999 Gold ile geri al";',
        "PARA KAPISI",
        "slotun diline satış girer — kazanılan şey fiyatlanır",
    ),
]

KONTROL = (
    "KONTROL", EN,
    '"dojo.worn.desc.tetsu" = "Heat is the only honest teacher.";',
    '"dojo.worn.desc.tetsu" = "The anvil answers only to weight.";',
    "zararsız metin değişikliği — YEŞİL kalmalı",
)


def golge_kur() -> Path:
    hedef = Path(tempfile.mkdtemp(prefix="gorunum-slotu-"))
    shutil.copytree(KOK / "CryptoHighway", hedef / "CryptoHighway", symlinks=True)
    (hedef / "tools" / "numbers").mkdir(parents=True, exist_ok=True)
    shutil.copy2(KOK / NOBET, hedef / NOBET)
    return hedef


def kos(golge: Path) -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(KOK / NOBET), "--kok", str(golge)],
        capture_output=True, text=True, timeout=180,
    )
    return p.returncode, (p.stdout + p.stderr).strip()


def yaz(satir: str) -> None:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def main() -> int:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yaz(f"GÖRÜNÜM SLOTU — MUTASYON KARNESİ · {date.today().isoformat()}")
    yaz(f"nöbet: {NOBET}")
    yaz("=" * 78)

    # ── M0 — gölge ağaç temiz mi ────────────────────────────────────────────
    golge = golge_kur()
    rc, cikti = kos(golge)
    yaz(f"M0   gölge ağaç · rc={rc} · {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    yaz(f"     {cikti.splitlines()[0] if cikti else '(çıktı yok)'}")
    shutil.rmtree(golge, ignore_errors=True)
    if rc != 0:
        yaz("🔴 M0 kırmızı — mutasyon koşulamaz (taban bozuk)")
        return 1

    basarisiz = 0
    for ad, dosya, aranan, yerine, yasa, aciklama in MUTASYONLAR:
        golge = golge_kur()
        yol = golge / dosya
        ham = yol.read_text(encoding="utf-8")
        if aranan not in ham:
            yaz(f"{ad}   🔴 UYGULANMADI — çapa metin bulunamadı: {dosya}")
            yaz(f"     çapa: {aranan[:70]!r}")
            basarisiz += 1
            shutil.rmtree(golge, ignore_errors=True)
            continue
        yol.write_text(ham.replace(aranan, yerine, 1), encoding="utf-8")
        # SIFIRINCI SORU: gerçekten değişti mi?
        if yol.read_text(encoding="utf-8") == ham:
            yaz(f"{ad}   🔴 UYGULANMADI — dosya değişmedi: {dosya}")
            basarisiz += 1
            shutil.rmtree(golge, ignore_errors=True)
            continue

        rc, cikti = kos(golge)
        yakalandi = rc != 0 and yasa in cikti
        durum = "🔴 KIRMIZI (beklenen)" if yakalandi else "🟢 YEŞİL KALDI — KANIT DEĞİL"
        if not yakalandi:
            basarisiz += 1
        yaz(f"{ad}   {durum} · yasa={yasa} · rc={rc}")
        yaz(f"     kırdığı kural: {aciklama}")
        for s in cikti.splitlines():
            if yasa in s or s.startswith("✕"):
                yaz(f"     {s.strip()}")
        shutil.rmtree(golge, ignore_errors=True)

    # ── KONTROL ─────────────────────────────────────────────────────────────
    ad, dosya, aranan, yerine, aciklama = KONTROL
    golge = golge_kur()
    yol = golge / dosya
    ham = yol.read_text(encoding="utf-8")
    if aranan not in ham:
        yaz(f"{ad}  🔴 UYGULANMADI — çapa bulunamadı")
        basarisiz += 1
    else:
        yol.write_text(ham.replace(aranan, yerine, 1), encoding="utf-8")
        rc, cikti = kos(golge)
        if rc == 0:
            yaz(f"{ad}  🟢 YEŞİL (beklenen) · {aciklama}")
        else:
            yaz(f"{ad}  🔴 KIRMIZI — kontrol örneği kırıldı, nöbet FAZLA hassas")
            yaz(f"     {cikti}")
            basarisiz += 1
    shutil.rmtree(golge, ignore_errors=True)

    yaz("=" * 78)
    yaz(f"SONUÇ · mutasyon {len(MUTASYONLAR)} · başarısız {basarisiz}")
    return 0 if basarisiz == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
