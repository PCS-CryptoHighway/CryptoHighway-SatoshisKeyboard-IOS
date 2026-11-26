//
//  SKUyanisZamanlayici.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5h · orkestra denetimi 2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışın vuruş zamanlayıcısı: TEK uyku, TEKDÜZE saat, duraklat/sürdür.
//  Akış (`SKUyanisAkisi`) her vuruşta "N ms sonra şu" işlerini buraya yazar;
//  bu nesne en erken bitiş anına kadar uyur, vadesi gelenleri sırayla koşar.
//
//  ═══ NEDEN BÖYLE (ölçüldü, 2026-09-26) ════════════════════════════════════
//  Eski yazım 50 ms adımlarla nominal süreyi düşürüyordu: her adım kendi
//  uyanış gecikmesini ekliyor, A3 süreleri %7–9 uzuyordu (host ölçümü
//  1800→1940 · 5200→5660 · 8000→8700 ms); `awake`te ~440 MainActor uyanışı/sn
//  ve ⓘ açıkken 20 Hz sonsuz yoklama dönüyordu; vuruş değişince eski
//  zamanlayıcılar iptal edilmiyordu. Burada:
//   · her iş bir BİTİŞ ANI taşır (`ContinuousClock.Instant`) — süre nominal;
//   · tek görev `Task.sleep(until:tolerance:clock:)` ile uyur (tolerans sıfır);
//     saat + uyku `init`e enjekte edilebilir (varsayılan budur; nöbet sahte saat verir);
//   · `duraklat()` anı kaydeder ve uykuyu iptal eder; `surdur()` açık kalınan
//     süreyi HER bitiş anına ekler ve uykuyu yeniden kurar;
//   · `dusur()` bütün işleri ve uykuyu atar (vuruş değişti / uyanış bitti).
//
//  ═══ SAF DEĞİL, AMA ARAYÜZSÜZ ═════════════════════════════════════════════
//  SwiftUI yok, Foundation yok: yalnız `ContinuousClock` ve `Task`. Bu yüzden
//  `tools/numbers/sk_uyanis_zamanlayici_guard.py` bu dosyayı `swiftc` ile
//  derleyip GERÇEK zamanda koşturur: duraklat/sürdür süresi = bitiş anı +
//  açık kalınan süre (ölçülür, iddia edilmez).
//

@MainActor
final class SKUyanisZamanlayici {

    /// Bekleyen bir iş: bitiş anı + iş.
    struct Is {
        var bitis: ContinuousClock.Instant
        let calis: @MainActor () -> Void
    }

    private var bekleyenler: [Is] = []
    private var gorev: Task<Void, Never>?
    /// Duraklatıldığı an; `nil` = akıyor.
    private(set) var duraklamaAni: ContinuousClock.Instant?

    var duraklatildi: Bool { duraklamaAni != nil }
    var bekleyenSayisi: Int { bekleyenler.count }

    /// Saat ve uyku enjekte edilebilir (#523): uygulama varsayılanı kullanır —
    /// `ContinuousClock.now` + `Task.sleep(until:tolerance: .zero, clock: .continuous)`;
    /// nöbet fikstürü sahte saat verip KAÇ uyku, HANGİ bitiş anı istendiğini
    /// duvar saatinden bağımsız, kesin sınar.
    private let simdi: () -> ContinuousClock.Instant
    private let uyu: @MainActor (ContinuousClock.Instant) async -> Void

    init(simdi: @escaping () -> ContinuousClock.Instant = { ContinuousClock.now },
         uyu: @escaping @MainActor (ContinuousClock.Instant) async -> Void = { an in
             try? await Task.sleep(until: an, tolerance: .zero, clock: .continuous)
         }) {
        self.simdi = simdi
        self.uyu = uyu
    }

    /// `ms` sonra `calis`. Duraklatılmışken de yazılabilir: bitiş anı şimdiden
    /// hesaplanır, sürdürülünce öteki işler gibi açık kalınan süre kadar ötelenir.
    func sonra(ms: Int, _ calis: @escaping @MainActor () -> Void) {
        bekleyenler.append(Is(bitis: simdi() + .milliseconds(ms), calis: calis))
        if duraklamaAni == nil { kur() }
    }

    /// Saati durdur (ⓘ açıldı). İkinci çağrı no-op.
    func duraklat() {
        guard duraklamaAni == nil else { return }
        duraklamaAni = simdi()
        gorev?.cancel()
        gorev = nil
    }

    /// Saati sürdür (ⓘ kapandı): açık kalınan süre her bitiş anına eklenir.
    /// Dönen değer eklenen süre (günlük için); duraklatılmamışsa `.zero`.
    @discardableResult
    func surdur() -> Duration {
        guard let d = duraklamaAni else { return .zero }
        let gecen = d.duration(to: simdi())
        for i in bekleyenler.indices { bekleyenler[i].bitis += gecen }
        duraklamaAni = nil
        kur()
        return gecen
    }

    /// Bütün işler ve uyku düşer (vuruş değişti ya da uyanış bitti).
    func dusur() {
        bekleyenler.removeAll()
        gorev?.cancel()
        gorev = nil
    }

    // MARK: - Tek uyku

    private func kur() {
        gorev?.cancel()
        guard let ilk = bekleyenler.map(\.bitis).min() else { gorev = nil; return }
        let uyu = self.uyu
        gorev = Task { @MainActor [weak self] in
            await uyu(ilk)
            guard !Task.isCancelled, let self, self.duraklamaAni == nil else { return }
            self.vadesiGelenleriKostur()
        }
    }

    private func vadesiGelenleriKostur() {
        let simdi = self.simdi()
        // Teker teker, bitiş sırasıyla: bir iş `dusur()` çağırırsa (vuruş değişti)
        // liste boşalır ve döngü biter — bayat iş yeni vuruşa taşınmaz.
        while let ix = bekleyenler.indices.min(by: { bekleyenler[$0].bitis < bekleyenler[$1].bitis }),
              bekleyenler[ix].bitis <= simdi {
            let b = bekleyenler.remove(at: ix)
            b.calis()
        }
        kur()
    }
}
