//
//  SKAksiyonTusu.swift
//  CryptoHighway · Satoshi's Keyboard · tek aksiyon tuşu (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK kabuğunun BÜTÜN büyük tuşları bu bileşendir: LONG · SHORT · CLOSE
//  (terminal), uyanışın LONG/SHORT'u, arcade'in UP/DOWN'u ve "Open the
//  terminal". Mimari notu §2 + §9 D7: *"üç özel kopya (`SKTerminalTusu`,
//  `SKStrikeTusu`, `SKArcadeTarafTusu`) bu bileşene indirgenir; mevcut
//  kareler aynen."* İndirgeme ölçüldü: öncesi/sonrası kareler piksel-diff
//  (DURUM › M1-D › I-a).
//
//  ═══ İKİ BİÇİM, İKİ KARAR ROLÜ, YENİ ROL YOK (plan §0.3 rol kuralları) ═══
//  · `.tus`      → **Aksiyon tuşu** rolü: 700 · 15 · 0,20 em · büyük harf ·
//                  köşe 8 · `rdlGirdi` zemin · tarafın renginde 2 pt çerçeve
//                  · katı gölge `rdlTusGolgesi` (düz ofset dikdörtgen,
//                  `.shadow` DEĞİL — sıcak yolda gölge yok, not §6).
//  · `.birincil` → **Birincil düğme** rolü: 700 · 12 · 0,15 em · büyük harf ·
//                  köşe 6 · `rdlVurgu` dolu · `rdlVurguUstu` yazı · 44 pt.
//  Punto, aralık, kasa ROLDEN gelir (`RDLYaziRolu`); burada sayı yok.
//  İç boşluk da tek yerden: `rdlTusIcBoslugu` (09-29 · KAPAT'ın "K"si
//  `.fixedSize` altında çerçeveye değiyordu; `tus_ic_boslugu_guard`).
//
//  ═══ BASIŞ = AKSİYON (not §2.6) ═══════════════════════════════════════════
//  Prototip 52 dosyada `pointerdown` dinler: tuş parmak DEĞDİĞİ an ateşler,
//  kalktığı an değil. Burada `ButtonStyle`ın `isPressed`i `true` olduğu an
//  eylem koşar ve `FrameRatePump.iste(0.45)` ile ilk kare 120 Hz'de çizilir.
//  Bileşen bir `Button`dur (`tap_jesti_guard` mandalı oynamaz; VoiceOver'a
//  düğme görünür). VoiceOver'ın çift dokunuşu `isPressed` üretmez, `action`
//  üretir: `SKBasisMandali` o yolu da ateşler ama bir dokunuşu İKİ kez
//  ateşlemez — iki kaynaktan hangisi ÖNCE gelirse o ateşler, öteki yutulur
//  (`SKBasisKarari`). ⚠ 543-T8 (2026-10-31, ölçüldü): hızlı dokunuşta SwiftUI
//  `action`ı `isPressed` değişiminden ÖNCE verir; eski mandal yalnız «basış
//  önce» sırasını yutuyordu → START iki kez itti (yol `[P01, P01]`), iki
//  oynatıcının iki nabzı `AmbientGate` assert'ini düşürdü.
//
//  ═══ KAPALI TUŞ ═══════════════════════════════════════════════════════════
//  `acik == false` → tuş %40 opak ve basılmaz (M0 `aria-disabled`, uyanış
//  C4c). `secili` (arcade: girilen taraf) kapalıyken de tam opak kalır ve
//  vurgu zemini alır. `compositingGroup` ölçüldü (M1-C4c): tek katman
//  olmadan %40 her katmana ayrı iniyor ve gölge tuşun İÇİNDEN görünüyordu.
//

import SwiftUI

// MARK: - Biçim

/// Tuşun biçimi — iki KARAR rolünden biri.
enum SKAksiyonTusuBicimi: Equatable {
    /// Aksiyon tuşu rolü. `golge`: katı gölgenin dikey ofseti (pt, normalize edilir).
    case tus(golge: CGFloat)
    /// Birincil düğme rolü ("Open the terminal").
    case birincil
}

/// Tuşun ikonu ve ikonun yeri.
enum SKAksiyonTusuIkonu: Equatable {
    /// Yazının ÜSTÜNDE, `.title3` kalın (uyanış LONG/SHORT: `arrow.up`).
    case ustte(String)
    /// Yazının YANINDA, `.caption` kalın (arcade UP/DOWN: `arrowtriangle.up.fill`).
    case yanda(String)
}

