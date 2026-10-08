#!/usr/bin/env python3
"""
BİLDİRİM KONU KORUMA NÖBETİ — ekrana girmek SIGNAL'i silemez (IOS-SIGNAL, 2026-10-02)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Ölçüldü (2026-10-02 00:4x, simülatör + kendi DB'm, `IOS-stats-sekil` DURUM):
Bildirim Ayarları'na DOKUNMADAN girmek yetiyordu —

    GET /notifications/preferences   (varsayılan satır doğar, SIGNAL var)
    +1,24 sn  POST allowedTopics [SYSTEM,MARKETPLACE,TRADE,SOCIAL]
    DB: SIGNAL YOK → Server `getEligibleUserIdsForCampaign({includeTopics:[SIGNAL]})`
        oyuncuyu düşürüyor.

İki kusur üst üsteydi: (1) kayıt listesi yalnız EKRANDAKİ beş anahtardan
kuruluyordu — ekranda olmayan konu her kayıtta siliniyordu; (2) "programatik
doldurma kaydetmesin" kilidi (`togglesHydrated`) toggle'larla AYNI `main.async`
bloğunda açılıyordu, `.onChange` ondan sonra koştuğu için kilit hiç tutmadı;
`.onDisappear` ise hiç kilit taşımıyordu.

═══ NE ÖLÇER ═════════════════════════════════════════════════════════════════
A · BİRİM TESTLERİ (metin taraması DEĞİL): `BildirimKonuKaydi.swift` +
    `BuyukHarf.swift` swiftc ile DERLENİR, ekranın yaşam döngüsünü birebir
    taklit eden benzetimle 17 senaryo KOŞTURULUR, her senaryonun POST listesi
    beklenenle karşılaştırılır:
      açılış → POST 0 · bir konu değişince yalnız o konu farkı · SIGNAL /
      MARKETING / bilinmeyen konu korunur · GET düşünce yazma 0 · onDisappear
      hidrasyonsuz yazma 0 · aç-kapa 0 · debounce + çıkış tek yazma · yazma
      düşünce kilit · harf duyarsız silme.
    DEDEKTÖR SINAVI: gömülü KUSURLU model (2026-10-02 öncesi davranış) aynı
    senaryolardan geçirilir; açılış POST'unu ve SIGNAL kaybını YAKALAMAZSA
    nöbet kördür → kırmızı.
B · BAĞLANTI: `NotificationsSettingsView` yazma ve okuma yolları gerçekten
    `BildirimKonuKaydi`dan geçiyor mu — POST gövdesi `govde`den, kayıt
    fonksiyonu `kayitGovdesi` kapısıyla başlıyor, debounce kapılı, çıkış
    kapılı yola gidiyor, kilit yalnız taze okumanın `onSuccess`inde açılıyor,
    okuma düşünce kilit kapanıyor, ekran listesi elle kurulmuyor. Uygulamada
    `createOrUpdateNotificationsPreferences(` çağıran TEK yer bu ekran
    (yeni bir yazıcı kapıyı atlayamaz).
C · KONU LİSTESİ EŞLİĞİ (KARAR 37 (b)): `NotificationType` ham değerleri
    (`All` hariç) = Server `prisma/schema.prisma` `enum NotificationTopic`;
    `BildirimKonuKaydi.ekranKonulari` ⊂ o enum. Server köprüyle bulunur
    (`tools/ortak/sunucu_koprusu.sh --yol`); bulunamazsa ÖLÇÜLEMEDİ = kırmızı.

Çıkış kodu: ihlal ya da ölçülemezlik varsa 1.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

MODEL = KOK / "CryptoHighway/ViewModel/Notifications/BildirimKonuKaydi.swift"
HARF = KOK / "CryptoHighway/Utils/BuyukHarf.swift"
EKRAN = KOK / "CryptoHighway/Components/Settings/NotificationsSettingsView.swift"
TUR = KOK / "CryptoHighway/Extensions&Enums/NotificationType.swift"
UYGULAMA = KOK / "CryptoHighway"


class Olculemedi(Exception):
    """Nöbet ölçüm YAPAMADI — bu bir başarı değil, bir körlüktür."""


# ═══ A · BENZETİM — ekranın yaşam döngüsü, `NotificationsSettingsView` ile birebir
#   onAppear     → önbellek YALNIZ çizilir (kilit kapalıysa)        `onbellek`
#   GET başarılı → `kayit.sunucuOkundu` → `ekranaCiz` → onChange      `oku`
#   GET düştü    → `kayit.kilitle()` + bekleyen iptal                 `okumaDustu`
#   dokunuş      → toggle değişir → onChange → `scheduleAutosave`     `dokun`/`push`
#   debounce     → `saveSettingsToBackend` (kapılı)                   `zaman`
#   yazma düştü  → `kayit.kilitle()` (+ yeniden okuma ayrı adım)      `yazmaDustu`
#   onDisappear  → bekleyen iptal + `saveSettingsToBackend` (kapılı)  `cik`
HARNESS = r'''
import Foundation

final class Benzetim {
    var kayit = BildirimKonuKaydi()
    var ekran = BildirimEkranHali(push: false, konular: [:])
    var postlar: [BildirimKayitGovdesi] = []
    var bekleyen = false
    init() {
        // `@State` varsayılanları: hepsi kapalı.
        for k in BildirimKonuKaydi.ekranKonulari { ekran.konular[k] = false }
    }
    func onChange() {
        bekleyen = false
        if kayit.kayitGovdesi(ekran: ekran) != nil { bekleyen = true }
    }
    func kaydet() {
        guard let g = kayit.kayitGovdesi(ekran: ekran) else { return }
        kayit.gonderildi(g)
        postlar.append(g)
    }
    func onbellek(_ push: Bool, _ konular: [String]) {
        guard !kayit.hidrasyonTamam else { return }
        ekran = BildirimKonuKaydi.ekranHali(push: push, konular: konular); onChange()
    }
    func oku(_ push: Bool, _ konular: [String]) {
        ekran = kayit.sunucuOkundu(push: push, konular: konular); onChange()
    }
    func okumaDustu() { kayit.kilitle(); bekleyen = false }
    func yazmaDustu() { kayit.kilitle() }
    func dokun(_ kod: String, _ deger: Bool) { ekran.konular[kod] = deger; onChange() }
    func push(_ deger: Bool) { ekran.push = deger; onChange() }
    func zaman() { if bekleyen { bekleyen = false; kaydet() } }
    func cik() { bekleyen = false; kaydet() }
}

func bas(_ ad: String, _ adimlar: (Benzetim) -> Void) {
    let b = Benzetim()
    adimlar(b)
    let ozet = b.postlar.map { "push=\($0.pushEnabled ? 1 : 0):" + $0.allowedTopics.joined(separator: ",") }
    print("SENARYO|\(ad)|\(b.postlar.count)|" + ozet.joined(separator: "||"))
}

let VARSAYILAN = ["SYSTEM", "MARKETPLACE", "TRADE", "SOCIAL", "SIGNAL"]

bas("S01_acilis_dokunussuz") { b in b.oku(true, VARSAYILAN); b.zaman(); b.cik() }
bas("S02_acilis_onbellekli") { b in b.onbellek(true, ["SYSTEM"]); b.oku(true, ["SYSTEM", "SIGNAL", "TRADE"]); b.zaman(); b.cik() }
bas("S03_tek_konu_kapat") { b in b.oku(true, VARSAYILAN); b.dokun("TRADE", false); b.zaman(); b.cik() }
bas("S04_tek_konu_ac") { b in b.oku(true, ["SIGNAL", "SYSTEM"]); b.dokun("SOCIAL", true); b.zaman() }
bas("S05_marketing_korunur") { b in b.oku(true, ["MARKETING", "SIGNAL", "TRADE"]); b.dokun("TRADE", false); b.zaman() }
bas("S06_marketing_eklenmez") { b in b.oku(true, ["SYSTEM", "SIGNAL"]); b.dokun("SYSTEM", false); b.zaman() }
bas("S07_bilinmeyen_korunur") { b in b.oku(true, ["SYSTEM", "YENI_KONU", "signal"]); b.dokun("TRADE", true); b.zaman() }
bas("S08_push_kapat") { b in b.oku(true, ["SYSTEM", "SIGNAL"]); b.push(false); b.zaman() }
bas("S09_get_dustu_cikis") { b in b.okumaDustu(); b.cik() }
bas("S10_get_dustu_onbellekli_cikis") { b in b.onbellek(true, ["SYSTEM", "TRADE"]); b.okumaDustu(); b.zaman(); b.cik() }
bas("S11_hidrasyonsuz_cikis_onbellekli") { b in b.onbellek(true, ["SYSTEM", "TRADE"]); b.zaman(); b.cik() }
bas("S12_hidrasyonsuz_cikis_bos") { b in b.zaman(); b.cik() }
bas("S13_ac_kapa") { b in b.oku(true, ["SYSTEM", "SIGNAL"]); b.dokun("TRADE", true); b.dokun("TRADE", false); b.zaman(); b.cik() }
bas("S14_debounce_ve_cikis_tek_yazma") { b in b.oku(true, VARSAYILAN); b.dokun("TRADE", false); b.zaman(); b.cik() ; b.cik() }
bas("S15_yazma_dustu_kilit") { b in b.oku(true, VARSAYILAN); b.dokun("TRADE", false); b.zaman(); b.yazmaDustu(); b.dokun("SOCIAL", false); b.zaman(); b.cik() }
bas("S16_yeniden_okuma_sonrasi") { b in b.oku(true, VARSAYILAN); b.dokun("TRADE", false); b.zaman(); b.yazmaDustu(); b.oku(true, ["SYSTEM", "TRADE", "SIGNAL"]); b.zaman(); b.cik() }
bas("S17_harf_duyarsiz_silme") { b in b.oku(true, ["trade", "SIGNAL"]); b.dokun("TRADE", false); b.zaman() }
'''

# Beklenen: (POST sayısı, [ (push, [konular]) ... ])
BEKLENEN: dict[str, tuple[int, list[tuple[int, list[str]]]]] = {
    "S01_acilis_dokunussuz": (0, []),
    "S02_acilis_onbellekli": (0, []),
    "S03_tek_konu_kapat": (1, [(1, ["SYSTEM", "MARKETPLACE", "SOCIAL", "SIGNAL"])]),
    "S04_tek_konu_ac": (1, [(1, ["SIGNAL", "SYSTEM", "SOCIAL"])]),
    "S05_marketing_korunur": (1, [(1, ["MARKETING", "SIGNAL"])]),
    "S06_marketing_eklenmez": (1, [(1, ["SIGNAL"])]),
    "S07_bilinmeyen_korunur": (1, [(1, ["SYSTEM", "YENI_KONU", "signal", "TRADE"])]),
    "S08_push_kapat": (1, [(0, ["SYSTEM", "SIGNAL"])]),
    "S09_get_dustu_cikis": (0, []),
    "S10_get_dustu_onbellekli_cikis": (0, []),
    "S11_hidrasyonsuz_cikis_onbellekli": (0, []),
    "S12_hidrasyonsuz_cikis_bos": (0, []),
    "S13_ac_kapa": (0, []),
    "S14_debounce_ve_cikis_tek_yazma": (1, [(1, ["SYSTEM", "MARKETPLACE", "SOCIAL", "SIGNAL"])]),
    "S15_yazma_dustu_kilit": (1, [(1, ["SYSTEM", "MARKETPLACE", "SOCIAL", "SIGNAL"])]),
    "S16_yeniden_okuma_sonrasi": (1, [(1, ["SYSTEM", "MARKETPLACE", "SOCIAL", "SIGNAL"])]),
    "S17_harf_duyarsiz_silme": (1, [(1, ["SIGNAL"])]),
}

# Kabul ölçütünün adları → senaryolar (rapor satırı).
KABUL = (
    ("açılış → POST 0", ("S01_acilis_dokunussuz", "S02_acilis_onbellekli")),
    ("bir konu değişince yalnız o konu farkı",
     ("S03_tek_konu_kapat", "S04_tek_konu_ac", "S08_push_kapat", "S17_harf_duyarsiz_silme")),
    ("SIGNAL/MARKETING/bilinmeyen korunur",
     ("S03_tek_konu_kapat", "S05_marketing_korunur", "S06_marketing_eklenmez", "S07_bilinmeyen_korunur")),
    ("GET düşünce yazma 0", ("S09_get_dustu_cikis", "S10_get_dustu_onbellekli_cikis")),
    ("onDisappear hidrasyonsuz yazma 0",
     ("S11_hidrasyonsuz_cikis_onbellekli", "S12_hidrasyonsuz_cikis_bos")),
    ("aç-kapa / tek yazma / yazma düşünce kilit",
     ("S13_ac_kapa", "S14_debounce_ve_cikis_tek_yazma", "S15_yazma_dustu_kilit",
      "S16_yeniden_okuma_sonrasi")),
)

# DEDEKTÖR SINAVI — 2026-10-02 öncesi davranış, aynı arayüzle: liste yalnız
# ekrandaki anahtarlardan kurulur, kilit yok (doldurma sonrası onChange yazar).
KUSURLU_MODEL = r'''
import Foundation
struct BildirimEkranHali: Equatable { var push: Bool; var konular: [String: Bool] }
struct BildirimKayitGovdesi: Equatable { let pushEnabled: Bool; let allowedTopics: [String] }
struct BildirimKonuKaydi {
    static let ekranKonulari = ["SYSTEM", "MARKETPLACE", "TRADE", "MARKETING", "SOCIAL"]
    var hidrasyonTamam: Bool { false }
    static func ekranHali(push: Bool, konular: [String]) -> BildirimEkranHali {
        let acik = Set(konular.map { $0.buyukHarf(.kod) })
        var h: [String: Bool] = [:]
        for k in ekranKonulari { h[k] = acik.contains(k) }
        return BildirimEkranHali(push: push, konular: h)
    }
    mutating func sunucuOkundu(push: Bool, konular: [String]) -> BildirimEkranHali {
        Self.ekranHali(push: push, konular: konular)
    }
    mutating func kilitle() {}
    func kayitGovdesi(ekran: BildirimEkranHali) -> BildirimKayitGovdesi? {
        BildirimKayitGovdesi(pushEnabled: ekran.push,
                             allowedTopics: Self.ekranKonulari.filter { ekran.konular[$0] == true })
    }
    mutating func gonderildi(_ govde: BildirimKayitGovdesi) {}
}
'''


def _swiftc() -> list[str]:
    if shutil.which("xcrun"):
        return ["xcrun", "swiftc"]
    s = shutil.which("swiftc")
    if not s:
        raise Olculemedi("`swiftc` bulunamadı (Xcode komut satırı araçları yok).")
    return [s]


def senaryolari_kos(model_kaynagi: str, etiket: str) -> dict[str, tuple[int, list[tuple[int, list[str]]]]]:
    """Modeli + BuyukHarf'ı swiftc ile derler, benzetimi koşar, senaryo → POST'lar."""
    if not HARF.exists():
        raise Olculemedi(f"{HARF.relative_to(KOK)} yok.")
    with tempfile.TemporaryDirectory(prefix="bildirim-konu-nobet-") as tmp:
        yol = Path(tmp)
        (yol / "BildirimKonuKaydi.swift").write_text(model_kaynagi, encoding="utf-8")
        shutil.copy(HARF, yol / "BuyukHarf.swift")
        (yol / "main.swift").write_text(HARNESS, encoding="utf-8")
        ikili = yol / "nobet"
        argv = _swiftc() + [
            "-target", "arm64-apple-macos14" if os.uname().machine == "arm64" else "x86_64-apple-macos14",
            "-module-cache-path", str(yol / "mc"),
            "-o", str(ikili),
            str(yol / "main.swift"), str(yol / "BildirimKonuKaydi.swift"), str(yol / "BuyukHarf.swift"),
        ]
        try:
            derleme = subprocess.run(argv, capture_output=True, text=True, timeout=300)
        except subprocess.TimeoutExpired:
            raise Olculemedi(f"[{etiket}] derleme zaman aşımı (300 sn).")
        if derleme.returncode != 0:
            raise Olculemedi(
                f"[{etiket}] derlenmedi (exit {derleme.returncode}). Ham çıktı:\n"
                + (derleme.stderr or "(stderr boş)")[-3000:]
            )
        kosum = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
        if kosum.returncode != 0:
            raise Olculemedi(
                f"[{etiket}] koşum düştü (exit {kosum.returncode}). Ham çıktı:\n"
                + (kosum.stderr or "(stderr boş)")[-3000:]
            )

    sonuc: dict[str, tuple[int, list[tuple[int, list[str]]]]] = {}
    for satir in kosum.stdout.splitlines():
        if not satir.startswith("SENARYO|"):
            continue
        _, ad, sayi, govdeler = satir.split("|", 3)
        postlar: list[tuple[int, list[str]]] = []
        for g in [x for x in govdeler.split("||") if x]:
            push, _, konular = g.partition(":")
            postlar.append((int(push.split("=")[1]), [k for k in konular.split(",") if k]))
        sonuc[ad] = (int(sayi), postlar)

    # VAKUM DALI — boş liste bir başarı değildir.
    beklenen = len(re.findall(r'^bas\("', HARNESS, re.M))
    if beklenen != len(BEKLENEN) or len(sonuc) != beklenen:
        raise Olculemedi(
            f"[{etiket}] {beklenen} senaryo (beklenen tablo {len(BEKLENEN)}), {len(sonuc)} okundu. "
            "Koşum sessizce yarıda kesilmiş olabilir."
        )
    return sonuc


def _yaz(p: list[tuple[int, list[str]]]) -> str:
    return " ; ".join(f"push={a} [{','.join(k)}]" for a, k in p) or "—"


def yasalari_uygula(s: dict) -> list[str]:
    ihlaller = []
    for ad, (sayi, postlar) in BEKLENEN.items():
        g_sayi, g_postlar = s[ad]
        if g_sayi != sayi or g_postlar != postlar:
            ihlaller.append(
                f"{ad}: POST {g_sayi} {_yaz(g_postlar)} — beklenen POST {sayi} {_yaz(postlar)}"
            )
    return ihlaller


# ═══ B · BAĞLANTI — ekran gerçekten bu kapıdan mı geçiyor ════════════════════
def _govde(kod: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{`in dengeli bloğu (yorumsuz kodda)."""
    m = re.search(imza, kod)
    if not m:
        return None
    i = kod.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(kod):
        c = kod[j]
        if c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i:j + 1]
        j += 1
    return None


