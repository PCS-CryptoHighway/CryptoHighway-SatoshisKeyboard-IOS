//
//  SKAdaletKarti.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  FAIRNESS — doğrulanabilir zarın kartı (prototip `screens/forge/Fairness.tsx`).
//  Not §9 D5: taahhüt hash'i vuruştan ÖNCE yüzeyde tek satırdır (örs kartı,
//  `SKOrsVurusu`); nonce · oyuncu tohumu · atış · Verify ikinci katmandadır
//  (bu kart). Kanıt temiz durur, mekanizma istenince açılır.
//
//  ═══ VERIFY YERELDE HESAPLANIR ════════════════════════════════════════════
//  `SKAdaletDogrulama.denetle` her atışı açığa çıkmış tohumla
//  `SKZar.atisDogru`ya verir: hash tohumdan mı çıkıyor, atış (bps) o tohum +
//  oyuncu tohumu + nonce'tan mı çıkıyor. Sunucunun "doğru" diyen bir alanı
//  YOK; olsaydı bile okunmazdı. Nöbet: `tools/numbers/sk_adalet_guard.py`
//  (çağrı buradan kalkarsa ya da DTO'ya bir karar alanı girerse kırmızı).
//
//  Tohum dönmeden (20 atış ya da oyuncu tohumu değişimi) hesaplanacak atış
//  yoktur — kart bunu söyler, "doğrulandı" demez.
//

import SwiftUI

// MARK: - Saf doğrulama (görünümsüz)

struct SKAdaletRaporu: Equatable {
    /// Tohumu açığa çıkmış, yeniden hesaplanan atış sayısı.
    let denetlenen: Int
    /// Hesabı tutan atış sayısı.
    let tutan: Int
    /// Tohumu henüz açığa çıkmamış atış sayısı (hesaplanamaz — sayılmaz).
    let bekleyen: Int

    var hepsiTutuyor: Bool { denetlenen > 0 && tutan == denetlenen }
}

enum SKAdaletDogrulama {
    /// Her atış için tohum: satırın kendi `serverSeed`i (sunucu açığa çıktıktan
    /// sonra doldurur) ya da açığa çıkmış tohumlar listesinde aynı hash.
    static func denetle(_ atislar: [SKOrsAtisDTO], acikTohumlar: [SKOrsAcikTohumDTO]) -> SKAdaletRaporu {
        let tohumlar = Dictionary(acikTohumlar.map { ($0.hash, $0.serverSeed) }, uniquingKeysWith: { a, _ in a })
        var denetlenen = 0
        var tutan = 0
        var bekleyen = 0
        for a in atislar {
            guard let tohum = a.serverSeed ?? tohumlar[a.seedHash] else { bekleyen += 1; continue }
            denetlenen += 1
            if SKZar.atisDogru(sunucuTohumu: tohum, hash: a.seedHash,
                               oyuncuTohumu: a.clientSeed, nonce: a.nonce, bps: a.bps) {
                tutan += 1
            }
        }
        return SKAdaletRaporu(denetlenen: denetlenen, tutan: tutan, bekleyen: bekleyen)
    }

    /// Aktif tohum dönene dek kalan atış (sunucu `rotateAt`/`nonceCount` verirse).
    static func donuseKalan(_ t: SKOrsAktifTohumDTO) -> Int? {
        guard let r = t.rotateAt, let n = t.nonceCount else { return nil }
        return max(0, r - n)
    }

    /// Yüzeydeki kısa hash: `9f3a…c2` (ilk 4 · son 2 hane).
    static func kisaHash(_ h: String) -> String {
        guard h.count > 8 else { return h }
        return "\(h.prefix(4))…\(h.suffix(2))"
    }
}

// MARK: - Kart

struct SKAdaletKarti: View {
    let servis: SKOrsServisi
    /// Probe: ikinci katman açık doğar (`-sk_ors verify`).
    var acikBaslar = false

    @State private var acik = false
    @State private var rapor: SKAdaletRaporu?
    @State private var donduruyor = false

