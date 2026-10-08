#!/usr/bin/env python3
"""
SET MERDİVENİ — MUTASYON SINAVI (2026-09-10 · 21.6 · 2. tur)

Nöbetin ISIRDIĞINI kanıtlar: her mutasyon KENDİ yasasını kırar, kontrol
örnekleri YEŞİL kalır. Ve her mutasyon `swiftc -parse` ile DERLENEBİLİR
olduğu doğrulanır — derlenmeyen mutasyon kanıt değildir.

═══ 🔴 CANLI AĞACA YAZMAZ (2. tur değişikliği) ═══════════════════════════════
1. tur bu betik kaynağı YERİNDE bozup geri yüklüyordu. Aynı gün ölçüldü:
paralel bir hat `Localizable.strings`i okurken mutasyon EN sözlüğünü
bozmuştu, komşu nöbet 0 anahtar okudu ve arşiv başlamadı (TestFlight 347
kapısı). Ve bu worktree'de şu an başka ajanlar da yazıyor (2026-09-10 akşam:
`AuthOptions.swift` · `GuestEntryView.swift` başkasının elinde).
⇒ Dosyalar GEÇİCİ BİR AĞACA kopyalanır, orada bozulur; nöbet
  `SET_MERDIVENI_KOK=<geçici>` ile ORAYA bakar. Canlı ağaç bir saniye bile
  bozuk kalmaz. Kanıtı karnede: canlı dosyaların SHA-256'sı koşu öncesi ve
  sonrası AYNI yazılır.

⚠ YEDEK YİNE DİSKE: `reports/set-merdiveni-mutasyon/*.orijinal` (gitignore'da)
  — süreç ortada ölse bile "hangi kaynağı ölçtüm" sorusunun cevabı diskte durur.

Kullanım: python3 tools/numbers/set_merdiveni_mutasyon.py
"""

from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/set_merdiveni_guard.py"

# Nöbetin okuduğu iOS dosyaları — göreli yol KORUNARAK kopyalanır.
GORELI = {
    "serit": "CryptoHighway/Components/Identity/IdentityLadderRail.swift",
    "oda": "CryptoHighway/View/Main/Identity/DojoHomeView.swift",
    "muhur": "CryptoHighway/Components/Identity/SetCompletionHost.swift",
    "slot": "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift",
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
    "paket_en": "ContentPacks/set-merdiveni-strings.en.strings",
    "paket_tr": "ContentPacks/set-merdiveni-strings.tr.strings",
    # tur 14b · Y16 kuşanma kanalının görünüm slotu paketi
    "slot_en": "ContentPacks/gorunum-slotu/GorunumSlotu.en.strings",
    "slot_tr": "ContentPacks/gorunum-slotu/GorunumSlotu.tr.strings",
}
SWIFT_PARSE = ("serit", "oda")

YEDEK = KOK / "reports/set-merdiveni-mutasyon"
GUNLUK = YEDEK / "karne.txt"

SAHNE = Path(tempfile.mkdtemp(prefix="set-merdiveni-sahne-"))


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()[:16]


def yaz(satir: str) -> None:
    print(satir)
    with GUNLUK.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")


def sahneyi_tazele() -> None:
    """Geçici ağacı CANLI dosyalardan yeniden kur (her mutasyon temiz başlar)."""
    for ad, rel in GORELI.items():
        hedef = SAHNE / rel
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / rel, hedef)


def yedekle() -> None:
    YEDEK.mkdir(parents=True, exist_ok=True)
    for ad, rel in GORELI.items():
        shutil.copy2(KOK / rel, YEDEK / f"{ad}.orijinal")


def nobet(sahnede: bool) -> int:
    env = dict(os.environ)
    if sahnede:
        env["SET_MERDIVENI_KOK"] = str(SAHNE)
    else:
        env.pop("SET_MERDIVENI_KOK", None)
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK), env=env).returncode


def ayrisir_mi() -> bool:
    """Mutasyon geçerli Swift mi — derlenmeyen mutasyon kanıt DEĞİLDİR."""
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


