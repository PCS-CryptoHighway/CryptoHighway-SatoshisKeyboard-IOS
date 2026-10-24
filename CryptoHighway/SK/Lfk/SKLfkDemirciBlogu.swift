//
//  SKLfkDemirciBlogu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK eşya sheet'inin `+` / reforge bloğu (I-5 · K21-1)
//
//  ═══ NE (prototip `lfa/LfaItems.tsx` plusLfa / reforgeLfa; web ikizi `ServerLfk.tsx`) ═══
//  Taahhüt satırı · `+` ve reforge tuşları (bedel/şans çekirdekten ÖN İZLEME) ·
//  sonuç kartı · forge-log (son 5 + açığa çıkan atışların telefonda denetimi).
//
//  ═══ ZAR SUNUCUNUN ═══════════════════════════════════════════════════════
//  Başarı, atış ve yeni eşya yalnız cevaptan (`vm.forgeSonucu`). Tuş etiketi
//  çekirdeğin bedel/şansıdır (Server'ın aynı kuralları); son söz sunucunun
//  (402 NO_GOLD · 409 MAX_PLUS). Verify açığa çıkmış tohumla GEÇMİŞ atışı
//  yeniden hesaplar (`SKAdaletDogrulama`), sonucu belirlemez; tohumu dönmemiş
//  atış sayılmaz. Nöbet: `tools/numbers/lfk_forge_i5_guard.py`.
//
//  ═══ KARARLAR (plan turu, orkestra local_a8e036a3) ═══════════════════════
//  S1 taahhüt hash'i tuştan ÖNCE tek satır (M2 not §9 D5; Ors'la aynı söz) ·
//  S2 forge-log son 5 · S3 eski sunucu (`forge.open=false`) → tuş yok, kapalı
//  satırı kalır · S4 sonuç sheet içi kart (Ors damgası). Sonuç kartının
//  «Item intact» sözü Ors'unkidir (aynı rol, tek söz).
//

import SwiftUI

struct SKLfkDemirciBlogu: View {
    let vm: SKLfkViewModel
    let esya: SKLfkEsyaDTO
    @Environment(\.skBilgiAc) private var bilgiAc

