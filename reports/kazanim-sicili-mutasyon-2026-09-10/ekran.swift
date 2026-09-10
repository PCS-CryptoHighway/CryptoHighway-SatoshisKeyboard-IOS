//
//  KazanimSiciliView.swift
//  CryptoHighway
//
//  🥇 PROOF SHELF — KAZANIM SİCİLİ (2026-09-10)
//
//  ═══ NE ═════════════════════════════════════════════════════════════════
//  Tek bir raf. Üstünde ÜÇ kaide, her kaide bir KAZANIM KANALI. Rafa düşen
//  her satır, oyuncunun bir anını mülke çeviren yazıdır: neyi, hangi
//  kanaldan, ne zaman kazandığı.
//
//  ═══ RAF ÜCRETSİZDİR, ÜSTÜNDEKİ SATIR DEĞİL ═════════════════════════════
//  Bu ekran hiçbir kapının arkasında değildir ve olamaz: boş rafı paywall'ın
//  arkasına koymak, hedefi GİZLEMEKTİR — "zorluk gizlenemez"in doğrudan
//  ihlali. Raf bedava; üstüne satır düşürmek zor.
//
//  ═══ SATILMAZ — VE BU BİR TERCİH DEĞİL, KODUN KAPATTIĞI KAPI ════════════
//  Sunucu `kazanim.ts:kazanilmisMi` yalnız `EARNED_*` için true döner.
//  `PURCHASED_CASH` · `PURCHASED_GOLD` · `GRANT_SUB` rozet BASMAZ, dolayısıyla
//  bu rafa DÜŞMEZ. Bir sicil satırı ne Gold'la, ne nakitle, ne abonelikle
//  yazdırılabilir: para envanterdeki ADEDİ artırır, KANITI değil.
//  (`tests/user/regalia-provenance.test.ts` — "SATIN ALMA KAZANIMI SİLMEZ".)
//
//  ═══ KAZANIM EĞRİSİ — ÖLÇÜLDÜ, UYDURULMADI ══════════════════════════════
//  · GÜN 0 : kayıt anında 3 satır (`early-user-reward.service.ts` →
//            FIRE_MASTER · KEYBOARD · REFINE_MASTER, 10.000 koltuk dolana
//            kadar). Slot dolduktan sonra raf BOŞ doğar — boş kaide grameri
//            o gün gerçekten gerekir, süs değil.
//  · İLK DÜŞÜŞ : combo mertebesine göre 8-90 Omegatsu arası
//            (`lfa.waterfall.ts:calculateDrop`).
//  · İLK YALDIZ : 25. zincir, kimlik parçası TAKILIYKEN
//            (`identity-mastery.service.ts`, GILD_THRESHOLD = 25).
//  · İLK RÜTBE SATIRI : en erken GÜN 2, 00:00 UTC (cron '0 0 * * *' dünü
//            ödüllendirir).
//
//  ═══ HAREKET BÜTÇESİ ════════════════════════════════════════════════════
//  Ekranın TAMAMINDA tek bir hareket sınıfı var: kaide satırlarının tek
//  atışlık varışı (`RDLMotion.reveal` + `staggerDelay`, tavan 6 → 210 ms).
//  `repeatForever` YOK · `TimelineView` YOK · `Canvas` YOK · gölge yığını YOK.
//  Nefes alan kaide ve yaldız parıltısı DÜŞÜNÜLDÜ ve EKLENMEDİ: ikisi de
//  kare-başına-iş sınıfıdır ve bu depoda taban ölçümleri yok
//  (ölçülmemiş maliyet eklenmez).
//
import SwiftUI

struct KazanimSiciliView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel

    @State private var acikSatir: SicilSatiri? = nil

    /// Raf her `userItems` değişiminde BİR KEZ kurulur; kaideler hazır
    /// diziler alır. Görünüm gövdesinde filtre/tarih işi YOK.
    private var raf: [SicilHatti: [SicilSatiri]] {
        KazanimSicili.raf(userVM.userItems)
    }

    /// Sahip olunan ama KAZANILMAMIŞ satır sayısı (nötr dilin konusu).
    private var notrAdet: Int {
        userVM.userItems.filter { !KazanimIzi.coz($0.acquisition).rozetBasar }.count
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                baslikBlogu

                ForEach(SicilHatti.allCases) { hat in
                    SicilKaidesi(
                        hat: hat,
                        satirlar: raf[hat] ?? [],
                        kapiyaGit: { kapiyiAc(hat) },
                        satiraDokun: { acikSatir = $0 }
                    )
                }

                if notrAdet > 0 {
                    SicilNotrOzet(adet: notrAdet)
                }

                Text(SicilMetin.t("sicil.mantra"))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .tracking(1.4)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(4))

                Spacer().frame(height: normalizeHeight(32))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
        }
        .sheet(item: $acikSatir) { satir in
            SicilDetaySheet(satir: satir) { acikSatir = nil }
                .presentationDetents([.medium])
        }
    }

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(SicilMetin.t("sicil.title"))
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(SicilMetin.t("sicil.subtitle"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Boş kaidenin kapısı. `.esik` tahtaya, kalan ikisi açık olan hatta.
    private func kapiyiAc(_ hat: SicilHatti) {
        switch hat {
        case .esik:
            router.pushLeaderBoard(context: .lfa)
        case .zincir, .acilis:
            router.pushLFAPlay()
        }
    }
}
