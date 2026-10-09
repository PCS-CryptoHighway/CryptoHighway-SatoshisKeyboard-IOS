#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
KANIT KOZMETİKLERİ — MUTASYON KOŞUCUSU (indeks:21.6, 2026-09-10)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR. `nobetler.sh` nöbeti bir ÇIKIŞ
DESENİNDEN tanır ve bu dosya o deseni BİLEREK kullanmıyor
(`raise SystemExit(...)`); girseydi nöbet sayısı yalan söylerdi ve bu
koşucu suite paralel girip öteki nöbetlerin okuduğu ağacı oyardı.

⚠ CANLI AĞACA DOKUNULMAZ. Her mutasyon geçici bir GÖLGE KOPYA üstünde
koşar; gölgede geri yazma diye bir adım YOKTUR (21.2 dersi: alet kendi
kanıtını kirletmişti). Yine de koşu başında canlı dosyaların BİREBİR
yedeği diske yazılır (`karne/kanit-kozmetikleri/yedek/`): öldürülen bir
süreçte `finally` koşmaz; diskteki yedek koşmaya ihtiyaç duymaz.

⚠ SONUÇ HER ADIMDA DİSKE YAZILIR — `finally` öldürülen süreçte koşmaz.

⚠ SIFIRINCI SORU HER MUTASYONDA: gerçekten UYGULANDI mı? Metin
değişmediyse adım `UYGULANMADI` sayılır ve BAŞARISIZDIR — yeşil kalan bir
mutasyonun en ucuz sebebi hiç uygulanmamış olmasıdır.

