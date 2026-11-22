//
//  SKArcadeKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · ARCADE kökü (I4-K iskelet → I4-A ekran)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Fun rayının ARCADE çipi — DÜNYA İÇİNDE açılır (`SKRayKoku`; üst çubuk +
//  pil + ray yerinde). Sıra (M0 `arcade` karesi, telefona dizilmiş):
//  başlık kartı (ⓘ arcade.page · ● LIVE / OFFLINE · süre filtresi) → tur
//  masası (`SKTurMasasi`) → havuz kartları (`SKHavuzKarti`, iki sütun) →
//  kendi turların → günün board'u. Prototip `Arcade.tsx`; ölçü kaynağı.
//
//  ═══ ÜÇ HÂL ═══════════════════════════════════════════════════════════════
//  OFFLINE (adres/oturum/bayrak/ağ yok) → yalnız başlık kartı + tek satır
//  durum (I4-K iskeletinin hâli, aynı dize). HAZIR → ekran. Boş hâller
//  kartların kendi içinde ("EMPTY · …"). Sahte tur, sahte kalabalık YOK.
//
//  ═══ SAAT YAPRAKTA (X347) ═════════════════════════════════════════════════
//  Ekranın KÖKÜNDE takvim yok: her geri sayım kendi yaprağında
//  (`SKSayacTakvimi(.countdown(deadline:))` yalnız sayaç `Text`ini sarar; havuz
//  kartı, tur masası). Eskiden bütün içerik tek takvimin kapanışındaydı: bir
//  sayaç son 5 dakikasındayken (1 dk'lık havuzla hep) tur masası + 16 kart +
//  listeler saniyede bir yeniden kuruluyordu. Şimdi saniyede yalnız sayaç
//  metni boyanır; sayfa veri değişince kurulur. Yenileme WS `sk:arcade`
//  karesiyle (REST'ten yeniden okuma), yoklama YOK.
//

import SwiftUI

struct SKArcadeKoku: View {
    @State private var servis = SKArcadeSalonServisi.ortak
    /// Süre filtresi: nil = hepsi; 60 000 · 300 000 · 900 000.
    @State private var filtre: Int?
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslikKarti
                if servis.baglanti == .hazir {
                    icerik
                }
            }
            .padding(normalize(12))
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .skM3KokZemini()
        .onAppear { servis.ac() }
        .onDisappear { servis.kapat() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { Task { await servis.yenile() } }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { Task { await servis.yenile() } }
        }
    }

    // ── Başlık kartı ─────────────────────────────────────────────────────

    private var baslikKarti: some View {
        SKYuzeyKarti(baslik: "ARCADE", dilAnahtari: "sk.cip.arcade", bilgi: "arcade.page", rozet: rozet) {
            switch servis.baglanti {
            case .hazir:
                HStack(spacing: normalizeWidth(6)) {
                    filtreCipi(nil, String(format: AppLocale.t("sk.arcade.filtre.hepsi", value: "ALL %@"), "\(servis.havuzlar.count)"))
                    ForEach([60_000, 300_000, 900_000], id: \.self) { ms in
                        filtreCipi(ms, String(format: AppLocale.t("sk.arcade.filtre.dk", value: "%@ MIN"), SKM3Bicim.dakika(ms)))
                    }
                    Spacer(minLength: 0)
                    SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)
                }
            case .offline, .bilinmiyor:
                SKYuzeyDurumu(metin: servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                if !(servis.hesap) && servis.kapali { SKKapaliYonDugmesi(kendi: .arcade) }   // KARAR 167 (2) · #231
            }
        }
    }

    private var rozet: SKRozet? {
        guard servis.baglanti == .hazir else { return nil }
        return servis.havuzlar.contains(where: \.live)
            ? SKRozet(metin: AppLocale.t("sk.rozet.canli", value: "LIVE"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlSoluk, bicim: .ciplak)
    }

    private func filtreCipi(_ ms: Int?, _ metin: String) -> some View {
        let secili = filtre == ms
        return Button {
            hapticFeedback(style: .light)
            filtre = ms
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

    // ── İçerik ───────────────────────────────────────────────────────────

    @ViewBuilder
    private var icerik: some View {
        if let sonuc = servis.sonSonuc {
            SKArcadeSonucKarti(sonuc: sonuc,
                               havuzAdi: servis.havuzlar.first { $0.id == sonuc.poolId }?.name) {
                servis.sonucuKapat()
            }
        }

        SKTurMasasi(servis: servis)

        let gorunen = servis.havuzlar.filter { filtre == nil || $0.roundMs == filtre }
        if gorunen.isEmpty {
            SKYuzeyKarti { SKYuzeyDurumu(metin: SKM3KokDurumu.bos.metin) }
        } else {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: normalizeWidth(8)), GridItem(.flexible())],
                      spacing: normalizeHeight(8)) {
                ForEach(gorunen) { havuz in
                    SKHavuzKarti(havuz: havuz,
                                 fiyat: servis.fiyatlar[havuz.market],
                                 sonuclar: servis.sonuclar[havuz.id],
                                 secili: havuz.id == servis.seciliHavuz?.id) { servis.sec(havuz.id) }
                }
            }
        }

        SKArcadeTurlarim(servis: servis)
        SKArcadeTahtasi(tahta: servis.tahta)
    }
}
