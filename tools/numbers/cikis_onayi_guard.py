#!/usr/bin/env python3
"""
ÇIKIŞ ONAYI NÖBETİ — oturumu kapatan buton ONAYSIZ olamaz (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`SwitchAccountSheet`in "Logout" butonu İKİ KOLLUYDU ve yalnız biri onay
soruyordu:

    if Auth.auth().currentUser?.isAnonymous == true {
        showGuestSignOutConfirm = true      ← misafir: onay VAR
        return
    }
    dismiss()
    SessionManager.shared.signOut()          ← kayıtlı: TEK DOKUNUŞ, onay YOK

İkiz başka bir ekranda değil, AYNI BUTONUN öbür kolundaydı
([[feedback-ikiz-ekran]]). Ve yanlış-dokunuş yüzeyi gerçek: sheet 180pt ve
"Logout" ile "Delete Account" 16pt aralıkla yan yana duruyor.

⚠ GEREKÇE GERİ-DÖNÜŞSÜZLÜK DEĞİL — kayıtlı oyuncu aynı e-posta/Apple/Google
ile geri girer. Misafirin *"there is no way back in"* cümlesi ORADA doğru,
kayıtlı dalda YALAN olurdu; bu yüzden kopyalanmadı.

═══ 🔴 BU NÖBETİN İLK TASARIMI VAKUMDU ══════════════════════════════════════
Önerilen kapı şuydu: *"`grep signOut()` tam 2 satır dönmeli."* Denetim çürüttü:
dosyada DÜZELTMEDEN ÖNCE de tam 2 çağrı vardı (biri kayıtlı dal, biri misafir
onayı). Yani kapı, kusur DURURKEN de yeşil yanıyordu — ölçtüğü şey değişmemişti.

Bu nöbet bunun yerine **butonun AKSİYON BLOĞUNU** ayıklar ve orada doğrudan
bir `signOut` çağrısı olup olmadığına bakar. Aksiyon bloğu yalnız bir onay
bayrağı set etmelidir; gerçek çıkış YALNIZ bir `confirmationDialog` içindeki
yıkıcı butonda olabilir.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 "Logout" butonunun aksiyon bloğunda `signOut` çağrısı YOK.
2. 🔴 Dosyada en az İKİ `confirmationDialog` var (misafir + kayıtlı).
3. 🔴 Her `signOut` çağrısı bir `role: .destructive` bloğunun içinde.
4. 🔴 `guest.signout.linkFirst` kayıtlı dala SIZMAMIŞ (tek geçiş).
5. 🔴 Misafirin "no way back in" cümlesi kayıtlı anahtarlara kopyalanmamış.

⚠ KAPSAM: yalnız `SwitchAccountSheet.swift`. Başka bir yüzey oturum kapatırsa
bu nöbet onu GÖRMEZ — kapsam notu bir mazeret değil, kapatılacak bir borçtur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SHEET = IOS_KOK / "CryptoHighway" / "Components" / "AccountInfo" / "SwitchAccountSheet.swift"
EN = IOS_KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
TR = IOS_KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"


def kodu_ayikla(src: str) -> str:
    """Yorumları düşür — kusuru ANLATAN yorum onu ÇÖZMÜŞ sayılmasın."""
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


def blok(kod: str, bas: int) -> str:
    """`bas` indisindeki `{`den başlayarak süslü parantez dengesiyle blok okur."""
    d = 0
    for i in range(bas, len(kod)):
        if kod[i] == "{":
            d += 1
        elif kod[i] == "}":
            d -= 1
            if d == 0:
                return kod[bas : i + 1]
    return ""


def main() -> int:
    if not SHEET.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {SHEET.name} yok — yol yanlış.")
        return 1

    kod = kodu_ayikla(SHEET.read_text(encoding="utf-8"))

    # 🔴 DEDEKTÖR KÖRLÜĞÜ: ayıklayıcı gövdeyi de yutuyorsa nöbet sağırdır.
    if "signOut" in kodu_ayikla("// SessionManager.shared.signOut()"):
        print("🔴 DEDEKTÖR KÖR: yorum içindeki çağrı kod sayılıyor.")
        return 1
    if "signOut" not in kod:
        print("🔴 VAKUM: dosyada hiç `signOut` yok — desen bozuk ya da dosya değişmiş.")
        return 1

    ihlaller: list[str] = []

    # ── 1. "Logout" butonunun AKSİYON bloğu (asıl ölçüm)
    #    Buton `Button {` ile başlar, `} label: {` ile biter. Etiketinden tanınır.
    aksiyon = ""
    for m in re.finditer(r"\bButton\s*\{", kod):
        b = blok(kod, m.end() - 1)
        if not b:
            continue
        # Bu butonun etiketi "Logout" mu? label bloğu aksiyondan HEMEN sonra gelir.
        kuyruk = kod[m.end() - 1 + len(b) : m.end() - 1 + len(b) + 260]
        if "Logout" in kuyruk:
            aksiyon = b
            break

    if not aksiyon:
        print('🔴 VAKUM: "Logout" butonunun aksiyon bloğu BULUNAMADI — desen bozuk.')
        return 1

    if re.search(r"\bsignOut\s*\(", aksiyon):
        ihlaller.append(
            '"Logout" butonunun AKSİYON bloğu doğrudan `signOut()` çağırıyor — '
            "oyuncu tek dokunuşla oturumdan düşer. Aksiyon yalnız bir onay "
            "bayrağı set etmeli."
        )

    # ── 2. İki onay dialogu var mı
    n_dialog = len(re.findall(r"\.confirmationDialog\s*\(", kod))
    if n_dialog < 2:
        ihlaller.append(
            f"Yalnız {n_dialog} `confirmationDialog` var — misafir ve kayıtlı "
            "dalların İKİSİ de onay taşımalı (ikiz ekran kuralı)."
        )

    # ── 3. Her signOut bir yıkıcı butonun içinde mi
    for m in re.finditer(r"\bsignOut\s*\(", kod):
        # Geriye doğru en yakın `Button(role: .destructive)` var mı — 400 karakterlik
        # pencere yeterli (dialog butonları kısa gövdelidir).
        once = kod[max(0, m.start() - 400) : m.start()]
        if "role: .destructive" not in once:
            satir = kod[: m.start()].count("\n") + 1
            ihlaller.append(
                f"satır ~{satir}: `signOut()` bir `role: .destructive` bloğunun "
                "İÇİNDE değil — yıkıcı eylem onay dışında duruyor."
            )

    # ── 4. `linkFirst` kayıtlı dala sızmamış (yalnız misafir dalının anlamı)
    n_link = len(re.findall(r"guest\.signout\.linkFirst", kod))
    if n_link != 1:
        ihlaller.append(
            f"`guest.signout.linkFirst` {n_link} kez geçiyor (beklenen 1) — "
            "kayıtlı oyuncunun bağlayacağı bir kayıt YOK; o seçenek oraya konmaz."
        )

    # ── 5. EN+TR lock-step + "geri dönüş yok" sızıntısı
    if not EN.exists() or not TR.exists():
        print("🔴 ÖLÇÜLEMEDİ: Localizable.strings bulunamadı.")
        return 1
    en_s, tr_s = EN.read_text(encoding="utf-8"), TR.read_text(encoding="utf-8")
    n_en = len(re.findall(r'"account\.signout\.', en_s))
    n_tr = len(re.findall(r'"account\.signout\.', tr_s))
    if n_en == 0 or n_tr == 0 or n_en != n_tr:
        ihlaller.append(
            f"`account.signout.*` anahtarları lock-step DEĞİL (en={n_en}, tr={n_tr}). "
            "⚠ Eksik anahtar SwiftUI'da hataya düşmez — anahtarın ADINI ekrana basar, "
            "yani 'çalışıyor' gibi görünür."
        )
    for ad, s in (("en", en_s), ("tr", tr_s)):
        for satir in s.split("\n"):
            if satir.startswith('"account.signout.') and re.search(
                r"way back|geri dönüş yok", satir
            ):
                ihlaller.append(
                    f"{ad}: misafirin geri-dönüşsüzlük cümlesi kayıtlı anahtara "
                    "KOPYALANMIŞ — kayıtlı oyuncu geri girebilir, bu cümle orada YALAN."
                )

    if ihlaller:
        print(f"🔴 ÇIKIŞ ONAYI KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ ÇIKIŞ ONAYI TEMİZ")
    print('   · "Logout" aksiyon bloğunda doğrudan `signOut` YOK')
    print(f"   · {n_dialog} onay dialogu (misafir + kayıtlı)")
    print("   · her `signOut` bir `role: .destructive` içinde")
    print(f"   · `account.signout.*` lock-step: en={n_en} tr={n_tr}")
    print("   ⚠ KAPSAM: yalnız SwitchAccountSheet. Başka yüzey oturum kapatırsa görülmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
