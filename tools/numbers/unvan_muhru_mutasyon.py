#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KAZANIM MÜHRÜ — TAHTA YARISI · MUTASYON KOŞUCUSU (21.6, 2026-09-10)

Nöbet: tools/numbers/unvan_muhru_guard.py (yedi yasa, Y1–Y7).
Her mutasyon KENDİ yasasını kırar; KONTROL hiçbirini kırmaz.

═══ NİYE VAR — KANIT /tmp'DEYDİ, YANİ YOKTU ═════════════════════════════════
Nöbetin başlığı *"MUTASYON KANITI (yedeği: /tmp/kazanim-muhru/)"* diyordu.
/tmp bir kanıt yeri değildir: yeniden başlatmada silinir, depoda görünmez,
kimse açıp bakamaz. Kardeş yarı (`koken_muhru_mutasyon.py`) karnesini
`reports/` altına yazıyordu; tahta yarısının karnesi HİÇ yoktu. Elde kod
vardı, kanıt yoktu — ve kanıtsız bir kapanış kapanış sayılmaz
([[feedback_kapi_kanit_imha]]: ham çıktı tarihli kalır).

═══ CANLI AĞACA DOKUNULMAZ ══════════════════════════════════════════════════
Her mutasyon geçici bir KOPYA üstünde koşar (emsal: `reports/koken_kapisi_
mutasyon.py`). Sebep iki: (a) bu depoda ŞU AN başka bir oturum commit atıyor —
canlı dosyayı yedekleyip geri yazmak onun yeni içeriğini EZERDİ; (b) `finally`
öldürülen süreçte koşmaz, yarım kalan bir mutasyon canlı ağaçta kalırdı.
Kopya yaklaşımında geri koyacak bir şey YOKTUR: yedek, dokunulmamış canlı
ağacın kendisidir. Nöbet sunucu deposuna bakmaz (4 iOS dosyası + çağrı yeri
taraması), o yüzden kopya geçici dizinde kurulabilir.

═══ DERLENMEYEN MUTASYON KANIT DEĞİLDİR ═════════════════════════════════════
Her Swift mutasyonu `xcrun swiftc -parse`ten geçirilir (`derlendi=` sütunu).
Bu SÖZDİZİMİ sınavıdır, tip sınavı değil — tam derleme `xcodebuild` ister ve
başka bir oturum aynı anda build alıyor. Bu yüzden mutasyonlar BİLEREK tip
denetimini de geçecek biçimde seçildi (varsayılanı olan parametre düşürülür,
literal değiştirilir, `EmptyView()` konur); alanı SİLEN mutasyonlar — ör.
`LeaderBoardData.identityTitleEarned`ı kaldırmak — listede YOKTUR, çünkü
`LeaderBoardListView` o alanı okur ve parse geçse de build kırılırdı.
Tabanın kendisi gerçek bir build'de derlendi: 37205a26 ⊂ build 362
(TestFlight, Reader telefonda baktı).

