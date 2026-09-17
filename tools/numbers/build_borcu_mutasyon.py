#!/usr/bin/env python3
"""BUILD BORCU NÖBETİ — MUTASYON SINAVI (2026-09-17 · hüküm 21.280)

Nöbetin başlığı üç mutasyonu ADIYLA sayıyordu (MB1/MB2/MB3) ama KOŞUCUSU
yoktu: yani "mutasyon kanıtı" bir CÜMLEYDİ, bir ölçüm değil. Bugün çapa
değiştiği için (sabit pencere → içerik) kanıt da gerçek olmak zorunda.

En önemlisi MB3: 200'lük pencereyi GERİ KOYAR. Bugün ölçüldü — çıpa
(`TestFlight 388`) 201 commit geride; pencere geri gelirse nöbet yine KÖR
kalır ve "desen yok" der. O mutasyon kırmızı yanmıyorsa onarım bir süstür.

KONTROL: yalnız yorum değişir — yeşil kalmalı.

Koşum:  python3 tools/numbers/build_borcu_mutasyon.py
Karne:  tools/numbers/build-borcu-mutasyon-karnesi.txt
"""
import shutil
import subprocess
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "tools/numbers/build_borcu_guard.py"


def kos() -> tuple[str, str]:
    """Nöbeti koşar. Çıkış 0 = YEŞİL, değilse KIRMIZI (ilk satır kanıt)."""
    r = subprocess.run(
        ["python3", str(HEDEF)], cwd=KOK, capture_output=True, text=True
    )
    ilk = (r.stdout.strip().splitlines() or [""])[0][:110]
    return ("YEŞİL" if r.returncode == 0 else "KIRMIZI"), f"çıkış {r.returncode} · {ilk}"


MUTASYONLAR = [
    (
        "MB1 · kod yolları listesi boşaltılır (dedektör kör)",
        "VAKUM · kural kümesi",
        '    "CryptoHighway.xcodeproj/project.pbxproj",\n',
        "",
    ),
    (
        "MB2 · build deseni bozulur (TestFlight sözcüğü kaybolur)",
        "VAKUM · desen",
        r'BUILD_DESENI = r"chore\(build\): TestFlight ([0-9]+)"',
        r'BUILD_DESENI = r"chore\(build\): Yukleme ([0-9]+)"',
    ),
    (
        "MB3 · 200'LÜK PENCERE GERİ KONUR (çıpa 201 geride — nöbet körleşir)",
        "ÇAPA · sayı değil içerik",
        '    ham = git("log", "--format=%cI\\t%h\\t%s")',
        '    ham = git("log", "-200", "--format=%cI\\t%h\\t%s")',
    ),
]

KONTROL = (
    "KONTROL · yalnız yorum değişir",
    "# TALEP-57 defteri — `device-deploy.sh` başarılı kurulumda yazar (`<build> <ISO>`).",
    "# TALEP-57 defteri. (kontrol mutasyonu — yalnız bu yorum değişti)",
)


def main() -> None:
    ham = HEDEF.read_text(encoding="utf-8")
    yedek = HEDEF.with_suffix(".py.MUT.YEDEK")
    shutil.copy2(HEDEF, yedek)
    karne: list[str] = []
    try:
        taban, taban_kanit = kos()
        karne.append(f"TABAN (mutasyonsuz) → {taban} · {taban_kanit}")
        print(karne[-1], flush=True)

        for ad, yasa, eski, yeni in MUTASYONLAR:
            if ham.count(eski) != 1:
                karne.append(f"❌ {ad} → ÇAPA BULUNAMADI ({ham.count(eski)} kez) · yasa {yasa}")
                print(karne[-1], flush=True)
                continue
            HEDEF.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            hukum, kanit = kos()
            HEDEF.write_text(ham, encoding="utf-8")
            isaret = "✅" if hukum == "KIRMIZI" else "❌"
            karne.append(f"{isaret} {ad} [{yasa}] → {hukum} · {kanit}")
            print(karne[-1], flush=True)

        ad, eski, yeni = KONTROL
        if ham.count(eski) != 1:
            karne.append(f"❌ {ad} → ÇAPA BULUNAMADI ({ham.count(eski)} kez)")
        else:
            HEDEF.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            hukum, kanit = kos()
            HEDEF.write_text(ham, encoding="utf-8")
            isaret = "✅" if hukum == taban else "❌"
            karne.append(f"{isaret} {ad} → {hukum} (taban {taban}) · {kanit}")
        print(karne[-1], flush=True)
    finally:
        shutil.copy2(yedek, HEDEF)
        yedek.unlink()
        assert HEDEF.read_text(encoding="utf-8") == ham, "GERİ ALINAMADI"

    isirdi = sum(1 for s in karne[1:-1] if s.startswith("✅"))
    ozet = f"\nKARNE: {isirdi}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı · kontrol {karne[-1][0]}"
    print(ozet)
    (KOK / "tools/numbers/build-borcu-mutasyon-karnesi.txt").write_text(
        "BUILD BORCU NÖBETİ — MUTASYON KARNESİ (2026-09-17 · hüküm 21.280)\n"
        "Hedef: tools/numbers/build_borcu_guard.py (koşucu: nöbetin KENDİSİ)\n"
        "MB3 200'lük pencereyi geri koyar — çıpa 201 commit geride olduğu için\n"
        "nöbet körleşir. O mutasyon kırmızı yanmıyorsa onarım bir süstür.\n\n"
        + "\n".join(karne)
        + ozet
        + "\n",
        encoding="utf-8",
    )
    print("→ karne: tools/numbers/build-borcu-mutasyon-karnesi.txt")


if __name__ == "__main__":
    main()