/// Tuşun boyu.
enum SKAksiyonTusuBoyu: Equatable {
    /// Sabit kutu (uyanış strike tuşu 144×96, prototip `h-24 w-36`).
    case sabit(genislik: CGFloat, yukseklik: CGFloat)
    /// Satırı doldurur, en az bu kadar yüksek (arcade 72, terminal emir paneli).
    case esnek(asgariYukseklik: CGFloat)
}

// MARK: - Tuş

struct SKAksiyonTusu: View {
    /// Görünen yazı — çağıran yerelleştirir; kasa ROLDEN gelir.
    let etiket: String
    var ikon: SKAksiyonTusuIkonu? = nil
    /// Alt satır (`.etiket` rolü, soluk): "price goes up", "×1.94".
    var altYazi: String? = nil
    /// Tarafın rengi: yazı + çerçeve (`rdlVeri` yukarı · `rdlZarar` aşağı · `rdlVurgu`).
    var renk: Color = .rdlVurgu
    var bicim: SKAksiyonTusuBicimi = .tus(golge: 6)
    var boy: SKAksiyonTusuBoyu = .esnek(asgariYukseklik: 72)
    var acik = true
    var secili = false
    /// Basış haptiği (`.medium`). Kendi ses/haptik profili olan çağıran kapatır — Train karar tuşu
    /// (Blok 535-a rol 4: tek profil oynatıcının `action`·`.light`'ı; bileşen ikinci haptik basmaz).
    var basisHaptigi = true
    /// Basışta koşar (parmak değdiği an). `SKBasisMandali` çift ateşi yutar.
    let basildi: () -> Void

    @State private var mandal = SKBasisMandali()

    var body: some View {
        Button {
            mandal.eylemden(basildi, haptik: basisHaptigi)
        } label: {
            switch bicim {
            case .tus(let golge): tusGovdesi(golge: golge)
            case .birincil: birincilGovde
            }
        }
        .buttonStyle(SKBasisStili(mandal: mandal, haptik: basisHaptigi, basildi: basildi))
        .disabled(!acik && !secili)
        .compositingGroup()
        .opacity(acik || secili ? 1 : 0.4)
    }

    // ── Aksiyon tuşu rolü ────────────────────────────────────────────────

