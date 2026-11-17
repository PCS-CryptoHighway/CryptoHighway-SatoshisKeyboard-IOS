#!/usr/bin/env python3
"""X348 PERDE SÜRESİ İTMEYE BAĞLI + ÇİFT İTME — TF 2017 öncesi (2026-11-16) · mutasyon: x348_perde_itme_mutasyon.py

X345 hazır sinyalini hedef tablosuna koydu: itilen her hedef göründüğü turda perde süresini düşürür. Kalan kusur
(denetim tur 7 madde 4; ölçüm `TF-2017-kanit/x348-kare/OLCUM.md`): süre kurulup görünecek hedef DOĞMAYINCA 120 ms
sonra perde kurulmuş ekranın üstünde açılıp 450 ms duruyordu — itmeyen dal (`pushActivity` Classic sekme geçişi ·
`navigateToTerminal` SK `.signal` + `.newTerminal` zaten üstteyken), yerinde yeniden itme (çekmece satırı: yığın
boşalır + aynı hedef aynı turda itilir). Ayrıca perde 120–570 ms dokunuş yutuyordu; kalkınca `push…` işlevlerinin
çoğunda çift itme koruması yoktu. Kök tek dosyada kapandı (`Routing/MainFlowRouter.swift`), dal dal değil.

ROL: «perde süresi itmesiz kurulu kalmaz · üstteki ekranın aynısı üstüne itilmez».

  G  GÖZCÜ — yönlendiricinin `…Path: [Screen]` yığınlarının HER biri `@Published` + `didSet` ile
     `yiginYazildi(.<sekme>, eski: oldValue)` çağırır (sekme adı yığınla eşleşir); gözcüsüz yığın 🔴 (o yığına
     yazım tur sonu yasasının dışında kalır).
  T  TUR SONU YASASI — `triggerNavLoading` süreyi kurduğu turda `buTurKurulanSure = mySession` + `turSonunuKur()`
     yazar (120 ms'lik bloktan ÖNCE); `turSonunuKur` ana kuyruğa TEK blok (`DispatchQueue.main.async`, gecikmesiz);
     `turSonu` bu turda itme yoksa o turda kurulan süreyi düşürür (`guard !itildi, let kurulan,
     curtainArmedSession == kurulan else { return }` → `curtainArmedSession = nil`), görüntüyü ve işareti sıfırlar,
     `isLoadingDestination`a DOKUNMAZ (bilerek açılan `extendLoading` perdesi kalır); `itmeMi` = uç var VE tur
     başında aynı derinlikte aynı ekran yok. D2 (denetim tur 12 madde 2): perde AÇIKKEN süre DÜŞMEZ
     (`guard !itildi, !isLoadingDestination, …`) — `triggerNavLoading` açık perdenin sönüş görevini iptal etti,
     kapanışı 120 ms'lik blok yeniden kurar (tabandaki gibi); düşürülseydi perde kilitli kalırdı.
  A  EMNİYET AĞI YASASI — «perde hiçbir yolda sonsuza dek açık kalamaz»: `isLoadingDestination = true` yalnız
     `showCurtainNow`da ve aynı gövde ağı kurar; ağ OTURUMA değil SON TARİHE bağlı (`emniyetSonu`, yalnız
     orada yazılır): ateşlendiğinde perde açıksa ve daha geç bir ağ kurulu değilse kapatır. Ağ gövdesinde
     `loadingSession` YOK (eski oturum kapısı yeni tetikte ağı düşürüyordu).
  Y  YÜRÜTME (swiftc, gerçek zamanlayıcı) — yönlendiricinin perde çekirdeği (`triggerNavLoading` … `hedefGorundu`,
     beş yığın + `activePath`) kaynaktan KESİLİR, küçük bir koşum sınıfına konur, gerçek ana kuyruk + MainActor
     zamanlayıcılarıyla KOŞAR: perde açıkken itmesiz / yutulan / `extendLoading` sonrası itmesiz kuruluş →
     perde kapanır (tabandaki 570 ms içinde) · eski hatanın kopyası (görev iptal + oturum artışı) → ağ en geç
     son tarihte kapatır · yeni açılış eski ağın kapatmasını erteler · kapalı perdede itmesiz / yutulan /
     hazır sinyalli itme perdeyi HİÇ açmaz (0 ms) · sinyalsiz gerçek itme 120 ms'de açar, 570 ms'de kapatır.
  K  KURULUŞ TEK — `curtainArmedSession = mySession` yalnız `triggerNavLoading`de; `showCurtainNow(` yalnız o
     120 ms'lik blokta ve `extendLoading`de (tur sonu yasasını atlayan ikinci kuruluş yok).
  C  ÇİFT İTME YASASI — `activePath` yazıcısının İLK deyimi
     `if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { return }`; `ustuneAyniEkran` = uç aynı + boy bir
     fazla + gerisi eşit. Yönlendiricide yığına ekleyen her satır ya `activePath.append(` (kapıdan geçer) ya da
     kendi korumasını aynı satırda taşır (`if xPath.last != .e { xPath.append(.e) }`); yönlendirici DIŞINDA yığına
     ekleyen yazım yok (`…Path.append(` / `.insert(` / `+=` / `= [.…]`).
  M  YERİNDE İSTEK (D2 · denetim tur 12 madde 1 + orkestra) — çift itme kapısı aynı rota değerini yutuyordu: iç
     durumu rotadan tohumlanan ekran üstteyken aynı rota hiçbir şey yapmıyordu (taban: yeni kopya, istenen hâlde).
     ROL: Mağaza (`purchase(tab:)` › istenen sekme) · Liderlik Tablosu (`leaderBoard(context:)` › girişteki dönem +
     modül). İki `push…` işlevinin İLK deyimi ekran üstteyken sıralı isteği yazar ve döner (`yerindeIste`, tek
     yazıcı; süre kurulmaz, ikinci kopya yok); ekran isteği yalnız EKRANDAYKEN (`ekranda`: `onAppear` /
     `onDisappear`) ve yalnız kendi rotasıysa tüketir, sıfırlar, hâl farklıysa kendi hareketiyle döner; aynıysa sessiz.
  V  GÖRÜNMEYEN YIĞIN (orkestra D2 devamı) — `turSonu` itmeyi ve sesi yalnız GÖRÜNEN yığında (`activeTab`) sayar:
     görünmeyen yığına itmenin hedefi görünmez, hazır sinyali doğmaz → süre düşer (perde açılmaz), ses düşer. VE
     yönlendiricide adı verilmiş bir yığına (`mainPath` · `streakPath` · …) İTEN satır yok: her itme `activePath`ten
     (görünen yığın). Classic `navigateToTerminal` Pro sekmesinde Item Terminal'i görünmeyen `streakPath`e itiyordu
     (oyuncu dokunuyor, ekran değişmiyordu); iki kabukta da «zaten üstte» satırı sesi düşürür.
  L  CLASH LOBİSİ — kuyruk durumu okunmadan «GİR» basılmaz: `vm.kuyrugaGir()` çağıran tuş
     `.disabled(vm.yukleniyor || kuyrukBilinmiyor)` taşır; `kuyrukBilinmiyor` = `vm.queue == nil && vm.hata == nil`
     (cevap da hata da yok; herhangi bir lobi hatası tuşu açar: çıkmaz yok).
  S  SES YASASI (D2 · denetim tur 12 madde 7) — dokunuş sesi + titreşim yalnız gezinme GERÇEKTEN olunca:
     `SFXManager.shared.play(.tap, haptic: .light)` yönlendiricide TEK yerde (`dokunusSesi`, `guard bekleyenSes`
     ardından); `triggerNavLoading` yalnız `bekleyenSes = true` yazar (sesi kendisi çalmaz); ses yığın gerçekten
     değiştiği yazımda (`yiginYazildi`: `eski != activePathFor(sekme)`) ve yığına yazmayan görünür gezinmede tur
     sonunda çalar; çift itme kapısı (`{ itmeYutuldu(); return }`) ve kendi korumalı «zaten üstte» satırları
     (`if xPath.last != .e { xPath.append(.e) } else { itmeYutuldu() }`) sesi düşürür. Yürütme: gerçek itme
     aynı senkron çağrıda 1 ses · yutulan itme 0 · itmesiz gezinme tur sonunda 1 · sessiz geri dönüş 0.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur, swiftc koşar; değilse 🔴.

Kök: `SK_X348_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X348_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
MAGAZA = UYG / "View" / "Main" / "Purchase" / "PurchaseScreen.swift"
# X367 · denetim tur 18 madde 4: görünmezken gelen istek bekletilir, `onAppear`ta uygulanır (nöbet `x366_yonlendirme_guard` B).
MAGAZA_ISTEK = """        .onChange(of: router.yerindeIstek) { _, istek in
            guard let istek, case let .purchase(sekme) = istek.ekran else { bekleyenSira = nil; return }
            guard ekranda else { bekleyenSira = istek.sira; return }
            router.yerindeIstek = nil
            guard selectedTab != sekme else { return }
            sekmeyiSec(sekme)
        }"""
LIDER = UYG / "View" / "Main" / "LeaderBoard" / "LeaderBoard.swift"
LIDER_ISTEK = """            .onChange(of: router.yerindeIstek) { _, istek in
                guard let istek, istek.ekran == .leaderBoard(context: context) else { bekleyenSira = nil; return }
                guard ekranda else { bekleyenSira = istek.sira; return }
                router.yerindeIstek = nil
                basaDon()
            }"""
BASA_DON = ["let modul = Self.ilkModul(context)",
            "guard period != .daily || module != modul || !silkroadIconVisibility || cryptoIconVisibility else { return }",
            "hapticFeedback()", "withAnimation(RDLMotion.honest(RDLMotion.state)) {", "period = .daily", "module = modul",
            "silkroadIconVisibility = true", "cryptoIconVisibility = false", "}", "applyFilters()"]
SEKME_SEC = ["hapticFeedback()", "withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {",
             "selectedTab = tab", "}"]
LOBI = UYG / "View" / "Main" / "Clash" / "ClashLobbyView.swift"

# Yığın → sekme (yönlendiricinin `activePath` eşlemesiyle aynı).
YIGINLAR = {"activityPath": "activity", "lfaPath": "lfa", "mainPath": "main", "proPath": "pro", "streakPath": "streak"}
KAPI = "if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { itmeYutuldu(); return }"
SES = "SFXManager.shared.play(.tap, haptic: .light)"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
AG = [
    "let capMs = max(durationMs + 1000, 1500)",
    "let son = DispatchTime.now() + .milliseconds(capMs)",
    "emniyetSonu = son",
    "DispatchQueue.main.asyncAfter(deadline: son) { [weak self] in",
    "guard let self, self.isLoadingDestination else { return }",
    "if let sonraki = self.emniyetSonu, sonraki > son { return }",
    "self.isLoadingDestination = false",
    "}",
]

# Koşum: yönlendiricinin kesilen parçaları `{PARCALAR}` yerine girer. Yalnız dış bağımlılıklar taklit edilir
# (ses, kare hızı, UserDefaults, ekran tipi, kabuk seçimi); perde / tur sonu / ağ / kapı / ses kodu kaynaktan AYNEN gelir.
# SANAL SAAT (delta denetimi madde 2): kaynağın zamanlayıcıları (`DispatchQueue.main.async` / `asyncAfter`, `DispatchTime`,
# `Task.sleep` sönüşü) kesitte sanal saate eşlenir (`sanal`). Olaylar (zaman, sıra) düzeninde koşar: ana kuyruğun
# sırası (gecikmesiz blok, gecikmeli bloktan önce; aynı anda FIFO) korunur, makinenin yükü sonucu DEĞİŞTİRMEZ.
KOSUM = r"""
import Foundation
import Combine

