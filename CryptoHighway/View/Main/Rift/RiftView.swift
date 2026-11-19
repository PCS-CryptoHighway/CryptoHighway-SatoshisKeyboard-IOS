//
//  RiftView.swift
//  CryptoHighway
//
//  MINERIFT — CO-OP DERİNLİK KOŞUSU (M5f, 2026-08-28)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 EKRAN HİÇBİR ŞEY HESAPLAMAZ. Derinlik, direnç, kalan, sonraki anahtar,
// bekleme süresi — hepsi sunucudan. Burada tek bir formül yoktur.
//
// 🔴 VE DERİNLİK KADRONUNDUR, SENİN DEĞİL. Bu modun tezi budur: havuz TÜM
// aktif katılımcıların madenciliğidir. "Ne kadarı benden" ayrı bir satır ve
// ikisi asla aynı sayıda gösterilmez — birleştirmek, tek kişilik bir oyunmuş
// gibi göstermek olurdu.
//
// ⚠ GRIND GERÇEK KALIR, HIZLANDIRICI SATILMAZ (LFA yasasının kardeşi). Bu
// ekranda hiçbir "hızlandır" kapısı yoktur ve olmayacaktır.
// ─────────────────────────────────────────────────────────────────────────────

import SwiftUI

struct RiftView: View {
    @StateObject private var vm = RiftViewModel()
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                baslik
                if let s = vm.state {
                    derinlikKarti(s)
                    kadroSatiri(s)
                    kazButonu(s)
                } else {
                    girisKarti
                }
                anahtarBlogu
                // Tuşa ait hata tuşun yanında çizildiyse burada TEKRARLANMAZ;
                // dipte yalnız tuşsuz okumaların (durum · ayrılma) hatası kalır.
                if let h = vm.hata, !hataTusunYaninda { hataMetni(h) }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.rdlDerinlik)
        .onAppear {
            // ⚠ SIRA: önce AKTİF ODA. Oyuncu bir rift açıp çıktıysa buraya
            // dönünce koşusuna devam etmeli — "RIFT AÇ" gösterip 409 yedirmek
            // bir çıkmazdır (ölçüldü, bayrak açıldıktan sonra).
            vm.devamEt()
            vm.anahtarlariOku()
            #if DEBUG
            // 🔬 Kare nöbeti — koşunun İÇİNİ ölçmenin tek yolu (Release'de yok).
            if ProcessInfo.processInfo.arguments.contains("-riftProbeRun") {
                vm.kareIcinKosuKur()
            }
            #endif
        }
    }

    /// HATA YERİNDE (Kasa `durumSatiri` emsali): ENTER hatası giriş kartında,
    /// START/MINE hatası kaz kartında — hangisi ÇİZİLİYSE. Anahtar listesi
    /// sınırsız; dipteki satır ekran dışında kalıyordu.
    private var hataTusunYaninda: Bool {
        switch vm.hataKaynagi {
        case .giris: return vm.state == nil
        case .basla, .kaz: return vm.state != nil
        case .durum, .ayril, .none: return false
        }
    }

    private func hataMetni(_ h: String) -> some View {
        Text(h)
            .font(.inter(normalize(11), weight: .medium))
            .foregroundStyle(Color.rdlZararCH)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var baslik: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(AppLocale.t("rift.title"))
                .font(.inter(normalize(11), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(AppLocale.t("rift.subtitle"))
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var girisKarti: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("rift.enter.reason"))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
            CustomButton(
                title: vm.yukleniyor
                    ? AppLocale.t("rift.enter.opening")
                    : AppLocale.t("rift.enter.cta"),
                bgColor: Color.rdlGirdi,
                textColor: Color.rdlAmberCH,
                action: { hapticFeedback(); vm.odaKur(tier: nil) }
            )
            .disabled(vm.yukleniyor)
            if vm.hataKaynagi == .giris, let h = vm.hata { hataMetni(h) }
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.rdlGirdi))
    }

    private func derinlikKarti(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(alignment: .lastTextBaseline, spacing: normalizeWidth(6)) {
                Text(AppLocale.t("rift.depth"))
                    .font(.inter(normalize(9), weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSolukIkincil)
                Text(verbatim: "\(s.depth)")
                    .font(.inter(normalize(32), weight: .semibold).monospacedDigit())
                    .foregroundStyle(Color.rdlAmberCH)
                Spacer()
                // 🔴 SONRAKİ ANAHTAR — yoksa satır HİÇ ÇİZİLMEZ. "—" ya da 0
                // yazmak, olmayan bir hedefi varmış gibi gösterirdi.
                if let k = s.nextKeyDepth {
                    Text(AppLocale.t("rift.nextKey", k))
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            // İlerleme — sunucunun verdiği iki sayıdan, formülsüz.
            let gecilen = max(0, s.resistance - s.remaining)
            ProgressView(value: Double(gecilen), total: Double(max(1, s.resistance)))
                .tint(Color.rdlAmberCH)
            Text(String(format: AppLocale.t("rift.remaining"), s.remaining, s.resistance))
                .font(.inter(normalize(10), weight: .regular).monospacedDigit())
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .padding(normalizeWidth(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: normalizeWidth(12)).fill(Color.rdlGirdi))
    }

    private func kadroSatiri(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // 🔴 İKİ SAYI AYRI: kadronun toplamı ve senin katkın. Birleştirmek,
            // co-op bir modu tek kişilikmiş gibi göstermek olurdu.
            Text(String(format: AppLocale.t("rift.crew"), s.activePlayers, s.pooled))
                .font(.inter(normalize(11), weight: .medium).monospacedDigit())
                .foregroundStyle(Color.rdlMetin)
            Text(String(format: AppLocale.t("rift.yours"), s.yourMined))
                .font(.inter(normalize(10), weight: .regular).monospacedDigit())
                .foregroundStyle(Color.rdlSolukIkincil)
        }
    }

    private func kazButonu(_ s: RiftState) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if s.status == "RUNNING" {
                CustomButton(
                    title: vm.bekliyor ? AppLocale.t("rift.mine.wait") : AppLocale.t("rift.mine"),
                    bgColor: Color.rdlGirdi,
                    textColor: vm.bekliyor ? Color.rdlSolukIkincil : Color.rdlAmberCH,
                    action: { hapticFeedback(); vm.kaz() }
                )
                .disabled(vm.bekliyor)
                // ⚠ SESSİZ KAPI OLMAZ: buton kapalıysa oyuncu NEDEN kapalı
                // olduğunu okumalı — ve süre SUNUCUNUN söylediği süredir.
                if vm.bekliyor {
                    Text(String(format: AppLocale.t("rift.mine.cooldown"), s.mineCooldownMs))
                        .font(.inter(normalize(10), weight: .regular).monospacedDigit())
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            } else {
                CustomButton(
                    title: AppLocale.t("rift.start"),
                    bgColor: Color.rdlGirdi,
                    textColor: Color.rdlAmberCH,
                    action: { hapticFeedback(); vm.basla() }
                )
            }
            // Basılan tuşun (MINE · START) hemen altında — ikisi aynı anda çizilmez.
            if vm.hataKaynagi == .kaz || vm.hataKaynagi == .basla, let h = vm.hata { hataMetni(h) }
            // ⚠ GRIND GERÇEK KALIR: hızlandırıcı YOK ve bu yazılı.
            Text(AppLocale.t("rift.grind.honest"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var anahtarBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("rift.keys.title"))
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)
            // Sebep KOŞULSUZ — boş da dolu da doğru (Clash lobisinin dersi).
            Text(AppLocale.t("rift.keys.reason"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .fixedSize(horizontal: false, vertical: true)
            // 🔴 ÜÇ HÂL TEK BOŞLUĞA ÇÖKÜYORDU (2026-09-15, ekran turu).
            //
            // Kare kanıtı: `YOUR KEYS` başlığı ve kural satırı çiziliyor,
            // ALTINDA HİÇBİR ŞEY yok. `ForEach(vm.keys?.keys ?? [])` boş
            // dizide hiçbir şey çizmez ve ÜÇ AYRI GERÇEK aynı boşluğa düşer:
            //     ① `keys == nil`  → henüz okunmadı
            //     ② okuma DÜŞTÜ    → `anahtarlariOku` `sessiz: true` ile
            //                        çağrılıyor; hata hiçbir yere yazılmaz
            //     ③ `keys == []`   → gerçekten anahtarın yok
            // Oyuncu "anahtarım yok" ile "bilmiyoruz"u ayırt edemiyordu.
            //
            // ⚠ ① ile ② AYNI ŞEYE ÇÖKER ve bu BİLİNÇLİ: sessiz okuma
            //   düştüğünde de `keys` nil kalır, yani elimizdeki dürüst
            //   cümle ikisinde de aynıdır — BİLMİYORUZ. Uydurma bir ayrım
            //   ("yükleniyor") yazmak, ölçmediğimiz bir şeyi iddia etmek olurdu.
            //
            // Emsal aynı turda ölçüldü: KANIT RAFI boş kaidede
            // "NOTHING EARNED YET" der ve bu yüzden dürüsttür.
            // ⚠ İLK DÜZELTMEM ELLE BOŞ DURUM YAZDI VE ÜÇ NÖBET REDDETTİ.
            //   Üçü de haklıydı ve üçü de AYNI ŞEYİ söylüyordu: bu depoda
            //   boş durumun TEK REÇETESİ var (glif → başlık → sebep → kapı)
            //   ve elle yazılan bir `Text` o reçeteyi atlar. Ayrıca sabit
            //   punto "Daha Büyük Metin" ayarına sağırdır.
            //     · tek_bos_durum_recete_guard → "`EmptyListView(` çağır"
            //     · dinamik_tip_guard          → sabit punto sitesi +2
            //     · strings_doctor C14         → `Text(<üye>)` sitesi +2
            //   ⇒ Kanonik bileşen kullanıldı; üç borç da kendiliğinden kapandı.
            if let anahtarlar = vm.keys?.keys {
                if anahtarlar.isEmpty {
                    // ⚠ DÖRDÜNCÜ PARÇA — KAPI. `bos_durum_altin_standart_guard`
                    //   çağrıyı görür görmez bunu istedi ve HAKLIYDI: boş
                    //   durum bir ÇIKMAZ değil bir KAPIDIR (glif → başlık →
                    //   sebep → kapı). Üçünü çizip dördüncüyü atlamak,
                    //   "var olmak anlamlı olmak değildir"in tam kendisi.
                    //   Yön UYDURULMADI: anahtar derinlikte düşer, derinlik
                    //   de yarıkta kazılır — ekranın üstündeki `rift.enter.cta`
                    //   düğmesiyle BİREBİR aynı eylem.
                    EmptyListView(
                        title: ZeroLaw.notYet,
                        subtitle: AppLocale.t("rift.keys.none"),
                        actionTitle: AppLocale.t("rift.enter.cta"),
                        action: { hapticFeedback(); vm.odaKur(tier: nil) }
                    )
                } else {
                    ForEach(anahtarlar, id: \.earnedAt) { k in
                        HStack(spacing: normalizeWidth(6)) {
                            Image(systemName: "key.fill")
                                .font(.system(size: normalize(9), weight: .semibold))
                                .foregroundStyle(Color.rdlAmberCH)
                            Text(verbatim: k.tier)
                                .font(.inter(normalize(11), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                            Spacer()
                        }
                        .padding(.vertical, normalizeHeight(2))
                    }
                }
            } else {
                // 🔴 `keys == nil` = BİLMİYORUZ, "yok" DEĞİL. Okuma
                //    `sessiz: true` ile yapılıyor: düşerse hiçbir yere
                //    yazılmaz ve alan nil kalır. `isError` + `retry` bu
                //    hâlin dürüst yüzüdür — ve sessiz düşüşe nihayet bir
                //    SES verir (A7): oyuncu yeniden deneyebilir.
                EmptyListView(
                    title: ZeroLaw.unknown,
                    subtitle: AppLocale.t("rift.keys.unread"),
                    isError: true,
                    retry: { vm.anahtarlariOku() }
                )
            }
        }
    }
}
