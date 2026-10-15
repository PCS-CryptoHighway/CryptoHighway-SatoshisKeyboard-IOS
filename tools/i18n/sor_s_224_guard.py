#!/usr/bin/env python3
"""
SOR-S NÖBETİ — DENETIM-SOR-S-2026-10-15.md §L iOS (iOS Blok 224
`sk-ios-siz-224`; KARAR 57 · 78 · 81 · 92)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Blok 212 karesi resmi CH giriş eşiğinin SK build'inde çizildiğini kanıtladı:
 oyuncu karşılama ekranında «Hoşgeldiniz» (siz), bir sonraki ekranda «Hoş
 geldin %@» (sen) okuyordu. KARAR 92 hata rolü için "sen" dedi; SOR-S okuması
 (Blok 217) aynı gerekçeyi bütün oyuncu metnine taşıdı: 45 satırın 42'si
 düzeldi, 3 hukuki satır Reader'da. Aynı okuma iki çağıranın TR'yi hiç
 çizmediğini buldu (N1 emir onayı · N2 ilan silme, N2 Blok 218'de). Bu nöbet
 "siz"in, eski yazımın ve rol dışı sözün geri dönmesini yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 BEKLENEN + DEFTER — 45 TR satırı denetim metninde bayt bayt; EN tabloda
     anahtar var (eksiltme yasak). Blok 244: TR onay 8 (DENETIM-TR-ONAY-8 §A)
     40 satırı ONAY'ladı → `sors224_onaysiz_tr.txt`de kalırsa 🔴; 5 DÜZELT
     (DUZELT_238; metni Blok 238 yazdı) defterde KALIR (KARAR 81 c); defterde
     BEKLENEN dışı satır yok.
  S1 SİZ HİTABI — bütün tr.lproj değerlerinde (.strings + .stringsdict) "siz"
     iyelik/kişi eki (…nız/niz/nuz/nüz) ve 2. çoğul emir 0. Gerekçeli istisna
     yalnız ISTISNA'da (çoğul özne · hukuki → Reader); istisna "siz"i
     kaybederse BAYAT 🔴 (sil). İzinli sözcük (henüz · yalnız …) IZINLI_SOZCUK.
  S2 YAZIM / SÖZ — TR değerlerde «Hoşgeldin…» bitişik 0 (TDK «hoş geldin»);
     «opsiyonel» 0 («isteğe bağlı»); «Sipariş» 0 (Orders = Emirler; alışveriş
     rolü bugün tabloda yok — gelirse buraya gerekçeli istisna).
  N1 EMİR ONAYI — CryptoView emir onay sayfası `AppLocale.t("terminal.order.placed")`
     okur; Swift'te «Order Placed!» literal'i (yorum hariç) 0; anahtar EN+TR'de.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · BEKLENEN 45.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
DEFTER = KOK / "tools" / "i18n" / "sors224_onaysiz_tr.txt"
EMIR_SAYFASI = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"

# DENETIM-SOR-S-2026-10-15.md §A · §B · §C (tr.lproj/Localizable.strings; kaçışlar tablodaki gibi).
BEKLENEN: dict[str, str] = {
    'Create Your Account': 'Hesabını Oluştur',
    'Use at least 8 characters. A mix of letters and numbers works best': 'En az 8 karakter kullan. Harf ve sayıların karışımı en iyi sonucu verir',
    'welcome_message': "**CryptoHighway**'e\\nHoş geldin",
    'Sign In With Google': 'Google ile Giriş Yap',
    'Sign In With Apple': 'Apple ile Giriş Yap',
    'welcome_user': "**CryptoHighway'e hoş geldin**\\n%@",  # Blok 244: TR onay 8 S08 DÜZELT
    'You can reset your CryptoHighway password from this menu. A verification code will be sent to your e-mail address.': 'Bu menüden CryptoHighway şifreni sıfırlayabilirsin. E-posta adresine bir doğrulama kodu gidecek.',
    'Check your email': 'E-postanı kontrol et',
    'Please check your email': 'Lütfen e-postanı kontrol et',
    'Your new password must be different from previous used password.': 'Yeni şifren daha önce kullandığın şifreden farklı olmalı.',
    'Use 8 or more characters with a mix of letters, numbers, and symbols.': 'Harf, sayı ve simgelerin karışımından oluşan 8 veya daha fazla karakter kullan.',
    'Welcome to': 'Hoş geldin',
    'Get Started': 'Başla',
    'Sign in to your account': 'Hesabına giriş yap',
    'Sign in to your CryptoHighway account.': 'CryptoHighway hesabına giriş yap.',
    'Create your CryptoHighway account.': 'CryptoHighway hesabını oluştur.',  # Blok 244: S18 DÜZELT
    'Set your password': 'Şifreni belirle',
    'Set a new password': 'Yeni şifreni belirle',
    'auth.username.title': 'Kullanıcı adını belirle',
    'auth.verify.createAccount': 'Hesabını oluştur',
    'auth.name.placeholder': 'Adını yaz',
    'You can change the language to English or Turkish.': 'Dili İngilizce veya Türkçe olarak değiştirebilirsin.',
    'Select which types of notifications you want to receive': 'Hangi bildirim türlerini almak istediğini seç',
    'Enter your current password and choose a new one to update your account security.': 'Hesap güvenliğini güncellemek için mevcut şifreni gir ve yeni bir şifre seç.',
    'To permanently delete your account, please re-authenticate by entering your password.': 'Hesabını kalıcı olarak silmek için şifreni yeniden girip kimliğini doğrula.',
    'account.delete.reauth': 'Hesabını kalıcı olarak silmek için kimliğini yeniden doğrula.',
    'settings.avatar.choose': 'bir avatar seç*',
    'You Have No Notifications Yet': 'Henüz Bir Bildirimin Yok',
    'notif.fallback.body': 'Yeni bir mesajın var',
    'Connect your Solana wallet': 'Solana cüzdanını bağla',
    'Securely link a wallet to trade and\\n manage your assets.': 'İşlem yapmak ve varlıklarını\\n yönetmek için bir cüzdanı güvenle bağla.',  # Blok 244: S33 DÜZELT
    'Order Placed!\\n You can view it in Open Orders': "Emir Verildi!\\nAçık Emirler'de görebilirsin.",
    'You are acting outside the analysis on the Streak page': 'Streak sayfasındaki analizin dışında hareket ediyorsun',  # Blok 244: S35 DÜZELT
    'You will see your requests here once someone invites you.': 'Biri seni davet ettiğinde isteklerini burada göreceksin.',
    'Your Requests': 'İsteklerin',
    'Add a short note for the seller (optional).': 'Satıcı için kısa bir not ekle (isteğe bağlı).',
    'silkroad.merchant.note': 'Alıcı için not ekle (isteğe bağlı)',
    'No items yet': 'Henüz eşya yok',  # Blok 244: S43 DÜZELT
    "Equipped Masters quietly farm Virtual $ while you're away. Up to 12 hours accumulate.": "Kuşanılı Master'lar sen yokken sessizce Sanal $ biriktirir. 12 saate kadar birikir.",
    'Your Items': 'Eşyaların',
    'friends.remove.done': 'Arkadaş listenden kaldırıldı.',
    'terminal.order.placed': "Emir Verildi!\\nAçık Emirler'de görebilirsin.",
    'friends.remove.body': 'Artık bu oyuncuyu arkadaş listende görmeyeceksin.',
    # Aynı rol, denetimin «…nız» taramasından kaçan iki ölü satır (çizim 0; S12 ile tek ses).
    'Your password has been changed successfully': 'Şifren başarıyla değiştirildi',
    'Your Password Has Been\\nSuccessfully Changed': 'Şifren Başarıyla\\nDeğiştirildi',
}

# DENETIM-TR-ONAY-8-2026-10-15.md §A DÜZELT (S08 · S18 · S33 · S35 · S43): metni Blok 238 yazdı → onay başka göz.
DUZELT_238 = {
    'welcome_user',
    'Create your CryptoHighway account.',
    'Securely link a wallet to trade and\\n manage your assets.',
    'You are acting outside the analysis on the Streak page',
    'No items yet',
}

# S1 gerekçeli istisna: anahtar → neden. Boşaltmak serbest; eklemek karar.
ISTISNA = {
    "dm.empty.reason": "«ikiniz» çoğul özne (sen + öbür oyuncu), hitap değil — SOR-S §0",
    "rift.subtitle": "«kazarsınız» çoğul özne (kadro), hitap değil — SOR-S §0",
    "errors.social.friendAlready": "«arkadaşsınız» çoğul özne — tr_onay4 H1_ISTISNA ile aynı",
    "By using CryptoHighway, you agree to the": "HUKUKİ S03 — hukuki metin Reader'da (CLAUDE.md)",
    "accept_terms_and_privacy": "HUKUKİ S07 — hukuki metin Reader'da (CLAUDE.md)",
    "You must be at least 17 years old to use this app.": "HUKUKİ S41 (yaş şartı) — Reader'da",
}
# "n[ıiuü]z" taşıyan ama ek olmayan sözcükler (küçük harf, tr_kucuk ile).
IZINLI_SOZCUK = {"henüz", "yalnız", "yalnızca", "yalnızlık", "organızasyon", "organizasyon", "deniz"}
IZINLI_KOK = ("öniz",)  # önizleme · önizlemede …
# 2. çoğul emir: tabloda bugüne dek görülen biçimler + sık eylemler (tam sözcük).
SIZ_EMIR = re.compile(
    r"\b(?:yapın|girin|kullanın|edin|seçin|olun|alın|verin|bakın|deneyin|oluşturun|belirleyin|yazın|"
    r"ekleyin|bağlayın|başlayın|açın|doğrulayın|dokunun|bekleyin|tıklayın|gidin|kaydedin|onaylayın|"
    r"silin|güncelleyin|bırakın|dönün|tutun|okuyun|oynayın|kuşanın|yükleyin|gönderin)\b")
SIZ_EKI = re.compile(r"\w*n[ıiuü]z\w*")

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def siz_var(v: str) -> bool:
    k = tr_kucuk(v)
    if SIZ_EMIR.search(k):
        return True
    return any(w not in IZINLI_SOZCUK and not w.startswith(IZINLI_KOK) for w in SIZ_EKI.findall(k))


def main() -> int:
    bulgu: list[str] = []
    tr_dir = LOC / "tr.lproj"
    tablolar = {p: tablo(p) for p in sorted(tr_dir.glob("*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8")) for p in sorted(tr_dir.glob("*.stringsdict"))}
    tr_loc = tablolar.get(tr_dir / "Localizable.strings", {})
    en_loc = tablo(LOC / "en.lproj" / "Localizable.strings")

    # D1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"D1 TR {a[:50]} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"D1 EN {a[:50]} tabloda yok (anahtar silinmez — eksiltme yasak)")
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    # Blok 244: 40/45 ONAY (DENETIM-TR-ONAY-8 §A) → defterden çıktı; 5 DÜZELT (Blok 238 yazdı) onay 9'u bekler.
    for a in BEKLENEN:
        if a in DUZELT_238 and a not in defter:
            bulgu.append(f"D1 {a[:50]} DÜZELT (TR onay 8) onaysız defterde yok ({DEFTER.name}; KARAR 81 c: yazan onaylamaz)")
        if a not in DUZELT_238 and a in defter:
            bulgu.append(f"D1 {a[:50]} onaylı (TR onay 8 §A) ama {DEFTER.name}'de kalmış")
    for a in sorted(defter - set(BEKLENEN)):
        bulgu.append(f"D1 defterde beklenmeyen satır {a[:50]}")

    # S1 · S2
    taranan = 0
    istisna_goruldu: set[str] = set()
    degerler = [(p.name, a, v) for p, t in tablolar.items() for a, v in t.items()]
    degerler += [(p.name, "<stringsdict>", v) for p, l in sozluk.items() for v in l]
    for ad, a, v in degerler:
        taranan += 1
        k = tr_kucuk(v)
        if siz_var(v):
            if ad == "Localizable.strings" and a in ISTISNA:
                istisna_goruldu.add(a)
            else:
                bulgu.append(f"S1 {ad} {a[:50]} «{v[:70]}» siz hitabı (KARAR 92: oyuncu metni sen)")
        if "hoşgeldin" in k:
            bulgu.append(f"S2 {ad} {a[:50]} «{v[:60]}» bitişik «Hoşgeldin» (TDK «hoş geldin»)")
        if "opsiyonel" in k:
            bulgu.append(f"S2 {ad} {a[:50]} «{v[:60]}» «opsiyonel» (tek söz «isteğe bağlı»)")
        if "sipariş" in k:
            bulgu.append(f"S2 {ad} {a[:50]} «{v[:60]}» «sipariş» (Orders = Emirler; KARAR 57)")
    for a, neden in ISTISNA.items():
        if a not in istisna_goruldu:
            bulgu.append(f"S1 İSTİSNA BAYAT: {a[:50]} artık siz taşımıyor ya da tabloda yok — sil ({neden[:40]}…)")

    # N1
    swift = EMIR_SAYFASI.read_text(encoding="utf-8")
    if 'AppLocale.t("terminal.order.placed")' not in swift:
        bulgu.append("N1 CryptoView emir onay sayfası terminal.order.placed okumuyor")
    for p in sorted(UYG.rglob("*.swift")):
        for i, s in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if "Order Placed!" in s.split("//", 1)[0]:  # yorum (satır başı ya da sonu) sayılmaz
                bulgu.append(f"N1 {p.relative_to(KOK)}:{i} «Order Placed!» literal (TR çizilmez; anahtar terminal.order.placed)")
    for ad, t in (("EN", en_loc), ("TR", tr_loc)):
        if "terminal.order.placed" not in t:
            bulgu.append(f"N1 {ad} terminal.order.placed tabloda yok")

    # V1
    for ad, sayi, alt in (("TR değer", taranan, 5000), ("TR tablo", len(tablolar), 20), ("BEKLENEN", len(BEKLENEN), 45), ("DUZELT_238", len(DUZELT_238), 5)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = f"TR değer {taranan} · tablo {len(tablolar)} · BEKLENEN {len(BEKLENEN)} · istisna {len(ISTISNA)}"
    if bulgu:
        print(f"🔴 sor_s_224_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ sor_s_224_guard: oyuncu metni sen · hoş geldin · isteğe bağlı · Emirler · emir onayı TR çiziliyor; "
          f"45 satırın 40'ı onaylı (TR onay 8 §A), 5 DÜZELT onaysız defterde [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
