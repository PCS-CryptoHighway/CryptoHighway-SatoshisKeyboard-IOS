#!/usr/bin/env python3
"""REKOR DEFTERİ NÖBETİ (2026-09-06, HAT ㉖ · 20.46)

20.33 rekoru HESABA bağladı ama taşınabilir yapmadı: telefon değişince / uygulama silinip kurulunca /
ikinci cihazdan girilince oyuncunun tüm-zamanlar zinciri GELMİYORDU. Sunucuda karşılığı yoktu.
Bu tur sunucuya monotonik defter indi; bu nöbet İSTEMCİ yarısını çiviler.

Korunanlar:
  1. `RekorDefteri.esleme` KAPALI ve sunucudaki `REKOR_ANAHTARLARI` ile birebir:
     `lfa.peakCombo → lfaPeakCombo` · `lfa.bestScore → lfaAllTimeBestScore`.
  2. **REKOR DÜŞMEZ:** yerele yazım YALNIZ `if sunucu > yerel` dalında olur. Tek bir koşulsuz
     `d.set(sunucu, …)` bile yeni bir cihazda oyuncunun rekorunu SIFIRLARDI.
  3. Yerel daha büyükse (20.46 öncesi kazanılmış rekor) sunucuya TAŞINIR (`/records/seed`).
  4. `SessionManager.evaluate` tohumlamayı hesap sınırından (20.33) SONRA çağırır — sıra tersine
     dönerse yeni hesap öncekinin çektiği değerlerle kalır.
  5. Hesap DEĞİŞTİYSE tek-atış bayrağı sıfırlanır (`RekorDefteri.sifirla()`).
  6. Ağ hatasında bayrak geri alınır (bir sonraki girişte yeniden denenir) — sessiz kalıcı ölüm yok.
  7. `RekorDefteri` oyun içi bir YAZICI değildir: `lfaPeakCombo` literal yazıcı sayısı DEĞİŞMEZ
     (`combo_merdiveni_sicili_guard` ile aynı sözleşme; bu dosya yalnız `esleme` üzerinden yazar).

Mutasyon: `sunucu > yerel` → `sunucu != yerel` ⇒ 🔴 · `esitle` çağrısı sökülür ⇒ 🔴 ·
eşlemeden anahtar düşer ⇒ 🔴 · `sifirla()` sökülür ⇒ 🔴 · sıra ters çevrilir ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
DEFTER = APP / "Service/RekorDefteri.swift"
OTURUM = APP / "Service/SessionManager.swift"

BEKLENEN_ESLEME = {
    '"lfa.peakCombo": "lfaPeakCombo"',
    '"lfa.bestScore": "lfaAllTimeBestScore"',
    # 20.48 — tören çapaları (A şıkkı): "İLK" beyanı cihazda kalırsa ikinci
    # kez söylenir. Bunlar düşerse `ilk_iddia_capasi_guard` da kırmızı yanar
    # (iki nöbet birbirini tutar).
    '"ceremony.firstFall": "hasSeenFirstLiquidation"',
    '"ceremony.firstEdge": "hasSeenFirstTriumph"',
}


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^\s*///.*$", "", s, flags=re.M)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    if j < 0:
        return ""
    d, k = 0, j
    while k < len(kaynak):
        if kaynak[k] == "{":
            d += 1
        elif kaynak[k] == "}":
            d -= 1
            if d == 0:
                return kaynak[j:k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    for p in (DEFTER, OTURUM):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}")
            return 1
    defter = yorumsuz(DEFTER.read_text(encoding="utf-8"))
    oturum = yorumsuz(OTURUM.read_text(encoding="utf-8"))
    hata = []

    # 1. kapalı eşleme
    for satir in BEKLENEN_ESLEME:
        if satir not in defter:
            hata.append(f"eşlemede yok: {satir}")
    # Kapalı küme: sunucudaki `REKOR_ANAHTARLARI` ile birebir. Yeni bir anahtar
    # eşlemeye sessizce giremez (sunucu onu zaten reddeder ama istemci sessizce
    # yazmayı DENER ve kusur ölçülemez bir yerde yaşar).
    BEKLENEN = {"lfa.peakCombo", "lfa.bestScore", "ceremony.firstFall", "ceremony.firstEdge"}
    fazla = set(re.findall(r'"((?:lfa|ceremony)\.[A-Za-z]+)":', defter)) - BEKLENEN
    if fazla:
        hata.append(f"eşlemeye sınıflandırılmamış anahtar girmiş: {sorted(fazla)}")

    # 2-3. tohumlama yönü
    t = govde(defter, "private static func tohumla(")
    if not t:
        hata.append("tohumla() yok (vakum)")
    else:
        if "if sunucu > yerel" not in t:
            hata.append("yerele yazım `sunucu > yerel` kapısında değil — REKOR DÜŞEBİLİR")
        # `d.set(...)` tek olmalı ve o dalda
        yazimlar = re.findall(r"d\.set\([^)]*forKey: cihazAnahtari\)", t)
        if len(yazimlar) != 1:
            hata.append(f"yerele yazım {len(yazimlar)} yerde (tam 1 olmalı, yalnız yükselten dalda)")
        if "tasinacak[sunucuAnahtari] = String(yerel)" not in t:
            hata.append("yerel daha büyükken sunucuya TAŞIMA yolu yok (eski rekor kaybolur)")
        if "/users/me/records/seed" not in defter:
            hata.append("seed ucu çağrılmıyor")

    # 6. hata dalında bayrak geri alınır
    e = govde(defter, "static func esitle(")
    if not e:
        hata.append("esitle() yok")
    else:
        if "esitlenenUid = nil" not in e:
            hata.append("ağ hatasında tek-atış bayrağı geri alınmıyor (kalıcı sessiz ölüm)")
        if "guard esitlenenUid != uid else { return }" not in e:
            hata.append("tek-atış kapısı yok (her token yenilemesinde ağ isteği)")

    # 4-5. çağrı yeri ve sırası
    ev = govde(oturum, "private func evaluate(user:")
    if not ev:
        hata.append("SessionManager.evaluate okunamadı")
    else:
        iTemiz = ev.find("HesapKapsami.hesapDegistiyseTemizle")
        iEsit = ev.find("RekorDefteri.esitle(uid: user.uid)")
        if iEsit < 0:
            hata.append("evaluate rekor tohumlamasını çağırmıyor")
        elif iTemiz < 0 or iTemiz > iEsit:
            hata.append("tohumlama hesap sınırından (20.33) ÖNCE — yeni hesap öncekinin rekorunu tutar")
        if "RekorDefteri.sifirla()" not in ev:
            hata.append("hesap değişiminde tek-atış bayrağı sıfırlanmıyor")

    # 8. TÖREN ÇAPASI YAZILDIĞI AN BİLDİRİLİR (20.48). Yalnız girişteki
    #    tohumlamaya güvenmek, aynı gün ikinci cihazdan girildiğinde töreni
    #    YİNE ikinci kez oynatırdı — "İLK" iki kez söylenmiş olurdu.
    OVERLAY = APP / "Components/Animations/PnLCelebrationOverlay.swift"
    if not OVERLAY.exists():
        hata.append("PnLCelebrationOverlay.swift yok (vakum)")
    else:
        ovl = yorumsuz(OVERLAY.read_text(encoding="utf-8"))
        for capa in ("hasSeenFirstLiquidation", "hasSeenFirstTriumph"):
            yazim = f'UserDefaults.standard.set(true, forKey: "{capa}")'
            if yazim not in ovl:
                hata.append(f"tören yerel bayrağı yazmıyor: {capa} (çevrimdışı tören susar)")
                continue
            i = ovl.index(yazim)
            sonrasi = ovl[i:i + 260]
            if f'RekorDefteri.bildir(cihazAnahtari: "{capa}")' not in sonrasi:
                hata.append(
                    f"`{capa}` yazıldığı AN sunucuya bildirilmiyor — aynı gün ikinci cihaz "
                    "töreni İKİNCİ KEZ oynatır (20.48 A şıkkı)"
                )

    # 7. oyun içi yazıcı sayısı değişmedi
    yazici = 0
    for p in sorted(APP.rglob("*.swift")):
        yazici += len(re.findall(r'\.set\([^)]*forKey: "lfaPeakCombo"\)', yorumsuz(p.read_text(encoding="utf-8"))))
    if yazici != 2:
        hata.append(f"`lfaPeakCombo` literal yazıcı sayısı {yazici} (tam 2 olmalı — LFA mekaniği donuk)")

    if hata:
        print("🔴 REKOR DEFTERİ NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: rekor YALNIZ yükselir; tohumlama hesap sınırından sonra koşar;")
        print("   eşleme kapalıdır. Bkz. Service/RekorDefteri.swift.")
        return 1
    print(f"✅ rekor defteri: eşleme kapalı ({len(BEKLENEN_ESLEME)}), tohumlama yalnız yükseltiyor, sıra doğru")
    return 0


if __name__ == "__main__":
    sys.exit(main())
