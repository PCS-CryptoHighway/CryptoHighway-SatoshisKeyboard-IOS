//
//  SKLfkEsyaSheet.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK eşya sheet'i (I5-a)
//
//  ═══ NE (prototip `lfa/LfaItems.tsx` seçili eşya paneli) ════════════════
//  İşaret + ad + nadirlik · Passive ⓘ lfa.items · Active ⓘ lfa.powers ·
//  Secondary ⓘ lfa.reforge · Form · TAK / ÇIKAR (`/items/:id/equip`) ·
//  + ve reforge'un bedeli ve şansı (çekirdekten, gerçek sayı) ⓘ lfa.plus.
//
//  ═══ ARKASI OLMAYAN EYLEM ÇİZİLMEZ (M4 notu §9 D3) ══════════════════════
//  · `+` ve reforge: sunucu bugün `forge.open=false` (409 FORGE_NOT_OPEN, M2
//    doğrulanabilir zarı). Bedel/şans satırı yazılır; tuş ÇİZİLMEZ, tek satır
//    "forge'un doğrulanabilir zarıyla açılır". Zar açılınca tuşlar M2'nin
//    sözleşmesiyle gelir (başarı cevabı bugün tanımlı değil — uydurulmaz).
//  · NFT'ye çevirme: sunucuda uç yok → tuş yok.
//  · Sezon ve seri numarası: `LfkEsya`da yok → yazılmaz.
//

import SwiftUI

struct SKLfkEsyaSheet: View {
    let vm: SKLfkViewModel
    let esyaId: String
    @Environment(\.dismiss) private var kapat

    private var esya: SKLfkEsyaDTO? { vm.esyalar.first { $0.id == esyaId } }

    var body: some View {
        ScrollView {
            if let e = esya {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    HStack(spacing: normalizeWidth(8)) {
                        SKLfkGlyph(baseId: e.baseId, rarity: e.rarity, boy: normalize(46))
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            Text(verbatim: SKLfkBicim.esyaAdi(e))
                                .rdlYazi(.kartBasligi).foregroundStyle(Color.rdlVurgu).skTekSatir()
                            Text(verbatim: SKLfkBicim.nadirlikAdi(e.rarity))
                                .rdlYazi(.satirMetni).foregroundStyle(SKLfkBicim.nadirlikRengi(e.rarity)).skTekSatir()
                        }
                        Spacer(minLength: 0)
                        if vm.takili(e) { SKRozet(metin: SKLfkMetin.t("lfk.equipped"), renk: .rdlVeri) }
                    }

                    VStack(spacing: normalizeHeight(6)) {
                        satir(SKLfkMetin.t("lfk.sheet.passive"), bilgi: "lfa.items", SKLfkBicim.pasif(e, dil: AppLocale.paraDili))
                        satir(SKLfkMetin.t("lfk.sheet.active"), bilgi: "lfa.powers",
                              SKLfkBicim.gucAdi(e) + ": " + SKLfkBicim.gucAciklamasi(e))
                        satir(SKLfkMetin.t("lfk.sheet.secondary"), bilgi: "lfa.reforge", SKLfkBicim.ikincil(e, dil: AppLocale.paraDili))
                        satir(SKLfkMetin.t("lfk.sheet.form"), bilgi: nil,
                              SKLfkMetin.t(e.nftItemId == nil ? "lfk.sheet.form.item" : "lfk.sheet.form.nft"))
                        satir(SKLfkMetin.t("lfk.sheet.mode"), bilgi: nil, SKLfkMetin.t("lfk.sheet.mode.\(modAnahtari(e))"))
                    }

                    let takili = vm.takili(e)
                    SKAksiyonTusu(etiket: SKLfkMetin.t(takili ? "lfk.unequip" : "lfk.equip"), bicim: .birincil,
                                  boy: .esnek(asgariYukseklik: 44), acik: !vm.esyaIsleniyor && !vm.canli) {
                        vm.tak(e, !takili)
                    }
                    if let u = vm.esyaUyari {
                        SKYuzeyDurumu(metin: SKLfkMetin.t(u.metinAnahtari), renk: .rdlAmber)
                    }

                    // + ve reforge: gerçek bedel/şans; zar kapalıyken tuş yok (D3).
                    VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(SKLfkMetin.t("lfk.sheet.forge")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            SKBilgiDugmesi(kimlik: "lfa.plus")
                        }
                        SKKotasyonSatiri(etiket: SKLfkMetin.t("lfk.sheet.plus"), deger: artiSatiri(e))
                        if let n = SKLfkNadirlik(rawValue: e.rarity) {
                            SKKotasyonSatiri(etiket: SKLfkMetin.t("lfk.sheet.reforge"),
                                             deger: SKLfkBicim.f("lfk.sheet.gold", SKLfkBicim.tam(SKLfk.yenidenDovmeBedeliGold(n), dil: AppLocale.paraDili)))
                        }
                        if !vm.forgeAcik {
                            SKYuzeyDurumu(metin: SKLfkMetin.t("lfk.forge.closed"))
                        }
                    }
                }
                .padding(normalize(16))
            } else {
                SKYuzeyDurumu(metin: SKLfkMetin.t("lfk.error.item"))
                    .padding(normalize(16))
            }
        }
        .background(Color.rdlZemin.ignoresSafeArea())
        #if DEBUG
        .task {
            guard SKLaserProbu.esyaDegistir, let e = esya else { return }
            try? await Task.sleep(for: .seconds(1.5))
            vm.tak(e, !vm.takili(e))
        }
        #endif
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func satir(_ etiket: String, bilgi: String?, _ deger: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: etiket).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                if let bilgi { SKBilgiDugmesi(kimlik: bilgi) }
            }
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: deger)
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func artiSatiri(_ e: SKLfkEsyaDTO) -> String {
        guard e.plus < SKLfk.artiTavani else { return SKLfkMetin.t("lfk.sheet.plus.max") }
        return SKLfkBicim.f("lfk.sheet.plus.value", e.plus + 1, SKLfkBicim.tam(SKLfk.artiBedeliGold(e.plus), dil: AppLocale.paraDili),
                            SKLfk.artiSansiBps(e.plus) / 100)
    }

    private func modAnahtari(_ e: SKLfkEsyaDTO) -> String {
        SKLfkTaban(rawValue: e.baseId)?.mod.rawValue ?? "both"
    }
}
