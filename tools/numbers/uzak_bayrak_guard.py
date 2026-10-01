#!/usr/bin/env python3
"""
UZAK BAYRAK NÖBETİ — sunucu bayrağına bağlı yüzey derleme sabitiyle AÇIK KALAMAZ (19.7, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`FeatureGate.riftSurfaceEnabled = true` bir SABİTTİ; "sunucu bayrağı açıkken true
yapılır" sözü YORUMDA yaşıyordu. 2026-09-10 prod ölçümü: `PHOTON_ENABLED`
enabled=false — sabit true kalmıştı; GamesHub iki haftadır 404 alan bir Rift
kartı çiziyordu ("oyuncu gidemeyeceği bir yere davet edilir", `a5b1ad2` emsali).
Yüzey artık sunucunun bayrağını OKUR (`RemoteConfigManager.isEnabled`, varsayılan
REDDET); sunucu kapatınca kart "dövülüyor"a döner, açınca build beklemeden canlanır.

═══ YASALAR (çapraz depo, worktree ÖNCE) ═════════════════════════════════════
  Y1  Sunucu-bayraklı her yüzey kapısı (`clashSurfaceEnabled` · `riftSurfaceEnabled`)
      `static var … : Bool { RemoteConfigManager.shared.isEnabled(<anahtar>) }` ŞEKLİNDE —
      `static let … = true/false` sabiti KIRMIZI.
  Y2  Her `<x>RemoteFlag` anahtarı sunucu `feature-flag.service.ts` kayıt defterinde
      (`{ key: '<ANAHTAR>'`) VAR — yazım hatası sessizce "kapalı" üretir.
  Y3  Bu kapıları OKUYAN her View dosyası `RemoteConfigManager.shared`ı GÖZLER
      (`@ObservedObject … = RemoteConfigManager.shared`) — yoksa bayrak yenilenince ekran eski kalır.
  Y4  VAKUM: kapı sayısı < 2 ya da sunucu defteri okunamadı → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys
sys.path.insert(0, str(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ortak")))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
FG = os.path.join(KAYNAK, "Utils", "FeatureGate.swift")
KAPILAR = ("clashSurfaceEnabled", "riftSurfaceEnabled")
SUNUCU = [str(p) for p in ortak_adaylar("ev")]


def yorumsuz(s):
    """Yorumları siler; DİZE içindeki `/*` ve `//` yorum sayılmaz.

    09-29 (dalga 2): sunucu bayrak açıklaması `/sk/arcade/*` taşıyınca saf
    `/\*.*?\*/` regex'i dizenin ortasından bir sonraki `*/`e dek her şeyi
    yuttu, defter 32 anahtardan 4'e düştü ve nöbet VAKUM verdi (ölçüm yok ≠
    temiz, ama sebep nöbetin kendi ayrıştırıcısıydı). ' ve " dizesi satır
    sonunda biter (kapanmamış tırnak taramayı bozmasın); ` çok satırlıdır.
    """
    out, i, n, q = [], 0, len(s), None
    while i < n:
        c = s[i]
        if q:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c == q or (c == "\n" and q != "`"):
                q = None
            i += 1; continue
        if c in "'\"`":
            q = c; out.append(c); i += 1; continue
        if s.startswith("/*", i):
            j = s.find("*/", i + 2); i = n if j < 0 else j + 2; continue
        if s.startswith("//", i):
            j = s.find("\n", i); i = n if j < 0 else j; continue
        out.append(c); i += 1
    return "".join(out)


def sunucu_defteri(ust=None):
    for k in ([ust] if ust else SUNUCU):
        if not k:
            continue
        f = os.path.join(k, "src", "features", "configuration", "feature-flag.service.ts")
        if os.path.isfile(f):
            return set(re.findall(r"key:\s*'([A-Z_]+)'", yorumsuz(open(f, encoding="utf-8", errors="replace").read()))), k
    return None, None


def main() -> int:
    arg = sys.argv[1:]
    ust = arg[arg.index("--sunucu") + 1] if "--sunucu" in arg else None
    ihlal = []
    if not os.path.isfile(FG):
        print("🔴 VAKUM: FeatureGate.swift yok"); return 1
    fg = yorumsuz(open(FG, encoding="utf-8").read())
    defter, kok = sunucu_defteri(ust)
    if not defter or len(defter) < 10:
        print("🔴 VAKUM: sunucu bayrak defteri okunamadı ya da < 10 anahtar (%s)" % (kok or "depo yok")); return 1
    anahtarlar = {}
    for kapi in KAPILAR:
        m = re.search(r"static var %s\s*:\s*Bool\s*\{\s*RemoteConfigManager\.shared\.isEnabled\((\w+)\)\s*\}" % kapi, fg)
        if not m:
            if re.search(r"static (let|var) %s\s*(=|:)" % kapi, fg):
                ihlal.append("Y1 `%s` uzak bayrağı OKUMUYOR (sabit/başka şekil) — sunucu kapatınca yüzey 404'e davet eder" % kapi)
            else:
                ihlal.append("Y4 VAKUM: `%s` FeatureGate'te bulunamadı" % kapi)
            continue
        sabit = m.group(1)
        km = re.search(r'static let %s\s*=\s*"([A-Z_]+)"' % sabit, fg)
        if not km:
            ihlal.append("Y2 `%s` anahtar sabiti `%s` okunamadı" % (kapi, sabit)); continue
        anahtarlar[kapi] = km.group(1)
        if km.group(1) not in defter:
            ihlal.append("Y2 `%s` = \"%s\" sunucu bayrak defterinde YOK — yazım hatası sessizce 'kapalı' üretir" % (kapi, km.group(1)))
    for kok2, _, fs in os.walk(KAYNAK):
        for f in fs:
            if not f.endswith(".swift") or f == "FeatureGate.swift":
                continue
            yol = os.path.join(kok2, f)
            s = yorumsuz(open(yol, encoding="utf-8", errors="replace").read())
            if not any(("FeatureGate.%s" % k) in s for k in KAPILAR):
                continue
            if "struct " in s and "View" in s and not re.search(r"@ObservedObject[^\n]*RemoteConfigManager\.shared", s):
                ihlal.append("Y3 `%s` bayrak kapısını okuyor ama `RemoteConfigManager.shared`ı GÖZLEMİYOR — yenilenince ekran eski kalır" % os.path.relpath(yol, KAYNAK))
    if ihlal:
        print("🔴 UZAK BAYRAK: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ UZAK BAYRAK — %d yüzey kapısı sunucu bayrağını okuyor (%s) · anahtarlar defterde (%d kayıt) · tüketiciler gözlüyor · kök %s"
          % (len(anahtarlar), " ".join("%s=%s" % (k, v) for k, v in anahtarlar.items()), len(defter), os.path.basename(kok)))
    return 0


sys.exit(main())
