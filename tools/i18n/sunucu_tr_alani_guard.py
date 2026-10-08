#!/usr/bin/env python3
"""
SUNUCU TR ALANI NÖBETİ — Günlük Operasyon değiştiricisi + Signal eğilimi (2026-10-08)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Server `sk-tr-info-rol` (54f07c00 · f1849b84) iki yerde Türkçe getirdi, iOS
okumuyordu:
  · `GET /daily-challenge/today` her değiştiriciye `tr: {title, description}`
    ekledi. iOS `modifier.title/description`ı ham basıyordu → TR oyuncu
    "A short target — and the lightest purse on the board." okuyordu.
  · Signal `currentMarket` / `marketTrend` kayıtlı enum değeridir (BULLISH ·
    UPTREND …). Server bildirimde yerel haritayla çevirir
    (`src/features/mission/egilim-etiketi.ts`); iOS Signal ekranı ham
    basıyordu → TR ekranda "UPTREND".

═══ KURALLAR (rol kuralı: aynı roldeki HER yer) ═════════════════════════════
  D1 `DailyChallengeModifier` `tr` alanını çözer (opsiyonel: eski sunucu).
  D2 Gösterim tek kapıdan: `gosterilenAd` / `gosterilenAciklama`. TR'de `tr`
     yoksa gövde İngilizceye DÜŞMEZ → "—" (ad kanonik, iki dilde aynı).
  D3 Uygulamanın hiçbir yerinde `modifier.title` / `modifier.description`
     ham basılmaz (model dosyası hariç).
  S1 `currentMarket` / `marketTrend` her okunduğu yerde `SignalEgilim.etiket(`
     içinden geçer (model dosyası hariç).
  S2 iOS sözleri (`signal.egilim.*`, EN+TR) Server haritasıyla birebir aynı.
     Server dosyası yoksa ÖLÇÜLEMEDİ = kırmızı (sessizce yeşil olmaz).
  S3 (aynı ekran, kare turunda bulundu) Uygulamada `Text("…1,0…")` gibi sabit
     ondalık literal yok: Signal trend ekseni EN'de de `0,5` basıyordu. Sayı
     `SKSayi.sayi(…, dil:)` ile dile göre yazılır.
"""
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz  # noqa: E402
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
MODEL_DC = UYG / "Service" / "BackendService" / "DailyChallengeService.swift"
MODEL_SG = UYG / "Model" / "SignalData.swift"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
SUNUCU_DOSYA = "src/features/mission/egilim-etiketi.ts"


def vakum(m):
    print("🔴 VAKUM: " + m)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def strings(p):
    d = {}
    for k, v in re.findall(r'^\s*"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', p.read_text(encoding="utf-8"), re.M):
        d[k] = v
    return d


