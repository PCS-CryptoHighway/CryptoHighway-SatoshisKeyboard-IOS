#!/usr/bin/env python3
"""
GÖRÜNÜM SLOTU — MUTASYON KOŞUCUSU (indeks:21.6, 2026-09-10 · ikinci tur: 13 + 2 kontrol)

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

═══ İKİNCİ TURUN DERSİ — "KENDİ KURALINI KIR" DEMEK ÜÇ YERİ BİRDEN DEĞİŞTİRMEKTİR
Yasa 8 (AYNA) doğunca metin mutasyonları ikiye ayrıldı:
  · Bir METİN yasasını (KANAL/ACELE/EŞİK/PARA) sınayan mutasyon dizeyi ÜÇ
    yerde birden değiştirir (tablo + kanonik blok + json) — böylece YALNIZ
    hedef yasa yanar, AYNA susar. Tek yerde değiştirseydik AYNA da yanar ve
    "hangi yasa yakaladı" sorusu bulanırdı (mutasyon kendi kuralını kırmalı,
    komşusunun kuralını değil).
  · AYNA'yı sınayan mutasyon ise bilerek TEK yerde değiştirir.
  · K2 kontrolü üç yeri TUTARLI değiştirir ve yeşil kalmak ZORUNDADIR: AYNA
    bir kıyastır, bir dondurma değil.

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
KANONIK_EN = "ContentPacks/gorunum-slotu/GorunumSlotu.en.strings"
KANONIK_TR = "ContentPacks/gorunum-slotu/GorunumSlotu.tr.strings"
JSON = "ContentPacks/gorunum-slotu/gorunum-slotu-icerik.json"

Duzenleme = tuple[str, str, str]  # (dosya, aranan, yerine)


def uc_yerde(anahtar: str, dil: str, eski: str, yeni: str) -> list[Duzenleme]:
    """Bir dizeyi tablo + kanonik blok + json'da BİRDEN değiştir (AYNA sussun)."""
    tablo, kanonik = (EN, KANONIK_EN) if dil == "EN" else (TR, KANONIK_TR)
    satir_eski = f'"{anahtar}" = "{eski}";'
    satir_yeni = f'"{anahtar}" = "{yeni}";'
    return [
        (tablo, satir_eski, satir_yeni),
        (kanonik, satir_eski, satir_yeni),
        (JSON, f'"{dil}": "{eski}"', f'"{dil}": "{yeni}"'),
    ]


