//
//  SKOrsTarif.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  RECIPE — seçili klavye/Master'ın bir sonraki basamağı (prototip
//  `Recipe.tsx`): adım · gold · Virtual $ · malzeme (Copy Scroll) · Boost
//  anahtarı · şans · Master sınırı · engel. CH tarif kartının yerine, seçilen
//  nesne SK ise gelir (kanca 2, not §5).
//
//  ═══ İKİ HESAP, TEK KARAR ═════════════════════════════════════════════════
//  Yerel önizleme saf çekirdekten (`SKForge.sonrakiAdim/adimBedeli/ihtimalBps/
//  engel`) anında çizilir; sunucunun `preview`ı gelince SAYILAR onunkidir
//  (sunucu doğrular, not §2.1). Vuruşun kararını her zaman sunucu verir.
//  Yerel parametre `SKForgeParametreleri.prototipDemo`: sunucunun
//  `sk.config.ts` sayılarıyla aynı (M0 KARARI: prototip sayıları aynen).
//
//  ═══ YAPILMAMIŞ ŞEY ÇİZİLMEZ (not §9 D8 · h.42) ═══════════════════════════
//  KEYS bakiyesi/fiyatı M2'de yok. Standard'ın 10 seviyesi KEYS istemez;
//  sonrası isteyen adımda satır "Standard ladder complete." der, bedel
//  satırı KEYS yazmaz, vuruş kapalıdır — "yakında" etiketi yok.
//
//  Boost Scroll SK'de şansı %100 yapar; CH'de +5/scroll (en çok 5) — fark ⓘ
//  `forge.chance`ta (h.29 denetçi notu), yüzeyde değil.
//

import SwiftUI

// MARK: - Saf önizleme

struct SKOrsOnizleme: Equatable {
    let tur: SKForgeAdimTuru
    let nereye: SKForgeNesne?
    let gold: Int
    /// Sent.
    let usdSent: Int
    let sansBps: Int
    /// Engel KODU (`SKOrsEngelMetni`); nil = vurulabilir.
    let engel: String?
    /// Sunucunun engel cümlesi (yalnız sunucu önizlemesinde).
    let engelMetni: SKOrsEngelMetniDTO?
    /// Sayılar sunucudan mı (true) yoksa yerel çekirdekten mi.
    let sunucudan: Bool
}

enum SKOrsOnizlemeHesabi {
    static let parametreler = SKForgeParametreleri.prototipDemo

    static func hesapla(nesne: SKOrsNesneDTO, master: SKOrsNesneDTO?, kit: SKOrsKitDTO,
                        boost: Bool, sunucu: SKOrsOnizlemeDTO?) -> SKOrsOnizleme? {
        guard let n = nesne.nesne else { return nil }
        let adim = SKForge.sonrakiAdim(n)
        let bedel = SKForge.adimBedeli(adim, parametreler)
        // Sıra sunucuyla aynı (S2-b sözleşmesi, ilk tutan): LEGEND_LOST › TRIAL › MAX › KEYS ›
        // Master › (malzeme) › Copy Scroll › Boost Scroll; gold/$ yetersizliği
        // (NO_GOLD/NO_FUNDS) yalnız sunucuda — bakiye burada okunmaz.
        let yerelEngel: String? = {
            if nesne.kayip { return "LEGEND_LOST" }
            if nesne.trial { return "TRIAL" }
            if adim.tur == .max { return "MAX" }
            if bedel.key > 0 { return "KEYS_REQUIRED" }
            switch SKForge.engel(kindMaster: nesne.master, adim: adim, master: master?.nesne) {
            case .masterYok?: return "MASTER_MISSING"
            case .masterSeviyesiDusuk?: return "MASTER_LEVEL"
            case .masterKademesiDusuk?: return "MASTER_TIER"
            case nil: break
            }
            if kit.copy < 1 { return "NO_COPY_SCROLL" }
            if boost && kit.boost < 1 { return "NO_BOOST_SCROLL" }
            return nil
        }()
        if let s = sunucu {
            return SKOrsOnizleme(tur: SKForgeAdimTuru(rawValue: s.step.type) ?? adim.tur, nereye: adim.nereye,
                                 gold: s.cost.gold, usdSent: s.cost.usd, sansBps: s.chanceBps,
                                 engel: s.blocker, engelMetni: s.blockerText, sunucudan: true)
        }
        return SKOrsOnizleme(tur: adim.tur, nereye: adim.nereye, gold: bedel.gold, usdSent: bedel.usd * 100,
                             sansBps: SKForge.ihtimalBps(adim, parametreler, boost: boost && kit.boost > 0),
                             engel: yerelEngel, engelMetni: nil, sunucudan: false)
    }

    /// EN `90%` · `12.5%` · TR `%90` · `%12,5` — prototipin `toFixed(chance % 100 ? 1 : 0)`i;
    /// tek biçimleyici `SKSayi.bps` (0–1 hane, sondaki sıfır düşer; K6 · I-K6-4).
    static func yuzde(_ bps: Int, dil: SKParaDili) -> String {
        SKSayi.bps(Double(bps), dil: dil, hane: 0...1)
    }
}

// MARK: - Kart

struct SKOrsTarif: View {
    let servis: SKOrsServisi
    let nesne: SKOrsNesneDTO
    @Binding var boost: Bool
    let onizleme: SKOrsOnizleme?