# (ad, yasa, uygulayıcı, beklenen_çıkış)  — çıkış 1 = kırmızı, 0 = yeşil
MUTASYONLAR = [
    ("M1", "Y2 · brandGold YALNIZ 5/5",
     lambda: degistir("serit", "case .cevap, .durus: return hat.accent",
                      "case .cevap, .durus: return Color.brandGold"), 1),
    ("M2", "Y1 · kanalsız içerik yok",
     lambda: degistir("serit", 'merdivenNotu(AppLocale.t("identity.ladder.channel"),',
                      'merdivenNotu(AppLocale.t("identity.ladder.header"),'), 1),
    # M2b — kanal cümlesi GÖREN oyuncuda durur ama VoiceOver'dan düşerse:
    # aynı yasanın ikinci yüzü. M2 ilk turda YEŞİL kaldığı için yasa
    # güçlendirildi; ikizi de sınanmadan kapatılmaz ([[feedback_ikiz_ekran]]).
    ("M2b", "Y1 · kanal VoiceOver'da da geçer",
     lambda: degistir("serit", 'parcalar.append(AppLocale.t("identity.ladder.channel"))',
                      'parcalar.append(AppLocale.t("identity.ladder.header"))'), 1),
    ("M3", "Y3 · kilitli basamak GÖRÜNÜR",
     lambda: degistir("serit", "                    Text(IdentityLadder.sartCumlesi(basamak,",
                      "                    EmptyView()\n                    Text(IdentityLadder.sartCumlesi(basamak,"), 1),
    ("M4", "Y7 · ölçülmemiş hareket girmez",
     lambda: degistir("serit", ".frame(width: normalize(7), height: normalize(7))",
                      ".frame(width: normalize(7), height: normalize(7))\n"
                      "                .animation(.easeInOut(duration: 0.3), value: sahiplenilen)"), 1),
    ("M5", "Y4 · son eşik codes.count'ten TÜRETİLİR",
     lambda: degistir("serit", "case .ad: return toplam", "case .ad: return 5"), 1),
    ("M6", "Y5 · sahte aciliyet yok",
     lambda: degistir("en", '"identity.ladder.channel" = "Pieces come from the board.',
                      '"identity.ladder.channel" = "LAST CHANCE. Pieces come from the board.'), 1),
    ("M7", "Y8 · 5/5 gerçeğinin ikinci kaynağı doğmaz",
     lambda: degistir("serit", "    /// Bu basamak AÇILDI mı.",
                      "    static func isComplete(_ n: Int, toplam: Int) -> Bool { n >= toplam }\n\n"
                      "    /// Bu basamak AÇILDI mı."), 1),
    ("M8", "Y9 · şerit bir OKUMADIR, kapı değil",
     lambda: degistir("serit", "        .accessibilityElement(children: .combine)",
                      "        .onTapGesture { }\n        .accessibilityElement(children: .combine)"), 1),
    # ── 2. TUR MUTASYONLARI ────────────────────────────────────────────────
    # M9 — 2/5 vaadi metinde kalır, oda hattın adını yalnız KUŞANINCA boyar.
    ("M9", "Y10 · 2/5 vaadi mekanizmasız kalamaz",
     # çapa 2026-10-02: nötr renk `.colorTextMutedDark2` → `Color.rdlSolukIkincil`
     lambda: degistir("oda", ".foregroundStyle((aktif || cevap) ? set.accent : Color.rdlSolukIkincil)",
                      ".foregroundStyle(aktif ? set.accent : Color.rdlSolukIkincil)"), 1),
    # M10 — 3/5 cümle bloğu sahiplikten kuşanmaya KAYAR (`if aktif`): blok
    # derlenir, ekranda cümle yalnız kuşanılan hatta görünür — vaat yalan olur.
    ("M10", "Y11 · 3/5 cümlesi sahiplikten, kuşanmadan değil",
     lambda: degistir("oda", "                    if durus {\n", "                    if aktif {\n"), 1),
    # M11 — eşik yeniden literal olur; iki kaynak, iki gerçek.
    ("M11", "Y12 · 3/5 eşiği tek kaynaktan",
     lambda: degistir("serit", "case .durus: return IdentityAppearanceSlot.acikEsik",
                      "case .durus: return 3"), 1),
    # M11b — şerit slotun SEÇİMİNİ okumaya başlar: eşik dışı üye = eksen ihlali.
    ("M11b", "Y8 · slottan yalnız eşik okunur",
     lambda: degistir("serit", "        sahiplenilen >= basamak.esik(toplam: toplam)",
                      "        _ = IdentityAppearanceSlot.secim\n"
                      "        return sahiplenilen >= basamak.esik(toplam: toplam)"), 1),
    # M12 — köprü 44pt çerçevesini kaybeder.
    ("M12", "Y13 · 44pt hedef alanı",
     lambda: degistir("oda", "            .frame(minHeight: 44)\n            .contentShape(Rectangle())\n        }\n        .buttonStyle(ScaleButtonStyle())\n    }\n",
                      "        }\n        .buttonStyle(ScaleButtonStyle())\n    }\n"), 1),
    # M13 — güç sözcüğü TAM SÖZCÜK olarak girer: nöbet ısırmalı.
    ("M13", "Y6 · güç vaadi (tam sözcük `stats`)",
     lambda: degistir("en", '"identity.ladder.effect.answers" = "Its colour is yours in this room',
                      '"identity.ladder.effect.answers" = "+5 stats. Its colour is yours in this room'), 1),
    # ── TUR 13 (2026-10-08) · kanıtlı altın + canlı = Server ───────────────
    ("M14", "Y2 · 5/5 altını KANITSIZ verilir",
     lambda: degistir("serit", "case .ad: return kanitli ? Color.brandGold : hat.accent",
                      "case .ad: return Color.brandGold"), 1),
    ("M15", "Y2 · odadaki sayaç altını sahiplikten",
     lambda: degistir("oda", ".foregroundStyle(kanitli ? Color.brandGold : Color.rdlSolukIkincil)",
                      ".foregroundStyle(n == set.codes.count ? Color.brandGold : Color.rdlSolukIkincil)"), 1),
    ("M16", "Y2 · kanıt kazanım izini okumaz",
     lambda: degistir("serit", "$0.quantity > 0 && KazanimIzi.coz($0.acquisition).rozetBasar",
                      "$0.quantity > 0"), 1),
    ("M17", "Y2 · VoiceOver mühür damgasını okumaz",
     lambda: degistir("serit", "if acik && basamak == .ad && kanitli { parcalar.append(UnvanMuhruDili.damga) }",
                      ""), 1),
    ("M18", "Y14 · canlı TR ölü kanal cümlesine döner",
     lambda: degistir("tr", '"identity.ladder.channel" = "Parçalar tablodan gelir.',
                      '"identity.ladder.channel" = "Parçalar LFA\'da düşer. Parçalar tablodan gelir.'), 1),
    ("M19", "Y15 · paket EN Server'dan ayrışır",
     lambda: degistir("paket_en", "all five were earned, none paid for.",
                      "all five were earned."), 1),
    ("M20", "Y15 · lore şeritten düşer",
     lambda: degistir("serit", 'merdivenNotu(AppLocale.t("identity.ladder.lore"),',
                      'merdivenNotu(AppLocale.t("identity.ladder.empty"),'), 1),
    ("M21", "Y15 · canlı EN tempo satırı silinir",
     lambda: degistir("en", '"identity.ladder.channel.pace" = ', '"identity.ladder.channel.pace.x" = '), 1),
    # ── KONTROLLER ─────────────────────────────────────────────────────────
    # K1: alakasız ama GERÇEK bir düzenleme → nöbet yeşil kalmalı.
    ("K1", "KONTROL · boşluk değişikliği nöbeti tetiklemez",
     lambda: degistir("serit", "VStack(alignment: .leading, spacing: normalizeHeight(6))",
                      "VStack(alignment: .leading, spacing: normalizeHeight(7))"), 0),
    # K2: YASAK sözcükleri YORUMA yaz → nöbet yorumu kod sanmamalı.
    #     ([[feedback_yorum_kodu_taklit_eder]] — bu depoda üç kez ısırdı.)
    ("K2", "KONTROL · yorumdaki yasak sözcük kod sayılmaz",
     lambda: degistir("serit", "import SwiftUI",
                      "// LAST CHANCE · withAnimation(.easeInOut(duration: 0.3)) · "
                      "EmptyView() · BUSHIDO_ZANSHIN_BLADE · priceGold · IdentityAppearanceSlot.secim\n"
                      "import SwiftUI"), 0),
    # K3: "state" GÜÇ sözcüğü DEĞİLDİR — nöbetin ikinci gürültüsü kapandı mı?
    ("K3", "KONTROL · `state` alt-dizesi `stat` sayılmaz",
     # Tur 13: Y15 Server anahtarlarındaki her düzenlemeyi kırmızı yapar (doğru);
     # kontrol bu yüzden Server'da olmayan, EN+TR pariteli bir anahtarla koşar.
     lambda: all([degistir("en", '"identity.ladder.header" = ',
                           '"identity.ladder.zz.kontrol" = "In this state, the room keeps it.";\n"identity.ladder.header" = '),
                  degistir("tr", '"identity.ladder.header" = ',
                           '"identity.ladder.zz.kontrol" = "Bu hâlde oda onu tutar.";\n"identity.ladder.header" = ')]), 0),
    # K4: odada alakasız düzenleme → yeşil.
    ("K4", "KONTROL · oda aralık değişikliği nöbeti tetiklemez",
     lambda: degistir("oda", "VStack(alignment: .leading, spacing: normalizeHeight(8)) {",
                      "VStack(alignment: .leading, spacing: normalizeHeight(9)) {"), 0),
]


