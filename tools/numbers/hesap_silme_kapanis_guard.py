#!/usr/bin/env python3
"""
HESAP SİLME KAPANIŞ NÖBETİ — "hesap yok" bir hata değil, BAŞARIDIR (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucu `deleteUser` bu turda Firebase hesabını KENDİSİ silmeye başladı; silme
artık istemcinin iyi niyetine bırakılmıyor (istemciye bırakılan silme, silme
değil DİLEKTİR — uygulama kapanırsa uid Firebase'de kalırdı).

Bunun istemcide bir yan etkisi var: `performFirebaseDelete` içindeki İKİNCİ
çağrı normal şartlarda artık `userNotFound` (17011) ile döner. Eski kod bu kodu
tanımıyordu ve şu dala düşüyordu:

    } else {
        self.deleteStrandedAfterDataWipe = true      ← "veri gitti, oturum kaldı"
        self.deleteAuthUserError = ...
    }

Yani hesabı SORUNSUZ silinmiş oyuncuya mahsur-kaldın alert'i gösterilirdi:
**silmenin başarılı olduğu an, başarısız olduğu anla aynı görünüyordu.**

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `performFirebaseDelete` gövdesinde `AuthErrorCode.userNotFound` KODDA
   (yorumda değil) işleniyor.
2. 🔴 O dal `deleteStrandedAfterDataWipe`a DOKUNMUYOR ve başarı çıkışını
   (`finishFirebaseDelete` / `onSuccess?()`) çağırıyor.
3. 🔴 `deleteStrandedAfterDataWipe = true` ataması bu fonksiyonda hâlâ TAM 1
   kez var — gerçek mahsur dalı sökülmedi (dönüştür, silme).
4. 🔴 Başarı çıkışı `GuestSession.isAutoRecoverySuppressed` + `clearDeviceMarkers`
   taşıyor: silinen misafir bir sonraki açılışta taze P1X ile DİRİLEMEZ.

⚠ VAKUM: dosya/sembol bulunamazsa ya da dedektör yorumu kod sanıyorsa nöbet
KIRMIZI döner. "İhlal yok" ile "hiçbir şey ölçülemedi" aynı şekle sahip olamaz.

⚠ KAPSAM: yalnız istemci tarafı. Sunucunun uid'i gerçekten sildiği
(`user.service.ts` → `admin.auth().deleteUser`) sunucu deposunda
`tests/user/account-delete-cleanup.test.ts` ile çivilidir; bu nöbet oraya
BAKAMAZ (ayrı depo). İki taraf birlikte doğrudur: sunucu silmeyi bırakırsa
buradaki `userNotFound = başarı` varsayımı sessizce yanlışlaşır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
VM = IOS_KOK / "CryptoHighway" / "ViewModel" / "UserViewModel.swift"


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


def govde(kod: str, imza: str) -> str:
    """`imza` ile başlayan fonksiyonun gövdesini döndürür (yoksa boş dize)."""
    i = kod.find(imza)
    if i < 0:
        return ""
    j = kod.find("{", i)
    return blok(kod, j) if j >= 0 else ""


def main() -> int:
    if not VM.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {VM.name} yok — yol yanlış.")
        return 1

    ham = VM.read_text(encoding="utf-8")
    kod = kodu_ayikla(ham)

    # ── 🔴 DEDEKTÖR KÖRLÜĞÜ: ayıklayıcı yorumu kod sayıyorsa her iddia boştur.
    if "userNotFound" in kodu_ayikla("// AuthErrorCode.userNotFound.rawValue"):
        print("🔴 DEDEKTÖR KÖR: yorumdaki kod, kod sayılıyor.")
        return 1

    perform = govde(kod, "private func performFirebaseDelete")
    if not perform:
        print("🔴 VAKUM: `performFirebaseDelete` gövdesi BULUNAMADI — desen bozuk.")
        return 1
    # Gövde gerçekten silme yolunu mu taşıyor? (yanlış sembol yakalanmasın)
    if "deleteAccount()" not in perform:
        print("🔴 VAKUM: yakalanan gövdede `deleteAccount()` yok — yanlış sembol.")
        return 1

    ihlaller: list[str] = []

    # ── 1. userNotFound dalı KODDA var mı
    m = re.search(r"if\s+nsError\.code\s*==\s*AuthErrorCode\.userNotFound\.rawValue", perform)
    if not m:
        ihlaller.append(
            "`performFirebaseDelete` `AuthErrorCode.userNotFound` kodunu HİÇ "
            "işlemiyor — sunucu uid'i zaten sildiği için bu dal artık NORMAL "
            "yoldur; işlenmezse `else` dalına düşer ve hesabı sorunsuz silinmiş "
            "oyuncuya 'veri gitti, oturum kaldı' alert'i gösterilir."
        )
        dal = ""
    else:
        j = perform.find("{", m.end())
        dal = blok(perform, j) if j >= 0 else ""
        if not dal:
            ihlaller.append("`userNotFound` dalının bloğu okunamadı — desen bozuk.")

    # ── 2. Dal MAHSUR bayrağına dokunmuyor ve başarı çıkışını çağırıyor
    if dal:
        if "deleteStrandedAfterDataWipe" in dal:
            ihlaller.append(
                "`userNotFound` dalı `deleteStrandedAfterDataWipe`a DOKUNUYOR — "
                "hesap yoksa oyuncu mahsur DEĞİLDİR, silme tamamlanmıştır."
            )
        if not re.search(r"finishFirebaseDelete\s*\(|onSuccess\?\s*\(\)", dal):
            ihlaller.append(
                "`userNotFound` dalı başarı çıkışını (`finishFirebaseDelete` / "
                "`onSuccess?()`) ÇAĞIRMIYOR — akış sessizce durur, oyuncu "
                "yükleniyor hâlinde kalır."
            )

    # ── 3. Gerçek mahsur dalı sökülmemiş (dönüştür, silme)
    n_mahsur = len(re.findall(r"deleteStrandedAfterDataWipe\s*=\s*true", perform))
    if n_mahsur != 1:
        ihlaller.append(
            f"`deleteStrandedAfterDataWipe = true` bu fonksiyonda {n_mahsur} kez "
            "geçiyor (beklenen 1) — 0 ise gerçek mahsur hâli artık hiç "
            "bildirilmiyor, 1'den çoksa dal çoğalmış."
        )

    # ── 4. Başarı çıkışı misafir dirilişini bastırıyor
    finish = govde(kod, "private func finishFirebaseDelete")
    if not finish:
        ihlaller.append(
            "`finishFirebaseDelete` YOK — başarı adımları dallara kopyalanmış "
            "demektir; biri güncellenip diğeri unutulur."
        )
    else:
        for gerekli in ("isAutoRecoverySuppressed", "clearDeviceMarkers", "onSuccess?()"):
            if gerekli not in finish:
                ihlaller.append(
                    f"`finishFirebaseDelete` `{gerekli}` taşımıyor — silinen "
                    "misafir bir sonraki açılışta taze bakiyeyle DİRİLİR."
                )

    if ihlaller:
        print(f"🔴 HESAP SİLME KAPANIŞI KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ HESAP SİLME KAPANIŞI TEMİZ")
    print("   · `userNotFound` KODDA işleniyor ve BAŞARI sayılıyor")
    print("   · o dal `deleteStrandedAfterDataWipe`a dokunmuyor")
    print(f"   · gerçek mahsur dalı duruyor (= true × {n_mahsur})")
    print("   · başarı çıkışı misafir dirilişini bastırıyor")
    print("   ⚠ KAPSAM: istemci tarafı. Sunucu silmesi ayrı depoda çivili.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
