//
//  SKKapatOnaySayfasi.swift
//  CryptoHighway
//
//  Onay 294 · 3.a — «hepsini kapat» onay sayfasının TEK gövdesi. Önceden `CryptoView.realizeSheet` idi (Pro ›
//  ACTION · TÜMÜNÜ KAPAT); Piyasa'nın «Tümünü Kapat» tuşu da aynı geri alınamaz eylemi tek dokunuşla yapıyordu
//  (D4 «Irreversible actions. Talk to human.»). Gövde buraya taşındı; sözler, sayı, uPnL ve onay EYLEMİ çağırandan
//  gelir. Baytlar, hata bandı, `isClosingAllPositions` kapısı ve sunum (`.medium`) çağıranda AYNEN: Pro kendi
//  anahtarlarını ve `realTimeVM` değerlerini geçirir (piksel aynı).
//

import SwiftUI

struct SKKapatOnaySayfasi: View {
    /// Başlık (Pro: `terminal.realizeAll`).
    let baslik: String
    /// Sayı satırının adı (Pro: `terminal.openPositions`).
    let sayiAdi: String
    /// Kapanacak pozisyon sayısı; `nil` = liste henüz tam değil → «—» ve onay kapalı.
    let sayi: Int?
    /// Gövde cümlesi (çağıran `AppLocale.plural(` ile kurar); `nil` iken basılmaz.
    let govde: String?
    /// Kapanışta ödenecek uPnL (P1X); `pnlBilinen` false ise «—» soluk.
    let pnl: Decimal
    let pnlBilinen: Bool
    /// uPnL'nin fiyat anı (X165 K3 yaş kapısı); `nil` ise yaş basılmaz.
    let pnlAn: TimeInterval?
    /// Onay düğmesi sözü ve sürerken sözü (Pro: `etiket.realizeAllConfirm` · `etiket.realizing`).
    let onayMetni: String
    let suruyorMetni: String
    /// `positionsVM.isClosingAllPositions` — sürerken düğme kapalı.
    let isClosingAll: Bool
    /// `positionsVM.closeAllPositionsError != nil` — dürüst hüküm bandı.
    let hataVar: Bool
    /// Onay eylemi (çağıranın bugünkü kapatma gövdesi).
    let onayla: () -> Void

    /// Sayım tamam ve kapatılacak en az bir pozisyon var (liste yüklenince kendiliğinden açılır).
    private var sayimReady: Bool { (sayi ?? 0) > 0 }

