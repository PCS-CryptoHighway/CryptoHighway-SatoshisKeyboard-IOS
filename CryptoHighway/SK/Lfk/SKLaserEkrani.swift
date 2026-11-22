//
//  SKLaserEkrani.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LASER — refleks koşusu (I5-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototip `lfa/ReflexGame.tsx` (salt okunur kaynak), telefona dizilmiş:
//    HUD     TIME · SCORE ⓘ lfa.reflex · COMBO ⓘ lfa.combo · NEXT DROP ROLL
//            ⓘ lfa.drops (2×2) · kombo penceresi çubuğu
//    KLAVYE  `SKKlavyeSanati` (karakterimiz klavye) + hedef katmanı: yanan
//            tuşun çanağı `rdlZarar`, ömrü boyunca söner (M0 `.key.target` ·
//            `lfa-fade`); ışın, pop, afiş. Kaplama: hazır · 3-2-1 · sonuç ·
//            "koşu doğrulanamadı" · gönderilemedi.
//    GÜÇLER  ITEM POWERS · ONCE PER RUN ⓘ lfa.powers — koşuya donan 3 yuva
//
//  ═══ DOKUNUŞ ═════════════════════════════════════════════════════════════
//  Koşu sürerken klavyenin üstünde ÇOK PARMAKLI bir dokunuş yüzeyi durur
//  (`SKLaserDokunusYuzeyi`): parmak DEĞDİĞİ an (prototip `pointerdown`),
//  dokunuşun KENDİ zaman damgasıyla. Sanatın kendi `SpatialTapGesture`ı
//  parmak KALKINCA ateşler — refleks oyununda o gecikme oyuncudan çalardı.
//  Tuş flaşı sanatın `disFlas` kanalından (olay çağrılmaz).
//
//  ═══ KARE KADANSI (M4 notu §6 · `surekli_kare_guard` S1) ═════════════════
//  TEK `TimelineView(.animation(paused: !canli))`: yalnız koşu sürerken
//  (45 s) kare çizer; hazır/sonuçta durur. Motor kare başına "şu ana kadar"
//  ilerler; HUD 50 ms'de bir yazılır (prototip). Klavye sanatının kendi
//  zaman kapısı ayrıdır (flaş/ısı/nabız bitince durur).
//
//  ═══ PROTOTİPTE OLUP BURADA OLMAYAN (dürüst, DURUM'da) ═══════════════════
//  · Donanım klavyesi (harf tuşları · Space · 1/2/3): telefonda yok; güçler
//    yuva tuşlarından.
//  · Başlangıç kaplamasının açıklama paragrafı ⓘ `lfa.reflex`te (yerleşim B).
//

import QuartzCore
import SwiftUI
import UIKit

struct SKLaserEkrani: View {
    var vm = SKLfkViewModel.ortak
    /// FOCUS SESSION → (LFK sayfasında sekme; LASER çipinde LSA yolu).
    var odagaGec: (() -> Void)? = nil
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    var body: some View {
        Group {
            switch vm.baglanti {
            case .hazir:
                SKYuzeyKarti(baslik: "LASER", dilAnahtari: "sk.cip.laser", bilgi: "lfa.reflex") {
                    VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                        SKLaserHudSeridi(vm: vm)
                        SKLaserOyunAlani(vm: vm, odagaGec: odagaGec)
                        SKLaserGucler(vm: vm)
                    }
                }
            case .offline, .bilinmiyor:
                SKYuzeyKarti(baslik: "LASER", dilAnahtari: "sk.cip.laser", bilgi: "lfa.reflex") {
                    SKYuzeyDurumu(metin: vm.hesap ? SKM3KokDurumu.hesap.metin : (vm.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin))
                    if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .laser) }   // KARAR 167 (2) · #231
                }
            }
        }
        .onAppear { vm.ac() }
        .onDisappear { vm.kapat() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if gorunur { vm.kapat() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur { vm.ac() }
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            if gorunur { vm.ac() }
        }
    }
}

