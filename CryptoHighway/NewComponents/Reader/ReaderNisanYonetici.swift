//
//  ReaderNisanYonetici.swift
//  CryptoHighway
//
//  K47 — ISLAND NİŞANI sürücüsü: ustanın gözünü Dynamic Island'a
//  yerleştirir ve HÂLİNİ günceller. Canlı takip DEĞİL (K40: ada sensör
//  dinleyemez) — durum-değiştiren nişan: AÇIK / YARI / SOĞUK.
//  Uygulama kapansa da nişan adada saatlerce durur (sistem sınırı ~8s).
//
//  Veri kaynağı: TrueMindViewModel (K36 gateChanged köprüsü + streak).
//  MainTabView'a dokunulmaz (build-214 mührü) — yönetici kendi
//  NotificationCenter aboneliğiyle yaşar.
//

import ActivityKit
import Combine
import Foundation

@MainActor
final class ReaderNisanYonetici {
    static let shared = ReaderNisanYonetici()
    private var abonelik: AnyCancellable?
    private var aktivite: Activity<ReaderNisanAttributes>?

    private init() {}

    /// Açılışta bir kez çağrılır: nişanı diker (izin kapalıysa sessiz
    /// vazgeçer) ve kapı değişimlerine abone olur.
    func basla() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        abonelik = NotificationCenter.default
            .publisher(for: .gateChanged)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.tazele() }
        tazele()
    }

    private func guncelHal() -> ReaderNisanAttributes.ContentState {
        let tm = TrueMindViewModel.shared
        let streak = tm.home?.state.streakDays ?? 0
        let mod: Int
        if tm.available && streak == 0 {
            mod = 2 // zincir kırık — soğuk (K33 soğuma yasasıyla aynı eşik)
        } else if tm.available && !(tm.home?.today.planMet ?? false) {
            mod = 1 // günün eğitimi bekliyor — göz kısık
        } else {
            mod = 0 // kapı açık — göz tam
        }
        return .init(mod: mod, streak: streak)
    }

    private func tazele() {
        let icerik = ActivityContent(
            state: guncelHal(), staleDate: nil)
        // Önceki oturumdan kalan nişan varsa yenisini dikme — onu güncelle.
        if let a = aktivite ?? Activity<ReaderNisanAttributes>.activities.first {
            aktivite = a
            Task { await a.update(icerik) }
        } else {
            aktivite = try? Activity.request(
                attributes: ReaderNisanAttributes(), content: icerik)
        }
    }
}