    var body: some View {
        let pnl = self.pnl
        // X358 tur 13 § 5: renk GÖSTERİLEN (cent'e yuvarlanmış) tutarın yönünden — küçük zarar «$0.00» olunca nötr
        // (eskiden ham `pnl >= 0` / `pnl == 0`: «$0.00» zarar kırmızısında). Metinle aynı kapı (`SKSanalDolar.yon`).
        let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)
        // X352: Server toplamı henüz gelmediyse «—» soluk (uPnL çubuğuyla aynı kapı).
        let bilinen = pnlBilinen
        let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)
        // dalga-8 (h.34 + KARAR 52): realize edilecek PnL P1X'tir → sanal $ (÷100).
        // Kâr "+$12.34", zarar "-$12.34" (eskiden eksi düşüyor, yalnız renk söylüyordu).
        let pnlString = !bilinen ? "—"
            : (pnl > 0 ? P1XSymbol.isaretliDolar(NSDecimalNumber(decimal: pnl).doubleValue, dil: AppLocale.paraDili)
                       : P1XSymbol.dolar(pnl, dil: AppLocale.paraDili))

        // X416 (TF 2017 son tarama 3 ✗4): `.medium` sayfada AX1'de yığın sayfadan uzun → SwiftUI açıklama satırını tek
        // satıra sıkıştırıp kesiyordu («…güncel fiyatlard...»). Emsal `ItemStageView.bottomPanel`: sığıyorsa yığın AYNEN
        // (L'de piksel aynı), sığmıyorsa aynı yığın kaydırma kabında — satır tam sarar, sayfa kayar; söz baytı aynı.
        let yigin = VStack(spacing: normalizeHeight(20)) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: normalize(60)))
                .foregroundStyle(pnlColor)
                .padding(.top, normalizeHeight(8))

            Text(baslik)
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            // X411 (TF 2017 son tarama ✗5, rol kuralı plan § 0.3): tablonun iki satırı AYNI rol — ad `.satirMetni`,
            // değer `.buyukDeger` (kart içindeki sayı). Önce iki değer ayrı ayrı yazılmıştı ve yalnız uPnL'de
            // `minimumScaleFactor(0.7)` vardı: yaş katmanının (`skPnlYasi`) içinde küçülüp adetten küçük çiziliyordu
            // (`son-tarama-85860e80/tr/w3-x403-tumunu-sayfa-2b.png`). Hücreler tek yerden (`kapatTabloAdi` ·
            // `kapatTabloDegeri`), satır önce değere yer verir (`layoutPriority`); küçültme yok — iki değer hep aynı boyda.
            VStack(spacing: normalizeHeight(12)) {
                HStack {
                    Text(sayiAdi)
                        .kapatTabloAdi()
                    Spacer()
                    Text(verbatim: sayi.map { "\($0)" } ?? "—")
                        .kapatTabloDegeri(renk: Color.rdlMetin)
                        .layoutPriority(1)
                }

                Divider().background(Color.rdlMetin.opacity(0.1))

                HStack {
                    Text("uPNL")
                        .kapatTabloAdi()
                    Spacer()
                    Text(pnlString)
                        .kapatTabloDegeri(renk: pnlColor)
                        // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                        .skPnlYasi(an: pnlAn, hiza: .trailing)
                        .layoutPriority(1)
                }
            }
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap_zemini numune ②)
            //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
            //    diye ELLE yazılmış hâli. Pro kökünde bu dört kez tekrarlanıyordu
            //    ve kanonik kabuk çağrısı SIFIRDI: yani kanona eklenen dövülmüş
            //    bizote bu sayfaya HİÇ ulaşmıyordu (ekipman sayfasıyla aynı kusur,
            //    hüküm 21.222). Kopyalamak benimsemek değildir.
            .padding(normalizeWidth(16))
            .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
            .padding(.horizontal, normalizeWidth(24))

            if let govde {
                Text(govde)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(32))
            }

            // İŞLEV — closeAllPositionsError SIFIR observer'dı: fail'de sheet
            // açık kalıp buton sessizce geri aktifleşiyordu. Dürüst hüküm bandı;
            // "Nothing was closed" = server-authoritative gerçek. Tek atış haptic.
            if hataVar {
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("pro.closeAll.heldTitle"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                    Text(AppLocale.t("pro.closeAll.heldBody"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.rdlZararCH.opacity(0.08))
                        .stroke(Color.rdlZararCH.opacity(0.25), lineWidth: 0.5)
                )
                .padding(.horizontal, normalizeWidth(32))
                .onAppear { HapticManager.fire(.warning) }
            }

            CustomButton(
                title: isClosingAll ? suruyorMetni : onayMetni,
                bgColor: pnlColor,
                textColor: .white,
                cornerRadius: 12
            ) {
                onayla()
            }
            // Ş1 (Onay 295 § 5): liste tam değilken (`sayi == nil` → «—») sayılmamış pozisyon kapatılmaz; Ş2: 0 pozisyonla
            // onay yok. Kapı sayfanın kendi satırında konuşur (sayı «—» / 0 hemen üstte basılı).
            .disabled(isClosingAll || !sayimReady)
            .padding(.horizontal, normalizeWidth(32))

            Spacer()
        }
        .padding(.top, normalizeHeight(24))

        return ViewThatFits(in: .vertical) {
            yigin
            ScrollView(showsIndicators: false) { yigin }
        }
    }
}

private extension View {
    /// X411 — kapat sayfası tablosunun satır adı: tek rol (`.satirMetni`, soluk).
    func kapatTabloAdi() -> some View {
        self
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlSoluk)
    }

    /// X411 — tablonun değeri: tek rol (`.buyukDeger`), tek satır, küçültme YOK (rol kuralı: iki değer aynı boy).
    func kapatTabloDegeri(renk: Color) -> some View {
        self
            .rdlYazi(.buyukDeger)
            .foregroundStyle(renk)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }
}

extension View {
    /// Onay 294 · 3.a — «hepsini kapat» sayfasının sunumu (Pro ve Piyasa aynı): yarım yükseklik, tutamak, doktrin zemini.
    func skKapatSayfaSunumu() -> some View {
        self
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
    }
}
