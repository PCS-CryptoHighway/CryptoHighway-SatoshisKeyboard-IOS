#!/usr/bin/env python3
"""x281_acilan_tur_guard — «NEXT ROUND / PLAY ROUND» basışının cevabı şeride hemen yazılır (X281, TF 2017 öncesi).

Görülen (`TF-2017-kanit/kare-x272-x275/RAPOR.md` S5): P07'de SONRAKİ TUR'dan sonra şerit 2–12 sn eski turun «BİTTİ»
hâlinde kalıyordu. Oyuncu-açar kalıpların hepsi aynı yoldan geçer (`SKDersOynaticiDurumu.turAc`): `POST /sefer/:id/tur`
cevabı (açılan tur) yalnız ses için okunuyor, şerit ardından gelen `GET /sefer` dönene dek değişmiyordu. Onarım: cevap
seferin listesine hemen eklenir (`acilanTuruYaz`), okuma arkadan tamamlar. Bu nöbet onu mühürler.

═══ DENETİMLER ═══
  A1 ÇAĞRI — `turAc`ın başarı dalında `acilanTuruYaz(tur, seferId: s.id)` POST satırından SONRA ve `await tazele(s.id)`
     satırından hemen ÖNCE; dosyada tek çağrı (karar / kilit yolu `kararVer` YAZMAZ: kapanan turun sesi, karnesi ve
     `bitenTur`u okumadan gelir).
  A2 YAZIM — `acilanTuruYaz`: aynı sefer (`s.id == seferId`) · açık sefer (`s.durum == .acik`) · saf kural
     `SKAcilanTur.ekle(…, bitti: tur.durum.bittiMi)` · `sira.basla("sefer")` yazımdan önce (X162: uçuştaki eski okuma
     eklenen turu geri saramaz) · `RDLMotion.akici(RDLMotion.reveal) { sefer = guncel }` dosyada tam bir kez.
  A3 KOPYA — `SKTrainSeferDTO.turlarla` seferin HER `let` alanını `ad: ad` taşır, yalnız `turlar: yeniTurlar`;
     `turlar` hâlâ `let` (T9 alan sözleşmesi).
  A4 SAF — ACILAN-TUR-SAF bloğu `swiftc` ile derlenir, 6 vaka: ekler · sırayı korur · boş listeye ekler · bitmiş tur
     → nil · listede olan → nil · bitmiş + listede → nil.
  A5 ÖLÇÜM İZİ YOK — `CryptoHighway/` altında `X281-OLCUM` damgası yok (ölçüm yaması commit'e girmez).
  V  VAKUM — `func turAc(` ve `func kararVer(` gövdeleri bulunur; DTO'da ≥ 15 alan.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

KOK = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OYN = os.path.join(KOK, "CryptoHighway/SK/Train/SKDersOynatici.swift")
MOD = os.path.join(KOK, "CryptoHighway/SK/Train/SKTrainModelleri.swift")
APP = os.path.join(KOK, "CryptoHighway")
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

POST = "let tur = try await SKTrainServisi.ortak.turAc(seferId: s.id, kalip: ders.kart.kalip, karar: karar, anahtar: anahtar)"
CAGRI = "acilanTuruYaz(tur, seferId: s.id)\n            await tazele(s.id)\n"
REVEAL = "RDLMotion.akici(RDLMotion.reveal) { sefer = guncel }"


def oku(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def govde(t, bas):
    i = t.find(bas)
    if i < 0:
        return None
    j = t.find("{", i)
    derin = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            derin += 1
        elif t[k] == "}":
            derin -= 1
            if derin == 0:
                return t[i:k + 1]
    return None


def yorumsuz(t):
    return re.sub(r"//[^\n]*", "", t)


def olcum_izi():
    bulunan = []
    for kok, _, dosyalar in os.walk(APP):
        for ad in dosyalar:
            if ad.endswith(".swift") and "X281-OLCUM" in oku(os.path.join(kok, ad)):
                bulunan.append(os.path.relpath(os.path.join(kok, ad), KOK))
    return bulunan


def denetle(oyn, mod, iz):
    k = []
    kod = yorumsuz(oyn)
    tur_ac = govde(kod, "func turAc(") or ""
    karar = govde(kod, "func kararVer(") or ""
    if not tur_ac or not karar:
        k.append("V · turAc / kararVer gövdesi bulunamadı (dedektör kör)")
    i_post, i_cagri = tur_ac.find(POST), tur_ac.find(CAGRI)
    if i_post < 0 or i_cagri < 0 or i_cagri < i_post:
        k.append("A1 · turAc başarı dalında `acilanTuruYaz(tur, seferId: s.id)` POST'tan sonra, `await tazele(s.id)`dan hemen önce değil")
    if kod.count("acilanTuruYaz(") != 2:  # tanım + tek çağrı
        k.append(f"A1 · acilanTuruYaz {kod.count('acilanTuruYaz(') - 1} yerde çağrılıyor (tek: turAc)")
    if "acilanTuruYaz" in karar:
        k.append("A1 · kararVer de yazıyor — kapanan turun sesi/karnesi okumadan gelmeli")
    yaz = govde(kod, "private func acilanTuruYaz(") or ""
    for parca, neden in [("s.id == seferId", "başka seferin turu yazılabilir"),
                         ("s.durum == .acik", "biten sefere tur eklenebilir"),
                         ("SKAcilanTur.ekle(s.turlar, yeni: tur, bitti: tur.durum.bittiMi)", "saf kural atlanıyor"),
                         ("let guncel = s.turlarla(liste)", "kopya `turlarla` ile kurulmuyor")]:
        if parca not in yaz:
            k.append(f"A2 · acilanTuruYaz `{parca}` taşımıyor — {neden}")
    i_sira, i_rev = yaz.find('sira.basla("sefer")'), yaz.find(REVEAL)
    if i_sira < 0 or i_rev < 0 or i_sira > i_rev:
        k.append("A2 · `sira.basla(\"sefer\")` yazımdan önce değil — uçuştaki eski okuma eklenen turu geri sarar (X162)")
    if kod.count(REVEAL) != 1:
        k.append(f"A2 · `{REVEAL}` {kod.count(REVEAL)} yerde (tek: acilanTuruYaz)")
    yapi = govde(mod, "struct SKTrainSeferDTO:") or ""
    alanlar = re.findall(r"^\s*let\s+(\w+)\s*:", yapi, re.M)
    if len(alanlar) < 15:
        k.append(f"V · SKTrainSeferDTO {len(alanlar)} alan < 15 (dedektör kör)")
    if not re.search(r"^\s*let turlar: \[SKTrainTurDTO\]", yapi, re.M):
        k.append("A3 · `turlar` `let` değil (T9 alan sözleşmesi)")
    kopya = govde(mod, "func turlarla(") or ""
    for a in alanlar:
        bek = "turlar: yeniTurlar" if a == "turlar" else f"{a}: {a}"
        if not re.search(r"\b" + re.escape(bek) + r"\b", kopya):
            k.append(f"A3 · turlarla `{bek}` taşımıyor — kopya alanı kaybeder")
    if iz:
        k.append("A5 · ölçüm damgası `X281-OLCUM` kalmış: " + ", ".join(iz))
    return k


# (turlar, yeni, bitti, beklenen) — Swift kaynak metni; nil = dokunma.
VAKALAR = [
    ('[T("a"), T("b")]', 'T("c")', "false", "a,b,c"),
    ('[T("b"), T("a")]', 'T("c")', "false", "b,a,c"),
    ("[]", 'T("a")', "false", "a"),
    ('[T("a")]', 'T("b")', "true", "nil"),
    ('[T("a"), T("b")]', 'T("b")', "false", "nil"),
    ('[T("a")]', 'T("a")', "true", "nil"),
]


def saf_kos(oyn):
    b, e = oyn.find("// ACILAN-TUR-SAF:BAS"), oyn.find("// ACILAN-TUR-SAF:SON")
    if b < 0 or e < 0:
        return ["A4 · ACILAN-TUR-SAF bloğu yok"]
    swiftc = shutil.which("swiftc")
    if not swiftc:
        p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True, timeout=60,
                           env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
        swiftc = p.stdout.strip() if p.returncode == 0 else None
    if not swiftc:
        return ["A4 · swiftc bulunamadı — ölçülemedi"]
    ana = "struct T: Identifiable { let id: String; init(_ i: String) { id = i } }\n" + "\n".join(
        f'print(SKAcilanTur.ekle({t}, yeni: {y}, bitti: {bt}).map {{ $0.map(\\.id).joined(separator: ",") }} ?? "nil")'
        for t, y, bt, _ in VAKALAR)
    with tempfile.TemporaryDirectory() as d:
        kaynak, cikti = os.path.join(d, "main.swift"), os.path.join(d, "probe")
        with open(kaynak, "w", encoding="utf-8") as f:
            f.write(oyn[b:e] + "\n" + ana + "\n")
        try:
            c = subprocess.run([swiftc, kaynak, "-o", cikti], capture_output=True, text=True, timeout=240,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if c.returncode != 0:
                return ["A4 · saf blok derlenmedi: " + (c.stderr.strip().splitlines() or ["?"])[0][:160]]
            r = subprocess.run([cikti], capture_output=True, text=True, timeout=30)
        except subprocess.TimeoutExpired:
            return ["A4 · swiftc / probe süre aştı — ölçülemedi"]
    satir = r.stdout.split("\n")
    k = []
    for (t, y, bt, bek), gor in zip(VAKALAR, satir + ["?"] * len(VAKALAR)):
        if gor != bek:
            k.append(f"A4 · ekle({t}, yeni: {y}, bitti: {bt}) = {gor} (beklenen {bek})")
    return k


def main():
    oyn = oku(OYN)
    k = denetle(oyn, oku(MOD), olcum_izi()) + saf_kos(oyn)
    if k:
        for x in k:
            print("  · " + x)
        print(f"🔴 X281 AÇILAN TUR — {len(k)} bulgu")
        return 1
    print(f"✅ X281 AÇILAN TUR — basışın cevabı şeride GET'ten önce · bitmiş tur okumadan · X162 sırası · kopya alan alan · ölçüm izi yok (swiftc {len(VAKALAR)} vaka)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
