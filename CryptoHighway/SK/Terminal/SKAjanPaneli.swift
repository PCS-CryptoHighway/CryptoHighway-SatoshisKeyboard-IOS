//
//  SKAjanPaneli.swift
//  CryptoHighway · Satoshi's Keyboard · SK·AI paneli (M1-D I-d)
//
//  ═══ NE (M0 `after-tall.png` SK·AI kesiti · mimari notu §2.10) ════════════
//  Başlık "SK·AI" + ⓘ agent.panel · kapsam satırı ("Paragon scope · watching
//  0/2 · conditions 0/1 · brief readings" + ⓘ agent.scope) · sohbet kutusu ·
//  çipler (Brief · My position · Gold · Quests · Watch · Help + ⓘ
//  agent.reading) · girdi + Send.
//
//  ═══ h.45 KARAR (plan §0.4, 2026-09-25) ═══════════════════════════════════
//  *"SK·AI son mesaj tam, kutu sabit 4 satır, eski mesaj tek satır, uzun
//   metin 'devamı ›'."* Kutu yüksekliği = dört satırlık `satirMetni`
//  (görünmez şablon ölçer; punto rol tablosundan gelir, burada sayı yok).
//  Son mesaj en çok 4 satır; sığmayan metin "devamı ›" ile sheet'te tam.
//  Eski mesajlar `.skTekSatir()`. Kutu kaydırılır, en alta çıpalı.
//
//  ═══ AJAN BASMAZ ══════════════════════════════════════════════════════════
//  Eylemler formu doldurur ya da CLOSE'u KURAR (`SKAjanDurumu`). Tuş
//  oyuncunun. Watch/condition çipleri görünür; dokununca tek satır "not yet".
//

import SwiftUI

struct SKAjanPaneli: View {
    let mod: SKMod
    /// Signal › SK·AI kökünde ve Ranked sheet'inde `true`: kapatma ✕'i yok.
    var tamEkran = false
    /// Fun terminalinde panel açık/kapalı (prototip: Fun açık, Ranked kapalı).
    @Binding var acik: Bool

    var ajan = SKAjanDurumu.ortak
    var durum = SKTerminalDurumu.ortak

    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject private var router: MainFlowRouter
    @FocusState private var yaziyor: Bool
    @State private var girdi = ""
    @State private var devami: SKAjanMesaj?
    /// Son mesaj 4 satıra sığmıyor (h.45 "devamı ›" kapısı).
    @State private var tasiyor = false

    /// Komut adları iki dilde İngilizcedir (KARAR 57 K4) ve BÜYÜK harfle
    /// saklanır: `.rozet` kasası uygulama yereliyle büyütür, TR'de "Brief" →
    /// "BRİEF" olurdu (sk-tr-terim-buyuk; `tr_buyuk_ad_guard` K5).
    private static let cipler: [(etiket: String, komut: (String) -> String)] = [
        ("BRIEF", { "brief \($0)" }),
        ("MY POSITION", { _ in "my position" }),
        ("GOLD", { _ in "gold" }),
        ("QUESTS", { _ in "quests" }),
        ("WATCH", { "watch \($0)" }),
        ("HELP", { _ in "help" }),
    ]

    private var kademe: SKKademe? { SKAjan.kademe(kaldirac: durum.kaldirac) }

    var body: some View {
        Group {
            if acik || tamEkran { panel } else { kapaliDugme }
        }
        .onAppear {
            ajan.selamla(kademe: kademe)
            komutProbu()
        }
        .sheet(item: $devami) { m in
            SKAjanDevamiSayfasi(mesaj: m)
                .presentationDragIndicator(.visible)
                .presentationDetents([.medium, .large])
        }
    }

    // ── Kapalı hâl: "SK·AI · OPEN" + okunmamış ─────────────────────────────

