#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÖKEN KAPISI — mutasyon sınavı (2026-09-10).

CANLI AĞACA DOKUNULMAZ: her mutasyon geçici bir KOPYA üstünde koşar.
Sebep tek değil iki: (a) canlı dosyayı bozup çökersem geri alamam,
(b) bu depoda ŞU AN kardeş bir hat aynı dosyalara (UserItem.swift) yazıyor —
canlı dosyayı yedekleyip geri yazmak onların yeni içeriğini EZERDİ.

Kopya `~/Documents/` altına kurulur ÇÜNKÜ nöbet sunucu deposunu
`IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer"` diye arar; kopyayı
başka yere koysaydım her mutasyon "sunucu bulunamadı" diye kırmızı yanardı
ve o kırmızı KURALI değil KÖRLÜĞÜ ölçerdi ([[feedback_vakum_basari]]).

Her satır ANINDA diske yazılır — `finally` öldürülen süreçte koşmaz.
"""
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path("/Users/ustareader/Documents/CryptoHighwayIOS")
KOPYA = Path("/Users/ustareader/Documents/koken-mutasyon-kopya")
LOG = IOS / "reports/koken-kapisi-mutasyon-2026-09-10.txt"

DOSYALAR = [
    "tools/ortak/kaynak.py",
    "tools/numbers/koken_kapisi_guard.py",
    "CryptoHighway/Components/Inventory/KokenKapisi.swift",
    "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift",
    "CryptoHighway/Model/KazanimIzi.swift",
    "CryptoHighway/Model/UserItem.swift",
]

HUCRE = "CryptoHighway/Components/Inventory/KokenKapisi.swift"
SAHNE = "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift"
MODEL = "CryptoHighway/Model/UserItem.swift"

# (ad, dosya, eski, yeni, beklenen_kirmizi, yasa)
MUTASYONLAR = [
    (
        "MB1 kanalsız kanal (EARNED_SEASON)",
        HUCRE,
        '    case olay  = "EARNED_EVENT"',
        '    case olay  = "EARNED_EVENT"\n    case sezon = "EARNED_SEASON"',
        True,
        "YASA-1 kanalsız içerik yok",
    ),
    (
        "MB2 kapalı kapıya rota",
        HUCRE,
        "        case .olay:  return .yok",
        "        case .olay:  return .lfa",
        True,
        "YASA-4 kapalı kapıya rota yok",
    ),
    (
        "MB3 decode ölümü (let ... = nil)",
        MODEL,
        "    var acquisition: String? = nil",
        "    let acquisition: String? = nil",
        True,
        "YASA-7 decode olmadan içerik yok",
    ),
    (
        # ⚠ DERLENEN MUTASYON: çağrı satırını yoruma almak sözdizimini kırardı
        # ve derlenmeyen mutasyon KANIT DEĞİLDİR. Bunun yerine gövde, geçerli
        # ve derlenen bir `EmptyView()` ile değiştirilir — hücre gerçekten
        # ÖLDÜRÜLÜR, dosya hâlâ ayrıştırılır.
        "MB4 ölü hücre (gövde EmptyView ile değiştirilir)",
        SAHNE,
        """            if KokenHucresi.gorunur(item.acquisition) {
                KokenHucresi(
                    acquisition: item.acquisition,
                    sourceLabel: item.sourceLabel
                ) { kapi in
                    // Perde ÖNCE kapanır: cover açıkken push edilen rota
                    // perdenin ARKASINA girerdi (emsal: IdentityClaimSheet,
                    // LongShortSheet — dismiss + asyncAfter).
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        kapi.yurut(router)
                    }
                }
            }""",
        "            EmptyView()",
        True,
        "YASA-5 ölü hücre yok",
    ),
    (
        "MB5 ham sunucu metni ekrana (jeton süzgeci sökülür)",
        HUCRE,
        "        return jeton(String(ham.dropFirst(bas.count)))",
        "        return String(ham.dropFirst(bas.count))",
        True,
        "YASA-6 serbest metin kapı açmaz",
    ),
    (
        "MB6 44pt normalize edilir",
        HUCRE,
        "        .frame(minHeight: 44, alignment: .leading)",
        "        .frame(minHeight: normalize(44), alignment: .leading)",
        True,
        "YASA-8 44 normalize edilmez",
    ),
    (
        "MB7 ikinci kafes (istemci kendi testini kurar)",
        HUCRE,
        "        KazanimIzi.coz(acquisition).rozetBasar",
        '        (acquisition ?? "").hasPrefix("EARNED_")',
        True,
        "YASA-2 kafes tek yerde",
    ),
    (
        "MB8 band kendi kapısını kurar (ortak fonksiyon atlanır)",
        SAHNE,
        "if KokenHucresi.gorunur(item.acquisition) {",
        'if (item.acquisition ?? "").hasPrefix("EARNED_") {',
        True,
        "YASA-5/2 kapı TEK fonksiyondur",
    ),
    (
        "KONTROL sicil satırı metni değişir",
        HUCRE,
        'case .dusus: return "IT FELL WHEN THE CHAIN CLOSED."',
        'case .dusus: return "IT FELL WHEN THE CHAIN HELD."',
        False,
        "— (hiçbir yasa kırılmaz)",
    ),
]


def yaz(satir: str) -> None:
    with LOG.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir, flush=True)


def kopyayi_kur() -> None:
    if KOPYA.exists():
        shutil.rmtree(KOPYA)
    for rel in DOSYALAR:
        hedef = KOPYA / rel
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(IOS / rel, hedef)


def kos() -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(KOPYA / "tools/numbers/koken_kapisi_guard.py")],
        capture_output=True,
        text=True,
        timeout=180,
    )
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    LOG.parent.mkdir(parents=True, exist_ok=True)
    LOG.write_text("", encoding="utf-8")
    yaz("═══ KÖKEN KAPISI — MUTASYON SINAVI · 2026-09-10 ═══")
    yaz(f"kopya: {KOPYA}")
    kopyayi_kur()

    rc, cikti = kos()
    yaz(f"\nM0 TABAN (kopya, mutasyonsuz): rc={rc}")
    yaz(f"   {cikti.splitlines()[0] if cikti else '(çıktı yok)'}")
    if rc != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı anlamsız, durduruldu.")
        return 1

    basarisiz = 0
    for ad, rel, eski, yeni, kirmizi_bekleniyor, yasa in MUTASYONLAR:
        yol = KOPYA / rel
        orij = yol.read_text(encoding="utf-8")
        if eski not in orij:
            yaz(f"\n{ad}: 🔴 UYGULANAMADI — çapa metni bulunamadı ({rel})")
            yaz("   (sıfırıncı soru: mutasyon gerçekten uygulandı mı?)")
            basarisiz += 1
            continue
        yol.write_text(orij.replace(eski, yeni, 1), encoding="utf-8")
        rc, cikti = kos()
        yol.write_text(orij, encoding="utf-8")

        oldu = (rc != 0) == kirmizi_bekleniyor
        isaret = "✅" if oldu else "🔴"
        yaz(f"\n{ad}")
        yaz(f"   kırdığı kural : {yasa}")
        yaz(f"   beklenen      : {'🔴 kırmızı' if kirmizi_bekleniyor else '✅ yeşil'}")
        yaz(f"   sonuç         : rc={rc} {isaret}")
        for s in cikti.splitlines()[:4]:
            yaz(f"      {s}")
        if not oldu:
            basarisiz += 1

    # Swift mutasyonları DERLENEBİLİR miydi — derlenmeyen mutasyon kanıt değildir.
    yaz("\n═══ DERLENEBİLİRLİK (swiftc -parse) ═══")
    for ad, rel, eski, yeni, _k, _y in MUTASYONLAR:
        if not rel.endswith(".swift"):
            continue
        yol = KOPYA / rel
        orij = yol.read_text(encoding="utf-8")
        if eski not in orij:
            continue
        yol.write_text(orij.replace(eski, yeni, 1), encoding="utf-8")
        p = subprocess.run(["swiftc", "-parse", str(yol)], capture_output=True, text=True)
        yol.write_text(orij, encoding="utf-8")
        yaz(f"   {ad}: swiftc -parse rc={p.returncode}"
            + ("" if p.returncode == 0 else f" — {p.stderr.strip().splitlines()[:1]}"))

    yaz(f"\n═══ HÜKÜM: {len(MUTASYONLAR)} deneme, {basarisiz} beklenmeyen sonuç ═══")
    shutil.rmtree(KOPYA, ignore_errors=True)
    return 1 if basarisiz else 0


if __name__ == "__main__":
    sys.exit(main())
