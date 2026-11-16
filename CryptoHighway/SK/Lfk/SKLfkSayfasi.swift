//
//  SKLfkSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK sayfası + ortak kartlar (I5-a)
//
//  ═══ NE (prototip `screens/Lfa.tsx` · M0 `lfk` ve `laser` kareleri) ══════
//  LFK sayfası (çekmece › LFK) bütün olarak:
//    LFK ⓘ lfa.page · BUGÜNÜN LFK KURULU ⓘ lfa.board · REFLEX | FOCUS SESSION
//    · oyun (LASER ya da LSA'nın ekranı, `SKLsaEkrani` OKUNUR) · LOADOUT ⓘ
//    lfa.items · YOUR LFK ITEMS ⓘ lfa.drops (dokun → eşya sheet'i) · YOUR
//    RUNS ⓘ lfa.grade.
//  LASER çipi (Keyboard › Workshop) aynı kartları sekmesiz dizer (M0 `laser`).
//
//  ═══ GERÇEK (KARAR "kurgusal oyuncu yok" · §9 D10) ════════════════════════
//  Kurul, eşyalar ve koşular `GET /sk/lfk/me`nin GERÇEK satırlarıdır; kimse
//  oynamadıysa "0" ve "—" yazar, sahte lider yok. Eşyanın sezon/seri numarası
//  ve Core NFT'ye çevirme sunucuda yok → yazılmaz (DURUM).
//

import SwiftUI

struct SKLfkSayfasi: View {
    var vm = SKLfkViewModel.ortak
    @State private var sekme: Sekme = .reflex
    @State private var secili: SKLfkEsyaDTO?

    enum Sekme { case reflex, odak }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            SKYuzeyKarti(baslik: "LFK", dilAnahtari: "sk.cekmece.lfk", bilgi: "lfa.page") {
                sekmeler
            }
            switch sekme {
            case .reflex:
                if vm.baglanti == .hazir, let k = vm.kurul { SKLfkKurulKarti(kurul: k) }
                SKLaserEkrani(vm: vm, odagaGec: { sekme = .odak })
            case .odak:
                SKLsaEkrani()
            }
            if vm.baglanti == .hazir {
                SKLfkEsyaKartlari(vm: vm, secili: $secili)
                SKLfkKosularKarti(kosular: vm.kosular)
            }
        }
        .onAppear { vm.ac() }
        .sheet(item: $secili) { e in SKLfkEsyaSheet(vm: vm, esyaId: e.id) }
        .onChange(of: vm.baglanti) { _, _ in
            #if DEBUG
            if let s = SKLaserProbu.esyaSecimi, secili == nil {
                secili = s == "takili" ? vm.esyalar.first(where: vm.takili)
                    : Int(s).flatMap { $0 < vm.esyalar.count ? vm.esyalar[$0] : nil }
            }
            #endif
        }
    }

    private var sekmeler: some View {
        HStack(spacing: normalizeWidth(6)) {
            sekmeTusu(SKLfkMetin.t("lfk.tab.reflex"), .reflex)
            sekmeTusu(SKLfkMetin.t("lfk.tab.focus"), .odak)
        }
    }

    private func sekmeTusu(_ metin: String, _ s: Sekme) -> some View {
        let secili = sekme == s
        return Button {
            hapticFeedback(style: .light)
            sekme = s
        } label: {
            Text(verbatim: metin)
                .rdlYazi(.dugme)
                .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlSoluk)
                .skTekSatir()
                .rdlTusIcBoslugu(.dugme, 10)
                .padding(.vertical, normalizeHeight(6))
                .background(secili ? Color.rdlVurgu.opacity(0.1) : Color.clear,
                            in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                    .stroke(secili ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
    }
}

/// LASER çipi (M0 `laser`): kurul · oyun · donanım · eşyalar · koşular, sekmesiz.
struct SKLaserSayfasi: View {
    var vm = SKLfkViewModel.ortak
    let odagaGec: () -> Void
    @State private var secili: SKLfkEsyaDTO?

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if vm.baglanti == .hazir, let k = vm.kurul { SKLfkKurulKarti(kurul: k) }
            SKLaserEkrani(vm: vm, odagaGec: odagaGec)
            if vm.baglanti == .hazir {
                SKLfkEsyaKartlari(vm: vm, secili: $secili)
                SKLfkKosularKarti(kosular: vm.kosular)
            }
        }
        .sheet(item: $secili) { e in SKLfkEsyaSheet(vm: vm, esyaId: e.id) }
    }
}

