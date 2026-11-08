#!/usr/bin/env python3
"""lfk_forge_i5_guard MUTASYON SINAVI — iOS Blok 469 (LFK I-5).

Canlı ağaca DOKUNMAZ: okunan her dosya (iOS + Server + nöbetin kendisi) geçici
bir GÖLGE köke kopyalanır; her mutant gölgede uygulanır ve nöbet gölge kökleriyle
(`--ios-kok` · `--sunucu-kok`) koşar. Her yasa için ≥ 1 mutant 🔴; kontroller ✅.

Koşu: `SK_SUNUCU_WORKTREE=<kök> python3 tools/numbers/lfk_forge_i5_mutasyon.py`
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

SUNUCU = Path(ortak_kok("ev"))
NOBET = "tools/numbers/lfk_forge_i5_guard.py"
L = "CryptoHighway/SK/Lfk/"
SERVIS, MODEL, VM, SHEET, BLOK = (L + f for f in ("SKLfkService.swift", "SKLfkModeller.swift", "SKLfkViewModel.swift",
                                                  "SKLfkEsyaSheet.swift", "SKLfkDemirciBlogu.swift"))
METIN = "CryptoHighway/SK/Bilesen/SKM4Metin.swift"
EN = "CryptoHighway/Localization/en.lproj/SKLfk.strings"
TR = "CryptoHighway/Localization/tr.lproj/SKLfk.strings"
DEFTER = "tools/i18n/lfk-i5_onaysiz_tr.txt"
ONAYLI = "tools/i18n/lfk-i5_onayli.txt"
IOS_DOSYA = (NOBET, SERVIS, MODEL, VM, SHEET, BLOK, METIN, EN, TR, DEFTER, ONAYLI, "CryptoHighway/SK/Ors/SKOrsServisi.swift")
S_LFK = "src/features/sk-lfk/lfk.service.ts"
S_DOSYA = ("src/features/sk-lfk/lfk.route.ts", S_LFK, "src/features/sk-zar/zar.service.ts")

ESKI_402 = '''        // Demircinin 402'si odak seansının bakiye satırından ÖNCE (yoksa LSA «stake» cümlesine düşer).
        case (402, "NO_GOLD"):'''
TR_AD = "CryptoHighway/Localization/tr.lproj/SKLfk.strings"

# (ad, kök "i"=iOS / "s"=Server, dosya, [(eski, yeni), …], kırmızı mı)
MUTASYON = [
    ("M1 + ucu yolu sapar (U1)", "i", SERVIS, [('"/sk/lfk/items/\\(id)/plus"', '"/sk/lfk/items/\\(id)/plus-v2"')], True),
    ("M2 forge-log GET değil (U1)", "i", SERVIS,
     [('SKM3Istemci.al("/sk/lfk/items/\\(id)/forge-log"', 'SKM3Istemci.gonder("/sk/lfk/items/\\(id)/forge-log"')], True),
    ("M3 DemirciSonucu alanı düşer (costGold) (D1)", "i", MODEL, [("    let costGold: Int\n", "")], True),
    ("M4 rolls Ors atışı değil (D1)", "i", MODEL, [("let rolls: [SKOrsAtisDTO]", "let rolls: [SKLfkAtisDTO]")], True),
    ("M5 SKLfkEsyaDTO.reforges düşer (D1)", "i", MODEL, [("    let reforges: Int?\n", "")], True),
    ("M6 /me.forge.seed okunmaz (D1)", "i", MODEL, [("    let seed: Tohum?\n", "")], True),
    ("M7 MAX_PLUS eşlenmez (H1)", "i", SERVIS, [('        case (409, "MAX_PLUS"): return .artiTavani\n', "")], True),
    ("M8 ECONOMY_CLAIM_LOST ulaşılamadı'ya düşer — kusur 2 (H1)", "i", SERVIS,
     [('case (409, "ATTEMPT_ID_REUSED"), (409, "ECONOMY_CLAIM_LOST"): return .denemeCakisti',
       'case (409, "ATTEMPT_ID_REUSED"): return .denemeCakisti\n        case (409, "ECONOMY_CLAIM_LOST"): return .ulasilamadi')], True),
    ("M9 nöbet yalnız HttpError okur — kör nokta (H1/V1)", "i", NOBET,
     [('FIRLAT = re.compile(r"(?:istemciHatasi|new HttpError)\\(', 'FIRLAT = re.compile(r"(?:new HttpError)\\(')], True),
    ("M10 Server yeni kod fırlatır, iOS eşlemez (H1)", "s", S_LFK,
     [("      const e = await tx.skLfkItem.findUnique({ where: { id: itemId } });\n      if (!e || e.userId !== uid) throw esyaYok();",
       "      const e = await tx.skLfkItem.findUnique({ where: { id: itemId } });\n      if (!e || e.userId !== uid) throw esyaYok();\n"
       "      if (e.plus < 0) throw istemciHatasi(409, 'cooling down', { itemId }, 'FORGE_COOLDOWN');")], True),
    ("M11 (402, _) NO_GOLD'dan önce — kusur 1 (H2)", "i", SERVIS,
     [(ESKI_402, '        case (402, _): return .bakiyeYok\n' + ESKI_402)], True),
    ("M12 NO_GOLD bakiyeYok'a döner (H2)", "i", SERVIS,
     [('return .altinYok((d?["costGold"] as? NSNumber)?.intValue, reforge: d?["action"] as? String == "reforge")',
       "return .bakiyeYok")], True),
    ("M13 NO_GOLD metni LSA cümlesi (H2)", "i", SERVIS,
     [('case .altinYok(_, true): return "lfk.error.noGold.reforge"', 'case .altinYok(_, true): return "lsa.error.funds"')], True),
    ("M14 başarıda kimlik bırakılmaz (A1)", "i", VM, [("                bekleyenDeneme = nil\n", "")], True),
    # X71: 1db707b2 (4xx dürüst satır) koşula «, h != .sinirli» ekledi (429'da da kimlik kalır); çapa yeni koşula.
    ("M15 ağ hatasında da kimlik bırakılır — ikinci bedel (A1)", "i", VM,
     [("if h != .ulasilamadi, h != .sinirli { bekleyenDeneme = nil }", "bekleyenDeneme = nil")], True),
    ("M16 her denemede yeni kimlik (A1)", "i", VM,
     [("bekleyenDeneme?.anahtar == anahtar ? bekleyenDeneme!.attemptId : UUID().uuidString.lowercased()",
       "UUID().uuidString.lowercased()")], True),
    ("M17 çift dokunuş kapısı düşer (A2)", "i", VM,
     [("guard !forgeIsleniyor, forgeAcik, !canli else { return }", "guard forgeAcik, !canli else { return }")], True),
    ("M18 reforge tuşu uçuşta açık (A2)", "i", BLOK,
     [("                              acik: !vm.forgeIsleniyor && !vm.canli) {", "                              acik: !vm.canli) {")], True),
    ("M19 sonuç yerel zarla (Z1)", "i", BLOK,
     [("} else if s.success {", '} else if SKZar.atisBps(sunucuTohumu: "", oyuncuTohumu: "", nonce: 0) < (s.chanceBps ?? 0) {')], True),
    ("M20 çekirdek bedeli ön izleme dışında (Z1)", "i", BLOK,
     [("u.bedelli(onizlemeBedeli(u)).metin", "u.bedelli(SKLfk.artiBedeliGold(esya.plus)).metin")], True),
    ("M21 Verify hesaplanmaz, sabit rapor (Z2)", "i", BLOK,
     [("SKAdaletDogrulama.denetle(kayit.flatMap(\\.rolls), acikTohumlar: [])",
       "SKAdaletRaporu(denetlenen: 1, tutan: 1, bekleyen: 0)")], True),
    ("M22 DTO'ya sunucu kararı Bool'u (Z2)", "i", MODEL,
     [("    let createdAt: String\n\n    var id: String { attemptId }", "    let createdAt: String\n    let verified: Bool\n\n    var id: String { attemptId }")], True),
    ("M23 taahhüt satırı tuşlardan sonra (G1 · S1)", "i", BLOK,
     [("                taahhutSatiri\n", ""), ("                defterBlogu\n", "                defterBlogu\n                taahhutSatiri\n")], True),
    ("M24 eski sunucuda da tuş çizilir (G1 · S3)", "i", BLOK, [("            if vm.forgeAcik {\n", "            if true {\n")], True),
    ("M25 forge-log 20 satır (G1 · S2)", "i", BLOK, [("kayit.prefix(5)", "kayit.prefix(20)")], True),
    ("M26 «Reforge sayısı» satırı düşer (G1 · S7)", "i", SHEET,
     [('satir(SKLfkMetin.t("lfk.sheet.reforges")', 'satir(SKLfkMetin.t("lfk.sheet.mode")')], True),
    ("M27 TR anahtarı düşer (T1)", "i", TR, [('"lfk.log.empty" = "Bu eşyada henüz + ya da Reforge yok.";\n', "")], True),
    ("M28 enYedek EN'den sapar (T1)", "i", METIN, [('"lfk.sheet.reforges": "Reforges",', '"lfk.sheet.reforges": "Reforge count",')], True),
    ("M29 TR bayt çividen sapar (T2)", "i", TR, [('"lfk.sheet.reforges" = "Reforge sayısı";', '"lfk.sheet.reforges" = "Reforge adedi";')], True),
    ("M30 onaylı defter sha bozulur (T2)", "i", ONAYLI,
     [("\tlfk.sheet.reforges\tonay 118\ta861b11ee687", "\tlfk.sheet.reforges\tonay 118\ta861b11ee680")], True),
    ("M31 onaylı defterde çapasız satır (T2)", "i", ONAYLI,
     [("\tlfk.sheet.reforges\tonay 118\ta861b11ee687\n",
       f"\tlfk.sheet.reforges\tonay 118\ta861b11ee687\n{TR_AD}\tlfk.forge.closed\tonay 118\t000000000000\n")], True),
    ("M32 sheet blok çizmez (G1/V1)", "i", SHEET, [("SKLfkDemirciBlogu(vm: vm, esya: e)", "EmptyView()")], True),
    ("M33 onaylı satır onaysız deftere döner — ters kural (T2)", "i", DEFTER,
     [("→ defter 0.\n", f"→ defter 0.\n{TR_AD}\tlfk.log.title\ttr\ta6dacfd2f018\n")], True),
    ("M34 onay 118 atfı düşer (T2)", "i", ONAYLI,
     [("\tlfk.log.title\tonay 118\t", "\tlfk.log.title\tonay 181\t")], True),
    ("M35 satır onaylıdan düşer (T2)", "i", ONAYLI, [(f"{TR_AD}\tlfk.log.empty\tonay 118\t291f07a47e61\n", "")], True),
    ("M36 400 INVALID_ATTEMPT_ID «tazelendi» der ama tazelemez (K1)", "i", SERVIS,
     [("case .artiTavani, .denemeCakisti, .denemeGecersiz, .esyaYok: return true",
       "case .artiTavani, .denemeCakisti, .esyaYok: return true")], True),
    ("M37 uyarı yenile()'den önce atanır (K1)", "i", VM,
     [("                if h.esyaTazelenir { await yenile() }\n                forgeUyari = h\n",
       "                forgeUyari = h\n                if h.esyaTazelenir { await yenile() }\n")], True),
    # Kontroller — anlamı değiştirmeyen düzenleme yeşil kalır.
    ("C1 blok başlık yorumu değişir", "i", BLOK, [("//  ═══ ZAR SUNUCUNUN", "//  ═══ ZAR SUNUCUNUN (kontrol)")], False),
    ("C2 VM yorumu değişir", "i", VM, [("/// Eşyanın adalet kaydı (son 20;", "/// Eşyanın adalet kaydı (kontrol; son 20;")], False),
]


def golge(hedef: Path) -> tuple[Path, Path]:
    ios, srv = hedef / "ios", hedef / "srv"
    for f in IOS_DOSYA:
        (ios / f).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / f, ios / f)
    for f in S_DOSYA:
        (srv / f).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(SUNUCU / f, srv / f)
    return ios, srv


def kos(ios: Path, srv: Path) -> bool:
    """True = 🔴 (çıkış 1). Ölçülemedi (2) ya da çökme kırmızı sayılmaz → hata olarak raporlanır."""
    r = subprocess.run([sys.executable, str(ios / NOBET), "--ios-kok", str(ios), "--sunucu-kok", str(srv)],
                       capture_output=True, text=True)
    if r.returncode not in (0, 1):
        raise RuntimeError(f"nöbet çıkışı {r.returncode}: {(r.stdout + r.stderr)[-300:]}")
    return r.returncode == 1


def main() -> int:
    hata, gecen = [], 0
    with tempfile.TemporaryDirectory(prefix="lfk-i5-mut-") as t:
        taban = Path(t) / "taban"
        ios, srv = golge(taban)
        if kos(ios, srv):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        for i, (ad, kok, dosya, degisim, kirmizi) in enumerate(MUTASYON):
            ios, srv = golge(Path(t) / f"m{i}")
            p = (ios if kok == "i" else srv) / dosya
            metin = p.read_text(encoding="utf-8")
            bozuk = False
            for eski, yeni in degisim:
                if metin.count(eski) != 1:
                    hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı): {eski[:50]!r}")
                    bozuk = True
                    break
                metin = metin.replace(eski, yeni)
            if bozuk:
                continue
            p.write_text(metin, encoding="utf-8")
            try:
                sonuc = kos(ios, srv)
            except RuntimeError as e:
                hata.append(f"{ad}: {e}")
                continue
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    artik = subprocess.run(["git", "-C", str(KOK), "status", "--porcelain", "--", *IOS_DOSYA],
                           capture_output=True, text=True).stdout.strip()
    if hata:
        print(f"🔴 lfk_forge_i5 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ lfk_forge_i5 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; gölgede, canlı ağaç dokunulmadı)"
          + ("" if not artik else f" · not: canlı ağaçta commit'lenmemiş değişiklik var (mutasyon değil)"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