enum Saat {
    static var simdi = 0
    static var sira = 0
    static var kuyruk: [(Int, Int, () -> Void)] = []
    static func anda(_ ms: Int, _ f: @escaping () -> Void) { sira += 1; kuyruk.append((max(ms, simdi), sira, f)) }
    static func sonraMs(_ ms: Int, _ f: @escaping () -> Void) { anda(simdi + ms, f) }
    static func kos(kadar son: Int) {
        while let i = kuyruk.indices.min(by: { (kuyruk[$0].0, kuyruk[$0].1) < (kuyruk[$1].0, kuyruk[$1].1) }), kuyruk[i].0 <= son {
            let o = kuyruk.remove(at: i); simdi = o.0; o.2()
        }
        simdi = max(simdi, son)
    }
}
final class SahteGorev {
    var iptal = false
    init(ns: Int, _ f: @escaping () -> Void) { Saat.sonraMs(ns / 1_000_000) { [self] in if !iptal { f() } } }
    func cancel() { iptal = true }
}
enum BottomTab: Hashable { case activity, lfa, main, pro, streak }
enum FrameRatePump { static func iste(_ s: Double) {} }
final class SFXManager {
    static let shared = SFXManager()
    enum Ses { case tap }
    enum Haptik { case light }
    var sayac = 0
    func play(_ s: Ses, haptic: Haptik) { sayac += 1 }
}
final class SKKabukSecimi { static let ortak = SKKabukSecimi(); enum Mod { case sk, classic }; var mod: Mod = .classic }

