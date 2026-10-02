#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""LINE DEPTH — HAT DERİNLİĞİ · iOS nöbetinin MUTASYON SINAVI (2026-09-10 · 21.6).

Her mutasyon KENDİ yasasını kırar ve kırdığı yasa ADIYLA doğrulanır ("kırmızı
yandı" yetmez, DOĞRU yasada yanmalı). İki KONTROL örneği yeşil KALMAK zorunda.

⚠ AĞACA DOKUNMA İLKESİ: girdiler depo DIŞINDA geçici bir sahneye (`mkdtemp`)
  KOPYALANIR ve nöbete ÖRTÜ değişkenleriyle gösterilir. Canlı dosyalara
  ve sunucu deposuna ASLA yazılmaz; canlı dosyaların sha256'sı ÖNCE ve SONRA
  basılır (geri alım İDDİA değil ÖLÇÜM). `finally` öldürülen süreçte koşmaz —
  yazmadığımız için geri alacak bir şey de yoktur.
⚠ DERLENMEYEN MUTASYON KANIT DEĞİLDİR: her Swift sahnesi `xcrun swiftc -parse`
  ile ayrıştırılır; çekirdek mutasyonlarını nöbet kendisi derler ve
  "DERLENMEDİ" basarsa o mutasyon GEÇERSİZ sayılır.
⚠ SONUÇ ARTIMLI YAZILIR: karne her adımdan sonra diske eklenir, sonda değil.
⚠ Bu betik `tools/nobetler.sh`in keşif desenini TAŞIMAZ (giriş `raise SystemExit`)
  — mutasyon koşusu nöbet sanılmaz. Desenin adı buraya YAZILMAZ: keşif düz metin
  arar ve bir yorum kodu taklit eder (ilk sürüm tam bu yüzden yakalandı).

Kullanım: python3 tools/numbers/hat_ocagi_mutasyon.py
Karne   : reports/hat-ocagi-mutasyon-<tarih>/karne.txt
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from datetime import date
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/hat_ocagi_guard.py"
CEKIRDEK = KOK / "CryptoHighway/Components/Identity/HatDerinligiCekirdegi.swift"
SERIT = KOK / "CryptoHighway/Components/Identity/LineDepthRail.swift"
EN = KOK / "ContentPacks/hat-ocagi-strings.en.strings"
TR = KOK / "ContentPacks/hat-ocagi-strings.tr.strings"
ENVANTER = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"
STOREKIT_DIZIN = KOK / "CryptoHighway"
CANLILAR = [CEKIRDEK, SERIT, EN, TR, ENVANTER,
            KOK / "tools/hat-ocagi/hat_derinligi_sinav.swift",
            KOK / "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift"]

KARNE_DIZIN = KOK / "reports" / f"hat-ocagi-mutasyon-{date.today().isoformat()}"
# SAHNE DEPO DIŞINDA: M11 sahnesi `LINE_DEPTH_NODE_PACK` taşıyan bir .storekit,
# M8 sahnesi ham `withAnimation` üretir — depo içinde kalsalar repo-geneli bir
# tarayıcı onları CANLI sanır (emsal: set-merdiveni sahnesi /var/folders altında).
SAHNE = Path(tempfile.mkdtemp(prefix="hat-ocagi-sahne-"))
KARNE = KARNE_DIZIN / "karne.txt"


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()[:16]


def yaz(satir: str = "") -> None:
    print(satir)
    with KARNE.open("a", encoding="utf-8") as f:
        f.write(satir + "\n")


def nobet_kos(ortu: dict[str, str]) -> tuple[int, str]:
    env = dict(os.environ)
    env.update(ortu)
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), env=env)
    return p.returncode, p.stdout + p.stderr


def sahne_kopyasi(kimlik: str, kaynak: Path, degistir) -> Path:
    """Canlı dosyanın DEĞİŞTİRİLMİŞ kopyası sahneye. No-op mutasyon = hata."""
    dizin = SAHNE / kimlik
    dizin.mkdir(parents=True, exist_ok=True)
    hedef = dizin / kaynak.name
    eski = kaynak.read_text(encoding="utf-8")
    yeni = degistir(eski)
    if yeni == eski:
        raise RuntimeError(f"{kimlik}: mutasyon dosyayı DEĞİŞTİRMEDİ — no-op mutasyon kanıt değildir")
    hedef.write_text(yeni, encoding="utf-8")
    return hedef