// MARK: - HUD (prototip 2×2)

private struct SKLaserHudSeridi: View {
    let vm: SKLfkViewModel

    var body: some View {
        let h = vm.hud
        let etki = SKLfk.donanimEtkileri(vm.kosuDonanimi.compactMap(\.cekirdek))
        let kademe = (min(SKLaserSabitleri.enCokZar - 1, h.zar) + 1) * SKLaserSabitleri.dusmeAraligi
        let kalanZar = SKLaserSabitleri.enCokZar - h.zar
        VStack(spacing: normalizeHeight(8)) {
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                hucre(SKLfkMetin.t("laser.hud.time"), bilgi: nil) {
                    Text(verbatim: SKSayi.sayi(max(0, h.kalanMs) / 1_000, hane: 1, dil: AppLocale.paraDili))
                        .rdlYazi(.buyukDeger).monospacedDigit()
                        .foregroundStyle(vm.canli && h.kalanMs < 5_000 ? Color.rdlZarar : Color.rdlVurgu)
                        .skTekSatir()
                }
                hucre(SKLfkMetin.t("laser.hud.score"), bilgi: "lfa.reflex") {
                    Text(verbatim: SKLfkBicim.tam(h.puan, dil: AppLocale.paraDili))
                        .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                }
            }
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                hucre(SKLfkMetin.t("laser.hud.combo"), bilgi: "lfa.combo") {
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(4)) {
                        Text(verbatim: SKSayi.carpan(Double(h.kombo), dil: AppLocale.paraDili))
                            .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                        Text(verbatim: SKSayi.carpan(SKLfk.komboCarpani(Double(h.kombo)), dil: AppLocale.paraDili, hane: 1...1))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                }
                hucre(SKLfkMetin.t("laser.hud.nextDrop"), bilgi: "lfa.drops") {
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Text(verbatim: kalanZar > 0
                             ? SKLfkBicim.f("laser.hud.nextDrop.value", kademe,
                                            Int((SKLfk.dusmeSansi(kombo: Double(kademe), bonusYuzde: etki.dusmeYuzde) * 100).rounded()))
                             : SKLfkMetin.t("laser.hud.nextDrop.done"))
                            .rdlYazi(.satirMetni).bold().monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
                        Text(verbatim: SKLfkMetin.cogul("laser.hud.hits", h.isabet, h.kacan))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                }
            }
            // Kombo penceresi (prototip `h-1.5` çubuk; %30 altında köz).
            GeometryReader { g in
                Capsule().fill(Color.rdlDerinlik)
                    .overlay(alignment: .leading) {
                        Capsule().fill(h.pencere < 0.3 ? Color.rdlZarar : Color.rdlVurgu)
                            .frame(width: g.size.width * h.pencere)
                    }
            }
            .frame(height: normalizeHeight(6))
            .accessibilityHidden(true)
        }
    }

    private func hucre<D: View>(_ etiket: String, bilgi: String?, @ViewBuilder deger: () -> D) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // Etiket satırı ⓘ'li ya da ⓘ'siz AYNI yükseklikte (dört hücre hizalı).
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                if let bilgi { SKBilgiDugmesi(kimlik: bilgi) }
            }
            .frame(height: RDLOlcu.bilgiCapi)
            deger()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - OYUN ALANI (klavye + hedefler + kaplama)

private struct SKLaserOyunAlani: View {
    let vm: SKLfkViewModel
    let odagaGec: (() -> Void)?

