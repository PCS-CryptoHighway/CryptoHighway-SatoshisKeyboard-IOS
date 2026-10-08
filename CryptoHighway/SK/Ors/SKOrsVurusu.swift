//
//  SKOrsVurusu.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Örsün kendisi (prototip `Anvil.tsx`): seçili eşyanın adı · sezon/seri ·
//  büyük `+N` · kademe · kaldıraç · sıradaki basamak · taahhüt satırı (not §9
//  D5: vuruştan ÖNCE yüzeyde) · STRIKE / TRANSFORM · şans satırı · sonuç
//  damgası. CH örsünün vuruş düğmesi seçilen nesne SK ise buraya dağıtılır
//  (kanca 4, not §5).
//
//  ═══ TÖREN: İKİ MOTOR, TEK `TorenVurusu` ═════════════════════════════════
//  Sonuç sunucudan dönünce `tetik` bir artar → `torenVurusu` (3 vuruş:
//  çarpma · tutuş · oturuş, RDLMotion'un harfleri) kademenin kendi rengiyle
//  bir kez oynar. Kıvılcım/buhar paylaşılan parçacık host'undan
//  (`SKParcacikHavuzu.ortak`); host boşken kare saati durur.
//  `repeatForever` YOK, zamanlayıcı YOK: prototipin 230 ms'lik elle kurulmuş
//  vuruşları `asyncAfter` ister ve `TorenVurusu` başlığının anlattığı kusur
//  sınıfıdır — burada ritim tek keyframe'dedir.
//
//  ═══ DÜRÜST SONUÇ ═════════════════════════════════════════════════════════
//  Damga yalnız sunucu cevabıyla doğar; ağ düşerse "ulaşılamadı" satırı ve
//  aynı `strikeId` ile yeniden deneme (bedel iki kez kesilmez).
//

import SwiftUI

struct SKOrsVurusu: View {
    let servis: SKOrsServisi
    let nesne: SKOrsNesneDTO
    let boost: Bool
    let onizleme: SKOrsOnizleme?

    @State private var vuruyor = false
    @State private var tetik = 0
    @State private var damga: Damga?
    @State private var hata: SKOrsVurusHatasi?

    private struct Damga: Equatable {
        let basari: Bool
        let metin: String
    }

