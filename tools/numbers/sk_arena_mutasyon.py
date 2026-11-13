#!/usr/bin/env python3
"""
ARENA — MUTASYON KOŞUCUSU (M4 · I5-d, 2026-10-01)

⚠ BU BİR NÖBET DEĞİLDİR, KOŞUCUDUR (emsal `ws_geri_cekilme_mutasyon.py`).
⚠ CANLI AĞACA DOKUNULMAZ: `SK/Arena` dizini, `RealTimeService.swift` ve dize
tabloları GEÇİCİ gölgeye kopyalanır; mutasyon gölgeye uygulanır, nöbet
`--arena/--servis/--en/--tr` ile o kopyayı ölçer.
⚠ SIFIRINCI SORU: mutasyon metni değiştirdi mi? Değişmediyse UYGULANMADI.

Kullanım:  SK_SUNUCU_WORKTREE=<kardeş> python3 tools/numbers/sk_arena_mutasyon.py
"""
from __future__ import annotations

import shutil
import subprocess
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
GUARD = BURASI / "sk_arena_guard.py"
KOK = BURASI.parents[1]
K = KOK / "CryptoHighway"

# (ad, göreli dosya, eski, yeni, beklenen yasa, anlam)
MUTASYONLAR = [
    ("M1", "SK/Arena/SKArenaViewModel.swift", "RealTimeCenter.shared.unsubscribeSkOda(o)", "_ = o",
     "A1", "düello odası kaybolurken bırakılmaz → kapalı ekrana kare akar"),
    ("M2", "SK/Arena/SKArenaRoyaleEkrani.swift", ".onDisappear { vm.kapat() }", ".onDisappear { }",
     "A1", "royale ekranı kaybolunca abonelik sürer"),
    ("M3", "Service/RealTime/RealTimeService.swift", "        if desiredSkSayaci > 0 {\n            sendSubscribe(topics: [.sk], positionIds: nil,",
     "        if false {\n            sendSubscribe(topics: [.sk], positionIds: nil,",
     "A2", "A1'den önceki hâl: kopuştan sonra `sk` geri gelmez, maç donar"),
    ("M4", "SK/Arena/SKArenaRoyaleViewModel.swift", "    private(set) var parlayan: Set<String> = []",
     "    private(set) var parlayan: Set<String> = []\n    let royaleBots = [\"bot\"]",
     "A3", "sahte koltuk üretici geri gelir"),
    ("M5", "SK/Arena/SKArenaViewModel.swift", "static let girisSuresi: Double = 2.4",
     "static let girisSuresi: Double = Double.random(in: 2...3)", "A3", "rastgele üretim (rakip uydurmanın kapısı)"),
    ("M6", "SK/Arena/SKArenaRoyaleEkrani.swift", 'SKArenaMetin.f("arena.royale.refund",', 'SKArenaMetin.f("arena.royale.over",',
     "A4", "iptal ekranı iadeyi söylemez"),
    ("M7", "SK/Arena/SKArenaService.swift", '        case (409, "MATCH_BUSY"): return .macMesgul\n', "",
     "A5", "bitiş yarışı 409'u 'ağ hatası'na düşer — 'yeniden dene' denmez"),
    ("M8", "SK/Arena/SKArenaService.swift", "var yenidenDenenir: Bool { self == .macMesgul || ", "var yenidenDenenir: Bool { ",
     "A5", "MATCH_BUSY yeniden denenmez sayılır"),
    ("M9", "SK/Arena/SKArenaService.swift", '        case (409, "ROYALE_FULL"): return .royaleDolu\n', "",
     "A5", "sunucunun bir kodu eşlenmeden kalır"),
    ("M10", "SK/Arena/SKArenaRoyaleViewModel.swift", "        if okumaUcusta {\n            bekleyenOkuma = true\n            return\n        }\n", "",
     "A6", "her tik ayrı uçuş — okuma/s sınırsız"),
    # Blok 456 · I-4 — rematch + league
    ("M11", "SK/Arena/SKArenaService.swift", '/sk/arena/duel/\\(id)/rematch"', '/sk/arena/duel/\\(id)/requeue"',
     "A7", "rövanş Server'da olmayan bir yola gider"),
    ("M12", "SK/Arena/SKArenaDuelEkrani.swift", "vm.rovans(d.id)", "vm.rakipBul()",
     "A7", "REMATCH yine seçili süreyle yeni kuyruk (sözleşme dışı)"),
    ("M13", "SK/Arena/SKArenaDuelEkrani.swift", '"arena.rematch", d.market, d.durationS / 60', '"arena.rematch", vm.piyasa, vm.sureS / 60',
     "A7", "etiket hazırlığın süresini yazar, rövanşın süresini değil"),
    ("M14", "SK/Arena/SKArenaViewModel.swift", "kuyrugaGir { try await self.servis.rovans(duelId) }",
     "kuyrugaGir { try await self.servis.kuyrugaGir(sureS: self.sureS) }", "A7", "VM rövanşı düz kuyruğa çevirir"),
    ("M15", "SK/Arena/SKArenaService.swift", "        let handle: String\n        let elo: Int\n        let league: Lig\n",
     "        let elo: Int\n        let league: Lig\n", "A8", "lig satırı Server'ın `handle`ını okumaz"),
    ("M16", "SK/Arena/SKArenaService.swift", "        let rated: Bool\n", "", "A8", "`you.rated` düşer"),
    # X171 (aynı tür): X162b okumayı sıraladı (`sira.yazar`) — çapa güncel satıra bağlandı.
    ("M17", "SK/Arena/SKArenaViewModel.swift", '        if let l = try? await servis.lig(), sira.yazar("lig", nl) { ligCevresi = l }\n', "",
     "A8", "lig hiç okunmaz → kart doğmaz"),
    ("M18", "SK/Arena/SKArenaDuelEkrani.swift", "if lig.rows.isEmpty {", "if false {",
     "A8", "komşu yokken kendi satırın da kaybolur"),
    ("M19", "SK/Bilesen/SKM4Metin.swift", '"arena.league.around": "%@ LEAGUE · AROUND YOU"', '"arena.league.around": "%@ LEAGUE"',
     "A8", "EN yedek tablodan sapar"),
    ("M20", "tr.lproj/SKArena.strings", '"arena.league.you" = "SEN";', '"arena.league.you" = "SİZ";',
     "A9", "TR baytı defterin sha'sından sapar (onaysız değişiklik)"),
    ("M21", "onayli.txt", "\tarena.league.around\t", "\tarena.league.aroundX\t",
     "A9", "onaylı satır defterden düşer"),
    ("M23", "defter.txt", "→ defter 0.\n", "→ defter 0.\nCryptoHighway/Localization/tr.lproj/SKArena.strings\tarena.league.you\ttr\t6b009cc13d92\n",
     "A9", "onaylı satır onaysız deftere döner"),
    ("M24", "tr.lproj/SKArena.strings", "ÇEVRENDEKİLER", "YAKININDAKİLER",
     "A9", "D-1 öncesi bayt geri gelir (web ikiziyle rol ayrışır)"),
    ("M25", "onayli.txt", "\tonay 114\t6b009cc13d92", "\tonay 114\t000000000000",
     "A9", "onaylı satırın sha'sı bozulur"),
    ("M22", "SK/Arena/SKArenaDuelEkrani.swift", "ForEach(lig.rows) { r in", "ForEach(leagueLadder(lig.rows)) { r in",
     "A3", "prototipin tohumlu sahte lig merdiveni geri gelir"),
]
KONTROL = ("K1", "SK/Arena/SKArenaService.swift", "//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA sunucu köprüsü (I5-d)",
           "//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA sunucu köprüsü (I5-d) [kontrol]", None, "yorum — YEŞİL kalmalı")


