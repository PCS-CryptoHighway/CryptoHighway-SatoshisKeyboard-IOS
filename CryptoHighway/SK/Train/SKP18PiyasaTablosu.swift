//
//  SKP18PiyasaTablosu.swift — P18 `akis` kare 4 «Piyasanın okumaları» (N2 · DENETIM-INIS-IP18 · P18-PLAN §2 kare 4 · §4 S7)
//
//  Kaynak `GET /sefer/:id/onizleme` (`SKTrainAkisOnizlemeDTO.piyasa`): son 7 gün × 3 sembol, her tam pencere ya hükümdür ya
//  KESİK; açılabilir W ve etkin kartın W'si sunucuda gizli (S9). İstemci okuma türetmez: satırlar sunucunun hükmünün SAYIMI.
//  Pilot kare 4 sütunları OKUMA · N (+ KESİK satırı yalnız varsa) · rozet «n PENCERE · 3 COIN» (`p18.sayac`, n = tam pencere).
//  Pilotun PAY sütunu bilerek yok: oran sunucunun alanı olmalı (P16 `piyasaPayi` emsali; istemci sayı türetmez) — DURUM'da açık.
//  Okunamazsa (OFFLINE · eski Server) bütün değerler «—» (pilot `live` değilken).
//  Tazeleme: açılışta, sonra her pencere kapanışından 20 sn sonra (kapanış + DUE_MS içinde hüküm gizli); hata → IstekGeriCekilme.
//

import SwiftUI

struct SKP18PiyasaTablosu: View {
    let seferId: String
    let winMs: Int?

    @State private var piyasa: [SKTrainAkisHukumSatiri]?

    var body: some View {
        let dil = AppLocale.paraDili
        let sayim = SKP18PiyasaSayimi(piyasa)
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p18.defter.piyasa", value: "Market readings"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: sayim.map { AppLocale.plural("sk.train.p18.sayac", SKSayi.sayi(Double($0.tam), hane: 0, dil: dil), $0.tam) } ?? "—",
                        renk: .rdlSoluk, bicim: .cerceve)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.tablo.okuma", value: "READING"), deger: "N",
                             degerRengi: .rdlSoluk) { EmptyView() }
            ForEach(SKTrainAkisOkuma.allCases, id: \.self) { o in
                let n = sayim?.okuma[o]
                SKKotasyonSatiri(etiket: SKP18Sunum.okumaAdi(o), deger: n.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—",
                                 degerRengi: (n ?? 0) > 0 ? .rdlMetin : .rdlSoluk) { EmptyView() }
            }
            if let k = sayim?.kesik, k > 0 {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p18.kesik", value: "BREAK"), deger: SKSayi.sayi(Double(k), hane: 0, dil: dil),
                                 degerRengi: .rdlVurgu) { EmptyView() }
            }
        }
        .task(id: seferId) { await dongu() }
    }

    #if DEBUG
    /// P18 vitrini (`-sk_p18_vitrin`): ağ yerine Server vektörünün satırları (`SKP18VitrinPiyasa`); yalnız DEBUG.
    static var vitrinKaynagi: SKTrainAkisOnizlemeDTO?
    #endif

    /// Açılışta + her pencere kapanışından 20 sn sonra bir kez (P09 rejim önizleme ritmi). Hata → `IstekGeriCekilme` (429 dahil);
    /// kalıcı hata (modül/hesap/bulunamadı/sefer kapalı) → biter. Okunamazsa satırlar «—» (OFFLINE dürüst; eski sayım gösterilmez).
    private func dongu() async {
        #if DEBUG
        if let v = Self.vitrinKaynagi { piyasa = v.piyasa; return }
        #endif
        guard SKTrainServisi.istenebilir else { return }
        var deneme = 0
        while !Task.isCancelled {
            var bekle: TimeInterval
            do {
                let o = try await SKTrainServisi.ortak.akisOnizleme(seferId: seferId)
                if Task.isCancelled { return }
                piyasa = o.piyasa
                deneme = 0
                guard let winMs, winMs > 0 else { return }
                let simdi = Int(SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000)
                let sonraki = SKP18Kapi.pencereBasi(simdiMs: simdi, winMs: winMs) + winMs + 20_000
                bekle = max(5, Double(sonraki - simdi) / 1000)
            } catch {
                if Task.isCancelled { return }
                let h = SKTrainHatasi.sinifla(error)
                switch h {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                default: break
                }
                piyasa = nil
                deneme += 1
                bekle = IstekGeriCekilme.gecikme(deneme: deneme, sinirli: h == .sinirli, rastgele: Double.random(in: 0...1))
            }
            try? await Task.sleep(for: .seconds(bekle))
        }
    }
}

/// Sunucunun hüküm satırlarının sayımı (sayı türetmez: yalnız sayar). `nil` satır listesi → `nil` («—»).
struct SKP18PiyasaSayimi: Equatable {
    let okuma: [SKTrainAkisOkuma: Int]
    let kesik: Int
    let tam: Int

    init?(_ satirlar: [SKTrainAkisHukumSatiri]?) {
        guard let satirlar else { return nil }
        var o: [SKTrainAkisOkuma: Int] = [:]
        var k = 0
        for s in satirlar {
            switch s {
            case .hukum(let h) where h.okuma != .bilinmeyen: o[h.okuma, default: 0] += 1
            case .hukum: continue
            case .kesik: k += 1
            }
        }
        okuma = Dictionary(uniqueKeysWithValues: SKTrainAkisOkuma.allCases.map { ($0, o[$0] ?? 0) })
        kesik = k
        tam = o.values.reduce(0, +)
    }
}