def main():
    for p in (MODEL_DC, MODEL_SG, EN, TR):
        if not p.exists():
            return vakum("dosya yok — %s" % p.relative_to(KOK))
    ihlal = []

    # D1 · D2
    dc = yorumsuz(MODEL_DC.read_text(encoding="utf-8"))
    m = re.search(r"struct DailyChallengeModifier: Decodable, Equatable \{(.*?)\n\}\n", dc, re.S)
    if not m:
        return vakum("`DailyChallengeModifier` bulunamadı")
    gov = m.group(1)
    if not re.search(r"\blet tr: \w+\?", gov):
        ihlal.append("D1 `DailyChallengeModifier` `tr` alanını çözmüyor (opsiyonel `let tr: …?`).")
    ic = re.search(r"struct Ceviri: Decodable, Equatable \{(.*?)\}", gov, re.S)
    if not ic or not re.search(r"\blet title: String\b", ic.group(1)) or not re.search(r"\blet description: String\b", ic.group(1)):
        ihlal.append("D1 `tr` tipi (`Ceviri`) `title` + `description` taşımıyor.")
    ad = re.search(r"var gosterilenAd: String \{(.*?)\}", gov, re.S)
    ac = re.search(r"var gosterilenAciklama: String \{(.*?)\}", gov, re.S)
    if not ad or 'AppLocale.code == "tr"' not in ad.group(1) or "tr?.title" not in ad.group(1):
        ihlal.append("D2 `gosterilenAd` yok ya da TR'de `tr?.title` okumuyor.")
    if not ac or 'AppLocale.code == "tr"' not in ac.group(1) or 'tr?.description ?? "—"' not in ac.group(1):
        ihlal.append('D2 `gosterilenAciklama` yok ya da TR\'de `tr` yokken "—" yerine başka şeye düşüyor.')

    # D3 · S1
    sayi_d, sayi_s = 0, 0
    for p in sorted(UYG.rglob("*.swift")):
        if p in (MODEL_DC, MODEL_SG):
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        r = p.relative_to(UYG)
        for i, satir in enumerate(kod.splitlines(), 1):
            if re.search(r'Text\("[-+−]?[0-9]+[,.][0-9]+[^"]*"\)', satir):
                ihlal.append("S3 %s:%d sabit ondalık literal (dile göre değil): %s" % (r, i, satir.strip()))
            if re.search(r"\bmodifier\??\.(title|description)\b", satir):
                ihlal.append("D3 %s:%d değiştirici metnini ham basıyor: %s" % (r, i, satir.strip()))
            if re.search(r"\bmodifier\??\.gosterilen(Ad|Aciklama)\b", satir):
                sayi_d += 1
            for _ in re.finditer(r"(?<!signal)\.(currentMarket|marketTrend)\b", satir):
                sayi_s += 1
                if "SignalEgilim.etiket(" not in satir:
                    ihlal.append("S1 %s:%d Signal eğilim değeri ham basılıyor: %s" % (r, i, satir.strip()))
    if sayi_d == 0:
        ihlal.append("D2 hiçbir ekran `gosterilenAd/gosterilenAciklama` okumuyor.")
    if sayi_s == 0:
        return vakum("`currentMarket/marketTrend` okuyan yer yok")

    # S2
    en, tr = strings(EN), strings(TR)
    ios = {}
    for k in sorted(set(en) | set(tr)):
        if k.startswith("signal.egilim."):
            ios[k[len("signal.egilim."):]] = (tr.get(k), en.get(k))
    if not ios:
        ihlal.append("S2 `signal.egilim.*` anahtarı yok.")
    kok = ortak_kok()
    sf = kok / SUNUCU_DOSYA
    if not sf.exists():
        ihlal.append("S2 ÖLÇÜLEMEDİ: Server haritası yok (%s/%s) — kök Server 4. dalgayı (sk-tr-info-rol) içermeli." % (kok.name, SUNUCU_DOSYA))
    else:
        s = sf.read_text(encoding="utf-8")
        harita = {k: (t, e) for k, t, e in re.findall(r"(\w+): \{ 'tr-TR': '([^']+)', 'en-US': '([^']+)' \}", s)}
        yok = re.search(r"return \{ 'tr-TR': '([^']+)', 'en-US': '([^']+)' \}", s)
        if not harita or not yok:
            return vakum("Server haritası okunamadı (%s)" % SUNUCU_DOSYA)
        harita["yok"] = (yok.group(1), yok.group(2))
        for k, (t, e) in sorted(harita.items()):
            if ios.get(k) != (t, e):
                ihlal.append("S2 `signal.egilim.%s` iOS %r ≠ Server (TR %r, EN %r)." % (k, ios.get(k), t, e))
        for k in sorted(set(ios) - set(harita)):
            ihlal.append("S2 `signal.egilim.%s` Server haritasında yok (iOS kendi söz uyduruyor)." % k)

    if ihlal:
        print("🔴 sunucu_tr_alani: %d ihlal" % len(ihlal))
        for i in ihlal:
            print("   " + i)
        return 1
    print("🟢 sunucu_tr_alani: değiştirici TR tek kapı (%d çağrı) · Signal eğilim etiketi (%d okuma) · %d söz = Server" % (sayi_d, sayi_s, len(ios)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
