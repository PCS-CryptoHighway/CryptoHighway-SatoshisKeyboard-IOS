"""
LFA ROZET HÂLİ NÖBETİ (2026-10-22, Blok 375 · KARAR 93 · mimari not 375)

Activity rozet kartı, EQUIPMENT yuvaları ve THE WAY IN `/lfa/badge` +
`/v3/badges` cevabını okur. İstek düşünce hata dalı `/* silent */` idi:
kart hiç çizilmedi, yuvalar "0/3", THE WAY IN 3 eşyası takılı oyuncuya bile
KİLİTLİ 0/3 dedi. "Bağlı değil" ile "hiç eşyan yok" aynı şekle sahipti
(plan §0.3 "bağlantı yoksa OFFLINE" · KARAR 93).

  R1 · `LFAViewModel.swift`'te `/* silent */` hata dalı yalnız İSTİSNA
       fonksiyonlarında durur; istisnadaki fonksiyon artık sessiz değilse
       istisna BAYAT → 🔴 (dar, kendiliğinden kapanan istisna).
  R2 · `fetchBadgeStatus` / `fetchAllBadgeSlots`: (a) yerel oturum yoksa
       istek atılmaz, hâl `.hesap` (KARAR 93 b); (b) hata dalı hâli
       `LFARozetHali.hatadan(` ile yazar; (c) cevap gelince hâl `nil`.
  R3 · `LFARozetHali.hatadan`: 404 → `.kapali` · sunucu hesap ister
       (`SKM3KokSiniflama.hesapIster`) → `.hesap` · Firebase oturum hatası →
       `.hesap` · geri kalan → `.offline`. `.kapali`/`.hesap` dalı OFFLINE
       döndürmez.
  R4 · yüzeyler hâli okur ve sözü YALNIZ `SKM3KokDurumu.metin`den alır:
       `LFABadgeSection` (`badgeHali`), `LFAEquipmentSection`
       (`badgeSlotsHali`), `KeyNetworkSerit` (iki kapı: `.ucuncuYuva` →
       `badgeHali`, `.terminal` → `badgeSlotsHali`; veri yokken kapı
       hesaplanmaz).
  R5 · yeni dil anahtarı yok: dört dosyada hâl satırı için `AppLocale.t(`
       ya da dize literal'i doğmaz (söz katalogda onaylı, KARAR 93).

⚠ KAPSAM: metin yolunu okur; ekranı ÇİZMEZ (kare: DURUM Blok 375).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_ROZET_HALI_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

VM = KOK / "CryptoHighway/ViewModel/LFAViewModel.swift"
ROZET = KOK / "CryptoHighway/NewComponents/Activity/LFABadgeSection.swift"
YUVA = KOK / "CryptoHighway/NewComponents/Activity/LFAEquipmentSection.swift"
SERIT = KOK / "CryptoHighway/Components/KeyNetwork/KeyNetworkSerit.swift"

# R1 — istisna: Blok 375 kapsamı dışı (rozet değil eşya listeleri); rol
# taraması kuyrukta. Fonksiyon sessizliğini bırakınca satır silinir.
ISTISNA = {
    "fetchEquippedItems": "eşya listesi; yüzeyi LFA/Pro ekipman ekranları, Blok 375 dışı",
    "fetchCryptoEquippedItems": "Pro eşya listesi; yüzeyi Pro ekipman ekranı, Blok 375 dışı",
}
SESSIZ = re.compile(r"/\*\s*silent\s*\*/")
FONK = re.compile(r"^\s*(?:private\s+)?func\s+(\w+)")


def fonksiyon_govdeleri(metin: str) -> dict[str, str]:
    """`func ad` → bir sonraki `func`a kadar olan metin (ham, yorumlu)."""
    satirlar = metin.splitlines()
    sonuc: dict[str, list[str]] = {}
    ad = None
    for s in satirlar:
        m = FONK.match(s)
        if m:
            ad = m.group(1)
            sonuc.setdefault(ad, [])
        if ad:
            sonuc[ad].append(s)
    return {k: "\n".join(v) for k, v in sonuc.items()}


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.exists() else ""


def main() -> int:
    hatalar: list[str] = []
    vm_ham = oku(VM)
    if not vm_ham:
        print(f"🔴 lfa_rozet_hali: {VM} yok")
        return 1
    govde_ham = fonksiyon_govdeleri(vm_ham)

    # R1
    sessizler = {ad for ad, g in govde_ham.items() if SESSIZ.search(g)}
    for ad in sorted(sessizler - set(ISTISNA)):
        hatalar.append(f"R1 · LFAViewModel.{ad} hata dalı `/* silent */` (istisnada değil)")
    for ad in sorted(set(ISTISNA) - sessizler):
        hatalar.append(f"R1 · istisna BAYAT: {ad} artık sessiz değil → ISTISNA'dan sil")

    vm = yorumsuz(vm_ham)
    govde = fonksiyon_govdeleri(vm)

    # R2
    for ad, hal in (("fetchBadgeStatus", "badgeHali"), ("fetchAllBadgeSlots", "badgeSlotsHali")):
        g = govde.get(ad, "")
        if not g:
            hatalar.append(f"R2 · {ad} yok")
            continue
        if not re.search(r"guard\s+!?\s*LFARozetHali\.oturumsuz\b|if\s+LFARozetHali\.oturumsuz\b", g) \
                or not re.search(rf"{hal}\s*=\s*\.hesap\b", g):
            hatalar.append(f"R2a · {ad}: yerel oturum yokken `{hal} = .hesap` + istek atılmaz satırı yok")
        if not re.search(rf"case\s+\.failure\s*\(\s*let\s+(\w+)\s*\)\s*=\s*completion[^\n]*\n?[^\n]*{hal}\s*=\s*LFARozetHali\.hatadan\(", g):
            hatalar.append(f"R2b · {ad}: hata dalı `{hal} = LFARozetHali.hatadan(…)` yazmıyor")
        if not re.search(rf"{hal}\s*=\s*nil", g):
            hatalar.append(f"R2c · {ad}: cevap gelince `{hal} = nil` yok")
        if not re.search(rf"@Published\s+(?:private\(set\)\s+)?var\s+{hal}\s*:\s*SKM3KokDurumu\?", vm):
            hatalar.append(f"R2 · `@Published var {hal}: SKM3KokDurumu?` yok")

    # R3
    m = re.search(r"enum\s+LFARozetHali\b(.*?)\n\}", vm, re.S)
    if not m:
        hatalar.append("R3 · `enum LFARozetHali` yok")
    else:
        e = m.group(1)
        if not re.search(r"static\s+var\s+oturumsuz\s*:\s*Bool", e):
            hatalar.append("R3 · LFARozetHali.oturumsuz yok")
        if not re.search(r"404[^\n]*return\s+\.kapali\b", e):
            hatalar.append("R3 · 404 → .kapali satırı yok")
        if not re.search(r"SKM3KokSiniflama\.hesapIster\([^\n]*return\s+\.hesap\b", e):
            hatalar.append("R3 · hesapIster → .hesap satırı yok")
        if not re.search(r'"FirebaseAuthService"[^\n]*return\s+\.hesap\b', e):
            hatalar.append("R3 · Firebase oturum hatası → .hesap satırı yok")
        for s in e.splitlines():
            if re.search(r"404|hesapIster|FirebaseAuthService", s) and re.search(r"return\s+\.offline\b", s):
                hatalar.append(f"R3 · kapalı/hesap dalı OFFLINE döndürüyor: {s.strip()}")

    # R4 + R5
    yuzeyler = (
        (ROZET, ["badgeHali"]),
        (YUVA, ["badgeSlotsHali"]),
        (SERIT, ["badgeHali", "badgeSlotsHali"]),
    )
    for p, haller in yuzeyler:
        ham = oku(p)
        if not ham:
            hatalar.append(f"R4 · {p.name} yok")
            continue
        k = yorumsuz(ham)
        for hal in haller:
            if not re.search(rf"lfaVM\.{hal}\b", k):
                hatalar.append(f"R4 · {p.name} `lfaVM.{hal}` okumuyor")
        if not re.search(r"\.metin\b", k) or "SKM3KokDurumu" not in k and not re.search(r"Hali\??\.metin|hal\.metin|\.metin\)", k):
            hatalar.append(f"R4 · {p.name} hâl sözünü `SKM3KokDurumu.metin`den okumuyor")
        for s in k.splitlines():
            if re.search(r"Hali\b", s) and re.search(r'AppLocale\.t\(|"[A-Za-z][^"]*"', s):
                hatalar.append(f"R5 · {p.name}: hâl satırında yeni dize/anahtar: {s.strip()}")
    # R4 çapaları — hâl satırı gerçekten çizilir (yalnız okunması yetmez).
    capalar = (
        (ROZET, r"else\s+if\s+let\s+hal\s*=\s*lfaVM\.badgeHali\b[^\n]*\{\s*\n\s*SKYuzeyDurumu\(metin:\s*hal\.metin\)",
         "rozet kartı `else if let hal = lfaVM.badgeHali { SKYuzeyDurumu(metin: hal.metin)`"),
        (YUVA, r"if\s+lfaVM\.badgeSlots\.isEmpty\s*,\s*let\s+hal\s*=\s*lfaVM\.badgeSlotsHali\b[^\n]*\{\s*\n\s*SKYuzeyDurumu\(metin:\s*hal\.metin\)",
         "EQUIPMENT `if badgeSlots.isEmpty, let hal = lfaVM.badgeSlotsHali { SKYuzeyDurumu(metin: hal.metin)`"),
        (YUVA, r"badgeSlot\s*==\s*nil\s*&&\s*lfaVM\.badgeSlotsHali\s*!=\s*nil",
         "EQUIPMENT yuva sayısı veri yokken bilinmiyor (\"0/3\" değil)"),
        (SERIT, r"case\s+\.ucuncuYuva\s*:\s*return\s+lfaVM\.badgeStatus\s*==\s*nil\s*\?\s*lfaVM\.badgeHali\s*:\s*nil",
         "THE WAY IN üçüncü yuva → badgeHali"),
        (SERIT, r"case\s+\.terminal\s*:\s*return\s+lfaVM\.badgeSlots\.isEmpty\s*\?\s*lfaVM\.badgeSlotsHali\s*:\s*nil",
         "THE WAY IN terminal → badgeSlotsHali"),
        (SERIT, r"if\s+let\s+hal\s*=\s*bilinmeyen\s*\{\s*\n\s*SKYuzeyDurumu\(metin:\s*hal\.metin\)",
         "THE WAY IN hâl satırı (`if let hal = bilinmeyen`)"),
        (SERIT, r"if\s+bilinmeyen\s*==\s*nil\s*\{",
         "THE WAY IN veri yokken sayaç/KİLİTLİ basmaz"),
    )
    for p, desen, ad in capalar:
        if not re.search(desen, yorumsuz(oku(p))):
            hatalar.append(f"R4 · {p.name}: çapa yok — {ad}")

    if hatalar:
        print(f"🔴 lfa_rozet_hali: {len(hatalar)} ihlal")
        for h in hatalar:
            print(f"  · {h}")
        return 1
    print(f"✅ lfa_rozet_hali: sessiz dal yalnız istisnada ({len(sessizler)}/{len(ISTISNA)}) · "
          f"2 istek hâl yazar · sınıflama 4 dal · 3 yüzey hâli okur, yeni söz 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
