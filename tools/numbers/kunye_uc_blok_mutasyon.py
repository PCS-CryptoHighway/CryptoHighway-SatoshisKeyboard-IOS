#!/usr/bin/env python3
"""
KÜNYE — ÜÇ BLOK · MUTASYON SINAVI (2026-09-10 · 21.6 · item-ailesi)

Nöbetin ISIRDIĞINI kanıtlar: her mutasyon KENDİ yasasını kırar, kontrol
örnekleri YEŞİL kalır; her mutasyon `swiftc -parse` ile ayrışır (derlenmeyen
mutasyon kanıt değildir).

═══ CANLI AĞACA YAZMAZ ═══════════════════════════════════════════════════════
Bu worktree'de aynı akşam başka eller de yazıyor (git status: yirmi küsur
başkasına ait değişiklik). Dosyalar GEÇİCİ BİR AĞACA kopyalanır, orada
bozulur; nöbet `KUNYE_KOK=<geçici>` ile ORAYA bakar. Canlı ağaç bir saniye
bile bozuk kalmaz; kanıtı karnede: canlı dosyaların SHA-256'sı koşu öncesi
ve sonrası birebir yazılır.

⚠ YEDEK YİNE DİSKE: `reports/kunye-uc-blok-mutasyon/*.orijinal` (gitignore'da
  `reports/**/*.orijinal`) — süreç ortada ölse bile "hangi kaynağı ölçtüm"
  sorusunun cevabı diskte durur. Karne: `reports/kunye-uc-blok-mutasyon/karne.txt`.

Kullanım: python3 tools/numbers/kunye_uc_blok_mutasyon.py
"""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/kunye_uc_blok_guard.py"

# Nöbetin okuduğu iOS dosyaları — göreli yol KORUNARAK kopyalanır.
GORELI = {
    "kunye": "CryptoHighway/Components/Inventory/KunyeUcBlok.swift",
    "metin": "CryptoHighway/Components/Inventory/KunyeMetin.swift",
    "sahne": "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift",
    "koken": "CryptoHighway/Components/Inventory/KokenKapisi.swift",
    "en": "CryptoHighway/Localization/en.lproj/Kunye.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Kunye.strings",
    "sicil_tr": "CryptoHighway/Localization/tr.lproj/Sicil.strings",
    "sicil_en": "CryptoHighway/Localization/en.lproj/Sicil.strings",
    "icerik": "ContentPacks/kunye/kunye-icerik.json",
}
SWIFT_PARSE = ("kunye", "metin", "sahne")

YEDEK = KOK / "reports/kunye-uc-blok-mutasyon"
GUNLUK = YEDEK / "karne.txt"

SAHNE = Path(tempfile.mkdtemp(prefix="kunye-sahne-"))


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()[:16]


def yaz(satir: str) -> None:
    print(satir)
    with GUNLUK.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")


def sahneyi_tazele() -> None:
    for rel in GORELI.values():
        hedef = SAHNE / rel
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, hedef)


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for ad, rel in GORELI.items():
        shutil.copy2(KOK / rel, YEDEK / f"{ad}.orijinal")


def nobet(sahnede: bool) -> tuple[int, str]:
    env = dict(os.environ)
    if sahnede:
        env["KUNYE_KOK"] = str(SAHNE)
    else:
        env.pop("KUNYE_KOK", None)
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                       cwd=str(KOK), env=env)
    return r.returncode, r.stdout + r.stderr


def ayrisir_mi() -> bool:
    for ad in SWIFT_PARSE:
        r = subprocess.run(["swiftc", "-parse", str(SAHNE / GORELI[ad])],
                           capture_output=True, text=True, cwd=str(KOK))
        if r.returncode != 0:
            return False
    return True


def degistir(ad: str, eski: str, yeni: str) -> bool:
    """SAHNEDEKİ kopyayı değiştirir — canlı dosyaya dokunmaz."""
    p = SAHNE / GORELI[ad]
    s = p.read_text(encoding="utf-8")
    if eski not in s:
        return False
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
    return True


def ikisini_degistir(a: tuple, b: tuple) -> bool:
    return degistir(*a) and degistir(*b)


