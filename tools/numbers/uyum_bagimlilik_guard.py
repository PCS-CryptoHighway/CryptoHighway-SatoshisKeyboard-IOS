#!/usr/bin/env python3
"""
UYUM BAĞIMLILIK NÖBETİ — üçüncü-taraf SDK yasağı · FirebaseAnalytics linksiz · gizlilik manifesti ·
cihaz modeli ve seri numarası toplanmaz (2026-09-10)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Gizlilik politikası yazılı söz veriyor: "no third-party analytics, advertising,
or tracking SDKs". Kod bu sözü bugün TUTUYOR: project.pbxproj'de
linkli SwiftPM ürünleri Firebase Auth/Core/Storage/Messaging + GoogleSignIn +
Lottie + LightweightCharts + Kingfisher'dan ibaret; FirebaseAnalytics linkli
değil; GoogleService-Info IS_ANALYTICS_ENABLED=false;
PrivacyInfo.xcprivacy tracking=false; kodda cihaz modeli ya da
seri numarası toplayan tek satır yok. Ama dördü de "pbxproj elle
okunuyor"du — el bir kapı değildir. Bir "sadece çöküş raporu için" SDK'sı ya da
bir "hangi modelde takılıyor" satırı gizlilik formunu tek commit'te yalana çevirir.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  SDK: pbxproj'deki her XCSwiftPackageProductDependency.productName İZİN
      kümesinde; her XCRemoteSwiftPackageReference.repositoryURL İZİN_REPO
      kümesinde; ad/URL YASAK kalıbı taşımaz; Podfile/Cartfile yok.
  Y2  FIREBASE: Firebase* ürünleri ⊆ {Auth, Core, Storage, Messaging};
      Swift'te `import FirebaseAnalytics` / `Analytics.logEvent(` /
      `setAnalyticsCollectionEnabled` 0; GoogleService-Info.plist
      IS_ANALYTICS_ENABLED = false.
  Y3  MANİFEST: PrivacyInfo.xcprivacy NSPrivacyTracking=false, tracking
      domain 0, her toplanan tipin Tracking=false, toplanan tip kümesi BEYAN
      dışına çıkmaz, erişilen API kategorileri API_BEYAN dışına çıkmaz.
      Yeni tip = politika EN+TR + ASC formu AYNI commit'te → önce bu liste.
  Y4  CİHAZ MODELİ: Swift (yorumsuz) model okuyan çağrı 0 (utsname ·
      sysctlbyname · hw.machine · UIDevice.current.model · localizedModel ·
      modelIdentifier · deviceModel · machineIdentifier). Toplanacaksa
      sözleşme yorumu + EN/TR politika + PrivacyInfo + ASC formu aynı
      commit'te — bu nöbet o commit'te BİLİNÇLİ açılır.
  Y5  SERİ NO: Swift (yorumsuz) serialNumber · IOPlatformSerialNumber ·
      kIOPlatformSerialNumberKey · kIOPlatformUUIDKey · IOServiceMatching ·
      import IOKit · UDID 0 — ASLA.
  VAKUM: Swift < 300 dosya · ürün < 5 · manifest yok/çözülemez · kümeler boş → exit 2.
"""
import plistlib
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
PBX = KOK / "CryptoHighway.xcodeproj/project.pbxproj"
MANIFEST = KAYNAK / "PrivacyInfo.xcprivacy"
GOOGLE = KAYNAK / "GoogleService-Info.plist"

