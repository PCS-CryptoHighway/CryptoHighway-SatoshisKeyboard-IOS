#!/usr/bin/env python3
"""
MİSAFİR KÖPRÜSÜ NÖBETİ — dönüşüm yolunda çıkmaz ve karışık dil (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Misafir hattı %100 CANLI ve misafir→kalıcı dönüşüm bugün **%0**. O dönüşümün
tam ortasında iki kusur ölçüldü:

1) 🔴 ÇIKMAZ ALERT. Oyuncu kayıtlı bir e-postayla bağlanmaya çalıştığında
   `guest.link.takenBody` gösteriliyordu — cümlesi doğru ve dürüsttü
   (*"Farklı bir e-posta kullan"*) ama alert'in TEK düğmesi `OK`'ti.
   Yani oyuncuya YAPMASI gerekeni söyleyip YAPACAK yolu vermiyordu.
   Planın kendi cümlesi: *"Yalnız 'OK' taşıyan alert bir ÇIKMAZDIR"* —
   T0-8'in kök nedeni. Artık ilerleten aksiyon var: alanları boşaltıp ilk
   adıma döner.

2) 🔴 SUNUCUNUN HATA DİLİ KONUŞULMUYORDU. Bağlama İKİ kapıdan geçer: önce
   Firebase `linkWithCredential`, sonra `POST /users/me/link`. İkincisi
   `409 EMAIL_TAKEN` / `403 EMAIL_PROOF_REQUIRED` döndürüyor ve bunlar
   `AuthErrorCode` DEĞİL → `error.localizedDescription`e düşüyordu: oyuncu,
   dil ayarından bağımsız, ham sunucu cümlesi görüyordu. Dürüst karşılık
   ZATEN YAZILIYDI; yalnız o dala ULAŞILAMIYORDU.

3) İKİZ EKRAN: `GuestEntryView`in bir alert dalı yerelleştirilmiş, hemen
   ALTINDAKİ dal ham `Text("Error")`/`Text("OK")` + bir CÜMLE-ANAHTAR
   (`AppLocale.t("An unknown error occurred.")`, F3.2 yasağı) taşıyordu —
   misafir hunisinin ÖN KAPISINDA karışık dil.

⚠ SINIFLANDIRMA NOTU (ham sayı yanıltır): tarama 5 "yalnız dismissButton"
alerti buldu; DÖRDÜ çıkmaz DEĞİL — arkalarındaki ekran kullanılabilir kalıyor
ve yeniden deneme kontrolü orada. Çıkmaz olan TEK alert, "ne yapman gerektiğini"
söyleyip yolunu vermeyendi. `StartView`inki ise YAZILI bir kararla bilinçli
(gönderim bir fonksiyona çıkarılmadan aksiyon eklemek risk/kazanç dengesini
bozuyor) — dokunulmadı.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
EN = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
TR = KAYNAK / "Localization" / "tr.lproj" / "Localizable.strings"


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def kodu_ayikla(src: str) -> str:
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


def dosya(ad: str) -> Path | None:
    for y in swift_dosyalari():
        if y.name == ad:
            return y
    return None


def dize_var(dosya_yolu: Path, anahtar: str) -> bool:
    d = re.compile(r'^"' + re.escape(anahtar) + r'" = "', re.M)
    return d.search(dosya_yolu.read_text(encoding="utf-8")) is not None


def main() -> int:
    hepsi = swift_dosyalari()
    if len(hepsi) < 400:
        print(f"🔴 VAKUM: yalnız {len(hepsi)} swift dosyası — yol yanlış.")
        return 1
    if kodu_ayikla('// Text("OK")').strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    for y in (EN, TR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok.")
            return 1

    ihlaller: list[str] = []

    def kural(kosul: bool, mesaj: str) -> None:
        if not kosul:
            ihlaller.append(mesaj)

    # ── 1. ÇIKMAZ ALERT geri gelmesin: "taken" dalı ilerleten aksiyon taşır.
    sheet = dosya("LinkAccountSheet.swift")
    if sheet is None:
        ihlaller.append("`LinkAccountSheet.swift` YOK — misafir bağlama yüzeyi kayıp.")
    else:
        kod = kodu_ayikla(sheet.read_text(encoding="utf-8"))
        i = kod.find("guest.link.takenBody")
        if i < 0:
            ihlaller.append(
                "`guest.link.takenBody` bu ekranda basılmıyor — kayıtlı e-posta durumunda "
                "oyuncu dürüst cümleyi görmez."
            )
        else:
            # Sınır: o `Alert(`ın başından bir sonraki `Alert(`a kadar.
            bas = kod.rfind("Alert(", 0, i)
            son = kod.find("Alert(", i)
            blok = kod[bas : son if son > 0 else i + 700]
            kural(
                "primaryButton" in blok and "guest.link.tryAnother" in blok,
                "🔴 ÇIKMAZ GERİ GELDİ: kayıtlı-e-posta alert'i ilerleten aksiyon taşımıyor. "
                "Cümle *'farklı bir e-posta kullan'* diyorsa, KULLANACAK yolu da vermeli "
                "(*'yalnız OK taşıyan alert bir çıkmazdır'* — T0-8'in kök nedeni).",
            )
            kural(
                "secondaryButton" in blok,
                "Kayıtlı-e-posta alert'inde vazgeçme yolu yok — ilerleten aksiyon zorunlu "
                "olamaz; oyuncu misafir kalmayı seçebilmeli.",
            )

        # ── 2. SUNUCU KODLARI eşleniyor mu (geç yol ham cümleye düşmesin)
        kural(
            "emailTaken" in kod or "EMAIL_TAKEN" in kod,
            "Sheet sunucunun `EMAIL_TAKEN` kodunu tanımıyor — `POST /users/me/link`in "
            "409'u `error.localizedDescription`e düşer ve oyuncu ham sunucu cümlesi görür.",
        )

    # ── 3. KANONİK HARİTA taşıyor mu (eşleme ekrana özel olmamalı)
    em = dosya("ErrorMapper.swift")
    if em is None:
        ihlaller.append("`ErrorMapper.swift` YOK.")
    else:
        g = em.read_text(encoding="utf-8")
        for kod_adi in ("EMAIL_TAKEN", "EMAIL_PROOF_REQUIRED"):
            kural(
                f'"{kod_adi}"' in g,
                f"`{kod_adi}` kanonik `backendErrorMap`ten düşmüş — eşleme tek ekrana "
                "hapsolursa aynı kod başka yüzeyde yine ham cümle basar.",
            )

    # ── 4. HAM `Text("OK")` / `Text("Error")` GERİ GELMESİN (karışık dil)
    ham = []
    for y in hepsi:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r'Text\("(OK|Error)"\)', kod):
            ham.append(f"{y.name}:{kod[: m.start()].count(chr(10)) + 1}")
    kural(
        not ham,
        f"Ham `Text(\"OK\")`/`Text(\"Error\")` geri gelmiş ({len(ham)}): {', '.join(ham[:5])} — "
        "TR oyuncu bu düğmeleri İngilizce görür. `common.ok` / `common.error` kullanılır.",
    )

    # ── 5. CÜMLE-ANAHTAR yasağı (F3.2) — bu turda sökülen desen
    cumle = []
    for y in hepsi:
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if 'AppLocale.t("An unknown error occurred.")' in kod:
            cumle.append(y.name)
    kural(
        not cumle,
        f"Cümle-anahtar geri gelmiş ({', '.join(cumle)}) — F3.2: anahtar `nokta.anahtar` "
        "biçiminde olur; `errors.unknown` kullanılır.",
    )

    # ── 6. DİZELER EN+TR LOCK-STEP
    for anahtar in (
        "guest.link.tryAnother",
        "guest.link.proofRequired",
        "guest.link.takenBody",
        "common.notNow",
        "common.error",
        "common.ok",
    ):
        e, t = dize_var(EN, anahtar), dize_var(TR, anahtar)
        kural(e and t, f"`{anahtar}` lock-step değil (EN:{int(e)} TR:{int(t)}).")

    if ihlaller:
        print(f"🔴 MİSAFİR KÖPRÜSÜ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ MİSAFİR KÖPRÜSÜ TEMİZ")
    print("   · kayıtlı-e-posta alert'i ilerleten aksiyon + vazgeçme yolu taşıyor")
    print("   · sunucu kodları kanonik haritada — geç yol ham cümleye düşmüyor")
    print("   · ham `OK`/`Error` literali ve cümle-anahtar yok · dizeler lock-step")
    return 0


if __name__ == "__main__":
    sys.exit(main())