def main() -> int:
    YEDEK.mkdir(parents=True, exist_ok=True)
    GUNLUK.write_text("", encoding="utf-8")
    yedekle()
    once = {ad: sha(KOK / rel) for ad, rel in GORELI.items()}
    yaz(f"YEDEK: {YEDEK.relative_to(KOK)}   SAHNE: $TMPDIR/{SAHNE.name}")   # karne kişisel yol taşımaz
    yaz("CANLI SHA-256 (önce): " + " ".join(f"{a}={h}" for a, h in once.items()))

    m0 = nobet(sahnede=False)
    yaz(f"M0 (temiz, CANLI ağaç)  → çıkış {m0}  [{'✅ yeşil' if m0 == 0 else '🔴'}]")
    if m0 != 0:
        yaz("🔴 M0 yeşil değil — mutasyon sınavı anlamsız, durduruldu.")
        return 2
    sahneyi_tazele()
    m0s = nobet(sahnede=True)
    yaz(f"M0 (temiz, SAHNE kopyası) → çıkış {m0s}  [{'✅ yeşil' if m0s == 0 else '🔴'}]")
    if m0s != 0:
        yaz("🔴 Sahne kopyası yeşil değil — kopya ağaç nöbeti yanıltıyor, durduruldu.")
        return 2

    basarisiz = 0
    for ad, yasa, uygula, beklenen in MUTASYONLAR:
        sahneyi_tazele()
        if not uygula():
            yaz(f"{ad} {yasa}: 🔴 MUTASYON UYGULANAMADI (çapa metni bulunamadı) — "
                "sıfırıncı soru: mutasyon gerçekten uygulandı mı?")
            basarisiz += 1
            continue
        ayristi = ayrisir_mi()
        kod = nobet(sahnede=True)
        tamam = (kod == beklenen) and ayristi
        damga = "✅" if tamam else "🔴"
        yaz(f"{ad} {yasa}: çıkış {kod} (beklenen {beklenen}) · "
            f"swiftc -parse {'OK' if ayristi else 'BAŞARISIZ'}  {damga}")
        if not tamam:
            basarisiz += 1

    sonra = {ad: sha(KOK / rel) for ad, rel in GORELI.items()}
    yaz("CANLI SHA-256 (sonra): " + " ".join(f"{a}={h}" for a, h in sonra.items()))
    if once != sonra:
        yaz("🔴 CANLI AĞAÇ DEĞİŞTİ — bu betik canlıya yazmaz; değişen başka bir eldir "
            "ya da betik kırılmıştır. Karne geçersiz.")
        basarisiz += 1
    son = nobet(sahnede=False)
    yaz(f"SON (canlı ağaç)        → çıkış {son}  [{'✅ yeşil' if son == 0 else '🔴'}]")
    if son != 0:
        basarisiz += 1

    shutil.rmtree(SAHNE, ignore_errors=True)
    yaz("")
    kontrol = sum(1 for m in MUTASYONLAR if m[3] == 0)
    if basarisiz:
        yaz(f"🔴 MUTASYON SINAVI: {basarisiz} kalem beklendiği gibi davranmadı.")
        return 1
    yaz(f"✅ MUTASYON SINAVI TAM: {len(MUTASYONLAR) - kontrol} mutasyon kendi yasasını "
        f"kırdı, {kontrol} kontrol yeşil kaldı, hepsi geçerli Swift, canlı ağaç el değmedi.")
    return 0


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI (2026-09-10): `tools/nobetler.sh`
# nöbet keşif desenini taşıyan her .py dosyasını nöbet sayıp PARALEL koşar;
# bu betik artık canlıya yazmıyor ama bir SINAVDIR, nöbet değil — koşusu
# dakikalar sürer ve nöbet süitine girmez. nobetler.sh `*_mutasyon.py` deseni
# taşırsa KIRMIZI yanar.
# 🔴 VE DESEN BU YORUMA DA YAZILMAZ (2. tur, ölçüldü): keşif grep'i yorumu
# okur; deseni "açıklamak için" harfiyen yazan bir kuyruk, betiği nöbet
# listesine SOKAR ([[feedback_yorum_kodu_taklit_eder]] — bu depoda dördüncü
# ısırış, bu kez kendi elimden).
# Elle koşum:  python3 tools/numbers/set_merdiveni_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
