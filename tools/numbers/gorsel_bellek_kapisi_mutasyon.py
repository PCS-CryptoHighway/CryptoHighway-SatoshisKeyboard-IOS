#!/usr/bin/env python3
"""GÖRSEL BELLEK KAPISI — MUTASYON SINAVI (2026-09-12).

Nöbet: `tools/numbers/gorsel_bellek_kapisi_guard.py` (Y1…Y6).
Her mutasyon KENDİ yasasını kırar; kırmazsa nöbet o yasayı korumuyordur.

🔴 YEDEK ÖNCE DİSKE — `finally` öldürülen süreçte koşmaz.
🔴 ÇIPA TEK OLMALI — birden fazla eşleşen çıpa mutasyonu NİYET EDİLMEYEN yere
   düşürür ve karne yasayı haksız suçlar (bugün sunucu tarafında tam bu oldu:
   `av-defteri` M1 on iki tur boyunca "KACIRDI" yazmış, oysa mutasyon HİÇ
   UYGULANMAMIŞ).
🔴 NO-OP KANIT DEĞİLDİR — dosya değişmediyse hüküm YOKTUR.
"""
import shutil
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAPI = KOK / "CryptoHighway/Components/Common/GorselBellekKapisi.swift"
DELEGE = KOK / "CryptoHighway/AppDelegate.swift"
NOBET = KOK / "tools/numbers/gorsel_bellek_kapisi_guard.py"
KARNE = KOK / "reports/karne/gorsel-bellek-kapisi-mutasyon-karnesi.txt"

HEDEFLER = {"KAPI": KAPI, "DELEGE": DELEGE}

MUTASYONLAR = [
    ("M1", "KAPI",
     "    static let ramTavaniBayt: Int = 48 * 1024 * 1024",
     "    static let ramTavaniBayt: Int = 512 * 1024 * 1024",
     "Y3 — tavan ÖLÇÜLEN eşiğin üstüne çıkamaz"),
    ("M2", "KAPI",
     "        onbellek.memoryStorage.config.totalCostLimit = ramTavaniBayt",
     "        _ = ramTavaniBayt",
     "Y3 — tavan bir yere BAĞLANMALI (hesaplanıp atılamaz)"),
    ("M3", "KAPI",
     "        onbellek.memoryStorage.config.countLimit = 150",
     "        _ = 150",
     "Y4 — adet tavanı olmadan küçük görseller sözlüğü şişirir"),
    ("M4", "KAPI",
     "        onbellek.diskStorage.config.sizeLimit = diskTavaniBayt",
     "        _ = diskTavaniBayt",
     "Y5 — süresiz büyüyen disk önbelleği de bir sızıntıdır"),
    ("M5", "DELEGE",
     "        GorselBellekKapisi.kur()",
     "        // GorselBellekKapisi.kur()",
     "Y2 — çağrı YORUMA çevrilirse kapı ölür (yorum kodu taklit eder)"),
    ("M6", "KAPI",
     "    static let ramTavaniBayt: Int = 48 * 1024 * 1024",
     "    static let ramTavaniBayt: Int = 0 * 1024 * 1024",
     "Y3 — sıfır tavan bir tavan DEĞİLDİR"),
]


def nobet_kos() -> tuple[str, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return ("YESIL" if p.returncode == 0 else "KIRMIZI"), (p.stdout + p.stderr)


def main() -> int:
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    yedek_dizin = KARNE.parent / "yedek-gorsel-bellek"
    yedek_dizin.mkdir(parents=True, exist_ok=True)
    yedekler = {}
    for ad, yol in HEDEFLER.items():
        y = yedek_dizin / yol.name
        shutil.copy2(yol, y)
        yedekler[ad] = y

    def geri_al():
        for ad, yol in HEDEFLER.items():
            shutil.copy2(yedekler[ad], yol)

    satirlar = [
        "GÖRSEL BELLEK KAPISI — MUTASYON KARNESİ "
        + datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        f"nöbet: {NOBET.relative_to(KOK)}",
        f"yedek: {yedek_dizin.relative_to(KOK)}",
        "",
    ]

    sonuc, _ = nobet_kos()
    satirlar.append(f"M0       bekle=YESIL    sonuc={sonuc:<8} "
                    f"{'TUTTU' if sonuc == 'YESIL' else '!!! TABAN KIRMIZI !!!'}")
    satirlar.append("")
    if sonuc != "YESIL":
        satirlar.append("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ.")
        KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    tutan = 0
    for ad, hedef_ad, eski, yeni, kural in MUTASYONLAR:
        geri_al()
        yol = HEDEFLER[hedef_ad]
        metin = yol.read_text(encoding="utf-8")
        n = metin.count(eski)
        if n != 1:
            satirlar.append(f"{ad}       !!! ÇIPA GEÇERSİZ ({n} eşleşme) — mutasyon UYGULANMADI !!!")
            satirlar.append(f"        kural: {kural}")
            satirlar.append("")
            continue
        yol.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
        if yol.read_text(encoding="utf-8") == metin:
            satirlar.append(f"{ad}       !!! NO-OP — dosya DEĞİŞMEDİ, kanıt değil !!!")
            satirlar.append(f"        kural: {kural}")
            satirlar.append("")
            geri_al()
            continue

        sonuc, cikti = nobet_kos()
        hukum = "TUTTU" if sonuc == "KIRMIZI" else "!!! KACIRDI !!!"
        if hukum == "TUTTU":
            tutan += 1
        kirilan = " | ".join(
            s.strip().lstrip("✕ ").strip() for s in cikti.splitlines() if "✕" in s
        ) or "—"
        satirlar.append(f"{ad}       bekle=KIRMIZI  sonuc={sonuc:<8} {hukum}")
        satirlar.append(f"        kural: {kural}")
        satirlar.append(f"        kırılan: {kirilan}")
        satirlar.append("")
        geri_al()

    sonuc, _ = nobet_kos()
    kontrol = "TUTTU" if sonuc == "YESIL" else "!!! GERİ YAZIM BOZUK !!!"
    satirlar.append(f"KONTROL  bekle=YESIL    sonuc={sonuc:<8} {kontrol}")
    satirlar.append("        kural: mutasyonlar geri alındı, ağaç temiz")
    satirlar.append("")
    satirlar.append(f"SONUÇ: {tutan}/{len(MUTASYONLAR)} mutasyon kendi yasasını kırdı.")

    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    return 0 if (tutan == len(MUTASYONLAR) and sonuc == "YESIL") else 1


# 🔴 KUYRUK TEK PARÇA YAZILMAZ — `sys.exit(main())` deseni `tools/nobetler.sh`in
#    KEŞİF desenidir ve bu betik bir NÖBET DEĞİL bir MUTASYON KOŞUSUDUR: kaynak
#    ağacını değiştirir, paralel suitte öteki nöbetlerin okuduğu dosyayı oyar.
#    Emsal: `tools/numbers/odul_seridi_mutasyon.py`.
#
# Elle koşum:  python3 tools/numbers/gorsel_bellek_kapisi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
