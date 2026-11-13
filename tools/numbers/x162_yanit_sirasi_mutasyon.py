#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X162 nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (17ca8332: `yenilemeSurada` uçuşta kareyi atar · numarasız yazım · `guard
!isLoading` forceRefresh'i atar · Signal yanıtı WS PnL'sini ezer) geri getirir; `x162_yanit_sirasi_guard` onunla ölmek
zorundadır (çıkış 1). Davranış mutantı DERLENMELİ («derlenmedi» ile ölen sayılmaz). İki kontrol: bozulmamış kopya
yeşil · taban 17ca8332'nin ilk iniş dosyaları kırmızı · X162b: taban 21609578'in ikinci iniş dosyaları (27) kırmızı. Dosyaların GEÇİCİ kopyası bozulur, nöbet `SK_X162_KOK=<kopya>` ile koşar.
Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x162_yanit_sirasi_guard.py"
SIR = "CryptoHighway/SK/Cekirdek/SKYanitSirasi.swift"
ARC = "CryptoHighway/SK/Servis/SKArcadeSalonServisi.swift"
EVT = "CryptoHighway/SK/Servis/SKEventServisi.swift"
SIG = "CryptoHighway/ViewModel/SignalViewModel.swift"
LID = "CryptoHighway/ViewModel/LeaderBoardViewModel.swift"
TABAN = "17ca8332"
TABAN2 = "21609578"   # X162 iniş 1 (ikinci inişin tabanı)
IKINCI_INIS = """
CryptoHighway/Components/Tally/TallyViewModel.swift
CryptoHighway/SK/Arena/SKArenaViewModel.swift
CryptoHighway/SK/Coin/SKCoinServisi.swift
CryptoHighway/SK/Ekranlar/Launch/SKTokenLaunchEkrani.swift
CryptoHighway/SK/Ekranlar/Manipulation/SKManipulationEkrani.swift
CryptoHighway/SK/Lfk/SKLfkViewModel.swift
CryptoHighway/SK/Lsa/SKLsaViewModel.swift
CryptoHighway/SK/Ors/SKOrsServisi.swift
CryptoHighway/SK/Servis/SKIlerlemeServisi.swift
CryptoHighway/SK/Train/SKDersOynatici.swift
CryptoHighway/ViewModel/CaravanViewModel.swift
CryptoHighway/ViewModel/DailyChallengeViewModel.swift
CryptoHighway/ViewModel/DailyReturnViewModel.swift
CryptoHighway/ViewModel/FightArenaViewModel.swift
CryptoHighway/ViewModel/FriendsViewModel.swift
CryptoHighway/ViewModel/HighwayPassViewModel.swift
CryptoHighway/ViewModel/IdentityClaimViewModel.swift
CryptoHighway/ViewModel/LiveEventsViewModel.swift
CryptoHighway/ViewModel/MyOrdersViewModel.swift
CryptoHighway/ViewModel/OrdersViewModel.swift
CryptoHighway/ViewModel/PnlStatsViewModel.swift
CryptoHighway/ViewModel/QuestHomeViewModel.swift
CryptoHighway/ViewModel/ReforgeTrialViewModel.swift
CryptoHighway/ViewModel/SignalViewModel.swift
CryptoHighway/ViewModel/TradeViewModel.swift
CryptoHighway/ViewModel/UserViewModel.swift
CryptoHighway/ViewModel/VIPViewModel.swift
"""

ESKI_KARE_EVT = """    private func kareGeldi() {
        guard acik, !yenilemeSurada else { return }
        yenilemeSurada = true
        Task {
            defer { yenilemeSurada = false }
            await yenile()
        }
    }"""
ESKI_KARE_ARC = ESKI_KARE_EVT.replace("kareGeldi()", "kareGeldi(_ kare: SKYayinKaresi)")
YENI_KARE = """        guard acik, kapi.iste() else { return }
        Task {
            await yenile()
            while kapi.bitti() {
                guard acik else { kapi.sifirla(); return }
                await yenile()
            }
        }
    }"""
KAPI_VAR = "    @ObservationIgnored private var kapi = SKYenilemeKapisi()\n"
KAPI_VAR_ESKI = KAPI_VAR + "    @ObservationIgnored private var yenilemeSurada = false\n"


def eski_kare(imza: str, eski: str) -> list[tuple[str, str]]:
    return [(KAPI_VAR, KAPI_VAR_ESKI), (f"    private func {imza} {{\n" + YENI_KARE, eski)]


# (ad, dosya, [(eski, yeni), …])
MUTANTLAR = [
    # ── D · çekirdek ──
    ("M1 her yanıt yazar", SIR, [("        (son[anahtar] ?? 0) == no\n", "        true\n")]),
    ("M2 numara artmaz", SIR, [("let n = (son[anahtar] ?? 0) + 1", "let n = max(son[anahtar] ?? 0, 1)")]),
    ("M3 canlı eşit damgada ezilir", SIR, [("        return d >= yanitNo\n", "        return d > yanitNo\n")]),
    ("M4 eski hâl: uçuşta sinyal atılır", SIR, [("            bekleyen = true\n            return false\n", "            return false\n")]),
    ("M5 biriken tur okunmaz", SIR, [("        if bekleyen {\n            bekleyen = false\n            return true",
                                       "        if false {\n            bekleyen = false\n            return true")]),
    ("M6 sıfırla kapıyı açmaz", SIR, [("    mutating func sifirla() {\n        suruyor = false\n", "    mutating func sifirla() {\n")]),
    # ── E/V · Event (gerçek kod probe + yasalar) ──
    ("M7 eski hâl: Event kare kapısı atar", EVT, eski_kare("kareGeldi()", ESKI_KARE_EVT)),
    ("M8 Event liste yanıtı numarasız", EVT, [('            // X162: arada yeni okuma çıktıysa bu yanıt eskidir — yazmaz, alt okumaları da yenisi yapar.\n'
                                                '            guard sira.yazar("liste", n) else { return }\n', "")]),
    ("M9 Event eski düşüş yeni hâli ezer", EVT, [('            guard sira.yazar("liste", n) else { return }   // X162: eski isteğin düşüşü yeni hâli ezmez\n', "")]),
    ("M10 Event pozisyonlar numarasız", EVT, [('if let l, sira.yazar("pozisyonlar", n) {', "if let l {")]),
    ("M11 Event kapat kapıyı sıfırlamaz", EVT, [("        abonelikler.removeAll()\n        kapi.sifirla()\n", "        abonelikler.removeAll()\n")]),
    # ── A · Arcade ──
    ("M12 eski hâl: Arcade kare kapısı atar", ARC, eski_kare("kareGeldi(_ kare: SKYayinKaresi)", ESKI_KARE_ARC)),
    ("M13 Arcade sec eski girişi geçersiz kılmaz", ARC, [('        sira.basla("acik")\n        uyari = nil\n', "        uyari = nil\n")]),
    ("M14 Arcade gir okuması numarasız", ARC, [('                   sira.yazar("acik", n) {', "                   true {")]),
    ("M15 Arcade acik numarası erken dönüşten sonra", ARC, [
        ('        let n = sira.basla("acik")\n        guard let havuz = seciliHavuz else { acikGiris = nil; acikGirisId = nil; return }\n',
         '        guard let havuz = seciliHavuz else { acikGiris = nil; acikGirisId = nil; return }\n        let n = sira.basla("acik")\n')]),
    ("M16 Arcade tahta numarasız", ARC, [('if let t, sira.yazar("tahta", n) { tahta = t }', "if let t { tahta = t }")]),
    ("M17 Arcade numarasız yeni yazım yolu", ARC, [("    func sonucuKapat() { sonSonuc = nil }\n",
                                                     "    func sonucuKapat() { sonSonuc = nil }\n    func bosalt() { girisler = [] }\n")]),
    # ── S · Signal ──
    ("M18 eski hâl: Signal forceRefresh atılır", SIG, [("guard !isPositionsLoading || forceRefresh else { return }", "guard !isPositionsLoading else { return }")]),
    ("M19 Signal yanıtı WS PnL'sini ezer", SIG, [("                for c in canli { self.applyPnL(update: c.guncelleme) }\n", "")]),
    ("M20 eski hâl: Signal yanıt doğrudan", SIG, [("                self.signalPositions = liste\n", "                self.signalPositions = response.data\n")]),
    ("M21 Signal bitiş kolu numarasız", SIG, [('                guard let self, self.pozSira.yazar("", n) else { return }\n                self.isPositionsLoading = false',
                                               "                guard let self else { return }\n                self.isPositionsLoading = false")]),
    ("M22 Signal WS damgası yok", SIG, [("canliPnl[update.positionId] = (update, pozSira.sonNo())", "canliPnl[update.positionId] = (update, 0)")]),
    # ── L · LeaderBoard ──
    ("M23 eski hâl: LeaderBoard forceRefresh atılır", LID, [("guard !isLoadingFirstPage || forceRefresh else { return }", "guard !isLoadingFirstPage else { return }")]),
    ("M24 LeaderBoard ilk sayfa değeri numarasız", LID, [('                guard let self, self.ilkSira.yazar("", n) else { return }\n                self.items = output.items',
                                                          "                guard let self else { return }\n                self.items = output.items")]),
    ("M25 LeaderBoard eski sayfa eklenir", LID, [('                guard let self, self.ilkSira.yazar("", nesil) else { return }\n',
                                                  "                guard let self else { return }\n")]),
    ("M26 LeaderBoard loadMore kapısı kilitli kalır", LID, [
        ('                self.isLoadingMore = false\n                guard self.ilkSira.yazar("", nesil) else { return }\n',
         '                guard self.ilkSira.yazar("", nesil) else { return }\n                self.isLoadingMore = false\n')]),
    # ── K/G/H · rol taraması (gerçek dosyalar) ──
    ("M27 Royale tik okuması numarasız", "CryptoHighway/SK/Arena/SKArenaRoyaleViewModel.swift",
     [('try? await servis.royale(r.id), sira.yazar("royale", n), royale?.id == taze.id', 'try? await servis.royale(r.id), royale?.id == taze.id')]),
    ("M28 Royale ayril eski masayı geri getirir", "CryptoHighway/SK/Arena/SKArenaRoyaleViewModel.swift",
     [('                sira.basla("royale")   // X162: uçuştaki royale okuması terk edilen masayı geri getirmez\n', "")]),
    ("M32 eski hâl: Store filtre tazelemesi atılır", "CryptoHighway/ViewModel/StoreItemsViewModel.swift",
     [("guard !isLoadingFirstPage || forceRefresh else { return }", "guard !isLoadingFirstPage else { return }")]),
    ("M34 Order iptal edilen emir geri gelir", "CryptoHighway/ViewModel/OrderViewModel.swift",
     [("                    if SKYanitSirasi.canliKalir(canliDamga: self.iptalDamgasi[order.id], yanitNo: n) { continue }\n", "")]),
    ("M35 eski hâl: Order sekme/force tazelemesi atılır", "CryptoHighway/ViewModel/OrderViewModel.swift",
     [("guard !isRefreshing || forceRefresh || sorgu != ucustakiSorgu else {", "guard !isRefreshing else {")]),
    ("M37 Clash matched kuyruk okumasını geçersiz kılmaz", "CryptoHighway/ViewModel/ClashViewModel.swift",
     [('            sira.basla("kuyruk")   // X162: canlı «eşleşti», uçuştaki kuyruk okumasından yenidir\n', "")]),
    ("M38 DM listesi canlı satırı ezer", "CryptoHighway/ViewModel/DmInboxViewModel.swift",
     [("self.threads = canli + r.data.filter { !canliKanal.contains($0.channel) }", "self.threads = r.data")]),
    ("M39 eski hâl: dünya sohbeti geçmişi canlıyı siler", "CryptoHighway/ViewModel/ChatViewModel.swift",
     [("self.messages = SKYanitSirasi.gecmisBirlestir(\n                    gecmis: Array(liste.reversed()), yerel: self.messages, kimlik: \\.id, an: \\.createdAt)",
       "self.messages = liste.reversed()")]),
    ("M45 sohbet birleştirmesi eski yereli tutar", SIR, [("an($0) > sinir", "true")]),
    # ── İniş 2 (X162b) · rol taraması (sk-x162-tum mutantları) ──
    ("M29 Arena kuyruk yanıtı düello sürerken yazar", "CryptoHighway/SK/Arena/SKArenaViewModel.swift",
     [('guard sira.yazar("kuyruk", n), duello == nil else { return }', 'guard sira.yazar("kuyruk", n) else { return }')]),
    ("M30 Arena bitir düello okumasını geçersiz kılmaz", "CryptoHighway/SK/Arena/SKArenaViewModel.swift",
     [('        sira.basla("duello")   // X162: uçuştaki düello okuması biten maçı geri getirmez\n', "")]),
    ("M31 LSA bitir seansı geri getirir", "CryptoHighway/SK/Lsa/SKLsaViewModel.swift",
     [('        sira.basla("seans")   // X162: uçuştaki seans okuması biten seansı geri getirmez\n', "")]),
    ("M33 Friends istek listesi numarasız", "CryptoHighway/ViewModel/FriendsViewModel.swift",
     [('guard let self, self.sira.yazar("requests", n) else { return }\n            self.requests = output.items',
       'guard let self else { return }\n            self.requests = output.items')]),
    ("M36 MyOrders çekilen emir geri gelir", "CryptoHighway/ViewModel/MyOrdersViewModel.swift",
     [("                self.iptalDamgasi[id] = self.sira.sonNo()\n", "")]),
    ("M40 GOLD satırı numarasız", "CryptoHighway/ViewModel/UserViewModel.swift",
     [('if let gold = items.first(where: { $0.itemCode == "GOLD" }), self?.ogeSira.yazar("gold", ng) == true {',
       'if let gold = items.first(where: { $0.itemCode == "GOLD" }) {')]),
    ("M41 LiveEvents canlı sıralama REST ile ezilir", "CryptoHighway/ViewModel/LiveEventsViewModel.swift",
     [('                self.sira.basla("board")   // X162: canlı sıralama uçuştaki REST sıralamasından yenidir\n', "")]),
    ("M42 Ders oynatıcı eski seferi yazar", "CryptoHighway/SK/Train/SKDersOynatici.swift",
     [('            guard sira.yazar("sefer", n) else { return true }\n', "")]),
    ("M43 Coin defter anlık görüntüsü numarasız", "CryptoHighway/SK/Coin/SKCoinServisi.swift",
     [('if sira.yazar("defter", n) { defterler = yeni }', "defterler = yeni")]),
    ("M44 Quest eski yanıt yazar", "CryptoHighway/ViewModel/QuestHomeViewModel.swift",
     [('guard let self, self.sira.yazar("home", n) else { return }', "guard let self else { return }")]),
    ("M46 Trade eski sayfanın hatası yazılır", "CryptoHighway/ViewModel/TradeViewModel.swift",
     [('                guard self.sira.yazar("", nesil) else { return }\n                if !isPagination {',
       '                if !isPagination {')]),
    ("M47 LFK eşya POST'u eski donanımı geri getirir", "CryptoHighway/SK/Lfk/SKLfkViewModel.swift",
     [('                let r = try await servis.esyaTak(e.id, tak: tak)\n                sira.basla("esya")   // X162: POST cevabı önceki tam okumanın eşya alanlarından yenidir\n',
       '                let r = try await servis.esyaTak(e.id, tak: tak)\n')]),
    # ── İniş 2 (X162b) · yeni probe'lar ve Signal/DailyReturn ──
    ("M48 eski hâl: Tally çekim sonrası okuma atılır", "CryptoHighway/Components/Tally/TallyViewModel.swift",
     [("guard !okunuyor || zorla else { return }", "guard !okunuyor else { return }")]),
    ("M49 eski hâl: Friends kabul sonrası istek tazelemesi atılır", "CryptoHighway/ViewModel/FriendsViewModel.swift",
     [("guard !isLoadingRequestFirstPage || forceRefresh else { return }", "guard !isLoadingRequestFirstPage else { return }")]),
    ("M50 eski hâl: MyOrders force atılır", "CryptoHighway/ViewModel/MyOrdersViewModel.swift",
     [("guard !isLoading || force else { return }", "guard !isLoading else { return }")]),
    ("M51 Signal canExecute numarasız", "CryptoHighway/ViewModel/SignalViewModel.swift",
     [('                guard let self, self.pozSira.yazar("canExecute", n) else { return }\n                self.canExecuteData = response.data',
       '                guard let self else { return }\n                self.canExecuteData = response.data')]),
    ("M52 Signal ilerleme eski yanıtı handleRoad'a sokar", "CryptoHighway/ViewModel/SignalViewModel.swift",
     [('                guard let self, self.pozSira.yazar("progress", n) else { return }\n                self.signalProgress = response.data',
       '                guard let self else { return }\n                self.signalProgress = response.data')]),
    ("M53 DailyReturn talep uçuştaki okumayı geçersiz kılmaz", "CryptoHighway/ViewModel/DailyReturnViewModel.swift",
     [('        sira.basla("home")\n        if let serverNow = Self.iso.date(from: r.serverNow) {',
       '        if let serverNow = Self.iso.date(from: r.serverNow) {')]),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_X162_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=1800)
    return r.returncode, r.stdout


def kopyala(td: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        h = td / p.relative_to(KOK)
        h.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, h)


def main() -> int:
    kotu = 0
    toplam = len(MUTANTLAR) + 3
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopyala(td)
        r, _ = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        ilk_inis = (ARC, EVT, SIG, LID, "CryptoHighway/SK/Arena/SKArenaRoyaleViewModel.swift",
                    "CryptoHighway/ViewModel/StoreItemsViewModel.swift", "CryptoHighway/ViewModel/OrderViewModel.swift",
                    "CryptoHighway/ViewModel/ClashViewModel.swift", "CryptoHighway/ViewModel/DmInboxViewModel.swift",
                    "CryptoHighway/ViewModel/ChatViewModel.swift", "CryptoHighway/ViewModel/DirectMessageViewModel.swift")
        asillar = {rel: (td / rel).read_text(encoding="utf-8") for rel in ilk_inis}
        try:
            for rel in asillar:
                g = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{rel}"], capture_output=True, text=True, check=True)
                (td / rel).write_text(g.stdout, encoding="utf-8")
            r, cikti = kos(td)
        finally:
            for rel, a in asillar.items():
                (td / rel).write_text(a, encoding="utf-8")
        olu = r == 1 and "derlenmedi" not in cikti
        print(f"{'✅' if olu else '🔴'} kontrol (taban {TABAN} ilk inişin {len(ilk_inis)} dosyası) → çıkış {r}")
        kotu += not olu
        # X162b: ikinci inişin dosyaları ilk inişin tabanına (21609578) dönünce de kırmızı olmalı.
        ikinci = [l.split("|")[0].strip() for l in IKINCI_INIS.strip().splitlines()]
        asillar2 = {rel: (td / rel).read_text(encoding="utf-8") for rel in ikinci}
        try:
            for rel in asillar2:
                g = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN2}:{rel}"], capture_output=True, text=True, check=True)
                (td / rel).write_text(g.stdout, encoding="utf-8")
            r, cikti = kos(td)
        finally:
            for rel, a in asillar2.items():
                (td / rel).write_text(a, encoding="utf-8")
        olu = r == 1 and "derlenmedi" not in cikti
        print(f"{'✅' if olu else '🔴'} kontrol (taban {TABAN2} ikinci inişin {len(ikinci)} dosyası) → çıkış {r}")
        kotu += not olu
        for ad, dosya, degisimler in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            yeni = asil
            bozuk = False
            for eski, yer in degisimler:
                if yeni.count(eski) != 1:
                    print(f"🔴 {ad}: ÇAPA {yeni.count(eski)} (1 olmalı): {eski[:60]!r}")
                    bozuk = True
                    break
                yeni = yeni.replace(eski, yer, 1)
            if bozuk:
                kotu += 1
                continue
            try:
                p.write_text(yeni, encoding="utf-8")
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {toplam - kotu}/{toplam}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