    var body: some View {
        ZStack {
            // Kare başına yalnız hedef katmanı yeniden kurulur; klavye sanatı ve
            // dokunuş yüzeyi zaman çizelgesinin DIŞINDA (kendi girdileri değişince).
            ZStack {
                SKKlavyeSanati(kademe: .standard, uyanik: vm.canli, uyanmaAni: nil, koken: nil,
                               basildi: { _, _ in }, isi: vm.isi, nabizAni: vm.nabizAni, disFlas: vm.disFlas)
                TimelineView(.animation(paused: !vm.canli)) { baglam in
                    SKLaserHedefKatmani(vm: vm, an: CACurrentMediaTime())
                        .onChange(of: baglam.date) { _, _ in vm.tik(CACurrentMediaTime()) }
                }
                .allowsHitTesting(false)
                if vm.canli {
                    SKLaserDokunusYuzeyi { nokta, zaman, olcek in
                        let kod = SKKlavyeSanati.tus(nokta: CGPoint(x: nokta.x / olcek, y: nokta.y / olcek))
                        vm.dokun(kod, an: zaman)
                    }
                }
            }
            .offset(x: vm.sarsinti)
            .aspectRatio(SKKlavyeDuzeni.genislik / SKKlavyeDuzeni.yukseklik, contentMode: .fit)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { vm.klavyeCercevesi = $0 }

            if let a = vm.afis {
                Text(verbatim: a.metin)
                    .rdlYazi(.rozet).foregroundStyle(a.renk)
                    .skSatirSarar(dogalEn: true)   // #469: afiş kapsülü küçülmez, sözcük bölünmez (rozet_eksen R1)
                    .rdlTusIcBoslugu(.rozet, 8)
                    .padding(.vertical, normalizeHeight(4))
                    .background(Color.rdlZemin.opacity(0.85), in: Capsule())
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, normalizeHeight(4))
                    .allowsHitTesting(false)
                    .id(a.id)
            }
            if !vm.canli {
                SKLaserKaplama(vm: vm, odagaGec: odagaGec)
            }
        }
    }

}

