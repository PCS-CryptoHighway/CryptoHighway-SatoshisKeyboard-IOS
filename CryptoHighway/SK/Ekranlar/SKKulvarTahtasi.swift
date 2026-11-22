//
//  SKKulvarTahtasi.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS — kulvar tablosu (tur 18)
//
//  ═══ ANATOMİ (M0 `SKC.frag.boards` · web `Leaderboards.tsx`) ═════════════
//  "cutoff in h:mm:ss" ⓘ craft.cutoff (sunucunun `cutoffAt`ı) · üç grup çip
//  satırı RANKED · KEYS / FUN / NO REWARD (ⓘ craft.lanes · boards.play ·
//  boards.unrewarded) · dönem çipleri (yalnız iki Craft kulvarında, ⓘ
//  boards.periods) · "N RANKED" · satırlar: ♛/#sıra · ad · değer · ödül
//  (zeminde |değer| oranlı çubuk) · ilk 100 dışındaysa altta senin satırın ·
//  katılma ipucu. M0'daki satır klavye ikonu çizilmez: sunucu satırı klavye
//  taşımaz (web de çizmez).
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Satır ve ödül yalnız `GET /sk/boards`tan (`SKKulvarTahtasiServisi`). Boş
//  liste "BOŞ · HENÜZ KAYIT YOK"; bağlantı yoksa OFFLINE. Yenileme: seçim +
//  60 s; tablo gelmezse döngü durur (hata-durur).
//

import SwiftUI

struct SKKulvarTahtasi: View {
    /// Kökün `GET /sk/cutoff/history` cevabında en az bir kayıt var mı (tur 19).
    var sonKayitVar = false
    @State private var servis = SKKulvarTahtasiServisi()
    /// Oyuncunun çip seçimi; `nil` = sunucunun seçtiği ilk kulvar.
    @State private var secim: (kulvar: SKTahtaKulvari, donem: SKTahtaDonemi)?

