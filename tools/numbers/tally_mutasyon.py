#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE TALLY nöbetinin MUTASYON SINAVI (2026-09-10 · toplama-hatti).

Her mutasyon KENDİ yasasını kırar; üç KONTROL örneği yeşil KALMAK zorundadır.

⚠ CANLI AĞACA YAZMAZ: nöbetin okuduğu dosyalar geçici bir GÖLGE ağaca
  kopyalanır, orada bozulur, nöbet `--kok` ile oraya bakar. Canlı dosyaların
  SHA-256'sı koşu öncesi/sonrası karneye yazılır — birebir olmak zorunda.
⚠ YEDEK ÖNCE DİSKE: `finally` öldürülen süreçte KOŞMAZ. Orijinaller
  `karne/toplama-hatti/yedek/` altına mutasyondan ÖNCE kopyalanır.
⚠ SONUÇ ARTIMLI YAZILIR: karne her adımdan sonra diske eklenir, sonda değil.

Elle koşum:  python3 tools/numbers/tally_mutasyon.py
"""
import hashlib
import json
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/tally_icerik_guard.py"

ICERIK = "ContentPacks/toplama-hatti/toplama-hatti-icerik.json"
EN = "CryptoHighway/Localization/en.lproj/Tally.strings"
TR = "CryptoHighway/Localization/tr.lproj/Tally.strings"
METIN = "CryptoHighway/Components/Tally/TallyMetin.swift"
CEKIRDEK = "CryptoHighway/Components/Tally/TallyCekirdegi.swift"
SERIT = "CryptoHighway/Components/Tally/TallySeridi.swift"
SINAV = "tools/toplama-hatti/tally_cekirdek_sinav.swift"
ACH_VM = "CryptoHighway/ViewModel/AchievementsViewModel.swift"
COLOR = "CryptoHighway/Extensions&Enums/Color.swift"
YUZEYLER = Path.home() / ".claude/plans/piksel/yuzeyler.json"

# 🔴 (2026-10-02 · mutasyon süpürmesi) Gölge iki dosya eksik kuruluyordu ve M0
#   kırmızıydı: Tally CANLI olunca nöbet şeridin DIŞ ÇAĞIRANINI arar
#   (AchievementsView) ve çalışan sınav çekirdeği `BuyukHarf.swift` ile derler.
ACH_VIEW = "CryptoHighway/View/Main/Achievements/AchievementsView.swift"
BUYUK_HARF = "CryptoHighway/Utils/BuyukHarf.swift"
SD_EN = "CryptoHighway/Localization/en.lproj/Tally.stringsdict"
SD_TR = "CryptoHighway/Localization/tr.lproj/Tally.stringsdict"
DEFTER = "tools/numbers/tally_onaysiz_tr.txt"
MUHUR240 = "tools/numbers/tally_onay240.txt"
KOPYALANAN = [ICERIK, EN, TR, METIN, CEKIRDEK, SERIT, SINAV, ACH_VM, COLOR, ACH_VIEW, BUYUK_HARF, SD_EN, SD_TR, DEFTER, MUHUR240]

KARNE = KOK / "karne/toplama-hatti"
YEDEK = KARNE / "yedek"
RAPOR = KARNE / f"mutasyon-{date.today().isoformat()}.txt"


def sha(yol: Path) -> str:
    return hashlib.sha256(yol.read_bytes()).hexdigest()[:12]


def yaz(satir: str) -> None:
    with RAPOR.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")
    print(satir)


def golge_kur() -> Path:
    g = Path(tempfile.mkdtemp(prefix="tally-golge-"))
    for rel in KOPYALANAN:
        hedef = g / rel
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, hedef)
    shutil.copy2(YUZEYLER, g / "yuzeyler.json")
    return g


def nobet_kos(g: Path) -> tuple[int, str]:
    p = subprocess.run(
        [sys.executable, str(NOBET), "--kok", str(g), "--yuzeyler", str(g / "yuzeyler.json")],
        capture_output=True, text=True, cwd=str(KOK),
    )
    return p.returncode, p.stdout + p.stderr


def json_oku(g: Path) -> dict:
    return json.loads((g / ICERIK).read_text(encoding="utf-8"))


def json_yaz(g: Path, v: dict) -> None:
    (g / ICERIK).write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")


def degistir(g: Path, rel: str, eski: str, yeni: str) -> None:
    yol = g / rel
    m = yol.read_text(encoding="utf-8")
    if eski not in m:
        raise RuntimeError(f"mutasyon çapası bulunamadı: {rel} :: {eski[:60]}")
    yol.write_text(m.replace(eski, yeni, 1), encoding="utf-8")


# ── mutasyonlar (her biri KENDİ yasasını kırar) ─────────────────────────────

def m01(g):  # Y1 · aileden kanal silinir
    v = json_oku(g); v["aileler"][0].pop("kanal", None); json_yaz(g, v)

def m02(g):  # Y1 · kanal kanıtı sembolü uydurma
    v = json_oku(g); v["kanal_kanitlari"][2]["sembol"] = "export const GILD_THRESHOLDX"; json_yaz(g, v)

def m03(g):  # Y1 · gören oyuncudan kanal cümlesi kaldırılır (VoiceOver'da kalır)
    degistir(g, SERIT, '            Text(TallyMetin.t("tally.channel"))', '            Text(TallyMetin.t("tally.subtitle"))')

def m04(g):  # Y2 · nişan token brandCyan
    v = json_oku(g); v["sigiller"][0]["token"] = "brandCyan"; json_yaz(g, v)

def m05(g):  # Y2 · kilitli düğüme altın
    # çapa 2026-10-02: nötr token `colorTextMutedDark2` → `rdlSolukIkincil`
    degistir(g, SERIT, ".stroke(Color.rdlSolukIkincil.opacity(0.35), lineWidth: 1)", ".stroke(Color.brandGold, lineWidth: 1)")

def m06(g):  # Y3 · 1. düğüm 50 (JSON + Swift birlikte — ayna korunur, ulaşılabilirlik kırılır)
    v = json_oku(g); v["dugumler"][0]["esik"] = 50; json_yaz(g, v)
    degistir(g, CEKIRDEK, 'TallyDugumu(sira: 1, esik: 10, sigilId: "one-stroke")', 'TallyDugumu(sira: 1, esik: 50, sigilId: "one-stroke")')

def m07(g):  # Y3 · zincir eşiği başarım kataloğundan ayrışır (JSON + Swift)
    v = json_oku(g); v["aileler"][0]["basamaklar"][1]["esik"] = 15; json_yaz(g, v)
    degistir(g, CEKIRDEK, "(1, 10), (10, 20), (100, 40), (500, 60), (1000, 80),", "(1, 10), (15, 20), (100, 40), (500, 60), (1000, 80),")

def m08(g):  # Y4 · yüzey dururken durum PARK'a döner (ölü varış)
    # (2026-10-02) Tally CANLI indi; eski "PARK → CANLI + yüzey" yönü bugün meşru hâl.
    v = json_oku(g)
    if v.get("durum") != "CANLI" or not v.get("yuzey"):
        raise RuntimeError("m08 KURULAMADI — CANLI + dolu yüzey bekleniyordu")
    v["durum"] = "PARK-SUNUCU"; json_yaz(g, v)

def m09(g):  # Y4 · dış çağıran dururken şeride MÜHÜR geri konur
    # (2026-10-02) Eski yön "mühür dururken dış çağıran eklenir"di; mühür kalktı,
    # çağıran meşru. Aynı çift yönlü yasanın bugünkü yüzü: CANLI ama MÜHÜRLÜ.
    degistir(g, SERIT, "import SwiftUI\n", "import SwiftUI\n// MÜHÜRLÜ — ULAŞILAMAZ (mutasyon)\n")

def m10(g):  # Y5 · geri sayım dili
    degistir(g, EN, '"tally.next" = "NEXT KNOT AT %1$d";', '"tally.next" = "LAST CHANCE — ENDS IN %1$d";')

def m11(g):  # Y6 · sakinleştirme dili (TR)
    degistir(g, TR, "Burada hiçbir şey tükenmez.\";", "Burada hiçbir şey tükenmez. Acelesi yok.\";")

def m12(g):  # Y7 · ham withAnimation
    degistir(g, SERIT, "    var body: some View {\n", "    var body: some View {\n        let _ = withAnimation(.easeInOut(duration: 0.3)) { }\n")

def m13(g):  # Y8 · jest
    # çapa 2026-10-02: kart dolgusu 14 → 12
    degistir(g, SERIT, "        .padding(normalize(12))\n        .cardStyle()\n", "        .padding(normalize(12))\n        .cardStyle()\n        .onTapGesture { }\n")

def m14(g):  # Y9 · TR anahtar silinir
    yol = g / TR
    satirlar = [s for s in yol.read_text(encoding="utf-8").splitlines() if not s.startswith('"tally.drawn"')]
    yol.write_text("\n".join(satirlar) + "\n", encoding="utf-8")

def m15(g):  # Y9 · enYedek EN tablosundan ayrışır
    degistir(g, METIN, '"tally.draw": "DRAW THE SIGIL",', '"tally.draw": "TAKE THE SIGIL",')

def m16(g):  # Y9 · TR açıklama EN kopyası (çevrilmemiş)
    degistir(g, TR, '"tally.sigil.the-shelf.desc" = "Yüz. Her relic burada saymaya başlar.";', '"tally.sigil.the-shelf.desc" = "A hundred. Relics start to count here.";')

def m40(g):  # Y9 · TR lore EN kopyasına döner (KARAR 132 e, X39)
    degistir(g, TR, '"tally.sigil.the-long-wall.lore" = "Altı yüz çizgi. Duvar artık odadan uzun.";', '"tally.sigil.the-long-wall.lore" = "Six hundred strokes. The wall is longer than the room now.";')

def m41(g):  # Y9 · TR nişan adı çevrilir ([K] kalır)
    degistir(g, TR, '"tally.sigil.the-long-wall.name" = "THE LONG WALL";', '"tally.sigil.the-long-wall.name" = "UZUN DUVAR";')

def m42(g):  # Y17b · Onay 240 baytı sapar (TR lore değişir, ad/lore hâlâ çevrili)
    degistir(g, TR, "Duvarda yüz. Artık saklanacak bir şey var.", "Duvarda yüz. Artık tutulacak bir şey var.")

def m43(g):  # Y17b · mühür satırı silinir (lore ne mühürde ne defterde)
    yol = g / MUHUR240
    yol.write_text("\n".join(x for x in yol.read_text(encoding="utf-8").splitlines() if not x.startswith("tally.sigil.the-shelf.lore")) + "\n", encoding="utf-8")

def m44(g):  # Y17b · mühürlü satır onaysız deftere geri yazılır
    yol = g / DEFTER
    yol.write_text(yol.read_text(encoding="utf-8") + "tally.sigil.the-shelf.lore\n", encoding="utf-8")

def m17(g):  # Y10 · 44pt kaybolur
    degistir(g, SERIT, ".frame(minHeight: 44)", ".frame(minHeight: 28)")

def m18(g):  # Y11 · çekirdek sayımı ham alandan türetir
    degistir(g, CEKIRDEK, "enum TallyHatti {\n", "enum TallyHatti {\n    static func turet(longestChainCount: Int) -> Int { longestChainCount * 10 }\n")

def m19(g):  # Y11 · dedupe sezon boru hattına biner
    v = json_oku(g); v["sunucu_sozlesmesi"]["dedupe_olay"] = "season:<userId>:<family>:<subject>"; json_yaz(g, v)

def m20(g):  # Y12 · nişan Item satırı olur
    v = json_oku(g); v["sigiller"][7]["odul_turu"] = "item"; v["sigiller"][7]["item_satiri"] = True; json_yaz(g, v)

def m21(g):  # Y12 · nişan metnine para ödülü (JSON + EN + TR + yedek — ayna korunur)
    eski = "One thousand. The line ends here. The count does not."
    yeni = "One thousand. The line ends here. +500 GOLD."
    v = json_oku(g); v["sigiller"][7]["lore_EN"] = yeni; json_yaz(g, v)
    for rel in (EN, METIN):  # X39: TR lore çevrili (KARAR 132 e) — EN kopyası değil
        degistir(g, rel, eski, yeni)
    degistir(g, TR, "Bin. Hat burada biter. Sayım bitmez.", "Bin. Hat burada biter. +500 GOLD.")

def m22(g):  # Y13 · Gold sayacı BAGLI (JSON + Swift — ayna korunur)
    v = json_oku(g)
    for k in v["sayac_siniflandirmasi"]["kalemler"]:
        if k["id"] == "wealth-gold-1k":
            k["karar"] = "BAGLI"; k["aile"] = "relic"
    json_yaz(g, v)
    degistir(g, CEKIRDEK, 'SayacBaglantisi(id: "wealth-gold-1k", karar: .baglanmaz, aile: nil)', 'SayacBaglantisi(id: "wealth-gold-1k", karar: .bagli, aile: .relic)')

def m23(g):  # Y13 · sınıflandırmadan bir sayaç silinir
    v = json_oku(g); v["sayac_siniflandirmasi"]["kalemler"] = [k for k in v["sayac_siniflandirmasi"]["kalemler"] if k["id"] != "streak-30"]; json_yaz(g, v)

def m24(g):  # Y14 · Swift düğüm eşiği JSON'dan ayrışır
    degistir(g, CEKIRDEK, 'TallyDugumu(sira: 7, esik: 600, sigilId: "the-long-wall")', 'TallyDugumu(sira: 7, esik: 650, sigilId: "the-long-wall")')

def m25(g):  # Y15 · başka mekaniğin adı
    degistir(g, EN, '"tally.sigil.the-gate.name" = "THE GATE";', '"tally.sigil.the-gate.name" = "THE CREST";')

def m26(g):  # Y16 · izole ses
    degistir(g, SERIT, "    var body: some View {\n", "    var body: some View {\n        let _ = AudioServicesPlaySystemSound(1057)\n")

def m27(g):  # Y0 · VAKUM — düğümler boşaltılır; yeşil DÖNMEMELİ
    v = json_oku(g); v["dugumler"] = []; json_yaz(g, v)

# ── kontroller (yeşil KALMALI) ──────────────────────────────────────────────

def m28(g):  # Y10 · hat yeniden `.ignore` olur — düğümler ağaçtan silinir (KARAR 87)
    degistir(g, SERIT, "        .accessibilityElement(children: .contain)\n    }", "        .accessibilityElement(children: .ignore)\n    }")

def m29(g):  # Y10 · özet etiketi düşer
    degistir(g, SERIT, "            .accessibilityLabel(sesliCumle)\n", "")

def m30(g):  # Y10 · "düğüm N / 8" tekrarı VoiceOver'a açılır
    degistir(g, SERIT, "                .foregroundStyle(Color.rdlSolukIkincil)\n                .accessibilityHidden(true)\n", "                .foregroundStyle(Color.rdlSolukIkincil)\n")

def m31(g):  # Y10 · düğümün kendi etiketi düşer
    degistir(g, SERIT, "        .accessibilityLabel(dugumSesi(dugum, durum))\n", "")

def m32(g):  # Y17 · "düğüm N / 8" özete geri döner (KARAR 87 e)
    degistir(g, SERIT, "            return TallyMetin.tf(\"tally.a11y.line\", vurus, sonraki)\n",
             "            return TallyMetin.tf(\"tally.a11y.line\", vurus, sonraki) + TallyMetin.tf(\"tally.knot\", TallyHatti.ulasilan(vurus: vurus), TallyHatti.sayi)\n")

def m33(g):  # Y17 · kanal cümlesi özete geri yazılır
    degistir(g, EN, '"tally.a11y.line" = "Tally %1$d, %2$@";', '"tally.a11y.line" = "Tally %1$d, %2$@. Everything on this wall comes from the chamber.";')

def m34(g):  # Y17 · 0 nişanda yan cümle kurulur ("0 sigils waiting")
    degistir(g, SERIT, "        if bekleyenler.isEmpty {\n", "        if false {\n")

def m35(g):  # Y17 · EN tekil biçim düşer ("1 sigils")
    degistir(g, SD_EN, "\t\t\t<key>one</key>\n\t\t\t<string>%d sigil waiting</string>\n", "")

def m36(g):  # Y1 · kanal cümlesi ipucundan kalkar
    degistir(g, SERIT, "            .accessibilityHint(TallyMetin.t(\"tally.channel\"))\n", "")

def m37(g):  # Y17 · TR çoğul EN kopyası
    degistir(g, SD_TR, "<string>%d nişan bekliyor</string>", "<string>%d sigils waiting</string>")

def m38(g):  # Y17 · defter satırı tabloda yok
    degistir(g, DEFTER, "tally.a11y.pending       #", "tally.a11y.bekleyen      #")

def m39(g):  # Y17 · çoğul kapısı Bundle.main okur (seçili dil değil)
    degistir(g, METIN, ".localizedString(forKey: key, value: nil, table: tablo)", ".localizedString(forKey: key, value: nil, table: nil)")

def k1(g):  # yorumda yasak sözcükler — yorum kod değildir
    degistir(g, SERIT, "import SwiftUI\n",
             "import SwiftUI\n// ⚠ Burada withAnimation(.easeInOut(duration: 0.3)) KULLANILMAZ; LAST CHANCE yazılmaz;\n"
             "// kilitli düğüm brandGold almaz; .onTapGesture kurulmaz; UserDefaults okunmaz; longestChainCount türetilmez.\n")

def k2(g):  # meşru TR yeniden yazım (çevrili kalır)
    degistir(g, TR, '"tally.sigil.the-shelf.desc" = "Yüz. Her relic burada saymaya başlar.";', '"tally.sigil.the-shelf.desc" = "Yüz vuruş. Her relic bu düğümden sonra sayılır.";')

def k3(g):  # çekirdekte boşluk/yorum değişimi
    degistir(g, CEKIRDEK, "enum TallyHatti {\n", "enum TallyHatti {\n\n    // sekiz düğüm, tek hat\n")


ADIMLAR = [
    ("M01", "aileden `kanal` silinir", "Y1", m01, "KIRMIZI"),
    ("M02", "kanal kanıtı sembolü uydurma", "Y1", m02, "KIRMIZI"),
    ("M03", "gören oyuncudan kanal cümlesi kalkar", "Y1", m03, "KIRMIZI"),
    ("M04", "nişan token brandCyan", "Y2", m04, "KIRMIZI"),
    ("M05", "kilitli düğüme brandGold", "Y2", m05, "KIRMIZI"),
    ("M06", "1. düğüm 50 (ilk gün ulaşılamaz)", "Y3", m06, "KIRMIZI"),
    ("M07", "zincir eşiği 10→15 (katalogdan ayrışır)", "Y3", m07, "KIRMIZI"),
    ("M08", "yüzey dururken durum PARK'a döner", "Y4", m08, "KIRMIZI"),
    ("M09", "çağıran dururken şeride mühür", "Y4", m09, "KIRMIZI"),
    ("M10", "EN 'LAST CHANCE — ENDS IN'", "Y5", m10, "KIRMIZI"),
    ("M11", "TR 'Acelesi yok.'", "Y6", m11, "KIRMIZI"),
    ("M12", "ham withAnimation(.easeInOut", "Y7", m12, "KIRMIZI"),
    ("M13", ".onTapGesture eklenir", "Y8", m13, "KIRMIZI"),
    ("M14", "TR anahtar silinir", "Y9", m14, "KIRMIZI"),
    ("M15", "enYedek EN'den ayrışır", "Y9", m15, "KIRMIZI"),
    ("M16", "TR açıklama EN kopyası", "Y9", m16, "KIRMIZI"),
    ("M17", "minHeight 44 → 28", "Y10", m17, "KIRMIZI"),
    ("M18", "çekirdek longestChainCount türetir", "Y11", m18, "KIRMIZI"),
    ("M19", "dedupe `season:` boru hattı", "Y11", m19, "KIRMIZI"),
    ("M20", "nişan Item satırı olur", "Y12", m20, "KIRMIZI"),
    ("M21", "nişan lore'una '+500 GOLD'", "Y12", m21, "KIRMIZI"),
    ("M22", "wealth-gold-1k BAGLI", "Y13", m22, "KIRMIZI"),
    ("M23", "bir sayaç silinir (21)", "Y13", m23, "KIRMIZI"),
    ("M24", "Swift eşik 600→650 (ayna)", "Y14", m24, "KIRMIZI"),
    ("M25", "nişan adı 'THE CREST'", "Y15", m25, "KIRMIZI"),
    ("M26", "AudioServicesPlaySystemSound", "Y16", m26, "KIRMIZI"),
    ("M27", "düğümler boşaltılır (VAKUM)", "Y0", m27, "KIRMIZI"),
    ("M28", "hat `.contain` → `.ignore` (KARAR 87)", "Y10", m28, "KIRMIZI"),
    ("M29", "özet etiketi düşer", "Y10", m29, "KIRMIZI"),
    ("M30", "\"düğüm N / 8\" tekrarı açılır", "Y10", m30, "KIRMIZI"),
    ("M31", "düğüm etiketi düşer", "Y10", m31, "KIRMIZI"),
    ("M32", "\"düğüm N / 8\" özete döner (KARAR 87 e)", "Y17", m32, "KIRMIZI"),
    ("M33", "kanal cümlesi özete geri yazılır", "Y17", m33, "KIRMIZI"),
    ("M34", "0 nişanda yan cümle kurulur", "Y17", m34, "KIRMIZI"),
    ("M35", "EN tekil biçim düşer (\"1 sigils\")", "Y17", m35, "KIRMIZI"),
    ("M36", "kanal cümlesi ipucundan kalkar", "Y1", m36, "KIRMIZI"),
    ("M37", "TR çoğul EN kopyası", "Y17", m37, "KIRMIZI"),
    ("M38", "defter satırı tabloda yok", "Y17", m38, "KIRMIZI"),
    ("M39", "çoğul kapısı seçili dilin tablosunu okumaz", "Y17", m39, "KIRMIZI"),
    ("M40", "TR lore EN kopyasına döner (KARAR 132 e)", "Y9", m40, "KIRMIZI"),
    ("M41", "TR nişan adı çevrilir ([K])", "Y9", m41, "KIRMIZI"),
    ("M42", "Onay 240 baytı sapar", "Y17b", m42, "KIRMIZI"),
    ("M43", "Onay 240 mühür satırı silinir", "Y17b", m43, "KIRMIZI"),
    ("M44", "mühürlü lore onaysız deftere döner", "Y17b", m44, "KIRMIZI"),
    ("K1", "yorumda yasak sözcükler", "—", k1, "YESIL"),
    ("K2", "meşru TR yeniden yazım", "—", k2, "YESIL"),
    ("K3", "çekirdekte boşluk/yorum", "—", k3, "YESIL"),
]


def main() -> int:
    KARNE.mkdir(parents=True, exist_ok=True)
    YEDEK.mkdir(parents=True, exist_ok=True)
    if RAPOR.exists():
        RAPOR.unlink()
    for rel in (ICERIK, EN, TR, METIN, CEKIRDEK, SERIT, SINAV):
        shutil.copy2(KOK / rel, YEDEK / Path(rel).name)

    canli = {rel: sha(KOK / rel) for rel in (ICERIK, EN, TR, METIN, CEKIRDEK, SERIT)}
    yaz(f"THE TALLY — mutasyon sınavı · {date.today().isoformat()}")
    yaz(f"yedek: {YEDEK.relative_to(KOK)}")   # depo-göreli: karne kişisel yol taşımaz
    yaz("canlı SHA-256 (önce): " + " · ".join(f"{Path(k).parent.name}/{Path(k).name}={v}" for k, v in canli.items()))
    yaz("=" * 74)

    g0 = golge_kur()
    kod, cikti = nobet_kos(g0)
    yaz(f"M0  taban (gölge kopyası)                          → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    for s in cikti.strip().splitlines()[-3:]:
        yaz(f"      | {s}")
    shutil.rmtree(g0, ignore_errors=True)
    if kod != 0:
        yaz("🔴 TABAN KIRMIZI — mutasyon sınavı ANLAMSIZ, durduruldu.")
        return 1

    basarisiz = 0
    for ad, aciklama, yasa, fn, beklenen in ADIMLAR:
        g = golge_kur()
        try:
            fn(g)
            kod, cikti = nobet_kos(g)
        except Exception as e:  # noqa: BLE001
            kod, cikti = 99, f"MUTASYON UYGULANAMADI: {e}"
        finally:
            shutil.rmtree(g, ignore_errors=True)
        gercek = "YESIL" if kod == 0 else "KIRMIZI"
        tuttu = (gercek == beklenen)
        if kod == 99:
            tuttu = False
        if not tuttu:
            basarisiz += 1
        isaret = "✅" if tuttu else "❌"
        yaz(f"{ad:<4} {aciklama:<44} {yasa:<4} beklenen={beklenen:<8} gerçek={gercek:<8} {isaret}")
        if yasa != "—":
            ilgili = [s for s in cikti.splitlines() if s.startswith("🔴") and (yasa + " ·") in s]
            for s in ilgili[:2]:
                yaz(f"      | {s[:120]}")
            if gercek == "KIRMIZI" and not ilgili:
                yaz(f"      | ⚠ KIRMIZI ama {yasa} DEĞİL — mutasyon YANLIŞ yasayı kırdı")
                basarisiz += 1
        elif gercek == "KIRMIZI":
            for s in cikti.splitlines():
                if s.startswith("🔴"):
                    yaz(f"      | {s[:120]}")
        if kod == 99:
            yaz(f"      | {cikti[:120]}")

    sonra = {rel: sha(KOK / rel) for rel in canli}
    yaz("=" * 74)
    yaz("canlı SHA-256 (sonra): " + " · ".join(f"{Path(k).parent.name}/{Path(k).name}={v}" for k, v in sonra.items()))
    ayni = canli == sonra
    yaz(f"canlı ağaç dokunulmadı: {'EVET' if ayni else 'HAYIR — 🔴'}")
    kod, _ = nobet_kos_canli()
    yaz(f"SON (canlı ağaç) → exit {kod}  {'🟢' if kod == 0 else '🔴'}")
    yaz(f"SONUÇ: {len(ADIMLAR) - basarisiz}/{len(ADIMLAR)} adım beklendiği gibi.")
    return 0 if (basarisiz == 0 and kod == 0 and ayni) else 1


def nobet_kos_canli() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK))
    return p.returncode, p.stdout + p.stderr


# ═══ ⚠ GİRİŞ NOKTASI KASTEN KOŞUCU DESENİNDE DEĞİL ══════════════════════════
# `tools/nobetler.sh` nöbetleri diskten MEKANİK bir desenle keşfeder ve
# mutasyon koşusu o deseni taşırsa suit kırmızı yanar (kaynağı değiştiren
# betik nöbet değildir). Bu dosya gölge ağaçta çalışır ama yine de keşif
# dışında durur: koşulmaz, SAYILIR (YARDIMCI kovası).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