// MARK: - BUGÜNÜN KURULU (gerçek satırlar; prototip `BoardCard`)

struct SKLfkKurulKarti: View {
    let kurul: SKLfkKurulDTO

    var body: some View {
        SKYuzeyKarti(baslik: SKLfkMetin.t("lsa.board.title"), bilgi: "lfa.board") {
            let enIyi = SKLfkBicim.tam(kurul.you?.score ?? 0, dil: AppLocale.paraDili)
            let toplam = SKLfkBicim.tam(kurul.total, dil: AppLocale.paraDili)
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(kurul.you.map { SKLfkBicim.f("lsa.board.rank", SKLfkBicim.tam($0.rank, dil: AppLocale.paraDili), toplam, enIyi) }
                     ?? SKLfkBicim.f("lsa.board.unranked", toplam, enIyi))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                let kesim = SKM3Istemci.an(kurul.windowStart).map {
                    Date(timeIntervalSince1970: Double(SKKesimTakvimi.sonrakiKesim(
                        pencereBasi: Int($0.timeIntervalSince1970 * 1000))) / 1000)
                }
                SKSayacTakvimi(.countdown(deadline: kesim)) { b in
                    Text(SKLfkBicim.f("lsa.board.leader", kurul.rows.first.map { SKLfkBicim.tam($0.score, dil: AppLocale.paraDili) } ?? "—",
                                      SKM3Bicim.kalan(kesim, simdi: b.date)))
                        .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                        .accessibilityLabel(String(format: SKLfkMetin.t("lsa.board.leader"), kurul.rows.first.map { SKLfkBicim.tam($0.score, dil: AppLocale.paraDili) } ?? "—", SKM3Bicim.kalanSesli(kesim, simdi: b.date)))   // X347: VoiceOver kısaltmasız süre
                }
            }
        }
    }
}

// MARK: - LOADOUT + YOUR LFK ITEMS (prototip `LfaItems`)

struct SKLfkEsyaKartlari: View {
    let vm: SKLfkViewModel
    @Binding var secili: SKLfkEsyaDTO?

