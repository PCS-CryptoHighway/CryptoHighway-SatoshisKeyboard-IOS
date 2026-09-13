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
//  · GÜN 0 : KALICI kayıt anında 3 satır (`early-user-reward.service.ts` →
//            FIRE_MASTER · KEYBOARD · REFINE_MASTER, 10.000 koltuk dolana
//            kadar; misafir hesap bağlanma anında alır — `handleGuestLinked`).
//            Slot dolduktan sonra raf BOŞ doğar — boş kaide grameri o gün
//            gerçekten gerekir, süs değil.
//  · İLK DÜŞÜŞ : combo mertebesine göre 8-90 Omegatsu arası
//            (`lfa.waterfall.ts:calculateDrop`).
//  · İLK YALDIZ : 25. zincir, kimlik parçası TAKILIYKEN
//            (`identity-mastery.service.ts`, GILD_THRESHOLD = 25).
//  · İLK RÜTBE SATIRI : en erken GÜN 2, 00:00 UTC (cron '0 0 * * *' dünü
//            ödüllendirir).
//
//  ═══ BİR KANALIN TEK ADI — SAHNE İLE RAF AYNI SÖZLÜĞÜ KONUŞUR ═══════════
//  Kaide başlıkları `KokenKanali.ad`ın aynasıdır (LFA DROP · LEADERBOARD ·
//  EVENT), kayıt perdesinin kapısı `KokenKanali.kapi` haritasından yürür.
//  Bu ekran rota BİLMEZ; kapıyı yürütür. Gerekçe `KazanimIzi.swift` künyesinde.
//
//  ═══ HAREKET BÜTÇESİ ════════════════════════════════════════════════════
//  Ekranın TAMAMINDA tek bir hareket sınıfı var: kaide satırlarının tek
//  atışlık varışı (`RDLMotion.reveal` + `staggerDelay`, tavan 6 → 210 ms).
//  `repeatForever` YOK · `TimelineView` YOK · `Canvas` YOK · gölge yığını YOK ·
//  `asyncAfter` YOK (perdeyi parmak açar, saat değil).
//  Nefes alan kaide ve yaldız parıltısı DÜŞÜNÜLDÜ ve EKLENMEDİ: ikisi de
//  kare-başına-iş sınıfıdır. Taban ölçümü ARTIK VAR ve KIRMIZI
//  (`karne/perf-taban-2026-08-22/OLCUM.md`, build 360: min 107 fps · hitch
//  14,5 ms/s; itilen ekranlar için örnek yok) — kırmızı tabana yeni maliyet
//  eklenmez; efektler "önce/sonra" HUD kanıtıyla iner.
//
import SwiftUI

struct KazanimSiciliView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel

    @State private var acikSatir: SicilSatiri? = nil
    /// Kayıt perdesi kapanırken yürütülecek kapı. Zamanlayıcı DEĞİL: sheet'in
    /// kendi `onDismiss`i tetikler — perde tamamen kapanmadan rota itilmez.
    @State private var bekleyenKapi: KokenKapisi? = nil

    /// Raf her `userItems` değişiminde BİR KEZ kurulur; kaideler hazır
    /// diziler alır. Görünüm gövdesinde filtre/tarih işi YOK.
    private var raf: [SicilHatti: [SicilSatiri]] {
        KazanimSicili.raf(userVM.userItems)
    }

    /// Boş kaide var mı — raf cümlesinin TEK koşulu.
    private var bosKaideVar: Bool {
        SicilHatti.allCases.contains { (raf[$0] ?? []).isEmpty }
    }

    /// Sahip olunan ama KAZANILMAMIŞ satır sayısı (nötr dilin konusu).
    private var notrAdet: Int {
        userVM.userItems.filter { !KazanimIzi.coz($0.acquisition).rozetBasar }.count
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslikBlogu

                ForEach(SicilHatti.allCases) { hat in
                    SicilKaidesi(
                        hat: hat,
                        satirlar: raf[hat] ?? [],
                        kapiyaGit: { kapiyiAc(hat) },
                        satiraDokun: { acikSatir = $0 }
                    )
                }

                // RAF CÜMLESİ — kapsamı RAFTIR, bir kez basılır ve yalnız
                // BOŞ bir kaide varken anlamlıdır. Üç kaidenin üçünde de
                // basıldığı hâli ölçüldü (karne/probe/sicil.png, 2026-09-12).
                if bosKaideVar {
                    Text(SicilMetin.t("sicil.empty.shelfFree"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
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
        .sheet(item: $acikSatir, onDismiss: kapiyiYurut) { satir in
            SicilDetaySheet(
                satir: satir,
                kapiyaGit: kayitKapisi(satir.hat),
                kapat: { acikSatir = nil }
            )
            .presentationDetents([.medium, .large])
        }
    }

    private var baslikBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(SicilMetin.t("sicil.title"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(SicilMetin.t("sicil.subtitle"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Boş kaidenin kapısı. `.rutbe` tahtaya, kalan ikisi açık olan hatta —
    /// boş kaide bir ÇIKIŞ ister ve tek dürüst çıkış oynamaktır.
    private func kapiyiAc(_ hat: SicilHatti) {
        switch hat {
        case .rutbe:
            router.pushLeaderBoard(context: .lfa)
        case .dusus, .olay:
            router.pushLFAPlay()
        }
    }

    /// KAYIT PERDESİNİN KAPISI — "oraya git". Harita tek yerde
    /// (`KokenKapisi`); kapalı kapı (`.yok`) için `nil` döner ve perde düğme
    /// ÇİZMEZ. Bu fonksiyon kendi rotasını yazmaz.
    private func kayitKapisi(_ hat: SicilHatti) -> (() -> Void)? {
        let kapi = hat.kayitKapisi
        guard kapi.acikMi else { return nil }
        return {
            bekleyenKapi = kapi
            acikSatir = nil
        }
    }

    /// Sheet kapandı — bekleyen kapı varsa şimdi yürür.
    private func kapiyiYurut() {
        guard let kapi = bekleyenKapi else { return }
        bekleyenKapi = nil
        kapi.yurut(router)
    }
}
