#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X309 iOS dilimi: dil değişince sunucu-dilli önbellek düşer (KARAR 166 · mimari notu § 4.2 I1–I3, 2026-11-16)

Ölçüm (`X309-MIMARI-NOTU-2026-11-16.md` § 4.2): sunucu zil satırını isteğin dilinde verir (`Accept-Language` →
`req.locale`, Server dilimi `sk-x309-zil-dili`). iOS dil değişiminde yalnız kökü yeniden kuruyordu; zil listesi
`UserRepository`de 10 dk önbellekli ve tekil depo dil değişiminden sağ çıkıyordu → yeni dilde eski dilin satırları.
I2 taraması (`Service/Repository/` 14 depo): uçları `req.locale` ile giydiren dört depo (User eşyalar + zil ·
Games `/games` · Signal `/intel/current` · StoreItems `/store/items`); ötekilerin uçları dile bakmıyor.

  R1 KÖK ÖNCESİ — `.languageChanged` → `reloadApp`; `reloadApp` dört depo düşürücüsünü `startAppCoordinator`dan
     ÖNCE çağırır. Rol: `Service/Repository/` altındaki her depo aşağıdaki iki tablodan birinde sınıflı; yeni depo
     sınıflanmadan gelirse 🔴 (dil değişiminden sağ çıkan sunucu-dilli önbellek sessizce doğmasın).
  R2 BAŞLIK — `Service/Core/APIClient.swift` her isteğe `Accept-Language`'ı `AppLocale.pushLocale()`den yazar
     (tek yer); `pushLocale` uygulama dilini (`AppLocale.code` = `UygulamaDili.kod`, `app_language`) okur, cihaz dilini
     yalnız tanınmayan kodda.
  R3 ÇEVİRMEDEN — zil ekranı (`View/Main/Profile/ProfileSubViews/Notifications.swift`) sunucunun `title / body`sını
     aynen geçirir, `NotificationsItem` `String` olarak (`Text(title)`, verbatim) basar; istemci zil metnini
     ÇEVİRMEZ (`AppLocale.t` / `LocalizedStringKey` / `NSLocalizedString` ile sarmaz).
  V1 VAKUM — dosyalar okunur; okunamayan / çapası bulunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x309_zil_dili_guard.py · Mutasyon: `x309_zil_dili_mutasyon.py` (SK_X309_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X309_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"

# Sunucu-dilli metin saklayan depo → dil değişiminde çağrılan düşürücü (I2 ölçümü).
DILLI = {
    "UserRepository": "invalidateAll()",       # /users/:id/items (getUserItems locale) + /users/:id/notifications (K2)
    "GamesRepository": "invalidate()",         # /games → listGame(query, req.locale)
    "SignalRepository": "invalidateAll()",     # /intel/current → getCurrentSignal(req.locale)
    "StoreItemsRepository": "invalidateAllItems()",  # /store/items → listStoreItem(query, req.locale)
}
# Uçları dile bakmayan depolar (I2 ölçümü; Server `req.locale` okumuyor) — düşürülmez.
DILSIZ = {
    "AuthRepository",          # /users/:id
    "AvatarRepository",        # /avatars
    "CaravanRepository",       # /caravan/items/current
    "CaravanTopupsRepository",  # /caravan/topups
    "FavoritesRepository",     # /favorites
    "FriendsRepository",       # /friends, /friends/requests
    "LeaderBoardRepository",   # /leaderboards/:title
    "MarketPlaceRepository",   # önbelleksiz
    "OrdersRepository",        # /processing-queue
    "PositionsRepository",     # /active-intel
}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.relative_to(KOK) if p.is_relative_to(KOK) else p} ({e})")
        return ""