# (ad, düzenlemeler, kırması beklenen yasa, açıklama)
MUTASYONLAR: list[tuple[str, list[Duzenleme], str, str]] = [
    (
        "MG1",
        uc_yerde("dojo.worn.channel", "EN",
                 "FROM THE LFA BOARD'S ITEM RANKS · OR CARAVAN · OFFICIAL FOR GOLD", "A NEW LOOK FOR YOUR ROOM"),  # tur 14b: Server KUSANMA_KANALI
        "KANAL",
        "kanal satırından kazanım kanalının ADI silinir (üç yerde) — içerik kanalsız kalır",
    ),
    (
        "MG2",
        [(VM,
          "                    IdentityAppearanceSlot.otomatikYaz(newLine, toren: true)",
          '                    UserDefaults.standard.set(newLine, forKey: "identityAmbienceLine")')],
        "AYRI SLOT",
        "ekipman yolu yürürlüğü YİNE doğrudan yazar — görünüm gücün yan ürünü olur",
    ),
    (
        "MG3",
        [(SERIT,
          '                .foregroundStyle(Color.rdlSolukIkincil)\n\n            // SLOTUN YASASI',  # tur 14b: çapa RDL jetonuna göçmüştü
          '                .foregroundStyle(Color.brandGold)\n\n            // SLOTUN YASASI')],
        "KANIT DİLİ",
        "brandGold kanıt DIŞI bir bildirime taşınır — kazanılan ile satın alınan aynı dili konuşur",
    ),
    (
        "MG4",
        uc_yerde("dojo.worn.law", "EN",
                 "Your gear is what you carry. Your state is what you are — it stays when the gear comes off.",
                 "Last chance — your gear is what you carry. Your state is what you are — it stays when the gear comes off."),
        "ACELE",
        "metne sahte aciliyet dili girer (üç yerde)",
    ),
    (
        "MG5",
        [(SERIT,
          "            RDLMotion.akici(RDLMotion.state) {\n                IdentityAppearanceSlot.sec(secili ? nil : set, items: userVM.userItems)",
          "            withAnimation(.easeInOut(duration: 0.3)) {\n                IdentityAppearanceSlot.sec(secili ? nil : set, items: userVM.userItems)")],
        "HAREKET",
        "hareket RDL kapısını atlar — Reduce Motion sözü tutulmaz",
    ),
    (
        "MG6",
        uc_yerde("dojo.worn.locked", "EN", "%1$d/%2$d RELICS · OPENS AT %3$d", "%1$d/%2$d RELICS · OPENS AT 3"),
        "EŞİK",
        "eşik metne gömülür (üç yerde) — kod ile metin bir gün ayrışır",
    ),
    (
        "MG7",
        [(SLOT,
          "        guard sahiplenilen >= acikEsik else {",
          '        let erkenKoken = !hattinkiler.isEmpty && hattinkiler.allSatisfy { $0.origin == "EARNED" }\n'
          "        _ = erkenKoken\n"
          "        guard sahiplenilen >= acikEsik else {")],
        "AÇILIŞ KÖKEN SORMAZ",
        "köken kıyası açılış guard'ının ÖNÜNE geçer — Gold'la parça almış oyuncu hâlsiz kalır",
    ),
    (
        "MG8",
        uc_yerde("dojo.worn.release", "TR", "HÂLİ BIRAK", "HÂLİ BIRAK — 4.999 Gold ile geri al"),
        "PARA KAPISI",
        "slotun diline satış girer (üç yerde) — kazanılan şey fiyatlanır",
    ),
    # ── ikinci turun AYNA mutasyonları — bilerek TEK yerde ──────────────────
    (
        "MG9",
        [(EN, '"dojo.worn.chip.proof" = "EARNED";', '"dojo.worn.chip.proof" = "EARNED!";')],
        "AYNA",
        "tablo kanonikten ayrışır (yalnız Localizable) — kopya kodu taklit eder, ayna yakalar",
    ),
    (
        "MG10",
        [(JSON, '"dunya_EN": "THE STORM"', '"dunya_EN": "THE TEMPEST"')],
        "AYNA",
        "belgedeki [K] dünya adı ekrandakinden ayrışır — belge yalan söyler",
    ),
    (
        "MG11",
        [(JSON, '"acik": 3,', '"acik": 4,')],
        "AYNA",
        "belgedeki açılış eşiği koddan ayrışır — eşik belgeye gömüldü",
    ),
    (
        "MG12",
        [(JSON, '"kanal": "yaldiz"', '"kanal": ""')],
        "KANAL",
        "belgede usta rütbesi kanalsız kalır — kanalsız içerik ölü içeriktir (paket yarısı)",
    ),
    (
        "MG13",
        [(JSON,
          '"cip_anahtari": "dojo.worn.chip.open",\n      "token": "colorTextMutedDark2"',
          '"cip_anahtari": "dojo.worn.chip.open",\n      "token": "brandGold"')],
        "KANIT DİLİ",
        "belgede .acik rütbesi brandGold alır — kazanılan ile satın alınan aynı dili konuşur (paket yarısı)",
    ),
]

KONTROLLER: list[tuple[str, list[Duzenleme], str]] = [
    (
        "K1",
        [(SERIT, ".frame(width: normalizeWidth(168), alignment: .leading)",
          ".frame(width: normalizeWidth(172), alignment: .leading)")],
        "yerleşim sayısı değişimi (kart genişliği) — hiçbir yasanın konusu değil, YEŞİL kalmalı",
    ),
    (
        "K2",
        uc_yerde("dojo.worn.desc.tetsu", "EN", "Heat is the only honest teacher.", "The anvil answers only to weight."),
        "üç yerde TUTARLI metin değişimi — AYNA bir kıyastır, dondurma değil; YEŞİL kalmalı",
    ),
]


