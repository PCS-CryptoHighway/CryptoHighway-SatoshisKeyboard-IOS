//
//  QuestStripView.swift
//  CryptoHighway
//
//  Dalga 12 (FAZ-2 quest-engine v1) — Activity günlük görev şeridi.
//  Server available:false iken SIFIR iz (dark-launch). RDL dili: mono
//  eyebrow (süssüz — ◇ seremoni katına rezerve), statik progress bar,
//  claim'de satır-içi kutlama (checkmark morph + '+N GOLD', 1.6s).
//  Baskı/kıtlık dili YOK — görevler günlük, takvim şeffaf, herkese aynı.
//

import SwiftUI

struct QuestStripView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @ObservedObject private var vm = QuestHomeViewModel.shared
    @EnvironmentObject var userVM: UserViewModel
    // ⚠ Yaprak enjeksiyonu — `ActivityView` bu ikisini ZATEN taşıyor
    // (kök değil, şeridin ebeveyni). Kök-yakını reaktif kaynak yasağı
    // (AttributeGraph) burada geçerli DEĞİL; ihlal MainTabView köküne
    // eklemek olurdu.
    @EnvironmentObject var router: MainFlowRouter

    /// ⏱ KADANS SATIRI — "sıradaki ne zaman" sorusunun CANLI cevabı.
    ///
    /// ═══ NEDEN CANLI ═══════════════════════════════════════════════════
    /// Referans derinlik ölçümünün (2026-08-20) 12 yapı ilkesinden **birincisi**
    /// birebir şuydu: *"tek reset saati, ÇOK SAYAÇ — 31 sayaç, 20 sistem, tek
    /// ana bağlı."* Bizim ölçümümüz: günlük yenilenen **altı** sistemin
    /// dördünde sayaç var, **Quest ve Merchant'ta yoktu**. Quest bunun yerine
    /// STATİK bir "00:00 UTC" basıyordu — doğru ama ölü bir bilgi: oyuncu
    /// kuralı öğreniyor, *ne kadar kaldığını* öğrenmiyordu.
    ///
    /// ⚠ Yeni bir sözlük/motor YAZILMADI: `DayClock` + `CountdownCadence`
    /// zaten vardı ve `StreakHubView.dayBoundaryLine` bu deseni çiviliyor —
    /// aynı kadans (uzakken dakikalık, son 5 dk'da saniyelik), aynı son-saat
    /// vurgusu. Sayaç tik'i BU LEAF'te yaşar; şeridin gövdesi yeniden kurulmaz
    /// (Activity scroll bütçesi — kardeş `DailyChallengeActivityCard`ın kayıtlı
    /// dersi).
    private var kadansSatiri: some View {
        SKSayacTakvimi(.countdown(deadline: DayClock.nextResetUTC())) { context in
            let sonSaat = DayClock.isFinalHour(from: context.date)
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "clock")
                    .font(.system(size: normalize(7), weight: .bold))
                Text(AppLocale.t("quest.strip.next.label"))
                    .tracking(1)
                Text(DayClock.countdownText(from: context.date))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında
                    .lineLimit(1)
                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))
            }
            .font(.system(size: normalize(7), weight: .bold, design: .monospaced))
            // X347: «SONRAKİ 23 sa 59 dk» iki satıra kırılmaz (etiket + sayaç tek satır sözleşmesi).
            .skTekSatir()
            // Son saatte amber vurgu — sahte aciliyet DEĞİL, takvimin kendisi
            // (baskı dili yok: pano herkese aynı saatte açılır).
            .foregroundStyle(sonSaat ? Color.brandAmber.opacity(0.8)
                                     : Color.rdlMetin.opacity(0.35))
        }
    }

    var body: some View {
        if let home = vm.home, home.available, let quests = home.quests, !quests.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("activity.quest.dailyOps"))
                        .foregroundStyle(Color.rdlMetin.opacity(0.55))
                        .rdlYazi(.bolum)
                    Spacer()
                    if quests.allSatisfy(\.claimed) {
                        // Board temiz — günün geri kalanında sessiz gurur mührü
                        // (kazanılmış → worn accent / brandGold kanon; statik).
                        // + KADANS SATIRI (sinyal ağı adım 7): oyuncu sıradakinin
                        // NE ZAMAN geleceğini bilir — "sürekli yeni bir şey"
                        // döngüsünü teslim eden copy tahmin değil takvimdir.
                        VStack(alignment: .trailing, spacing: 0) {
                            Text(AppLocale.t("activity.quest.cleared"))
                                .rdlYazi(.satir)
                                .foregroundStyle((IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandGold).opacity(0.9))
                            kadansSatiri
                        }
                    } else {
                        // ZERO LAW (Doktrin 2. Kural) — board sabahleyin "0/3"
                        // basıyordu. Hiç talep edilmemişse rakam değil kelime.
                        let claimedCount = quests.filter(\.claimed).count
                        Text(claimedCount > 0 ? "\(claimedCount)/\(quests.count)" : ZeroLaw.notYet)
                            .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                            .foregroundStyle(Color.rdlMetin.opacity(0.4))
                            .accessibilityLabel(claimedCount > 0
                                ? AppLocale.plural("a11y.quests.claimed", claimedCount, quests.count)
                                : AppLocale.t("a11y.quests.zero"))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                VStack(spacing: normalizeHeight(6)) {
                    ForEach(quests) { quest in
                        questRow(quest)
                    }
                    // KARAR 53 (d/e): bu hesap görev ödülünü toplayamaz — şart
                    // emekten ÖNCE, tek satır; ilerleme yine akar.
                    if home.baglamaGerekli && !quests.allSatisfy(\.claimed) {
                        SKOdulDuvari(kaynak: "quests")
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                #endif
                vm.fetchIfStale()
            }
        } else if let home = vm.home, home.available {
            // K6 FIX (sinyal ağı adım 7): sistem AÇIK ama bugün pano BOŞ —
            // bu, dark-launch ile AYNI görünüm olamaz. Eskiden ikisi de
            // Color.clear'dı ve oyuncu quest sisteminin VARLIĞINI bile
            // öğrenmiyordu. Dürüst boş durum: eyebrow + tek sebep satırı,
            // yeniden açılış saati (ZeroLaw uyumlu, sahte aciliyet yok).
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("activity.quest.dailyOps"))
                        .foregroundStyle(Color.rdlMetin.opacity(0.55))
                        .rdlYazi(.bolum)
                    Spacer()
                    Text(ZeroLaw.notYet)
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.4))
                }
                Text(LocalizedStringKey("quest.strip.empty.body"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.45))
                // Boş panoda da sayaç: "kural" ile "kalan süre" AYRI iki
                // bilgidir. Gövde kuralı söyler (tahta 00:00 UTC'de açılır),
                // sayaç ne kadar kaldığını. Referans ölçümünün ilke-1'i
                // birebir bu: *tek reset saati, ÇOK SAYAÇ.*
                kadansSatiri
            }
            .padding(.horizontal, normalizeWidth(16))
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                #endif
                vm.fetchIfStale()
            }
        } else {
            // DARK-LAUNCH sözleşmesi AYNEN: sistem kapalıyken SIFIR iz.
            Color.clear
                .frame(height: 0)
                .task {
                    #if DEBUG || SK_K4_ABLATION
                    await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
                    #endif
                    vm.fetchIfStale()
                }
        }
    }

    @ViewBuilder
    /// 🎯 GÖREV = IŞINLANMA TUŞU — referans derinlik ölçümünün 5. yapı ilkesi.
    ///
    /// ═══ NEDEN ══════════════════════════════════════════════════════════
    /// Ölçüm (2026-08-20): *"Her görev satırında `Go | Claim` ikilisi; Go
    /// doğrudan ilgili alt sisteme atlıyor. 5 görev ekranının 5'inde aynı
    /// kalıp."* Bizde `CLAIM` vardı ama **GO yoktu**: oyuncu "3 Omegatsu
    /// tamamla" görevini okuyor, sonra onu nerede yapacağını kendi bulmak
    /// zorunda kalıyordu. Skill hükmü (`referans/24 §3.1`) tam bunu yasaklıyor:
    /// *"sonraki adımı tetikleyen somut öğe ne? Adlandıramıyorsan o adım
    /// gerçekleşmez."* Görev bir DAVETTİR; varışı olmayan davet bir duyurudur.
    ///
    /// ⚠ UYDURMA ROTA YASAK: metric uzayı sunucuda ÜÇ değer
    /// (`seed-quests.ts`: OMEGATSU_COMPLETE · LFA_DROP · TRADE_COMPLETE) ve
    /// üçü de eşlendi. Bilinmeyen bir metric gelirse tuş **çizilmez** —
    /// tahmini bir varış, varış olmamasından kötüdür ([[feedback-route-at-birth]]).
    private func hedef(_ metric: String) -> (() -> Void)? {
        switch metric {
        case "OMEGATSU_COMPLETE", "LFA_DROP": return { router.pushLFAPlay() }
        case "TRADE_COMPLETE":                return { router.pushTrade() }
        default:                              return nil
        }
    }

    /// Claim-hazır çekim yalnız sunucunun KABUL EDECEĞİ toplamada (KARAR 53 d).
    private func questToplanabilir(_ quest: QuestEntryDTO) -> Bool {
        quest.completed && !quest.claimed && vm.home?.baglamaGerekli != true
    }

    @ViewBuilder
    private func questRowTrailing(_ quest: QuestEntryDTO) -> some View {
        if vm.justClaimedCode == quest.code {
            // Satır-içi kutlama (GoldTierRow morph dili).
            HStack(spacing: 2) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: normalize(12), weight: .black))
                Text("+\(quest.rewardGold)g")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            }
            .foregroundStyle(Color.brandGold)
            .transition(.scale(scale: 0.7).combined(with: .opacity))
        } else if quest.claimed {
            Text(AppLocale.t("etiket.done"))
                .foregroundStyle(Color.rdlMetin.opacity(0.3))
                .rdlYazi(.satir)
        } else if quest.completed && vm.home?.baglamaGerekli == true {
            // KARAR 53 (d): reddedilecek CLAIM çizilmez; ödül duvarının işareti
            // (açıklama satırı listenin altında). Ödül etiketi ALTINLA basılmaz:
            // altın kazanılmışın dili, bu ödül bu hesapta henüz alınamıyor.
            HStack(spacing: normalizeWidth(4)) {
                Text("+\(quest.rewardGold)g")
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSolukIkincil)
                Image(systemName: "person.crop.circle.badge.exclamationmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.brandAmber)
            }
        } else if quest.completed {
            Button {
                hapticFeedback()
                vm.claim(quest.code)
            } label: {
                Group {
                    if vm.claimingCode == quest.code {
                        ProgressView()
                            .tint(Color.inkOnAccent)
                            .scaleEffect(0.7)
                    } else {
                        Text(String(format: AppLocale.t("quest.claimGold"), quest.rewardGold))
                            .rdlYazi(.satir)
                            .skTekSatir()
                    }
                }
                .foregroundStyle(Color.inkOnAccent)
                .padding(.horizontal, normalizeWidth(8))
                .padding(.vertical, normalizeHeight(4))
                .background(Capsule().fill(Color.brandGold))
            }
            .buttonStyle(PrimaryCTAStyle())
            .disabled(vm.claimingCode != nil)
        } else {
            // ⚠ ÖDÜL ETİKETİ EKSİLMEDİ — `+Ng` duruyor, yanına VARIŞ geldi.
            // Ödülü tuşla değiştirmek "ne kazanacağım" bilgisini silerdi;
            // ikisi birlikte duruyor: NE ve NEREDE.
            //
            // ⚠ TEK KAYNAK: etiket iki dala KOPYALANMADI. İlk yazımda GO'lu ve
            // GO'suz dallar ayrı ayrı `+Ng` basıyordu ve `altin_yasasi_guard`
            // bunu ROL KAYMASI olarak yakaladı (TINT 3→4). Nöbet haklıydı ve
            // doğru düzeltme kutsamayı büyütmek değil TEKRARI KALDIRMAKTI.
            HStack(spacing: normalizeWidth(6)) {
                Text("+\(quest.rewardGold)g")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.brandGold.opacity(0.5))
                // Bilinmeyen metric → tuş ÇİZİLMEZ (uydurma varış yasak);
                // ödül yine görünür, ekran bozulmaz.
                if let git = hedef(quest.metric) {
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        git()
                    } label: {
                        HStack(spacing: normalizeWidth(2)) {
                            Text(AppLocale.t("quest.go"))
                                .rdlYazi(.eylem)
                            Image(systemName: "chevron.right")
                                .font(.system(size: normalize(7), weight: .black))
                        }
                        .foregroundStyle(Color.brandCyan)
                        .padding(.horizontal, normalizeWidth(8))
                        .padding(.vertical, normalizeHeight(4))
                        .background(
                            Capsule().strokeBorder(Color.brandCyan.opacity(0.35), lineWidth: 1)
                        )
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
            }
        }
    }

    private func questRow(_ quest: QuestEntryDTO) -> some View {
        let ratio = quest.target > 0
            ? min(Double(quest.progress) / Double(quest.target), 1.0) : 0
        // Ryu Etkisi — claim-hazır quest'in accent'i (halka + kenarlık +
        // mevcut statik glow) kuşanılan doktrine göre kişiselleşir: STORMBORN
        // fırtına-cyan, STILL HAND altın, UNBROKEN köz. Board bitmeden ÖNCE,
        // her tekil 'ödülün hazır' anında kimlik imzası. Kuşanma yoksa nötr
        // Gold (readyAccent = brandGold) — davranış birebir korunur. '+Ng'
        // etiketleri ve CLAIM butonu (Gold para) DOKUNULMAZ.
        let readyAccent: Color = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandGold
        let accent: Color = quest.claimed
            ? .brandMuted
            : (quest.completed ? readyAccent : Color.brandCyan)

        // `return` AÇIK: sağ taraf ayrı fonksiyona çıkınca gövde çok-ifadeli
        // kaldı ve derleyici örtük dönüşü çıkaramadı. Açık yazmak tip
        // çıkarımını da hızlandırır (bu deponun kayıtlı type-check sınırı).
        return HStack(spacing: normalizeWidth(8)) {
            // Progress halkası — statik trim (Achievements eşik dili).
            ZStack {
                Circle()
                    .stroke(accent.opacity(0.2), lineWidth: 2)
                Circle()
                    .trim(from: 0, to: ratio)
                    .stroke(accent.opacity(0.8), lineWidth: 2)
                    .rotationEffect(.degrees(-90))
                if quest.claimed {
                    Image(systemName: "checkmark")
                        .font(.system(size: normalize(9), weight: .black))
                        .foregroundStyle(Color.brandMuted)
                } else {
                    // ZERO LAW — 28pt halkanın içine kelime sığmaz; ileri bakan
                    // sıkı biçim ("TO 5") hedefi korur, sıfır glifini basmaz.
                    Text(quest.progress > 0
                         ? "\(formattedQuantity(quest.progress, dil: AppLocale.paraDili))/\(formattedQuantity(quest.target, dil: AppLocale.paraDili))"
                         : ZeroLaw.toTarget(quest.target))
                        .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .accessibilityLabel(quest.progress > 0
                            ? AppLocale.t("a11y.target.of", quest.progress, quest.target)
                            : AppLocale.t("a11y.target.zero", quest.target))
                }
            }
            .frame(width: normalize(28), height: normalize(28))

            VStack(alignment: .leading, spacing: 0) {
                Text(quest.title)
                    .foregroundStyle(quest.claimed ? Color.rdlMetin.opacity(0.4) : Color.rdlMetin)
                    .rdlYazi(.bolum)
                if let line = quest.line {
                    Text(line)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.45))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            // Sağ taraf: claim durumu — AYRI FONKSİYONDA.
            // ⚠ Neden ayrı: GO dalı eklenince zincir BEŞ dala çıktı ve
            // derleyici `questRow`un dönüş tipini çıkaramadı ("no return
            // statements ... to infer" — tip-çıkarım karmaşıklığının maskesi).
            // Bu deponun kayıtlı sınıfı: `MainTabView`de aynı sınır için
            // 5 sekme @ViewBuilder bloklarına ayrılmıştı. Görsel çıktı AYNI.
            questRowTrailing(quest)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.deepNavy.opacity(0.44))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(accent.opacity(questToplanabilir(quest) ? 0.4 : 0.15), lineWidth: 1)
                )
                // "Ödülün hazır, gel al" çekimi — claim-hazır quest STATİK altın
                // glow'la öne çıkar (repeatForever YOK; MLBB/WR günlük çekim
                // hooku). Diğer durumlar sönük kalır → göz doğal olarak ödüle gider.
                .shadow(
                    color: questToplanabilir(quest) ? accent.glowShadow() : .clear,
                    radius: questToplanabilir(quest) ? normalize(7) : 0
                )
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: vm.justClaimedCode)
    }
}