/// Hedefler, ışınlar ve pop'lar — tek Canvas + en çok altı yazı.
private struct SKLaserHedefKatmani: View {
    let vm: SKLfkViewModel
    let an: CFTimeInterval

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / SKKlavyeDuzeni.genislik
            let t = vm.kosuMs(an)
            ZStack(alignment: .topLeading) {
                Canvas { ctx, _ in
                    guard vm.canli, let m = vm.motor else { return }
                    for h in m.hedefler {
                        guard let k = SKKlavyeDuzeni.tusIndeksi[h.kod] else { continue }
                        let r = CGRect(x: k.x * s, y: k.y * s, width: k.genislik * s, height: k.yukseklik * s)
                            .insetBy(dx: 3 * s, dy: 3 * s)
                        let kapak = Path(roundedRect: r, cornerRadius: 6 * s)
                        ctx.fill(kapak, with: .color(Color.rdlZarar.opacity(0.2)))
                        ctx.stroke(kapak, with: .color(Color.rdlZarar), lineWidth: 2.5 * s)
                        let canak = Path(roundedRect: r.insetBy(dx: 7 * s, dy: 7 * s), cornerRadius: 4 * s)
                        ctx.fill(canak, with: .color(Color.rdlZarar.opacity(Self.sonum((t - h.dogum) / h.omur))))
                    }
                    for i in vm.isinlar {
                        guard let k = SKKlavyeDuzeni.tusIndeksi[i.kod] else { continue }
                        let g = (an - i.an) / SKLfkViewModel.isinSuresi
                        guard g >= 0, g < 1 else { continue }
                        var p = Path()
                        p.move(to: .zero)
                        p.addLine(to: CGPoint(x: k.merkezX * s, y: k.merkezY * s))
                        ctx.stroke(p, with: .color(Color.rdlZarar.opacity(0.85 * (1 - g))),
                                   style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    }
                }
                ForEach(vm.poplar) { p in
                    if let k = SKKlavyeDuzeni.tusIndeksi[p.kod] {
                        let g = min(1, max(0, (an - p.an) / 0.65))
                        Text(verbatim: p.metin)
                            .rdlYazi(.satirMetni).bold().monospacedDigit()
                            .foregroundStyle(p.ton == .kotu ? Color.rdlZarar : Color.rdlVurgu)
                            .fixedSize()
                            .position(x: k.merkezX * s, y: k.merkezY * s - 10 - 34 * g)
                            .opacity(1 - g)
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// `lfa-fade`: 0 → 1, %75'te 0,6, sonda 0,1 (doğrusal).
    static func sonum(_ p: Double) -> Double {
        let x = max(0, min(1, p))
        return x < 0.75 ? 1 - 0.4 * (x / 0.75) : 0.6 - 0.5 * ((x - 0.75) / 0.25)
    }
}

/// Çok parmaklı dokunuş yüzeyi: parmak değdiği an, dokunuşun kendi zaman damgasıyla.
private struct SKLaserDokunusYuzeyi: UIViewRepresentable {
    /// (viewBox'a çevrilecek nokta, `UITouch.timestamp` = `CACurrentMediaTime` saati, ölçek)
    let dokundu: (CGPoint, CFTimeInterval, CGFloat) -> Void

    func makeUIView(context: Context) -> Yuzey {
        let v = Yuzey()
        v.isMultipleTouchEnabled = true
        v.backgroundColor = .clear
        v.isAccessibilityElement = true
        v.accessibilityLabel = SKLfkMetin.t("laser.a11y.keyboard")
        v.accessibilityTraits = .allowsDirectInteraction
        v.dokundu = dokundu
        return v
    }

    func updateUIView(_ v: Yuzey, context: Context) { v.dokundu = dokundu }

    final class Yuzey: UIView {
        var dokundu: ((CGPoint, CFTimeInterval, CGFloat) -> Void)?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            let olcek = bounds.width / SKKlavyeDuzeni.genislik
            guard olcek > 0 else { return }
            for t in touches.sorted(by: { $0.timestamp < $1.timestamp }) {
                dokundu?(t.location(in: self), t.timestamp, olcek)
            }
        }
    }
}

// MARK: - KAPLAMA (hazır · 3-2-1 · sonuç · doğrulanamadı · gönderilemedi)

private struct SKLaserKaplama: View {
    let vm: SKLfkViewModel
    let odagaGec: (() -> Void)?

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            switch vm.faz {
            case .geriSayim(let n):
                Text(verbatim: "\(n)")
                    .rdlYazi(.sonucDegeri).foregroundStyle(Color.rdlVurgu)
                    .id(n)
                    .transition(.scale(scale: 1.8).combined(with: .opacity))
            case .gonderiliyor:
                Text(SKLfkMetin.t("laser.sending"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
            case .sonuc:
                if let r = vm.sonuc { sonuc(r) }
            case .dogrulanamadi:
                Text(SKLfkMetin.t("laser.over")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKYuzeyDurumu(metin: SKLfkMetin.t("laser.void"), renk: .rdlAmber)
                tuslar
            case .gonderilemedi(let h):
                SKYuzeyDurumu(metin: h == .ulasilamadi || h == .hesapGerekli || h == .modulKapali
                                                  ? SKLfkMetin.t("laser.unsent") : h.metin, renk: .rdlAmber)
                if h == .ulasilamadi || h == .hesapGerekli || h == .modulKapali || h == .sinirli {
                    SKAksiyonTusu(etiket: SKLfkMetin.t("laser.resend"), bicim: .birincil,
                                  boy: .esnek(asgariYukseklik: 40)) { vm.gonder() }
                } else {
                    tuslar
                }
            case .hazir, .canli:
                Text(SKLfkMetin.t("laser.idle.title"))
                    .rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                SKAksiyonTusu(etiket: SKLfkMetin.t("laser.start"), bicim: .birincil,
                              boy: .esnek(asgariYukseklik: 40), acik: !vm.mesgul) { vm.baslat() }
                if let u = vm.uyari {
                    SKYuzeyDurumu(metin: u.metin, renk: .rdlAmber)
                }
            }
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin.opacity(0.9), in: RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi))
        .animation(RDLMotion.honest(RDLMotion.reveal), value: vm.faz)
    }

    private func sonuc(_ r: SKLaserSonucuDTO) -> some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(SKLfkMetin.t("laser.over")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: r.grade)
                .rdlYazi(.sonucDegeri)
                .foregroundStyle(r.grade == "C" ? Color.rdlSoluk : Color.rdlVurgu)
                .skTekSatir()
            HStack(spacing: normalizeWidth(4)) {
                Text(verbatim: SKLfkMetin.cogul("laser.result.line", SKLfkBicim.tam(r.points, dil: AppLocale.paraDili), r.maxCombo, r.hits, r.misses + r.wrong, r.points))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                SKBilgiDugmesi(kimlik: "lfa.grade")
            }
            Text(verbatim: altinSatiri(r))
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlVurgu).skTekSatir()
            tuslar
        }
    }