def baglanti_denetle() -> tuple[list[str], list[str]]:
    """(ihlaller, ölçüm satırları)."""
    ihlal: list[str] = []
    olcum: list[str] = []
    if not EKRAN.exists():
        raise Olculemedi(f"{EKRAN.relative_to(KOK)} yok.")
    kod = yorumsuz(EKRAN.read_text(encoding="utf-8"))

    kaydet = _govde(kod, r"func\s+saveSettingsToBackend\s*\(")
    zamanla = _govde(kod, r"func\s+scheduleAutosave\s*\(")
    oku = _govde(kod, r"func\s+refreshBackendData\s*\(")
    cikis = _govde(kod, r"\.onDisappear\s*")
    acilis = _govde(kod, r"\.onAppear\s*")
    for ad, g in (("saveSettingsToBackend", kaydet), ("scheduleAutosave", zamanla),
                  ("refreshBackendData", oku), (".onDisappear", cikis), (".onAppear", acilis)):
        if g is None:
            raise Olculemedi(f"`{ad}` gövdesi ayrıştırılamadı — bağlantı ölçülemez.")

    # B1 · kayıt fonksiyonu kapıyla BAŞLAR ve gövde kapıdan gelir.
    kapi = re.search(r"guard\s+let\s+govde\s*=\s*kayit\.kayitGovdesi\(\s*ekran:\s*ekranHali\s*\)\s*else\s*\{\s*return\s*\}", kaydet)
    post = kaydet.find("createOrUpdateNotificationsPreferences(")
    if not kapi or post < 0 or kapi.start() > post:
        ihlal.append("B1 `saveSettingsToBackend` POST'tan ÖNCE `guard let govde = kayit.kayitGovdesi(ekran: ekranHali)` kapısından geçmiyor.")
    if not re.search(r"allowedTopics:\s*govde\.allowedTopics\b", kaydet):
        ihlal.append("B1 POST `allowedTopics` `govde.allowedTopics` değil — liste ekrandan ya da başka yerden kuruluyor (konu süzgeci).")
    if not re.search(r"pushEnabled:\s*govde\.pushEnabled\b", kaydet):
        ihlal.append("B1 POST `pushEnabled` `govde.pushEnabled` değil.")
    if "kayit.gonderildi(govde)" not in kaydet:
        ihlal.append("B1 `kayit.gonderildi(govde)` yok — debounce ve çıkış aynı farkı iki kez yazar.")
    # B2 · ekran listesi elle kurulmaz (yorum değil KOD).
    if re.search(r'\.append\(\s*"(SYSTEM|MARKETPLACE|TRADE|MARKETING|SOCIAL|SIGNAL)"', kod):
        ihlal.append("B2 ekran dosyasında konu listesi elle kuruluyor (`.append(\"…\")`) — sunucu listesi korunmaz.")
    # B3 · debounce kapılı.
    if not re.search(r"guard\s+kayit\.kayitGovdesi\(\s*ekran:\s*ekranHali\s*\)\s*!=\s*nil\s+else\s*\{\s*return\s*\}", zamanla):
        ihlal.append("B3 `scheduleAutosave` `kayit.kayitGovdesi` kapısı olmadan zamanlayıcı kuruyor (açılış doldurması POST atar).")
    # B4 · çıkış yalnız kapılı yola gider.
    if "createOrUpdateNotificationsPreferences(" in cikis or "saveSettingsToBackend()" not in cikis:
        ihlal.append("B4 `.onDisappear` kapılı `saveSettingsToBackend()` yerine doğrudan yazıyor ya da hiç kaydetmiyor.")
    # B5 · kilit YALNIZ taze okumanın onSuccess'inde açılır.
    acan = len(re.findall(r"kayit\.sunucuOkundu\(", kod))
    basari = _govde(oku, r"onSuccess:\s*")
    if acan != 1 or basari is None or "kayit.sunucuOkundu(" not in basari:
        ihlal.append(f"B5 kilit açan `kayit.sunucuOkundu(` {acan} yerde; tek yer `refreshBackendData` onSuccess olmalı (önbellek kilidi açmaz).")
    if "sunucuOkundu" in acilis:
        ihlal.append("B5 `.onAppear` önbellekten kilidi açıyor — önbellek bu ekranın kendi yazdıklarını bilmez.")
    # B6 · okuma düşünce kilit kapanır.
    hata = _govde(oku, r"onFailure:\s*")
    if hata is None or "kayit.kilitle()" not in hata:
        ihlal.append("B6 tercih GET'i düşünce `kayit.kilitle()` yok — düşmüş okumadan sonra yazma olabilir.")
    # B7 · yazma düşünce kilit kapanır.
    if not re.search(r"onFailure:\s*\{[^}]*kayit\.kilitle\(\)", kaydet):
        ihlal.append("B7 POST düşünce `kayit.kilitle()` yok — sunucu gerçeği gelmeden yeniden yazılabilir.")
    # B8 · eski bayrak geri gelmedi.
    if "togglesHydrated" in kod:
        ihlal.append("B8 `togglesHydrated` bayrağı geri geldi — kilit bir bayrağın SIRASINA bağlanamaz (ölçülen kusur).")

    # B9 · yazıcı sayımı — uygulamada tercih POST'unu çağıran tek yer bu ekran.
    yazicilar = []
    for p in sorted(UYGULAMA.rglob("*.swift")):
        if p.name in ("NotificationsPreferencesViewModel.swift", "NotificationsPreferencesService.swift"):
            continue
        n = len(re.findall(r"\.createOrUpdateNotificationsPreferences\(",
                           yorumsuz(p.read_text(encoding="utf-8", errors="ignore"))))
        if n:
            yazicilar.append((p.relative_to(KOK).as_posix(), n))
    if yazicilar != [(EKRAN.relative_to(KOK).as_posix(), 1)]:
        ihlal.append(f"B9 tercih POST'u çağıran yerler {yazicilar} — tek yazıcı `NotificationsSettingsView` (1) olmalı; "
                     "yeni yazıcı `BildirimKonuKaydi` kapısını atlar.")
    if not yazicilar:
        raise Olculemedi("B9 tercih POST'u çağıran hiçbir yer bulunamadı — tarama kör.")
    olcum.append(f"bağlantı 9 kural · yazıcı {sum(n for _, n in yazicilar)} ({yazicilar[0][0].split('/')[-1]})")
    return ihlal, olcum


