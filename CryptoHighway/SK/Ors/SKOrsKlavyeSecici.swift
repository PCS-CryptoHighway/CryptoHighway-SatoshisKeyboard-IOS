//
//  SKOrsKlavyeSecici.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Tek örsün eşya seçicisindeki SK satırları (prototip `ItemPicker.tsx`):
//  QUANTUM REFORGE MASTER bölümü + KEYBOARDS bölümü. CH eşyaları
//  `QuantumForgeView`in kendi listesinde kalır; bu satırlar o listeye
//  kanca 1 ile eklenir (not §5) — E-1 o dosyayı geçene dek probe'da tek başına.
//
//  Trial klavye listelenir ama seçilemez (prototip kuralı: "Trial · can't be
//  reforged"); satır nedenini söyler. Liste deneme klavyesi tutarken KEYBOARDS
//  başlığının sağında TRIAL ⓘ `forge.trial` durur (web `ItemPicker` aynası,
//  Blok 173/175); söz satır rozetinin sözüdür. `forge.nft` bağlanmaz (KARAR
//  75 a). Liste boşsa nedeni servisin durumu söyler — örnek klavye çizilmez.
//
//  ═══ ORTAK KART ═══════════════════════════════════════════════════════════
//  `SKOrsKart` M1-E §4 `SKYuzeyKarti` sözleşmesinin (köşe `kartKosesi` · iç
//  `kartIcBosluk` · başlık `.kartBasligi` + ⓘ + isteğe bağlı rozet · nesir
//  yuvası yok) bu dilimdeki TEK kopyasıdır. `SKYuzeyKarti` (E-2, `SK/Bilesen`)
//  doğduğunda bu sarmalayıcının gövdesi ona iner; çağrı yerleri değişmez.
//

import SwiftUI

// MARK: - Ortak kart (SKYuzeyKarti sözleşmesi)

struct SKOrsKart<Govde: View>: View {
    let baslik: String
    var bilgi: String? = nil
    var rozet: String? = nil
    @ViewBuilder let govde: () -> Govde

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                Text(verbatim: baslik)
                    .rdlYazi(.kartBasligi).skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                if let bilgi { SKBilgiDugmesi(kimlik: bilgi) }
                Spacer(minLength: 0)
                if let rozet { SKOrsRozet(metin: rozet, renk: Color.rdlSoluk) }
            }
            govde()
        }
        .padding(RDLOlcu.kartIcBosluk)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }
}

/// Rozet rolünün geometrisi (M1-E §4 `SKRozet`: 700 · 10 · 0,15 em · 18 px).
/// `SKRozet` doğunca bu tip ona iner.
struct SKOrsRozet: View {
    let metin: String
    let renk: Color

    var body: some View {
        Text(verbatim: metin)
            .rdlYazi(.rozet).skTekSatir()
            .foregroundStyle(renk)
            .rdlTusIcBoslugu(.rozet, 6)
            .frame(height: RDLOlcu.rozetYuksekligi)
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.cipKosesi).stroke(renk.opacity(0.6), lineWidth: 1))
    }
}

// MARK: - Seçici

struct SKOrsKlavyeSecici: View {
    let servis: SKOrsServisi
    @Binding var secili: String?

    var body: some View {
        SKOrsKart(baslik: AppLocale.t("sk.ors.secici.baslik", value: "KEYBOARD & MASTER"), bilgi: "forge.master") {
            VStack(alignment: .leading, spacing: normalize(8)) {
                if let d = servis.durum.metinAnahtari {
                    durumSatiri(AppLocale.t(d))
                } else if servis.durum != .hazir {
                    durumSatiri(AppLocale.t("sk.ors.durum.yukleniyor", value: "Reading your items…"))
                } else if let e = servis.esyalar {
                    bolum(AppLocale.t("sk.ors.secici.master", value: "QUANTUM REFORGE MASTER"), e.masters,
                          bos: AppLocale.t("sk.ors.secici.masteryok", value: "No Master yet."))
                    bolum(AppLocale.t("sk.ors.secici.klavyeler", value: "KEYBOARDS"), e.keyboards,
                          bos: AppLocale.t("sk.ors.secici.klavyeyok", value: "No keyboards yet."),
                          denemeBilgisi: e.keyboards.contains(where: \.trial))
                }
            }
        }
    }

    private func durumSatiri(_ s: String) -> some View {
        Text(verbatim: s).rdlYazi(.satirMetni).skTekSatir().foregroundStyle(Color.rdlSoluk)
    }

