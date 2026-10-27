#!/usr/bin/env python3
"""
E-POSTA DOĞRULAMA ZİNCİRİ NÖBETİ (2026-08-21, envanter [85]/[109])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Hesap ekranı e-postayı DURUMSUZ basıyordu (`EditItem(title:"Registration
Info", info: email)`). Oysa `isVerified` gerçek bir kapı: sunucunun
`account-link.guard.ts`i doğrulanmamış bağlı hesabı reddediyor. Yani oyuncu
bazı şeylerin neden çalışmadığını göremiyordu — ve düzeltmenin yolu hiçbir
yüzeyde yoktu: `SessionManager.sendEmailVerification` deposunda ÇAĞIRANI
OLMAYAN bir fonksiyon olarak duruyordu.

═══ ZİNCİRİN SESSİZ KOPTUĞU YER ════════════════════════════════════════════
Yalnız "link gönder" butonu koymak YETMEZDİ ve yeni bir yalan üretirdi:
  1. Oyuncu bağlantıya tıklar → Firebase `email_verified` claim'i TRUE olur.
  2. Ama elimizdeki ID token hâlâ ESKİ claim'i taşır (1 saate kadar).
  3. Sunucu `isVerified`i tam o claim'den türetir
     (`user.mapper.ts`: `isVerified: user.email_verified ?? false`).
  4. Oyuncu tıklar, döner, HÂLÂ "doğrulanmamış" görür.
`fetchIDToken` BİLEREK `forceRefresh:false` (audit HIGH perf/quota fix'i) ve
kendi yorumu şunu yazıyordu: *"claim değişiminden sonra explicit force
gerekirse AYRI ÇAĞRI yapılır."* O çağrı yazılmamıştı.

═══ AYRICA: KARA DELİK ═════════════════════════════════════════════════════
`sendEmailVerification` gövdesi `Auth.auth().currentUser?.send…` idi —
`currentUser` nil ise `completion` HİÇ çağrılmıyordu (sonsuz "gönderiliyor").
Fonksiyonun çağıranı olmadığı için kilit hiç görülmemişti; ilk çağıran
doğduğunda ortaya çıkardı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 Durum kaynağı BACKEND `isVerified` (haklar ona bağlı), Firebase'in
   yerel bayrağı değil.
2. 🔴 Tazeleme İKİ ADIMLI: `forcingRefresh: true` + backend kaydını yeniden çek.
3. 🔴 `sendEmailVerification` her yolda completion çağırır (kara delik yok).
4. Uygulama öne gelince durum yeniden sorulur (oyuncu posta uygulamasından döner).
5. "Gönderildi" TESLİM KANITI diye sunulmaz.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
HESAP = IOS_KOK / "CryptoHighway" / "View" / "Main" / "Profile" / "ProfileSubViews" / "AccountInfo.swift"
OTURUM = IOS_KOK / "CryptoHighway" / "Service" / "SessionManager.swift"
FB = IOS_KOK / "CryptoHighway" / "Service" / "Firebase" / "FirebaseAuth.swift"
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"


def kodu_ayikla(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def govde(kaynak: str, imza: str, uzunluk: int = 900) -> str:
    """
    ⚠ KURAL GÖVDEYE KAPSAMLANIR, DOSYAYA DEĞİL.
    Mutasyon turu bunun şart olduğunu gösterdi: `getAuthUser(forceRefresh:
    true)` dosyada İKİ yerde (avatar güncelleme + doğrulama tazeleme),
    `user.reload` İKİ yerde, `isVerified == false` İKİ yerde. "Dosyada var
    mı" diye sormak, doğru çağrı sökülse bile YEŞİL bırakıyordu — dedektör
    doğru yere bakmalı.
    """
    i = kaynak.find(imza)
    return "" if i < 0 else kaynak[i:i + uzunluk]


def main() -> int:
    for y in (HESAP, OTURUM, FB, EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    hesap = kodu_ayikla(HESAP.read_text(encoding="utf-8"))
    oturum = kodu_ayikla(OTURUM.read_text(encoding="utf-8"))
    fb = kodu_ayikla(FB.read_text(encoding="utf-8"))
    en = EN.read_text(encoding="utf-8")
    tr = TR.read_text(encoding="utf-8")

    # ── 🔴 VAKUM
    if len(hesap) < 2000 or "AccountInfo" not in hesap:
        print("🔴 VAKUM: AccountInfo okunamadı ya da ayrıştırılamadı.")
        return 1
    if kodu_ayikla("// getIDTokenForcingRefresh(true)").strip():
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk.")
        return 1

    ihlaller: list[str] = []

    # ── 1. Durum GÖRÜNÜR ve kaynağı BACKEND
    gosterim = govde(hesap, "dogrulamaSatiri", 200)
    onceki = hesap[max(0, hesap.find("dogrulamaSatiri") - 260):hesap.find("dogrulamaSatiri")]
    if not re.search(r"authVM\.user\?\.isVerified\s*==\s*false", onceki):
        ihlaller.append(
            "Hesap ekranı doğrulama durumunu BACKEND `isVerified`inden okumuyor — "
            "haklar ona bağlı (`account-link.guard.ts`); Firebase'in yerel bayrağı "
            "sunucu farklı düşünürken 'doğrulandı' diyebilir."
        )
    if "dogrulamaSatiri" not in hesap:
        ihlaller.append("Doğrulama satırı yok — oyuncu durumu göremez.")

    # ── 2. CTA gerçekten bağlı
    if "SessionManager.shared.sendEmailVerification" not in hesap:
        ihlaller.append(
            "`sendEmailVerification` yine ÇAĞRISIZ — düzeltmenin yolu hiçbir "
            "yüzeyde yok demektir."
        )

    # ── 3. 🔴 ZORLA TAZELEME — zincirin sessizce koptuğu yer
    yenile = govde(fb, "func refreshEmailVerification", 1200)
    if not yenile:
        ihlaller.append("`FirebaseAuthService.refreshEmailVerification` yok — claim tazelenmez.")
    elif not re.search(r"getIDTokenForcingRefresh\(true\)", yenile):
        ihlaller.append(
            "🔴 `forcingRefresh: true` YOK — cache'li token eski claim'i taşır ve "
            "sunucu tam o claim'i okur; tazeleme sessiz bir no-op olur."
        )
    if yenile and not re.search(r"user\.reload", yenile):
        ihlaller.append("`reload()` yok — Firebase'in kendi kullanıcı kaydı bayat kalır.")
    tazele = govde(hesap, "private func dogrulamaDurumunuTazele")
    if not tazele:
        ihlaller.append("`dogrulamaDurumunuTazele` bulunamadı — tazeleme yolu yok.")
    elif not re.search(r"getAuthUser\(forceRefresh:\s*true\)", tazele):
        ihlaller.append(
            "Backend kaydı yeniden çekilmiyor — claim tazelense bile EKRAN eski "
            "`isVerified`i gösterir (iki adımın ikisi de şart)."
        )

    # ── 4. Öne gelişte yeniden sorulur
    # Blok 529: `.onChange(of: scenePhase)` bu uygulamada hiç tetiklenmez (Blok 527
    # ölçümü) — öne geliş `didBecomeActive` bildirimi + `guard gorunur`.
    if not re.search(r"didBecomeActiveNotification\)\)\s*\{\s*_ in\s*guard gorunur,", hesap):
        ihlaller.append(
            "Öne gelişte durum yenilenmiyor — oyuncu posta uygulamasından döner ve "
            "ekran hâlâ eski gerçeği gösterir."
        )

    # ── 5. 🔴 KARA DELİK: completion her yolda çağrılmalı
    bas = oturum.find("func sendEmailVerification")
    if bas < 0:
        ihlaller.append("`sendEmailVerification` bulunamadı — dosya beklenenden farklı.")
    else:
        # ⚠ Yerel adı `govde` DEĞİL: aynı adlı fonksiyonu gölgeler ve Python
        # onu tüm gövdede yerel sayar → yukarıdaki `govde(...)` çağrıları
        # "referenced before assignment" ile patlar. (Bir kez patladı.)
        gonderimGovdesi = oturum[bas:bas + 700]
        if len(gonderimGovdesi) < 80:
            ihlaller.append("🔴 VAKUM: sendEmailVerification gövdesi boş kesildi.")
        else:
            if re.search(r"Auth\.auth\(\)\.currentUser\?\.sendEmailVerification", gonderimGovdesi):
                ihlaller.append(
                    "🔴 KARA DELİK: optional chaining geri geldi — `currentUser` nil "
                    "iken `completion` HİÇ çağrılmaz ve çağıran sonsuza dek bekler."
                )
            if "guard let user = Auth.auth().currentUser else" not in gonderimGovdesi:
                ihlaller.append("`sendEmailVerification` oturumsuz hâli açıkça ele almıyor.")

    # ── 6. Metinler EN+TR lock-step ve "gönderildi" teslim kanıtı sayılmaz
    for k in ("account.email.unverified.badge", "account.email.unverified.body",
              "account.email.verification.send", "account.email.verification.sent"):
        if f'"{k}"' not in en:
            ihlaller.append(f"EN'de `{k}` yok.")
        if f'"{k}"' not in tr:
            ihlaller.append(f"TR'de `{k}` yok (lock-step kırık).")

    if ihlaller:
        print(f"🔴 E-POSTA DOĞRULAMA ZİNCİRİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ E-POSTA DOĞRULAMA ZİNCİRİ TAM")
    print("   · durum görünür ve kaynağı BACKEND isVerified")
    print("   · CTA bağlı · completion her yolda çağrılıyor (kara delik yok)")
    print("   · tazeleme iki adımlı: forcingRefresh(true) + backend yeniden çekiliyor")
    print("   · öne gelişte yeniden soruluyor · metinler EN+TR")
    return 0


if __name__ == "__main__":
    sys.exit(main())