    private var kapaliDugme: some View {
        Button {
            hapticFeedback(style: .light)
            acik = true
        } label: {
            HStack(spacing: normalize(8)) {
                Text(AppLocale.t("sk.ajan.acDugmesi", value: "SK·AI · OPEN"))
                    .rdlYazi(.dugme)
                    .foregroundStyle(Color.rdlVeri)
                    .skTekSatir()
                Spacer(minLength: 0)
                if ajan.okunmamis > 0 {
                    Text(verbatim: String(ajan.okunmamis))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlVurguUstu)
                        .rdlTusIcBoslugu(.rozet, 6)
                        .frame(minHeight: RDLOlcu.rozetYuksekligi)
                        .background(Color.rdlVeri, in: Capsule())
                }
            }
            .padding(RDLOlcu.yogunKartIcBosluk)
            .frame(minHeight: 44)
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlVeri.opacity(0.5), lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        }
        .buttonStyle(.plain)
    }

    // ── Açık panel ────────────────────────────────────────────────────────

    private var panel: some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            baslik
            kapsamSatiri
            SKAjanKutusu(mesajlar: ajan.mesajlar, tasiyor: $tasiyor)
            if let son = ajan.mesajlar.last, tasiyor || son.oneri != nil {
                SKAjanDevamSatiri(mesaj: son, tasiyor: tasiyor, devami: { devami = $0 }, git: git)
            }
            cipler
            girdiSatiri
        }
        .padding(RDLOlcu.yogunKartIcBosluk)
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
            .stroke(mod == .ranked ? Color.rdlCizgi : Color.rdlVeri.opacity(0.5), lineWidth: 1))
        .onAppear { ajan.okundu() }
        .onChange(of: ajan.mesajlar.count) { _, _ in ajan.okundu() }
    }

    private var baslik: some View {
        HStack(spacing: normalize(6)) {
            SKYuzeyEtiketi(metin: "SK·AI", bilgi: "agent.panel")
            Spacer(minLength: 0)
            if !tamEkran {
                Button {
                    hapticFeedback(style: .light)
                    acik = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: 44, height: RDLOlcu.bilgiCapi)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(AppLocale.t("sk.ajan.kapat.a11y", value: "Close the AI panel")))
            }
        }
    }

    /// "Paragon scope · watching 0/2 · conditions 0/1 · brief readings" ⓘ
    private var kapsamSatiri: some View {
        let k = SKAjan.kapsam(kademe)
        let ad = SKKlavyeMerdiveni.kademeAdi(kademe ?? .standard)
        return HStack(spacing: normalize(6)) {
            Text(verbatim: AppLocale.t("sk.ajan.kapsam", ad, ajan.izlenen.count, k.izleme, ajan.kosulSayisi, k.kosul)
                 + " · " + AppLocale.t(k.derin ? "sk.ajan.derinOkuma" : "sk.ajan.kisaOkuma"))
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
            SKBilgiDugmesi(kimlik: "agent.scope")
            Spacer(minLength: 0)
        }
    }

    private var cipler: some View {
        SKAkisSatiri(bosluk: normalize(4)) {
            ForEach(Self.cipler, id: \.etiket) { cip in
                SKYuzdeCipi(etiket: cip.etiket, sikisik: true) {
                    gonder(cip.komut(durum.sembol.lowercased()))
                }
            }
            // X286 · B18: `SKAkisDuzeni` her öğeyi satırın tepesine koyar (paylaşılan düzen, Kaynak İzi ve Kulvar da
            // kullanır — dokunulmaz). M0 SK·AI kesiti `items-center`: ⓘ çiple AYNI boy çerçevede (`SKYuzdeCipi`
            // `minHeight: 44`), glif çerçevenin ortasında. HELP'in alt satıra sarması BİLEREK (M0 `flex-wrap`).
            SKBilgiDugmesi(kimlik: "agent.reading")
                .frame(minHeight: RDLOlcu.dokunmaTabani)
        }
    }

    private var girdiSatiri: some View {
        HStack(spacing: normalize(8)) {
            HStack(spacing: 0) {
                TextField(text: $girdi,
                          prompt: Text(verbatim: "long sol 250 · brief btc · help").foregroundStyle(Color.rdlSoluk)) {
                    Text(verbatim: "long sol 250 · brief btc · help")
                }
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.send)
                .focused($yaziyor)
                .onSubmit { gonder(girdi) }
                .accessibilityLabel(Text(AppLocale.t("sk.ajan.girdi.a11y", value: "Command for the keyboard's AI")))
            }
            .padding(.horizontal, normalize(8))
            .frame(minHeight: 44)
            .background(Color.rdlGirdi, in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
            SKAksiyonTusu(etiket: AppLocale.t("sk.ajan.gonder", value: "Send"), renk: .rdlVeri,
                          bicim: .birincil, boy: .esnek(asgariYukseklik: 44),
                          acik: !girdi.trimmingCharacters(in: .whitespaces).isEmpty) {
                gonder(girdi)
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    // ── Eylem ─────────────────────────────────────────────────────────────

    private func gonder(_ metin: String) {
        let temiz = metin.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !temiz.isEmpty else { return }
        girdi = ""
        SKSesCalar.ortak.cal(.click, kazanc: 0.3)
        // h.34: 100 P1X = 1 $. Gold = envanterdeki gold eşyası; H2O'nun kaynağı M2'de doğar (üst çubuk da "-" basar).
        let bakiye = userVM.wallet.map { w -> (usd: Double, gold: Double?, h2o: Double?) in
            ((Double(w.p1xBalance) ?? 0) / 100, userVM.goldBakiyesi.map { Double($0) }, nil)
        }
        if let yol = ajan.sor(temiz, mod: mod, bakiye: bakiye) { git(yol) }
    }

    private func git(_ yol: SKYol) {
        yaziyor = false
        yol.yurut(router)
    }

    /// 🔴 KARE ARGÜMANI — `-sk_ajan_komut "<metin>"`: açılışta bir komutu
    /// GERÇEK yoldan sorar (h.45 karesi: eski mesaj tek satır + son mesaj
    /// 4 satır + "devamı ›"). DEBUG-ONLY, süreç başına bir kez.
    private func komutProbu() {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_ajan_komut"), ix + 1 < a.count, !Self.komutProbuKostu else { return }
        Self.komutProbuKostu = true
        gonder(a[ix + 1])
        #endif
    }
    #if DEBUG
    private static var komutProbuKostu = false
    #endif
}

// MARK: - Sohbet kutusu (h.45)

/// Dört satırlık sabit kutu. Görünmez şablon yüksekliği verir; içerik kayar,
/// alta çıpalı. "devamı ›" ve öneri düğmesi kutunun DIŞINDA durur — kutu
/// yalnız metin taşır, yükseklik dört satırdan kıpırdamaz.
struct SKAjanKutusu: View {
    let mesajlar: [SKAjanMesaj]
    @Binding var tasiyor: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Şablon: rolün kendi puntosuyla tam dört satır (sayı yok).
            Text(verbatim: " ")
                .rdlYazi(.satirMetni)
                .lineLimit(4, reservesSpace: true)
                .hidden()
                .accessibilityHidden(true)
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: normalize(4)) {
                    ForEach(Array(mesajlar.enumerated()), id: \.element.id) { i, m in
                        SKAjanSatiri(mesaj: m, son: i == mesajlar.count - 1, tasiyor: $tasiyor)
                            .id(m.id)
                    }
                }
            }
            .defaultScrollAnchor(.bottom)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .clipped()
    }
}

