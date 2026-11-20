//
//  SKP18PiyasaTablosu.swift — P18 `akis` kare 4 «Piyasanın okumaları» (N2 · DENETIM-INIS-IP18 · P18-PLAN §2 kare 4 · §4 S7)
//
//  Kaynak `GET /sefer/:id/onizleme` (`SKTrainAkisOnizlemeDTO.piyasa`): son 7 gün × 3 sembol, her tam pencere ya hükümdür ya
//  KESİK; açılabilir W ve etkin kartın W'si sunucuda gizli (S9). İstemci okuma türetmez: satırlar sunucunun hükmünün SAYIMI.
//  Pilot kare 4 sütunları OKUMA · N · PAY (+ KESİK satırı yalnız varsa, PAY «—») · rozet «n PENCERE · 3 COIN» (`p18.sayac`, n = tam
//  pencere). PAY sunucunun `piyasaPayi` oranı (X132, P16 emsali; istemci oran türetmez) → % (0 ondalık; EN `30%` · TR `%30`).
//  Satır görünüşü P16 kare 4 piyasa tablosuyla aynı rol (`SKP16Karnesi.tabloSatiri`: etiket + iki sayı sütunu, monospace).
//  Okunamazsa (OFFLINE · eski Server) bütün değerler «—» (pilot `live` değilken).
//  Tazeleme: açılışta, sonra her pencere kapanışından 20 sn sonra (kapanış + DUE_MS içinde hüküm gizli); hata → IstekGeriCekilme.
//

import SwiftUI

struct SKP18PiyasaTablosu: View {
    let seferId: String
    let winMs: Int?

    @State private var onizleme: SKTrainAkisOnizlemeDTO?

    var body: some View {
        let dil = AppLocale.paraDili
        let sayim = SKP18PiyasaSayimi(onizleme?.piyasa)
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // #443 (AX1 «MARKET R…»): etiket + sayaç rozeti yan yana sığmazsa rozet alta iner; etiket hiç kesilmez.
            let rozet = SKRozet(metin: sayim.map { AppLocale.plural("sk.train.p18.sayac", SKSayi.sayi(Double($0.tam), hane: 0, dil: dil), $0.tam) } ?? "—",
                                renk: .rdlSoluk, bicim: .cerceve)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: normalizeWidth(8)) {
                    Self.baslik
                    Spacer(minLength: 0)
                    rozet.fixedSize()
                }
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Self.baslik
                    rozet
                }
            }
            satir([AppLocale.t("sk.train.p18.tablo.okuma", value: "READING"), "N", AppLocale.t("sk.train.p16.tablo.pay", value: "SHARE")],
                  renk: [.rdlSoluk, .rdlSoluk, .rdlSoluk], baslik: true)
            ForEach(SKTrainAkisOkuma.allCases, id: \.self) { o in
                let n = sayim?.okuma[o]
                satir([SKP18Sunum.okumaAdi(o), n.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—",
                       SKP18PiyasaSayimi.payMetni(onizleme?.piyasaPayi?.oran(o), dil: dil)],
                      renk: [.rdlMetin, (n ?? 0) > 0 ? .rdlMetin : .rdlSoluk, .rdlSoluk])
            }
            if let k = sayim?.kesik, k > 0 {
                satir([AppLocale.t("sk.train.p18.kesik", value: "BREAK"), SKSayi.sayi(Double(k), hane: 0, dil: dil), "—"],
                      renk: [.rdlVurgu, .rdlMetin, .rdlSoluk])
            }
        }
        .task(id: seferId) { await dongu() }
    }

    /// #443: tablo başlığı doğal eninde (kesilmez; sığmazsa rozet alta iner).
    private static var baslik: some View {
        Text(AppLocale.t("sk.train.p18.defter.piyasa", value: "Market readings"))
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skTekSatir()
            .fixedSize()
    }

    /// P16 kare 4 tablo satırıyla aynı rol: ilk sütun etiket (sola), sayılar sağa dayalı sabit genişlikte, monospace.
    private func satir(_ h: [String], renk: [Color], baslik: Bool = false) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(Array(h.enumerated()), id: \.offset) { i, m in
                Text(verbatim: m)
                    .rdlYazi(baslik || i == 0 ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(renk[i])
                    .skTekSatir()
                    .frame(width: i == 0 ? nil : normalizeWidth(64), alignment: i == 0 ? .leading : .trailing)
                    .frame(maxWidth: i == 0 ? .infinity : nil, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    #if DEBUG
    /// P18 vitrini (`-sk_p18_vitrin`): ağ yerine Server vektörünün satırları (`SKP18VitrinPiyasa`); yalnız DEBUG.
    static var vitrinKaynagi: SKTrainAkisOnizlemeDTO?
    #endif

    /// Açılışta + her pencere kapanışından 20 sn sonra bir kez (P09 rejim önizleme ritmi). Hata → `IstekGeriCekilme` (429 dahil);
    /// kalıcı hata (modül/hesap/bulunamadı/sefer kapalı) → biter. Okunamazsa satırlar «—» (OFFLINE dürüst; eski sayım gösterilmez).
    private func dongu() async {
        #if DEBUG
        if let v = Self.vitrinKaynagi { onizleme = v; return }
        #endif
        guard SKTrainServisi.istenebilir else { return }
        var deneme = 0
        while !Task.isCancelled {
            var bekle: TimeInterval
            do {
                let o = try await SKTrainServisi.ortak.akisOnizleme(seferId: seferId)
                if Task.isCancelled { return }
                onizleme = o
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
                onizleme = nil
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

    /// PAY hücresi: sunucunun 0–1 oranı → % (pilot `pcS(…, 0)`; EN `30%` · TR `%30`). Oran yoksa ya da aralık dışıysa «—».
    /// Tek birim çevirisi burada (P16 `payMetni` emsali); oran istemcide türetilmez.
    static func payMetni(_ v: Double?, dil: SKParaDili) -> String {
        guard let v, v.isFinite, v >= 0, v <= 1 else { return "—" }
        return SKSayi.yuzdeIsaretsiz(v * 100, dil: dil, hane: 0)
    }
}
