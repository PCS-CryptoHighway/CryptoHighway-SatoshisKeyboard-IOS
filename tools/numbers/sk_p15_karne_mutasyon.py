#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — I-P15b (P15 akış + seçim tabloları + tur karnesi + bekleme) nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar (boş sayım · sütun · işlemsiz NET · VOID ücreti · dipnot · kare 5 boş hâl · 0/0 · FEE ·
sayılan · bekleme · rol · aritmetik · kablo · sözlük); `sk_p15_karne_guard` onunla ölmek zorundadır (çıkış 1). Kaynak
ağacın GEÇİCİ kopyası (`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
(Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_p15_karne_guard.py"
K15 = "CryptoHighway/SK/Train/SKP15Karnesi.swift"
KK = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
DS = "CryptoHighway/SK/Train/SKDefterSunum.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
MOD = "CryptoHighway/SK/Train/SKTrainModelleri.swift"
DK = "CryptoHighway/SK/Train/SKDersKarti.swift"

MUTANTLAR = [
    # ── X20 · ders kartı akış kapsam satırı ──
    ("X20-1 satır kalıp adından çizilir", DK, "guard let hal = SKTrainKartKapsamHali.hal(kart.akisKapsam) else { return nil }",
     "guard kart.kalip == .sikisma, let hal = SKTrainKartKapsamHali.hal(kart.akisKapsam) else { return nil }"),
    ("X20-2 okunamadı «—» yerine TAM", DK, 'case .okunamadi: deger = "—"', 'case .okunamadi: deger = AppLocale.t("sk.train.p15.kapsam.tam", value: "FULL · FLOOR")'),
    ("X20-3 satır kartta çizilmez", DK, "if let a = Self.akisKapsamSatiri(kart) {", "if false, let a = Self.akisKapsamSatiri(kart) {"),
    ("X20-4 değer rengi metin (pilot soluk)", DK, "SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlSoluk)", "SKKotasyonSatiri(etiket: a.etiket, deger: a.deger, degerRengi: .rdlMetin)"),
    ("X20-5 etiket anahtarı TR'de yok", TR, '"sk.train.kart.akisKapsam" = "ÖLÇÜM";\n', ""),
    # ── kare 4 tabloları ──
    ("M1 akış sayımı 0 iken «0» basılır", K15, "guard let say = k.map({ sayim($0.akis, s) }), say.n > 0 else",
     "guard let say = k.map({ sayim($0.akis, s) }), say.n >= 0 else"),
    ("M2 TUT sütununa DÖN yazılır", K15, "Hucre(metin: tam(say.tuttu, dil), rol: .veri)", "Hucre(metin: tam(say.geriDondu, dil), rol: .veri)"),
    ("M3 seçim N 0 iken «0» basılır", K15, "guard let r = k.map({ satir($0.secim, s) }), r.n > 0 else",
     "guard let r = k.map({ satir($0.secim, s) }), r.n >= 0 else"),
    ("M4 işlemsiz NET «$0.00»", K15, "r.netP1x.map { pnl($0, dil) } ?? bos", "pnl(r.netP1x ?? 0, dil)"),
    ("M5 BRÜT → NET işlem yokken de", K15, "k.flatMap { k in islem ?", "k.flatMap { k in true ?"),
    ("M6 VOID ücreti düşer", K15, "let ek = v.ucretP1x > 0 ?", "let ek = v.ucretP1x < 0 ?"),
    ("M7 gri satır dipnotu yok", K15, "if (k?.secim.YOK.n ?? 0) > 0 {", "if (k?.secim.YOK.n ?? 0) > 9 {"),
    ("M8 VOID dipnotu yok", K15, "if let s = voidSebepleri, (k?.void.n ?? 0) > 0 {", "if let s = voidSebepleri, (k?.void.n ?? 0) > 9 {"),
    # Engel 1 (I-P15b iniş): dipnot sebebe göre.
    ("M31 kopuş VOID'i de «borsa kaydı gelmedi»", K15, 'if s.contains(where: { $0 != "offline" && $0 != "closed" }) {', "if !s.isEmpty {"),
    ("M32 kopuş dipnotu yok", K15, '            if s.contains("offline") {', '            if s.contains("closed") {'),
    ("M33 sebep bilinmeden nodata", K15, "if let s = voidSebepleri, (k?.void.n ?? 0) > 0 {", "if let s = voidSebepleri ?? [\"nodata\"], (k?.void.n ?? 0) > 0 {"),
    ("M34 SKKarne sebepleri geçirmez", "CryptoHighway/SK/Train/SKKarne.swift", "p15VoidSebepleri: p15VoidSebepleri, seferId: sefer.id,", "seferId: sefer.id,"),
    # ── kare 5 ──
    ("M9 kırılım yokken kare 5 «0» (P03 uclu emsali «—»)", K15, "let k5 = k.flatMap { (!seferAcik || $0.cumle != nil) && $0.kirilim > 0 ? $0 : nil }",
     "let k5 = k.flatMap { (!seferAcik || $0.cumle != nil) ? $0 : nil }"),
    # X29: tur bitene dek kare 5 «—» (pilot `real`).
    ("M40 süren seferde ara sayılar", K15, "let k5 = k.flatMap { (!seferAcik || $0.cumle != nil) && $0.kirilim > 0 ? $0 : nil }",
     "let k5 = k.flatMap { $0.kirilim > 0 ? $0 : nil }"),
    ("M41 cümle gelince de «—»", K15, "let k5 = k.flatMap { (!seferAcik || $0.cumle != nil) && $0.kirilim > 0 ? $0 : nil }",
     "let k5 = k.flatMap { !seferAcik && $0.kirilim > 0 ? $0 : nil }"),
    ("M42 görünüm sefer açıklığını geçirmez", K15, "SKP15KarneSunum.kur(karne, seferAcik: seferAcik,", "SKP15KarneSunum.kur(karne, seferAcik: false,"),
    ("M10 oran 0/0 «—»", K15, "        guard let s else { return bos }", "        guard let s, s.n > 0 else { return bos }"),
    ("M11 kare 5 FEE işlemsizde «—»", K15, "deger: k5.map { pnl(-$0.ucretP1x, dil) } ?? bos),", "deger: ucret),"),
    ("M12 HELD üçlüsü DÖN'ü basar", K15, "deger: sayiHucresi(k5?.tuttu, .veri)", "deger: sayiHucresi(k5?.geriDondu, .veri)"),
    # ── bekleme ──
    ("M13 sayılan seçimsizi de sayar (kirilim)", K15, "let sayilan = k.map { $0.sayilan ?? ($0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n) }",
     "let sayilan = k.map { $0.kirilim }"),
    # ── X27: «sayılan» Server alanından; yedek yalnız alansız eski karnede ──
    ("M35 istemci yine sayar (Server alanı okunmaz)", K15, "let sayilan = k.map { $0.sayilan ?? ($0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n) }",
     "let sayilan = k.map { $0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n }"),
    ("M36 eski karne yedeği kırılımı sayar", K15, "let sayilan = k.map { $0.sayilan ?? ($0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n) }",
     "let sayilan = k.map { $0.sayilan ?? $0.kirilim }"),
    ("M37 model alanı zorunlu çözer (eski karne düşer)", MOD, "kirilim = try c.decode(Int.self, forKey: .kirilim)\n        sayilan = try c.decodeIfPresent(Int.self, forKey: .sayilan)",
     "kirilim = try c.decode(Int.self, forKey: .kirilim)\n        sayilan = try c.decode(Int.self, forKey: .sayilan)"),  # X101: P16 aynı satırı taşır; çapa P15 bağlamıyla
    ("M38 model alanı okumaz", MOD, "kirilim = try c.decode(Int.self, forKey: .kirilim)\n        sayilan = try c.decodeIfPresent(Int.self, forKey: .sayilan)",
     "kirilim = try c.decode(Int.self, forKey: .kirilim)\n        sayilan = nil"),
    ("M39 kalkan HESAP İSTİSNASI geri yazılır", K15, "    /// ESKİ KARNE YEDEĞİ (orkestra kararı, gerekçeli)",
     "    /// HESAP İSTİSNASI (KARAR 61)\n    /// ESKİ KARNE YEDEĞİ (orkestra kararı, gerekçeli)"),
    ("M14 bekleme biten seferde de", K15, "guard seferAcik, k?.cumle == nil else { return nil }", "guard k?.cumle == nil else { return nil }"),
    # ── rol ──
    ("M15 akış on vurgu (539 R)", K15, "case .on: return .veri", "case .on: return .vurgu"),
    ("M16 ücret rolü metin", K15, "$0.ucretP1x > 0 ? pnl(-$0.ucretP1x, dil) : nil } ?? bos",
     "$0.ucretP1x > 0 ? Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar($0.ucretP1x), dil: dil), rol: .metin) : nil } ?? bos"),
    ("M17 BRÜT → NET yön rolsüz", K15, "rol: rol(SKDefterSunum.yonRolu(SKTrainPara.dolar(k.netP1x)))) : nil } ?? bos",
     "rol: .metin) : nil } ?? bos"),
    ("M29 TUTTU yeşil (rol kuralı)", K15, "deger: sayiHucresi(k5?.tuttu, .veri)", "deger: sayiHucresi(k5?.tuttu, .vurgu)"),
    ("M30 artı net yeşil rolüne döner", K15, "        case .veri: return .veri\n", "        case .veri: return .metin\n"),
    # ── aritmetik (KARAR 61) ──
    ("M18 istemci kırılımı toplar", K15, "deger: sayiHucresi(k5?.kirilim, .metin)", "deger: sayiHucresi(k5.map { $0.tuttu + $0.geriDondu }, .metin)"),
    ("M19 yedek gerekçesi silinir", K15, "    /// ESKİ KARNE YEDEĞİ (orkestra kararı, gerekçeli)", "    /// YEDEK (orkestra kararı, gerekçeli)"),
    # ── kablo ──
    ("M20 case P15 kopuk", KK, "case \"P15\": SKP15Karnesi(karne: karne, seferAcik: seferAcik, ucretOrani: ucretOrani, voidSebepleri: p15VoidSebepleri)", "case \"P15\": EmptyView()"),
    ("M21 varMi P15'i taşımaz", KK, '"P14", "P15", "P16"', '"P14", "P16"'),  # X101: P16/P18 listeye eklendi; çapa komşularıyla
    ("M22 defter P15 satırı bağsız", DS, "satirlar += p15Satirlari(g.sonuc, sozluk: soz)", "satirlar += []"),
    # ── 375 ölçümü ──
    ("M26 P15 parçaları ölçüme bağlı değil", "CryptoHighway/SK/Train/SKP11GenislikOlcumu.swift",
     "return p + SKP11aGenislikParcalari.parcalar() + SKP15GenislikParcalari.parcalar()", "return p + SKP11aGenislikParcalari.parcalar()"),
    ("M27 375 fikstürü elle değişir", "CryptoHighway/SK/Train/SKP15GenislikFiksturu.swift", "enum SKP15GenislikFiksturu {", "enum SKP15GenislikFiksturu { // elle"),
    ("M28 defter parçası düşer", "CryptoHighway/SK/Train/SKP15GenislikParcalari.swift", 'P(ad: "p15Defter"', 'P(ad: "p15Defter2"'),
    # ── sözlük ──
    ("M23 EN ayna Server'dan ayrışır", EN, '"sk.train.p15.akis.part" = "PART MEASURED";', '"sk.train.p15.akis.part" = "PARTLY MEASURED";'),
    ("M24 TR anahtar yok", TR, '"sk.train.p15.karne.baslik" = "Sıkışma turu";\n', ""),
    ("M25 iOS'ta doğan anahtar (A4)", K15, 'case .GEC: return soz.t("sk.train.p03.gec", "PASS")', 'case .GEC: return soz.t("sk.train.p15.gec", "PASS")'),
]


# X27 · Server tarafı: nöbetin okuduğu Server dosyalarının GEÇİCİ kopyası bozulur (`CHW_SERVER=<kopya>`); Server'a yazılmaz.
SKS = "src/features/sk-train/kalip/sikisma.ts"
SUNUCU_MUTANTLAR = [
    ("S1 Server `sayilan` hesaplamaz", SKS, "    sayilan: biten.filter((r) => r.sayilir === true).length,", "    sayilan: biten.length,"),
    ("S2 şemada `sayilan` isteğe bağlı", "src/features/sk-train/train.schema.ts", "    kirilim: z.number().int().min(0),\n    sayilan: z.number().int().min(0),\n",
     "    kirilim: z.number().int().min(0),\n    sayilan: z.number().int().min(0).optional(),\n"),  # X101: P16 şeması aynı satırı taşır
    ("S3 `sayilir` tanımı değişir (yedeğin dayanağı)", SKS, "const sayilir = secim !== 'YOK'", "const sayilir = true"),
]


def kos(td: Path, sunucu: Path | None = None) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    if sunucu is not None:
        env.pop("SK_SUNUCU_WORKTREE", None)
        env["CHW_SERVER"] = str(sunucu)
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def sunucu_kopyasi(hedef: Path) -> None:
    sys.path.insert(0, str(KOK / "tools/ortak"))
    from sunucu_kok import ortak_kok  # noqa: E402
    import shutil
    kok = Path(ortak_kok())
    for d in ("src/features/sk-train", "src/content/sk/i18n"):
        shutil.copytree(kok / d, hedef / d)


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
        with tempfile.TemporaryDirectory() as ts:
            sd = Path(ts)
            sunucu_kopyasi(sd)
            r = kos(td, sd)
            print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış Server kopyası) → çıkış {r}")
            kotu += r != 0
            for ad, dosya, eski, yeni in SUNUCU_MUTANTLAR:
                p = sd / dosya
                asil = p.read_text(encoding="utf-8")
                if asil.count(eski) != 1:
                    print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                    kotu += 1
                    continue
                try:
                    p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                    r = kos(td, sd)
                finally:
                    p.write_text(asil, encoding="utf-8")
                print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
                kotu += r != 1
    n = len(MUTANTLAR) + len(SUNUCU_MUTANTLAR) + 2
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {n - kotu}/{n}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
