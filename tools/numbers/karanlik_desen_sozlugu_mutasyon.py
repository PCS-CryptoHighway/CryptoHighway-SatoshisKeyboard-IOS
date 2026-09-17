#!/usr/bin/env python3
"""
KARANLIK DESEN SÖZLÜĞÜ — mutasyon koşusu (2026-09-10) · tools/numbers/karanlik_desen_sozlugu_guard.py

  MK1 · EN'e "SAVE $5 vs monthly" değeri girer            → Y1
  MK2 · bir View'a `.strikethrough()` girer                → Y1
  MK3 · TR'ye "TÜKENDİ" değeri girer                       → Y2
  MK4 · EN'e "Rate locked while subscribed" girer          → Y3
  MK5 · bir View'a `"https://shop.example.com/checkout"`    → Y4
  MK6 · TR'ye "İlk 10.000 dolmadan koltuğunu say" girer     → Y2 (sayı+dolmak)
  MK7 · EN'e "before the first 10,000 fill up" girer         → Y2 (sayı+dolmak)
  KONTROL · yorumda "SOLD OUT" yazılır                      → YEŞİL
Yedek DİSKTE (`.orijinal`); SHA karşılaştırması. Kaynağı DEĞİŞTİRİR — nobetler.sh ile eşzamanlı koşulmaz.
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
EN = IOS / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = IOS / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
VIEW = IOS / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
NOBET = IOS / "tools/numbers/karanlik_desen_sozlugu_guard.py"
YEDEK = IOS / "tools/numbers/.mutasyon-karanlik-desen"
YEDEK.mkdir(parents=True, exist_ok=True)
HEDEF = {EN: YEDEK / "en.strings.orijinal", TR: YEDEK / "tr.strings.orijinal", VIEW: YEDEK / "StreakHubView.swift.orijinal"}


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def geri():
    for c, y in HEDEF.items():
        shutil.copyfile(y, c)


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def ekle(p, satir):
    p.write_text(p.read_text(encoding="utf-8") + satir, encoding="utf-8")


def degis(p, eski, yeni):
    s = p.read_text(encoding="utf-8")
    assert s.count(eski) >= 1, "çıpa %s: %r" % (p.name, eski[:60])
    p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")


def main():
    for c, y in HEDEF.items():
        shutil.copyfile(c, y)
    ilk = {c: sha(c) for c in HEDEF}
    kod, cikti = nobet()
    print("M0 (temiz)                                         exit=%d  %s" % (kod, cikti.splitlines()[0][:100]))
    if kod != 0:
        print("🔴 M0 yeşil değil"); print(cikti); return 1
    sonuc = []

    def adim(ad, imza, uygula):
        geri(); uygula()
        kod, cikti = nobet(); geri()
        bekle = 0 if imza is None else 1
        ok = kod == bekle and (imza is None or imza in cikti)
        print("%s %-50s exit=%d (beklenen %d)" % ("✅" if ok else "🔴", ad, kod, bekle))
        for l in cikti.splitlines():
            if l.strip().startswith("✕") or l.startswith("🔴"):
                print("      " + l.strip()[:150])
        sonuc.append(ok)

    CAPA = "    @State private var streakPulse: Bool = false\n"
    adim("MK1 · EN 'SAVE $5 vs monthly'", "Y1", lambda: ekle(EN, '"mut.anchor" = "SAVE $5 vs monthly";\n'))
    adim("MK2 · View'a .strikethrough()", "Y1", lambda: degis(VIEW, CAPA, CAPA + '    private var mutEski: some View { Text("$9.99").strikethrough() }\n'))
    adim("MK3 · TR 'TÜKENDİ'", "Y2", lambda: ekle(TR, '"mut.soldout" = "TÜKENDİ";\n'))
    adim("MK4 · EN 'Rate locked while subscribed'", "Y3", lambda: ekle(EN, '"mut.lock" = "Rate locked while subscribed";\n'))
    adim("MK5 · View'a dış satış URL'si", "Y4", lambda: degis(VIEW, CAPA, CAPA + '    private let mutUrl = "https://shop.example.com/checkout"\n'))
    # 🔴 MK6/MK7 (2026-09-17 · hüküm 21.287) — SAYI+DOLMAK kalıbı.
    #   Gerçek örnek: paylaşım metni "İlk 10.000 dolmadan koltuğunu say" diyordu
    #   ve Y2'den GEÇİYORDU (liste yalnız SOLD OUT/TÜKENDİ/son N koltuk/last
    #   chance taşıyordu). Kıtlık gerçekti ama cümle DOLUYOR imasıyla aciliyet
    #   üretiyordu; kontenjanın ~%0,2'si doluydu. Metin düzeltildi, kalıp
    #   listeye eklendi — ve bu iki mutasyon kalıbın ISIRDIĞINI kanıtlar.
    adim("MK6 · TR 'İlk 10.000 dolmadan koltuğunu say'", "Y2", lambda: ekle(TR, '"mut.dolmadan" = "İlk 10.000 dolmadan koltuğunu say.";\n'))
    adim("MK7 · EN 'before the first 10,000 fill up'", "Y2", lambda: ekle(EN, '"mut.fillup" = "Count your seat before the first 10,000 fill up.";\n'))
    adim("KONTROL · yorumda SOLD OUT", None, lambda: degis(VIEW, CAPA, CAPA + "    // kontrol: SOLD OUT yorumda — sayılmaz\n"))

    geri()
    kod, _ = nobet()
    ayni = all(sha(c) == ilk[c] for c in HEDEF)
    print("\nGERİ → M0 exit=%d · üç dosya bire bir: %s" % (kod, ayni))
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ Nöbet keşif deseni (exit çağrısı doğrudan main üstünde) TEK PARÇA yazılmaz —
#   yorumda bile: nobetler.sh metne bakar (odul_seridi emsali — yorum kodu taklit eder).
# Elle koşum:  python3 tools/numbers/karanlik_desen_sozlugu_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
