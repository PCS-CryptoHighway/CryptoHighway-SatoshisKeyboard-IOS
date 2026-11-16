#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X331 Ajan T3: çekmeceden BAŞKA dünyanın dünya içi çipi açılınca sayfanın görevi iptal kalmaz
(TF 2017 doğrulama 79c36e7e, 2026-11-16)

Ölçüm (`TF-2017-kanit/x331-kare/teshis/`, XCUITest + `ch.x331` günlüğü + Server günlüğü): Train daha önce
açılmışken (pil DŌJŌ) başka dünyadan çekmece › DERSLER → `liste appear` → `liste disappear` → görev iptal
(`istemde`), ikinci `appear` YOK; sayfa ekranda kalır, `GET /sk/train/dersler` hiç gitmez, kart BAĞLANIYOR →
bağlanma sınırında «ÇEVRİMDIŞI · BAĞLI DEĞİL» (sunucu ayakta: aynı anda `/sk/train/home 200` · `/tme/home 200`).
Kök `SKKabukDurumu.raydaAc`: dünya başkaysa çip seçimi `bekleyenAcilis`e konuyor ve `SKKokKabuk`ın
`dunyaIstegi` onChange'i onu sekme değişimiyle AYNI işlemde koşuyordu; daha önce gösterilmiş sekme yeniden
gösterilirken SwiftUI aynı işlemde eklenen sayfaya önce `onAppear` sonra `onDisappear` gönderiyor.
Onarım: dünya içi çip dünya isteğinden ÖNCE (sekme gizliyken) seçilir (`dunyaKokuneGit`in pil + kök yazımı
gibi) — sekmenin gösterilişi sayfaya son olarak `onAppear` verir, görev yeniden koşar (ölçüldü: liste 9 ders).
Yalnız İTME (`yol.yurut`, çip yok) sekme değişimini bekler: doğru yığına düşmesi için.

  C  ÇİP ŞİMDİ — `raydaAc`ın «dünya başka» dalında `if cip != nil {` kolu `ac()`ı EŞZAMANLI çağırır ve
     `bekleyenAcilis = nil` yazar; çip seçimi kapanışa / `DispatchQueue` / `Task` içine ertelenmez.
  I  İTME BEKLER — aynı dalın `else` kolu `bekleyenAcilis = ac`; `dunyaIste(dunya)` dalda bir kez; aynı dünyada
     `ac()` eşzamanlı; `bekleyenAcilisiKos` kapanışı eşzamanlı koşar.
  K  KAPI — çekmecenin `.yol` satırı sahip dünyası varsa `durum.raydaAc(` ile açılır; `SKKokKabuk` `dunyaIstegi`
     onChange'i sekmeyi seçer, sonra `bekleyenAcilisiKos()`.
  A  AYNI ÇİP TEPEDEN (denetim DENETIM-TUR5 § 1, `:274-280`) — hedef dünyada aynı çip zaten açıkken çekmeceden
     seçilince `rayCipi` aynı değere döner, yayın birleşir: sayfa kaydırılmış yerde kalıyor, X320 sıfırlaması
     koşmuyordu (cihazda: menü y = -80). `raydaAc` önceki çipi `sec`ten ÖNCE okur, aynıysa `cipAcilisi[dunya]`
     sayacını YALNIZ başka sekmeden gelince (`baskaSekme`, DENETIM-TUR6 § A-1) artırır — aynı dünyada aynı
     satır taban gibi hiçbir şey yapmaz (LASER koşusu / düello odası silinmez); `SKDunyaSekmesi` kökü `.id(durum.cipAcilisi[dunya, default: 0])` ile kurar ve sayaç
     değişince `SKUstKayma.icin(dunya).yaz(0)` + `NavigatorKuculmesi.skKabuk.sifirla()` koşar.
  R  ROL — `SKCekmeceIcerigi.sahip` dünya satırını kendi dünyası + piliyle döndürür; çekmecenin dünya bölümleri
     rayları okur (`dunya.ray(secenek.anahtar)`); dünya içi açılan çipler (`SKRayKoku.icerideAcilanlar`: M3 · M4 ·
     kabuk 2 · Train · CH ekran tablosu) sayılır ve HER BİRİ bu tek yoldan açılır. Sayı raporlanır.
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x331_cekmece_cip_guard.py · Mutasyon: `x331_cekmece_cip_mutasyon.py` (SK_X331_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X331_KOK") or Path(__file__).resolve().parents[2])
SK = KOK / "CryptoHighway" / "SK"
DOSYALAR = {
    "durum": SK / "Kabuk" / "SKKabukDurumu.swift",
    "cekmece": SK / "Kabuk" / "SKCekmece.swift",
    "icerik": SK / "Kabuk" / "SKCekmeceIcerigi.swift",
    "kokkabuk": SK / "Kabuk" / "SKKokKabuk.swift",
    "dunya": SK / "Kabuk" / "SKDunya.swift",
    "raykoku": SK / "Ekranlar" / "SKRayKoku.swift",
}


def govde(metin: str, imza: str) -> str:
    """`imza`yla başlayan fonksiyonun gövdesi (süslü parantez dengesiyle)."""
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find("{", i)
    derinlik = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            derinlik += 1
        elif metin[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[j + 1:k]
    return ""


def blok(metin: str, bas: str) -> str:
    """`bas` satırıyla açılan süslü blok (yalnız iç)."""
    i = metin.find(bas)
    if i < 0:
        return ""
    return govde(metin[i:], bas)


def kume(metin: str, ad: str) -> set[str]:
    m = re.search(r"static let " + ad + r": Set<SKYol> = \[([^\]]*)\]", metin)
    return set(re.findall(r"\.(\w+)", m.group(1))) if m else set()


def main() -> int:
    yasa: dict[str, list[str]] = {"C": [], "I": [], "K": [], "A": [], "R": [], "V1": []}
    metin: dict[str, str] = {}
    for ad, yol in DOSYALAR.items():
        try:
            metin[ad] = yol.read_text(encoding="utf-8")
        except OSError as e:
            metin[ad] = ""
            yasa["V1"].append(f"{yol.name} okunamadı: {e}")

    # C + I · raydaAc
    ray = govde(metin["durum"], "func raydaAc(_ yol: SKYol, dunya: SKDunya, pil: String?, router: MainFlowRouter)")
    if not ray and metin["durum"]:
        yasa["V1"].append("`raydaAc` bulunamadı")
    if ray:
        baska = blok(ray, "if router.activeTab != dunya.yigin {")
        if not baska:
            yasa["C"].append("`raydaAc`ta «dünya başka» dalı (`if router.activeTab != dunya.yigin {`) yok")
        else:
            cipli = blok(baska, "if cip != nil {")
            if not cipli:
                yasa["C"].append("«dünya başka» dalında dünya içi çip kolu (`if cip != nil {`) yok — çip sekmeyle aynı işlemde bekletiliyor")
            else:
                satirlar = [s.strip() for s in cipli.splitlines() if s.strip() and not s.strip().startswith("//")]
                if "ac()" not in satirlar:
                    yasa["C"].append("dünya içi çip kolu `ac()`ı eşzamanlı çağırmıyor")
                if "bekleyenAcilis = nil" not in satirlar:
                    yasa["C"].append("dünya içi çip kolu `bekleyenAcilis = nil` yazmıyor (çip ikinci kez koşabilir)")
                if any((m := re.search(r"bekleyenAcilis\s*=\s*(\S+)", s)) and m.group(1) != "nil" for s in satirlar):
                    yasa["C"].append("dünya içi çip kolu seçimi `bekleyenAcilis`e erteliyor")
                if re.search(r"DispatchQueue|Task\s*\{|asyncAfter|withAnimation", cipli):
                    yasa["C"].append("dünya içi çip seçimi ertelenmiş (DispatchQueue / Task / animasyon)")
            m = re.search(r"if cip != nil \{.*?\}\s*else\s*\{(.*?)\}", baska, re.S)
            if not m or "bekleyenAcilis = ac" not in m.group(1):
                yasa["I"].append("«dünya başka» dalında itme (`cip == nil`) sekme değişimini beklemiyor (`bekleyenAcilis = ac` yok)")
            if baska.count("dunyaIste(dunya)") != 1:
                yasa["I"].append(f"«dünya başka» dalında `dunyaIste(dunya)` {baska.count('dunyaIste(dunya)')} kez (1 beklenir)")
        ayni = re.search(r"\}\s*else\s*\{\s*bekleyenAcilis = nil\s*ac\(\)\s*\}\s*$", ray.strip() + "\n", re.S)
        if not ayni:
            yasa["I"].append("aynı dünyada açılış eşzamanlı değil (`else { bekleyenAcilis = nil; ac() }` yok)")
        if "if let pil, dunya != .pro { sec(dunya, pil) }" not in ray:
            yasa["I"].append("pil seçimi çipten önce yazılmıyor")
    # A · aynı çip tepeden
    if ray:
        i_oku, i_sec = ray.find("let acikCip = rayCipi[dunya]"), ray.find("if let pil, dunya != .pro { sec(dunya, pil) }")
        if i_oku < 0 or i_sec < 0 or i_oku > i_sec:
            yasa["A"].append("`raydaAc` açık çipi `sec`ten (çipi düşürür) ÖNCE okumuyor")
        artis = re.findall(r"if (.*?)\{ self\?\.cipAcilisi\[dunya, default: 0\] \+= 1 \}", ray)
        if not artis:
            yasa["A"].append("başka sekmeden aynı çip seçilince `cipAcilisi[dunya]` artmıyor (sayfa kaydırılmış yerde kalır)")
        elif len(artis) != 1 or artis[0].strip() != "baskaSekme, acikCip == cip.ad":
            yasa["A"].append(f"`cipAcilisi` artışı yalnız «başka sekme + aynı çip» koşulunda değil (`{artis}`) — aynı "
                             "dünyada aynı satır sayfanın yerel durumunu silmemeli (DENETIM-TUR6 § A-1)")
        i_bs = ray.find("let baskaSekme = router.activeTab != dunya.yigin")
        if i_bs < 0 or i_bs > ray.find("let ac: () -> Void"):
            yasa["A"].append("`baskaSekme` açılış kapanışından ÖNCE `router.activeTab != dunya.yigin` ile okunmuyor")
    if metin["durum"] and "@Published private(set) var cipAcilisi: [SKDunya: Int] = [:]" not in metin["durum"]:
        yasa["A"].append("`cipAcilisi` yayınlanan sayaç değil")
    sek = metin["kokkabuk"]
    if sek:
        i_ic = sek.find("SKRayKoku.icerik(dunya: dunya, pilDegeri: pilDegeri, cip: durum.rayCipi[dunya])")
        i_id = sek.find(".id(durum.cipAcilisi[dunya, default: 0])", i_ic if i_ic >= 0 else 0)
        i_rh = sek.find(".skRotaHedefleri(router: router, dunya: dunya)", i_ic if i_ic >= 0 else 0)
        if i_ic < 0 or i_id < 0 or i_rh < 0 or not (i_ic < i_id < i_rh):
            yasa["A"].append("`SKDunyaSekmesi` kökü `cipAcilisi` kimliğiyle kurulmuyor")
        sif = blok(sek, ".onChange(of: durum.cipAcilisi[dunya]) { _, _ in")
        if "SKUstKayma.icin(dunya).yaz(0)" not in sif or "NavigatorKuculmesi.skKabuk.sifirla()" not in sif:
            yasa["A"].append("`cipAcilisi` değişince kayma + kapsül sıfırlanmıyor (X320 kuralı)")

    kos = govde(metin["durum"], "func bekleyenAcilisiKos()")
    if metin["durum"] and (not kos or "ac?()" not in kos or re.search(r"DispatchQueue|Task\s*\{|asyncAfter", kos)):
        yasa["I"].append("`bekleyenAcilisiKos` bekleyen açılışı eşzamanlı koşmuyor")

    # K · kapı
    git = govde(metin["cekmece"], "private func git(_ satir: SKCekmeceSatiri)")
    if metin["cekmece"] and "kapat({ durum.raydaAc(yol, dunya: sahip.dunya, pil: sahip.pil, router: router) })" not in git:
        yasa["K"].append("çekmecenin `.yol` satırı sahip dünyada `durum.raydaAc(` ile açılmıyor")
    ist = blok(metin["kokkabuk"], ".onChange(of: durum.dunyaIstegi) { _, d in")
    if metin["kokkabuk"]:
        i_sec, i_kos = ist.find("secim.wrappedValue = d"), ist.find("durum.bekleyenAcilisiKos()")
        if i_sec < 0 or i_kos < 0 or i_kos < i_sec:
            yasa["K"].append("`SKKokKabuk` dünya isteğinde sekmeyi seçip sonra `bekleyenAcilisiKos()` koşmuyor")

    # R · rol sayımı
    sahip = govde(metin["icerik"], "static func sahip(_ satir: SKCekmeceSatiri)")
    if metin["icerik"] and "if let d = satir.dunya { return (d, satir.pil) }" not in sahip:
        yasa["R"].append("`SKCekmeceIcerigi.sahip` dünya satırını kendi dünyası + piliyle döndürmüyor")
    if metin["cekmece"] and "let cipler = dunya.ray(secenek.anahtar)" not in metin["cekmece"]:
        yasa["R"].append("çekmecenin dünya bölümleri rayları okumuyor")
    rk = metin["raykoku"]
    icerde = set()
    for ad in ("m3Kokleri", "m4Kokleri", "kabuk2Sayfalari", "trainKokleri"):
        k = kume(rk, ad)
        if not k:
            yasa["V1"].append(f"`SKRayKoku.{ad}` okunamadı")
        icerde |= k
    m = re.search(r"static let ekranlar: \[SKYol: MainFlowRouter\.Screen\] = \[(.*?)\n    \]", rk, re.S)
    ekran = set(re.findall(r"^\s*\.(\w+):", m.group(1), re.M)) if m else set()
    if not ekran:
        yasa["V1"].append("`SKRayKoku.ekranlar` okunamadı")
    icerde |= ekran
    raylar = re.findall(r"static let (ray\w+): \[SKCip\] = \[(.*?)\n    \]", metin["dunya"], re.S)
    if not raylar:
        yasa["V1"].append("`SKDunya` rayları okunamadı")
    sayi, ray_sayisi = 0, {}
    for ad, ic in raylar:
        cipler = [y for y in re.findall(r"hedef: \.yol\(\.(\w+)\)", ic) if y in icerde]
        ray_sayisi[ad] = len(cipler)
        sayi += len(cipler)
    if raylar and sayi == 0:
        yasa["R"].append("dünya içi açılan çekmece satırı sayılamadı (0)")
    if ray_sayisi.get("rayLessons", 0) < 4:
        yasa["R"].append(f"Train Lessons rayında dünya içi çip {ray_sayisi.get('rayLessons', 0)} (≥ 4 beklenir: LESSONS · PATHS · MASTERCLASS · PROGRESS …)")

    kirmizi = sum(len(v) for v in yasa.values())
    print("X331 çekmece › dünya içi çip nöbeti")
    print(f"  rol: {sayi} çekmece satırı dünya içinde açılır (" + " · ".join(f"{k[3:]} {v}" for k, v in ray_sayisi.items()) + ")")
    for anahtar, hatalar in yasa.items():
        for h in hatalar:
            print(f"{anahtar} 🔴 {h}")
    if kirmizi:
        print(f"🔴 x331_cekmece_cip: {kirmizi} ihlal")
        return 1
    print(f"🟢 x331_cekmece_cip: C I K A R V1 yeşil · {sayi} satır tek yoldan (raydaAc), çip sekme isteğinden önce")
    return 0


if __name__ == "__main__":
    sys.exit(main())