def kos(dosya: str, eski: str, yeni: str):
    with tempfile.TemporaryDirectory(prefix="sk-arena-golge-") as d:
        g = Path(d)
        shutil.copytree(K / "SK/Arena", g / "SK/Arena")
        (g / "SK/Bilesen").mkdir(parents=True)
        shutil.copy(K / "SK/Bilesen/SKM4Metin.swift", g / "SK/Bilesen/SKM4Metin.swift")
        shutil.copy(KOK / "tools/i18n/arena456_onaysiz_tr.txt", g / "defter.txt")
        shutil.copy(KOK / "tools/i18n/arena456_onayli.txt", g / "onayli.txt")
        (g / "Service/RealTime").mkdir(parents=True)
        shutil.copy(K / "Service/RealTime/RealTimeService.swift", g / "Service/RealTime/RealTimeService.swift")
        for lang in ("en", "tr"):
            (g / f"{lang}.lproj").mkdir()
            shutil.copy(K / f"Localization/{lang}.lproj/SKArena.strings", g / f"{lang}.lproj/SKArena.strings")
        hedef = g / dosya
        metin = hedef.read_text(encoding="utf-8")
        yeni_metin = metin.replace(eski, yeni, 1)
        if yeni_metin == metin:
            return None, "UYGULANMADI"
        hedef.write_text(yeni_metin, encoding="utf-8")
        r = subprocess.run(["python3", str(GUARD), "--arena", str(g / "SK/Arena"),
                            "--servis", str(g / "Service/RealTime/RealTimeService.swift"),
                            "--en", str(g / "en.lproj/SKArena.strings"), "--tr", str(g / "tr.lproj/SKArena.strings"),
                            "--metin", str(g / "SK/Bilesen/SKM4Metin.swift"), "--defter", str(g / "defter.txt"),
                            "--onayli", str(g / "onayli.txt")],
                           capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def main() -> int:
    basarisiz = 0
    for ad, dosya, eski, yeni, yasa, anlam in [KONTROL, *MUTASYONLAR]:
        kod, cikti = kos(dosya, eski, yeni)
        if kod is None:
            print(f"✕ {ad} UYGULANMADI — {anlam}")
            basarisiz += 1
            continue
        if yasa is None:
            ok = kod == 0
        else:
            ok = kod == 1 and f"{yasa} " in cikti
        print(f"{'✓' if ok else '✕'} {ad} {yasa or 'kontrol'} çıkış {kod} — {anlam}")
        if not ok:
            basarisiz += 1
            print("   " + cikti.strip().replace("\n", "\n   ")[:400])
    toplam = len(MUTASYONLAR) + 1
    print(f"KARNE {toplam - basarisiz}/{toplam}")
    return 1 if basarisiz else 0


raise SystemExit(main())
