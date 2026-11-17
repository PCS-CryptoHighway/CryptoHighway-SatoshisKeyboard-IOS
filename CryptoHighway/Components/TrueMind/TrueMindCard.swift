//
//  TrueMindCard.swift
//  CryptoHighway
//
//  TRUE MIND (TME) — kartın kendisi. Tasarım: Doctrine/TME_STREAK_DESIGN_V3.md §7-§8.
//

// ─────────────────────────────────────────────────────────────────────────────
// BU KART NE SÖYLER — ve neden bu sırayla
//
// Belgenin bütün yükü tek bir cümlede: **son satır bir kutlama değil, bir
// sonraki zorluğun sorusudur** (§8/F12). "Hepsi tamam" satırı YOKTUR. Bu yüzden
// kartın dizilimi ödülle değil SORUYLA biter:
//
//   1. WILL · n           ← hiç kaybolmayan taban ("The base is 1.")
//   2. KALAN              ← günün işi (`18 TO GO`), 0 glifi hiç doğmaz
//   3. ○ ● pip'leri       ← oturuşlar, BAŞINDAN görünür (H1 sürpriz olmasın)
//   4. borç               ← varsa; 0'da SATIR ÇİZİLMEZ (F8)
//   5. namingLine         ← ADLANDIRMA: ne oldu (T10); null'da ÇİZİLMEZ
//   6. askLine            ← TEK soru, hep HOW ile, önceliği ACIYA göre
//
// 🥇 5. SATIR 2026-08-31'DE EKLENDİ VE SIRASI BİR YASADIR. Sunucu `namingLine`ı
// aylardır üretiyordu; `TmeHome` modelinde alan YOKTU ve `JSONDecoder`
// bilinmeyen anahtarı SESSİZCE yok sayıyordu ⇒ T10 öğretisi ("zorluk, tuttuğun
// şeyi SENİN kılan bekçidir") oyuncuya HİÇ ULAŞMIYORDU. Reader sormasaydı
// görülmeyecekti: *"oyuncu gözünden deneyimi yaşatabiliyor musun?"*
// ⚠ Adlandırma SORUDAN ÖNCE gelir — yoksa kart bir ödülle biterdi ve yukarıdaki
// yasa ("son satır bir sonraki zorluğun sorusudur") çiğnenirdi.
//
// ⚠ GÖRSEL DİL İCAT EDİLMEZ. RDL tokenleri + mevcut kart grameri kullanılır;
// TME'nin "muhteşem bağ"ı yeni bir dilden değil, **var olan dilin bu doktrine
// uygulanmasından** doğar. Yeni bir tasarım dili doğurmak, RDL'nin tekilliğini
// bozar ve bu deponun kayıtlı kusurudur.
//
// ⚠ TÖREN BÜTÇESİ: bu kart bir ODA öğesi değil, bir KART. `.ceremony` yok,
// `repeatForever` yok, ambient yok (§4.10.D.1 katman yasası).
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct TrueMindCard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = TrueMindViewModel.shared
    @EnvironmentObject private var router: MainFlowRouter

    // 🔴 `onAppear` KOŞULUN DIŞINDA — ve bu bir üslup tercihi değil, YAŞANMIŞ
    // bir KİLİTLENMENİN düzeltmesi (2026-08-26, ilk kare kanıtsız çıktı):
    //
    //   `if let h = vm.home` yanlışken `body` BOŞTUR → hiçbir view doğmaz →
    //   `.onAppear` HİÇ TETİKLENMEZ → `fetch` çağrılmaz → `home` sonsuza dek
    //   `nil` kalır. Kart "veri yok" diye çizilmiyordu, ama veri HİÇ İSTENMEDİ.
    //
    // Kusurun şekli tanıdık: yokluk, kendi sebebini üretiyordu ve dışarıdan
    // "sistem karanlık" gibi görünüyordu ([[feedback_vakum_basari]]).
    // ⇒ İstek `Group`a bağlı; `Group` boşken de var olur ve `onAppear` alır.
    var body: some View {
        // 🔴 SIFIR-YÜKSEKLİKLİ ÇAPA — ve bu ikinci düzeltme, çünkü BİRİNCİSİ
        // YETMEDİ (2026-08-26, iki kare üst üste kanıtsız çıktı):
        //
        //   1. deneme: `.onAppear` koşulun İÇİNDEYDİ → `body` boşken hiç
        //      tetiklenmiyordu.
        //   2. deneme: `.onAppear`i `Group`a taşıdım → Group boş bir
        //      `@ViewBuilder` sardığında **`EmptyView`** olur ve SwiftUI
        //      `EmptyView`a LIFECYCLE VERMEZ. Yine tetiklenmedi.
        //
        // Yani "veri yok → view yok → istek yok → veri yok" kilidi iki farklı
        // biçimde kuruldu. Kırılması için ağaçta HER ZAMAN var olan, ölçüsü
        // OLMAYAN bir düğüm gerekir. `Color.clear.frame(height: 0)` layout'a
        // hiçbir şey katmaz ama gerçek bir view'dır — lifecycle'ı vardır.
        //
        // ⚠ `.task` de çözerdi ama `onAppear` bu depoda kanon; deseni bozmadan
        //   düzeltmek, bir sonraki okuyucunun iki farklı yaşam döngüsü
        //   öğrenmesini gerektirmez.
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
            govde
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            vm.fetchIfStale()
        }
    }

    @ViewBuilder
    private var govde: some View {
        // Karanlık sistemin yüzeyi olmaz — `available:false` iken HİÇ ÇİZİLMEZ.
        if let h = vm.home, h.available {
            VStack(alignment: .leading, spacing: 12) {
                dususAni()             // T6 — bir kereye mahsus
                // HERO TEK CÜMLE (anayasa 'VoiceOver hero' kuralı, 2026-09-10):
                // gören oyuncu dört satırı bir bakışta okur; VoiceOver kullanan
                // oyuncu dört ayrı öğe dinliyor ve "TRUE MIND", "THE WANTING",
                // "18", "TO GO", "DEBT", "3" gibi parçalardan durumu KENDİ
                // birleştiriyordu. Şimdi dört satır TEK öğe, TEK cümle:
                // lig (+kayıyor) · zihin puanı · kalan/gün açık · borç · kapanış
                // saati — `TrueMind.voiceLine`. ATTACK düğmesi ve THE STANDING
                // ayrı öğe kalır (düğme gömülmez). Nöbet: tools/numbers/tme_hero_sesi_guard.py
                VStack(alignment: .leading, spacing: 12) {
                    baslik(h)
                    kalanSatiri(h)
                    pipSatiri(h)
                    borcSatiri(h)      // 0'da kendini gizler
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(TrueMind.voiceLine(h))
                durusBolumu(h)         // lifetime 0'da HİÇ çizilmez — THE STANDING
                adlandirmaSatiri(h)    // null'da kendini gizler — T10
                askSatiri(h)
                attackButonu(h)        // T8 — tek birincil CTA
                tabanSatiri(h)         // HİÇ KAYBOLMAZ
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.rdlKart)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Color.brandCyan.opacity(0.18), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Parçalar

    /// T6 — DÜŞÜŞTEN SONRA 1'İN İLK GÖRÜNDÜĞÜ AN (§7), bir kereye mahsus.
    ///
    /// ⚠ Bu bir TESELLİ DEĞİL bir ÖLÇÜDÜR: *"It is what wanting is worth."*
    /// Taban 1, istemenin karşılığıdır — 0 olsaydı vazgeçmek olurdu.
    /// Bir kez gösterilir ve bayrak yanar; tekrarlanan teselli teselli olmaz.
    @ViewBuilder
    private func dususAni() -> some View {
        if vm.showsFloorMoment {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: "1")
                    .font(.sistemOlcekli(34, relativeTo: .largeTitle, weight: .black, design: .rounded))
                    .foregroundStyle(Color.rdlMetin)
                HStack(spacing: 4) {
                    Text("tme.floor.title")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Color.brandCyan)
                    // True Mind'ın anlatısı ⓘ'de (Server `ch.activity.truemind`, iki katman §4).
                    SKBilgiDugmesi(kimlik: "ch.activity.truemind")
                }
                Text("tme.floor.body")
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 4)
            .onAppear { vm.markFloorSeen() }
        }
    }

    private func baslik(_ h: TmeHome) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: "TRUE MIND")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(Color.brandCyan.opacity(0.75))
            Spacer(minLength: 0)
            // Lig adı sunucudan gelir ve KANONİK addır — çevrilmez.
            Text(verbatim: h.league.name.buyukHarf(.kod))
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(
                    h.league.slipping ? Color.brandAmber : Color.rdlSoluk
                )
        }
    }

    /// Günün işi KALAN olarak — `18 TO GO` / `THE DAY IS OPEN`.
    /// ⚠ Sayı ve metin AYRI `Text`: `NSLocalizedString` bu depoda yasak çağrıdır
    /// (C7 bloklayıcı) ve `String(format:)` onu gerektirirdi.
    @ViewBuilder
    private func kalanSatiri(_ h: TmeHome) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if TrueMind.showsCount(h.today.remaining) {
                Text(verbatim: "\(h.today.remaining)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.rdlMetin)
                Text("tme.day.toGo")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSoluk)
            } else {
                Text("tme.day.open")
                    .font(.system(size: 15, weight: .semibold, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.75))
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    /// Oturuş pip'leri — hedef 0 değilse HER ZAMAN görünür (H1 kapısı).
    @ViewBuilder
    private func pipSatiri(_ h: TmeHome) -> some View {
        if h.state.sessionTarget > 0 {
            Text(verbatim: TrueMind.sittingPips(
                reached: h.today.sittingsReached,
                target: h.state.sessionTarget
            ))
            .font(.system(size: 13, weight: .medium, design: .monospaced))
            .tracking(2)
            .foregroundStyle(Color.brandCyan.opacity(0.8))
        }
    }

    /// 🔴 BORÇ — 0'da SATIRIN KENDİSİ ÇİZİLMEZ (F8). `floor1` BURAYA UYGULANMAZ:
    /// borç bir SAYIMDIR, duruş değil; 1'e yuvarlanırsa olmayan bir borç doğar.
    @ViewBuilder
    private func borcSatiri(_ h: TmeHome) -> some View {
        if TrueMind.showsCount(h.debt.amount) {
            HStack(spacing: 6) {
                Text(verbatim: "DEBT")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                Text(verbatim: "\(h.debt.amount)")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(accent(h.debt.tier))
            }
        }
    }

    /// 🥇 THE STANDING BÖLÜMÜ — *"You could not lift it. You did not let go."*
    ///
    /// 🔴 SUNUCUDA VARDI, EKRANDA HİÇ YOKTU. V5'in amiral özelliği
    /// (`openStandAttempt`/`resolveAttempt`/`creditStandProof` yazılmış, pazara
    /// bağlı) iOS modelinde alan olmadığı için oyuncuya **hiç ulaşmıyordu**.
    ///
    /// ⚠ ÜÇ MÜHÜRLÜ KURAL, ÜÇÜ DE UYGULANDI (V5 §6.6/§7):
    ///  1. `standRun` **RAKAM OLARAK HİÇ BASILMAZ** — daima ŞEKİL. Burada
    ///     `sittingPips` grameri kullanılıyor (`● ○`), yeni glif icat edilmedi.
    ///  2. `lifetime == 0` iken **bölümün KENDİSİ çizilmez** — boş yuva değil,
    ///     YOK. ("Kalıcı karanlık bir pip ayna değildir; erişilemez bir hedeftir.")
    ///  3. `lifetime`/`peak` **rakam olarak basılabilir** — onlar duruş sayısı
    ///     değil, KANIT sayısıdır ve hiç düşmezler.
    ///
    /// ⚠ FAZ ARKI (`STABLE·ACCEL·STAND·BURST·MONO`, §6b.9) **BİLEREK YOK**:
    /// fazı üreten `phaseOf` sunucuda hiç yazılmamış (ölçüldü: 0 isabet).
    /// Veriden desteklenmeyen bir ark çizmek, olmayan bir mekanizmayı ima
    /// etmek olurdu — ve bu deponun kayıtlı "sahte sinyal" yasağıdır.
    ///
    /// ⚠ TÖREN BÜTÇESİ AYNEN: kart katmanı — animasyon yok, `.ceremony` yok.
    /// Görsel ayrım yalnız RENK ve ŞEKİL ile: zincir açıkken accent CYAN
    /// (*"pencere hâlâ açık"*), kapalıyken nötr.
    private func durusBolumu(_ h: TmeHome) -> some View {
        Group {
            if h.stand.lifetime >= 1 {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(verbatim: "THE STANDING")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .tracking(1.5)
                            .foregroundStyle(Color.rdlSolukIkincil)
                        // 🔴 `run` ŞEKİL olarak — rakam ASLA. Pip sayısı bugünün
                        // tavanına çapalı: oyuncu neyi tuttuğunu SAYMADAN görür.
                        Text(verbatim: TrueMind.sittingPips(
                            reached: h.stand.run,
                            target: max(h.stand.capToday, h.stand.run)
                        ))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(h.stand.chainOpen ? Color.brandCyan : Color.rdlSoluk)
                    }
                    // KANIT sayıları — bunlar duruş sayısı değil, hiç düşmezler.
                    Text(verbatim: "PROOF \(TrueMind.floor1(h.stand.lifetime)) · PEAK \(TrueMind.floor1(h.stand.peak))")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .tracking(0.5)
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
        }
    }

    /// 🥇 ADLANDIRMA SATIRI — deneyimden SONRA isimlendirir (T10).
    ///
    /// 🔴 NEDEN `askLine`DAN ÖNCE: bu dosyanın kendi yasası *"son satır bir
    /// kutlama değil, bir sonraki zorluğun sorusudur; 'hepsi tamam' satırı
    /// YOKTUR"* diyor. Adlandırma sorudan SONRA gelseydi kart bir ödülle
    /// biterdi. Sıra bu yüzden: **ne oldu → sıradaki zorluk**. Kart yine
    /// SORUYLA biter.
    ///
    /// ⚠ Sunucu `null` verirse satır HİÇ ÇİZİLMEZ (borç satırının deseni):
    /// adlandıracak bir şey yokken boş bir kutu göstermek, oyuncuya olmayan
    /// bir olay ima eder.
    ///
    /// ⚠ TÖREN BÜTÇESİ AYNEN: kart katmanı — animasyon yok, `.ceremony` yok,
    /// `repeatForever` yok. Görsel dil İCAT EDİLMEZ: `askSatiri`nın grameri
    /// mono/tracking ile aynen kullanılır, yalnız rengi ayrışır (soru CYAN,
    /// adlandırma nötr) ki iki ses birbirine karışmasın.
    private func adlandirmaSatiri(_ h: TmeHome) -> some View {
        Group {
            if let satir = h.namingLine, !satir.isEmpty {
                Text(verbatim: satir)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// TEK soru satırı — sunucu üretir, istemci seçmez.
    private func askSatiri(_ h: TmeHome) -> some View {
        Text(verbatim: h.askLine)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .tracking(1)
            .foregroundStyle(Color.brandCyan)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Sabit taban satırı — HİÇ KAYBOLMAZ (§7).
    private func tabanSatiri(_ h: TmeHome) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                Text(verbatim: "WILL")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                // 🔴 DURUŞ sayısı — TEK GEÇİTTEN geçer.
                Text(verbatim: TrueMind.floor1(h.state.willDays))
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
            }
            HStack(spacing: 4) {
                Text("tme.base.line")
                    .font(.system(size: 8, weight: .regular, design: .monospaced))
                    .foregroundStyle(Color.rdlSolukIkincil)
                SKBilgiDugmesi(kimlik: "ch.activity.truemind")
            }
        }
    }

    /// T8 — ATTACK: TEK birincil CTA, rotası SUNUCUDAN.
    ///
    /// 🔴 `AchievementCTA` enum'una CASE EKLENMEZ — belgenin BLOKE-1 uyarısı:
    /// `MainTabView`de iki adet default'suz exhaustive switch var ve yeni bir
    /// case İKİSİNİ BİRDEN kırar ("switch must be exhaustive"). TME'nin CTA'sı
    /// bu yüzden kendi yolundan gider: doğrudan router çağrısı.
    @ViewBuilder
    private func attackButonu(_ h: TmeHome) -> some View {
        if let etiket = h.ctaLabel, !etiket.isEmpty {
            Button {
                SFXManager.shared.play(.tap, haptic: .light)
                // Rota sunucudan; bilinmeyen değerde HİÇBİR ŞEY yapılmaz —
                // uydurulmuş bir varış, cevaplanamayan bir sorudan kötüdür.
                // ATTACK oyuncuyu hareketin ÜRETİLDİĞİ yere bırakır, bir ekran
                // daha derine değil.
                //
                // 🔴 İKİNCİ KAPI AÇILDI (2026-09-08). Sunucu bu rotayı
                // `TME_MOVEMENT_METRICS`in İLK üyesinden türetiyor ve o üye
                // `OMEGATSU_COMPLETE` — yani LFA zinciri TME hareketi SAYIYOR
                // (`lfa.socket.ts:237`). Kart bunu bilmediği için, sermaye ve
                // karşı taraf isteyen tek kapıyı gösteriyordu; doktrinin İLK
                // halkası (odak) hiç anılmıyordu.
                //
                // ⚠ VE VARIŞ `.lfa` DEĞİL `.streak`: `BottomTab.lfa` C-15
                // mührüyle (2026-08-14) SEKME OLMAKTAN ÇIKTI (`showLfaTab =
                // false`), yani oraya göndermek ÖLÜ BİR BUTON olurdu. Canlı
                // LFAPlayView evi `.streak` — DojoReturnCardHost'un kanıtlanmış
                // yolu. Enum'da bir case'in VAR OLMASI onun ANLAMLI olduğunu
                // göstermez ([[feedback_var_olmak_anlamli_degil]]).
                switch h.ctaRoute {
                case "lfa":
                    // Kanonik iki-alan deseni: `selectedBottomTab` tek başına
                    // `activeTab`ı güncellemez (tabBinding.set programatik
                    // değişimde koşmaz) → push'lar görünmez yığına giderdi.
                    router.streakPath.removeAll()
                    router.selectedBottomTab = .streak
                    router.activeTab = .streak
                // 🔴 SEKME YENİDEN DİZİLİNCE BU SATIR SESSİZCE YANLIŞ EKRANA GİTTİ
                //    (2026-09-15 · hüküm 21.226'nın kardeşi). `.main` bir zamanlar
                //    TERMINAL'di; LFA · Activity · Pro dizilişinden sonra ACTIVITY.
                //    Bu satır o turda okunmadı ve KULLANICI YOLUNDAYDI: Terminal
                //    isteyen oyuncu Activity'de kalıyordu. Terminal artık bir SEKME
                //    değil İTİLEN bir ekran.
                case "terminal":
                    router.popToRoot()
                    router.navigateToTerminal(.item)
                default:
                    break
                }
            } label: {
                Text(verbatim: etiket)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Color.rdlVurguUstu)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.brandCyan)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
    }

    private func accent(_ tier: String) -> Color {
        switch TrueMind.debtAccent(tier) {
        case "brandRed":   return .brandRed
        case "brandAmber": return .brandAmber
        default:           return .brandCyan
        }
    }
}