    var body: some View {
        SKYuzeyKarti(baslik: SKLfkMetin.t("lfk.loadout"), bilgi: "lfa.items") {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                ForEach(0..<vm.yuvaSayisi, id: \.self) { yuva in
                    yuvaSatiri(yuva, esya: yuva < vm.donanim.count ? vm.donanim[yuva] : nil)
                }
                if let u = vm.esyaUyari {
                    SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                } else if vm.canli {
                    Text(SKLfkMetin.t("lfk.unequip.hint"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
            }
        }
        SKYuzeyKarti(baslik: SKLfkBicim.f("lfk.items", vm.esyalar.count), bilgi: "lfa.drops") {
            if vm.esyalar.isEmpty {
                emptyState
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(vm.esyalar) { e in esyaSatiri(e) }
                }
            }
        }
    }

    /// Eşya yokken (altın standart): glif · olgu · SEBEP (nasıl düşer,
    /// prototip metni) · kapı (koşuyu başlat — eşyalar kombodan düşer).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "scope")
                    .font(.body)
                    .foregroundStyle(Color.rdlSoluk)
                    .accessibilityHidden(true)
                Text(SKLfkMetin.t("lfk.items.empty.title"))
                    .rdlYazi(.satirMetni).bold().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            Text(SKLfkMetin.t("lfk.items.empty"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                hapticFeedback(style: .light)
                vm.baslat()
            } label: {
                Text(SKLfkMetin.t("laser.start"))
                    .rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu).skTekSatir()
                    .rdlTusIcBoslugu(.dugme, 8)
                    .padding(.vertical, normalizeHeight(6))
                    .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlVurgu, lineWidth: 1))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func yuvaSatiri(_ yuva: Int, esya: SKLfkEsyaDTO?) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: "\(yuva + 1)")
                .rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                .rdlTusIcBoslugu(.dugme, 6)
                .padding(.vertical, normalizeHeight(4))
                .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
            if let e = esya {
                SKLfkGlyph(baseId: e.baseId, rarity: e.rarity, boy: normalize(28))
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(verbatim: SKLfkBicim.esyaAdi(e)).rdlYazi(.satirMetni).bold().foregroundStyle(Color.rdlVurgu).skTekSatir()
                    Text(verbatim: SKLfkBicim.gucAdi(e) + " · " + SKLfkBicim.pasif(e, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                Spacer(minLength: 0)
                Button {
                    hapticFeedback(style: .light)
                    vm.tak(e, false)
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(vm.esyaIsleniyor || vm.canli)
                .accessibilityHint(Text(SKLfkMetin.t("lfk.unequip.hint")))
                .accessibilityLabel(Text(SKLfkMetin.t("lfk.unequip")))
            } else {
                Text(SKLfkMetin.t("laser.power.empty")).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSolukIkincil).skTekSatir()
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(6))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    private func esyaSatiri(_ e: SKLfkEsyaDTO) -> some View {
        Button {
            hapticFeedback(style: .light)
            secili = e
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                SKLfkGlyph(baseId: e.baseId, rarity: e.rarity, boy: normalize(26))
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(verbatim: SKLfkBicim.esyaAdi(e)).rdlYazi(.satirMetni).foregroundStyle(Color.rdlVurgu).skTekSatir()
                    Text(verbatim: SKLfkBicim.nadirlikAdi(e.rarity))
                        .rdlYazi(.satirMetni).foregroundStyle(SKLfkBicim.nadirlikRengi(e.rarity)).skTekSatir()
                }
                Spacer(minLength: 0)
                if vm.takili(e) {
                    SKRozet(metin: SKLfkMetin.t("lfk.equipped"), renk: .rdlVeri)
                }
            }
            .padding(.vertical, normalizeHeight(4))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - YOUR RUNS (prototip `RecentRuns`; sunucunun son koşuları)

struct SKLfkKosularKarti: View {
    let kosular: [SKLfkKosuOzetiDTO]

    var body: some View {
        SKYuzeyKarti(baslik: SKLfkMetin.t("lfk.runs"), bilgi: "lfa.grade") {
            if kosular.isEmpty {
                SKYuzeyDurumu(metin: SKLfkMetin.t("lfk.runs.empty"))
            } else {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(kosular.prefix(6)) { k in satir(k) }
                }
            }
        }
    }

    private func satir(_ k: SKLfkKosuOzetiDTO) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(verbatim: k.sayildi ? (k.grade ?? "—") : "—")
                .rdlYazi(.buyukDeger).foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                .frame(width: normalizeWidth(20), alignment: .leading)
            Text(verbatim: aciklama(k))
                .rdlYazi(.satirMetni).foregroundStyle(k.sayildi ? Color.rdlSoluk : Color.rdlAmber).skTekSatir()
            Spacer(minLength: 0)
            if k.sayildi {
                Text(verbatim: SKLfkBicim.tam(k.points ?? 0, dil: AppLocale.paraDili))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                Text(verbatim: "+" + SKLfkBicim.gold(k.gold ?? 0, dil: AppLocale.paraDili) + "g" + ((k.drops ?? 0) > 0 ? " · \(k.drops!)" : ""))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Text(verbatim: SKZamanYazisi.once(k.at))
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSolukIkincil).skTekSatir()
        }
    }

    private func aciklama(_ k: SKLfkKosuOzetiDTO) -> String {
        guard k.sayildi else { return SKLfkMetin.t("lfk.run.void") }
        if k.kind == "laser" { return SKLfkBicim.f("lfk.run.laser", k.maxCombo ?? 0) }
        let pnl = k.pnlPct.map { SKSanalDolar.yuzde($0, dil: AppLocale.paraDili) } ?? "—"
        return SKLfkBicim.f("lfk.run.focus", k.market ?? "—", pnl)
    }
}