def degis(eski: str, yeni: str):
    def f(t: str) -> str:
        if t.count(eski) != 1:
            raise RuntimeError(f"çapa {eski[:48]!r} {t.count(eski)} kez geçiyor (1 gerekir)")
        return t.replace(eski, yeni)
    return f


def swift_parse(p: Path) -> bool:
    r = subprocess.run(["xcrun", "swiftc", "-parse", str(p)], capture_output=True, text=True)
    return r.returncode == 0


# ═══ MUTASYONLAR — (kimlik, yasa, açıklama, kur() → (örtü, [parse edilecek swift sahneleri])) ═══

def m1():
    """Y2 — çekirdek: satın alınan katkı da ALTIN giyer (davranış; sınav yakalar)."""
    p = sahne_kopyasi("m1", CEKIRDEK, degis(
        "        kazanilmisMi(acquisition) ? altinToken : notrToken",
        "        altinToken"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def m2():
    """Y2 — şerit: satın alınan cümlesi altın giyer (ikinci brandGold)."""
    p = sahne_kopyasi("m2", SERIT, degis(
        """                Text(AppLocale.t("identity.depth.bought"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.brandMuted)""",
        """                Text(AppLocale.t("identity.depth.bought"))
                    .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.brandGold)"""))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


def m3():
    """Y3 — çekirdek: tavana ABONELİK TABANI konur (paidTier) — tarihî kusur şekli."""
    p = sahne_kopyasi("m3", CEKIRDEK, degis(
        "        max(0, currentStreak)",
        "        let paidTierTabani = 4\n        return max(paidTierTabani, currentStreak)"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def m4():
    """Y3 — çekirdek: tavan MANDALI kaldırılır (kural var, işlemiyor; ad değişmez)."""
    p = sahne_kopyasi("m4", CEKIRDEK, degis(
        "        let acik = min(hak, t)",
        "        let acik = hak"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def m5():
    """Y4 — EN paketi: reset cümlesi kaynaktan SAPAR."""
    p = sahne_kopyasi("m5", EN, degis(
        '"identity.depth.reset" = "Nothing is spent here, so nothing can be misspent.',
        '"identity.depth.reset" = "Nothing is spent here, so nothing can be lost.'))
    return {"HAT_OCAGI_EN": str(p)}, []


def m6():
    """Y4+Y10 — çekirdek: kademe adına ESKİ AD sızar (COLD FORGE; T18 mührü)."""
    p = sahne_kopyasi("m6", CEKIRDEK, degis('ad: "COLD IRON"', 'ad: "COLD FORGE"'))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def m7():
    """Y5 — şerit: eşik literal 25 olur (ikiz sayı)."""
    p = sahne_kopyasi("m7", SERIT, degis(
        "    private var maliyet: Int { IdentityAppearanceSlot.ustaEsik }",
        "    private var maliyet: Int { 25 }"))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


def m8():
    """Y7 — şerit: ham withAnimation(.easeInOut(duration: 0.3)) girer (Reduce Motion kapısı atlanır)."""
    p = sahne_kopyasi("m8", SERIT, degis(
        "                katkiAcik.toggle()\n            } label: {",
        "                withAnimation(.easeInOut(duration: 0.3)) { katkiAcik.toggle() }\n            } label: {"))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


def m9():
    """Y8 — şerit: dokunma hedefi 44pt altına iner."""
    p = sahne_kopyasi("m9", SERIT, degis(
        "                .frame(maxWidth: .infinity, minHeight: 44)",
        "                .frame(maxWidth: .infinity, minHeight: 30)"))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


def m10():
    """Y1 — şerit: YAKIT kanal cümlesi görünür bloktan silinir (VoiceOver'da kalır)."""
    p = sahne_kopyasi("m10", SERIT, degis(
        """            Text(AppLocale.t("identity.depth.fuel"))
                .font(.interOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(Color.rdlMetinYumusak.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
            Text(AppLocale.t("identity.depth.ceiling"))""",
        """            Text(AppLocale.t("identity.depth.ceiling"))"""))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


def m11():
    """Y6 — .storekit sahnesine LINE_DEPTH_NODE_PACK ürünü girer (satılmazlık)."""
    dizin = SAHNE / "m11"
    dizin.mkdir(parents=True, exist_ok=True)
    kaynaklar = sorted(STOREKIT_DIZIN.glob("*.storekit"))
    if not kaynaklar:
        raise RuntimeError("canlı .storekit bulunamadı")
    for k in kaynaklar:
        shutil.copy2(k, dizin / k.name)
    hedef = dizin / kaynaklar[0].name
    veri = json.loads(hedef.read_text(encoding="utf-8"))
    veri.setdefault("products", []).append({
        "displayPrice": "4.99", "familyShareable": False, "internalID": "9999999999",
        "localizations": [{"description": "Line depth node pack", "displayName": "LINE DEPTH NODE PACK", "locale": "en_US"}],
        "productID": "LINE_DEPTH_NODE_PACK", "referenceName": "Line Depth Node Pack", "type": "Consumable",
    })
    hedef.write_text(json.dumps(veri, indent=2), encoding="utf-8")
    return {"HAT_OCAGI_STOREKIT_DIZIN": str(dizin)}, []


def m12():
    """Y11 — çekirdek: merdiven kesin artan olmaktan çıkar ([1,3,5,8,8])."""
    p = sahne_kopyasi("m12", CEKIRDEK, degis(
        "    static let kademeDugumleri: [Int] = [1, 3, 5, 8, 12]",
        "    static let kademeDugumleri: [Int] = [1, 3, 5, 8, 8]"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def m13():
    """Y9 — TR paketinden bir anahtar silinir (dil paritesi)."""
    p = sahne_kopyasi("m13", TR, degis(
        '"identity.depth.carried" = "BU HATTI KİM TAŞIDI";\n', ""))
    return {"HAT_OCAGI_TR": str(p)}, []


def m14():
    """Y8 — Inventory: şerit CODEX satırından SÖKÜLÜR (bağlanmamış yüzey)."""
    p = sahne_kopyasi("m14", ENVANTER, degis(
        "            LineDepthRail(hat: set, items: userVM.userItems)\n", ""))
    return {"HAT_OCAGI_ENVANTER": str(p)}, [p]


def m15():
    """Y12 — çekirdek LFA deposuna dokunur (LFAStore sembolü)."""
    p = sahne_kopyasi("m15", CEKIRDEK, degis(
        "    static func tavan(currentStreak: Int) -> Int {\n        max(0, currentStreak)",
        "    static var lfaStoreBagi: String { \"LFAStore\" }\n    static func tavan(currentStreak: Int) -> Int {\n        max(0, currentStreak)"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def k1():
    """KONTROL — çekirdekte yerel ad değişir (davranış aynı) → YEŞİL kalmalı."""
    p = sahne_kopyasi("k1", CEKIRDEK, lambda t: t.replace("let sahip = parcalar(", "let sahipOlunan = parcalar(")
                      .replace("sahip.reduce(0)", "sahipOlunan.reduce(0)")
                      .replace("sahip\n            .filter", "sahipOlunan\n            .filter")
                      .replace("sahiplenilen: sahip.count", "sahiplenilen: sahipOlunan.count"))
    return {"HAT_OCAGI_CEKIRDEK": str(p)}, [p]


def k2():
    """KONTROL — şerit YORUMUNA yasak sözcükler girer (yorum kod değildir) → YEŞİL kalmalı."""
    p = sahne_kopyasi("k2", SERIT, degis(
        "    @State private var katkiAcik = false",
        "    // yorum: withAnimation(.easeInOut(duration: 0.3)) paidTier 25 LFAStore onTapGesture\n"
        "    @State private var katkiAcik = false"))
    return {"HAT_OCAGI_SERIT": str(p)}, [p]


MUTASYONLAR = [
    ("M1", "Y2", "satın alınan katkı da ALTIN giyer (çekirdek davranışı)", m1),
    ("M2", "Y2", "şeritte ikinci brandGold — satın alınan cümlesi altın", m2),
    ("M3", "Y3", "tavana ABONELİK TABANI (paidTier) konur", m3),
    ("M4", "Y3", "tavan mandalı kaldırılır (kural var, işlemiyor)", m4),
    ("M5", "Y4", "EN reset cümlesi kaynaktan SAPAR", m5),
    ("M6", "Y10", "kademe adına ESKİ AD sızar (COLD FORGE)", m6),
    ("M7", "Y5", "eşik literal 25 (ikiz sayı)", m7),
    ("M8", "Y7", "ham withAnimation(.easeInOut(0.3)) girer", m8),
    ("M9", "Y8", "dokunma hedefi 30pt", m9),
    ("M10", "Y1", "YAKIT kanal cümlesi görünür bloktan silinir", m10),
    ("M11", "Y6", ".storekit'e LINE_DEPTH_NODE_PACK girer", m11),
    ("M12", "Y11", "merdiven [1,3,5,8,8] — kesin artan değil", m12),
    ("M13", "Y9", "TR paketinden anahtar silinir", m13),
    ("M14", "Y8", "şerit CODEX satırından sökülür", m14),
    ("M15", "Y12", "çekirdek LFAStore sembolü taşır", m15),
]
KONTROLLER = [
    ("K1", "yerel ad değişir, davranış aynı", k1),
    ("K2", "yorumda yasak sözcükler", k2),
]


def main() -> int:
    if KARNE_DIZIN.exists():
        shutil.rmtree(KARNE_DIZIN)
    KARNE_DIZIN.mkdir(parents=True)
    once = {p.name: sha(p) for p in CANLILAR}
    yaz("═══ LINE DEPTH — HAT DERİNLİĞİ · iOS MUTASYON KARNESİ ═══")
    yaz(f"tarih: {date.today().isoformat()} · sahne: {SAHNE}")
    yaz("CANLI SHA-256 (önce): " + " ".join(f"{k}={v}" for k, v in once.items()))

    kod, cikti = nobet_kos({})
    m0 = kod == 0
    yaz(f"M0 (temiz, CANLI ağaç) → çıkış {kod}  [{'✅ yeşil' if m0 else '🔴 KIRMIZI — karne geçersiz'}]")
    if not m0:
        yaz(cikti[-2500:])
        return 1

    hepsi = True
    for kimlik, yasa, aciklama, kur in MUTASYONLAR:
        try:
            ortu, swiftler = kur()
        except RuntimeError as e:
            yaz(f"❌ {kimlik} {yasa} · {aciklama}: KURULAMADI — {e}")
            hepsi = False
            continue
        kod, cikti = nobet_kos(ortu)
        kirilan = sorted({s.split(" · ")[0].lstrip("🔴 ").strip() for s in cikti.splitlines() if s.startswith("🔴 Y")})
        derlenmedi = "DERLENMEDİ" in cikti
        parse_ok = all(swift_parse(s) for s in swiftler)
        dogru = kod == 1 and yasa in kirilan and not derlenmedi and parse_ok
        hepsi = hepsi and dogru
        ek = " · 🔴 DERLENMEDİ (kanıt değil)" if derlenmedi else ""
        ek += "" if parse_ok else " · 🔴 swiftc -parse DÜŞTÜ (kanıt değil)"
        yaz(f"{'✅' if dogru else '❌'} {kimlik} {yasa} · {aciklama}: çıkış {kod} (beklenen 1) · kırılan={kirilan or '—'}"
            f" · swiftc -parse {'OK' if parse_ok else 'HAYIR'}{ek}")

    for kimlik, aciklama, kur in KONTROLLER:
        ortu, swiftler = kur()
        kod, cikti = nobet_kos(ortu)
        parse_ok = all(swift_parse(s) for s in swiftler)
        dogru = kod == 0 and parse_ok
        hepsi = hepsi and dogru
        yaz(f"{'✅' if dogru else '❌'} {kimlik} KONTROL · {aciklama}: çıkış {kod} (beklenen 0) · swiftc -parse {'OK' if parse_ok else 'HAYIR'}")

    sonra = {p.name: sha(p) for p in CANLILAR}
    yaz("CANLI SHA-256 (sonra): " + " ".join(f"{k}={v}" for k, v in sonra.items()))
    el_degmedi = once == sonra
    kod, _ = nobet_kos({})
    yaz(f"SON (canlı ağaç) → çıkış {kod}  [{'✅ yeşil' if kod == 0 else '🔴 KIRMIZI'}]")
    hepsi = hepsi and el_degmedi and kod == 0
    yaz()
    if hepsi:
        yaz(f"✅ MUTASYON SINAVI TAM: {len(MUTASYONLAR)} mutasyon kendi yasasını kırdı, {len(KONTROLLER)} kontrol yeşil kaldı, "
            "hepsi geçerli Swift, canlı ağaç el değmedi.")
        return 0
    yaz("❌ MUTASYON SINAVI EKSİK — yukarıdaki ❌ satırlarına bak.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