def golge_kur() -> Path:
    hedef = Path(tempfile.mkdtemp(prefix="gorunum-slotu-"))
    shutil.copytree(KOK / "CryptoHighway", hedef / "CryptoHighway", symlinks=True)
    shutil.copytree(KOK / "ContentPacks" / "gorunum-slotu", hedef / "ContentPacks" / "gorunum-slotu")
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


def uygula(golge: Path, duzenlemeler: list[Duzenleme]) -> str | None:
    """Tüm düzenlemeleri gölgeye uygular; ilk sorun metnini döndürür (None = hepsi uygulandı)."""
    for dosya, aranan, yerine in duzenlemeler:
        yol = golge / dosya
        if not yol.is_file():
            return f"dosya yok: {dosya}"
        ham = yol.read_text(encoding="utf-8")
        if aranan not in ham:
            return f"çapa bulunamadı: {dosya} · {aranan[:60]!r}"
        yeni = ham.replace(aranan, yerine, 1)
        if yeni == ham:
            return f"dosya değişmedi: {dosya}"
        yol.write_text(yeni, encoding="utf-8")
    return None


def main() -> int:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yaz(f"GÖRÜNÜM SLOTU — MUTASYON KARNESİ · {date.today().isoformat()} (ikinci tur)")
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
    for ad, duzenlemeler, yasa, aciklama in MUTASYONLAR:
        golge = golge_kur()
        sorun = uygula(golge, duzenlemeler)
        if sorun:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — {sorun}")
            basarisiz += 1
            shutil.rmtree(golge, ignore_errors=True)
            continue

        rc, cikti = kos(golge)
        # Yasa ADIYLA yakalanmalı; başka yasaların GÜRÜLTÜSÜ de sayılır — bir
        # mutasyon kendi kuralını kırmalı, komşusununkini değil.
        satirlar = [s.strip() for s in cikti.splitlines() if s.strip().startswith("🔴")]
        hedef_vuran = [s for s in satirlar if s.startswith(f"🔴 {yasa}")]
        yabanci = [s for s in satirlar if not s.startswith(f"🔴 {yasa}")]
        yakalandi = rc != 0 and bool(hedef_vuran)
        durum = "🔴 KIRMIZI (beklenen)" if yakalandi else "🟢 YEŞİL KALDI — KANIT DEĞİL"
        if not yakalandi:
            basarisiz += 1
        yaz(f"{ad:<4} {durum} · yasa={yasa} · rc={rc} · hedef {len(hedef_vuran)} · yabancı gürültü {len(yabanci)}")
        yaz(f"     kırdığı kural: {aciklama}")
        for s in hedef_vuran[:2]:
            yaz(f"     {s}")
        for s in yabanci[:2]:
            yaz(f"     ⚠ yabancı: {s}")
        shutil.rmtree(golge, ignore_errors=True)

    # ── KONTROLLER ──────────────────────────────────────────────────────────
    for ad, duzenlemeler, aciklama in KONTROLLER:
        golge = golge_kur()
        sorun = uygula(golge, duzenlemeler)
        if sorun:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — {sorun}")
            basarisiz += 1
        else:
            rc, cikti = kos(golge)
            if rc == 0:
                yaz(f"{ad:<4} 🟢 YEŞİL (beklenen) · {aciklama}")
            else:
                yaz(f"{ad:<4} 🔴 KIRMIZI — kontrol örneği kırıldı, nöbet FAZLA hassas")
                for s in cikti.splitlines()[:4]:
                    yaz(f"     {s.strip()}")
                basarisiz += 1
        shutil.rmtree(golge, ignore_errors=True)

    yaz("=" * 78)
    yaz(f"SONUÇ · mutasyon {len(MUTASYONLAR)} · kontrol {len(KONTROLLER)} · başarısız {basarisiz}")
    return 0 if basarisiz == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