def icerik_kanalsiz() -> bool:
    p = SAHNE / GORELI["icerik"]
    d = json.loads(p.read_text(encoding="utf-8"))
    if not d.get("tablo"):
        return False
    d["tablo"][0]["kanallar"] = []
    p.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return True


def kirilan_yasalar(cikti: str) -> str:
    yasalar = []
    for satir in cikti.splitlines():
        s = satir.strip()
        if s.startswith("✕ Y"):
            y = s[2:].split(" ")[0]
            if y not in yasalar:
                yasalar.append(y)
    return ",".join(yasalar) if yasalar else "—"


# (ad, yasa, uygulayıcı, beklenen_çıkış) — çıkış 1 = kırmızı, 0 = yeşil
MUTASYONLAR = [
    ("M1", "Y1 · dal kümesi sunucuyla ayrışamaz (ULTIMATE düşer)",
     lambda: degistir("kunye", '    case ultimateMaster = "ULTIMATE_MASTER"\n', ""), 1),
    ("M2", "Y3 · sunucu-çapa sayısı kayamaz (50 → 45)",
     lambda: degistir("kunye", "static let esitSeviyeBonusu = 50", "static let esitSeviyeBonusu = 45"), 1),
    ("M3", "Y4 · merdivenden basamak silinemez (ANCIENT düşer)",
     lambda: degistir("kunye", "[.standard, .paragon, .ancient, .primalAncient]",
                      "[.standard, .paragon, .primalAncient]"), 1),
    ("M4", "Y6 · kilitli basamak altın olamaz",
     lambda: degistir("kunye", "renk = Color.rdlSolukIkincil.opacity(0.35)", "renk = Color.brandGold"), 1),
    ("M5", "Y7 · künyeye dokunma kapısı giremez",
     lambda: degistir("kunye", "        .kunyeKabugu()\n        // Blok bir OKUMADIR",
                      "        .kunyeKabugu()\n        .onTapGesture { }\n        // Blok bir OKUMADIR"), 1),
    ("M6", "Y8 · yedek ile EN tablosu ayrışamaz",
     lambda: degistir("metin", '"kunye.block.play": "IN PLAY",', '"kunye.block.play": "IN PLAY.",'), 1),
    ("M7", "Y9 · ölçüm borcu açıkken hareket giremez",
     lambda: degistir("kunye", "        .foregroundStyle(renk)\n        .lineLimit(1)",
                      "        .foregroundStyle(renk)\n        .animation(.easeInOut(duration: 0.3), value: mevcutSira)\n        .lineLimit(1)"), 1),
    # M8 — sahte aciliyet: EN tablosu ve yedek BİRLİKTE bozulur ki Y8 aynası değil Y10 konuşsun.
    ("M8", "Y10 · sahte aciliyet dili giremez",
     lambda: ikisini_degistir(("en", '"kunye.hand.more" = "MORE OF THESE', '"kunye.hand.more" = "LAST CHANCE. MORE OF THESE'),
                              ("metin", '"kunye.hand.more": "MORE OF THESE', '"kunye.hand.more": "LAST CHANCE. MORE OF THESE')), 1),
    ("M9", "Y11 · künye sahneden sökülemez (ölü varış)",
     lambda: degistir("sahne", "            KunyeUcBlok(item: item)\n", "            EmptyView()\n"), 1),
    ("M10", "Y12 · sabit punto giremez",
     lambda: degistir("kunye", "            .font(.system(.caption2, design: .monospaced, weight: .black))\n            .tracking(1.5)",
                      "            .font(.system(size: normalize(8), weight: .black, design: .monospaced))\n            .tracking(1.5)"), 1),
    ("M11", "Y5 · önizleme düşünce künye susar, tahmin etmez",
     lambda: degistir("kunye", 'return [KunyeSatir(KunyeMetin.t("kunye.ladder.silent"), ton: .sessiz)]',
                      'return [KunyeSatir(KunyeMetin.t("kunye.ladder.reading"), ton: .sessiz)]'), 1),
    ("M12", "Y2 · tabloda kanalsız kalem olamaz", icerik_kanalsiz, 1),
    ("M13", "Y8 · TR'den anahtar düşemez (parite)",
     lambda: degistir("tr", '"kunye.hand.set.none" = "SET YOK · TEK BAŞINA DURUR";\n', ""), 1),
    ("M14", "Y2 · künye kanal satırını çizmeden duramaz",
     lambda: degistir("kunye",
                      '        satirlar.append(KunyeSatir(\n            KunyeMetin.t(item.consumable ? "kunye.hand.more.consumable" : "kunye.hand.more"),\n            ton: .sessiz\n        ))\n',
                      ""), 1),
    # M15 — kanal adı ikinci sözlüğe kayamaz: EN + yedek birlikte (Y8 değil Y2 konuşsun).
    ("M15", "Y2 · kanal adı KokenKanali sözlüğünden ayrılamaz",
     lambda: ikisini_degistir(("en", "THE LEADERBOARD'S TOP 25", "THE BOARD'S TOP 25"),
                              ("metin", "THE LEADERBOARD'S TOP 25", "THE BOARD'S TOP 25")), 1),
    ("M16", "Y13 · blok VoiceOver'a tek öğe olmaktan çıkamaz",
     lambda: degistir("kunye", "        .accessibilityElement(children: .combine)\n    }\n\n    private func baslikMetni",
                      "    }\n\n    private func baslikMetni"), 1),
    ("M17", "Y11 · sahneye ikinci 'ne yapar' hücresi dönemez",
     lambda: degistir("sahne", "            KunyeUcBlok(item: item)\n",
                      "            if let taslak = ItemBlueprint.from(itemCode: item.itemCode),\n"
                      "               let etki = taslak.statMetni(level: item.level) {\n"
                      "                statCell(taslak.statLabel.uppercased(), etki)\n"
                      "            }\n"
                      "            KunyeUcBlok(item: item)\n"), 1),
    ("M18", "Y6 · köken altını kazanım kapısından kopamaz",
     lambda: degistir("koken", "        KazanimIzi.coz(acquisition).rozetBasar\n    }", "        true\n    }"), 1),
    ("M19", "Y3 · rütbe dilimi REWARD_TABLE'dan kayamaz (4-10 → 4-11)",
     lambda: degistir("kunye", "static let rutbeParagon: (Int, Int) = (4, 10)", "static let rutbeParagon: (Int, Int) = (4, 11)"), 1),
    # M20 — dalsız eşyanın kilitli basamağı şartsız kalır (dilim satırı `nil` olur).
    ("M20", "Y4 · dalsız eşyanın kilitli basamağı şartsız kalamaz",
     lambda: degistir("kunye",
                      '        return KunyeMetin.tf("kunye.ladder.state.rank.band", KunyeSayi.tam(dilim.0), KunyeSayi.tam(dilim.1))',
                      '        return nil'), 1),
    # M21 — nötr seviye yeniden sayı basar ("Fire stacks cap at 0"): 0. gün kartının ilk cümlesi.
    ("M21", "Y5 · nötr seviye sayı basamaz (ZeroLaw)",
     lambda: degistir("kunye", '        if notr(level: level) { return KunyeMetin.t("kunye.effect.zero") }\n', ""), 1),
    # ── KONTROLLER ─────────────────────────────────────────────────────────
    # ── Y14 · KARAR 133 (b, d) · #330 ──────────────────────────────────────────
    ("M330a", "Y14 · Copy Scroll ① ortak «harcanır» satırına geri düşemez",
     lambda: degistir("kunye", 'KunyeMetin.t(KunyeCopyScroll.anahtar("kunye.effect.consumable", item.itemCode))',
                      'KunyeMetin.t("kunye.effect.consumable")'), 1),
    ("M330b", "Y14 · Copy Scroll ③ eşlemesi bedel satırına dönemez",
     lambda: degistir("kunye", 'case "kunye.hand.burn.spent":   return "kunye.hand.burn.spent.material"',
                      'case "kunye.hand.burn.spent":   return "kunye.hand.burn.spent"'), 1),
    ("M330c", "Y14 · TR Copy Scroll merdiveni «harcanır» diyemez",
     lambda: degistir("tr", "\"kunye.ladder.consumable.material\" = \"MERDİVEN YOK. REFORGE'DA TÜKETİLİR, TIRMANILMAZ.\";",
                      "\"kunye.ladder.consumable.material\" = \"MERDİVEN YOK. REFORGE'DA HARCANIR, TIRMANILMAZ.\";"), 1),
    ("M330d", "Y14 · TR feda satırına «yak-» dönemez",
     lambda: degistir("tr", '"kunye.hand.burn.none" = "Feda edilmez. Reforge bu adı almaz.";',
                      '"kunye.hand.burn.none" = "Yakılmaz. Reforge bu adı almaz.";'), 1),
    ("M330e", "Y14 · EN feda satırına «burn» dönemez (yedek + tablo birlikte)",
     lambda: ikisini_degistir(
         ("en", "\"kunye.hand.burn.material\" = \"Sacrificed only into its own name, and used up. At the target's level: +%@ on the roll.\";",
          "\"kunye.hand.burn.material\" = \"Burns only into its own name. At the target's level: +%@ on the roll.\";"),
         ("metin", "\"kunye.hand.burn.material\": \"Sacrificed only into its own name, and used up. At the target's level: +%@ on the roll.\",",
          "\"kunye.hand.burn.material\": \"Burns only into its own name. At the target's level: +%@ on the roll.\",")), 1),
    ("M330f", "Y14 · Gold/Boost bedel satırı «harcanır»dan çıkamaz",
     lambda: degistir("tr", '"kunye.hand.burn.spent" = "Reforge\'da harcanır. Malzeme değil, bedel.";',
                      '"kunye.hand.burn.spent" = "Reforge\'da tüketilir. Malzeme değil, bedel.";'), 1),
    ("M330g", "Y14 · içerik tablosu Copy Scroll ① ortak bedel satırına dönemez",
     lambda: degistir("icerik", '"blok1": "kunye.effect.consumable.material",', '"blok1": "kunye.effect.consumable",'), 1),
    ("M330h", "Y14 · içerik tablosu Copy Scroll ② «harcanır»a dönemez",
     lambda: degistir("icerik", '"blok2": "yok-tuketilir",', '"blok2": "yok-harcanir",'), 1),
    ("K1", "KONTROL · aralık değişikliği nöbeti tetiklemez",
     lambda: degistir("kunye", "VStack(alignment: .leading, spacing: normalizeHeight(8)) {\n            oyundaBlogu",
                      "VStack(alignment: .leading, spacing: normalizeHeight(9)) {\n            oyundaBlogu"), 0),
    ("K2", "KONTROL · yorumdaki yasak semboller kod sayılmaz",
     lambda: degistir("kunye", "import Combine\n",
                      "import Combine\n// LAST CHANCE · withAnimation(.easeInOut(duration: 0.3)) · Button { } · brandGold · "
                      "EmptyView() · .font(.system(size: 9)) · .refine( · statMetni( · onTapGesture\n"), 0),
    ("K3", "KONTROL · TR çevirisi serbesttir (yalnız anahtar/[K]/yer tutucu aynalanır)",
     lambda: degistir("tr", '"kunye.block.play" = "OYUNDA";', '"kunye.block.play" = "OYUN İÇİNDE";'), 0),
    ("K4", "KONTROL · sahnede alakasız aralık değişikliği",
     # ⚠ ÇAPA TAZELENDİ (2026-09-14): eskiden `normalizeHeight(10)` arıyordu.
     # Boşluk ölçeği süpürgesi (64 → 13 harf) bu satırı 10 → 8 yaptı ve
     # çapa ÇÜRÜDÜ. Kusur nöbette değil BAŞKA BİR TURUN süpürgesindeydi;
     # gözlenebilirlik kapısı ("mutasyon uygulandı mı?") onu yakaladı.
     lambda: degistir("sahne", "        VStack(alignment: .leading, spacing: normalizeHeight(8)) {\n            HStack(spacing: normalizeWidth(8)) {\n                // ZERO LAW",
                      "        VStack(alignment: .leading, spacing: normalizeHeight(12)) {\n            HStack(spacing: normalizeWidth(8)) {\n                // ZERO LAW"), 0),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    GUNLUK.write_text("", encoding="utf-8")
    yedekle()
    once = {ad: sha(KOK / rel) for ad, rel in GORELI.items()}
    yaz("KÜNYE — ÜÇ BLOK · mutasyon sınavı · 2026-09-10")
    yaz(f"YEDEK: {YEDEK.relative_to(KOK)}   SAHNE: $TMPDIR/{SAHNE.name}")   # karne kişisel yol taşımaz
    yaz("CANLI SHA-256 (önce): " + " ".join(f"{a}={h}" for a, h in once.items()))

    m0, _ = nobet(sahnede=False)
    yaz(f"M0  (temiz, CANLI ağaç)   → çıkış {m0}  [{'✅ yeşil' if m0 == 0 else '🔴'}]")
    if m0 != 0:
        yaz("🔴 M0 yeşil değil — mutasyon sınavı anlamsız, durduruldu.")
        return 2
    sahneyi_tazele()
    m0s, _ = nobet(sahnede=True)
    yaz(f"M0  (temiz, SAHNE kopyası) → çıkış {m0s}  [{'✅ yeşil' if m0s == 0 else '🔴'}]")
    if m0s != 0:
        yaz("🔴 Sahne kopyası yeşil değil — kopya ağaç nöbeti yanıltıyor, durduruldu.")
        return 2

    basarisiz = 0
    for ad, yasa, uygula, beklenen in MUTASYONLAR:
        sahneyi_tazele()
        if not uygula():
            yaz(f"{ad:4} {yasa}: 🔴 MUTASYON UYGULANAMADI (çapa metni bulunamadı) — "
                "sıfırıncı soru: mutasyon gerçekten uygulandı mı?")
            basarisiz += 1
            continue
        ayristi = ayrisir_mi()
        kod, cikti = nobet(sahnede=True)
        tamam = (kod == beklenen) and ayristi
        damga = "✅" if tamam else "🔴"
        yaz(f"{ad:4} {yasa}: çıkış {kod} (beklenen {beklenen}) · swiftc -parse "
            f"{'OK' if ayristi else 'BAŞARISIZ'} · kırılan={kirilan_yasalar(cikti)}  {damga}")
        if not tamam:
            basarisiz += 1
            for s in cikti.splitlines()[:6]:
                yaz("      | " + s)

    sonra = {ad: sha(KOK / rel) for ad, rel in GORELI.items()}
    yaz("CANLI SHA-256 (sonra): " + " ".join(f"{a}={h}" for a, h in sonra.items()))
    if once != sonra:
        yaz("🔴 CANLI AĞAÇ DEĞİŞTİ — bu betik canlıya yazmaz; değişen başka bir eldir "
            "ya da betik kırılmıştır. Karne geçersiz.")
        basarisiz += 1
    son, _ = nobet(sahnede=False)
    yaz(f"SON (canlı ağaç)          → çıkış {son}  [{'✅ yeşil' if son == 0 else '🔴'}]")
    if son != 0:
        basarisiz += 1

    shutil.rmtree(SAHNE, ignore_errors=True)
    yaz("")
    kontrol = sum(1 for m in MUTASYONLAR if m[3] == 0)
    if basarisiz:
        yaz(f"🔴 MUTASYON SINAVI: {basarisiz} kalem beklendiği gibi davranmadı.")
        return 1
    yaz(f"✅ MUTASYON SINAVI TAM: {len(MUTASYONLAR) - kontrol} mutasyon kendi yasasını kırdı, "
        f"{kontrol} kontrol yeşil kaldı, hepsi geçerli Swift, canlı ağaç el değmedi.")
    return 0


# ⚠ Bu betik bir SINAVDIR, nöbet değil: `tools/nobetler.sh` keşif deseni taşıyan
# her .py dosyasını nöbet sayıp paralel koşar ve `*_mutasyon.py` adlı bir dosya
# o deseni taşırsa süiti KIRMIZI yapar. Desen bu yüzden tek parça yazılmaz —
# ve bu yoruma da yazılmaz (keşif grep'i yorumu okur).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