@MainActor
final class MainFlowRouter: ObservableObject {
    enum Screen: Hashable { case a, b, c, activity }
    final class UserDefaults { static let standard = UserDefaults(); func set(_ v: Any?, forKey: String) {} }
    var activeTab: BottomTab = .main
    var selectedBottomTab: BottomTab = .main
{PARCALAR}
    // ── koşum kancaları (yönlendiricinin `push…` kalıbı: süre kur + it) ──
    func it(_ e: Screen) { triggerNavLoading(); activePath.append(e) }
    func itmesiz() { triggerNavLoading() }
    /// Eski hatanın kopyası: açık perdenin sönüş görevi iptal + oturum artar, perdeyi yeniden açan yok.
    func eskiHata() { loadingDismissTask?.cancel(); loadingSession += 1 }
    var perde: Bool { isLoadingDestination }
    var boy: Int { activePath.count }
    func geri() { activePath.removeLast() }
    /// Görünmeyen yığına itme kalıbı: Pro sekmesindeyken `streakPath`e (yönlendiricide artık yok; yasa V'nin yürütmesi).
    func gorunmeyeneIt(_ e: Screen) { activeTab = .pro; triggerNavLoading(); streakPath.append(e) }
    static var ses: Int { SFXManager.shared.sayac }
}

@main
struct Kosum {
    static func main() {
        MainActor.assumeIsolated { kos() }
    }