    @ViewBuilder
    private func bolum(_ baslik: String, _ nesneler: [SKOrsNesneDTO], bos: String,
                       denemeBilgisi: Bool = false) -> some View {
        HStack(spacing: normalize(6)) {
            Text(verbatim: baslik).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Spacer(minLength: normalize(8))
            if denemeBilgisi {
                Text(verbatim: AppLocale.t("sk.ors.rozet.trial", value: "TRIAL"))
                    .rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
                SKBilgiDugmesi(kimlik: "forge.trial")
            }
        }
        if nesneler.isEmpty {
            durumSatiri(bos)
        } else {
            ForEach(nesneler) { n in satir(n) }
        }
    }

    private func satir(_ n: SKOrsNesneDTO) -> some View {
        let aktif = secili == n.id
        return Button {
            guard n.elde else { return }
            SFXManager.shared.haptic(.selectionChange)
            secili = n.id
        } label: {
            HStack(spacing: normalize(8)) {
                VStack(alignment: .leading, spacing: normalize(2)) {
                    Text(verbatim: SKOrsMetin.ad(n))
                        .rdlYazi(.satirMetni).skTekSatir()
                        .foregroundStyle(Color.rdlMetin)
                    RDLCarpanliMetin(SKOrsMetin.altSatir(n))   // kaldıraç `12,5x`: kasa x'i büyütmez
                        .rdlYazi(.etiket).skTekSatir().monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                }
                Spacer(minLength: normalize(8))
                SKOrsRozet(metin: SKOrsMetin.rozet(n), renk: n.elde ? Color.rdlVurgu : Color.rdlSoluk)
            }
            .padding(.horizontal, normalize(12))
            .frame(minHeight: 44)
            .background(aktif ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                        in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(aktif ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(n.elde ? 1 : 0.4)
        .accessibilityAddTraits(aktif ? .isSelected : [])
    }
}

// MARK: - Metin (oyuncunun okuduğu adlar — tek yer)

enum SKOrsMetin {
    static func kademeAdi(_ ham: String) -> String {
        SKOrsKademe.coz(ham).map(SKKlavyeMerdiveni.kademeAdi) ?? ham
    }

    /// Satoshi's Keyboard kanonik addır (çevrilmez, eki yoktur): koruyucunun
    /// elindeki de kaybedilen de bu adla görünür; yanmış PAL, PAL diye yazılmaz
    /// (DERSLER KARAR 28 b).
    static let efsaneAdi = "Satoshi's Keyboard"

    static func ad(_ n: SKOrsNesneDTO) -> String {
        if n.master { return AppLocale.t("sk.ors.masterad", value: "Quantum Reforge Master") }
        if n.efsane { return efsaneAdi }
        return "\(kademeAdi(n.tier)) +\(n.plus)"
    }

    static func rozet(_ n: SKOrsNesneDTO) -> String {
        if n.kayip { return AppLocale.t("sk.ors.rozet.kayip", value: "LOST") }
        if n.trial { return AppLocale.t("sk.ors.rozet.trial", value: "TRIAL") }
        return AppLocale.t("sk.ors.rozet.oyunici", value: "IN-GAME")
    }

    static func altSatir(_ n: SKOrsNesneDTO) -> String {
        if n.kayip {
            guard let no = n.lostToKeeperNo else {
                return AppLocale.t("sk.ors.secici.kayipnosuz", value: "Lost · can't be reforged")
            }
            return String(format: AppLocale.t("sk.ors.secici.kayip", value: "Lost to Keeper No. %d"), no)
        }
        if n.trial { return AppLocale.t("sk.ors.secici.trial", value: "Trial · can't be reforged") }
        let seviye = n.nesne.map { SKForge.genelSeviye($0) } ?? n.plus
        let seviyeMetni = String(format: AppLocale.t("sk.ors.seviye", value: "level %d"), seviye)
        // Kademe adı [K] İngilizce; satır `.etiket` kasasıyla büyür → `.kod` (TR'de PRİMAL değil).
        if n.master { return "\(kademeAdi(n.tier).buyukHarf(.kod)) +\(n.plus) · \(seviyeMetni)" }
        let x = n.kademe.map { SKKlavyeMerdiveni.kaldiracYazisi(SKKlavyeMerdiveni.kaldirac($0, n.plus), dil: AppLocale.paraDili) } ?? ""
        return "\(x) · \(seviyeMetni) · #\(String(format: "%04d", n.serial))"
    }
}
