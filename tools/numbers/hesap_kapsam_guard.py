#!/usr/bin/env python3
"""HESAP KAPSAMI NÖBETİ (2026-09-06, HAT ㉕ · 20.33)

Ölçüldü: oyuncunun KAZANDIĞI her şey `UserDefaults.standard`da cihaz-global duruyordu ve
`SessionManager.signOut()` hiçbirine dokunmuyordu. Uygulamada `SwitchAccountSheet` VAR (çoklu
hesap tasarlanmış bir yol) ⇒ aynı telefonda ikinci hesap açan oyuncu öncekinin tüm-zamanlar
rekorunu, kuşandığı doktrinini, streak/TME/rekor defterini KENDİSİNİNMİŞ gibi görüyordu.

Korunanlar:
  1. `HesapKapsami` üç listeyi taşır: HESAP (silinir) · CİHAZ (kalır) · KORUNAN (asla silinmez).
  2. **KAPSAM ELLE HATIRLANMAZ:** kaynaktaki HER `UserDefaults`/`@AppStorage` anahtarı çıkarılır;
     üç listeden birinde OLMAYAN anahtar KIRMIZI yakar. Yeni anahtar → sınıflandırma ZORUNLU.
  3. `lfaPeakCombo` (20.33'ün adı geçen kalemi) HESAP kapsamında.
  4. `iap.grantRoutes.v1` KORUNAN — silinirse "oyuncu ödedi, ürünü almadı" doğar. Telemetri
     kuyrukları da KORUNAN (silinirse ölçüm kaybolur).
  5. `hesapKapsamli` ÖNCE KORUNAN'a bakar (kapsam çakışmasında para/kuyruk kazanır).
  6. Silme anı uid DEĞİŞİMİ (çıkış değil): `guard onceki != uid` + ilk görülen cihazda silme YOK
     (yalnız imza yazılır) — kendi hesabına dönen oyuncu rekorunu bulur.
  7. `SessionManager.evaluate` çağırır (auth durumunun TEK hunisi; `isLinking`/`.signingUp`
     kapılarının ALTINDA — misafir→hesap bağlama uid'i korur, ilerleme silinmez).
  8. Silme `dictionaryRepresentation()` üzerinden döner (elle anahtar sayma yok) ve sayıyı döndürür;
     hesap değişimi `account_switch` olayıyla SAYILIR (sessiz düşme yok).

Mutasyon: `lfaPeakCombo` CİHAZ'a taşınır ⇒ 🔴 · çağrı `evaluate`den sökülür ⇒ 🔴 ·
`iap.grantRoutes.v1` HESAP'a taşınır ⇒ 🔴 · sınıflandırılmamış yeni anahtar ⇒ 🔴 ·
uid karşılaştırması sökülür (her açılışta siler) ⇒ 🔴 · KORUNAN kontrolü sona alınır ⇒ 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
KAPSAM = APP / "Service/HesapKapsami.swift"
OTURUM = APP / "Service/SessionManager.swift"

# UserDefaults'a AİT OLMAYAN `forKey:` çağrıları (KVC · Dictionary · Core Animation:
# `layer.add(anim, forKey:)` / `removeAnimation(forKey:)` / `animation(forKey:)` —
# 2026-10-02 Item Terminal perf onarımı, CA animasyon anahtarları "spin"/"depth"/
# "geriSayim" hesap anahtarı değildir)
YABANCI = re.compile(r"\.value\(forKey:|removeValue\(forKey:|setValue\([^)]*forKey:"
                     r"|\.add\([^)]*forKey:|removeAnimation\(forKey:|\banimation\(forKey:")
UD = re.compile(r"UserDefaults|\bdefaults\s*\.|\bd\s*\.(set|string|bool|integer|double|data|object|removeObject)")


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


def liste(kaynak: str, ad: str) -> set:
    """`static let <ad>: Set<String> = [ … ]` / `[String] = [ … ]` içindeki literalleri döndürür."""
    m = re.search(r"static let " + ad + r"\s*:\s*(?:Set<String>|\[String\])\s*=\s*\[", kaynak)
    if not m:
        return set()
    i = m.end() - 1
    d, k = 0, i
    while k < len(kaynak):
        if kaynak[k] == "[":
            d += 1
        elif kaynak[k] == "]":
            d -= 1
            if d == 0:
                break
        k += 1
    return set(re.findall(r'"([^"]+)"', kaynak[i:k]))


def anahtarlari_topla() -> dict:
    """kaynak dosyalardan {anahtar|önek: [dosya…]} — interpolasyonlu anahtar önek sayılır."""
    bulunan = {}

    def ekle(k, p):
        k = k.split("\\(")[0]
        if not k:                      # `"\(a):\(b)"` = sözlük anahtarı, UserDefaults değil
            return
        bulunan.setdefault(k, set()).add(str(p.relative_to(KOK)))

    for p in sorted(APP.rglob("*.swift")):
        if p == KAPSAM:
            continue
        ham = p.read_text(encoding="utf-8")
        metin = yorumsuz(ham)
        satirlar = metin.split("\n")
        # (a) @AppStorage("KEY")
        for k in re.findall(r'@AppStorage\("([^"]+)"\)', metin):
            ekle(k, p)
        # (b) forKey: "KEY" — yabancı API'ler hariç
        for satir in satirlar:
            if YABANCI.search(satir):
                continue
            for k in re.findall(r'forKey:\s*"([^"]+)"', satir):
                ekle(k, p)
        # (c) sabitten kurulan anahtarlar: aynı dosyada UserDefaults ile KULLANILIYORSA
        sabitler = re.findall(r'\blet\s+(\w+)\s*(?::\s*String\s*)?=\s*"([^"]+)"', metin)
        if sabitler and UD.search(metin):
            for ad, deger in sabitler:
                for satir in satirlar:
                    if re.search(r"\b" + re.escape(ad) + r"\b", satir) and UD.search(satir):
                        ekle(deger, p)
                        break
    return bulunan


def main() -> int:
    for p in (KAPSAM, OTURUM):
        if not p.exists():
            print(f"🔴 dosya yok: {p.relative_to(KOK)}")
            return 1
    kapsam = yorumsuz(KAPSAM.read_text(encoding="utf-8"))
    oturum = yorumsuz(OTURUM.read_text(encoding="utf-8"))
    hata = []

    hesap = liste(kapsam, "hesapAnahtarlari")
    hesapOn = liste(kapsam, "hesapOnEkleri")
    cihaz = liste(kapsam, "cihazAnahtarlari")
    cihazOn = liste(kapsam, "cihazOnEkleri")
    korunan = liste(kapsam, "korunanAnahtarlar")

    # 1. üç liste var
    if not hesap or not cihaz or not korunan:
        hata.append("HesapKapsami listeleri okunamadı (hesap/cihaz/korunan) — vakum")
    # çakışma
    for a in sorted(hesap & cihaz):
        hata.append(f"anahtar HEM hesap HEM cihaz listesinde: {a}")

    # 3-4. çivilenen kalemler
    if "lfaPeakCombo" not in hesap:
        hata.append("`lfaPeakCombo` HESAP kapsamında değil — 20.33'ün ta kendisi")
    if "iap.grantRoutes.v1" not in korunan:
        hata.append("`iap.grantRoutes.v1` KORUNAN değil — silinirse ödenen ürün teslim edilmez")
    for kuyruk in ("chw.funnelTelemetry.pending", "chw.authTelemetry.pending", "chw.analytics.pending"):
        if kuyruk not in korunan:
            hata.append(f"bekleyen telemetri kuyruğu KORUNAN değil: {kuyruk}")
    # `ilk_iddia_capasi_guard`ın B ŞIKKI bu listeye dayanıyor: iki "İLK" çapası
    # hesap kapsamından düşerse ikinci hesap töreni HİÇ görmez (o nöbetin
    # başlığında 2026-09-06'da kapandı diye yazılı — iddia burada tutulur).
    for capa in ("hasSeenFirstLiquidation", "hasSeenFirstTriumph"):
        if capa not in hesap:
            hata.append(f"`{capa}` HESAP kapsamından düşmüş — ikinci hesap kendi 'İLK'ini yaşayamaz (ilk_iddia_capasi B şıkkı)")

    # 5. KORUNAN önce bakılıyor
    g = govde(kapsam, "static func hesapKapsamli(")
    if not g:
        hata.append("hesapKapsamli yok")
    else:
        ik = g.find("korunanAnahtarlar")
        ih = g.find("hesapAnahtarlari")
        if ik < 0 or ih < 0 or ik > ih:
            hata.append("hesapKapsamli KORUNAN'a ÖNCE bakmıyor (para/kuyruk kapsam çakışmasını kaybeder)")

    # 6. uid kapısı + ilk cihazda silme yok
    t = govde(kapsam, "static func hesapDegistiyseTemizle(")
    if not t:
        hata.append("hesapDegistiyseTemizle yok")
    else:
        if "guard onceki != uid else { return 0 }" not in t:
            hata.append("uid karşılaştırması yok — her açılışta silme riski")
        if "guard let onceki, !onceki.isEmpty else { return 0 }" not in t:
            hata.append("ilk görülen cihazda silme engellenmiyor (sürüm yükseltmesi oyuncunun verisini siler)")
        if "FunnelTelemetry.shared.emit(.accountSwitch" not in t:
            hata.append("hesap değişimi SAYILMIYOR (sessiz düşme; sıklık ölçülemez)")
        if "uid" in t.split("emit(.accountSwitch")[-1][:120]:
            hata.append("account_switch olayına uid gönderiliyor (gizlilik)")

    # 8. silme dictionaryRepresentation üzerinden
    tm = govde(kapsam, "static func temizle(")
    if not tm or "dictionaryRepresentation()" not in tm or "hesapKapsamli(" not in tm:
        hata.append("temizle() anahtar kümesini dictionaryRepresentation()+hesapKapsamli üzerinden dönmüyor")

    # 7. çağrı yeri: evaluate gövdesi
    ev = govde(oturum, "private func evaluate(user:")
    if not ev:
        hata.append("SessionManager.evaluate okunamadı")
    elif "HesapKapsami.hesapDegistiyseTemizle(uid: user.uid)" not in ev:
        hata.append("SessionManager.evaluate hesap sınırını çağırmıyor")
    else:
        # isLinking kapısı ALTINDA olmalı (bağlanan misafirin ilerlemesi silinmemeli)
        if ev.find("isLinking") > ev.find("HesapKapsami.hesapDegistiyseTemizle"):
            hata.append("hesap sınırı `isLinking` kapısının ÜSTÜNDE — bağlanan misafirin ilerlemesi silinir")

    # 2. KAPSAM MEKANİZMASI: her anahtar sınıflandırılmış mı
    bilinen_on = list(hesapOn) + list(cihazOn)
    sinifsiz = []
    for k, dosyalar in sorted(anahtarlari_topla().items()):
        if k in hesap or k in cihaz or k in korunan:
            continue
        if any(k.startswith(o) for o in bilinen_on):
            continue
        if k in hesapOn or k in cihazOn:      # anahtarın kendisi bir önek tanımı
            continue
        sinifsiz.append(f"{k}  ({', '.join(sorted(dosyalar))})")
    for s in sinifsiz:
        hata.append(f"SINIFLANDIRILMAMIŞ anahtar: {s}")

    if hata:
        print("🔴 HESAP KAPSAMI NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: her UserDefaults anahtarı HESAP / CİHAZ / KORUNAN'dan birinde olmalı;")
        print("   hesap değişiminde HESAP silinir, KORUNAN asla. Bkz. Service/HesapKapsami.swift.")
        return 1
    print(f"✅ hesap kapsamı: {len(hesap)} hesap + {len(hesapOn)} önek · {len(cihaz)} cihaz · {len(korunan)} korunan — sınıfsız 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