    private var tuslar: some View {
        HStack(spacing: normalizeWidth(8)) {
            SKAksiyonTusu(etiket: SKLfkMetin.t("laser.again"), bicim: .birincil,
                          boy: .esnek(asgariYukseklik: 40), acik: !vm.mesgul) { vm.baslat() }
            if let odagaGec {
                SKAksiyonTusu(etiket: SKLfkMetin.t("laser.toFocus"), bicim: .birincil,
                              boy: .esnek(asgariYukseklik: 40)) { odagaGec() }
            }
        }
    }

    private func altinSatiri(_ r: SKLaserSonucuDTO) -> String {
        let n = r.drops.filter { $0.kind != "none" }.count
        let g = SKLfkBicim.f("laser.result.gold", SKLfkBicim.gold(r.gold, dil: AppLocale.paraDili))
        guard n > 0 else { return g }
        return g + " · " + (n == 1 ? SKLfkMetin.t("laser.result.drop") : SKLfkBicim.f("laser.result.drops", n))
    }
}

// MARK: - ITEM POWERS · ONCE PER RUN

private struct SKLaserGucler: View {
    let vm: SKLfkViewModel

    var body: some View {
        // Koşu sürerken koşuya donan donanım; dışında bugünkü donanım.
        let liste = vm.canli || vm.faz != .hazir ? vm.kosuDonanimi : vm.donanim
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(4)) {
                Text(SKLfkMetin.t("laser.powers")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKBilgiDugmesi(kimlik: "lfa.powers")
            }
            HStack(spacing: normalizeWidth(6)) {
                ForEach(0..<3, id: \.self) { yuva in
                    yuvaTusu(yuva, esya: yuva < liste.count ? liste[yuva] : nil)
                }
            }
        }
    }

    private func yuvaTusu(_ yuva: Int, esya: SKLfkEsyaDTO?) -> some View {
        let harcandi = esya.map { vm.kullanilanGucler.contains($0.id) } ?? false
        let kullanilir = vm.canli && esya != nil && !harcandi
        return Button {
            guard let esya else { return }
            hapticFeedback(style: .light)
            vm.gucAtes(esya)
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(verbatim: "\(yuva + 1) · " + (esya.map(SKLfkBicim.gucAdi) ?? SKLfkMetin.t("laser.power.empty")))
                    .rdlYazi(.dugme).foregroundStyle(Color.rdlVurgu).skTekSatir()
                // Alt satır kapının SEBEBİNİ söyler: harcandı · koşu dışında · boş yuva.
                if let esya, !kullanilir {
                    Text(verbatim: harcandi ? SKLfkMetin.t("laser.power.spent") : SKLfkBicim.esyaAdi(esya))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                } else {
                    Text(verbatim: esya.map(SKLfkBicim.esyaAdi) ?? SKLfkMetin.t("laser.power.emptyHint"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .rdlTusIcBoslugu(.dugme, 6)
            .padding(.vertical, normalizeHeight(6))
            .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(kullanilir ? Color.rdlVurgu.opacity(0.6) : Color.rdlCizgi, lineWidth: 1))
            .opacity(esya == nil || harcandi ? 0.45 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!kullanilir)
        .accessibilityHint(Text(SKLfkMetin.t("laser.power.hint")))
    }
}