    private func tusGovdesi(golge: CGFloat) -> some View {
        let kose = RoundedRectangle(cornerRadius: normalize(8))
        return VStack(spacing: normalize(4)) {
            switch ikon {
            case .ustte(let ad):
                Image(systemName: ad)
                    .font(.title3.weight(.bold))
                yazi
            case .yanda(let ad):
                HStack(spacing: normalize(6)) {
                    Image(systemName: ad)
                        .font(.caption.weight(.bold))
                    yazi
                }
            case nil:
                yazi
            }
            if let altYazi {
                // Alt yazı çarpan taşır ("1,47x if it wins"): `.etiket` kasası
                // x'i büyütmesin — tek yol `RDLCarpanliMetin` (KARAR 62 b).
                RDLCarpanliMetin(altYazi)
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
        .foregroundStyle(renk)
        .rdlTusIcBoslugu(.tus)
        .modifier(SKAksiyonTusuBoyuModifier(boy: boy))
        .background(secili ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
        .overlay(kose.stroke(renk, lineWidth: 2))
        .background(Color.rdlTusGolgesi.clipShape(kose).offset(y: normalize(golge)))
        .contentShape(kose)
    }

    private var yazi: some View {
        Text(verbatim: etiket)
            .rdlYazi(.tus)
            .skTekSatir()
    }

    // ── Birincil düğme rolü ──────────────────────────────────────────────

    private var birincilGovde: some View {
        Text(verbatim: etiket)
            .rdlYazi(.dugme)
            .skTekSatir()
            .foregroundStyle(Color.rdlVurguUstu)
            .rdlTusIcBoslugu(.dugme, 20)
            .frame(minHeight: 44)
            .background(Color.rdlVurgu, in: RoundedRectangle(cornerRadius: normalize(6)))
            .contentShape(Rectangle())
    }
}

private struct SKAksiyonTusuBoyuModifier: ViewModifier {
    let boy: SKAksiyonTusuBoyu

    func body(content: Content) -> some View {
        switch boy {
        case .sabit(let g, let y):
            content.frame(width: normalize(g), height: normalize(y))
        case .esnek(let asgari):
            content.frame(maxWidth: .infinity, minHeight: normalize(asgari))
        }
    }
}

// MARK: - Basış mandalı

/// Bir dokunuş = bir ateş, iki kaynağın SIRASINDAN BAĞIMSIZ. Saf karar (yalnız
/// Foundation; `sk_ortak_roller_543_guard` B yasası swiftc ile koşturur):
/// bir kaynak (`basis` = `isPressed`, `eylem` = `Button` action) ateşleyince
/// ÖTEKİ kaynağın `esik` içindeki ilk gelişi aynı dokunuştur ve yutulur. Aynı
/// kaynağın tekrarı yeni dokunuştur (iki hızlı dokunuş iki ateş). Yalnız
/// `eylem` gelen yol (VoiceOver, donanım klavyesi) her zaman ateşler; parmak
/// dışarı kayıp `eylem` gelmediyse eşik dolunca bekleyen eşleşme düşer.
/// ⚠ 543-T8 d1 (Fable K1, ölçüldü `karne/543/t8-d1-uzun-basis-iz.txt`): `action`
/// parmak KALKINCA gelir ve `isPressed` → false bildiriminden ÖNCE (1,5 sn basış:
/// basis 0 · eylem 1,366 · birak 1,370). Uzun basışta basışın damgası eskiydi ve
/// action ikinci ateş oluyordu (LONG/SHORT ikinci pozisyon). Kural: basış TUTULURKEN
/// gelen action süreden bağımsız aynı dokunuştur (`basili`); bırakış da bekleyen
/// basışın damgasını tazeler (action bırakıştan SONRA gelirse eşik bırakıştan sayılır).
struct SKBasisKarari {
    enum Kaynak: Equatable { case basis, eylem }

    /// Aynı dokunuşun iki kaynağı arasındaki en uzun ölçülen boşluk: simülatörde
    /// 11 ms, yük 800'deyken sıfırlama görevi 200 ms gecikti. 0,6 sn içinde iki
    /// AYRI dokunuşun iki AYRI kaynaktan gelmesi yoktur (her dokunuş ikisini birden üretir).
    static let esik: Double = 0.6

    private var bekleyen: (kaynak: Kaynak, an: Double)?
    /// Parmak tuşta (`isPressed` true geldi, false henüz gelmedi).
    private var basili = false

    /// `true` → eylem koşar; `false` → aynı dokunuşun ikinci kaynağı, yutulur.
    mutating func gecer(_ kaynak: Kaynak, simdi: Double) -> Bool {
        if kaynak == .basis { basili = true }
        if let b = bekleyen, b.kaynak == .basis, kaynak == .eylem, basili {
            bekleyen = nil
            return false
        }
        if let b = bekleyen, b.kaynak != kaynak, simdi - b.an < Self.esik {
            bekleyen = nil
            return false
        }
        bekleyen = (kaynak, simdi)
        return true
    }

    /// Parmak kalktı (`isPressed` → false): bekleyen basış varsa eşleşme penceresi bırakıştan başlar.
    mutating func birakildi(simdi: Double) {
        basili = false
        if let b = bekleyen, b.kaynak == .basis { bekleyen = (.basis, simdi) }
    }
}

/// `SKBasisKarari`nın sahibi: haptik + 120 Hz pompası + eylem. `@State`te durur;
/// görünüm yeniden kurulsa da karar kalır.
@MainActor
final class SKBasisMandali {
    private var karar = SKBasisKarari()

    func basistan(_ eylem: () -> Void, haptik: Bool = true) {
        guard karar.gecer(.basis, simdi: CACurrentMediaTime()) else { return }
        FrameRatePump.iste(0.45)
        if haptik { SFXManager.shared.haptic(.medium) }
        eylem()
    }

    func birakildi() {
        karar.birakildi(simdi: CACurrentMediaTime())
    }

    func eylemden(_ eylem: () -> Void, haptik: Bool = true) {
        guard karar.gecer(.eylem, simdi: CACurrentMediaTime()) else { return }
        FrameRatePump.iste(0.45)
        if haptik { SFXManager.shared.haptic(.medium) }
        eylem()
    }
}

/// Etiketi olduğu gibi çizer (görsel dekor yok — kareler `.plain` ile aynı);
/// yalnız basışı dinler.
private struct SKBasisStili: ButtonStyle {
    let mandal: SKBasisMandali
    let haptik: Bool
    let basildi: () -> Void

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, basili in
                if basili { mandal.basistan(basildi, haptik: haptik) } else { mandal.birakildi() }
            }
    }
}
