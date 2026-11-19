#!/usr/bin/env python3
"""x231_kapali_yon_guard — kapalı modülün kökü çıkmaz sokak olmaz (KARAR 167 · sk-orkestra #231).

TF 2017 aday taraması (bbadec94): bayrağı kapalı Keyboard sekmesi tek satır
«BU SUNUCUDA AÇIK DEĞİL» yazıp bitiyordu; ürünün adını veren sekme çıkmaz
sokaktı ve oyuncuya «sunucu» diyordu. KARAR 167: (1) kapalı/açık hâl sözünde
«sunucu / server» yok, an sözü var, «henüz/yet/yakında» vaadi yok; (2) kök =
başlık + ⓘ · tek satır durum · TEK düğme, düğme her zaman AÇIK bir yere gider
(rayın ilk açık çipi, yoksa Pro kökü); (3) kilit rozeti yok.

═══ DENETİMLER ═══
  Y1 SEÇİM — `SKKapaliYon.hedef`: yalnız `.yol` hedefi (dünya kökü / henuzYok
     atlanır), kendi yolu atlanır, açıklığı bilinmeyen atlanır, kapısı kapalı
     atlanır; hiçbiri yoksa `.proKoku`.
  Y2 AÇIKLIK — `SKRayKoku.acikligiBilinir` = CH ekranları ∪ kabuk 2 ∪ Train;
     M3/M4 modül kökleri (bayrağı sunucuda) GİRMEZ — düğme bir kapalı kökten
     ötekine taşımasın.
  Y3 İSKELET — `SKM3KokIskeleti` `.kapali` hâlinde kartın içinde
     `SKKapaliYonDugmesi(kendi: yol)` çizer.
  Y4 KÖKLER — tablodaki her kök düğmeyi doğru `kendi` ile çizer (rayda kendine
     gitmesin); iskelet çağıranları kendi yolunu verir.
  Y5 SÖZ (Onay 231, DENETIM-TR-ONAY-231.md) — iOS yerli beş anahtar TR + EN
     bayt bayt, EN kanonik Swift yedeği aynı; bunlarda «sunucu/server/henüz/
     yet» 0. Düğme anahtarı `kabuk.kapali.yon` = «%@ ›» iki dilde + yedek.
  Y7 AYNA (şart 1, #399) — yedi `sk.*` anahtarı TR + EN Onay 231 baytında; SK Swift'inde
     «ON THIS SERVER» yedeği / yorumu 0.
  Y6 ROZET YOK — `SKKapaliYon.swift` kilit/lock çizmez.
  V  VAKUM — kök tablosu ≥ 23 satır, her dosya okunur.
"""
import os
import re
import sys

KOK = os.environ.get("SK_X231_KOK") or os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CH = os.path.join(KOK, "CryptoHighway")
LOC = os.path.join(CH, "Localization")

YON = "SK/Kabuk/SKKapaliYon.swift"
RAY = "SK/Ekranlar/SKRayKoku.swift"
ISKELET = "SK/Ekranlar/SKM3KokIskeleti.swift"

# (dosya, beklenen çağrı) — kapalı hâlde TEK yön düğmesi
KOKLER = [
    (ISKELET, "SKKapaliYonDugmesi(kendi: yol)"),
    ("SK/Ekranlar/SKCouncilKoku.swift", "yol: .council)"),
    ("SK/Ekranlar/SKVoteKoku.swift", "yol: .vote)"),
    ("SK/Ekranlar/SKHallOfChampionsKoku.swift", "yol: .hallOfChampions)"),
    ("SK/Ekranlar/SKInviteGiftKoku.swift", "yol: .inviteGift)"),
    ("SK/Ekranlar/SKTransparencyKoku.swift", "yol: .transparency)"),
    ("SK/Ekranlar/SKUyarilarKoku.swift", "yol: .skUyarilar)"),
    ("SK/Ekranlar/SKEnvanterKoku.swift", "SKM3KokIskeleti("),
    ("SK/Ekranlar/SKLegendKoku.swift", "SKM3KokIskeleti("),
    ("SK/Ekranlar/SKBoardsKoku.swift", "SKM3KokIskeleti("),
    ("SK/Arena/SKArenaDuelEkrani.swift", "if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .arenaDuel) }"),
    ("SK/Arena/SKArenaRoyaleEkrani.swift", "if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .arenaRoyale) }"),
    ("SK/Ekranlar/Arcade/SKArcadeKoku.swift", "if !(servis.hesap) && servis.kapali { SKKapaliYonDugmesi(kendi: .arcade) }"),
    ("SK/Ekranlar/Events/SKEventsKoku.swift", "if !(servis.hesap) && servis.kapali { SKKapaliYonDugmesi(kendi: .events) }"),
    ("SK/Lfk/SKLaserEkrani.swift", "if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .laser) }"),
    ("SK/Lsa/SKLsaEkrani.swift", "if !(vm.hesap) && vm.kapali { SKKapaliYonDugmesi(kendi: .lsa) }"),
    ("SK/MergeFall/SKMergeFallEkrani.swift",
     "if !(oyun.hesap || SKM3Istemci.oturumsuz) && oyun.kapali { SKKapaliYonDugmesi(kendi: .mergeFall) }"),
    ("SK/Train/SKTrainKoku.swift", "if kok.durum == .kapali { SKKapaliYonDugmesi(kendi: nil) }"),
    ("SK/Paket/SKPaketlerKoku.swift", "if case .kapali = servis.durum { SKKapaliYonDugmesi(kendi: .skPacks) }"),
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "SKKapaliYonDugmesi(kendi: .btcFall)"),
    # Denetim ŞARTLI şart 3 (alfa: AL) — kapalı hâlde başka içerik de çizen üç kök
    ("SK/Ekranlar/SKStreakKoku.swift", "if d == .kapali { SKKapaliYonDugmesi(kendi: .skStreak) }"),
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift",
     "if case .kapali = model.durum { SKKapaliYonDugmesi(kendi: .manipulation) }"),
    ("../CryptoHighway/View/Main/Games/FightArena/DojoGateView.swift", "SKKapaliYonDugmesi(kendi: .fightArena)"),
]

