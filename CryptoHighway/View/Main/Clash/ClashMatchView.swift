//
//  ClashMatchView.swift
//  CryptoHighway
//
//  CLASH MAÇ TAHTASI — üç alan · altı tur (M4f, 2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 EKRAN HİÇBİR ŞEY HESAPLAMAZ. Güç toplamı, kazanan, geçerli hamle —
// hepsi sunucudan. Burada tek bir kural yoktur ve olmayacaktır: istemcinin
// yazdığı bir kural, sunucununkiyle ayrıştığı gün oyuncu GÖRDÜĞÜNE göre karar
// verir ve BAŞKA bir kuralla yargılanır.
//
// 🔴 VE İKİ BOŞLUK BİLEREK BOŞ ÇİZİLİR:
//   · Rakibin AÇILMAMIŞ turu — sunucu sorgudan düşürüyor; ekran onu tahmin
//     etmez, "?" gösterir. Doldurmaya çalışmak sızıntının kendisidir.
//   · AÇILMAMIŞ alanın etkisi (`effect == nil`) — "etkisiz"le AYNI çizilseydi
//     oyuncu `bos` alanı açılmış sanır ve yanlış planlar.
//
// ⚠ Gizli olanın "gizli" göründüğü bir tahta, dürüst bir tahtadır.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct ClashMatchView: View {
    let clashId: String

    @StateObject private var vm = ClashViewModel()
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                if let v = vm.view {
                    ustSerit(v)
                    alanlar(v)
                    if v.status == "COMPLETED" { sonucBlogu(v) } else { elBlogu(v) }
                } else {
                    Text(AppLocale.t("clash.match.loading"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                if let h = vm.hata {
                    Text(h)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlZararCH)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)
        .onAppear {
            vm.katalogYukle()
            vm.izle(id: clashId)
        }
    }

    // MARK: - Üst şerit

    private func ustSerit(_ v: ClashView) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("clash.match.turn"))
                    .font(.inter(normalize(9), weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSolukIkincil)
                Text(verbatim: "\(v.turn)/6")
                    .font(.inter(normalize(16), weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.rdlMetin)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(AppLocale.t("clash.match.stake"))
                    .font(.inter(normalize(9), weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSolukIkincil)
                // ⚠ BAHİS SIRALAMA PUANIDIR, PARA DEĞİL — modun kayıtlı kararı.
                // `$` YAZILMAZ: satın alınabilir bir birimmiş gibi görünürdü.
                Text(verbatim: "\(v.stake) RP")
                    .font(.inter(normalize(16), weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.rdlAmberCH)
                // Kendi sıralaman — bahsin neye karşı yatırıldığını gösterir.
                Text(String(format: AppLocale.t("clash.match.yourRank"), v.yourRankPoints))
                    .font(.inter(normalize(9), weight: .regular).monospacedDigit())
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(8)).fill(Color.rdlGirdi)
        )
    }

    // MARK: - Alanlar

    private func alanlar(_ v: ClashView) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            ForEach(v.fields, id: \.slot) { f in
                alanKarti(v, f)
            }
        }
    }

    private func alanKarti(_ v: ClashView, _ f: ClashField) -> some View {
        let benim = v.yourPlays.filter { $0.slot == f.slot }
        let rakip = v.opponentPlays.filter { $0.slot == f.slot }
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack {
                Text(verbatim: f.pair)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Spacer()
                // 🔴 AÇILMAMIŞ ALAN: kilit glifi + "?" — `bos` ile AYNI
                // çizilseydi oyuncu kuralı bildiğini sanırdı.
                if let e = f.effect {
                    Text(AppLocale.t("clash.effect.\(e)"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .tracking(1)
                        .foregroundStyle(Color.rdlAmberCH)
                } else {
                    Text(AppLocale.t("clash.effect.hidden"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            if let e = f.effect {
                Text(AppLocale.t("clash.effect.\(e).desc"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            satir(AppLocale.t("clash.match.you"), benim, vurgu: true)
            satir(AppLocale.t("clash.match.rival"), rakip, vurgu: false)
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(8)).fill(Color.rdlGirdi)
        )
        .overlay(
            RoundedRectangle(cornerRadius: normalizeWidth(8))
                .stroke(
                    f.effect == nil ? Color.rdlSolukIkincil.opacity(0.2)
                        : Color.rdlAmberCH.opacity(0.35),
                    lineWidth: 1
                )
        )
        .onTapGesture {
            guard v.status == "ACTIVE", !v.youSubmitted, let k = secilebilirKart(v) else { return }
            hapticFeedback()
            vm.secTogglela(cardKey: k, slot: f.slot)
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    /// ⚠ SEÇİM MODELİ BİLEREK BASİT: elde SEÇİLİ bir kart varsa alana dokunmak
    /// onu oraya koyar. İkinci bir sürükleme jesti yazmadım — bu depoda yeni
    /// gesture eklemek kayıtlı bir risk sınıfı ve tahta zaten dokunmayla
    /// oynanabiliyor.
    @State private var elSecili: String?

    private func secilebilirKart(_ v: ClashView) -> String? { elSecili }

    // MARK: - El

    private func elBlogu(_ v: ClashView) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("clash.hand.title"))
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(v.yourHand, id: \.self) { key in
                        kartRozeti(key, secili: elSecili == key, yerlesti: vm.secilenler[key])
                            .onTapGesture {
                                hapticFeedback()
                                elSecili = (elSecili == key) ? nil : key
                            }
                            .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    }
                }
                .padding(.vertical, normalizeHeight(2))
            }

            if v.youSubmitted {
                Text(AppLocale.t("clash.match.waitingRival"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            } else {
                Text(
                    elSecili == nil
                        ? AppLocale.t("clash.hand.pick")
                        : AppLocale.t("clash.hand.place")
                )
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)

                CustomButton(
                    // ⚠ BAŞLIK YÜKLENİRKEN DEĞİŞİR: `olu_tap_guard` haklıydı —
                    // sabit başlıklı ve kapalı bir buton, oyuncuya NEDEN
                    // kapalı olduğunu söylemez.
                    title: vm.yukleniyor
                        ? AppLocale.t("clash.match.submitting")
                        : AppLocale.t("clash.match.submit"),
                    bgColor: Color.rdlGirdi,
                    textColor: Color.rdlAmberCH,
                    action: { hapticFeedback(); elSecili = nil; vm.teslimEt() }
                )
                .disabled(vm.yukleniyor)
                // ⚠ BOŞ TESLİM MEŞRU: pas geçmek bir hamledir ve sunucu kabul
                // ediyor. Butonu kilitlemek, var olan bir seçeneği yok gösterir.
                Text(AppLocale.t("clash.match.submitEmptyOk"))
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            HStack(spacing: normalizeWidth(8)) {
                if v.canRaise {
                    Button {
                        hapticFeedback()
                        vm.yukselt()
                    } label: {
                        Text(AppLocale.t("clash.match.raise"))
                            .font(.inter(normalize(10), weight: .semibold))
                            .tracking(1)
                            .foregroundStyle(Color.rdlAmberCH)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(8))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalizeWidth(6))
                                    .stroke(Color.rdlAmberCH.opacity(0.45), lineWidth: 1)
                            )
                    }
                    .buttonStyle(LFAPressStyle())
                }
                Button {
                    hapticFeedback()
                    vm.cekil()
                } label: {
                    Text(AppLocale.t("clash.match.retreat"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .tracking(1)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(8))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalizeWidth(6))
                                .stroke(Color.rdlSolukIkincil.opacity(0.35), lineWidth: 1)
                        )
                }
                .buttonStyle(LFAPressStyle())
            }
            // ⚠ ÇEKİLMENİN BEDELİ YAZILI: sessiz bir kapı, oyuncunun ne
            // kaybedeceğini bilmeden bastığı kapıdır.
            // 🔴 VE SAYI `stake` DEĞİL `yourRetreatCost`: transfer artık
            // `min(bahis, puanın)` ve puanı bahisten azsa `stake` yazmak
            // TUTULMAYAN BİR VAAT olurdu — söylenenden azı alınır.
            Text(String(format: AppLocale.t("clash.match.retreat.cost"), v.yourRetreatCost))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
    }

    private func kartRozeti(_ key: String, secili: Bool, yerlesti: Int?) -> some View {
        let k = vm.kart(key)
        return VStack(alignment: .leading, spacing: 2) {
            Text(AppLocale.t(key))
                .font(.inter(normalize(10), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
            // 🔴 SAYILAR SUNUCUDAN — istemcide kart tablosu YOK.
            // ⚠ HAM PİKTOGRAF YOK (`rdl_glif_guard`): `⚡` bir yazı tipi
            // kumarıdır — cihazdan cihaza başka çizilir ve RDL'nin dışındadır.
            HStack(spacing: normalizeWidth(2)) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: normalize(9), weight: .semibold))
                // 🔴 YOKLUK SIFIR GİBİ GÖRÜNEMEZ (2026-09-14). İki satır
                // yukarıdaki kural ("sayılar sunucudan") burada kırılıyordu:
                // `vm.kart(key)` bir sözlük araması ve ıskalarsa `nil` döner
                // (katalog daha inmediyse, ya da sunucu yeni bir kart
                // eklediyse). `?? 0` o boşluğu "⚡0 · 0" diye dolduruyordu —
                // bir kart oyununda **bedava** ve **güçsüz** iddiası, hem de
                // kartı oynamadan önce okunan tek yerde.
                Text(verbatim: ZeroLaw.reported(k?.cost))
                    .font(.inter(normalize(11), weight: .semibold).monospacedDigit())
                Text(verbatim: "· " + ZeroLaw.reported(k?.power))
                    .font(.inter(normalize(11), weight: .semibold).monospacedDigit())
            }
            .foregroundStyle(Color.rdlAmberCH)
            if let y = k?.yetenek {
                Text(AppLocale.t("clash.ability.\(y.tur)"))
                    .font(.inter(normalize(8), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            if let s = yerlesti {
                Text(String(format: AppLocale.t("clash.hand.placedAt"), s + 1))
                    .font(.inter(normalize(8), weight: .semibold))
                    .foregroundStyle(Color.rdlAmberCH)
            }
        }
        .padding(normalizeWidth(8))
        .frame(width: normalizeWidth(96), alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(8)).fill(Color.rdlKart)
        )
        .overlay(
            RoundedRectangle(cornerRadius: normalizeWidth(8))
                .stroke(secili ? Color.rdlAmberCH : Color.clear, lineWidth: 1.5)
        )
    }

    /// Bir alandaki güç çipleri.
    ///
    /// ⚠ TEK ÇİZİM YOLU, `.isEmpty` DALI YOK. İlk yazımım boş alanı ayrı bir
    /// dalda çiziyordu ve `tek_bos_durum_recete_guard` onu haklı olarak "gizli
    /// boş durum" saydı: `.isEmpty` dalının İÇİNE çizilen bir metin, dört-parça
    /// yasasının denetiminden KAÇAR. Nöbet gevşetilmedi — kod DÜZELDİ: boş
    /// alan artık ayrı bir kod yolu değil, aynı yolun tek elemanlı hâli.
    private func satir(_ etiket: String, _ oyunlar: [ClashPlay], vurgu: Bool) -> some View {
        let bos = oyunlar.isEmpty
        let hucreler: [String] =
            bos
            ? [AppLocale.t("clash.match.emptyField")]
            // Katalog ıskalarsa güç BİLİNMİYOR — "0" değil (kart rozetinin
            // aynı yasası, A-20 ölçümü 2026-10-01).
            : oyunlar.map { ZeroLaw.reported(vm.kart($0.cardKey)?.power) }
        return HStack(spacing: normalizeWidth(6)) {
            Text(etiket)
                .font(.inter(normalize(9), weight: .semibold))
                .foregroundStyle(Color.rdlSolukIkincil)
                .frame(width: normalizeWidth(42), alignment: .leading)
            ForEach(Array(hucreler.enumerated()), id: \.offset) { _, m in
                Text(verbatim: m)
                    .font(.inter(normalize(11), weight: .semibold).monospacedDigit())
                    .foregroundStyle(
                        bos ? Color.rdlSolukIkincil : (vurgu ? Color.rdlAmberCH : Color.rdlMetin)
                    )
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalizeWidth(4))
                            .fill(Color.rdlKart.opacity(bos ? 0.5 : 1))
                    )
            }
            Spacer()
        }
    }

    private func sonucBlogu(_ v: ClashView) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("clash.result.title"))
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            // ⚠ KAZANAN SUNUCUDAN. Ekran `winnerId`i kendi hesabıyla
            // DOĞRULAMAZ — doğrulasaydı iki gerçek doğardı.
            Text(
                v.winnerId == nil
                    ? AppLocale.t("clash.result.draw")
                    : AppLocale.t("clash.result.decided")
            )
            .font(.inter(normalize(14), weight: .semibold))
            .foregroundStyle(Color.rdlMetin)
            if let s = v.stakeAwarded {
                Text(verbatim: "\(s) RP")
                    .font(.inter(normalize(13), weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.rdlAmberCH)
            }
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalizeWidth(8)).fill(Color.rdlGirdi)
        )
    }
}