/// Bir mesaj: eskiler tek satır; son mesaj ≤ 4 satır (sığmazsa `tasiyor` yükselir).
private struct SKAjanSatiri: View {
    let mesaj: SKAjanMesaj
    let son: Bool
    @Binding var tasiyor: Bool

    @State private var tamYukseklik: CGFloat = 0
    @State private var sinirliYukseklik: CGFloat = 0

    private var renk: Color {
        mesaj.kimden == .sen || mesaj.tur == .uyari ? .rdlVurgu : .rdlVeri
    }
    private var onek: String { mesaj.kimden == .sen ? "» " : mesaj.tur == .uyari ? "! " : "› " }

    var body: some View {
        Group {
            if son {
                Text(verbatim: onek + mesaj.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(renk)
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { sinirliYukseklik = $0; olc() }
                    .background {
                        // Ölçüm: aynı metin sınırsız; kutuya ÇİZİLMEZ.
                        Text(verbatim: onek + mesaj.metin)
                            .rdlYazi(.satirMetni)
                            .fixedSize(horizontal: false, vertical: true)
                            .hidden()
                            .accessibilityHidden(true)
                            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { tamYukseklik = $0; olc() }
                    }
                    .clipped()
            } else {
                Text(verbatim: onek + mesaj.metin.replacingOccurrences(of: "\n", with: " · "))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(renk.opacity(0.7))
                    .skTekSatir()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func olc() {
        let t = tamYukseklik > sinirliYukseklik + 1
        if t != tasiyor { tasiyor = t }
    }
}

/// Kutunun altındaki satır: "devamı ›" (taşan metin) · öneri ("Open quests →").
private struct SKAjanDevamSatiri: View {
    let mesaj: SKAjanMesaj
    let tasiyor: Bool
    let devami: (SKAjanMesaj) -> Void
    let git: (SKYol) -> Void

    var body: some View {
        HStack(spacing: normalize(8)) {
            if tasiyor {
                Button {
                    hapticFeedback(style: .light)
                    devami(mesaj)
                } label: {
                    Text(AppLocale.t("sk.ajan.devami", value: "more ›"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlVurgu)
                        .skTekSatir()
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            if let yol = mesaj.oneri {
                Button {
                    hapticFeedback(style: .light)
                    git(yol)
                } label: {
                    Text(AppLocale.t("sk.ajan.oneri." + yol.oneriAnahtari) + " →")
                        .rdlYazi(.rozet)
                        .skSatirSarar()
                        .foregroundStyle(Color.rdlSoluk)
                        .padding(.horizontal, normalize(6))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }
}

/// "devamı ›" sayfası: mesajın tamamı.
private struct SKAjanDevamiSayfasi: View {
    let mesaj: SKAjanMesaj

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalize(8)) {
                SKYuzeyEtiketi(metin: "SK·AI")
                Text(verbatim: mesaj.metin)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(16))
        }
        .background(Color.rdlZemin)
    }
}

extension SKYol {
    /// Öneri düğmesi metni anahtarı ("Open Daily Quests", "Open Daily Streak", "Open wallet").
    /// K2: düğme hedef ekranın kendi adını taşır (DAILY QUESTS · Daily Streak).
    var oneriAnahtari: String {
        switch self {
        case .streakHub: return "streak"
        case .dailyQuests: return "quests"
        case .wallet: return "wallet"
        default: return "open"
        }
    }
}

// MARK: - Yatay akan satır (çipler)

/// Çiplerin sığdığı kadar yan yana, sonra alt satır (taslak `flex-wrap`).
/// 2026-10-08: önceki hâl sığmayınca yatay kaydırmaya düşüyordu; 393 pt'de
/// HELP kenarda kesik duruyordu ve kaydırılabildiğini söyleyen bir şey yoktu.
/// Artık M0 gibi alt satıra iner, hiçbir çip kesilmez (`tr_gorulen_uc_guard` A1).
struct SKAkisSatiri<Icerik: View>: View {
    let bosluk: CGFloat
    @ViewBuilder let icerik: () -> Icerik

    var body: some View {
        SKAkisDuzeni(aralik: bosluk, satirAraligi: bosluk) { icerik() }
    }
}