def fonksiyon_govdesi(metin: str, imza: str) -> str | None:
    i = metin.find(imza)
    if i < 0:
        return None
    j = metin.find("{", i)
    if j < 0:
        return None
    derinlik = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            derinlik += 1
        elif metin[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[j:k + 1]
    return None


def acik_bloklar(metin: str, i: int) -> list[int]:
    """`i` konumunu saran açık `{` konumları (dıştan içe)."""
    yigin: list[int] = []
    for k, c in enumerate(metin[:i]):
        if c == "{":
            yigin.append(k)
        elif c == "}" and yigin:
            yigin.pop()
    return yigin


def main() -> int:
    yasa: dict[str, list[str]] = {"R1": [], "R2": [], "R3": [], "V1": []}

    # R1 · reloadApp önbelleği kökten ÖNCE düşürür + depo rol taraması
    sd = oku(APP / "SceneDelegate.swift", yasa)
    if sd:
        if not re.search(r"selector: #selector\(reloadApp\),\s*name: \.languageChanged,", sd):
            yasa["R1"].append("`.languageChanged` bildirimi `reloadApp`a bağlı değil")
        g = fonksiyon_govdesi(sd, "@objc private func reloadApp()")
        if g is None:
            yasa["V1"].append("SceneDelegate.swift: `reloadApp` gövdesi bulunamadı")
        else:
            kur = g.find("self.startAppCoordinator(window: window)")
            if kur < 0 or g.count("startAppCoordinator(") != 1:
                yasa["R1"].append("`reloadApp` kökü tek yerden (`self.startAppCoordinator(window: window)`) kurmuyor")
            for depo, dusur in DILLI.items():
                cagri = f"{depo}.shared.{dusur}"
                i = g.find(cagri)
                if i < 0:
                    yasa["R1"].append(f"`reloadApp` `{cagri}` çağırmıyor (sunucu-dilli önbellek dil değişiminden sağ çıkar)")
                elif kur >= 0 and i > kur:
                    yasa["R1"].append(f"`{cagri}` kökten SONRA (yeni kök ilk okuyuşta eski dilin önbelleğini alır)")
                elif kur >= 0 and acik_bloklar(g, i) != acik_bloklar(g, kur):
                    yasa["R1"].append(f"`{cagri}` kökle aynı blokta değil (ertelenmiş / koşullu blokta: kökten önce koşacağı garanti değil)")
    depolar_dizini = APP / "Service" / "Repository"
    try:
        depolar = {p.stem for p in depolar_dizini.glob("*.swift")}
    except OSError as e:
        depolar = set()
        yasa["V1"].append(f"Service/Repository okunamadı: {e}")
    if len(depolar) < len(DILLI) + len(DILSIZ):
        yasa["V1"].append(f"Service/Repository {len(depolar)} depo (≥ {len(DILLI) + len(DILSIZ)} beklenir)")
    for ad in sorted(depolar - set(DILLI) - DILSIZ):
        yasa["R1"].append(f"{ad}: sınıflanmamış depo — önbelleği sunucu-dilli metin saklıyorsa `reloadApp`ta düşer, "
                          "saklamıyorsa DILSIZ tablosuna gerekçesiyle girer")
    for depo, dusur in DILLI.items():
        t = oku(depolar_dizini / f"{depo}.swift", yasa)
        if t and f"func {dusur.rstrip('()')}()" not in t:
            yasa["R1"].append(f"{depo}: düşürücü `{dusur}` tanımlı değil")
        if t and not re.search(r"queue = DispatchQueue\(\s*label: \"[^\"]+\",\s*qos: \.\w+\s*\)", t):
            yasa["R1"].append(f"{depo}: önbellek kuyruğu seri değil (async silme, sonraki sync okumadan önce koşmayabilir)")

    # R2 · Accept-Language uygulama dilinden
    api = oku(APP / "Service" / "Core" / "APIClient.swift", yasa)
    if api:
        dogru = 'req.setValue(AppLocale.pushLocale(), forHTTPHeaderField: "Accept-Language")'
        if api.count(dogru) != 1:
            yasa["R2"].append("APIClient `Accept-Language`'ı tek yerden `AppLocale.pushLocale()`den yazmıyor")
        if api.count('"Accept-Language"') != 1:
            yasa["R2"].append(f"APIClient `Accept-Language`'a {api.count(chr(34) + 'Accept-Language' + chr(34))} yerde dokunuyor (1 beklenir)")
        i_dil, i_ek = api.find(dogru), api.find("additionalHeaders.forEach")
        if i_dil >= 0 and i_ek >= 0 and i_ek < i_dil:
            yasa["R2"].append("ek başlıklar `Accept-Language`'tan önce yazılıyor (uygulama dili ezilir)")
    loc = oku(APP / "Utils" / "AppLocale.swift", yasa)
    if loc:
        g = fonksiyon_govdesi(loc, "static func pushLocale() -> String")
        if g is None:
            yasa["V1"].append("AppLocale.swift: `pushLocale` bulunamadı")
        else:
            if "switch code.lowercased().prefix(2) {" not in g:
                yasa["R2"].append("`pushLocale` uygulama dilini (`code`) okumuyor")
            if 'case "tr": return "tr-TR"' not in g or 'case "en": return "en-US"' not in g:
                yasa["R2"].append("`pushLocale` tr → tr-TR / en → en-US eşlemesini yapmıyor")
        if "static var code: String { UygulamaDili.kod }" not in loc:
            yasa["R2"].append("`AppLocale.code` uygulama dilinden (`UygulamaDili.kod`) okunmuyor")
    ud = oku(APP / "Utils" / "BuyukHarf.swift", yasa)
    if ud and 'UserDefaults.standard.string(forKey: "app_language")' not in ud:
        yasa["R2"].append("`UygulamaDili.kod` `app_language`'tan okunmuyor")

    # R3 · zil ekranı title / body'yi çevirmeden basar
    nt = oku(APP / "View" / "Main" / "Profile" / "ProfileSubViews" / "Notifications.swift", yasa)
    if nt:
        if "title: item.title,\n" not in nt or "description: item.body,\n" not in nt:
            yasa["R3"].append("zil ekranı sunucunun `title / body`sını aynen geçirmiyor")
        if re.search(r"(AppLocale\.t|LocalizedStringKey|NSLocalizedString|String\(localized:)\(\s*item\.(title|body)", nt):
            yasa["R3"].append("zil ekranı sunucunun `title / body`sını çeviriyor")
    ni = oku(APP / "Components" / "Profile" / "NotificationsItem.swift", yasa)
    if ni:
        if "    var title: String = \"\"\n" not in ni or "    var description: String = \"\"\n" not in ni:
            yasa["R3"].append("`NotificationsItem` başlık / gövdeyi `String` olarak almıyor")
        if "Text(title)" not in ni or "Text(isDetail ? description : truncatedDescription)" not in ni:
            yasa["R3"].append("`NotificationsItem` başlık / gövdeyi `String` (verbatim) basmıyor")
        if re.search(r"(AppLocale\.t|LocalizedStringKey|NSLocalizedString|String\(localized:)\(\s*(title|description|truncatedDescription)", ni):
            yasa["R3"].append("`NotificationsItem` başlık / gövdeyi çeviriyor")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x309_zil_dili:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x309_zil_dili: R1 dil değişince {len(DILLI)} sunucu-dilli depo kökten önce düşer "
          f"({len(depolar)} depo sınıflı) · R2 Accept-Language = uygulama dili (tek yer) · "
          f"R3 zil title/body çevrilmeden basılır")
    return 0


if __name__ == "__main__":
    sys.exit(main())