# Onay 231 (DENETIM-TR-ONAY-231.md, 13 ONAY): iOS yerli tablolar — (tablo, anahtar, TR, EN, Swift yedek dosyası)
SOZ = [
    ("SKArena", "arena.error.closed", "ŞU AN KAPALI", "CLOSED RIGHT NOW", "SK/Bilesen/SKM4Metin.swift"),
    ("SKLfk", "lsa.error.closed", "ŞU AN KAPALI", "CLOSED RIGHT NOW", "SK/Bilesen/SKM4Metin.swift"),
    ("SKIlerleme", "ilerleme.adimlar.yok", "Yolun şu an açık adımı yok.", "No step of the path is open right now.",
     "SK/Bilesen/SKIlerlemeMetin.swift"),
    ("SKUyanis", "uyanis.arcade.kapali", "Arcade turları şu an kapalı.", "Arcade rounds are closed right now.",
     "SK/Uyanis/SKUyanisMetin.swift"),
    ("SKKabuk", "kabuk.kapi.ipucu", "Şu an kapalı", "Closed right now", "SK/Kabuk/SKKabukMetin.swift"),
    ("SKKabuk", "kabuk.kapali.yon", "%@ ›", "%@ ›", "SK/Kabuk/SKKabukMetin.swift"),
    # EK 1 (denetim şartı 4, okur ONAY satır 14)
    ("SKIlerleme", "ilerleme.hafta.sayilmiyor", "şu an sayılmıyor", "not counted right now",
     "SK/Bilesen/SKIlerlemeMetin.swift"),
]
# Onay 231 § A — Server aynası (`ayna.py --i18n`, #399 b58e35ad): Localizable TR + EN ve Swift `value:` yedekleri
AYNA_SOZ = [
    ("sk.m3.durum.kapali", "ŞU AN KAPALI", "CLOSED RIGHT NOW"),
    ("sk.m3.durum.acik", "BAĞLI · AÇIK", "CONNECTED · OPEN"),
    ("sk.terminal.kapali", "Terminal şu an kapalı.", "The terminal is closed right now."),
    ("sk.boards.kurulmamis", "BU KULVAR ŞU AN ÇALIŞMIYOR", "THIS LANE ISN'T RUNNING RIGHT NOW"),
    ("sk.paket.bos", "Şu an paket yok.", "No packs right now."),
    ("sk.paket.hata.kapali", "Paketler şu an kapalı.", "Packs are closed right now."),
    ("sk.deneme.kusan.kapali", "Terminal şu an kapalı.", "The terminal is closed right now."),
]
YEDEK_YASAK = re.compile(r"ON THIS SERVER|on this server|The game server has the terminal")
YASAK = re.compile(r"sunucu|server|henüz|\byet\b|yakında|soon", re.I)