⚠ PARSE ≠ DERLEME. Her Swift mutasyonu `swiftc -parse`ten geçer; parse
düşerse adım "SÖZDİZİMİ BOZUK" damgası alır ve sayılmaz. Ama parse geçen
kod derlenen kod DEĞİLDİR — ilk kesim `sayacMetni`de `@ViewBuilder`
içinde atama yapıyordu, parse geçti, `xcodebuild` düştü ("type '()' cannot
conform to 'View'"). Canlı ağacın DERLEME kanıtı bu koşucunun işi değil:
içerik paketi §6 `xcodebuild` sim derlemesinin sonucunu taşır.

⚠ KIRMIZI YETMEZ, DOĞRU YASADAN KIRMIZI: yanan `Yn` etiketleri beklenenle
karşılaştırılır; yalnız beklenen yasa yandıysa adım `TEK YASA` damgası
alır. Kelime sınırıyla (`\\bY1\\b`) — `Y10`, `Y1` sayılmaz.

Kullanım:  python3 tools/numbers/kanit_kozmetikleri_mutasyon.py
"""
from __future__ import annotations

import re
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = "tools/numbers/kanit_kozmetikleri_guard.py"
GUN = date.today().isoformat()
RAPOR = KOK / "reports" / f"kanit-kozmetikleri-mutasyon-{GUN}.txt"
KARNE_DIZIN = KOK / "karne" / "kanit-kozmetikleri"
YEDEK = KARNE_DIZIN / "yedek"

MODEL = "CryptoHighway/Components/Kanit/KanitKozmetikleri.swift"
METIN = "CryptoHighway/Components/Kanit/KanitMetin.swift"
YUZEY = "CryptoHighway/Components/Kanit/KanitRafiView.swift"
TIP = "CryptoHighway/Components/Kanit/KanitTip.swift"
SAYFA = "CryptoHighway/View/Main/Profile/ProfileSubViews/KanitKozmetikleriView.swift"
ROTA = "CryptoHighway/Routing/MainFlowRouter.swift"
PROFIL = "CryptoHighway/View/Main/Profile/Profile.swift"
EN = "CryptoHighway/Localization/en.lproj/Kanit.strings"
TR = "CryptoHighway/Localization/tr.lproj/Kanit.strings"
CANLI_DOSYALAR = (MODEL, METIN, YUZEY, TIP, SAYFA, ROTA, PROFIL, EN, TR)

# (ad, kırması beklenen yasa, açıklama, [(dosya, aranan, yerine, hepsi), ...])
# aranan=None ⇒ dosya SİLİNİR (vakum mutasyonu).
MUTASYONLAR = [
    ("M1", "Y1",
     "yaldız rafının kanal kaynağı sunucuda OLMAYAN bir dosyaya çevrilir — raf kanalsız kalır",
     [(MODEL,
       'case .yaldiz: return "src/features/user/item/identity-mastery.service.ts"',
       'case .yaldiz: return "src/features/sezon/sezon.dilimi.ts"', False)]),
    ("M2", "Y3",
     "kilitli karonun kesik çizgisi brandGold olur — hedef, kanıt rengini giyer",
     [(YUZEY,
       "                        Color.colorTextMutedDark2.opacity(0.35),\n"
       "                        style: StrokeStyle(lineWidth: 1, dash: [3, 3])",
       "                        Color.brandGold.opacity(0.35),\n"
       "                        style: StrokeStyle(lineWidth: 1, dash: [3, 3])", False)]),
    ("M3", "Y2",
     "yaldız eşiği koddan koparılıp literal 25 yazılır — sunucu eşiği değişince ekran yalan söyler",
     [(YUZEY,
       'return KanitMetin.tf("kanit.cond.gilt", zincir, IdentityAppearanceSlot.ustaEsik)',
       'return KanitMetin.tf("kanit.cond.gilt", zincir, 25)', False)]),
    ("M4", "Y5",
     "mühür kuralına 'last chance' girer (EN + yedek birlikte, ayna bozulmadan)",
     [(EN,
       '"kanit.rule.seal" = "Be on the board when the period closes.',
       '"kanit.rule.seal" = "Last chance — be on the board when the period closes.', False),
      (METIN,
       '"kanit.rule.seal": "Be on the board when the period closes.',
       '"kanit.rule.seal": "Last chance — be on the board when the period closes.', False)]),
    ("M5", "Y7",
     "varış animasyonu RDL kapısının dışına taşınır — Reduce Motion sözü tutulmaz",
     [(YUZEY,
       "                    .animation(\n"
       "                        RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))),\n"
       "                        value: varildi\n"
       "                    )",
       "                    .animation(.easeInOut(duration: 0.3), value: varildi)", False)]),
    ("M6", "Y8",
     "rota sayfayı kurmaz — derlenir, kimse ulaşamaz, raf ölü içerik olur",
     [(ROTA,
       "            case .kanitKozmetikleri: KanitKozmetikleriView()\n",
       "", False)]),
    ("M7", "Y6",
     "yüzey kilitli karoları süzer — hedef gizlenir",
     [(YUZEY,
       "                ForEach(raf.karolar) { karo in",
       "                ForEach(raf.karolar.filter { $0.durum != .kilitli }) { karo in", False)]),
    ("M8", "Y4",
     "kilitli kapı metnine Gold bedeli girer — eşik fiyata döner",
     [(TR,
       '"kanit.gate.forge" = "QUANTUM REFORGE\'U AÇ";',
       '"kanit.gate.forge" = "QUANTUM REFORGE\'U AÇ — 4.999 Gold ile aç";', False)]),
    ("M9", "Y9",
     "yedek EN gövdesi tablodan ayrışır — iki gerçek doğar",
     [(METIN,
       '"kanit.state.earned": "EARNED",',
       '"kanit.state.earned": "OWNED",', False)]),
    ("M10", "Y11",
     "kilitli karo VoiceOver'a düğme demez — kapı sesli okumada kaybolur",
     [(YUZEY,
       "        .accessibilityAddTraits(.isButton)\n",
       "", False)]),
    ("M11", "Y10",
     "kazanılmış karoya tap jesti eklenir — tap zone'a jest ASLA",
     [(YUZEY,
       "        .background(acikZemin)\n",
       "        .background(acikZemin)\n        .onTapGesture { }\n", False)]),
    ("M12", "Y0",
     "TR tablosu silinir — ölçülecek gövde yok, nöbet VAKUM der (yeşil sayamaz)",
     [(TR, None, None, False)]),
    ("M13", "Y12",
     "sayaç puntosu sabit boyuta döner — Dynamic Type kapısı atlanır",
     [(YUZEY,
       ".font(KanitTip.mono(9, weight: .bold, olcek: dinamikTip))",
       ".font(.system(size: normalize(9), weight: .bold, design: .monospaced))", False)]),
]

# KONTROL örnekleri — YEŞİL kalmalı; kırılırsa nöbet FAZLA hassastır.
KONTROLLER = [
    ("MK1", "zararsız yerel ad değişikliği (davranış aynı)",
     [(YUZEY, "baslikBlogu", "baslikBloguK", True)]),
    ("MK2", "YORUMDA çıplak withAnimation + fiyat sözcükleri — yorum kodu taklit eder, nöbet yorumu ayıklar",
     [(YUZEY,
       "import SwiftUI\n",
       "import SwiftUI\n"
       "// örnek (YORUM, KOD DEĞİL): withAnimation(.easeInOut(duration: 0.3)) · price · purchase · P1X\n",
       False)]),
]

YASA_ETIKETI = re.compile(r"\bY\d+\b")


def golge_kur() -> Path:
    hedef = Path(tempfile.mkdtemp(prefix="kanit-kozmetik-"))
    shutil.copytree(KOK / "CryptoHighway", hedef / "CryptoHighway", symlinks=True)
    (hedef / "tools" / "numbers").mkdir(parents=True, exist_ok=True)
    # 🔴 `.orijinal` soneki: keşif deseni taşıyan bir kopya `tools/numbers/`
    # altında `*.py` adıyla dururken nöbet sayılır (2026-09-10 üçüncü ısırış).
    shutil.copy2(KOK / NOBET, hedef / (NOBET + ".orijinal"))
    return hedef


def kos(golge: Path) -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(KOK / NOBET), "--kok", str(golge)],
        capture_output=True, text=True, timeout=180,
    )
    return p.returncode, (p.stdout + p.stderr).strip()


def parse_gecer(yol: Path) -> bool:
    if yol.suffix != ".swift" or not yol.exists():
        return True
    p = subprocess.run(["xcrun", "swiftc", "-parse", str(yol)], capture_output=True, text=True, timeout=120)
    return p.returncode == 0


def yaz(satir: str) -> None:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def yedek_al() -> int:
    """Canlı dosyaların birebir kopyası — koşudan ÖNCE, diske."""
    if YEDEK.exists():
        shutil.rmtree(YEDEK)
    n = 0
    for d in CANLI_DOSYALAR:
        kaynak = KOK / d
        if not kaynak.is_file():
            continue
        hedef = YEDEK / d
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(kaynak, hedef)
        n += 1
    return n


def uygula(golge: Path, duzenlemeler) -> tuple[bool, str]:
    """Tüm düzenlemeleri uygular; biri bile uygulanmazsa (False, sebep)."""
    for dosya, aranan, yerine, hepsi in duzenlemeler:
        yol = golge / dosya
        if aranan is None:
            if not yol.is_file():
                return False, f"silinecek dosya zaten yok: {dosya}"
            yol.unlink()
            continue
        ham = yol.read_text(encoding="utf-8")
        if aranan not in ham:
            return False, f"çapa bulunamadı: {dosya} :: {aranan[:60]!r}"
        yeni = ham.replace(aranan, yerine) if hepsi else ham.replace(aranan, yerine, 1)
        if yeni == ham:
            return False, f"dosya değişmedi: {dosya}"
        yol.write_text(yeni, encoding="utf-8")
        if not parse_gecer(yol):
            return False, f"SÖZDİZİMİ BOZUK (swiftc -parse düştü): {dosya}"
    return True, ""


def main() -> int:
    RAPOR.parent.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    yedek_sayisi = yedek_al()
    yaz(f"KANIT KOZMETİKLERİ — MUTASYON KARNESİ · {GUN}")
    yaz(f"nöbet: {NOBET}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)} ({yedek_sayisi} dosya, koşudan önce, birebir)")
    yaz("yöntem: her mutasyon geçici GÖLGE kopyada; canlı ağaca dokunulmaz; Swift mutasyonu `swiftc -parse`")
    yaz("=" * 78)

    golge = golge_kur()
    rc, cikti = kos(golge)
    yaz(f"M0   gölge ağaç · rc={rc} · {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    yaz(f"     {cikti.splitlines()[0] if cikti else '(çıktı yok)'}")
    shutil.rmtree(golge, ignore_errors=True)
    if rc != 0:
        yaz("🔴 M0 kırmızı — mutasyon koşulamaz (taban bozuk)")
        return 1

    basarisiz = 0
    tek_yasa = 0
    for ad, yasa, aciklama, duzenlemeler in MUTASYONLAR:
        golge = golge_kur()
        ok, sebep = uygula(golge, duzenlemeler)
        if not ok:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — {sebep}")
            basarisiz += 1
            shutil.rmtree(golge, ignore_errors=True)
            continue
        rc, cikti = kos(golge)
        yanan = sorted(set(YASA_ETIKETI.findall(cikti)), key=lambda s: int(s[1:]))
        yakalandi = rc != 0 and yasa in yanan
        tek = yakalandi and yanan == [yasa]
        if tek:
            tek_yasa += 1
        if yakalandi:
            durum = "🔴 KIRMIZI (beklenen)" + (" · TEK YASA" if tek else f" · yanan={','.join(yanan)}")
        else:
            durum = f"🟢 YEŞİL KALDI — KANIT DEĞİL (rc={rc}, yanan={','.join(yanan) or '—'})"
            basarisiz += 1
        yaz(f"{ad:<4} {durum} · bekle={yasa} · parse OK")
        yaz(f"     kırdığı kural: {aciklama}")
        for s in cikti.splitlines():
            if re.search(r"\b" + yasa + r"\b", s) or s.startswith("✕"):
                yaz(f"     {s.strip()}")
        shutil.rmtree(golge, ignore_errors=True)

    for ad, aciklama, duzenlemeler in KONTROLLER:
        golge = golge_kur()
        ok, sebep = uygula(golge, duzenlemeler)
        if not ok:
            yaz(f"{ad:<4} 🔴 UYGULANMADI — {sebep}")
            basarisiz += 1
        else:
            rc, cikti = kos(golge)
            if rc == 0:
                yaz(f"{ad:<4} 🟢 YEŞİL (beklenen) · {aciklama}")
            else:
                yaz(f"{ad:<4} 🔴 KIRMIZI — kontrol örneği kırıldı, nöbet FAZLA hassas")
                yaz(f"     {cikti}")
                basarisiz += 1
        shutil.rmtree(golge, ignore_errors=True)

    # M0' — canlı ağaç el değmeden aynı mı (gölge disiplini kanıtı)
    rc, cikti = kos(KOK)
    yaz(f"M0'  canlı ağaç · rc={rc} · {'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    degisen = [d for d in CANLI_DOSYALAR
               if (KOK / d).is_file() and (YEDEK / d).is_file()
               and (KOK / d).read_bytes() != (YEDEK / d).read_bytes()]
    yaz(f"     canlı ↔ yedek: {'BİREBİR' if not degisen else 'FARKLI → ' + ', '.join(degisen)}")

    yaz("=" * 78)
    yaz(f"SONUÇ · mutasyon {len(MUTASYONLAR)} · tek-yasa {tek_yasa} · kontrol {len(KONTROLLER)} · başarısız {basarisiz}")
    KARNE_DIZIN.mkdir(parents=True, exist_ok=True)
    shutil.copy2(RAPOR, KARNE_DIZIN / f"karne-{GUN}.txt")
    return 0 if basarisiz == 0 and rc == 0 and not degisen else 1


if __name__ == "__main__":
    raise SystemExit(main())