IZIN = {
    "FirebaseAuth", "FirebaseCore", "FirebaseStorage", "FirebaseMessaging",
    "GoogleSignIn", "GoogleSignInSwift", "Lottie", "LightweightCharts", "Kingfisher",
}
FIREBASE_IZIN = {"FirebaseAuth", "FirebaseCore", "FirebaseStorage", "FirebaseMessaging"}
IZIN_REPO = {
    "github.com/onevcat/Kingfisher",
    "github.com/google/GoogleSignIn-iOS",
    "github.com/firebase/firebase-ios-sdk",
    "github.com/SVGKit/SVGKit",              # referans var, ürün linkli değil
    "github.com/tradingview/LightweightChartsIOS",
    "github.com/airbnb/lottie-spm",
}
YASAK = re.compile(
    r"analytics|admob|mobileads|crashlytics|appsflyer|adjust|amplitude|mixpanel|"
    r"\bsegment\b|facebook|fbsdk|\bbranch\b|singular|sentry|bugsnag|onesignal|braze|"
    r"clevertap|appmeasurement|tracking|firebaseperformance|inappmessaging|remoteconfig",
    re.I,
)
BEYAN = {
    "NSPrivacyCollectedDataTypeEmailAddress", "NSPrivacyCollectedDataTypeUserID",
    "NSPrivacyCollectedDataTypeProductInteraction", "NSPrivacyCollectedDataTypeName",
    "NSPrivacyCollectedDataTypePurchaseHistory", "NSPrivacyCollectedDataTypeOtherDiagnosticData",
    "NSPrivacyCollectedDataTypeCrashData", "NSPrivacyCollectedDataTypeDeviceID",
}
API_BEYAN = {"NSPrivacyAccessedAPICategoryUserDefaults", "NSPrivacyAccessedAPICategorySystemBootTime"}
ANALITIK = re.compile(r"import FirebaseAnalytics|\bAnalytics\.logEvent\(|setAnalyticsCollectionEnabled")
MODEL = re.compile(
    r"\butsname\b|sysctlbyname|hw\.machine|UIDevice\.current\.model|localizedModel|"
    r"modelIdentifier|deviceModel|machineIdentifier"
)
SERI = re.compile(
    r"serialNumber|IOPlatformSerialNumber|kIOPlatformSerialNumberKey|kIOPlatformUUIDKey|"
    r"IOServiceMatching|import IOKit|\bUDID\b|\budid\b"
)


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def swift_dosyalari():
    return [p for p in KAYNAK.rglob("*.swift") if not any(b.startswith(".") for b in p.parts)]