═══ KIRMIZI YETMEZ — DOĞRU YASADAN KIRMIZI ══════════════════════════════════
Bir mutasyon başka bir yasayı tetikleyerek "işe yaradı" gibi görünebilir.
Her mutasyon BEKLENEN yasasını ve İZİNLİ yasa kümesini beyan eder: nöbetin
bastığı `✕ Yn` etiketleri okunur; beklenen yasa yanmadıysa ya da izinli
küme dışından bir yasa yandıysa mutasyon BAŞARISIZ sayılır. (MU2/MU4'te
Y2 ile Y7 aynı kökten yanar — kapsül kullanılmayınca hem "kapsül üzerinden
basılmıyor" hem "hiçbir yerde çağrılmıyor" doğrudur; ikisi de beyanlıdır.)

Kullanım:  python3 tools/numbers/unvan_muhru_mutasyon.py
Karne   :  reports/unvan-muhru-mutasyon-<tarih>.txt (her satır ANINDA yazılır)
"""
from __future__ import annotations

import difflib
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
LOG = IOS / "reports" / f"unvan-muhru-mutasyon-{date.today().isoformat()}.txt"

MUHUR = "CryptoHighway/Components/LeaderBoard/UnvanMuhru.swift"
SATIR = "CryptoHighway/Components/LeaderBoard/RankUserScore.swift"
LISTE = "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"
MODEL = "CryptoHighway/Model/LeaderBoardData.swift"
NOBET = "tools/numbers/unvan_muhru_guard.py"

DOSYALAR = [
    "tools/ortak/kaynak.py",
    NOBET,
    MUHUR,
    SATIR,
    LISTE,
    MODEL,
]

YASA_DESENI = re.compile(r"✕\s*(Y\d)\b")

# (ad, dosya, eski, yeni, beklenen_yasa | None, izinli_yasalar)
MUTASYONLAR = [
    (
        "MU1 nötr dolgu ALTIN giyer",
        MUHUR,
        "    static let notrDolgu = Color.clear",
        "    static let notrDolgu = Color.brandGold",
        "Y1", {"Y1"},
    ),
    (
        "MU2 koşulsuz altın kapsül GERİ GELİR (eski hâl)",
        SATIR,
        "                        UnvanMuhruKapsulu(unvan: identityTitle, kazanilmis: identityTitleEarned)",
        "\n".join([
            "                        Text(identityTitle)",
            "                            .font(.system(size: normalize(7), weight: .black, design: .monospaced))",
            "                            .foregroundStyle(Color.inkOnAccent)",
            "                            .padding(.horizontal, normalizeWidth(4))",
            "                            .background(Capsule().fill(Color.brandGold))",
        ]),
        "Y2", {"Y2", "Y7"},
    ),
    (
        "MU3 köken kararı koda SABİTLENİR (kazanilmis: true)",
        SATIR,
        "kazanilmis: identityTitleEarned)",
        "kazanilmis: true)",
        "Y2", {"Y2"},
    ),
    (
        "MU4 çağrı yeri sökülür — bileşen ÖLÜ İÇERİK olur",
        SATIR,
        "\n".join([
            "                    if let identityTitle {",
            "                        UnvanMuhruKapsulu(unvan: identityTitle, kazanilmis: identityTitleEarned)",
            "                    }",
        ]),
        "                    EmptyView()",
        "Y7", {"Y2", "Y7"},
    ),
    (
        "MU5 mühür dosyası `origin` kafesine dokunur",
        MUHUR,
        "    let kazanilmis: Bool\n",
        "    let kazanilmis: Bool\n    let origin: String? = nil\n",
        "Y3", {"Y3"},
    ),
    (
        "MU6 mühürsüz sesli hâl SUÇLAR (\"unsealed\")",
        MUHUR,
        '        kazanilmis ? "\\(unvan), \\(UnvanMuhruDili.damga)" : unvan',
        '        kazanilmis ? "\\(unvan), \\(UnvanMuhruDili.damga)" : "\\(unvan), unsealed"',
        "Y5", {"Y5"},
    ),
    (
        "MU7 kapıdan geçmeyen hareket (.easeInOut, RDLMotion'sız)",
        MUHUR,
        "        .fixedSize()\n        .accessibilityElement(children: .combine)\n        .accessibilityLabel(sesliEtiket)",
        "        .animation(.easeInOut(duration: 0.3), value: kazanilmis)\n        .fixedSize()\n        .accessibilityElement(children: .combine)\n        .accessibilityLabel(sesliEtiket)",
        "Y6", {"Y6"},
    ),
    (
        "MU8 liste kökeni satıra GEÇMEZ (alan çözülür, kullanılmaz)",
        LISTE,
        "                                    identityTitleEarned: row.identityTitleEarned == true,\n",
        "",
        "Y7", {"Y7"},
    ),
    (
        "MK1 KONTROL — mühür glifi değişir (yasa yok)",
        MUHUR,
        'static let kazanilmisGlif = "checkmark.seal.fill"',
        'static let kazanilmisGlif = "checkmark.seal"',
        None, set(),
    ),
    (
        "MK2 KONTROL — YORUM eski hâli anlatır (yorum kodu taklit eder)",
        SATIR,
        "                    if let identityTitle {\n                        UnvanMuhruKapsulu(",
        "                    // eski hâl: .background(Capsule().fill(Color.brandGold))\n"
        "                    if let identityTitle {\n                        UnvanMuhruKapsulu(",
        None, set(),
    ),
]


def yaz(satir: str = "") -> None:
    with LOG.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir, flush=True)


def kopyayi_kur(kopya: Path) -> None:
    """Kopya HER mutasyondan önce canlıdan yeniden kurulur — geri koyma yok."""
    if kopya.exists():
        shutil.rmtree(kopya)
    for rel in DOSYALAR:
        hedef = kopya / rel
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(IOS / rel, hedef)


def nobet(kok: Path) -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(kok / NOBET)],
        cwd=str(kok), capture_output=True, text=True,
    )
    return p.returncode, (p.stdout + p.stderr).strip()


def parse_ok(yol: Path) -> bool:
    p = subprocess.run(
        ["xcrun", "swiftc", "-parse", str(yol)],
        capture_output=True, text=True,
    )
    return p.returncode == 0


def fark(eski: str, yeni: str, ad: str) -> str:
    satirlar = difflib.unified_diff(
        eski.splitlines(), yeni.splitlines(), fromfile=f"a/{ad}", tofile=f"b/{ad}", lineterm="", n=1,
    )
    return "\n".join("      " + s for s in satirlar)


def main() -> int:
    LOG.parent.mkdir(parents=True, exist_ok=True)
    LOG.write_text("", encoding="utf-8")
    yaz(f"═══ KAZANIM MÜHRÜ — TAHTA YARISI · MUTASYON KARNESİ · {date.today().isoformat()} ═══")
    yaz("nöbet  : tools/numbers/unvan_muhru_guard.py (Y1–Y7)")
    yaz("yöntem : geçici KOPYA üstünde; canlı ağaca dokunulmadı; her Swift mutasyonu `xcrun swiftc -parse`")
    yaz()

    # ── M0 canlı (salt-okur) ─────────────────────────────────────────────
    kod, cikti = nobet(IOS)
    yaz(f"M0 CANLI (salt-okur)  → rc={kod} {'✅' if kod == 0 else '🔴'}")
    yaz("   " + (cikti.splitlines()[0] if cikti else ""))
    if kod != 0:
        yaz("🔴 M0 KIRMIZI — mutasyon koşulmadan önce taban yeşil OLMALI.")
        yaz(cikti)
        return 1

    kopya = Path(tempfile.mkdtemp(prefix="unvan-muhru-mutasyon-"))
    yaz(f"kopya  : {kopya}")

    # ── M0 kopya (kopyanın kendisi ölçülebilir mi) ───────────────────────
    kopyayi_kur(kopya)
    kod, cikti = nobet(kopya)
    yaz(f"M0 KOPYA (mutasyonsuz) → rc={kod} {'✅' if kod == 0 else '🔴'}")
    yaz("   " + (cikti.splitlines()[0] if cikti else ""))
    if kod != 0:
        yaz("🔴 KOPYA TABANI KIRMIZI — kopya eksik kurulmuş; mutasyon KÖRLÜĞÜ ölçerdi.")
        yaz(cikti)
        return 1
    yaz()

    basarisiz = 0
    for ad, rel, eski, yeni, beklenen, izinli in MUTASYONLAR:
        kontrol = beklenen is None
        yaz(f"── {ad}")
        yaz(f"   dosya         : {rel}")
        yaz(f"   kırdığı kural : {beklenen if beklenen else '— (hiçbir yasa kırılmaz)'}")
        yaz(f"   beklenen      : {'🟢 yeşil KALIR' if kontrol else '🔴 kırmızı (' + beklenen + ')'}")

        kopyayi_kur(kopya)
        yol = kopya / rel
        metin = yol.read_text(encoding="utf-8")
        n = metin.count(eski)
        if n != 1:
            yaz(f"   sonuç         : 🔴 UYGULANAMADI — çapa {n} kez geçiyor (sıfırıncı soru: mutasyon gerçekten uygulandı mı?)")
            basarisiz += 1
            yaz()
            continue
        mutant = metin.replace(eski, yeni, 1)
        yol.write_text(mutant, encoding="utf-8")
        yaz(fark(metin, mutant, rel))

        derlendi = parse_ok(yol) if yol.suffix == ".swift" else True
        kod, cikti = nobet(kopya)
        yanan = sorted(set(YASA_DESENI.findall(cikti)))

        if kontrol:
            tamam = kod == 0 and not yanan and derlendi
        else:
            tamam = (
                kod != 0
                and derlendi
                and beklenen in yanan
                and set(yanan) <= izinli
            )
        ilk = next((s.strip() for s in cikti.splitlines() if s.strip().startswith("✕")), "")
        yaz(f"   derlendi(parse): {derlendi} · rc={kod} · yanan yasa={yanan or '—'}")
        yaz(f"   sonuç         : {'✅' if tamam else '🔴'} "
            f"{'nöbet yeşil KALDI' if kod == 0 else 'nöbet KIRMIZI'}"
            + ("" if tamam else "  ← BEKLENDİĞİ GİBİ DEĞİL"))
        if ilk:
            yaz(f"   ilk bulgu     : {ilk}")
        if not tamam:
            basarisiz += 1
        yaz()

    # ── kapanış: canlı ağaç hâlâ yeşil mi (kopya yaklaşımında geri koyma
    #    YOKTUR; bu satır "dokunulmadı" iddiasının ölçümüdür) ─────────────
    kod, _ = nobet(IOS)
    yaz(f"M0 CANLI (kapanış)     → rc={kod} {'✅' if kod == 0 else '🔴'}")
    shutil.rmtree(kopya, ignore_errors=True)
    yaz(f"kopya silindi: {kopya}")
    yaz()

    mut = sum(1 for m in MUTASYONLAR if m[4] is not None)
    kon = len(MUTASYONLAR) - mut
    if basarisiz or kod != 0:
        yaz(f"🔴 {basarisiz} mutasyon beklendiği gibi davranmadı (canlı rc={kod}).")
        return 1
    yaz(f"✅ {mut} mutasyon + {kon} kontrol — hepsi beklendiği gibi; canlı ağaca dokunulmadı.")
    return 0


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: `tools/nobetler.sh` `sys.exit(main())`
# deseni taşıyan her .py'yi nöbet sayıp PARALEL koşar; bu betik bir nöbet değil
# bir KOŞUCUDUR ve `*_mutasyon.py` deseni nöbet listesine girerse kırmızı yanar.
# Elle koşum:  python3 tools/numbers/unvan_muhru_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