# ═══ C · KONU LİSTESİ EŞLİĞİ — Server enum'u tek kaynak ══════════════════════
def sunucu_konulari() -> set[str]:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    yol = Path(r.stdout.strip()) if r.returncode == 0 and r.stdout.strip() else None
    sema = yol / "prisma/schema.prisma" if yol else None
    if sema is None or not sema.exists():
        raise Olculemedi("Server şeması bulunamadı (köprü: "
                         f"{(r.stderr or r.stdout).strip() or 'yol yok'}) — konu listesi eşliği ölçülemez.")
    m = re.search(r"enum\s+NotificationTopic\s*\{([^}]*)\}", sema.read_text(encoding="utf-8"))
    if not m:
        raise Olculemedi("Server şemasında `enum NotificationTopic` yok — eşlik ölçülemez.")
    konular = {s.strip() for s in m.group(1).splitlines() if re.fullmatch(r"\s*[A-Z_]+\s*", s)}
    if len(konular) < 4:
        raise Olculemedi(f"Server enum'u {len(konular)} konu — ayrıştırma şüpheli (vakum).")
    return konular


def esllik_denetle() -> tuple[list[str], list[str]]:
    ihlal: list[str] = []
    sunucu = sunucu_konulari()
    if not TUR.exists():
        raise Olculemedi(f"{TUR.relative_to(KOK)} yok.")
    tur = yorumsuz(TUR.read_text(encoding="utf-8"))
    ham = set(re.findall(r'case\s+\w+\s*=\s*"([^"]+)"', tur)) - {"All"}
    if not ham:
        raise Olculemedi("NotificationType vakaları okunamadı.")
    if ham != sunucu:
        ihlal.append(f"C1 NotificationType ≠ Server NotificationTopic — eksik {sorted(sunucu - ham)} · fazla {sorted(ham - sunucu)} "
                     "(KARAR 37 (b): tür listesi sunucunun konu listesiyle aynıdır).")
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    m = re.search(r"static\s+let\s+ekranKonulari\s*=\s*\[([^\]]*)\]", model)
    ekran = set(re.findall(r'"([^"]+)"', m.group(1))) if m else set()
    if not ekran:
        raise Olculemedi("`BildirimKonuKaydi.ekranKonulari` okunamadı.")
    if not ekran <= sunucu:
        ihlal.append(f"C2 ekran konuları Server'da yok: {sorted(ekran - sunucu)}.")
    korunan = sorted(sunucu - ekran)
    return ihlal, [f"Server konuları {len(sunucu)} · NotificationType {len(ham)} · ekranda {len(ekran)} · yalnız korunan {korunan}"]