    var body: some View {
        let renk = nesne.kademe.map(SKKademeRengi.parlama) ?? Color.rdlVurgu
        SKOrsKart(baslik: baslik, rozet: AppLocale.t("sk.ors.rozet.oyunici", value: "IN-GAME")) {
            VStack(spacing: normalize(8)) {
                Text(verbatim: kunye)
                    .rdlYazi(.etiket).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(verbatim: "+\(nesne.plus)")
                    .rdlYazi(.sonucDegeri).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlVurgu)
                RDLCarpanliMetin(kademeSatiri)   // `PARAGON · 3,5x`: kasa x'i büyütmez
                    .rdlYazi(.etiket).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                Text(verbatim: siradakiSatiri)
                    .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlMetin)

                if let d = damga {
                    Text(verbatim: d.metin)
                        .rdlYazi(d.basari ? .ekranDegeri : .satirMetni).skTekSatir()
                        .foregroundStyle(d.basari ? Color.rdlVurgu : Color.rdlVeri)
                        .transition(.opacity)
                }

                vurusDugmesi(renk: renk)

                Text(verbatim: altSatir)
                    .rdlYazi(.satirMetni).skTekSatir()
                    .foregroundStyle(hata != nil ? Color.rdlZarar : Color.rdlSoluk)
                taahhutSatiri
            }
            .frame(maxWidth: .infinity)
        }
        .torenVurusu(tetik: tetik, vurgu: renk, kose: RDLOlcu.kartKosesi)
        .onChange(of: nesne.id) { _, _ in damga = nil; hata = nil }
    }

    // MARK: - Parçalar

    private var baslik: String {
        if nesne.efsane { return SKOrsMetin.efsaneAdi } // yanmış PAL, PAL diye yazılmaz (KARAR 28 b)
        return nesne.master
            ? "\(AppLocale.t("sk.ors.masterad", value: "Quantum Reforge Master")) \(SKOrsMetin.kademeAdi(nesne.tier)) +\(nesne.plus)"
            : SKKlavyeMerdiveni.klavyeAdi(nesne.kademe ?? .standard, nesne.plus)
    }

    private var kunye: String {
        String(format: AppLocale.t("sk.ors.orsu.kunye", value: "SEASON %d · NO. %04d"), nesne.season ?? 1, nesne.serial)
    }

    private var kademeSatiri: String {
        let ad = SKOrsMetin.kademeAdi(nesne.tier).buyukHarf(.kod)
        guard !nesne.master, let k = nesne.kademe else { return ad }
        let x = SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac(k, nesne.plus), dil: AppLocale.paraDili)
        return nesne.efsane ? x : "\(ad) · \(x)"
    }

    private var siradakiSatiri: String {
        guard let o = onizleme, let hedef = o.nereye else {
            return AppLocale.t("sk.ors.orsu.tepe", value: "The top of the ladder")
        }
        if o.tur == .transform {
            return String(format: AppLocale.t("sk.ors.orsu.donusum", value: "next: transform into %@"),
                          SKKlavyeMerdiveni.kademeAdi(hedef.kademe))
        }
        let x = nesne.master ? "" : " · " + SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac(hedef.kademe, hedef.arti), dil: AppLocale.paraDili)
        return String(format: AppLocale.t("sk.ors.orsu.sonraki", value: "next: +%d"), hedef.arti) + x
    }

    private var vurulabilir: Bool {
        guard servis.durum == .hazir, let o = onizleme else { return false }
        return o.engel == nil && o.tur != .max && !vuruyor
    }

    private func vurusDugmesi(renk: Color) -> some View {
        Button { vur() } label: {
            Text(verbatim: onizleme?.tur == .transform
                 ? AppLocale.t("sk.ors.orsu.donustur", value: "TRANSFORM")
                 : AppLocale.t("sk.ors.orsu.vur", value: "STRIKE"))
                .rdlYazi(.tus).skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
                .rdlTusIcBoslugu(.tus, 32)
                .frame(minHeight: 52)
                .background(Color.rdlVurgu.opacity(0.10), in: RoundedRectangle(cornerRadius: RDLOlcu.tusKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.tusKosesi).stroke(Color.rdlVurgu, lineWidth: 2))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!vurulabilir)
        .opacity(vurulabilir ? 1 : 0.4)
        .background(GeometryReader { g in Color.clear.preference(key: SKOrsOrsMerkezi.self, value: g.frame(in: .global)) })
        .onPreferenceChange(SKOrsOrsMerkezi.self) { merkez = $0 }
    }

    @State private var merkez: CGRect = .zero

    private var altSatir: String {
        if let h = hata { return AppLocale.t(h.metinAnahtari) }
        if let d = servis.durum.metinAnahtari { return AppLocale.t(d) }
        guard let o = onizleme else { return " " }
        let sans = SKOrsOnizlemeHesabi.yuzde(o.sansBps, dil: AppLocale.paraDili)
        return boost && o.sansBps >= 10_000
            ? String(format: AppLocale.t("sk.ors.orsu.sansboost", value: "%@ chance · Boost Scroll makes it certain"), sans)
            : String(format: AppLocale.t("sk.ors.orsu.sans", value: "%@ chance · no Boost Scroll"), sans)
    }

    /// Not §9 D5 — vuruştan önce yüzeyde tek satır.
    @ViewBuilder private var taahhutSatiri: some View {
        if let h = servis.esyalar?.seed.hash {
            Text(verbatim: String(format: AppLocale.t("sk.ors.adalet.taahhut", value: "commit %@ · verifiable"),
                                  SKAdaletDogrulama.kisaHash(h)))
                .rdlYazi(.satirMetni).skTekSatir().monospacedDigit()
                .foregroundStyle(Color.rdlVeri)
        }
    }

    // MARK: - Vuruş

    private func vur() {
        guard vurulabilir else { return }
        vuruyor = true
        hata = nil
        damga = nil
        SFXManager.shared.haptic(.heavy)
        let nokta = CGPoint(x: merkez.midX, y: merkez.minY)
        SKParcacikHavuzu.ortak.yay(.spark, nokta: nokta, sayi: 18, guc: 1)
        let kopyaNesne = nesne
        Task {
            let sonuc = await servis.vur(kopyaNesne.id, boost: boost, copy: true)
            vuruyor = false
            switch sonuc {
            case .success(let c):
                tetik += 1
                if c.success {
                    SFXManager.shared.haptic(.successPop)
                    SKParcacikHavuzu.ortak.yay(.spark, nokta: nokta, sayi: 50, guc: 1.5)
                    let metin = c.log.donusum ? SKOrsMetin.kademeAdi(c.log.toTier) : "+\(c.log.toPlus)"
                    withAnimation(RDLMotion.honest(RDLMotion.state)) { damga = Damga(basari: true, metin: metin) }
                } else {
                    SFXManager.shared.haptic(.warning)
                    SKParcacikHavuzu.ortak.yay(.steam, nokta: nokta, sayi: 22, guc: 1)
                    withAnimation(RDLMotion.honest(RDLMotion.state)) {
                        damga = Damga(basari: false, metin: AppLocale.t("sk.ors.orsu.saglam", value: "Item intact"))
                    }
                }
            case .failure(let h):
                SFXManager.shared.haptic(.warning)
                hata = h
            }
        }
    }
}

/// Vuruş düğmesinin küresel çerçevesi — parçacık host'u küresel nokta ister.
private struct SKOrsOrsMerkezi: PreferenceKey {
    static let defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) { value = nextValue() }
}
