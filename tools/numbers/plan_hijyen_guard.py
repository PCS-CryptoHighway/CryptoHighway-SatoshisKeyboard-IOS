#!/usr/bin/env python3
"""
PLAN HİJYEN NÖBETİ — belge koda karşı BAYATLAYAMAZ (2026-08-21, envanter [212])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`docs/uzlastirilmis-plan-2026-08-11.md` §10 ("[ARAŞTIRILMADI] KALANLAR")
2026-08-11'de donmuştu. Kod 08-12 → 08-21 dalgalarıyla ilerledi ve 22 kalemin
10'u kapandı — ama belge hâlâ "araştırılmadı" diyordu. Yani belge her okuyanı
BİTMİŞ İŞE gönderiyordu; planın kendi kayıtlı en pahalı kusuru budur:
*"plan beni sürekli BİTMİŞ işe gönderiyordu."*

🔴 TEK SEFERLİK TEMİZLİK YETMEZ. Belge bir kez ayıklandı ve İKİ HAFTA sonra
yeniden bayatlar — çünkü onu bayatlatan şey kodun ilerlemesidir ve kod
ilerlemeye devam eder. Bu nöbet, belgedeki ÖLÇÜLEBİLİR iddiaları koda karşı
YENİDEN ÖLÇER: kod değişip belge değişmediyse KIRILIR ve hangi satırın
güncelleneceğini söyler.

⚠ Nöbetin işi belgeyi DOĞRU YAZMAK değil; belgenin SESSİZCE yanlışlaşmasını
önlemek. Kalemin kapanması iyi haberdir — ama yazıya geçmeden iyi haber değil.

═══ ÇİVİLENEN İDDİALAR (§10'da yazılı olanlar) ══════════════════════════════
Her biri belgede bir HÜKÜM olarak duruyor; burada karşılığı ölçülür.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"

SUNUCU_ADAYLARI = [
    IOS_KOK.parent / "CryptoH1" / "CryptoHighwayServer",
    IOS_KOK.parent / "CryptoHighwayServer",
]
PLAN_REL = Path("docs/uzlastirilmis-plan-2026-08-11.md")


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def isabet(desen: str, dosyalar: list[Path] | None = None) -> int:
    d = re.compile(desen)
    n = 0
    for y in dosyalar if dosyalar is not None else swift_dosyalari():
        n += len(d.findall(y.read_text(encoding="utf-8", errors="replace")))
    return n


def dosya(ad: str) -> Path | None:
    for y in swift_dosyalari():
        if y.name == ad:
            return y
    return None


def main() -> int:
    hepsi = swift_dosyalari()

    # ── 🔴 VAKUM 1: kaynak ağacı gerçekten okundu mu?
    # (Bu nöbetin ilk ölçümünde `grep --include=*.swift` zsh'te tırnaksız
    #  yazıldı, `no matches found` verdi ve HER KALEM 0 döndü. "0" o an
    #  "temiz" ile "bakamadım"ın aynı şekle sahip olduğu andı.)
    if len(hepsi) < 400:
        print(f"🔴 VAKUM: yalnız {len(hepsi)} swift dosyası görüldü (beklenen 500+) — yol yanlış.")
        return 1

    # ── 🔴 VAKUM 2: sayaç gerçekten sayıyor mu?
    if isabet(r"\bstruct\b") < 100:
        print("🔴 DEDEKTÖR KÖR: `struct` bile sayılamıyor.")
        return 1

    sunucu = next((a for a in SUNUCU_ADAYLARI if (a / PLAN_REL).exists()), None)
    if sunucu is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu deposundaki plan dosyası bulunamadı.")
        return 1
    plan = (sunucu / PLAN_REL).read_text(encoding="utf-8")

    b10 = plan[plan.index("## §10"):] if "## §10" in plan else ""
    if len(b10) < 2000:
        print("🔴 VAKUM: §10 bölümü bulunamadı ya da çok kısa — belge yeniden düzenlenmiş.")
        return 1

    ihlaller: list[str] = []

    def kural(no: str, kosul: bool, mesaj: str) -> None:
        if not kosul:
            ihlaller.append(f"§10 madde {no}: {mesaj}")

    # ── 6 · v3.mp4 gözlemci sızıntısı KAPALI kalmalı
    sv = dosya("SplashVideoView.swift")
    if sv is None:
        ihlaller.append("§10 madde 6: `SplashVideoView.swift` YOK — belge onu KAPANDI sayıyor.")
    else:
        g = sv.read_text(encoding="utf-8")
        # ⚠ "dosyada `removeObserver` GEÇİYOR MU" YETMEZ — mutasyon kaçtı:
        # `removeObserverXX` de o alt-dizeyi taşır. Kural, gözlemcinin
        # GERÇEKTEN kaldırıldığını görmeli: kurulan token ile kaldırılan
        # token EŞLEŞMELİ. (Aynı sınıf bu programda defalarca çıktı —
        # "gölgelenen kural = sınanmamış kural".)
        kurulan = re.search(r"(\w+)\s*=\s*NotificationCenter\.default\.addObserver", g)
        kural("6", kurulan is not None,
              "`addObserver` sonucu bir token'a atanmıyor — kaldırılacak bir tutamak kalmaz.")
        if kurulan:
            token = kurulan.group(1)
            kural("6", re.search(r"NotificationCenter\.default\.removeObserver\(\s*" + re.escape(token), g) is not None,
                  f"`{token}` gözlemcisi `removeObserver({token})` ile KALDIRILMIYOR → "
                  "sızıntı geri geldi, belge hâlâ '✅ KAPANDI' diyor.")
        kural("6", "object: nil" not in g,
              "joker `object: nil` gözlemcisi geri geldi; belge '✅ KAPANDI' diyor.")

    # ── 7 · `pushMaintenance` rotası ÖLÜ (çağıran 0). Çağıran doğarsa belge yanlışlaşır.
    cagri = isabet(r"pushMaintenance\(") - isabet(r"func pushMaintenance\(")
    kural("7", cagri == 0,
          f"`pushMaintenance` artık {cagri} yerden çağrılıyor — belge 'rota ÖLÜ' diyor. "
          "Rota canlandıysa N-11'in düzeltmesi de artık ulaşılabilir demektir; ikisi de güncellenmeli.")

    # ── 8 · SE taşma turu: belge iki sheet'i AÇIK sayıyor. Düzeltilirlerse belge güncellenmeli.
    for ad, yuk in (("SwitchAccountSheet.swift", "280"), ("DeleteItemSheet.swift", "380")):
        y = dosya(ad)
        if y is None:
            continue
        varmi = yuk in y.read_text(encoding="utf-8")
        kural("8", not varmi,
              f"{ad} artık {yuk}pt taşıyor — SE taşma kalemi kapanmış ama belge hâlâ '🔴 AÇIK' diyor.")

    # ── 13 · "IN 14 DAYS" rozeti SÖKÜLÜ kalmalı
    kural("13", isabet(r"IN 14 DAYS") == 0,
          "`IN 14 DAYS` rozeti geri geldi — belge '✅ KAPANDI' diyor. "
          "Rozet, oyunda karşılığı olmayan bir rampayı vaat ediyordu.")

    # ── 15 · RelicLore [K] mührü YERİNDE kalmalı
    rl = dosya("RelicLore.swift")
    if rl is None:
        ihlaller.append("§10 madde 15: `RelicLore.swift` YOK — belge [K] mührünü KAPANDI sayıyor.")
    else:
        g = rl.read_text(encoding="utf-8")
        kural("15", ("ÇEVRİLMEZ" in g) or ("[K]" in g),
              "`RelicLore` [K] mührü silinmiş — sınıflandırma kaydı yoksa kalem yeniden açılır.")

    # ── 17 · `lfa:state_update` TAP BAŞINA gidiyor (batch/throttle YOK).
    #    Bir throttle eklenirse 120Hz hesabı DEĞİŞİR ve belge yanlışlaşır.
    sock = sunucu / "src/features/lfa/lfa.socket.ts"
    if not sock.exists():
        ihlaller.append("§10 madde 17: `lfa.socket.ts` YOK — frekans iddiası doğrulanamıyor.")
    else:
        g = sock.read_text(encoding="utf-8")
        kural("17", "lfa:state_update" in g,
              "`lfa:state_update` yayını `lfa.socket.ts`ten kalkmış — frekans iddiası bayat.")
        kural("17", not re.search(r"\bthrottle\b|\bdebounce\b|setInterval", g),
              "`lfa.socket.ts`e throttle/debounce/interval girmiş — belge 'TAP BAŞINA, batch yok' diyor. "
              "120Hz bütçesinin girdisi değişti, sayı güncellenmeli.")

    # ── 19 · `TransparentBlurView` canlı site sayısı = 3 (belge bu sayıyı yazıyor)
    #
    # ⚠ İLK YAZIMDA ÇIKARMA YANLIŞTI ve nöbet TABANDA KIRMIZI verdi:
    # `TransparentBlurView(` sayısından `struct TransparentBlurView` sayısını
    # düşüyordum — ama BİLDİRİM SATIRINDA PAREN YOK, yani hiç sayılmamıştı.
    # Fazla düşürüp 3'ü 2 gösteriyordu. (`func pushMaintenance(` çıkarması
    # AYNI ŞEKLİ taşır ama DOĞRUDUR: orada paren var.) Doğrusu: bildiren
    # dosyayı kapsam dışı bırakmak.
    tanim = dosya("TransparentBlurView.swift")
    kullanim = isabet(r"TransparentBlurView\(", [y for y in hepsi if y != tanim])
    kural("19", kullanim == 3,
          f"`TransparentBlurView` artık {kullanim} yerde (belge 3 diyor). "
          "Sayı değiştiyse hitch ölçümünün kapsamı da değişti.")

    # ── 20 · `Text(AttributedString)+strokeWidth` kullanımı YOK (premis askıda)
    kural("20", isabet(r"AttributedString[\s\S]{0,80}strokeWidth") == 0,
          "`Text(AttributedString)+strokeWidth` kullanılmaya başlanmış — "
          "belge 'premis askıda' diyor; R5-B yeniden açıldıysa kalem de açılmalı.")

    # ── SAYIM SATIRI belgede DURUYOR olmalı (bölüm elle budanırsa yakalanır)
    kural("sayım", re.search(r"22 kalem → ✅ \*\*10 kapandı\*\*", b10) is not None,
          "§10'un sayım satırı kaybolmuş/değişmiş — hüküm dağılımı belgeden okunamıyor.")

    if ihlaller:
        print(f"🔴 PLAN HİJYENİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print("\n   YAPILACAK: `docs/uzlastirilmis-plan-2026-08-11.md` §10'daki ilgili")
        print("   maddeyi ÖLÇÜLEN gerçeğe göre güncelle. Belge kodun gerisinde kalamaz.")
        return 1

    print("✅ PLAN HİJYENİ TEMİZ")
    print(f"   · {len(hepsi)} swift dosyası okundu (vakum korumalı)")
    print("   · §10'un ölçülebilir 8 iddiası koda karşı doğrulandı")
    print("   · kapanan kalemler kapalı, açık kalemler açık — belge kodla aynı şeyi söylüyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