    var body: some View {
        SKYuzeyKarti(baslik: "BOARDS", dilAnahtari: "sk.cekmece.boards") {
            VStack(alignment: .leading, spacing: normalize(8)) {
                kesimSatiri
                ForEach(SKTahtaGrubu.allCases, id: \.self) { g in grupSatiri(g) }
                if gorunen?.kulvar.donemli == true { donemSatiri }
                Divider().overlay(Color.rdlCizgi)
                govde
            }
        }
        .task(id: secimKimligi) {
            // Hata-durur (`istek_seli_envanter`): tablo gelmezse döngü biter;
            // yeni seçim ya da ekrana dönüş yeniden başlatır.
            while !Task.isCancelled {
                await yukle()
                // 429: bir dakika sonra TEK yeniden sorma; seçim değişirse görev iptal olur, istek atılmaz.
                await SKSinirliYenidenSorma.birKez({ servis.hal == .sinirli }) { await yukle() }
                guard case .tahta = servis.hal else { return }
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    // MARK: - Seçim

    private var secimKimligi: String {
        secim.map { "\($0.kulvar.rawValue)|\($0.donem)" } ?? "sunucu"
    }

    /// Vurgulanan çip: oyuncunun seçimi, yoksa sunucunun döndürdüğü kulvar.
    private var gorunen: (kulvar: SKTahtaKulvari, donem: SKTahtaDonemi)? {
        if let secim { return secim }
        if case .tahta(let d) = servis.hal, let c = SKTahtaKulvari.cozum(sunucu: d.lane) { return c }
        return nil
    }

    private func yukle() async {
        guard let secim else { await servis.yukle(lane: nil); return }
        if let lane = secim.kulvar.sunucu(secim.donem) {
            await servis.yukle(lane: lane)
        } else {
            servis.tabloYok()
        }
    }

    private func sec(_ k: SKTahtaKulvari, _ d: SKTahtaDonemi) {
        secim = (k, k.donemli ? d : .gunluk)
    }

    // MARK: - Üst satırlar

    @ViewBuilder
    private var kesimSatiri: some View {
        HStack(spacing: normalize(6)) {
            if case .tahta(let d) = servis.hal, let kesim = SKZamanYazisi.tarih(d.cutoffAt) {
                HStack(spacing: normalize(4)) {
                    Text(AppLocale.t("sk.terminal.kulvar.kesim", value: "cutoff in"))
                    Text(timerInterval: Date.now...max(Date.now, kesim), countsDown: true)
                        .monospacedDigit()
                }
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlVurgu)
                .skTekSatir()
                SKBilgiDugmesi(kimlik: "craft.cutoff")
            }
            Spacer(minLength: 0)
        }
    }

    private func grupSatiri(_ g: SKTahtaGrubu) -> some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            SKYuzeyEtiketi(metin: g.etiket, bilgi: g.bilgi)
            SKAkisDuzeni(aralik: normalize(6), satirAraligi: normalize(6)) {
                ForEach(SKTahtaKulvari.allCases.filter { $0.grup == g }) { k in
                    SKSecimCipi(metin: k.etiket, secili: gorunen?.kulvar == k) {
                        sec(k, gorunen?.donem ?? .gunluk)
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
        }
    }

    private var donemSatiri: some View {
        HStack(spacing: normalize(6)) {
            SKAkisDuzeni(aralik: normalize(6), satirAraligi: normalize(6)) {
                ForEach(SKTahtaDonemi.allCases, id: \.self) { d in
                    SKSecimCipi(metin: d.etiket, secili: gorunen?.donem == d) {
                        if let k = gorunen?.kulvar { sec(k, d) }
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
            SKBilgiDugmesi(kimlik: "boards.periods")
        }
    }

    // MARK: - Gövde

    /// "N SIRADA" + (web `recordsOpen`) "· WINNER RECORDS OPEN AFTER EACH
    /// CUTOFF" ⓘ boards.records — yalnız son kesim kaydı varken ve iki Craft
    /// kulvarında. İki parça akış düzeninde: 402 pt'de ikinci parça alt
    /// satıra iner, kesilmez.
    @ViewBuilder
    private func siradaSatiri(_ oyuncu: Int, kayitlar: Bool) -> some View {
        if oyuncu > 0 || kayitlar {
            SKAkisDuzeni(aralik: normalize(6), satirAraligi: normalize(4)) {
                if oyuncu > 0 {
                    Text(verbatim: AppLocale.t("sk.boards.sirada", SKSayi.sayi(Double(oyuncu), hane: 0, dil: AppLocale.paraDili)))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
                if kayitlar {
                    HStack(spacing: normalize(6)) {
                        Text(AppLocale.t("sk.kesimKayit.kayitlarAcik", value: "· WINNER RECORDS OPEN AFTER EACH CUTOFF"))
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                        SKBilgiDugmesi(kimlik: "boards.records")
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
            }
        }
    }

    @ViewBuilder
    private var govde: some View {
        if case .tahta(let d) = servis.hal {
            let kulvar = gorunen?.kulvar
            siradaSatiri(d.players, kayitlar: sonKayitVar && kulvar?.donemli == true)
            if d.rows.isEmpty {
                SKYuzeyDurumu(metin: AppLocale.t("sk.m3.durum.bos", value: "EMPTY · NO ENTRIES YET"))
            } else {
                let enBuyuk = max(0.01, d.rows.map { abs($0.score) }.max() ?? 0.01)
                LazyVStack(spacing: normalize(4)) {
                    ForEach(d.rows) { satir in
                        SKKulvarSatiri(satir: satir, kulvar: kulvar, oran: abs(satir.score) / enBuyuk)
                    }
                }
            }
            if let ben = d.me, ben.rank > d.rows.count {
                Divider().overlay(Color.rdlCizgi)
                SKKulvarSatiri(satir: ben, kulvar: kulvar, oran: 0)
            }
            if d.me == nil, let ipucu = kulvar?.katilma {
                SKYuzeyDurumu(metin: ipucu)
            }
        } else if let metin = servis.hal.metin {
            SKYuzeyDurumu(metin: metin)
        }
    }
}

/// Bir tablo satırı: ♛/#sıra · ad · değer · ödül (yalnız sunucunun `reward`ı).
private struct SKKulvarSatiri: View {
    let satir: SKKulvarSatiriDTO
    let kulvar: SKTahtaKulvari?
    let oran: Double

    var body: some View {
        let dil = AppLocale.paraDili
        let renk = kulvar?.renk(satir.score) ?? Color.rdlMetin
        HStack(spacing: normalize(8)) {
            Group {
                if satir.rank == 1 {
                    // Taç: RDL glif kuralı — ham piktograf değil sistem sembolü (Arcade tablosu emsali).
                    Image(systemName: "crown.fill").font(.caption2).foregroundStyle(Color.rdlVurgu).accessibilityHidden(true)
                } else {
                    Text(verbatim: "#\(satir.rank)")
                        .rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            .frame(minWidth: normalize(28), alignment: .leading)
            Text(verbatim: satir.handle)
                .rdlYazi(.satirMetni)
                .fontWeight(satir.you ? .bold : .regular)
                .foregroundStyle(Color.rdlMetin)
                .skTekSatir()
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: normalize(2)) {
                Text(verbatim: kulvar?.deger(satir.score, dil: dil) ?? SKSayi.sayi(satir.score, hane: 2, dil: dil))
                    .rdlYazi(.satirMetni).monospacedDigit()
                    .foregroundStyle(renk)
                    .skTekSatir()
                if let odul = SKTahtaOdulu.metin(satir.reward, dil: dil) {
                    Text(verbatim: odul)
                        .rdlYazi(.rozet).monospacedDigit()
                        .foregroundStyle(Color.rdlVurgu)
                        .skSatirSarar(dogalEn: true)
                }
            }
        }
        .padding(.horizontal, normalize(6))
        .frame(minHeight: 44)
        .background(alignment: .leading) {
            GeometryReader { g in
                renk.opacity(0.10)
                    .frame(width: g.size.width * oran)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
            }
        }
        .overlay {
            if satir.you {
                RoundedRectangle(cornerRadius: normalize(4)).stroke(Color.rdlVurgu, lineWidth: 1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
