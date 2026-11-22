//
//  SKEventsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · EVENTS kökü (I4-K iskelet → I4-A ekran)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Fun rayının EVENTS çipi — DÜNYA İÇİNDE açılır (`SKRayKoku`). Sıra (M0
//  `events` karesi, telefona dizilmiş): başlık kartı (ⓘ events.page ·
//  ● LIVE / OFFLINE · VIRTUAL $) → açık piyasalar (`SKEventKarti`) → kendi
//  pozisyonların → çözülenler. Prototip `Events.tsx`; ölçü kaynağı.
//
//  ═══ HER ŞEY GERÇEK (§9 D3) ═══════════════════════════════════════════════
//  Yalnız `crypto-line` (canlı Binance sembolü); spor/ekonomi "practice"
//  olayları LİSTELENMEZ (çözüm kaynağı yok) — ⓘ `events.contract` tasarım
//  işaretli kalır. Piyasa kurulmadıysa (tik yok, pencere kapalı) dürüst
//  boş hâl: "EMPTY · NO MARKETS TODAY". Fiyat değil ORAN.
//

import SwiftUI

struct SKEventsKoku: View {
    @State private var servis = SKEventServisi.ortak
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslikKarti
                if servis.baglanti == .hazir {
                    // X347: kökte takvim yok — her kartın geri sayımı kendi yaprağında (`SKEventKarti`); sayfa saniyede
                    // bir yeniden kurulmaz, piyasa yokken hiç uyanmaz.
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

    private var baslikKarti: some View {
        SKYuzeyKarti(baslik: "EVENTS", dilAnahtari: "sk.cip.events", bilgi: "events.page", rozet: rozet) {
            switch servis.baglanti {
            case .hazir:
                HStack(spacing: normalizeWidth(6)) {
                    // Server `events:acikSayisi_one/_other` (Onay 200, ayna stringsdict): «1 OPEN MARKET» · TR tek biçim.
                    SKYuzeyDurumu(metin: AppLocale.plural("sk.events.acikSayisi", "\(servis.acikPiyasalar.count)", servis.acikPiyasalar.count))
                    Spacer(minLength: 0)
                    SKRozet(metin: AppLocale.t("sk.rozet.sanal", value: "VIRTUAL $"), renk: .rdlSoluk, bicim: .ciplak)
                }
            case .offline, .bilinmiyor:
                SKYuzeyDurumu(metin: servis.hesap ? SKM3KokDurumu.hesap.metin : (servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                if !(servis.hesap) && servis.kapali { SKKapaliYonDugmesi(kendi: .events) }   // KARAR 167 (2) · #231
            }
        }
    }

    private var rozet: SKRozet? {
        guard servis.baglanti == .hazir else { return nil }
        return servis.acikPiyasalar.contains(where: \.live)
            ? SKRozet(metin: AppLocale.t("sk.rozet.canli", value: "LIVE"), renk: .rdlVeri, bicim: .cerceve, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlSoluk, bicim: .ciplak)
    }

    @ViewBuilder
    private var icerik: some View {
        let acik = servis.acikPiyasalar
        if acik.isEmpty {
            SKYuzeyKarti { SKYuzeyDurumu(metin: "EMPTY · NO MARKETS TODAY", dilAnahtari: "sk.events.piyasa.bos") }
        } else {
            ForEach(acik) { p in
                SKEventKarti(piyasa: p, servis: servis)
            }
        }
        SKEventPozisyonlari(pozisyonlar: servis.pozisyonlar)
        SKEventCozulenler(sonuclar: servis.sonuclar)
    }
}
