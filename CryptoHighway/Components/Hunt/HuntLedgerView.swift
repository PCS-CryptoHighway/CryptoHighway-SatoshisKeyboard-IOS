//
//  HuntLedgerView.swift
//  CryptoHighway
//
//  THE HUNT (AV DEFTERİ) — niyetin ekranı (2026-09-12 · 21.19).
//
//  ═══ TEZ ══════════════════════════════════════════════════════════════════
//  Rastgeleliğin üstüne oyuncunun kendi iradesi konur. Ulaşamadığın şeyi
//  İŞARETLERSİN ve oyun onu unutmaz: kazanılmış bir teslim noktasında ödül
//  havuzu senin işaretinin ailesine YASLANIR. Kademe, oran ve sıra DEĞİŞMEZ —
//  değişen tek şey, kazandığın şeyin istediğin şey olma ihtimali.
//
//  ═══ BU EKRAN BİR MAĞAZA DEĞİL ════════════════════════════════════════════
//  Burada satılan hiçbir şey yok: ne işaret, ne slot, ne yaslanma. Ekranın
//  kendi cümlesi bunu yazıyor (`hunt.rule.noSale`) ve o cümle bir süs değil
//  bir sınır: bu dosyada fiyat, paket, satın alma ya da hızlandırma yolu
//  YOKTUR.
//
//  ═══ ÜÇ HÂL DE KONUŞUR ════════════════════════════════════════════════════
//  Hak açık · harcandı · hiç doğmadı — üçünün de kendi cümlesi var. Kapalı
//  slot GİZLENMEZ: şartı yazılı durur, çünkü okunamayan kilit gürültüdür,
//  okunabilen kilit HEDEFTİR.
//
//  ═══ HÜKÜM SUNUCUNUN ══════════════════════════════════════════════════════
//  Slot tavanı, hakkın durumu ve bildirimin bedeli `GET /hunt/durum`
//  cevabında GELİR. Bu görünüm hiçbirini yeniden hesaplamaz.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Tek atış varış (`RDLMotion.reveal` + kademe), Reduce Motion'da kayma sıfır.
//  Yeni hareket sınıfı YOK — ölçülmemiş kare maliyeti eklenmez.
//
import SwiftUI