def oku(rel):
    p = rel if os.path.isabs(rel) else os.path.join(CH, rel)
    try:
        with open(p, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return None


def kodsuz_yorum(s):
    return "\n".join(l for l in s.splitlines() if not l.strip().startswith("//"))


def katalog(dil, tablo):
    s = oku(os.path.join(LOC, f"{dil}.lproj/{tablo}.strings"))
    if s is None:
        return None
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', s, re.M))


def govde(s, imza):
    """`imza` ile başlayan bloğun gövdesi (süslü parantez dengesiyle)."""
    i = s.find(imza)
    if i < 0:
        return None
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        d += {"{": 1, "}": -1}.get(s[k], 0)
        if d == 0:
            return s[j:k + 1]
    return None


def denetle():
    b = []
    yon = oku(YON)
    if yon is None:
        return [f"V · {YON} yok"], 0
    yk = kodsuz_yorum(yon)
    h = govde(yk, "static func hedef(")
    if not h:
        b.append("Y1 · SKKapaliYon.hedef yok")
    else:
        for parca, ne in (("for cip in dunya.ray(pilDegeri)", "aynı dünyanın o anki rayını gezmiyor"),
                          ("guard case .yol(let yol) = cip.hedef", "dünya kökü / henuzYok atlanmıyor"),
                          ("yol != kendi", "kendi yolu atlanmıyor (kendine yönlendirir)"),
                          ("SKRayKoku.acikligiBilinir(yol)", "açıklığı bilinmeyen yer atlanmıyor"),
                          ("!kapali(cip.hedef)", "kapısı kapalı çip atlanmıyor"),
                          ("return .proKoku", "yedek Pro kökü yok")):
            if parca not in h:
                b.append(f"Y1 · hedef: {ne} (`{parca}`)")
    for parca, ne in (("durum.raydaAc(yol, dunya: dunya, pil: nil, router: router)", "çip yolu rayda açılmıyor"),
                      ("durum.dunyaKokuneGit(.pro, pil: nil, router: router)", "Pro kökü yolu yok"),
                      ("SKKabukMetin.t(SKKapaliYon.dugmeAnahtari, hedef.ad)", "düğme adı onaylı anahtardan değil"),
                      ("bicim: .birincil", "birincil düğme rolü değil"),
                      ("SKKabukSecimi.ortak.mod == .sk", "Classic'te de çiziliyor")):
        if parca not in yk:
            b.append(f"Y1 · düğme: {ne} (`{parca}`)")
    if re.search(r"lock|kilit|SKRozet", yk, re.I):
        b.append("Y6 · SKKapaliYon kilit / rozet çiziyor (KARAR 167 (3))")

    ray = oku(RAY)
    a = govde(kodsuz_yorum(ray or ""), "static func acikligiBilinir(")
    if not a:
        b.append("Y2 · SKRayKoku.acikligiBilinir yok")
    else:
        for parca in ("ekranlar[yol] != nil", "kabuk2Sayfalari.contains(yol)", "trainKokleri.contains(yol)"):
            if parca not in a:
                b.append(f"Y2 · acikligiBilinir `{parca}` taşımıyor")
        for yasak in ("m3Kokleri", "m4Kokleri", "icerideAcilanlar", "return true"):
            if yasak in a:
                b.append(f"Y2 · acikligiBilinir `{yasak}` içeriyor — modül kökü bayrağı istemcide bilinmez")

    isk = kodsuz_yorum(oku(ISKELET) or "")
    kart = govde(isk, "SKYuzeyKarti(baslik: baslik, dilAnahtari: dilAnahtari, bilgi: bilgi)")
    if not kart or "if durum == .kapali { SKKapaliYonDugmesi(kendi: yol) }" not in kart:
        b.append("Y3 · iskelet `.kapali` hâlinde kartın içinde yön düğmesi çizmiyor")
    if "var yol: SKYol? = nil" not in isk:
        b.append("Y3 · iskelet `yol` parametresini taşımıyor")

    for rel, parca in KOKLER:
        s = oku(rel)
        if s is None:
            b.append(f"V · {rel} okunamadı")
            continue
        if parca not in kodsuz_yorum(s):
            b.append(f"Y4 · {rel}: `{parca}` yok")

    for tablo, anahtar, tr, en, yedek in SOZ:
        for dil, beklenen in (("tr", tr), ("en", en)):
            k = katalog(dil, tablo)
            if k is None:
                b.append(f"V · {dil}.lproj/{tablo}.strings okunamadı")
                continue
            v = k.get(anahtar)
            if v != beklenen:
                b.append(f"Y5 · {dil} {tablo} {anahtar} = «{v}» (Onay 231: «{beklenen}»)")
            if v and YASAK.search(v):
                b.append(f"Y5 · {dil} {anahtar} «{v}» sunucu / vaat sözü taşıyor")
        ys = oku(yedek) or ""
        if f'"{anahtar}": "{en}"' not in ys:
            b.append(f"Y5 · {yedek} EN yedeği {anahtar} ≠ «{en}»")
    for dil, i in (("tr", 1), ("en", 2)):
        k = katalog(dil, "Localizable")
        if k is None:
            b.append(f"V · {dil}.lproj/Localizable.strings okunamadı")
            continue
        for satir in AYNA_SOZ:
            if k.get(satir[0]) != satir[i]:
                b.append(f"Y7 · {dil} {satir[0]} = «{k.get(satir[0])}» (Onay 231 / #399: «{satir[i]}»)")
    for kok, _, dosyalar in os.walk(os.path.join(CH, "SK")):
        for ad in dosyalar:
            if ad.endswith(".swift"):
                s = oku(os.path.join(kok, ad)) or ""
                for m in YEDEK_YASAK.finditer(s):
                    b.append(f"Y7 · {os.path.relpath(os.path.join(kok, ad), CH)}: eski «sunucu» yedeği/yorumu «{m.group(0)}»")
    return b, len(KOKLER)


def main():
    b, n = denetle()
    if n < 23:
        b.append(f"V · kök tablosu {n} < 23 (dedektör kör)")
    if b:
        for x in b:
            print("  · " + x)
        print(f"🔴 X231 KAPALI KÖK YÖNÜ — {len(b)} bulgu")
        return 1
    print(f"✅ X231 KAPALI KÖK YÖNÜ — seçim 6 kural · açıklık M3/M4 hariç · {n} kök tek düğme · Onay 231 söz {len(SOZ)}×2 + yedek · rozet 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
