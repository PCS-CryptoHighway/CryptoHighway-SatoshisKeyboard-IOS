//
//  SKLfkEsyaSheet.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK eşya sheet'i (I5-a)
//
//  ═══ NE (prototip `lfa/LfaItems.tsx` seçili eşya paneli) ════════════════
//  İşaret + ad + nadirlik · Passive ⓘ lfa.items · Active ⓘ lfa.powers ·
//  Secondary ⓘ lfa.reforge · Form · Reforge sayısı · TAK / ÇIKAR (`/items/:id/equip`) ·
//  + ve reforge ⓘ lfa.plus (`SKLfkDemirciBlogu`, I-5).
//
//  ═══ ARKASI OLMAYAN EYLEM ÇİZİLMEZ (M4 notu §9 D3) ══════════════════════
//  · `+` ve reforge: S5-a′'den beri M2'nin doğrulanabilir zarıyla AÇIK; tuşlar,
//    taahhüt satırı, sonuç kartı ve forge-log `SKLfkDemirciBlogu`nda. Eski
//    sunucu `forge.open=false` derse tuş çizilmez, bedel/şans + kapalı satırı kalır.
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
                        if let n = e.reforges {
                            satir(SKLfkMetin.t("lfk.sheet.reforges"), bilgi: nil, SKLfkBicim.tam(n, dil: AppLocale.paraDili))
                        }
                    }

                    let takili = vm.takili(e)
                    SKAksiyonTusu(etiket: SKLfkMetin.t(takili ? "lfk.unequip" : "lfk.equip"), bicim: .birincil,
                                  boy: .esnek(asgariYukseklik: 44), acik: !vm.esyaIsleniyor && !vm.canli) {
                        vm.tak(e, !takili)
                    }
                    if let u = vm.esyaUyari {
                        SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                    }

                    // + ve reforge (I-5): sunucunun zarı; zar kapalıyken tuş yok (D3).
                    SKLfkDemirciBlogu(vm: vm, esya: e)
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
        .onDisappear { vm.demirciSifirla() }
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

    private func modAnahtari(_ e: SKLfkEsyaDTO) -> String {
        SKLfkTaban(rawValue: e.baseId)?.mod.rawValue ?? "both"
    }
}
