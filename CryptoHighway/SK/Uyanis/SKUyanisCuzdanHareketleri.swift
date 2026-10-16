//
//  SKUyanisCuzdanHareketleri.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı — cüzdan sheet'inin ACTIVITY bölümü
//  (iOS Blok 363 · DERSLER KARAR 115 S3; Server Blok 361 · web Blok 362)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  M0 `frag.wallet` › ACTIVITY kartı: etiket + ⓘ `wallet.activity`, altında
//  defterin son 30 para satırı (`GET /sk/wallet` `activity[]`, en yenisi
//  üstte). Her satır: kaynağın adı (sol) · ne değişti (sağ, işaretli) · ne
//  zaman (UTC). Web `Wallet.tsx` `ActivityRow` ile aynı anatomi.
//
//  ═══ ÜÇ HÂL, HEPSİ GERÇEK ═════════════════════════════════════════════════
//  · liste      — Server `activity` geldi ve dolu.
//  · boş        — Server `activity` geldi, 0 satır (`uyanis.cuzdan.hareket.bos`,
//                 web `activity.emptyServer` ile aynı söz).
//  · OFFLINE    — servis okunamadı YA DA eski Server `activity` göndermiyor
//                 (`SKM3KokDurumu.offline.metin`); hesap hâli kartın sebep
//                 satırıyla aynı (sk_kapali_offline kalıbı). 404 (modül bayrağı
//                 kapalı) ürünün bayrak-kapalı sözü `SKM3KokDurumu.kapali.metin`:
//                 aynı bayrak hareketleri de kapatır (orkestra KARARI onay 69 D-2;
//                 bağlama kartı kendi «Hesap bağlama…» sözünü korur). Satır uydurulmaz.
//
//  ═══ ETİKET = KAYNAĞIN ADI (KARAR 115 §4.3) ═══════════════════════════════
//  `uyanis.cuzdan.hareket.<KIND>` — EN/TR tablosu web 362 `account.json`
//  `activity.kind.*` ile aynı söz; bilinmeyen tür "Game activity"
//  (`…hareket.diger`). Tür listesi EN kanonik gövdede (`SKUyanisMetin.enYedek`);
//  nöbet `cuzdan_gecmisi_363_guard` Server enum'uyla tam bölümlemeyi ölçer.
//  Roller: etiket (`.etiket`, soluk, tek satır) · satır metni (`.satirMetni`) ·
//  zaman (`.etiket`) · boş hâl dört parça (`emptyState`) — plan §0.3 rol
//  kuralları; yeni stil yok.
//

import SwiftUI

struct SKUyanisCuzdanHareketleri: View {
    @Environment(\.skBilgiAc) private var bilgiAc

