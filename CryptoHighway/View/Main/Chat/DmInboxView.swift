//
//  DmInboxView.swift
//  CryptoHighway
//
//  DM GELEN KUTUSU — M2c yüzeyi (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 NEDEN VAR: DM bir tur önce indi (build 265) ama sana YAZILDIĞINI
// görmenin yolu YOKTU. Tek giriş Profil → Arkadaşlar → o kişiyi bulup açmaktı;
// yani mesaj geliyor, kimse duymuyordu. Özelliğin yarısı eksikti.
//
// ⚠ Bu ekran bir SOHBET değil bir LİSTE: burada mesaj yazılmaz, okunmaz —
// yalnız KİMİN yazdığı ve KAÇ TANE okunmamış olduğu görünür. Moderasyon
// araçları sohbetin içinde kalır (içeriğin GÖRÜLDÜĞÜ yer kuralı).
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct DmInboxView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    @StateObject private var vm = DmInboxViewModel.shared

    /// Boş durum — dört-parça yasası: glif → başlık → SEBEP → İLERLETEN buton.
    private var emptyState: some View {
        EmptyListView(
            title: AppLocale.t("dm.inbox.empty"),
            subtitle: AppLocale.t("dm.inbox.empty.reason"),
            // ⚠ DÖRDÜNCÜ PARÇA: butonsuz bir boş durum bir ÇIKMAZDIR.
            // Mesajlaşacak kimsesi olmayan oyuncunun ileri yolu bellidir:
            // önce arkadaş eklenir.
            actionTitle: AppLocale.t("dm.inbox.empty.cta"),
            action: { router.pushFriends() }
        )
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(
                worn: IdentitySet(
                    rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
                )
            )

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                if vm.threads.isEmpty {
                    emptyState
                        .padding(.top, normalizeHeight(24))
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.threads) { t in
                                satir(t)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                    }
                }
            }
        }
        .onAppear { vm.fetchIfStale() }
        .pageTitle(AppLocale.t("page.dm.inbox"))
    }

    private func satir(_ t: DmThread) -> some View {
        Button {
            hapticFeedback()
            // Okundu imi ÖNCE yerel, sonra sunucu — rozet bir sonraki
            // çekime kadar yalan söylemesin.
            vm.markRead(peerId: t.peerId)
            router.pushDirectMessage(peerId: t.peerId, peerUsername: t.displayName)
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(verbatim: "@\(t.displayName)")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                    // ⚠ `verbatim:` — oyuncu metni ÇEVİRİ ANAHTARI DEĞİLDİR.
                    Text(verbatim: t.sonMesaj)
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                }
                Spacer()
                if t.okunmamis > 0 {
                    // ⚠ SAYI UYDURULMAZ: sunucunun saydığı okunmamış.
                    Text(verbatim: RozetSayisi.metin(t.okunmamis, tavan: 99))
                        .font(.inter(normalize(10), weight: .semibold).monospacedDigit())
                        .foregroundStyle(Color.inkOnGold)   // M1-E: kör turuncu dolgu (colorPrimary2) üstü kör mürekkep
                        .padding(.horizontal, normalizeWidth(6))
                        .padding(.vertical, normalizeHeight(2))
                        .background(Capsule().fill(Color.rdlAmberCH))
                        .skTekSatir()
                }
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            .cardStyle(cornerRadius: normalizeWidth(8))
        }
        .buttonStyle(LFAPressStyle())
    }
}