    var body: some View {
        SKOrsKart(baslik: AppLocale.t("sk.ors.tarif.baslik", value: "RECIPE"), bilgi: "forge.recipe") {
            VStack(alignment: .leading, spacing: normalize(8)) {
                if let o = onizleme {
                    Text(verbatim: adimMetni(o))
                        .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                        .foregroundStyle(Color.rdlMetin)
                    if o.engel != "KEYS_REQUIRED" && o.tur != .max {
                        bedelSatiri(AppLocale.t("sk.ors.tarif.gold", value: "gold"), SKSayi.sayi(Double(o.gold), hane: 0...2, dil: AppLocale.paraDili))
                        bedelSatiri(AppLocale.t("sk.ors.tarif.dolar", value: "Virtual $"),
                                    SKStrikeBicim.dolar(Double(o.usdSent) / 100, dil: AppLocale.paraDili))
                        malzemeSatiri
                        boostSatiri
                        sansSatiri(o)
                    }
                    if let m = masterSatiri { Text(verbatim: m).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk) }
                    if let e = o.engel {
                        Text(verbatim: SKOrsEngelMetni.metin(kod: e, sunucu: o.engelMetni))
                            .rdlYazi(.satirMetni).skTekSatir()
                            .foregroundStyle(e == "KEYS_REQUIRED" || e == "MAX" ? Color.rdlVeri : Color.rdlZarar)
                    }
                }
            }
        }
    }

    private func adimMetni(_ o: SKOrsOnizleme) -> String {
        guard let hedef = o.nereye, let simdi = nesne.nesne else {
            return AppLocale.t("sk.ors.engel.tepe")
        }
        if o.tur == .transform {
            return String(format: AppLocale.t("sk.ors.tarif.donusum", value: "Transform: %@ → %@ · leverage unchanged"),
                          SKKlavyeMerdiveni.kademeAdi(simdi.kademe), SKKlavyeMerdiveni.kademeAdi(hedef.kademe))
        }
        let x = nesne.master ? "" : " · " + SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac(simdi.kademe, simdi.arti), dil: AppLocale.paraDili)
            + " → " + SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac(hedef.kademe, hedef.arti), dil: AppLocale.paraDili)
        return String(format: AppLocale.t("sk.ors.tarif.seviye", value: "Level: +%d → +%d"), simdi.arti, hedef.arti) + x
    }

    private func bedelSatiri(_ etiket: String, _ deger: String) -> some View {
        HStack {
            Text(verbatim: etiket).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Spacer(minLength: normalize(8))
            Text(verbatim: deger).rdlYazi(.satirMetni).skTekSatir().monospacedDigit().foregroundStyle(Color.rdlMetin)
        }
        .frame(minHeight: normalize(22))
        .overlay(alignment: .bottom) { Rectangle().fill(Color.rdlCizgi.opacity(0.6)).frame(height: 1) }
    }

    /// Malzeme: her vuruş bir Copy Scroll ister (prototip `material: 'copy'`).
    /// Aynı eşyanın kopyasını malzeme yapmak M2 sözleşmesinde yok (§4.2 `copy: bool`).
    private var malzemeSatiri: some View {
        let n = servis.esyalar?.scrolls.copy ?? 0
        return HStack {
            Text(verbatim: AppLocale.t("sk.ors.tarif.malzeme", value: "Material"))
                .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            SKBilgiDugmesi(kimlik: "forge.copy").frame(height: RDLOlcu.bilgiCapi)
            Spacer(minLength: normalize(8))
            Text(verbatim: String(format: AppLocale.t("sk.ors.tarif.copy", value: "Copy Scroll ×%d"), n))
                .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                .foregroundStyle(n > 0 ? Color.rdlMetin : Color.rdlZarar)
        }
        .frame(minHeight: 44)
    }

    private var boostSatiri: some View {
        let n = servis.esyalar?.scrolls.boost ?? 0
        return HStack {
            Text(verbatim: String(format: AppLocale.t("sk.ors.tarif.boost", value: "Boost Scroll ×%d"), n))
                .rdlYazi(.satirMetni).skTekSatir().monospacedDigit().foregroundStyle(Color.rdlMetin)
            SKBilgiDugmesi(kimlik: "forge.boost").frame(height: RDLOlcu.bilgiCapi)
            Spacer(minLength: normalize(8))
            Toggle("", isOn: $boost)
                .labelsHidden()
                .tint(Color.rdlVurgu)
                .accessibilityLabel(AppLocale.t("sk.ors.tarif.boostac", value: "Use a Boost Scroll"))
        }
        .frame(minHeight: 44)
    }

    private func sansSatiri(_ o: SKOrsOnizleme) -> some View {
        HStack(alignment: .lastTextBaseline) {
            Text(verbatim: AppLocale.t("sk.ors.tarif.sans", value: "Chance of success"))
                .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            SKBilgiDugmesi(kimlik: "forge.chance").frame(height: RDLOlcu.bilgiCapi)
            Spacer(minLength: normalize(8))
            Text(verbatim: SKOrsOnizlemeHesabi.yuzde(o.sansBps, dil: AppLocale.paraDili))
                .rdlYazi(.ekranDegeri).skTekSatir().monospacedDigit()
                .foregroundStyle(o.sansBps >= 10_000 ? Color.rdlVeri : Color.rdlVurgu)
        }
    }

    /// Master sınırı: hiçbir eşya Master'ın seviyesini aşamaz.
    private var masterSatiri: String? {
        guard !nesne.master, let m = servis.esyalar?.masters.first, let mn = m.nesne else { return nil }
        return String(format: AppLocale.t("sk.ors.tarif.mastersinir", value: "Master %@ +%d caps items at level %d"),
                      SKKlavyeMerdiveni.kademeAdi(mn.kademe), mn.arti, SKForge.genelSeviye(mn))
    }
}