    @MainActor static func kos() {
        // ── S · ses yasası (sırayla; `dondur` o ana dek sıradaki bütün blokları koşar: tur sonu dahil) ──
        func dondur() { Saat.kos(kadar: Saat.simdi) }
        func sv(_ ad: String, _ ok: Bool) { print((ok ? "OK " : "FAIL ") + ad) }
        let s = MainFlowRouter()
        var n = MainFlowRouter.ses
        s.it(.a)
        sv("S1 gerçek itme: ses AYNI senkron çağrıda bir kez", MainFlowRouter.ses == n + 1)
        dondur(); n = MainFlowRouter.ses
        s.it(.a); dondur()
        sv("S2 yutulan aynı-hedef itmesi: ses YOK, tek kopya", MainFlowRouter.ses == n && s.boy == 1)
        n = MainFlowRouter.ses
        s.itmesiz()
        let senkron = MainFlowRouter.ses
        dondur()
        sv("S3 yığına yazmayan gezinme (sekme / dünya geçişi): ses tur sonunda bir kez", senkron == n && MainFlowRouter.ses == n + 1)
        n = MainFlowRouter.ses
        s.geri(); dondur()
        sv("S4 tetiksiz geri dönüş: ses yok (sıraya girmemiş ses çalmaz)", MainFlowRouter.ses == n && s.boy == 0)
        n = MainFlowRouter.ses
        s.it(.b); s.it(.c)
        sv("S5 çok adımlı itme: her gerçek itme kendi sesini çalar", MainFlowRouter.ses == n + 2 && s.boy == 2)
        dondur()
        let g = MainFlowRouter()
        n = MainFlowRouter.ses
        g.gorunmeyeneIt(.a); dondur()
        sv("S6 görünmeyen yığına itme: ekranda bir şey olmadı, ses yok", MainFlowRouter.ses == n)
        // S7 · delta denetimi madde 3: Classic, Pro sekmesinde, Activity yığını dolu → `pushActivity` sekmeyi değiştirir
        let h = MainFlowRouter()
        h.mainPath = [.a]; h.activeTab = .pro; h.selectedBottomTab = .pro; dondur()
        n = MainFlowRouter.ses
        h.pushActivity()
        let s7 = MainFlowRouter.ses
        dondur()
        sv("S7 Classic sekme değiştiren pushActivity (Activity yığını dolu): ses dokunuş anında bir kez",
           s7 == n + 1 && MainFlowRouter.ses == n + 1 && h.activeTab == .main && h.mainPath.isEmpty)
        // S8 · Classic, Activity kökündeyken pushActivity: tabandaki gibi tur sonunda bir ses (çift yok)
        let k = MainFlowRouter()
        n = MainFlowRouter.ses
        k.pushActivity(); dondur()
        sv("S8 Classic Activity kökünde pushActivity: tek ses (tabandaki gibi)", MainFlowRouter.ses == n + 1)

        let t0 = Saat.simdi
        var sonuc: [(String, Bool)] = []
        func an(_ ms: Int, _ f: @escaping () -> Void) { Saat.anda(t0 + ms, f) }
        func bak(_ ms: Int, _ ad: String, _ f: @escaping () -> Bool) { an(ms) { sonuc.append((ad, f())) } }
        // Y1 · geç görünen gerçek itme (perde açık) + itmesiz kuruluş (derin bağlantı / zaman uyumsuz dönüş)
        let r1 = MainFlowRouter()
        an(0) { r1.it(.a) }
        bak(250, "Y1 geç itmede perde 120 ms'de açıldı") { r1.perde }
        an(260) { r1.itmesiz() }
        bak(1150, "Y1 perde açıkken itmesiz kuruluş → perde kapanır (≤ 120 + 450 ms)") { !r1.perde }
        // Y2 · aynı, ikinci tetik yutulan aynı-hedef itmesi
        let r2 = MainFlowRouter()
        an(0) { r2.it(.a) }
        bak(250, "Y2 geç itmede perde açıldı") { r2.perde }
        an(260) { r2.it(.a) }
        bak(1150, "Y2 perde açıkken yutulan aynı-hedef itmesi → perde kapanır, tek kopya") { !r2.perde && r2.boy == 1 }
        // Y3 · bilerek açılan perde (`extendLoading`) + itmesiz kuruluş
        let r3 = MainFlowRouter()
        an(0) { r3.extendLoading() }
        bak(100, "Y3 extendLoading perdeyi hemen açar") { r3.perde }
        an(110) { r3.itmesiz() }
        bak(1050, "Y3 extendLoading perdesi + itmesiz kuruluş → perde kapanır") { !r3.perde }
        // Y4 · YASA: ağ oturumdan bağımsız — sönüş görevi düşse ve oturum artsa da perde son tarihte kapanır
        let r4 = MainFlowRouter()
        an(0) { r4.it(.a) }
        an(250) { r4.eskiHata() }
        bak(1300, "Y4 sönüş görevi iptal edilen perde ağın son tarihine dek açık (başka kapatan yok)") { r4.perde }
        bak(2100, "Y4 ağ son tarihte kapatır (oturum artmış olsa da: perde sonsuza dek açık kalamaz)") { !r4.perde }
        // Y5 · yeni açılış eski ağın kapatmasını erteler (yeni perdeye eski ağ dokunmaz)
        let r5 = MainFlowRouter()
        an(0) { r5.it(.a) }
        an(1000) { r5.extendLoading(durationMs: 2000) }
        bak(1900, "Y5 eski ağ (1620 ms) yeni açılışın perdesini kapatmaz") { r5.perde }
        bak(3500, "Y5 yeni açılışın sönüşü kapatır") { !r5.perde }
        // Y6 · kapalı perdede itmesiz kuruluş: perde HİÇ açılmaz (X348 0 ms)
        let r6 = MainFlowRouter()
        an(0) { r6.itmesiz() }
        bak(200, "Y6 itmesiz kuruluş perde açmaz (200 ms)") { !r6.perde }
        bak(650, "Y6 itmesiz kuruluş perde açmaz (650 ms)") { !r6.perde }
        // Y7 · kapalı perdede yutulan aynı-hedef itmesi: perde açılmaz, tek kopya
        let r7 = MainFlowRouter()
        an(0) { r7.it(.a) }
        an(40) { r7.hedefGorundu() }
        an(300) { r7.it(.a) }
        bak(500, "Y7 yutulan itme perde açmaz (200 ms)") { !r7.perde && r7.boy == 1 }
        bak(950, "Y7 yutulan itme perde açmaz (650 ms)") { !r7.perde }
        // Y8 · hazır sinyalli gerçek itme: perde açılmaz (X345)
        let r8 = MainFlowRouter()
        an(0) { r8.it(.b) }
        an(40) { r8.hedefGorundu() }
        bak(300, "Y8 hazır sinyali 120 ms'den önce: perde açılmaz") { !r8.perde && r8.boy == 1 }
        // Y9 · sinyalsiz gerçek itme: 120 ms'de açılır, 450 ms sonra kapanır (taban sözleşmesi)
        let r9 = MainFlowRouter()
        an(0) { r9.it(.c) }
        bak(300, "Y9 sinyalsiz itme perdeyi açar") { r9.perde }
        bak(1100, "Y9 sinyalsiz itmenin perdesi 570 ms'de kapanır") { !r9.perde }
        // Y10 · görünmeyen yığına itme: hedef görünmez → perde açılmaz
        let r10 = MainFlowRouter()
        an(0) { r10.gorunmeyeneIt(.a) }
        bak(300, "Y10 görünmeyen yığına itme perde açmaz (300 ms)") { !r10.perde }
        bak(700, "Y10 görünmeyen yığına itme perde açmaz (700 ms)") { !r10.perde }
        Saat.kos(kadar: t0 + 3800)
        for (ad, ok) in sonuc { print((ok ? "OK " : "FAIL ") + ad) }
        print("VAKA \(sonuc.count)")
    }
}
"""
Y_VAKA = 19
S_VAKA = 8

# Kaynağın zamanlayıcıları → sanal saat (sıra korunur; eşlenemeyen zamanlayıcı kalırsa 🔴).
SANAL = [
    (r"Task<Void, Never>\?", "SahteGorev?"),
    (r"Task \{ @MainActor in\s*\n\s*try\? await Task\.sleep\(nanoseconds: (.+?)\)\s*\n\s*guard !Task\.isCancelled else \{ return \}",
     r"SahteGorev(ns: Int(\1)) { [self] in"),
    (r"DispatchQueue\.main\.asyncAfter\(deadline: \.now\(\) \+ \.milliseconds\(([^)]+)\)\)", r"Saat.sonraMs(\1)"),
    (r"DispatchTime\.now\(\) \+ \.milliseconds\(([^)]+)\)", r"Saat.simdi + (\1)"),
    (r"DispatchQueue\.main\.asyncAfter\(deadline: (\w+)\)", r"Saat.anda(\1)"),
    (r"DispatchQueue\.main\.async\b", "Saat.sonraMs(0)"),
    (r"DispatchTime\?", "Int?"),
]


def sanal(govde_: str, yasa: dict[str, list[str]]) -> str:
    for a, b in SANAL:
        govde_ = re.sub(a, b, govde_)
    kalan = re.findall(r"DispatchQueue|DispatchTime|\bTask\b", kodsuz(govde_))
    if kalan:
        yasa["V1"].append(f"Y: kesitte sanal saate eşlenemeyen zamanlayıcı kaldı ({sorted(set(kalan))}) — `SANAL` eşlemesini genişlet")
        return ""
    return govde_


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def blok(t: str, i: int) -> tuple[int, int]:
    j = t.find("{", i)
    if j < 0:
        return -1, -1
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return j, k
    return -1, -1


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j, k = blok(t, i)
    return t[j + 1:k] if j >= 0 else ""


def satirlar(g: str) -> list[str]:
    return [s.strip() for s in g.split("\n") if s.strip()]


def kesit(ham: str, yasa: dict[str, list[str]]) -> str:
    """Yönlendiricinin perde çekirdeğini kaynaktan keser (koşum sınıfının gövdesi)."""
    parca: list[str] = []
    i = ham.find("    @Published var activityPath: [Screen]")
    j = ham.find("@Published var streakPath: [Screen]")
    j = ham.find("\n", j) if j >= 0 else -1
    if i < 0 or j < 0:
        yasa["V1"].append("Y: beş yığının bildirimi kesilemedi")
        return ""
    parca.append(ham[i:j + 1])
    i = ham.find("    @Published var isLoadingDestination")
    k = ham.find("    private var activePath: [Screen] {")
    _, e = blok(ham, k) if k >= 0 else (-1, -1)
    if i < 0 or e < 0 or not i < k:
        yasa["V1"].append("Y: perde alanları + `activePath` kesilemedi")
        return ""
    parca.append(ham[i:e + 1])
    for bas in ("    static func perfEkranAdi(", "    func activePathFor(_ tab: BottomTab) -> [Screen] {"):
        k = ham.find(bas)
        _, e = blok(ham, k) if k >= 0 else (-1, -1)
        if e < 0:
            yasa["V1"].append(f"Y: `{bas.strip()}` kesilemedi")
            return ""
        parca.append(ham[k:e + 1])
    for bas in ("    func skPushActivity()", "    private func stripActivityFromAllStacks()", "    func pushActivity()"):
        k = ham.find(bas)
        _, e = blok(ham, k) if k >= 0 else (-1, -1)
        if e < 0:
            yasa["V1"].append(f"Y: `{bas.strip()}` kesilemedi")
            return ""
        parca.append(ham[k:e + 1])
    i = ham.find("    func triggerNavLoading(")
    k = ham.find("    func hedefGorundu()")
    _, e = blok(ham, k) if k >= 0 else (-1, -1)
    if i < 0 or e < 0 or not i < k:
        yasa["V1"].append("Y: `triggerNavLoading` … `hedefGorundu` çekirdeği kesilemedi")
        return ""
    parca.append(ham[i:e + 1])
    return "\n".join(parca)


def yurut(ham: str, yasa: dict[str, list[str]]) -> int:
    govdeler = kesit(ham, yasa)
    govdeler = sanal(govdeler, yasa) if govdeler else ""
    if not govdeler:
        return 0
    with tempfile.TemporaryDirectory(prefix="x348-perde-") as d:
        src = Path(d) / "kosum.swift"
        src.write_text(KOSUM.replace("{PARCALAR}", govdeler), encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            c = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", "-parse-as-library", str(src), "-o", str(Path(d) / "k")],
                               env=env, capture_output=True, text=True, timeout=300)
            if c.returncode != 0:
                hata = [x for x in c.stderr.splitlines() if "error:" in x][:2] or c.stderr.strip().splitlines()[-1:]
                yasa["Y"].append("perde çekirdeği + koşum derlenmedi: " + " | ".join(h[-200:] for h in hata))
                return 0
            k = subprocess.run([str(Path(d) / "k")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc / koşum koşulamadı: {e}")
            return 0
    if k.returncode != 0:
        yasa["Y"].append(f"koşum çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK Y")]
    sok = [x for x in satir if x.startswith("OK S")]
    for x in satir:
        if x.startswith("FAIL Y"):
            yasa["Y"].append(x[5:])
        elif x.startswith("FAIL S"):
            yasa["S"].append("yürütme: " + x[5:])
    if len(ok) + len([x for x in satir if x.startswith("FAIL Y")]) != Y_VAKA:
        yasa["Y"].append(f"yürütme vakaları eksik ({len(ok)}/{Y_VAKA})")
    if len(sok) + len([x for x in satir if x.startswith("FAIL S")]) != S_VAKA:
        yasa["S"].append(f"ses vakaları eksik ({len(sok)}/{S_VAKA})")
    return len(ok) + len(sok)


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("G", "T", "A", "K", "C", "S", "M", "V", "L", "Y", "V1")}
    try:
        ham = ROUTER.read_text(encoding="utf-8")
        r = kodsuz(ham)
        lobi = kodsuz(LOBI.read_text(encoding="utf-8"))
        magaza = kodsuz(MAGAZA.read_text(encoding="utf-8"))
        lider = kodsuz(LIDER.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 x348_perde_itme:\n   V1  dosya okunamadı: {e}")
        return 1

    # ── G · gözcü ────────────────────────────────────────────────────────────────────────────────────────
    bulunan = re.findall(r"^\s*(@Published\s+)?(?:private\s+|private\(set\)\s+)?var\s+(\w+Path)\s*:\s*\[Screen\]\s*(=\s*\[\])?", r, re.M)
    adlar = {ad for _, ad, ilk in bulunan if ilk}
    if adlar != set(YIGINLAR):
        yasa["V1" if not adlar else "G"].append(
            f"yığın kümesi değişti: {sorted(adlar)} (beklenen {sorted(YIGINLAR)}) — yeni yığın `YIGINLAR`a gözcüsüyle girer")
    for ad, sekme in YIGINLAR.items():
        m = re.search(r"@Published var " + ad + r": \[Screen\] = \[\]", r)
        if not m:
            yasa["G"].append(f"`{ad}` `@Published var {ad}: [Screen] = []` olarak bulunamadı")
            continue
        j, k = blok(r, m.end())
        ara = r[m.end():j] if j >= 0 else "x"
        g = r[j + 1:k] if j >= 0 and not ara.strip() else ""
        if f"yiginYazildi(.{sekme}, eski: oldValue)" not in g or "didSet" not in g:
            yasa["G"].append(f"`{ad}` gözcüsüz: `didSet {{ yiginYazildi(.{sekme}, eski: oldValue) }}` yok "
                             "(o yığına yazım tur sonu yasasının dışında kalır)")
    yy = satirlar(govde(r, "private func yiginYazildi(_ sekme: BottomTab, eski: [Screen])"))
    if yy != ["if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }",
              "if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }", "turSonunuKur()"]:
        yasa["G"].append("`yiginYazildi` gövdesi değişti (tur başı görüntüsü İLK yazımda alınır · yığın değiştiyse sıradaki "
                         "dokunuş sesi çalar · tur sonu kurulur)")

    # ── T · tur sonu yasası ──────────────────────────────────────────────────────────────────────────────
    tn = govde(r, "func triggerNavLoading(")
    if not tn:
        yasa["V1"].append("`triggerNavLoading` bulunamadı")
    else:
        i_kur, i_isaret, i_tur = (tn.find(x) for x in
                                  ("curtainArmedSession = mySession", "buTurKurulanSure = mySession", "turSonunuKur()"))
        i_blok = tn.find("DispatchQueue.main.asyncAfter(")
        if min(i_kur, i_isaret, i_tur, i_blok) < 0 or not (i_kur < i_isaret < i_blok and i_kur < i_tur < i_blok):
            yasa["T"].append("`triggerNavLoading` süreyi kurduğu turda `buTurKurulanSure = mySession` + `turSonunuKur()` "
                             "yazmıyor (120 ms'lik bloktan önce) — itmesiz kurulan süre düşmez, perde 450 ms açılır")
    tk = satirlar(govde(r, "private func turSonunuKur()"))
    if tk != ["guard !turSonuKurulu else { return }", "turSonuKurulu = true",
              "DispatchQueue.main.async { [weak self] in self?.turSonu() }"]:
        yasa["T"].append("`turSonunuKur` gövdesi değişti (ana kuyruğa TEK, gecikmesiz blok: 120 ms'lik perde bloğundan önce koşar)")
    ts = satirlar(govde(r, "private func turSonu()"))
    beklenen_ts = [
        "turSonuKurulu = false",
        "let itildi = turBasiYiginlari.contains { $0.key == activeTab && Self.itmeMi(eski: $0.value, yeni: activePathFor($0.key)) }",
        "let gorunenDegisti = turBasiYiginlari[activeTab].map { $0 != activePathFor(activeTab) } ?? false",
        "let gorunmeyenDegisti = turBasiYiginlari.contains { $0.key != activeTab && $0.value != activePathFor($0.key) }",
        "turBasiYiginlari.removeAll()",
        "if gorunenDegisti || !gorunmeyenDegisti { dokunusSesi() } else { itmeYutuldu() }",
        "let kurulan = buTurKurulanSure",
        "buTurKurulanSure = nil",
        "guard !itildi, !isLoadingDestination, let kurulan, curtainArmedSession == kurulan else { return }",
        "curtainArmedSession = nil",
    ]
    if ts != beklenen_ts:
        yasa["T"].append("`turSonu` gövdesi değişti: itme yoksa ve perde KAPALIYSA o turda kurulan süre düşer (açık perdede "
                         "düşerse perde kilitli kalır), görüntü + işaret sıfırlanır, `isLoadingDestination`a yazılmaz; "
                         "V: itme ve ses yalnız GÖRÜNEN yığında (`activeTab`) sayılır")
    im = satirlar(govde(r, "static func itmeMi(eski: [Screen], yeni: [Screen]) -> Bool"))
    if im != ["guard let uc = yeni.last else { return false }",
              "return !(yeni.count <= eski.count && eski[yeni.count - 1] == uc)"]:
        yasa["T"].append("`itmeMi` gövdesi değişti (itme = uç var VE tur başında aynı derinlikte aynı ekran yok)")

    # ── K · kuruluş tek ──────────────────────────────────────────────────────────────────────────────────
    if len(re.findall(r"curtainArmedSession\s*=\s*(?!nil\b)[^=\s]", r)) != 1 or "curtainArmedSession = mySession" not in tn:
        yasa["K"].append("perde süresi `triggerNavLoading` dışında da kuruluyor (`curtainArmedSession = <oturum>` tek yerde olmalı)")
    ac = len(re.findall(r"(?<!func )\bshowCurtainNow\(", r))
    if ac != 2 or "showCurtainNow(" not in tn or "showCurtainNow(" not in govde(r, "func extendLoading("):
        yasa["K"].append(f"`showCurtainNow(` {ac} yerde çağrılıyor (yalnız `triggerNavLoading`in 120 ms'lik bloğu + `extendLoading`)")
    if len(re.findall(r"isLoadingDestination\s*=\s*true", r)) != 1:
        yasa["K"].append("`isLoadingDestination = true` birden çok yerde / hiç yok (perdeyi yalnız `showCurtainNow` açar)")

    # ── A · emniyet ağı yasası ───────────────────────────────────────────────────────────────────────────
    sc = govde(r, "private func showCurtainNow(")
    sct = satirlar(sc)
    if not sc:
        yasa["V1"].append("`showCurtainNow` bulunamadı")
    else:
        if "isLoadingDestination = true" not in sct:
            yasa["A"].append("perdeyi açan `isLoadingDestination = true` `showCurtainNow`da değil (açılışın ağı yok)")
        i_ag = next((n for n in range(len(sct)) if sct[n:n + len(AG)] == AG), -1)
        if i_ag < 0:
            yasa["A"].append("`showCurtainNow` emniyet ağını son tarihe bağlı kurmuyor (beklenen satırlar: "
                             "son tarih yaz · ağ: perde açık + daha geç ağ yoksa kapat) — perde sonsuza dek açık kalabilir")
        elif "isLoadingDestination = true" in sct and sct.index("isLoadingDestination = true") > i_ag:
            yasa["A"].append("`showCurtainNow` ağı perdeyi açmadan ÖNCE kuruyor (sıra: aç → sönüş → ağ)")
        if re.search(r"\bloadingSession\b", sc):
            yasa["A"].append("emniyet ağı `loadingSession`a bakıyor: yeni tetik oturumu artırınca ağ düşer (D2 kilidi)")
    if len(re.findall(r"\bemniyetSonu\s*=(?!=)", r)) != 1 or "emniyetSonu = son" not in sc:
        yasa["A"].append("`emniyetSonu` `showCurtainNow` dışında da yazılıyor / hiç yazılmıyor (son tarih tek yerden)")

    # ── C · çift itme yasası ─────────────────────────────────────────────────────────────────────────────
    ap = govde(r, "private var activePath: [Screen]")
    si = ap.find("set {")
    sj, sk = blok(ap, si) if si >= 0 else (-1, -1)
    if sj < 0:
        yasa["V1"].append("`activePath` yazıcısı (`set { … }`) bulunamadı")
    else:
        ss = satirlar(ap[sj + 1:sk])
        if not ss or ss[0] != KAPI:
            yasa["C"].append(f"`activePath` yazıcısının ilk deyimi çift itme kapısı değil (`{KAPI}`)")
        for ad in YIGINLAR:
            if f"{ad} = newValue" not in ap[sj + 1:sk]:
                yasa["C"].append(f"`activePath` yazıcısı `{ad}`e yazmıyor (eşleme bozuk)")
    ua = satirlar(govde(r, "static func ustuneAyniEkran(eski: [Screen], yeni: [Screen]) -> Bool"))
    if ua != ["guard let uc = eski.last, yeni.count == eski.count + 1, yeni.last == uc else { return false }",
              "return yeni.dropLast().elementsEqual(eski)"]:
        yasa["C"].append("`ustuneAyniEkran` gövdesi değişti (çift itme = uç aynı + boy bir fazla + gerisi eşit)")
    ekleyen = 0
    for satir in r.split("\n"):
        for m in re.finditer(r"\b(\w+Path)\.(append|insert)\(", satir):
            ekleyen += 1
            ad = m.group(1)
            if ad == "activePath":
                continue
            if not re.search(r"\bif\s+" + ad + r"\.last\s*!=\s*(\.\w+)\s*\{\s*" + ad + r"\.append\(\1\)\s*\}", satir):
                yasa["C"].append(f"yönlendirici `{ad}`e kapıyı atlayarak ekliyor, kendi koruması da yok: `{satir.strip()[:90]}`")
        if re.search(r"\b\w+Path\s*\+=", satir):
            yasa["C"].append(f"yönlendirici yığına `+=` ile ekliyor (kapıyı atlar): `{satir.strip()[:90]}`")
    if ekleyen < 80:
        yasa["V1"].append(f"yönlendiricide yığına ekleyen {ekleyen} satır bulundu (11-16: 96) — ayrıştırma bozuk")
    dis_ekleyen = re.compile(r"\b(?:main|streak|lfa|activity|pro|active)Path\s*(?:\.append\(|\.insert\(|\+=|=\s*\[\s*\.)")
    taranan = 0
    for p in sorted(UYG.rglob("*.swift")):
        rel = p.relative_to(UYG).as_posix()
        if rel == "Routing/MainFlowRouter.swift":
            continue
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        taranan += 1
        if dis_ekleyen.search(s):
            yasa["C"].append(f"{rel}: yığına yönlendiricinin dışından ekliyor (çift itme kapısını atlar) — `push…` işlevinden geç")
    if taranan < 500:
        yasa["V1"].append(f"uygulama taraması {taranan} dosya okudu — kök yanlış")

    # ── S · ses yasası ───────────────────────────────────────────────────────────────────────────────────
    if r.count(SES) != 1:
        yasa["S"].append(f"`{SES}` yönlendiricide {r.count(SES)} yerde (tek yer: `dokunusSesi`)")
    ds = satirlar(govde(r, "private func dokunusSesi()"))
    if ds != ["guard bekleyenSes else { return }", "bekleyenSes = false", SES]:
        yasa["S"].append("`dokunusSesi` gövdesi değişti (yalnız sıradaki ses çalar, bir kez)")
    if SES in tn or "bekleyenSes = true" not in tn:
        yasa["S"].append("`triggerNavLoading` sesi kendisi çalıyor / sıraya koymuyor (ses itmeden ÖNCE: yutulan dokunuş ses verir)")
    if len(re.findall(r"\bbekleyenSes\s*=\s*true\b", r)) != 1:
        yasa["S"].append("`bekleyenSes = true` `triggerNavLoading` dışında da yazılıyor")
    pa = govde(r, "func pushActivity()")
    i_t, i_s, i_r = (pa.find(x) for x in ("triggerNavLoading()", "if selectedBottomTab != .main || activeTab != .main { dokunusSesi() }",
                                           "mainPath.removeAll()"))
    if min(i_t, i_s, i_r) < 0 or not i_t < i_s < i_r:
        yasa["S"].append("Classic `pushActivity` sekmeyi değiştirirken sesi kendi çalmıyor (tetikten sonra, boşaltmadan önce) — "
                         "tur sonu yalnız görünmeyen yığın değişimini görür, ses düşer (delta denetimi madde 3)")
    nt = govde(r, "func navigateToTerminal(")
    if nt.count("if activePath.last == .newTerminal { itmeYutuldu() }") != 2:
        yasa["S"].append("`navigateToTerminal` (SK + Classic) Item Terminal zaten üstteyken sesi düşürmüyor")
    if nt.count("if activePath.last != .newTerminal { activePath.append(.newTerminal) }") != 2:
        yasa["V"].append("`navigateToTerminal` iki kabukta da Item Terminal'i GÖRÜNEN yığına (`activePath`) itmiyor")
    for satir in r.split("\n"):
        if re.search(r"\b(?:main|streak|lfa|activity|pro)Path\s*(?:\.append\(|\.insert\(|\+=|=\s*\[\s*\.)", satir):
            yasa["V"].append(f"yönlendirici adı verilmiş yığına itiyor (görünmeyen yığın olabilir; `activePath`ten geç): `{satir.strip()[:90]}`")
    if satirlar(govde(r, "private func itmeYutuldu()")) != ["bekleyenSes = false"]:
        yasa["S"].append("`itmeYutuldu` sıradaki sesi düşürmüyor")
    for satir in r.split("\n"):
        m = re.search(r"\bif\s+(\w+Path)\.last\s*!=\s*(\.\w+)\s*\{\s*\1\.append\(\2\)\s*\}(.*)$", satir)
        if m and m.group(1) != "activePath" and not re.match(r"\s*else\s*\{\s*itmeYutuldu\(\)\s*\}\s*$", m.group(3)):
            yasa["S"].append(f"kendi korumalı «zaten üstte» satırı sesi düşürmüyor (`else {{ itmeYutuldu() }}` yok): `{satir.strip()[:90]}`")

    # ── M · Mağaza yerinde ───────────────────────────────────────────────────────────────────────────────
    pp = satirlar(govde(r, "func pushPurchase(tab: PurchaseTab = .subscriptions)"))
    if pp != ["if case .purchase = activePath.last { yerindeIste(.purchase(tab: tab)); return }",
              "triggerNavLoading()", "activePath.append(.purchase(tab: tab))"]:
        yasa["M"].append("`pushPurchase` Mağaza üstteyken sekmeyi yerinde istemiyor (ilk deyim: yerinde istek + dön; "
                         "sonra süre + itme) — aynı rota yutulur, yan menü › Store hiçbir şey yapmaz")
    pl = satirlar(govde(r, "func pushLeaderBoard(context: PageContext)"))
    if pl != ["if activePath.last == .leaderBoard(context: context) { yerindeIste(.leaderBoard(context: context)); return }",
              "triggerNavLoading()", "activePath.append(.leaderBoard(context: context))"]:
        yasa["M"].append("`pushLeaderBoard` aynı bağlamın tahtası üstteyken yerinde istemiyor (ilk deyim: yerinde istek + dön) — "
                         "dönem / modül değişmişken çevrimiçi sayacı · yan menü › Liderlik hiçbir şey yapmaz")
    if "struct YerindeIstek: Equatable { let ekran: Screen; let sira: Int }" not in r \
            or "@Published var yerindeIstek: YerindeIstek? = nil" not in r \
            or satirlar(govde(r, "private func yerindeIste(_ ekran: Screen)")) != [
                "yerindeIstekSirasi += 1", "yerindeIstek = YerindeIstek(ekran: ekran, sira: yerindeIstekSirasi)"]:
        yasa["M"].append("yerinde istek sıralı değil (tüketilmeyen eski istek aynı rotanın yenisini yutar)")
    # X367: üçüncü kaynak dünya İÇİNDE açık çipin aynı çağrısı (`ayniCipCagrisi`; nöbet `x366_yonlendirme_guard` Y yasası).
    if len(re.findall(r"\byerindeIstek\s*=(?!=)", r)) != 1 or len(re.findall(r"(?<!func )\byerindeIste\(", r)) != 3:
        yasa["M"].append("yerinde istek yönlendiricide tek yazıcıdan (`yerindeIste`) ve yalnız iki rota + aynı çip çağrısından gelmiyor")
    if MAGAZA_ISTEK not in magaza:
        yasa["M"].append("`PurchaseScreen` Mağaza isteğini yerinde tüketmiyor (`.onChange(of: router.yerindeIstek)`: "
                         "yalnız ekrandayken · yalnız kendi rotası · sıfırla · farklı sekmede şeridin titreşimi + hareketi)")
    if LIDER_ISTEK not in lider:
        yasa["M"].append("`LeaderBoard` tahta isteğini yerinde tüketmiyor (yalnız ekrandayken · yalnız kendi bağlamı · sıfırla · `basaDon`)")
    if satirlar(govde(lider, "private func basaDon()")) != BASA_DON:
        yasa["M"].append("`LeaderBoard.basaDon` girişteki hâle dönmüyor (dönem günlük · modül bağlamdan · ikon görünürlüğü; "
                         "aynıysa sessiz; değiştiyse titreşim + durum hareketi + filtre)")
    if "module = Self.ilkModul(context)" not in govde(lider, "private func setupInitialState()"):
        yasa["M"].append("`LeaderBoard` girişteki modülü `ilkModul`den okumuyor (başa dönüş ile giriş iki kaynak)")

    if satirlar(govde(magaza, "private func sekmeyiSec(_ tab: PurchaseTab)")) != SEKME_SEC \
            or not re.search(r"Button \{\s*sekmeyiSec\(tab\)\s*\}", magaza):
        yasa["M"].append("Mağaza'nın sekme geçişi tek yoldan değil (`sekmeyiSec`: şerit dokunuşu ve yerinde istek aynı his + hareket)")
    for ad_, kaynak in (("PurchaseScreen", magaza), ("LeaderBoard", lider)):
        if not re.search(r"\.onAppear \{\s*gorunurluk \+= 1", kaynak) or not re.search(r"\.onDisappear \{\s*gorunurluk -= 1", kaynak) \
                or "private var ekranda: Bool { gorunurluk > 0 }" not in kaynak or re.search(r"\bekranda\s*=(?!=)", kaynak):
            yasa["M"].append(f"`{ad_}` görünürlüğü SAYAÇLA tutmuyor (`onAppear` +1 · `onDisappear` −1 · `ekranda` = sayaç > 0): "
                             "bayrakta sırasız çift isteği yutar ya da görünmeyen kopya yanıtlar")

    # ── L · Clash lobisi ─────────────────────────────────────────────────────────────────────────────────
    giris = [m.start() for m in re.finditer(r"vm\.kuyrugaGir\(\)", lobi)]
    if len(giris) != 1:
        yasa["V1" if not giris else "L"].append(f"lobide `vm.kuyrugaGir()` {len(giris)} yerde (11-16: 1 tuş)")
    else:
        sonra = lobi[giris[0]:giris[0] + 400]
        m = re.search(r"^vm\.kuyrugaGir\(\)\s*\}\s*\n\s*\)\s*\n\s*(\.\w+\([^\n]*\))", sonra)
        if not m or m.group(1) != ".disabled(vm.yukleniyor || kuyrukBilinmiyor)":
            yasa["L"].append("kuyruğa giriş tuşu `.disabled(vm.yukleniyor || kuyrukBilinmiyor)` taşımıyor "
                             "(kuyruk durumu okunmadan basılabilir: sıradaki oyuncu ikinci kez girer)")
    kb = re.search(r"private var kuyrukBilinmiyor: Bool \{([^}]*)\}", lobi)
    if not kb or kb.group(1).strip() != "vm.queue == nil && vm.hata == nil":
        yasa["L"].append("`kuyrukBilinmiyor` `vm.queue == nil && vm.hata == nil` değil (cevap da hata da yokken kapalı; "
                         "hata tuşu açar: çıkmaz yok)")

    # ── Y · yürütme ─────────────────────────────────────────────────────────────────────────────────────
    y_ok = yurut(ham, yasa)

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x348_perde_itme:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x348_perde_itme: G {len(YIGINLAR)} yığın gözcülü · T süre itmesiz turda düşer · K kuruluş tek · "
          f"C çift itme kapısı `activePath`te, {ekleyen} ekleme kapıdan / korumalı, dışarıdan 0 ({taranan} dosya) · "
          f"A ağ son tarihe bağlı · S ses yalnız gezinmede · Y {y_ok}/{Y_VAKA + S_VAKA} vaka swiftc altında koştu "
          "(perde hiçbir yolda açık kalmaz) · "
          "M yerinde istek (Mağaza · Liderlik) · V yalnız görünen yığın · L lobi tuşu kuyruk okunmadan kapalı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
