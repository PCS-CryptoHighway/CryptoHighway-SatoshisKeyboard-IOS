#!/usr/bin/env python3
"""
MUTASYON SINAVI — tr_sozluk_155_guard.py (iOS Blok 155, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR_KANIT = UYG / "Localization" / "tr.lproj" / "Kanit.strings"
EN_KANIT = UYG / "Localization" / "en.lproj" / "Kanit.strings"
ANTEROOM_PAKET = KOK / "ContentPacks" / "anteroom" / "Anteroom.tr.strings.pending"
ANTEROOM_JSON = KOK / "ContentPacks" / "anteroom" / "anteroom-icerik.json"
ANTEROOM_DELTA = KOK / "ContentPacks" / "anteroom" / "anteroom-icerik.v3-delta.pending.json"
SEFER_TR = UYG / "Localization" / "tr.lproj" / "Sefer.strings"
KOC = UYG / "Components" / "Tutorial" / "CoachmarkEngine.swift"
MARKET = UYG / "View" / "Main" / "Market" / "PiyasaKapatTuslari.swift"   # X403
KANIT_METIN = UYG / "Components" / "Kanit" / "KanitMetin.swift"
ENVANTER = UYG / "Components" / "Inventory" / "InventoryPageItem.swift"
DEFTER = Path(__file__).with_name("sozluk155_onaysiz_tr.txt")
NOBET = Path(__file__).with_name("tr_sozluk_155_guard.py")

MUTASYONLAR = [
    ("M1 forge başlığı geri: Eşya Rafinasyonu", "R1", TR,
     '"forge.hero.title" = "Eşya Reforge";', '"forge.hero.title" = "Eşya Rafinasyonu";'),
    ("M2 Kanıt kapısı geri: OCAĞI AÇ", "R1", TR_KANIT,
     '"kanit.gate.forge" = "QUANTUM REFORGE\'U AÇ";', '"kanit.gate.forge" = "OCAĞI AÇ";'),
    ("M3 menü satırı tireli: Quantum-Reforge", "R1", TR,
     '"menu.row.quantumReforge" = "Quantum Reforge";', '"menu.row.quantumReforge" = "Quantum-Reforge";'),
    ("M4 forge boş başlığı 'işle-': İşlenecek Bir Eşya Seç", "R2", TR,
     '"forge.empty.title" = "Reforge Edilecek Bir Eşya Seç";', '"forge.empty.title" = "İşlenecek Bir Eşya Seç";'),
    ("M5 EN yer adı geri: OPEN THE FORGE", "R3", EN_KANIT,
     '"kanit.gate.forge" = "OPEN QUANTUM REFORGE";', '"kanit.gate.forge" = "OPEN THE FORGE";'),
    ("M6 Swift EN yedeği tablodan ayrışır", "R3", KANIT_METIN,
     '"kanit.shelf.forge": "REFORGE MARK"', '"kanit.shelf.forge": "FORGE MARK"'),
    ("M7 envanter künyesi geri: IN THE FORGE", "R3", ENVANTER,
     'AppLocale.t("item.reforged.count")', '"REFINED %dx IN THE FORGE"'),  # Onay 287 (8c): künye tablodan
    ("M8 TR slot geri: Crypto slotuna", "S1", TR,
     '"market.err.keyboardBody" = "İşlem açmak için Crypto yuvasına bir klavye kuşanmalısın.";',
     '"market.err.keyboardBody" = "İşlem açmak için Crypto slotuna bir klavye kuşanmalısın.";'),
    ("M9 paket TR slot geri: BİR SLOT BOŞ", "S1", ANTEROOM_PAKET,
     '"anteroom.cut.oneSlot.title" = "BİR YUVA BOŞ";', '"anteroom.cut.oneSlot.title" = "BİR SLOT BOŞ";'),
    ("M10 Swift TR koç dizesi: boş bir slota", "S1", KOC,
     "Boş bir yuvaya dokun", "Boş bir slota dokun"),
    ("M11 Market kapat düğmesi sabit EN'e döner", "K1", MARKET,
     'closeButton(direction: .short, text: AppLocale.t("market.close.short"))',
     'closeButton(direction: .short, text: "Close\\nShort")'),
    ("M12 TR kapat İngilizce kelimeye ek: Short'u Kapat", "K1", TR,
     '"market.close.short" = "Short\\nKapat";', '"market.close.short" = "Short\'u\\nKapat";'),
    ("M13 onaylı satır deftere geri döner (Blok 212)", "D1", DEFTER,
     "\n# Blok 212 (", "\nforge.hero.title\n# Blok 212 ("),
    ("M14 EN kapat düğmesi değişti (beklenen EN)", "D1", EN,
     '"market.close.all" = "Close\\nAll";', '"market.close.all" = "Close All";'),
    ("M15 istisna bayatladı (metafor satırı değişti)", "I1", TR,
     '"games.hub.inForging" = "DÖVÜLÜYOR";', '"games.hub.inForging" = "YAPILIYOR";'),
    # Çapa bugünkü koda taşındı (iOS Blok 347): Sefer Server aynası istisnası Blok 178'de kapandı
    # (ISTISNA_SLOT boş, satır «BİRİNCİ YUVA») → istisnasız satır «SLOT»a dönerse S1 yakalar.
    ("M16 Sefer satırı «SLOT»a döner — Server aynası istisnası kapalı, S1 yakalar", "S1", SEFER_TR,
     '"sefer.slot.1.name" = "BİRİNCİ YUVA";', '"sefer.slot.1.name" = "BİRİNCİ SLOT";'),
    ("M17 EN istisnası bayatlar (kayıt kuruluyor satırı değişti)", "I1", EN,
     '"auth.loading.forgingRecord" = "FORGING YOUR RECORD";', '"auth.loading.forgingRecord" = "BUILDING YOUR RECORD";'),
    # X36: içerik paketi JSON TR alanı (anteroom JSON «slot» kalmıştı; `.strings` ikizi «yuva»).
    ("M18 paket JSON TR alanı slot geri: Üç slottan", "S1", ANTEROOM_JSON,
     '"govde_TR": "Üç yuvadan biri', '"govde_TR": "Üç slottan biri'),
    ("M19 paket JSON TR dizesi satırı slot geri: BİR SLOT BOŞ", "S1", ANTEROOM_DELTA,
     '= \\"KESİK TUTULDU · BİR YUVA BOŞ\\";', '= \\"KESİK TUTULDU · BİR SLOT BOŞ\\";'),
    ("M20 Onay 239 D-1: JSON TIMED_FRENZY oda satırı eksiz «slot»a döner", "S1", ANTEROOM_JSON,
     "yarım bıraktığın bir yuva affedilmez.", "yarım bıraktığın bir slot affedilmez."),
    ("C1 KONTROL 'tarafın' rafin sayılmaz", None, TR,
     '"forge.hero.title" = "Eşya Reforge";',
     '"forge.hero.title" = "Eşya Reforge";\n"kontrol.taraf" = "Bu tetik fiyatın yanlış tarafında.";'),
    ("C2 KONTROL 'dövüş' döv- sayılmaz", None, TR,
     '"forge.hero.title" = "Eşya Reforge";',
     '"forge.hero.title" = "Eşya Reforge";\n"kontrol.dovus" = "Arena dövüşü";'),
    ("C3 KONTROL Swift yorumunda slot (yorum taranmaz)", None, KOC,
     "        // Crypto Equipment (giyme ekranı)\n",
     "        // Crypto Equipment (giyme ekranı) — Crypto slotu\n"),
    ("C4 KONTROL JSON TR dizesi satırının anahtarında Slot (yalnız değer taranır) · EN alanında slot", None, ANTEROOM_JSON,
     '"govde_EN": "Enter with one of the three slots empty.', '"govde_EN": "Enter with one of the three slots empty. slot'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())