    var body: some View {
        SKOrsKart(baslik: AppLocale.t("sk.ors.adalet.baslik", value: "FAIRNESS"), bilgi: "forge.dice") {
            VStack(alignment: .leading, spacing: normalize(8)) {
                taahhutSatiri
                if acik { ikinciKatman }
                Button {
                    SFXManager.shared.haptic(.light)
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) { acik.toggle() }
                } label: {
                    Text(verbatim: acik ? AppLocale.t("sk.ors.adalet.kapat", value: "Hide details")
                                        : AppLocale.t("sk.ors.adalet.ac", value: "How it's checked"))
                        .rdlYazi(.dugme).skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .onAppear { if acikBaslar { acik = true } }
    }

    // Yüzey: tek satır taahhüt (not §9 D5).
    @ViewBuilder private var taahhutSatiri: some View {
        if let h = servis.esyalar?.seed.hash ?? servis.tohumlar?.active.hash {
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

    // İkinci katman: hash · oyuncu tohumu · nonce · dönüş · son atış · Verify.
    @ViewBuilder private var ikinciKatman: some View {
        let aktif = servis.esyalar?.seed ?? servis.tohumlar?.active
        VStack(alignment: .leading, spacing: normalize(6)) {
            if let aktif {
                satir(AppLocale.t("sk.ors.adalet.hash", value: "Committed seed hash"), aktif.hash, veri: true)
            }
            if let cs = servis.esyalar?.clientSeed {
                satir(AppLocale.t("sk.ors.adalet.oyuncutohumu", value: "Your seed"), cs, veri: false)
            }
            if let n = aktif?.nonceCount {
                satir(AppLocale.t("sk.ors.adalet.nonce", value: "Next nonce"), "\(n)", veri: false)
            }
            if let aktif, let kalan = SKAdaletDogrulama.donuseKalan(aktif) {
                satir(AppLocale.t("sk.ors.adalet.donus", value: "Seed reveals in"),
                      AppLocale.plural("sk.ors.adalet.atis", kalan, kalan), veri: false)
            }
            if let son = servis.defter.first?.roll {
                satir(AppLocale.t("sk.ors.adalet.sonatis", value: "Last roll"),
                      "#\(son.nonce) · \(son.bps)", veri: false)
            }
            HStack(spacing: normalize(8)) {
                Button {
                    SFXManager.shared.haptic(.medium)
                    rapor = SKAdaletDogrulama.denetle(servis.defter.map(\.roll),
                                                      acikTohumlar: servis.tohumlar?.revealed ?? [])
                } label: {
                    Text(verbatim: AppLocale.t("sk.ors.adalet.verify", value: "VERIFY"))
                        .rdlYazi(.dugme).skTekSatir()
                        .foregroundStyle(Color.rdlVurguUstu)
                        .rdlTusIcBoslugu(.dugme, 12)
                        .frame(minHeight: 44)
                        .background(Color.rdlVurgu, in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
                }
                .buttonStyle(.plain)
                .disabled(servis.durum != .hazir)
                .opacity(servis.durum == .hazir ? 1 : 0.4)

                Button {
                    guard !donduruyor else { return }
                    donduruyor = true
                    SFXManager.shared.haptic(.light)
                    Task {
                        _ = await servis.istemciTohumunuDegistir()
                        rapor = nil
                        donduruyor = false
                    }
                } label: {
                    Text(verbatim: AppLocale.t("sk.ors.adalet.yenitohum", value: "New seed"))
                        .rdlYazi(.dugme).skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .rdlTusIcBoslugu(.dugme, 12)
                        .frame(minHeight: 44)
                        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .disabled(servis.durum != .hazir || donduruyor)
                .opacity(servis.durum == .hazir && !donduruyor ? 1 : 0.4)
            }
            Text(verbatim: sonucMetni)
                .rdlYazi(.satirMetni).skTekSatir()
                .foregroundStyle(sonucRengi)
        }
    }

    private var sonucMetni: String {
        if let d = servis.durum.metinAnahtari { return AppLocale.t(d) }
        guard let r = rapor else {
            return AppLocale.t("sk.ors.adalet.bekliyor", value: "Verify recomputes every revealed roll on this phone.")
        }
        if r.denetlenen == 0 {
            return AppLocale.t("sk.ors.adalet.hicyok", value: "No revealed rolls yet — the seed turns after its rolls.")
        }
        // Çoğul Server 166 `ors:adalet.*` (sayı = p2, denetlenen): sona eklenen Int seçer.
        if r.hepsiTutuyor { return AppLocale.plural("sk.ors.adalet.tutuyor", r.tutan, r.denetlenen, r.denetlenen) }
        return AppLocale.plural("sk.ors.adalet.tutmuyor", r.tutan, r.denetlenen, r.denetlenen)
    }

    private var sonucRengi: Color {
        guard let r = rapor, r.denetlenen > 0 else { return Color.rdlSoluk }
        return r.hepsiTutuyor ? Color.rdlVeri : Color.rdlZarar
    }

    private func satir(_ etiket: String, _ deger: String, veri: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
            Text(verbatim: etiket).rdlYazi(.etiket).skTekSatir().foregroundStyle(Color.rdlSoluk)
            Spacer(minLength: normalize(8))
            Text(verbatim: deger)
                .rdlYazi(.satirMetni).monospacedDigit()
                .lineLimit(2).truncationMode(.middle)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(veri ? Color.rdlVeri : Color.rdlMetin)
        }
    }
}