struct HuntLedgerView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @ObservedObject private var vm = HuntViewModel.shared

    @Environment(\.accessibilityReduceMotion) private var azHareket
    @State private var varildi = false

    private var durum: HuntDurumu? { vm.durum }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                ekranBasligi
                if let hata = vm.hataMesaji { hataBlogu(hata) }
                if let d = durum {
                    hakBlogu(d)
                    ForEach(Array(slotlar(d).enumerated()), id: \.element.sira) { indeks, s in
                        slotKarti(s, ilkBos: ilkBosSlotSirasi(slotlar(d)))
                            .modifier(HuntVaris(varildi: varildi, azHareket: azHareket, sira: indeks))
                    }
                    yaslanmaBlogu
                }
            }
            .padding(normalize(14))
            // ALT ŞERİT AÇIKLIĞI — yüzen sekme şeridi (65) son satırı örterdi.
            // Ölçü `HistoryView` emsalinden; yeni sayı icat edilmedi.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .pageTitle(HuntMetin.t("hunt.title"))
        .onAppear {
            varildi = true
            vm.okuIfStale()
        }
    }

    // MARK: - Başlık

    /// ⚠ `.pageTitle(...)` bu ekran sınıfında ÇİZİLMİYOR (ölçüldü: SEFER
    ///   karesi, 2026-09-12) — modifier `router.pageTitle`e yazar, onu basan
    ///   `TopNavigatorBar` itilen okuma yüzeylerinde render edilmiyor.
    ///   Başlık gövdede; modifier geri dönüşteki üst çubuk için duruyor.
    private var ekranBasligi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(HuntMetin.t("hunt.title"))
                .font(.interOlcekli(normalize(20), relativeTo: .title2, weight: .bold))
                .foregroundStyle(Color.colorTextDark)

            Text(HuntMetin.t("hunt.subtitle"))
                .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // [K] DOKTRİN DAMGASI — iki dilde de EN kalır.
            Text(HuntMetin.t("hunt.mantra.mark"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(Color.colorTextDark.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(4))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ret sebebi OLDUĞU GİBİ söylenir — sessizce yutulmaz.
    private func hataBlogu(_ mesaj: String) -> some View {
        Text(mesaj)
            .font(.interOlcekli(normalize(11), relativeTo: .caption2, weight: .regular))
            .foregroundStyle(Color.colorTextMutedDark2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(14))
            .cardStyle()
    }

    // MARK: - Bildirim hakkı

    /// ÜÇ HÂL DE KONUŞUR. "Hak yok" hâli bir duvar değil bir YÖN: kapı LFA'ya
    /// çıkar, çünkü hak günün ilk zincirinden doğar ve o zincir bedelsizdir.
    private func hakBlogu(_ d: HuntDurumu) -> some View {
        let anahtar: String = {
            if !d.bugunZincirVar { return "hunt.right.none" }
            return d.bugunHarcandi ? "hunt.right.used" : "hunt.right.ready"
        }()
        let acik = d.bugunZincirVar && !d.bugunHarcandi

        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(HuntMetin.t("hunt.right.header"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(2.0)
                .foregroundStyle(Color.colorTextDark.opacity(0.72))

            Text(HuntMetin.t(anahtar))
                .font(.interOlcekli(normalize(11), relativeTo: .caption, weight: .regular))
                .foregroundStyle(acik ? Color.brandCyan : Color.colorTextDark.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)

            if !d.bugunZincirVar {
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .light)
                    router.pushLFAPlay()
                } label: {
                    Text(HuntMetin.t("hunt.right.cta"))
                        .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                        .tracking(1.4)
                        .foregroundStyle(Color.brandCyan)
                        .frame(minHeight: normalizeHeight(44))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
        .accessibilityElement(children: .contain)
    }

    // MARK: - Slotlar

    /// Ekranda çizilecek slot satırı — sunucunun tavanı ve satırları birleşir.
    private struct SlotSatiri {
        let sira: Int
        let acik: Bool
        let satir: HuntSatiri?
    }

    /// Üç slotun ÜÇÜ DE çizilir; kapalı olanın ŞARTI yazılı durur.
    private func slotlar(_ d: HuntDurumu) -> [SlotSatiri] {
        (1...3).map { sira in
            SlotSatiri(
                sira: sira,
                acik: sira <= d.slotTavani,
                satir: d.slotlar.first { $0.slot == sira && $0.doluMu },
            )
        }
    }

    private func slotKarti(_ s: SlotSatiri, ilkBos: Int?) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // 🔴 ROZET YALNIZ AÇIK SLOTTA BASILIR (2026-09-12).
            //   Kare (`karne/probe/hunt.png`) şunu gösterdi:
            //       BOARD MARK                              EARNED
            //       Opens by finishing a month inside the top 25…
            //   Yani "KAZANILDI" rozeti, bir satır altında "şunu yapınca
            //   AÇILIR" diyen bir slotun üstünde duruyordu. Kart kendisiyle
            //   çelişiyordu.
            //
            //   ⚠ BU DOSYANIN KENDİ YORUMU KUSURU ZATEN TARİF ETMİŞTİ
            //     ("bir bakışta 'bu zaten sende' gibi okunuyordu") ama
            //     düzeltme rozetin KOŞULUNU değil GEREKÇESİNİ değiştirmişti:
            //     etiket "slotun doğası" sayıldı ve kilitli slotta BASILMAYA
            //     DEVAM ETTİ. Yorum mekanizma değildir.
            //
            //   ⇒ Kapalı slotta rozet YOK; altındaki ŞART cümlesi zaten
            //     "kazanımla açılır" diyor — doğa oradan okunur. Çekirdek de
            //     aynı kuralı taşıyor (`seritAnahtari`: EARNED yalnız `acik`).
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Text(HuntMetin.t(slotAdi(s.sira)))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.4)
                    .foregroundStyle(s.acik ? Color.brandCyan : Color.brandMuted)
                Spacer(minLength: normalizeWidth(6))
                if s.acik {
                    Text(HuntMetin.t(s.sira == 1 ? "hunt.slot.open" : "hunt.slot.earned"))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .regular))
                        .foregroundStyle(Color.colorTextDark.opacity(0.45))
                }
            }
            .frame(minHeight: normalizeHeight(44))

            if !s.acik {
                // KAPALI SLOT GİZLENMEZ: şartı yazılı durur. Okunamayan kilit
                // gürültüdür; okunabilen kilit hedeftir.
                Text(slotSarti(s.sira))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.brandMuted)
                    .fixedSize(horizontal: false, vertical: true)
            } else if let hedef = s.satir {
                doluSlot(hedef)
            } else {
                bosSlot(ilkBosMu: s.sira == ilkBos)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
        .accessibilityElement(children: .contain)
    }

    /// DOLU SLOT — işaret ve o işarete olan mesafe.
    private func doluSlot(_ hedef: HuntSatiri) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Text(HuntMetin.t("hunt.card.header"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(0.8)
                .foregroundStyle(Color.colorTextDark.opacity(0.42))

            Text(verbatim: hedef.hedefKodu ?? "")
                .font(.monoOlcekli(normalize(11), relativeTo: .caption, weight: .black))
                .foregroundStyle(Color.colorTextDark)

            // MESAFE: bildirim ANINDAKİ değer. Menzil bunun %10'u ve sunucu
            // ölçer; istemci yeniden hesaplamaz.
            if let m = hedef.ilkMesafe, let sayi = Int64(m) {
                satir("hunt.distance.header", TrueScale.exact(Int(clamping: sayi)) + " P1X")
            }

            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .light)
                vm.birak(slot: hedef.slot)
            } label: {
                Text(HuntMetin.t("hunt.action.unmark"))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.2)
                    .foregroundStyle(Color.brandMuted)
                    .frame(minHeight: normalizeHeight(44))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(HuntMetin.t("hunt.a11y.unmark"))
        }
    }

    /// BOŞ SLOT — ZERO LAW: "kilitli" değil, "işaret yok, koleksiyon açık".
    /// Kapı MAĞAZAYA değil KOLEKSİYONA çıkar: işaret ancak sahip olmadığın
    /// bir şeye konur.
    /// İlk BOŞ ve AÇIK slotun sırası — yönerge yalnız orada yazılır.
    ///
    /// 🔴 NİYE (2026-09-12): iki boş slot, İKİ KEZ aynı paragrafı ve aynı
    ///   kapıyı basıyordu (`karne/probe/hunt.png`): "Open the collection,
    ///   find what you cannot have, and mark it…" — kelimesi kelimesine.
    ///   Yönergenin kapsamı DEFTERDİR, slot değil; slot başına basılınca
    ///   doktrin cümlesi gürültüye döner. Aynı desen bugün KANIT RAFI'nda ve
    ///   KAYIT SALONU'nda da bulundu ⇒ nöbeti var (`yankili_cumle_guard`),
    ///   ama o nöbet TABLOYU ölçer; TEKRARLI ÇİZİMİ ancak kare gösterir.
    private func ilkBosSlotSirasi(_ satirlar: [SlotSatiri]) -> Int? {
        satirlar.first { $0.acik && $0.satir == nil }?.sira
    }

    private func bosSlot(ilkBosMu: Bool) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(5)) {
            Text(HuntMetin.t("hunt.empty.title"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(1.2)
                .foregroundStyle(Color.colorTextDark.opacity(0.62))

            if ilkBosMu {
                Text(HuntMetin.t("hunt.empty.body"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Color.colorTextDark.opacity(0.5))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if ilkBosMu {
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .light)
                router.pushInventory()
            } label: {
                Text(HuntMetin.t("hunt.empty.cta"))
                    .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                    .tracking(1.4)
                    .foregroundStyle(Color.brandCyan)
                    .frame(minHeight: normalizeHeight(44))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Yaslanma

    /// TESLİM NOKTASI NE YAPIYOR — ve ne YAPMIYOR. İkinci cümle birincisi
    /// kadar önemli: "kademe, oran ve sıra kımıldamıyor" demezsek oyuncu
    /// daraltmayı bir düşüş oranı sanır.
    private var yaslanmaBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(HuntMetin.t("hunt.lean.header"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .black))
                .tracking(2.0)
                .foregroundStyle(Color.colorTextDark.opacity(0.72))

            Text(HuntMetin.t("hunt.lean.rule"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)

            // SATILMAZ — bir süs değil bir SINIR.
            Text(HuntMetin.t("hunt.rule.noSale"))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(0.8)
                .foregroundStyle(Color.colorTextDark.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)

            // [K] DOKTRİN DAMGASI.
            Text(HuntMetin.t("hunt.mantra.compass"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(14))
        .cardStyle()
    }

    // MARK: - Yardımcılar

    private func satir(_ etiket: String, _ deger: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(HuntMetin.t(etiket))
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .black))
                .tracking(0.8)
                .foregroundStyle(Color.colorTextDark.opacity(0.42))
            Spacer(minLength: normalizeWidth(6))
            Text(verbatim: deger)
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.72))
        }
    }

    private func slotAdi(_ sira: Int) -> String {
        switch sira {
        case 1:  return "hunt.slot.base"
        case 2:  return "hunt.slot.streak"
        default: return "hunt.slot.board"
        }
    }

    /// Kapalı slotun ŞARTI — eşik sayısı ÇEKİRDEKTEN, cümle tablodan.
    private func slotSarti(_ sira: Int) -> String {
        switch sira {
        case 2:
            return HuntMetin.tf("hunt.slot.streak.opens", AvDefteriAynasi.seriSeviye2Gun)
        default:
            return HuntMetin.tf("hunt.slot.board.opens", AvDefteriAynasi.tahtaEsyaSiraTavani)
        }
    }
}

/// Tek atış varış — `RDLMotion` token'ı ve kademe tavanı dışına çıkmaz.
private struct HuntVaris: ViewModifier {
    let varildi: Bool
    let azHareket: Bool
    let sira: Int

    func body(content: Content) -> some View {
        content
            .opacity(varildi ? 1 : 0)
            .offset(y: azHareket ? 0 : (varildi ? 0 : 6))
            .animation(
                RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(sira))),
                value: varildi)
    }
}
