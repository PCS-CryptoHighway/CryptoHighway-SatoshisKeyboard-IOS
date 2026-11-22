//
//  SKDersListesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · LESSONS listesi (TI-2)
//
//  Train › Lessons rayının LESSONS çipi (`.yol(.trainDersler)`) DÜNYA İÇİNDE
//  açılır (`SKRayKoku`); çekmeceden itilince (`Screen.skDersListesi`) kendi
//  başlığını yazar. M0 `train-lessons` sırası: başlık kartı + yol süzgeci →
//  ders kartları (`SKDersKarti`). Kartın START'ı oynatıcıyı iter.
//
//  ═══ VERİ (istemci hesap yapmaz) ══════════════════════════════════════════
//  `GET /dersler?yol=` — yalnız yayındaki ve oynanabilir dersler; süzgeç
//  sunucuda (`?yol=`), istemci listeyi kendi süzmez. Süzgeç çiplerinin adı
//  `GET /yollar`dan (`YolDto.ad`, sunucu dili); yollar okunamazsa yalnız
//  HEPSİ kalır (liste yine çalışır). Yayında ders 0 → dürüst BOŞ satırı.
//
//  ═══ M0'DAN GEÇMEYEN ══════════════════════════════════════════════════════
//  "LESSONS · 93" · "4 DONE · 1 NEXT" (örnek sayılar) · sabit süzgeç adları
//  (FOUNDATIONS … PSYCHOLOGY): süzgeçler bugünkü gerçek yollardır.
//

import SwiftUI

struct SKDersListesi: View {
    static let dilAnahtari = "sk.cip.lessons"
    /// Başlığın EN varsayılanı — metin anahtardan (`sk.cip.lessons`, iki dilde).
    static let baslik = "LESSONS"

    @EnvironmentObject private var router: MainFlowRouter
    @Environment(\.skKabukIcinde) private var kabukIcinde

    @State private var durum: SKM3KokDurumu = .soruluyor
    @State private var dersler: [SKTrainDersKartiDTO] = []
    @State private var yollar: [SKTrainYolDTO] = []
    /// Seçili yol (`nil` = HEPSİ).
    @State private var yol: String?
    /// HEPSİ çipinin sayısı — süzgeçsiz son cevabın uzunluğu (sayım, hesap değil).
    @State private var tumSayisi: Int?
    /// X296: «DEVAM»dan gelinen dersin kartı — liste ilk cevapta ona kayar (tek atış).
    @State private var kaydirHedefi: String?

    /// X296 (TF 2017 öncesi): Train kökündeki BUGÜNÜN DERSİ kartının «DEVAM»ı LESSONS çipini açar; o ders listede
    /// 4. sırada ekran dışında kalabiliyordu (`X280-kare/once/tr-x283-once-liste-TF2017-04`). Kök tuşa basınca dersin
    /// kimliğini buraya yazar; liste ilk HEPSİ cevabında okur, siler ve ders listedeyse o karta kayar. Yeni söz, yeni
    /// kart yok; sıra sunucunun (istemci listeyi yeniden dizmez); `SKDersKarti` içeriğine dokunulmaz.
    @MainActor static var devamDersi: String?

    var body: some View {
        if kabukIcinde {
            kaydirma
        } else {
            kaydirma.pageTitle(AppLocale.t(Self.dilAnahtari, value: Self.baslik))
        }
    }

