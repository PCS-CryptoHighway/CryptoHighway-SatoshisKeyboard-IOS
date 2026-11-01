#!/usr/bin/env python3
"""esya_adi_kaynagi_guard MUTASYON SINAVI (iOS Blok 296, KARAR 105) — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "numbers" / "esya_adi_kaynagi_guard.py"
UYG = KOK / "CryptoHighway"
SATIN = UYG / "View" / "Main" / "Purchase" / "PurchaseScreen.swift"
KURUCU_VM = UYG / "ViewModel" / "FounderOfferViewModel.swift"
ROZET = UYG / "Model" / "LFABadge.swift"
ROZET_KESIT = UYG / "NewComponents" / "Activity" / "LFABadgeSection.swift"
LFA_VM = UYG / "ViewModel" / "LFAViewModel.swift"
PAKET_DTO = UYG / "Service" / "BackendService" / "PackCatalogService.swift"
KURUCU_DTO = UYG / "Service" / "BackendService" / "StoreOffersService.swift"
TESLIM = UYG / "Components" / "Animations" / "PackRevealHost.swift"
ESYA_ADI = UYG / "Model" / "EsyaAdi.swift"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
FORGE = UYG / "View" / "Main" / "Forge" / "QuantumForgeView.swift"
KUNYE = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
DEFTER306 = KOK / "tools" / "i18n" / "ad306_onaysiz_tr.txt"
DEFTER_CAPA = "# Onay 34 §L: #9 forge.tut.gate.desc ONAY — defter 0 (dosya kalır; nöbette ONAYLI_306, ters kural).\n"
HAT_SERIT = UYG / "Components" / "Identity" / "LineDepthRail.swift"
HAT_CEKIRDEK = UYG / "Components" / "Identity" / "HatDerinligiCekirdegi.swift"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 teslim satırı adı koddan yeniden üretir (split/capitalized)", SATIN,
     "            let ad = item.esyaAdi\n",
     '            let ad = item.itemCode.split(separator: "_").map { $0.capitalized }.joined(separator: " ")\n', True),
    ("M2 Caravan kurucu satırı koddan ad üretir (replacingOccurrences)", KURUCU_VM,
     "            let ad = item.esyaAdi\n",
     '            let ad = item.itemCode.replacingOccurrences(of: "_", with: " ")\n', True),
    ("M3 rozet çipine sabit «AtackMaster» döner", ROZET,
     "            EsyaAdi.goster(name ?? katalog(itemCode), kod: itemCode)",
     '            itemCode == "ATACK_MASTER" ? "AtackMaster" : EsyaAdi.goster(name ?? katalog(itemCode), kod: itemCode)', True),
    ("M4 Starter teslim satırı sabit EN kısaltmaya döner", SATIN,
     "                lines: packCatalogVM.starterPaketi\n"
     "                    .map { dynamicPackContentsLine($0) }\n"
     "                    .map { $0.isEmpty ? [] : [$0] } ?? []",
     '                lines: ["Chaos Blade + 3x Boost + 3x Copy"]', True),
    ("M5 paket DTO `name` düşer", PAKET_DTO,
     "    /// katalogda yoksa `null`. Eski sunucu göndermez → `nil` → kod gösterilir.\n    let name: String?\n",
     "    /// katalogda yoksa `null`. Eski sunucu göndermez → `nil` → kod gösterilir.\n", True),
    ("M6 kurucu DTO `name` düşer", KURUCU_DTO,
     "    /// KARAR 105 (c) · Server Blok 290 add-only: katalog adı; yoksa `nil` → kod.\n    let name: String?\n",
     "", True),
    ("M7 teslim sözleşmesi `name` istemez", TESLIM,
     "    var name: String? { get }\n", "", True),
    ("M8 tek kural kodu güzelleştirir", ESYA_ADI,
     "else { return kod }", "else { return kod.capitalized }", True),
    ("M9 rozet çipi küçülmez", ROZET_KESIT,
     "                .minimumScaleFactor(0.75)\n", "", True),
    ("M10 rozet çipi ham kodu doğrudan basar", ROZET_KESIT,
     "Text(item.displayName(katalog: lfaVM.katalogAdi))", "Text(item.itemCode)", True),
    ("M11 EN değerinde eşya kodu", EN,
     '"purchase.starter.item1" = "Chaos Blade at +0";',
     '"purchase.starter.item1" = "Chaos Blade (ITM_001) at +0";', True),
    ("M12 TR değerinde «Atack Master»", TR,
     '"purchase.starter.item1" = "Chaos Blade, +0";',
     '"purchase.starter.item1" = "Chaos Blade, +0 · Atack Master";', True),
    ("M13 `katalogAdi` kalkar", LFA_VM,
     "    func katalogAdi(_ kod: String) -> String? {", "    func sunucuAdi(_ kod: String) -> String? {", True),
    ("M14 SetItem sabit tabloya döner (switch itemCode)", ROZET,
     "        func displayName(katalog: (String) -> String?) -> String {\n",
     "        func displayName(katalog: (String) -> String?) -> String {\n"
     "            switch itemCode { default: break }\n", True),
    ("M15 kısaltılmış «1x Copy» literal", KURUCU_VM,
     'return parts.joined(separator: " + ")',
     'return parts.isEmpty ? "1x Copy" : parts.joined(separator: " + ")', True),
    # ── Blok 306 (KARAR 105 e/b) ──
    ("M16 EN değerine bitişik «RefineMaster» döner", EN,
     '"forge.rfm.required" = "Refine Master required";',
     '"forge.rfm.required" = "RefineMaster required";', True),
    ("M17 Forge durum satırına sabit «RefineMaster» literal", FORGE,
     'Text(verbatim: "\\(vm.refineMasterAdi) +\\(vm.refineMasterLevel) ")',
     'Text(verbatim: "RefineMaster +\\(vm.refineMasterLevel) ")', True),
    ("M18 TR büyük harf «REFINEMASTER» döner", TR,
     '"forge.refineFire" = "REFINE FIRE (REFINE MASTER)";', '"forge.refineFire" = "REFINE FIRE (REFINEMASTER)";', True),
    # Defter boş (onay 34): çapa son başlık satırı.
    ("M19 boş deftere bayat satır girer", DEFTER306,
     DEFTER_CAPA, DEFTER_CAPA + "mut.bayat    # x\n", True),
    ("M20 onay 34'le çıkan #9 deftere döner", DEFTER306,
     DEFTER_CAPA, DEFTER_CAPA + "forge.tut.gate.desc    # geri\n", True),
    ("M21 künye alt satırı ham koda döner", KUNYE,
     "RDLBuyukMetin(EsyaAdi.goster(item.name, kod: item.itemCode))", "RDLBuyukMetin(item.itemCode)", True),
    ("M22 ölü cümle-anahtarına çağıran doğar", FORGE,
     'Text(LocalizedStringKey("forge.rfm.required"))', 'Text(LocalizedStringKey("RefineMaster required"))', True),
    ("M23 hat katkı listesi ham koda döner", HAT_SERIT,
     "Text(verbatim: EsyaAdi.goster(parca.name, kod: parca.itemCode))", "Text(verbatim: parca.itemCode)", True),
    ("M24 HatParcasi envanter adını almaz", HAT_SERIT,
     "acquisition: $0.acquisition,\n                       name: $0.name)", "acquisition: $0.acquisition)", True),
    ("M25 HatParcasi ad alanını kaybeder", HAT_CEKIRDEK,
     "    var name: String? = nil\n", "", True),
    ("M26 ActiveBadge passiveName okumaz", ROZET,
     "        let passiveName: String?\n", "", True),
    ("M27 rozet pasif adı passiveName'i atlar", ROZET,
     "EsyaAdi.goster(passiveName ?? katalog(itemCode), kod: itemCode)", "EsyaAdi.goster(katalog(itemCode), kod: itemCode)", True),
    ("M28 aktif rozet başlığı stat etiketine döner", ROZET_KESIT,
     "Text(verbatim: active.pasifAdi(katalog: lfaVM.katalogAdi))", "Text(active.itemCode.map { lfaVM.pasifEsyaAdi($0) } ?? active.displayName)", True),
    ("M29 onaylı satır deftere döner (onay 33 ters kural)", DEFTER306,
     DEFTER_CAPA, DEFTER_CAPA + "forge.err.masterNone    # geri\n", True),
    ("M30 onaylı TR değeri adı kaybeder", TR,
     '"forge.rfm.required" = "Refine Master gerekli";', '"forge.rfm.required" = "Usta gerekli";', True),
    ("M31 #9 yeniden «butonu»", TR,
     "Altındaysa Reforge düğmesi ölü kalır", "Altındaysa Reforge butonu ölü kalır", True),
    ("C4 anahtar METNİNDE «RefineMaster» sayılmaz", EN,
     '"forge.rfm.required" = "Refine Master required";',
     '"forge.rfm.required" = "Refine Master required";\n"mut RefineMaster key" = "Refine Master";', False),
    ("C1 yorumdaki eski kalıp sayılmaz", ROZET,
     "    struct SetItem: Decodable, Identifiable {\n",
     '    // eski: "OmegatsuMaster" · itemCode.split(separator: "_") · "3x Boost + 3x Copy"\n'
     "    struct SetItem: Decodable, Identifiable {\n", False),
    ("C2 tam ad «3x Boost Scroll» literal serbest", KURUCU_VM,
     'return parts.joined(separator: " + ")',
     'return parts.isEmpty ? "3x Boost Scroll" : parts.joined(separator: " + ")', False),
    ("C3 .strings yorumunda kod serbest", EN,
     '"purchase.starter.item1" = "Chaos Blade at +0";',
     '/* ITM_002 · Atack */\n"purchase.starter.item1" = "Chaos Blade at +0";', False),
]


def kos() -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode != 0


def main() -> int:
    if kos():
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos()
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos():
        hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 esya_adi_kaynagi mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ esya_adi_kaynagi mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