def main() -> int:
    if not IZIN or not IZIN_REPO or not BEYAN or not YASAK.pattern:
        print("🔴 VAKUM: izin/beyan kümeleri boş — nöbet ÖLÇMÜYOR"); return 2
    for p in (PBX, MANIFEST, GOOGLE):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p); return 2
    swift = swift_dosyalari()
    if len(swift) < 300:
        print("🔴 VAKUM: %d Swift dosyası" % len(swift)); return 2
    ihlal = []

    # ── Y1 · Y2 pbxproj ────────────────────────────────────────────────────
    pbx = PBX.read_text(encoding="utf-8")
    # Yalnız SwiftPM ürün bağımlılıkları bölümü — uygulama hedefinin kendi
    # `productName = CryptoHighway;` satırı bir SDK değildir (ilk koşumda yakalandı).
    b0 = pbx.find("/* Begin XCSwiftPackageProductDependency section */")
    b1 = pbx.find("/* End XCSwiftPackageProductDependency section */")
    if b0 < 0 or b1 < b0:
        print("🔴 VAKUM: pbxproj'de XCSwiftPackageProductDependency bölümü yok"); return 2
    urunler = sorted(set(re.findall(r"^\s*productName = ([A-Za-z0-9_.-]+);", pbx[b0:b1], re.M)))
    repolar = sorted(set(re.findall(r'repositoryURL = "https?://([^"]+?)(?:\.git)?";', pbx)))
    if len(urunler) < 5:
        print("🔴 VAKUM: pbxproj'de %d SwiftPM ürünü çözüldü" % len(urunler)); return 2
    for u in urunler:
        if u not in IZIN:
            ihlal.append("Y1 linkli ürün izin dışı: `%s` (gizlilik politikası: üçüncü-taraf SDK yok)" % u)
        if YASAK.search(u):
            ihlal.append("Y1 linkli ürün analitik/reklam/izleme kalıbı taşıyor: `%s`" % u)
    for r in repolar:
        if r not in IZIN_REPO:
            ihlal.append("Y1 paket deposu izin dışı: %s" % r)
        if YASAK.search(r):
            ihlal.append("Y1 paket deposu analitik/reklam/izleme kalıbı taşıyor: %s" % r)
    for ad in ("Podfile", "Cartfile"):
        if (KOK / ad).exists():
            ihlal.append("Y1 %s var — SwiftPM dışı bağımlılık kanalı açıldı" % ad)
    fb = {u for u in urunler if u.startswith("Firebase")}
    if not fb & {"FirebaseAuth", "FirebaseCore"}:
        print("🔴 VAKUM: Firebase Auth/Core linkli görünmüyor — çözümleme bozuk"); return 2
    for u in sorted(fb - FIREBASE_IZIN):
        ihlal.append("Y2 Firebase ürünü Auth/Core/Storage/Messaging dışında: `%s`" % u)
    for f in swift:
        m = ANALITIK.search(yorumsuz(f.read_text(encoding="utf-8", errors="replace")))
        if m:
            ihlal.append("Y2 %s `%s` — FirebaseAnalytics kullanımı" % (f.name, m.group(0)))
    try:
        g = plistlib.loads(GOOGLE.read_bytes())
    except Exception:
        print("🔴 VAKUM: GoogleService-Info.plist çözülemedi"); return 2
    if g.get("IS_ANALYTICS_ENABLED") is not False:
        ihlal.append("Y2 GoogleService-Info IS_ANALYTICS_ENABLED false değil")

    # ── Y3 manifest ────────────────────────────────────────────────────────
    try:
        mf = plistlib.loads(MANIFEST.read_bytes())
    except Exception:
        print("🔴 VAKUM: PrivacyInfo.xcprivacy çözülemedi"); return 2
    tipler = mf.get("NSPrivacyCollectedDataTypes") or []
    if len(tipler) < 3:
        print("🔴 VAKUM: manifestte %d toplanan tip" % len(tipler)); return 2
    if mf.get("NSPrivacyTracking") is not False:
        ihlal.append("Y3 NSPrivacyTracking false değil — izleme beyanı açıldı")
    if mf.get("NSPrivacyTrackingDomains"):
        ihlal.append("Y3 NSPrivacyTrackingDomains dolu: %d alan" % len(mf["NSPrivacyTrackingDomains"]))
    for t in tipler:
        ad = t.get("NSPrivacyCollectedDataType", "?")
        if ad not in BEYAN:
            ihlal.append("Y3 beyan dışı toplanan tip `%s` — politika EN+TR + ASC formu aynı commit'te güncellenmeli" % ad)
        if t.get("NSPrivacyCollectedDataTypeTracking") is not False:
            ihlal.append("Y3 `%s` Tracking=true" % ad)
    for a in mf.get("NSPrivacyAccessedAPITypes") or []:
        kat = a.get("NSPrivacyAccessedAPIType", "?")
        if kat not in API_BEYAN:
            ihlal.append("Y3 beyan dışı erişilen API kategorisi `%s`" % kat)

    # ── Y4 · Y5 Swift ──────────────────────────────────────────────────────
    for f in swift:
        k = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        m = MODEL.search(k)
        if m:
            ihlal.append("Y4 %s `%s` — cihaz modeli okunuyor; politika EN+TR + PrivacyInfo + ASC formu AYNI commit'te (anayasa §4.4)" % (f.name, m.group(0)))
        m = SERI.search(k)
        if m:
            ihlal.append("Y5 %s `%s` — seri numarası/kalıcı donanım kimliği ASLA (anayasa §4.3)" % (f.name, m.group(0)))

    if ihlal:
        print("🔴 UYUM BAĞIMLILIK: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ UYUM BAĞIMLILIK TEMİZ — %d linkli ürün izinli · Firebase %s · analitik 0 · manifest tracking=false (%d tip) · %d Swift'te model/seri 0"
          % (len(urunler), "/".join(sorted(u.replace("Firebase", "") for u in fb)), len(tipler), len(swift)))
    return 0


if __name__ == "__main__":
    # KEŞİF İMZASI TEK PARÇA: `_kod = main(); sys.exit(_kod)` kuyruğu
    # MUTASYON KOŞUCULARININ imzasıdır ve bu dosya bir NÖBETTİR. Parçalı
    # kuyruk yüzünden `nobetler.sh` onu 2026-09-12'ye kadar hiç koşmadı.
    sys.exit(main())
