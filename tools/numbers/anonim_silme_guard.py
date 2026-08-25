#!/usr/bin/env python3
"""
ANONİM SİLME NÖBETİ — GEREK-0077 (2026-08-25)

═══ KURAL ═══════════════════════════════════════════════════════════════════
Anayasa: *"Anonim dalda reauth sheet açılmamalı; backend silme başarılıysa
signOut edilmeli ve o açılış boyunca otomatik misafir yaratımı bastırılmalı."*

Üç şart, üçü de ayrı bir kusuru kapatıyor:

  1. REAUTH YOK — misafir hesabın bir parolası, bir Apple/Google bağlantısı
     YOKTUR. Ona *"kimliğini yeniden doğrula"* demek, cevaplanamayacak bir
     soru sormaktır: sheet açılır, oyuncu hiçbir seçeneği kullanamaz, ekran
     kapanmaz. Çıkmaz (`alert sözleşmesi`: her yol ilerletmeli).
  2. signOut — backend satırı silindiyse oturum ayakta kalamaz. Kalırsa
     oyuncu "silinmiş" bir hesapla oynamaya devam eder ve her istek 401'e
     ya da yeniden yaratıma çarpar.
  3. OTOMATİK MİSAFİR BASTIRILIR — bu en sessiz olanı ve kodun kendi yorumu
     tam olarak söylüyor: *"silinen hesap taze 3000 P1X ile DİRİLEMEZ."*
     Bastırma olmazsa uygulama hesabı sildiği saniye yenisini yaratır; oyuncu
     "sildim" der, ekranda yeni bir bakiye görür — ve **silme bir dilek olur.**
     Üstelik bu bir ekonomi sızıntısıdır: sil-yarat döngüsü sınırsız P1X üretir.

═══ NEDEN KAPI GEREKTİ ══════════════════════════════════════════════════════
Kod bugün ÜÇÜNÜ DE yapıyor — ve tam da bu yüzden kapı gerekiyor. Bu turun
tekrar eden dersi: **doğru kodun koruması yoktur.** `wasAnonymous` erken
dönüşü `showReauthAlert = true` satırının birkaç satır ÜSTÜNDE duruyor;
araya bir dal eklemek ya da sırayı bozmak sessizce misafiri reauth çıkmazına
düşürür. Ve iki ayrı anonim dal var (silme BAŞARILI · silme `requiresRecentLogin`
ile başarısız) — biri düzeltilip öbürü unutulursa kusur ikizinde yaşar
([[feedback_ikiz_ekran]]).

═══ ÖLÇÜLEN (ve ölçülmeyen) ═════════════════════════════════════════════════
Nöbet SIRA ve EŞLİK ölçer: her anonim dalda bastırma+temizlik var mı, ve
reauth anonim dala ulaşabiliyor mu. Çalışma zamanı davranışını ölçmez —
onun kanıtı bir cihaz oturumudur. Aşırı iddia kapıyı yalancı yapar.

Bulgular satırla değil SEMBOLLE çapalanır ([[feedback_satir_referansi_curur]]).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEF = KOK / "CryptoHighway/ViewModel/UserViewModel.swift"

ANONIM_DAL = re.compile(r"if\s+wasAnonymous\s*\{")
REAUTH_ACILISI = re.compile(r"\bshowReauthAlert\s*=\s*true")
BASTIRMA = re.compile(r"GuestSession\.isAutoRecoverySuppressed\s*=\s*true")
TEMIZLIK = re.compile(r"GuestSession\.clearDeviceMarkers\s*\(")
# Anonim bayrağı silmeden ÖNCE okunmalı: silme başarılıysa `currentUser` nil olur.
ERKEN_OKUMA = re.compile(r"let\s+wasAnonymous\s*=.*isAnonymous")


def yorumsuz(src: str) -> str:
    bloksuz = re.sub(r"/\*[\s\S]*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group()), src)
    out = []
    for satir in bloksuz.split("\n"):
        i = satir.find("//")
        if i < 0:
            out.append(satir)
            continue
        once = satir[:i]
        out.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(out)


def blok_sonu(kod: str, ac: int) -> int:
    """`{` indexinden eşleşen `}` indexine."""
    derinlik = 0
    for i in range(ac, len(kod)):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(kod)


def _kendini_sina() -> None:
    assert ANONIM_DAL.search("if wasAnonymous {")
    assert BASTIRMA.search("GuestSession.isAutoRecoverySuppressed = true")
    assert TEMIZLIK.search("GuestSession.clearDeviceMarkers()")
    assert not BASTIRMA.search("GuestSession.isAutoRecoverySuppressed = false")
    assert "let a = 1" in yorumsuz("let a = 1 // showReauthAlert = true")
    assert "showReauthAlert" not in yorumsuz("let a = 1 // showReauthAlert = true")
    # Blok eşleyici: iç içe süslü parantezi doğru saymalı.
    ornek = "{ if x { y() } z() }"
    assert blok_sonu(ornek, 0) == len(ornek) - 1


def main() -> int:
    _kendini_sina()

    if not HEDEF.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {HEDEF.relative_to(KOK)} yok — dosya taşındıysa yolu güncelle.")
        return 1

    kod = yorumsuz(HEDEF.read_text(encoding="utf-8"))
    ihlaller: list[str] = []

    # 🔴 VAKUM: bayrak hiç okunmuyorsa aşağıdaki her şey boşluğa bakar.
    if not ERKEN_OKUMA.search(kod):
        print("🔴 VAKUM: `wasAnonymous` bayrağı `isAnonymous`tan HİÇ türetilmiyor.")
        print("   Silme başarılıysa `currentUser` nil olur ve anonimlik SONRADAN")
        print("   sorulamaz — bayrak silmeden ÖNCE okunmak zorundadır.")
        return 1

    dallar = list(ANONIM_DAL.finditer(kod))
    if not dallar:
        print("🔴 VAKUM: `if wasAnonymous {` dalı hiç bulunamadı — misafir yolu")
        print("   ya kaldırıldı ya yeniden adlandırıldı; bu nöbet artık hiçbir şey ölçmüyor.")
        return 1

    for n, m in enumerate(dallar, 1):
        ac = kod.index("{", m.start())
        govde = kod[ac : blok_sonu(kod, ac) + 1]
        sembol = f"UserViewModel → `if wasAnonymous` #{n}"
        if not BASTIRMA.search(govde):
            ihlaller.append(
                f"{sembol}: `isAutoRecoverySuppressed = true` YOK — uygulama hesabı "
                "sildiği saniye yenisini yaratır. Oyuncu 'sildim' der, ekranda taze bir "
                "bakiye görür; SİLME BİR DİLEK OLUR. Ayrıca sil-yarat döngüsü sınırsız "
                "P1X üretir (ekonomi sızıntısı)."
            )
        if not TEMIZLIK.search(govde):
            ihlaller.append(
                f"{sembol}: `clearDeviceMarkers()` YOK — cihaz işaretleri kalırsa "
                "silinen hesap bir sonraki açılışta kendi geçmişiyle DİRİLİR."
            )

    # Reauth, anonim dalın ARKASINDA kalmalı: misafirin doğrulayacak bir
    # kimliği yoktur; sheet açılırsa oyuncu çıkamaz.
    reauth = REAUTH_ACILISI.search(kod)
    if reauth:
        onunde = [m for m in dallar if m.start() < reauth.start()]
        if not onunde:
            ihlaller.append(
                "`showReauthAlert = true` HİÇBİR `if wasAnonymous` dalının ARKASINDA "
                "değil — misafir hesap reauth sheet'ine düşebilir. Misafirin parolası "
                "ya da OAuth bağlantısı YOKTUR: sheet açılır, hiçbir seçenek işe yaramaz, "
                "ekran kapanmaz. Çıkmaz."
            )

    if ihlaller:
        print(f"🔴 ANONİM SİLME İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print(f"✅ ANONİM SİLME TEMİZ ({len(dallar)} anonim dal)")
    print("   · her dalda bastırma + cihaz işareti temizliği")
    print("   · `showReauthAlert` anonim dalların ARKASINDA — misafir çıkmaza düşmez")
    print("   · bayrak silmeden ÖNCE okunuyor (`currentUser` sonradan nil olur)")
    print("   ⚠ SINIR: SIRA ve EŞLİK ölçüldü, çalışma zamanı davranışı DEĞİL —")
    print("     onun kanıtı bir cihaz oturumudur.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