    var body: some View {
        let servis = SKCuzdanServisi.ortak
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(spacing: normalize(6)) {
                Text(SKUyanisMetin.t("uyanis.cuzdan.hareketler"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                SKBilgiDugmesi(kimlik: "wallet.activity")
                Spacer(minLength: 0)
            }
            if servis.acik == true, let satirlar = servis.durum?.activity {
                if satirlar.isEmpty {
                    emptyState
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(Array(satirlar.enumerated()), id: \.offset) { i, s in
                            satir(s)
                            if i < satirlar.count - 1 {
                                Rectangle().fill(Color.rdlCizgi.opacity(0.6)).frame(height: 1)
                            }
                        }
                    }
                }
            } else {
                // Servis sorulmadı/açılmadı ya da eski Server `activity` göndermiyor:
                // sebep: hesap · 404 bayrak kapalı (onay 69 D-2) · OFFLINE.
                Text(servis.acik == nil
                     ? SKM3KokDurumu.soruluyor.metin
                     : (servis.hesap ? SKM3KokDurumu.hesap.metin
                        : (servis.kapali ? SKM3KokDurumu.kapali.metin : SKM3KokDurumu.offline.metin)))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.rdlKart.opacity(0.95), in: RoundedRectangle(cornerRadius: normalize(8)))
        .overlay(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
        .accessibilityElement(children: .contain)
    }

    /// Dürüst boş (Server `activity == []`): dört parça (`bos_durum_altin_standart_guard`)
    /// — glif · başlık · SEBEP (web `activity.emptyServer` cümlesi) · kapı ⓘ `wallet.activity`.
    /// Satır uydurulmaz, "yakında" yazılmaz.
    private var emptyState: some View {
        HStack(alignment: .top, spacing: normalize(8)) {
            Image(systemName: "tray")
                .foregroundStyle(Color.rdlSoluk)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(SKUyanisMetin.t("uyanis.cuzdan.hareket.bos.baslik"))
                    .rdlYazi(.satir)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Text(SKUyanisMetin.t("uyanis.cuzdan.hareket.bos"))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                Button {
                    SFXManager.shared.haptic(.light)
                    bilgiAc(SKBilgiIstegi(kimlik: "wallet.activity", canli: []))
                } label: {
                    Text(SKUyanisMetin.t("uyanis.cuzdan.hareket.bos.kapi"))
                        .rdlYazi(.satirMetni)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlVurgu)
                        .frame(minHeight: normalize(44))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func satir(_ s: SKCuzdanHareketDTO) -> some View {
        VStack(alignment: .leading, spacing: normalize(2)) {
            HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                Text(SKCuzdanHareketEtiketi.metin(s.kind))
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlMetin)
                Spacer(minLength: normalize(8))
                Text(verbatim: SKCuzdanHareketBicim.tutar(s))
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(SKCuzdanHareketBicim.pozitif(s) ? Color.rdlVeri : Color.rdlSoluk)
            }
            // Zaman: etiket rolü (10 px, soluk, tek satır) — rol kuralı, ikincil ton yok.
            Text(verbatim: SKCuzdanHareketBicim.an(s.createdAt))
                .rdlYazi(.etiket)
                .monospacedDigit()
                .skTekSatir()
                .foregroundStyle(Color.rdlSoluk)
        }
        .padding(.vertical, normalize(6))
    }
}

// MARK: - Etiket (kaynağın adı)

enum SKCuzdanHareketEtiketi {
    /// Bilinen tür → kendi anahtarı; bilinmeyen → "Game activity". Bilinen = EN
    /// kanonik gövdede yazılı olan (tek kaynak; nöbet Server enum'uyla ölçer).
    static func anahtar(_ kind: String) -> String {
        let a = "uyanis.cuzdan.hareket." + kind
        return SKUyanisMetin.enYedek[a] != nil ? a : "uyanis.cuzdan.hareket.diger"
    }

    static func metin(_ kind: String) -> String { SKUyanisMetin.t(anahtar(kind)) }
}

// MARK: - Biçim (web `ActivityRow` ile aynı: işaret sayının yanında)

enum SKCuzdanHareketBicim {
    /// Eşya kodu → kalem anahtarı (web `ITEM_KEYS`); başka kod `kalem.diger` (`%@x <kod>`).
    static let kalemAnahtari: [String: String] = [
        "H2O": "uyanis.cuzdan.kalem.h2o",
        "REFINEMENT_COPY_SCROLL": "uyanis.cuzdan.kalem.copy",
        "REFINEMENT_BOOST_SCROLL": "uyanis.cuzdan.kalem.boost",
        "SK_KEYBOARD": "uyanis.cuzdan.kalem.klavye",
        "SK_MASTER": "uyanis.cuzdan.kalem.master",
        "SK_COSMETIC": "uyanis.cuzdan.kalem.kozmetik",
    ]

    static func isaretli(_ n: Int, _ govde: String) -> String {
        (n > 0 ? "+" : (n < 0 ? "-" : "")) + govde
    }

    /// "+$0.75 · +300 gold · +3x Copy Scroll" — sıfır parça yazılmaz; sanal $
    /// `SKSanalDolar` (KARAR 52), gold `TrueScale`, H2O centi `SKPaketParasi.h2oSayi`.
    static func tutar(_ s: SKCuzdanHareketDTO, dil: SKParaDili = AppLocale.paraDili) -> String {
        var parcalar: [String] = []
        if s.usdCents != 0 {
            // PnL rolü: `SKSanalDolar.pnl` (sıfırda işaretsiz; `sk_pnl_renk_guard` R4a).
            parcalar.append(SKSanalDolar.pnl(Double(s.usdCents) / 100, dil: dil))
        }
        if s.gold != 0 {
            parcalar.append(String(format: SKUyanisMetin.t("uyanis.cuzdan.kalem.gold"),
                                   isaretli(s.gold, TrueScale.exact(abs(s.gold), dil: dil))))
        }
        for k in s.items {
            let sayi = k.itemCode == "H2O"
                ? SKPaketParasi.h2oSayi(abs(k.quantity), dil: dil)
                : TrueScale.exact(abs(k.quantity), dil: dil)
            if let a = kalemAnahtari[k.itemCode] {
                parcalar.append(String(format: SKUyanisMetin.t(a), isaretli(k.quantity, sayi)))
            } else {
                parcalar.append(String(format: SKUyanisMetin.t("uyanis.cuzdan.kalem.diger"),
                                       isaretli(k.quantity, sayi), k.itemCode))
            }
        }
        return parcalar.joined(separator: " · ")
    }

    /// Web: `usdCents + gold + Σ quantity > 0` → veri rengi; değilse soluk.
    static func pozitif(_ s: SKCuzdanHareketDTO) -> Bool {
        s.usdCents + s.gold + s.items.reduce(0) { $0 + $1.quantity } > 0
    }

    private static let saat: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    /// "2026-10-16 07:41 UTC" (web: ISO dilimi + UTC); çözülemeyen an ham yazılır, uydurulmaz.
    static func an(_ iso: String) -> String {
        guard let d = SKM3Istemci.an(iso) else { return iso }
        return String(format: SKUyanisMetin.t("uyanis.cuzdan.hareket.an"), saat.string(from: d))
    }
}
