#!/usr/bin/env python3
"""SIWA İPTAL NÖBETİ (2026-09-05, HAT ⑯ · 18.9 — Apple 5.1.1(v) / 2022-06-30)

Ölçüldü: eski yol girişte saklanan tek kullanımlık Apple kodunu (~5 dk ömür) silme anında
kullanıyordu ve `revokeToken`u sunucu DELETE'ten SONRA (Firebase kullanıcısı silinmişken)
çağırıyordu → grant pratikte HİÇ iptal edilmiyordu, sessizce.

Korunanlar:
  1. `Service/SiwaIptal.swift` var; `revokeToken(withAuthorizationCode:` YALNIZ orada;
     vazgeçme ayrımı (`isUserCancellation`) + telemetri (`authStep(.siwaRevoke` · `report(.siwaRevoke`).
  2. `UserViewModel.deleteAuthUser`: `apple.com` kapısı → `SiwaIptal.calistir` sunucu silmesinden
     (`UserService.shared.deleteAuthUser(`) ÖNCE; `.vazgecti` dalı sunucuya GİTMEZ.
  3. Kod SAKLANMAZ: `siwa.lastAuthCode` / `siwaAuthCodeKey` / `stashAppleAuthorizationCode` hiçbir yerde.
  4. `AccountInfo` silme tuşu `appleKodu:` ile `tazeAppleYetkiKodu` geçirir; `AuthTelemetry.AuthStep`
     `siwaRevoke = "siwa_revoke"` tanımlı.

Mutasyon: `SiwaIptal.calistir` çağrısı sunucu silmesinden sonraya alınır ⇒ 🔴 · `.vazgecti` dalı
`sunucuSil` çağırır ⇒ 🔴 · `siwa.lastAuthCode` stash'i geri gelir ⇒ 🔴 · `report(.siwaRevoke` silinir ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
SIWA = APP / "Service/SiwaIptal.swift"
UVM = APP / "ViewModel/UserViewModel.swift"
AVM = APP / "ViewModel/AuthViewModel.swift"
ACC = APP / "View/Main/Profile/ProfileSubViews/AccountInfo.swift"
TEL = APP / "Service/AuthTelemetry.swift"


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    """`imza` ile başlayan fonksiyonun gövdesi (parantez dengesiyle)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    derinlik, k = 0, j
    while k < len(kaynak):
        c = kaynak[k]
        if c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[j : k + 1]
        k += 1
    return kaynak[j:]


