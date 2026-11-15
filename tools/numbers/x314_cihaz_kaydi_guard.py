#!/usr/bin/env python3
"""X314 CİHAZ KAYDI YARIŞI NÖBETİ — TF 2017 son doğrulama (2026-11-15)

Kanıt: `TF-2017-kanit/x303-kare/x303-1a-sim-gunlugu.txt` — 21:14:51 «APNS device token not set …
Declining request for FCM Token»; o oturumda `POST /notifications/devices/register` yok.
Kök: kök göründüğünde `registerCurrentDevice` APNs token'ından önce koşuyor, FCM token vermiyor,
`messaging(_:didReceiveRegistrationToken:)` boş → cihaz o oturumda hiç kaydolmuyor.

  P · Saf kapı `CihazKaydiKapisi` (swiftc probe): token gecikse de gelince kayıt denenir · aynı
      hesap + token + dil yazıldıysa ikinci istek YOK · dil / token / hesap değişince yeniden ·
      oturum yok, izin yok, kayıt sürüyor, boş token → denenmez.
  T · Tetik: `didReceiveRegistrationToken` boş token'da çıkar, ana kuyrukta
      `NotificationsDevicesViewModel.shared?.fcmTokenGeldi(fcmToken)` çağırır.
  K · `fcmTokenGeldi`: izin kümesi `requestPermissionAndRegister` ile aynı
      (`.authorized, .provisional, .ephemeral`), izin İSTEMEZ; kapı `CihazKaydiKapisi.yenidenDene`
      (`sonYazilanKayit` · `isRegistering`); yol mevcut `registerCurrentDevice()`.
  Y · Yazılan anahtar: `registerCurrentDevice` başarıda `sonYazilanKayit`ı isteğin kendi
      token + diliyle yazar; çıkışta (`cikistaCihazIptalEtBestEffort`) sıfırlanır.
  D · Açılışta token gelişi ile kök görünüşü yarışır: `registerCurrentDevice` aynı anahtar yazıldıysa
      istek atmaz (`istekGerekli`; anahtarsızsa bugünkü gibi atar).
  U · Yeni uç / sözleşme yok: `createDeviceToken(` VM'de tek çağrı.
  V · Vakum: dosyalar okunur, swiftc derler; bakamadım ≠ ihlal yok.

`SK_X314_KOK=<kök>` ile depo başka kökten okunur.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X314_KOK") or Path(__file__).resolve().parents[2])
KAPI = KOK / "CryptoHighway/ViewModel/Notifications/CihazKaydiKapisi.swift"
VM = KOK / "CryptoHighway/ViewModel/Notifications/NotificationsDevicesViewModel.swift"
APP = KOK / "CryptoHighway/AppDelegate.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = r'''
@main struct Probe {
    static func main() {
        let a = CihazKaydiKapisi.anahtar(uid: "u1", fcmToken: "tok", dil: "tr-TR")
        func y(_ k: String?, _ son: String?, _ izin: Bool = true, _ suruyor: Bool = false) -> String {
            CihazKaydiKapisi.yenidenDene(anahtar: k, sonYazilan: son, izinli: izin, kayitSuruyor: suruyor) ? "1" : "0"
        }
        var s: [String] = []
        s.append("gecikme=" + y(a, nil))
        s.append("ayni=" + y(a, a))
        s.append("dil=" + y(CihazKaydiKapisi.anahtar(uid: "u1", fcmToken: "tok", dil: "en-US"), a))
        s.append("token=" + y(CihazKaydiKapisi.anahtar(uid: "u1", fcmToken: "tok2", dil: "tr-TR"), a))
        s.append("hesap=" + y(CihazKaydiKapisi.anahtar(uid: "u2", fcmToken: "tok", dil: "tr-TR"), a))
        s.append("oturumyok=" + y(CihazKaydiKapisi.anahtar(uid: nil, fcmToken: "tok", dil: "tr-TR"), nil))
        s.append("bosuid=" + y(CihazKaydiKapisi.anahtar(uid: "", fcmToken: "tok", dil: "tr-TR"), nil))
        s.append("bostoken=" + y(CihazKaydiKapisi.anahtar(uid: "u1", fcmToken: "", dil: "tr-TR"), nil))
        s.append("izinsiz=" + y(a, nil, false))
        s.append("suruyor=" + y(a, nil, true, true))
        func g(_ k: String?, _ son: String?) -> String { CihazKaydiKapisi.istekGerekli(anahtar: k, sonYazilan: son) ? "1" : "0" }
        s.append("istek_ilk=" + g(a, nil))
        s.append("istek_ayni=" + g(a, a))
        s.append("istek_dil=" + g(CihazKaydiKapisi.anahtar(uid: "u1", fcmToken: "tok", dil: "en-US"), a))
        s.append("istek_anahtarsiz=" + g(nil, a))
        print(s.joined(separator: " "))
    }
}
'''
BEKLENEN = ("gecikme=1 ayni=0 dil=1 token=1 hesap=1 oturumyok=0 bosuid=0 bostoken=0 izinsiz=0 suruyor=0 istek_ilk=1 istek_ayni=0 istek_dil=1 istek_anahtarsiz=1")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def probe(ihlal: list[str]) -> bool:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory() as d:
        (Path(d) / "probe.swift").write_text(PROBE, encoding="utf-8")
        cikti = Path(d) / "probe"
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(KAPI), str(Path(d) / "probe.swift"),
                                "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            print("⚪ V · swiftc koşmadı: %s" % e)
            return False
        if r.returncode != 0:
            h = [l for l in r.stderr.splitlines() if "error:" in l] or ["?"]
            ihlal.append("P · kapı tek başına derlenmedi: " + h[0][-200:])
            return True
        k = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
        if k.stdout.strip() != BEKLENEN:
            ihlal.append("P · vektörler: %s (beklenen %s)" % (k.stdout.strip(), BEKLENEN))
    return True


def main() -> int:
    eksik = [p for p in (KAPI, VM, APP) if not p.is_file()]
    if eksik:
        print("⚪ V · okunamadı: " + ", ".join(str(p) for p in eksik))
        return 2
    ihlal: list[str] = []
    if not probe(ihlal):
        return 2

    app = yorumsuz(APP.read_text(encoding="utf-8"))
    tetik = govde(app, "didReceiveRegistrationToken fcmToken: String?")
    if not tetik:
        ihlal.append("T · `didReceiveRegistrationToken` gövdesi yok")
    else:
        if not re.search(r"guard let fcmToken, !fcmToken\.isEmpty else \{ return \}", tetik):
            ihlal.append("T · boş / nil token'da çıkış yok")
        if not re.search(r"DispatchQueue\.main\.async \{\s*NotificationsDevicesViewModel\.shared\?\.fcmTokenGeldi\(fcmToken\)\s*\}", tetik):
            ihlal.append("T · token gelişi ana kuyrukta `fcmTokenGeldi(fcmToken)`a gitmiyor")

    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    fn = govde(vm, "func fcmTokenGeldi(_ fcmToken: String)")
    if not fn:
        ihlal.append("K · `fcmTokenGeldi` yok")
    else:
        if "case .authorized, .provisional, .ephemeral: izinli = true" not in fn or "default: izinli = false" not in fn:
            ihlal.append("K · izin kümesi `requestPermissionAndRegister` ile aynı değil")
        if re.search(r"requestAuthorization|askForPermission|requestPermissionAndRegister|onNotDetermined", fn):
            ihlal.append("K · token gelişi izin istiyor / izin akışına giriyor")
        if not re.search(r"guard CihazKaydiKapisi\.yenidenDene\(\s*anahtar: anahtar, sonYazilan: Self\.sonYazilanKayit,\s*izinli: izinli, kayitSuruyor: self\.isRegistering\s*\) else \{ return \}", fn):
            ihlal.append("K · kapı `yenidenDene(anahtar · sonYazilanKayit · izinli · isRegistering)` değil")
        if not re.search(r"uid: FirebaseAuthService\.shared\.currentUser\?\.uid,\s*fcmToken: fcmToken,\s*dil: AppLocale\.pushLocale\(\)", fn):
            ihlal.append("K · anahtar hesap + gelen token + push dilinden kurulmuyor")
        if fn.count("self.registerCurrentDevice()") != 1:
            ihlal.append("K · yol mevcut `registerCurrentDevice()` (tek çağrı) değil")

    kayit = govde(vm, "func registerCurrentDevice()")
    if not re.search(r"let anahtar = CihazKaydiKapisi\.anahtar\(uid: authService\.currentUser\?\.uid, fcmToken: fcmToken, dil: locale\)", kayit) \
            or ".map { ($0, anahtar) }" not in kayit:
        ihlal.append("Y · istek kendi token + diliyle anahtar taşımıyor")
    if "let sonYazilan = Self.sonYazilanKayit" not in kayit or not re.search(
            r"guard CihazKaydiKapisi\.istekGerekli\(anahtar: anahtar, sonYazilan: sonYazilan\) else \{\s*return Empty\(\)\.eraseToAnyPublisher\(\)\s*\}", kayit):
        ihlal.append("D · aynı hesap + token + dil yazıldıysa `registerCurrentDevice` ikinci isteği atıyor (açılış yarışı çift kayıt)")
    if not re.search(r"receiveValue: \{ \[weak self\] \(response, yazilanAnahtar\) in\s*Self\.sonYazilanKayit = yazilanAnahtar", kayit):
        ihlal.append("Y · başarıda `sonYazilanKayit` yazılmıyor")
    if re.search(r"sonYazilanKayit\s*=", fn or ""):
        ihlal.append("Y · anahtar istek başarısından önce yazılıyor (düşen kayıt tekrar denenmez)")
    cikis = govde(vm, "static func cikistaCihazIptalEtBestEffort()")
    if "sonYazilanKayit = nil" not in cikis:
        ihlal.append("Y · çıkışta `sonYazilanKayit` sıfırlanmıyor")

    if vm.count("createDeviceToken(") != 1:
        ihlal.append("U · `createDeviceToken(` VM'de %d çağrı (tek olmalı)" % vm.count("createDeviceToken("))

    if ihlal:
        print("🔴 x314_cihaz_kaydi_guard — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   " + s)
        return 1
    print("🟢 x314_cihaz_kaydi_guard — P (14 vektör) · T · K · Y · D · U")
    return 0


if __name__ == "__main__":
    sys.exit(main())