def main() -> int:
    if not MODEL.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {MODEL.relative_to(KOK)} yok.")
        return 1

    # İki derleme (kusurlu + gerçek) birbirinden bağımsız — paralel koşar;
    # nöbet süresi swiftc'nin iki turu değil biri kadar olur.
    with ThreadPoolExecutor(max_workers=2) as havuz:
        k_is = havuz.submit(senaryolari_kos, KUSURLU_MODEL, "dedektör sınavı")
        g_is = havuz.submit(senaryolari_kos, MODEL.read_text(encoding="utf-8"), MODEL.name)

    # ── DEDEKTÖR SINAVI: kusurlu model yakalanıyor mu?
    try:
        kusurlu = k_is.result()
    except Olculemedi as e:
        print(f"🔴 DEDEKTÖR SINAVI ÖLÇÜLEMEDİ: {e}")
        return 1
    sinav = yasalari_uygula(kusurlu)
    yakalanan = {i.split(":")[0] for i in sinav}
    if not {"S01_acilis_dokunussuz", "S03_tek_konu_kapat", "S09_get_dustu_cikis"} <= yakalanan:
        print("🔴 DEDEKTÖR KÖR: 2026-10-02 öncesi davranış (ekran-yalnız liste, kilitsiz) açılış POST'u,")
        print(f"   SIGNAL kaybı ve düşmüş okumada yazmayı birlikte yakalamadı (yakalanan: {sorted(yakalanan)}).")
        return 1

    # ── A · ASIL ÖLÇÜM
    try:
        gercek = g_is.result()
        b_ihlal, b_olcum = baglanti_denetle()
        c_ihlal, c_olcum = esllik_denetle()
    except Olculemedi as e:
        print(f"🔴 ÖLÇÜLEMEDİ: {e}")
        return 1

    ihlaller = yasalari_uygula(gercek) + b_ihlal + c_ihlal
    if ihlaller:
        print(f"🔴 BİLDİRİM KONU KORUMASI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ BİLDİRİM KONU KORUMASI TEMİZ — {len(gercek)} senaryo · gerçek Swift derlendi ve koşturuldu")
    for ad, adlar in KABUL:
        print(f"   · {ad}: {len(adlar)}/{len(adlar)}")
    print(f"   · dedektör sınavı: kusurlu model {len(sinav)} senaryoda yakalandı")
    for satir in b_olcum + c_olcum:
        print(f"   · {satir}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