    private var dil: SKParaDili { AppLocale.paraDili }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(SKLfkMetin.t("lfk.sheet.forge")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "lfa.plus")
            }
            if vm.forgeAcik {
                taahhutSatiri
                SKAksiyonTusu(etiket: onizlemeArti(esya), bicim: .birincil, boy: .esnek(asgariYukseklik: 44),
                              acik: !vm.forgeIsleniyor && !vm.canli && esya.plus < SKLfk.artiTavani) {
                    vm.demirci(esya, .arti)
                }
                SKAksiyonTusu(etiket: onizlemeReforge(esya), bicim: .birincil, boy: .esnek(asgariYukseklik: 44),
                              acik: !vm.forgeIsleniyor && !vm.canli) {
                    vm.demirci(esya, .reforge)
                }
                Text(SKLfkMetin.t("lfk.forge.dice"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                if let s = vm.forgeSonucu, s.item.id == esya.id { sonucKarti(s) }
                if let u = vm.forgeUyari {
                    SKYuzeyDurumu(metin: u.bedelli(onizlemeBedeli(u)).metin, renk: .rdlAmber)
                }
                defterBlogu
            } else {
                SKKotasyonSatiri(etiket: SKLfkMetin.t("lfk.sheet.plus"), deger: onizlemeArti(esya))
                if let d = onizlemeReforgeBedeli(esya) {
                    SKKotasyonSatiri(etiket: SKLfkMetin.t("lfk.sheet.reforge"), deger: d)
                }
                SKYuzeyDurumu(metin: SKLfkMetin.t("lfk.forge.closed"))
            }
        }
        .torenVurusu(tetik: vm.forgeTetik, vurgu: SKLfkBicim.nadirlikRengi(esya.rarity), kose: RDLOlcu.kartKosesi)
        .task(id: esya.id) {
            if vm.forgeAcik, vm.forgeDefterleri[esya.id] == nil { await vm.defteriOku(esya.id) }
        }
    }

    // MARK: - Taahhüt (S1)

    @ViewBuilder private var taahhutSatiri: some View {
        if let h = vm.forgeTohumu {
            Text(verbatim: String(format: AppLocale.t("sk.ors.adalet.taahhut", value: "commit %@ · verifiable"),
                                  SKAdaletDogrulama.kisaHash(h)))
                .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                .foregroundStyle(Color.rdlVeri)
        } else {
            Text(verbatim: AppLocale.t("sk.ors.adalet.taahhutyok", value: "No commitment yet — dice need the server."))
                .rdlYazi(.satirMetni).skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
        }
    }

    // MARK: - Sonuç kartı (S4) — yalnız sunucu cevabı

    private func sonucKarti(_ s: SKLfkDemirciSonucuDTO) -> some View {
        let atis = s.rolls.first.map { SKLfkBicim.tam($0.bps, dil: dil) } ?? "—"
        let esik = SKLfkBicim.tam(s.chanceBps ?? 0, dil: dil)
        let baslik: String
        let govde: String
        if s.reforge {
            baslik = SKLfkMetin.t("lfk.forge.result.reforged")
            govde = SKLfkBicim.f("lfk.forge.result.reforgedBody", SKLfkBicim.ikincil(s.item, dil: dil))
        } else if s.success {
            baslik = SKLfkBicim.esyaAdi(s.item)
            govde = SKLfkBicim.f("lfk.forge.result.plusOk", atis, esik)
        } else {
            baslik = AppLocale.t("sk.ors.orsu.saglam", value: "Item intact")
            govde = SKLfkBicim.f("lfk.forge.result.plusFailBody", atis, esik, s.item.plus)
        }
        let renk = s.success ? Color.rdlVeri : Color.rdlAmber
        return VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: baslik).rdlYazi(.kartBasligi).foregroundStyle(renk).skTekSatir()
            Text(verbatim: govde).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(renk.opacity(0.6), lineWidth: 1))
        .transition(.opacity)
    }

    // MARK: - Forge-log (S2) — son 5, açılan atışlar telefonda

    @ViewBuilder private var defterBlogu: some View {
        if let h = vm.forgeDefterHatasi[esya.id] {
            Text(verbatim: h.metin).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
        } else if let kayit = vm.forgeDefterleri[esya.id] {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(SKLfkMetin.t("lfk.log.title")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                if kayit.isEmpty {
                    // Kanonik boş durum: başlık · Verify'ın ne yapacağı · kapı = zarın nasıl denetlendiği
                    // (Ors'un onaylı sözleri; `forge.dice` ⓘ Ors adalet kartıyla aynı).
                    EmptyListView(title: SKLfkMetin.t("lfk.log.empty"),
                                  subtitle: AppLocale.t("sk.ors.adalet.bekliyor", value: "Verify recomputes every revealed roll on this phone."),
                                  actionTitle: AppLocale.t("sk.ors.adalet.ac", value: "How it's checked"),
                                  action: { bilgiAc(SKBilgiIstegi(kimlik: "forge.dice", canli: [])) })
                } else {
                    ForEach(kayit.prefix(5)) { r in
                        Text(verbatim: defterSatiri(r))
                            .rdlYazi(.satirMetni).monospacedDigit()
                            .foregroundStyle(r.success ? Color.rdlMetin : Color.rdlSoluk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    let rapor = SKAdaletDogrulama.denetle(kayit.flatMap(\.rolls), acikTohumlar: [])
                    Text(verbatim: dogrulamaMetni(rapor))
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(rapor.denetlenen == 0 ? Color.rdlSoluk : (rapor.hepsiTutuyor ? Color.rdlVeri : Color.rdlZarar))
                }
            }
            .padding(.top, normalizeHeight(4))
        }
    }

    private func defterSatiri(_ r: SKLfkDemirciSonucuDTO) -> String {
        let altin = SKLfkBicim.tam(r.costGold, dil: dil)
        if r.reforge { return SKLfkBicim.f("lfk.log.reforge", SKLfkBicim.ikincil(r.item, dil: dil), altin) }
        let atis = r.rolls.first.map { SKLfkBicim.tam($0.bps, dil: dil) } ?? "—"
        let esik = SKLfkBicim.tam(r.chanceBps ?? 0, dil: dil)
        return r.success ? SKLfkBicim.f("lfk.log.plusOk", r.item.plus, atis, esik, altin)
                         : SKLfkBicim.f("lfk.log.plusFail", atis, esik, altin)
    }

    /// Ors kartının sözleri (aynı rol, tek söz): hiç açık atış yok · x / y tutuyor.
    private func dogrulamaMetni(_ r: SKAdaletRaporu) -> String {
        if r.denetlenen == 0 {
            return AppLocale.t("sk.ors.adalet.hicyok", value: "No revealed rolls yet — the seed turns after its rolls.")
        }
        if r.hepsiTutuyor { return AppLocale.plural("sk.ors.adalet.tutuyor", r.tutan, r.denetlenen, r.denetlenen) }
        return AppLocale.plural("sk.ors.adalet.tutmuyor", r.tutan, r.denetlenen, r.denetlenen)
    }

    // MARK: - Ön izleme (çekirdek; sunucu son sözü söyler)

    private func onizlemeArti(_ e: SKLfkEsyaDTO) -> String {
        guard e.plus < SKLfk.artiTavani else { return SKLfkMetin.t("lfk.sheet.plus.max") }
        return SKLfkBicim.f("lfk.sheet.plus.value", e.plus + 1, SKLfkBicim.tam(SKLfk.artiBedeliGold(e.plus), dil: dil),
                            SKLfk.artiSansiBps(e.plus) / 100)
    }

    private func onizlemeReforge(_ e: SKLfkEsyaDTO) -> String {
        guard let n = SKLfkNadirlik(rawValue: e.rarity) else { return SKLfkMetin.t("lfk.sheet.reforge") }
        return SKLfkBicim.f("lfk.forge.reforge.value", SKLfkBicim.tam(SKLfk.yenidenDovmeBedeliGold(n), dil: dil))
    }

    private func onizlemeReforgeBedeli(_ e: SKLfkEsyaDTO) -> String? {
        guard let n = SKLfkNadirlik(rawValue: e.rarity) else { return nil }
        return SKLfkBicim.f("lfk.sheet.gold", SKLfkBicim.tam(SKLfk.yenidenDovmeBedeliGold(n), dil: dil))
    }

    /// NO_GOLD'da sunucu bedeli gelmezse gösterilecek ön izleme bedeli.
    private func onizlemeBedeli(_ h: SKLfkHatasi) -> Int {
        if case .altinYok(_, true) = h, let n = SKLfkNadirlik(rawValue: esya.rarity) { return SKLfk.yenidenDovmeBedeliGold(n) }
        return SKLfk.artiBedeliGold(esya.plus)
    }
}