    private var kaydirma: some View {
        ScrollViewReader { kaydirici in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    baslikKarti
                    if durum == .acik {
                        ForEach(dersler) { kart in
                            SKDersKarti(kart: kart) { router.pushSkTrainDers(id: kart.id) }
                                .id(kart.id)
                        }
                    }
                    // Tek satır durum rolü — kökle (`SKTrainKoku`) aynı rol, aynı görünüm (TI-K rol süpürmesi).
                    SKYuzeyDurumu(metin: "Education · VIRTUAL $ · not investment advice", dilAnahtari: "sk.train.kok.apple")
                }
                .padding(normalize(12))
                .padding(.bottom, AltSeritAcikligi.pay)
            }
            // X296: «DEVAM»dan gelinen ders görünür olur (`SKYollar` ustalık çıpası emsali).
            .onChange(of: kaydirHedefi) { _, hedef in
                guard let hedef else { return }
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { kaydirici.scrollTo(hedef, anchor: .top) }
            }
        }
        .skM3KokZemini()
        .task(id: yol) { await yukle() }
    }

    // ── Başlık + süzgeç ──────────────────────────────────────────────────

    private var baslikKarti: some View {
        SKYuzeyKarti(baslik: "LESSONS", dilAnahtari: Self.dilAnahtari, bilgi: "train.lessons",
                     rozet: SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                if !yayindakiYollar.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: normalizeWidth(6)) {
                            suzgecCipi(nil, String(format: AppLocale.t("sk.arcade.filtre.hepsi", value: "ALL %@"), tumSayisi.map { "\($0)" } ?? ""))
                            ForEach(yayindakiYollar) { y in
                                suzgecCipi(y.id, y.ad)
                            }
                        }
                    }
                }
                if durum != .acik || dersler.isEmpty {
                    SKYuzeyDurumu(metin: durum == .bos
                                  ? AppLocale.t("sk.train.kok.kapali", value: "No lesson is open to play.")
                                  : durum.metin)
                }
            }
        }
    }

    /// Süzgeçte yalnız içinde yayında ders olan yollar (boş çip yok).
    private var yayindakiYollar: [SKTrainYolDTO] {
        yollar.filter { $0.yayindaki > 0 }.sorted { $0.sira < $1.sira }
    }

    private func suzgecCipi(_ id: String?, _ metin: String) -> some View {
        let secili = yol == id
        return Button {
            SFXManager.shared.haptic(.light)
            yol = id
        } label: {
            Text(verbatim: metin)
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
                .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlSoluk)
                .rdlTusIcBoslugu(.rozet, 8)
                .frame(minHeight: RDLOlcu.rozetYuksekligi + normalize(6))
                .background(secili ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                            in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
                .overlay(RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                    .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }

    // ── Veri ─────────────────────────────────────────────────────────────

    private func yukle() async {
        guard SKTrainServisi.istenebilir else { durum = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        let secili = yol
        // Y5: ilk cevap bağlanma sınırında gelmezse OFFLINE (`SKTrainBaglanmaSiniri`) — liste BAĞLANIYOR'da asılı kalmaz.
        let sinir = SKTrainBaglanmaSiniri.kur({ durum == .soruluyor }, { durum = .offline })
        defer { if durum != .soruluyor { sinir.cancel() } }
        async let liste = SKTrainServisi.ortak.dersler(yol: secili)
        async let yolCevabi = try? SKTrainServisi.ortak.yollar()
        do {
            let d = try await liste
            if Task.isCancelled { return }
            dersler = d
            if secili == nil { tumSayisi = d.count }
            durum = d.isEmpty ? .bos : .acik
            // X296: «DEVAM»ın dersi — yalnız HEPSİ listesinde, bir kez; ders listede yoksa kayma yok.
            if secili == nil, let hedef = Self.devamDersi {
                Self.devamDersi = nil
                if d.contains(where: { $0.id == hedef }) { kaydirHedefi = hedef }
            }
            #if DEBUG
            // X283 + Onay 285 (b): `-sk_ders_olcum` sığma ölçümü (gerçek kartlar, yalnız HEPSİ listesinde, bir kez).
            if secili == nil { SKDersKartiOlcumu.olcBirKez(d) }
            #endif
        } catch {
            if Task.isCancelled { return }
            dersler = []
            durum = .init(trainHatasi: error)
        }
        if let y = await yolCevabi { yollar = y.yollar }
    }
}