def main() -> int:
    hata = []
    for p in (SIWA, UVM, AVM, ACC, TEL):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}")
            return 1
    siwa, uvm, avm, acc, tel = (yorumsuz(p.read_text(encoding="utf-8")) for p in (SIWA, UVM, AVM, ACC, TEL))

    # 1. tek yer + vazgeçme + telemetri
    if "revokeToken(withAuthorizationCode:" not in siwa:
        hata.append("SiwaIptal revokeToken çağırmıyor")
    if "AuthTelemetry.isUserCancellation(" not in siwa or ".vazgecti" not in siwa:
        hata.append("SiwaIptal vazgeçmeyi ayırmıyor (iptal = silme durur)")
    if "authStep(.siwaRevoke, .ok" not in siwa:
        hata.append("SiwaIptal başarıyı huniye yazmıyor (siwa_revoke ok yok)")
    if "authStep(.siwaRevoke, .blocked" not in siwa:
        hata.append("SiwaIptal vazgeçmeyi huniye yazmıyor (1001 her zaman kullanıcı iptali değil — sessiz)")
    if 'AppLocale.t("account.delete.appleNotVerified")' not in uvm:
        hata.append("vazgeçmede oyuncuya mesaj yok ('silme hiçbir şey yapmıyor' görünür)")
    # Her düşüş dalı AYRI raporlar: yetki (Apple sayfası) · revoke (Firebase) · oturum (currentUser yok).
    for asama in ("yetki", "revoke", "oturum"):
        if not re.search(r"report\(\s*\.siwaRevoke[^)]*\"asama\":\s*\"" + asama + r"\"", siwa, flags=re.S):
            hata.append(f"SiwaIptal `{asama}` düşüşünü raporlamıyor (sessiz düşme)")
    baska = []
    for p in APP.rglob("*.swift"):
        if p == SIWA:
            continue
        if "revokeToken(withAuthorizationCode:" in yorumsuz(p.read_text(encoding="utf-8")):
            baska.append(str(p.relative_to(APP)))
    if baska:
        hata.append(f"revokeToken SiwaIptal dışında da çağrılıyor: {baska}")

    # 2. sıra: apple kapısı → SiwaIptal → sunucu; vazgeçme sunucuya gitmez
    g = govde(uvm, "func deleteAuthUser(")
    if not g:
        hata.append("UserViewModel.deleteAuthUser bulunamadı (vakum)")
    else:
        if 'contains("apple.com")' not in g or "SiwaIptal.calistir(" not in g:
            hata.append("deleteAuthUser apple.com kapısında SiwaIptal çağırmıyor")
        # Sıra: gövdede İLK sunucu çağrısı (`sunucuSil(`) SiwaIptal'den SONRA olmalı.
        i_siwa, i_sunucu = g.find("SiwaIptal.calistir("), g.find("sunucuSil(")
        if i_sunucu < 0:
            hata.append("deleteAuthUser sunucuya hiç gitmiyor (vakum)")
        elif i_siwa >= 0 and i_sunucu < i_siwa:
            hata.append("SIRA: sunucu DELETE SiwaIptal'den önce (Firebase kullanıcısı silinmişken revoke düşer)")
        # Sunucudan SONRAKİ hiçbir adımda iptal denenmez (Firebase kullanıcısı artık yok).
        for imza in ("private func sunucuSil(", "private func deleteFirebaseAccount(", "private func performFirebaseDelete("):
            if "SiwaIptal" in govde(uvm, imza):
                hata.append(f"SIRA: {imza.split('(')[0].split()[-1]} içinde SiwaIptal (sunucudan sonra revoke düşer)")
        m = re.search(r"if sonuc == \.vazgecti \{(.*?)\}", g, flags=re.S)
        if not m:
            hata.append("deleteAuthUser .vazgecti dalı yok")
        elif "sunucuSil(" in m.group(1) or "return" not in m.group(1):
            hata.append(".vazgecti dalı sunucuya gidiyor (vazgeçen oyuncunun hesabı silinir)")
    if "UserService.shared.deleteAuthUser(" not in uvm:
        hata.append("UserViewModel sunucu DELETE çağrısı yok (vakum)")

    # 3. stash yok
    for p in APP.rglob("*.swift"):
        m = p.read_text(encoding="utf-8")
        for kelime in ("siwa.lastAuthCode", "siwaAuthCodeKey", "stashAppleAuthorizationCode"):
            if kelime in yorumsuz(m):
                hata.append(f"kod stash'i geri gelmiş: {kelime} @ {p.relative_to(APP)}")

    # 4. bağ + aşama
    if "deleteAuthUser(appleKodu:" not in acc or "tazeAppleYetkiKodu()" not in acc:
        hata.append("AccountInfo silme tuşu taze Apple kodunu geçirmiyor")
    if "func tazeAppleYetkiKodu() async throws -> String" not in avm:
        hata.append("AuthViewModel.tazeAppleYetkiKodu yok")
    if 'case siwaRevoke = "siwa_revoke"' not in tel:
        hata.append("AuthStep.siwaRevoke tanımlı değil")

    # 5. SDK tuzağı: currentUser nil → revokeToken completion'ı hiç dönmez (sonsuz await).
    g2 = govde(siwa, "static func calistir(")
    i_kapi, i_revoke = g2.find("Auth.auth().currentUser != nil"), g2.find("revokeToken(withAuthorizationCode:")
    if i_kapi < 0 or i_revoke < 0 or i_kapi > i_revoke:
        hata.append("SiwaIptal revoke'tan önce currentUser kapısı yok (SDK: nil'de completion dönmez → silme asılı)")

    # 6. Silme ölçülebilir: account_delete enter (tuş) + ok (Firebase hesabı gitti).
    if 'case accountDelete = "account_delete"' not in tel:
        hata.append("AuthStep.accountDelete tanımlı değil (silme sayısı ölçülemez)")
    if "authStep(.accountDelete, .enter)" not in govde(uvm, "func deleteAuthUser("):
        hata.append("deleteAuthUser account_delete enter yok")
    if "authStep(.accountDelete, .ok)" not in govde(uvm, "private func finishFirebaseDelete("):
        hata.append("finishFirebaseDelete account_delete ok yok")

    if hata:
        print(f"🔴 SIWA İPTAL NÖBETİ: {len(hata)} ihlal")
        for h in hata:
            print("   ✕ " + h)
        return 1
    print("✅ SIWA İPTAL NÖBETİ TEMİZ — taze kod · revoke sunucudan önce · vazgeçme silmez · stash yok · telemetri")
    return 0


if __name__ == "__main__":
    sys.exit(main())
