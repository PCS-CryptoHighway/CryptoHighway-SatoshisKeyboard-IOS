#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — KARE UYUMU (G-serisi · GÖRSEL AUTHENTICITY'nin ilk aleti)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader, 2026-09-13:

    "bro geçip gittiğin mesela equip.png görüyorum ekranda sen orada
     authenticity görüyor musun o kadar kopuk ki görsel deneyim. renk bile
     tutmuyor renk dedim diye sadece rengi dönüştürüp geçme ben true
     authenticity istiyorum pixel pixel her yere gir çık ... baştan sonra
     kopuk bir deneyim veriyor."

Bugüne kadarki authenticity ailesi (A1–A7) **VERİYİ** ölçüyordu: sahte veri,
sessiz düşüş, ham kayıt, ayna ayrışması. Hepsi doğruydu ve hiçbiri
**DENEYİMİ** ölçmüyordu. Oyuncu ekrana baktığında "bu oyun kendini biliyor
mu" sorusunun cevabını renkten, ritimden, kap dilinden alır — veriden değil.

⚠ VE BU ARAÇ TAM OLARAK NEYİ ÖLÇTÜĞÜNÜ SÖYLER: "renk bile tutmuyor" cümlesi
öznel. Ölçülebilir hâli şu: **bir karede kaç ayrı TASARIM RENGİ ailesi var,
o aileler RDL kanonunda mı, ve bu ekran oyunun geri kalanıyla aynı dili mi
konuşuyor?** Başka hiçbir şeyi ölçtüğünü iddia etmez (bkz. §KÖR NOKTA).

═══ 🔴 ÖLÇÜM ALETİNİN KENDİSİ BİR KEZ REDDEDİLDİ ═══════════════════════════
İlk yazımda her piksel doğrudan token'a mesafeyle karşılaştırılıyordu ve
`#187564` gibi onlarca renk "KANON DIŞI" çıkıyordu. Ölçüm gösterdi ki bunlar
kanon renginin **saydamlıkla zemine karışmış** hâli:

    ölçülen = α·token + (1−α)·zemin

yani ölçülen renk, ZEMİN ile TOKEN arasındaki DOĞRU PARÇASI üstünde durur.
Doğrudan mesafe bu yolu göremez ⇒ her yumuşak kenar, her `%40 opacity`
gölge, her gradyan "ihlal" sayılırdı. **Ayırt etmeyen alet süstür**
(hüküm 21.143). Bu yüzden sınıflandırma artık bir İZDÜŞÜMDÜR: ölçülen renk
o doğru parçasına ne kadar yakınsa o kadar "o token'ın bir tonu"dur.

Ve hue kovaları da kaldırıldı: bir turkuazın 150°/165°/180° kovalarına
dağılması dört ayrı aksan DEĞİL, bir ailenin kenar yumuşatmasıdır. Aile
artık KANON TOKEN'IN KENDİSİDİR.

═══ YASALAR ════════════════════════════════════════════════════════════════
  G1  AKSAN SAYISI       Bir karede baskın renk AİLESİ `TAVAN_AKSAN`ı
                         aşamaz. Aşan kare göze "kopuk" gelir.
  G2  KANON ÜYELİĞİ      Hiçbir baskın renk, kanonun AÇIKLAYAMADIĞI bir
                         renk olamaz. İki kabul yolu: (a) bir token'ın
                         zemin-üstü tonu, (b) İKİ token arasındaki gradyanın
                         ara rengi. İkisi de değilse: ELLE boyanmıştır.
                         ⚠ (b) 2026-09-13 ölçümüyle eklendi — bkz. `aile_bul`
                         gerekçesi: `highwaypass`in üç "kanon dışı" mavisi
                         aslında `tierPremium → brandBlue` gradyanıydı ve ben
                         onları düzeltmeye gidiyordum.
  G3  YABANCI AKSAN      Bir karede baskın olup oyunun geri kalanında
                         (> `KOMSU` kare) hiç görünmeyen aile, o ekranı
                         diğerlerinden KOPARIR. Süreklilik yasası.
                         ⚠ VARLIK-KAPSAMLI TOKENLER MUAF (`coin*`, `tier*`):
                         `coinSOL` YALNIZ SOL gösteren karede görünür ve bu
                         bir kopukluk değil bir ANLAMDIR. Muafiyet 2026-09-13
                         ölçümüyle kondu: Ayarlar temizlenince G3 11→13 çıktı
                         çünkü palet daraldıkça anlamı gereği nadir olan
                         tokenler eşiğe düşüyordu — yasanın kendi başarısı
                         sahte alarm üretiyordu. Muafiyet bir AF değil bir
                         TİP ayrımıdır: marka aksanı ↔ varlık rengi.

═══ VAKUM — ARACIN BAŞARISIZLIĞI BAŞARISI GİBİ GÖRÜNEMEZ ═══════════════════
"0 ihlal" diyebilmek için ÖNCE şunlar kanıtlanır; biri düşerse çıktı YEŞİL
DEĞİL KIRMIZI olur ([[feedback_vakum_basari]]):

  V1  Kanon BOŞ olamaz. `Color.swift` okunamazsa/desen çürümüşse araç düşer;
      0 token ile "karşılaştıracak bir şey yok, temiz" DEMEZ.
  V2  Çözülen kare BOŞ olamaz. 0 incelenen piksel "aksan yok" diye yeşil
      dönerse araç körlüğünü başarı sayar.
  V3  ÇIPA KARE: `fikstur/kare-uyumu-cipa.png` BİLEREK bozuk bir karedir
      (kanon dışı macenta blok + kanon içi turkuaz blok). Araç macentayı
      göremezse ya da turkuazı YANLIŞLIKLA ihlal sayarsa kendi ölçüsü
      ölmüştür — ikisi de ayrı kapı. Çıpa ağacın içinde ama `karne/probe`
      DIŞINDA durur: temizlik onu silmez (hüküm 21.140).
  V3c GRADYAN ÇIPASI: `fikstur/kare-uyumu-gradyan.png` kaynağın BİLDİRDİĞİ
      bir geçişi (`HighwayPassView`: `[Color.tierPremium, Color.brandBlue]`)
      yatay şerit olarak taşır. Ara tonları yalnız ② (token → token) yolu
      açıklar; araç şeridi `a~b` ailesi olarak tanımıyorsa ya da ara tonları
      kanon dışı sayıyorsa gradyan çiftleri OKUNMUYOR demektir. Canlı karelere
      bağlı değildir — 2.0 kareleri bildirilmiş gradyan taşımayabilir
      (2026-09-30: 42 karede taşımadı, mutasyon bu yüzden kaçtı).

═══ KÖR NOKTA — ÖLÇÜLDÜ, YAZILDI, GİZLENMEDİ ═══════════════════════════════
Bu araç ŞUNLARI GÖRMEZ ve yeşili onları aklamaz:
  · hizalama / ritim / dikey boşluk ölçeği
  · tipografi kuralı (büyük harf ↔ cümle düzeni, tracking, ağırlık)
  · kap dili (köşe yarıçapı, dolgu, zemin)
  · kenar kırpılması ve alt barın içeriği örtmesi
  · RENGİN ANLAMI: `brandGold` bir ekranda para, ötekinde eylem tuşu olabilir
    ve bu araç ikisini de "kanon içi" görür. **Anlam çakışması AYRI yasadır.**
  · KATMANLI ZEMİN: izdüşüm TEK bir zemin varsayar (sayfanın koyu tabanı).
    Gerçek ekranlarda zemin katmanlıdır — sayfa → kart → gradyan → gölge.
    Bir kanon renginin KART üstünde düşük alfayla karışmış hâli, sayfa
    zeminine göre izdüşürülünce "kanon dışı" okunabilir.
    🔴 ÖLÇÜLMÜŞ ÖRNEK (2026-09-14): `achievements` karesindeki `#204050`
      (%0,84) izi sürüldü — kaynak koddaki `Color(hex:)` DEĞİL (ekranın
      kategori paleti beş kanon token), colorset DEĞİL (en yakını 35,8
      uzakta), bitmap DEĞİL (ekranda yalnız SF Symbol var). Geriye
      `StarfieldBackdrop` + `RadialGradient` + gölgelerin katmanlı harmanı
      kalıyor. Bu bir SÜRÜKLENME DEĞİL bir ÖLÇÜM SINIRIDIR ve mandalda
      bilerek tutuluyor: kaldırmak, sınırın kendisini gizlerdi.
Her biri AYRI alet ister. Bu aracın yeşili yalnız **renk paleti** hakkında.

Koşum:
    python3 tools/numbers/kare_uyumu_guard.py            # mandal kapısı
    python3 tools/numbers/kare_uyumu_guard.py --rapor    # kare kare döküm
"""

from __future__ import annotations

import colorsys
import re
import struct
import sys
import zlib
from itertools import accumulate
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KANON_DOSYASI = KOK / "CryptoHighway/Extensions&Enums/Color.swift"
# 🔴 KANON İKİ DOSYADA (2026-09-13). Kimlik doktrini renkleri `Color.swift`te
#    DEĞİL burada durur, çünkü `MantraVault`/`RecordsLedger` gibi BİLEREK
#    `Foundation`-only dosyalar onları okuyor ve oraya SwiftUI sokulamaz.
#    ⚠ VE BU NÖBETİ BİR KEZ KIRDI: tekilleştirme yapılınca `Color.swift`teki
#      `= Color(hex: "35E0FF")` satırı `= Color(hex: setTempestHex)` oldu,
#      desen tutmadı, üç token kanondan DÜŞTÜ ve `#35E0FF` yeniden "kanon
#      dışı" sayıldı. Nöbet bunu sessizce geçmedi — mandal kırıldı ve sebep
#      görüldü. Kanon kaynağı artık kaç dosyaysa o kadar okunur.
KIMLIK_DOSYASI = KOK / "CryptoHighway/Extensions&Enums/KimlikRenkleri.swift"
KARE_DIZINI = KOK / "karne/probe"
CIPA = Path(__file__).resolve().parent / "fikstur/kare-uyumu-cipa.png"
GRADYAN_CIPA = Path(__file__).resolve().parent / "fikstur/kare-uyumu-gradyan.png"
GRADYAN_UCLARI = ("tierPremium", "brandBlue")   # HighwayPassView.swift
TABAN_DOSYASI = Path(__file__).resolve().parent / "kare_uyumu_taban.txt"

# ── Eşikler ───────────────────────────────────────────────────────────────
DOYGUNLUK = 0.42      # altı "nötr" (zemin, gri metin) sayılır
PARLAKLIK = 0.30      # altı karanlık zemin
PAY_ESIGI = 0.0035    # incelenen pikselin ‰3.5'inden azı leke, aksan değil
IZDUSUM_ESIGI = 26    # zemin→token doğrusuna bu mesafe içindeyse "o tonun"
MIN_ALFA = 0.25       # α bunun altındaysa renk zemine o kadar karışmış ki
                      # artık bir aksan değil bir gölgedir
# ═══ KALAN DÖRT G1 BAYRAĞI — DÖRDÜ DE OKUNDU (2026-09-14) ════════════════
# Mandal 5 → 4 sıkıldı. Kalan dördü birer SORU'ydu ve dördüne de bakıldı;
# yeniden açılmasın diye hükümleri BURAYA yazıldı:
#
#   · `inventory` (6 aile) — dördü KADEME rengi (Ancient · Ultimate ·
#     Primal · kimlik seti). O ekranın İŞİ kademeleri göstermektir.  AKLANDI
#   · `highwaypass-alt` (5) — altın/amber/mavi + `tierPremium`. Bir PASS
#     ekranı kademe basar; aynı sınıf.                              AKLANDI
#   · `vip` (5) — `tierPro` + `brandPurple`. Aynı sınıf.            AKLANDI
#   · `achievements` (5) — `brandPurple` kahraman + kategori çipleri.
#     🔴 İKİ ŞÜPHEM DE ÇÜRÜDÜ:
#       (a) "mor yabancı bir aksan" sandım — ÖLÇTÜM: `brandPurple`
#           **76 kullanım · ~25 dosya**, en yoğunu `LFAPlayView` (13).
#           Oyunun ÇEKİRDEK oyun ekranında yaşayan bir kanon rengi.
#       (b) "`coinSOL` bir başarım çipinde ne arıyor" dedim — ÖLÇTÜM:
#           para renkleri YALNIZ paralara bağlı (`case "BTC": .coinBTC`,
#           tek yer: `MainTabView`). Rapordaki ad bir SIZINTI değil,
#           bu aracın EN YAKIN kanon adını basmasının sonucu (yukarıdaki
#           "ayırt edilemeyen aileler" listesiyle aynı olgu).       AKLANDI
#
# ⇒ Dördü de "işi gereği çok kademeli ekran". G1 tavanı bu ayrımı YAPAMAZ
#   ve yapmaya da çalışmaz; bu yüzden mandal onları SAYAR, yasaklamaz.
#
# ═══ 🔴 MANDAL 4 → 5 (2026-09-15) — GEVŞEMEDİ, ÖLÇÜM ALANI BÜYÜDÜ ═════════
# Bir mandalın yükselmesi normalde bir GERİLEMEDİR ve bu depoda kural
# şudur: bileşen kanona çekilir, mandal yükseltilmez. BURADA OLAN O DEĞİL:
#
#     kare sayısı 80 → 81.  `activity-alt` İLK KEZ ÖLÇÜLDÜ.
#
# Üst navigatör kaydırmaya alınınca (Reader talimatı) Activity'nin DİBİNİ
# kanıtlamak için `alt-kare.sh activity` koşuldu ve o kare ilk kez doğdu.
# Yani sayı, var olan bir yüzey bozulduğu için değil, HİÇ BAKILMAMIŞ bir
# yüzeye ilk kez bakıldığı için arttı.
#
# ⚠ VE BU KARE AKLANMADI — BORÇ OLARAK YAZILDI:
#   `activity-alt` (6 aile: brandGold · brandAmber|coinBTC · brandBlue ·
#   brandCyan|statusOk · brandMuted · brandPurple). Activity artık İNİŞ
#   SAYFASI ve dibi bir HUB: her kart kendi hedefinin kimlik rengini
#   takıyor (LFA moru · Market turkuazı · Günlük altını · Dōjō yeşili).
#   Bu "işi gereği çok kademeli" savunmasına benziyor AMA Reader'ın canlı
#   şikâyeti tam da bu: *"renkler uymuyor."* Karar VERİLMEDİ; kare
#   okunacak. Aklanmış dört kareden farkı budur ve bilerek yazılıdır.
#
# ⚠ BİR DAHA OLURSA AYIRT ET: mandal yükselirken kare SAYISI da arttıysa
#   soru "ne bozuldu" değil "neye ilk kez bakıldı"dır. İkisi aynı sayıyı
#   üretir, aynı şey DEĞİLDİR.
#
# ═══ 🔴 MANDAL 5 → 11 (2026-09-30, `sk-saatli2`) — 2.0'IN İLK ÖLÇÜMÜ ══════
# Yukarıdaki kuralın ikinci uygulaması, aynı ayrımla: kare sayısı 0 → 42.
#   · Taban 5, 1.3 ağacının 81 karelik setinde ölçülmüştü (`a53251f5`).
#     2.0 klonunda `karne/probe` hiç kare görmedi (M1-B5 penceresi); o set
#     bu depoda YOK ve karşılaştırılamaz.
#   · 42 kare = `sim-probe.sh`in salt-gezinme rotalarının TAMAMI, rota başına
#     bir kare (`CHW_OTURUM=sim CHW_KABUK=classic`, `SK-saatli` = `SK-m1c`
#     klonu, test hesabının kendi oturumu, ana sunucu 3000). Sahne basan
#     rotalar (`packreveal`, `founder*`, `drop*`, `forgenow/gate`,
#     `orderjoin`, `identityclaim`, `riftnow`, `omegatsu`, `dupactivity`)
#     BİLEREK dışarıda: uydurma yükle kurulan kare ölçüm değildir.
#   · Dip kareleri (`alt-kare.sh`) ölçüldü ve sete ALINMADI: 13'ü kaydı,
#     11'i içerikçe farklıydı; 53 kare → 13 ihlal. Aynı ekranın dip karesi
#     o ekranın rengini ikinci kez sayıyor (G3 `activity` + `activity-alt`
#     aynı aileyi iki ihlal yapıyor) — süreklilik değil tekrar ölçülür.
# ⚠ ON BİR İHLAL AKLANMADI — BORÇ (sahibi M1-E renk göçü, E-1):
#   G1 `activity` 5 aile (aksiyonZemini · amber · cyan · kademeZeminParagon ·
#      setTempest) — 1.3'teki `activity-alt` borcunun aynısı, hub kartları.
#   G3 `achievements` brandPurple · `activity` aksiyonZemini +
#      kademeZeminParagon · `forge` rdlVeri + brandBlue · `market`
#      muhurKirmizi + kervanYesiliKoyu · `sicil` comboTranscendent ·
#      `terminal` brandGreen|rdlKazanc · `wallet` celik*/griNotr.
#   Mandal buradan yalnız DÜŞER; renk göçü bir aileyi kanona çektiğinde
#   "MANDAL SIKILABİLİR" basılır ve taban aynı commit'te iner.
TAVAN_AKSAN = 4
KOMSU = 2

# Sistem çubuğu bizim tasarımımız DEĞİL (saat, pil, şarj ikonu). Ölçümden
# çıkarılır, yoksa her karede sahte bir yeşil/beyaz aksan sayılır.
UST_KIRP = 60
ALT_KIRP = 8


# ══ PNG ÇÖZÜCÜ — bağımlılık yok (PIL/numpy bu makinede kurulu değil) ═══════

_BAYT = (0xFF).__and__


def png_oku(yol: Path) -> tuple[int, int, bytes]:
    """RGBA8, interlace'siz PNG'yi çözer. Başka biçimde AÇIKÇA düşer."""
    d = yol.read_bytes()
    if d[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{yol.name}: PNG değil")
    i, w, h, veri = 8, 0, 0, bytearray()
    while i + 8 <= len(d):
        ln = struct.unpack(">I", d[i : i + 4])[0]
        typ = d[i + 4 : i + 8]
        govde = d[i + 8 : i + 8 + ln]
        if typ == b"IHDR":
            w, h, bd, ct, _cm, _fl, il = struct.unpack(">IIBBBBB", govde[:13])
            if bd != 8 or ct != 6 or il != 0:
                raise ValueError(
                    f"{yol.name}: yalnız 8-bit RGBA, interlace'siz destekli "
                    f"(bitdepth={bd} colortype={ct} interlace={il})"
                )
        elif typ == b"IDAT":
            veri += govde
        elif typ == b"IEND":
            break
        i += 12 + ln
    if w == 0 or h == 0 or not veri:
        raise ValueError(f"{yol.name}: IHDR/IDAT okunamadı")

    ham = zlib.decompress(bytes(veri))
    bpp, uzunluk = 4, w * 4
    cikti = bytearray(h * uzunluk)
    onceki = bytearray(uzunluk)
    m7 = int.from_bytes(b"\x7f" * uzunluk, "big")
    m8 = int.from_bytes(b"\x80" * uzunluk, "big")
    p = 0
    for y in range(h):
        filtre = ham[p]
        p += 1
        satir = bytearray(ham[p : p + uzunluk])
        p += uzunluk
        # Blok 505: Sub ve Up yorumlayıcı döngüsünden çıktı (pre-push'un en
        # yavaş nöbetleriydi). Sub = kanal başına önek toplamı mod 256
        # (`accumulate` + `& 0xFF`, C'de); Up = iki satırın bayt bayt toplamı,
        # taşmasız SWAR: alt 7 bit toplanır, üst bit XOR ile kurulur. Sonuç
        # eski döngüyle bayt bayt aynı (bütün varlıklarda karşılaştırıldı).
        if filtre == 1:
            for kanal in range(bpp):
                satir[kanal::bpp] = bytes(map(_BAYT, accumulate(satir[kanal::bpp])))
        elif filtre == 2:
            xs, ys = int.from_bytes(satir, "big"), int.from_bytes(onceki, "big")
            satir = bytearray(
                (((xs & m7) + (ys & m7)) ^ ((xs ^ ys) & m8)).to_bytes(uzunluk, "big"))
        elif filtre == 3:
            for x in range(uzunluk):
                sol = satir[x - bpp] if x >= bpp else 0
                satir[x] = (satir[x] + ((sol + onceki[x]) >> 1)) & 0xFF
        elif filtre == 4:
            for x in range(min(bpp, uzunluk)):   # sol/sol-üst 0 → öngörü = üst
                satir[x] = (satir[x] + onceki[x]) & 0xFF
            # Blok 505: `x >= bpp` sınavı döngü dışına alındı, `abs` yerel; Paeth
            # öngörüsü (PNG §9.4) aynı, yalnız yorumlayıcı yükü azaldı.
            _abs = abs
            for x in range(bpp, uzunluk):
                a = satir[x - bpp]
                b = onceki[x]
                c = onceki[x - bpp]
                pa, pb, pc = _abs(b - c), _abs(a - c), _abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                satir[x] = (satir[x] + pr) & 0xFF
        elif filtre != 0:
            raise ValueError(f"{yol.name}: bilinmeyen satır filtresi {filtre}")
        cikti[y * uzunluk : (y + 1) * uzunluk] = satir
        onceki = satir
    return w, h, bytes(cikti)


# ══ KANON — koddan okunur, ELLE YAZILMAZ (V1) ═════════════════════════════

TOKEN_DESENI = re.compile(r'static let\s+(\w+)\s*=\s*Color\(hex:\s*"([0-9A-Fa-f]{6})"\)')
HEX_SABIT_DESENI = re.compile(r'static let\s+(\w+)Hex\s*=\s*"([0-9A-Fa-f]{6})"')


RENK_LISTESI = re.compile(r"\[([^\[\]]{0,240}?Color\.[A-Za-z]\w+[^\[\]]{0,240}?)\]")
TOKEN_ADI = re.compile(r"Color\.([A-Za-z]\w+)|\.(brand\w+|tier\w+|coin\w+|pulse\w+|status\w+|bg\w+|deepNavy|readerInk|kervanAltini|ensoKagit|textBright|inkOnAccent|combo\w+)\b")


def ayirt_edilemezleri_birlestir(kanon: dict) -> dict[str, tuple[int, int, int]]:
    """Aracın AYIRT EDEMEDİĞİ tokenleri TEK aile adında birleştirir.

    🔴 SAHTE KESİNLİK (2026-09-14, ölçüldü ve araç REDDEDİLDİ):
    Araç ölçülen rengi "en yakın token"a atıyordu ve o adı KESİN gibi
    raporluyordu. Ama kanonun kendi içinde, bu aracın eşiğinden (26) daha
    yakın **sekiz çift** var:

        brandRed    ↔ tierPrimal        d= 0.0   ← AYNI HEX (#EF4444)
        brandCyan   ↔ statusOk          d=16.6
        brandAmber  ↔ coinBTC           d=18.7
        brandAmberBright ↔ kervanAltini d=19.9
        deepNavy    ↔ inkOnAccent       d=21.7
        brandGold   ↔ kervanAltini      d=24.2
        pulseEmber  ↔ tierAncient       d=24.2
        pulseIceDeep↔ tierParagon       d=10.7

    ⇒ `highwaypass` karesinde "`kervanAltini` yabancı aksan" diye bir G3
      ihlali raporlanmıştı. KAYNAĞA BAKTIM: `kervanAltini` o ekranda HİÇ
      ÇAĞRILMIYOR. Gerçekte `brandGold` pikselleri 24 birim ötedeki komşuya
      düşüyordu. Yani ihlal ekranda değil ARAÇTAYDI.

    ⚠ Bir ölçüm aracı KENDİ ÇÖZÜNÜRLÜĞÜNDEN İNCE bir ayrımı rapor edemez.
      Edince "bilmiyorum" ile "şu" aynı şekle sahip olur. Birleşik ad
      (`brandGold|kervanAltini`) hem dürüsttür hem okunabilir: aracın ne
      görebildiğini AÇIKÇA söyler.
    """
    adlar = sorted(kanon)
    ebeveyn = {a: a for a in adlar}

    def kok(a: str) -> str:
        while ebeveyn[a] != a:
            ebeveyn[a] = ebeveyn[ebeveyn[a]]
            a = ebeveyn[a]
        return a

    for i, a in enumerate(adlar):
        for b in adlar[i + 1:]:
            d = sum((kanon[a][k] - kanon[b][k]) ** 2 for k in range(3)) ** 0.5
            if d < IZDUSUM_ESIGI:
                ra, rb = kok(a), kok(b)
                if ra != rb:
                    ebeveyn[rb] = ra

    kumeler: dict[str, list[str]] = {}
    for a in adlar:
        kumeler.setdefault(kok(a), []).append(a)

    birlesik: dict[str, tuple[int, int, int]] = {}
    for r, uyeler in kumeler.items():
        ad = "|".join(sorted(uyeler))
        # Temsilci renk: kümenin ortalaması — tek bir üyeyi seçmek, yapılmayan
        # ayrımı arka kapıdan geri getirirdi.
        n = len(uyeler)
        birlesik[ad] = tuple(sum(kanon[u][k] for u in uyeler) // n for k in range(3))
    return birlesik


def gradyan_ciftleri(kanon: dict) -> list[tuple[str, str]]:
    """Kaynağın GERÇEKTEN bildirdiği renk-listesi çiftlerini toplar.

    🔴 NEDEN KAYNAĞA BAĞLI (2026-09-13, ölçümle düzeltildi):
    İlk yazımda "iki kanon token'ı arasındaki HER segment kabul" yazdım ve
    G2 **sıfıra düştü**. Sebep aritmetik: 34 token → 561 çift, ve o
    segmentlerin ağı renk uzayının neredeyse tamamını kaplıyor. `#35E0FF`
    gibi ELLE YAZILMIŞ bir hex bile rastgele bir çiftin üstüne düşüyordu.
    Kendi yorumumda *"sıfıra düşerse yasa süs olur"* yazmıştım — düştü,
    ve süs olmasına izin vermek yerine kabul yolu daraltıldı.

    Artık yalnız kaynakta AYNI KÖŞELİ PARANTEZ İÇİNDE geçen token çiftleri
    kabul edilir (`LinearGradient(colors: [Color.tierPremium, Color.brandBlue])`
    gibi). Yani "kanonun açıklayabileceği" değil, **kodun fiilen çizdiği**
    geçişler.

    ⚠ KÖR NOKTA, YAZILI: yerel değişkenle kurulan gradyanlar
    (`[accent, Color.brandGold]`) çözülemez — `accent` bir isim değil bir
    ifadedir. O listeler yalnız çözülebilen tarafıyla girer; çözülemeyen
    gradyanın ara renkleri KANON DIŞI sayılır. Bu taraf hatası KASITLI:
    aracın şüpheci kalması, sessizce aklamasından iyidir.
    """
    ciftler: set[tuple[str, str]] = set()
    for yol in (KOK / "CryptoHighway").rglob("*.swift"):
        try:
            metin = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if "Color." not in metin:
            continue
        for govde in RENK_LISTESI.findall(metin):
            adlar = []
            for m in TOKEN_ADI.finditer(govde):
                ad = m.group(1) or m.group(2)
                if ad in kanon and ad not in adlar:
                    adlar.append(ad)
            for i, a1 in enumerate(adlar):
                for a2 in adlar[i + 1:]:
                    ciftler.add(tuple(sorted((a1, a2))))
    return sorted(ciftler)


KIMLIK_DESENI = re.compile(r'static let\s+(\w+)\s*=\s*"([0-9A-Fa-f]{6})"')


def kanon_oku() -> dict[str, tuple[int, int, int]]:
    if not KANON_DOSYASI.exists():
        raise ValueError(f"kanon dosyası yok: {KANON_DOSYASI}")
    # M1-B1 (2026-09-21): token'ların bir kısmı artık TEMAYA BAĞLI
    # (`static var X: Color { … TemaYonetici.palet.<rol> }`) ve yukarıdaki iki
    # desen onları göremiyor. Kareler bugünkü derlemenin karesidir; bugünkü
    # tema Pro'dur — ortak çözücü tam olarak o değeri verir.
    # (Tek şekli tanıyan hâl bu nöbeti VAKUM V3b ile durdurmuştu.)
    sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
    from rdl_tokenlari import token_tablosu   # noqa: E402
    kanon: dict[str, tuple[int, int, int]] = {}
    for ad, h in token_tablosu().items():
        kanon[ad.removesuffix("Hex")] = (
            int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
        )
    # Kimlik doktrini renkleri (ayrı, UI'dan bağımsız kaynak). `bushido` →
    # `setBushido`: `Color.swift`teki token adıyla BİREBİR aynı kalsın ki
    # G3'ün `set*` muafiyeti bu ailede de çalışsın.
    if not KIMLIK_DOSYASI.exists():
        raise ValueError(f"kimlik renk kaynağı yok: {KIMLIK_DOSYASI}")
    for ad, h in KIMLIK_DESENI.findall(KIMLIK_DOSYASI.read_text(encoding="utf-8")):
        kanon["set" + ad[:1].upper() + ad[1:]] = (
            int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
        )
    return kanon


# ══ SINIFLANDIRMA — İZDÜŞÜM (aracın düzeltilen matematiği) ════════════════

def izdusum_mesafesi(m, k, z) -> tuple[float, float]:
    """Ölçülen `m` rengin, zemin `z` → token `k` doğru parçasına uzaklığı.

    `α·k + (1−α)·z` ailesi bir doğru parçasıdır; ölçülen renk saydamlıkla
    zemine karışmışsa o parçanın ÜSTÜNDE durur. (mesafe, α) döner.
    """
    # Açık yazım (Blok 505): liste + `sum(genexpr)` yerine üç bileşen elle.
    # İşlem sırası `sum`ınkiyle aynı (soldan sağa) → sonuç bit bit aynı.
    z0, z1, z2 = z
    dk0, dk1, dk2 = k[0] - z0, k[1] - z1, k[2] - z2
    kk = dk0 * dk0 + dk1 * dk1 + dk2 * dk2
    if kk == 0:
        return 1e9, 0.0
    m0, m1, m2 = m
    a = ((m0 - z0) * dk0 + (m1 - z1) * dk1 + (m2 - z2) * dk2) / kk
    a = max(0.0, min(1.0, a))
    d = ((m0 - (z0 + a * dk0)) ** 2 + (m1 - (z1 + a * dk1)) ** 2
         + (m2 - (z2 + a * dk2)) ** 2) ** 0.5
    return d, a


def aile_bul(rgb, kanon, zemin, ciftler) -> tuple[str | None, float, float]:
    """Rengin hangi kanon ailesine ait olduğunu bulur.

    İKİ KABUL YOLU var ve ikincisi ÖLÇÜMLE EKLENDİ (2026-09-13):

      ① zemin → token  : saydamlıkla zemine karışmış bir token'ın tonu
      ② token → token  : İKİ KANON RENGİ ARASINDAKİ GRADYANIN ara rengi

    🔴 ② NEDEN VAR: araç `highwaypass` karesinde üç "kanon dışı" mavi
       sayıyordu (#20B0F0 · #30B0F0 · #40B0F0) ve ben onları *"elle yazılmış
       ham hex"* sanıp düzeltmeye gidiyordum. KAYNAK ÖLÇÜLDÜ:
           gradientColors: [Color.tierPremium, Color.brandBlue]
       İkisi de KANON. Yani o üç renk elle yazılmış değil, iki kanon rengi
       arasındaki geçişin ara adımlarıydı. **Kanonun açıkladığı bir renk
       kanon dışı sayılamaz.**

    ⚠ VE BU MUAFİYET YASAYI ÖLDÜRMEDİ — ölçüldü: kabul yolu eklendikten
      sonra bile `#35E0FF` (SetCompletionHost'ta ELLE yazılmış), `#204050`
      ve `#40C0C0` kanon dışı kalmaya devam ediyor. Sayı düşer ama SIFIRA
      düşmez; düşseydi yasa süs olurdu ve öyle raporlanırdı.

    ⚠ Maliyet kontrollü: çift-token sınavı YALNIZ ①'i geçemeyen renkler için
      koşar (kare başına birkaç yüz renk), her renk için değil.
    """
    en_ad, en_d, en_a = None, 1e9, 0.0
    for ad, k in kanon.items():
        d, a = izdusum_mesafesi(rgb, k, zemin)
        if a < MIN_ALFA:
            continue
        if d < en_d:
            en_ad, en_d, en_a = ad, d, a
    if en_ad is not None and en_d <= IZDUSUM_ESIGI:
        return en_ad, en_d, en_a

    # 🔴 GÖLGE, KANON DIŞI DEĞİLDİR (2026-09-14, ölçek turunda yakalandı).
    #    `MIN_ALFA`nın altında kalan bir eşleşme yukarıda `continue` ile
    #    ATLANIYOR ve renk sonunda "kanon dışı" diye raporlanıyordu — oysa
    #    aracın KENDİ tanımı o bandı "aksan değil GÖLGE" diyor. Yani araç
    #    kendi tanımıyla çelişiyordu: hem "bu bir gölge" hem "bu yabancı bir
    #    renk". `inventory` karesinde `#402020` tam buydu: `brandRed`in
    #    %16 alfayla zemine karışmış hâli.
    #    ⇒ Gölge bandındaki eşleşme AİLEYE yazılmaz ama YABANCI da sayılmaz;
    #      sessizce düşer. Görünmezlik burada doğru cevaptır.
    for ad, k in kanon.items():
        d, a = izdusum_mesafesi(rgb, k, zemin)
        if d <= IZDUSUM_ESIGI and a < MIN_ALFA:
            return "", d, a          # boş ad = GÖLGE, hiçbir kovaya girmez

    # ② token → token gradyan ara rengi — YALNIZ KAYNAĞIN GERÇEKTEN
    #    BİLDİRDİĞİ ÇİFTLER
    for a1, a2 in ciftler:
        # Çiftler HAM token adlarıyla geldi; birleşik kanonda karşılıklarını
        # bul (bir token artık `a|b` adlı bir ailenin üyesi olabilir).
        k1 = next((k for k in kanon if a1 in k.split("|")), None)
        k2 = next((k for k in kanon if a2 in k.split("|")), None)
        if k1 is None or k2 is None or k1 == k2:
            continue
        a1, a2 = k1, k2
        d, t = izdusum_mesafesi(rgb, kanon[a2], kanon[a1])
        # Uçlara çok yakınsa zaten ① yakalardı; ARA olduğunu isteriz.
        if d <= IZDUSUM_ESIGI and 0.05 < t < 0.95:
            return f"{a1}~{a2}", d, t
    return None, en_d, en_a


_AILE_ONBELLEK: dict = {}


def kare_olc(yol: Path, kanon: dict, ciftler: list) -> tuple[dict[str, float], dict[str, float], int]:
    """(aile→pay, kanon-dışı renk→pay, incelenen piksel)"""
    w, h, px = png_oku(yol)
    ust, alt = min(UST_KIRP, h), max(0, h - ALT_KIRP)

    # ⚠ ÖNCE SAY, SONRA SINIFLA (Blok 505): bir karede milyonlarca piksel ama
    #   birkaç bin ayrı renk var; HSV sınavı eskiden HER PİKSELDE koşuyordu
    #   (15 milyon `rgb_to_hsv`). Şimdi her ayrı renk bir kez sınanır, adedi
    #   kadar sayılır. `renkler` ilk görülme sırasını korur → `sayac`/`koyu`
    #   ekleme sırası ve `most_common` eşitlik bozumu eskisiyle aynı.
    renkler: Counter = Counter()
    for y in range(ust, alt):
        taban = y * w * 4
        for o in range(taban, taban + w * 4, 4):
            if px[o + 3] < 200:
                continue
            renkler[px[o:o + 3]] += 1
    incelenen = sum(renkler.values())

    sayac: Counter = Counter()
    koyu: Counter = Counter()
    for uc, n in renkler.items():
        rgb = (uc[0], uc[1], uc[2])
        hh, ss, vv = colorsys.rgb_to_hsv(rgb[0] / 255, rgb[1] / 255, rgb[2] / 255)
        if ss < DOYGUNLUK or vv < PARLAKLIK:
            if vv < 0.25:
                koyu[rgb] += n
            continue
        sayac[rgb] += n
    if incelenen == 0:
        raise ValueError(f"{yol.name}: 0 piksel incelendi — çözüm başarısız (V2)")

    zemin = koyu.most_common(1)[0][0] if koyu else (0, 0, 0)

    aileler: Counter = Counter()
    yabanci: Counter = Counter()
    for rgb, n in sayac.items():
        # Aynı renk + aynı zemin her karede aynı aileye düşer (kanon/çiftler
        # koşu boyunca sabit); kareler arası önbellek 3,7 milyon izdüşümü keser.
        anahtar = (rgb, zemin, id(kanon), id(ciftler))
        if anahtar not in _AILE_ONBELLEK:
            _AILE_ONBELLEK[anahtar] = aile_bul(rgb, kanon, zemin, ciftler)
        ad, _d, _a = _AILE_ONBELLEK[anahtar]
        if ad == "":
            continue                 # GÖLGE — sayılmaz (yukarıdaki gerekçe)
        if ad:
            aileler[ad] += n
        else:
            # kanon dışı renkleri 16'lık kovalarda topla (kenar yumuşatma
            # tek bir "elle boyanmış renk"i yüzlerce tona bölmesin)
            yabanci[(rgb[0] // 16 * 16, rgb[1] // 16 * 16, rgb[2] // 16 * 16)] += n

    a_pay = {ad: n / incelenen for ad, n in aileler.items() if n / incelenen >= PAY_ESIGI}
    y_pay = {
        f"#{r:02X}{g:02X}{b:02X}": n / incelenen
        for (r, g, b), n in yabanci.items()
        if n / incelenen >= PAY_ESIGI
    }
    return a_pay, y_pay, incelenen


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V1 ────────────────────────────────────────────────────────────────
    try:
        kanon = kanon_oku()
    except ValueError as e:
        print(f"🔴 VAKUM V1 — kanon okunamadı: {e}")
        return 1
    if len(kanon) < 20:
        print(f"🔴 VAKUM V1 — kanon şüpheli küçük ({len(kanon)}); desen çürümüş olabilir")
        return 1
    ciftler = gradyan_ciftleri(kanon)
    ham_token = len(kanon)
    kanon = ayirt_edilemezleri_birlestir(kanon)

    # ── V3 — çıpa İKİ YÖNLÜ sınanır ───────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa kare yok: {CIPA}")
        return 1
    try:
        c_aile, c_yabanci, _ = kare_olc(CIPA, kanon, ciftler)
    except ValueError as e:
        print(f"🔴 VAKUM V3 — çıpa çözülemedi: {e}")
        return 1
    if not c_yabanci:
        print("🔴 VAKUM V3a — ÇIPADAKİ KANON DIŞI MACENTA GÖRÜLMEDİ. Araç kör.")
        return 1
    # ⚠ ÜYELİK kontrolü, tam-ad DEĞİL: aile adı artık birleşik olabilir
    #   (`brandCyan|statusOk`). Tam-ad araması bu birleşmeden sonra V3b'yi
    #   sahte kırmızıya düşürdü ve vakum kapısı ARACI DURDURDU — doğru
    #   davranış: kendi ölçüsünden şüphe eden araç koşmaz.
    if not any("brandCyan" in a.split("|") for a in c_aile):
        print("🔴 VAKUM V3b — ÇIPADAKİ KANON İÇİ TURKUAZ TANINMADI. "
              "Araç kanonu da göremiyorsa 'kanon dışı' sayımı anlamsızdır.")
        return 1

    # ── V3c — gradyan yolu (②) canlı karelerden BAĞIMSIZ sınanır ─────────
    if not GRADYAN_CIPA.exists():
        print(f"🔴 VAKUM V3c — gradyan çıpası yok: {GRADYAN_CIPA}")
        return 1
    try:
        g_aile, g_yabanci, _ = kare_olc(GRADYAN_CIPA, kanon, ciftler)
    except ValueError as e:
        print(f"🔴 VAKUM V3c — gradyan çıpası çözülemedi: {e}")
        return 1
    # Üyelik: aile `a|b~c|d` biçiminde olabilir — iki ucu da üyelerde ara.
    def _uclar(aile: str) -> set[str]:
        return {u for yan in aile.split("~") for u in yan.split("|")}
    tanindi = any("~" in a and set(GRADYAN_UCLARI) <= _uclar(a) for a in g_aile)
    if g_yabanci or not tanindi:
        print(f"🔴 VAKUM V3c — ÇIPADAKİ BİLDİRİLMİŞ GRADYAN "
              f"({GRADYAN_UCLARI[0]}→{GRADYAN_UCLARI[1]}) TANINMADI "
              f"(kanon dışı {len(g_yabanci)} ton · gradyan çifti {len(ciftler)}). "
              "Gradyan çiftleri okunmuyor ya da çıpa bayat "
              "(yeniden üret: kare_uyumu_mutasyon.py --gradyan-cipasi).")
        return 1

    kareler = sorted(p for p in KARE_DIZINI.glob("*.png"))
    if not kareler:
        # ⓘ M1-B5 PENCERESİ KAPANDI (2026-10-02, IOS-1005 · DURUM AÇIK
        #   İSTİSNALAR #3): taze klonda kare yokken bu dal tarihli bir
        #   muafiyetle 0 dönüyordu (Reader hükmü 2026-09-21; son gün
        #   2026-10-05, ertesi gün 🔴). Kapanma koşulu (a) gerçekleşti:
        #   42 oturumlu `-uiProbe` karesi depoda (`4dd427c6`, `.gitignore`
        #   istisnası `7df2da81`) — taze klon da kareyle doğar. Vakum
        #   tabanının emsaliyle (`b59bb2cb`) tarihli dal söküldü: kare yoksa
        #   HER GÜN kırmızı. Mutasyon `kare_uyumu_mutasyon.py` `kareler-yok`.
        print(f"🔴 VAKUM — {KARE_DIZINI} altında kare yok; ölçüm YAPILMADI")
        print("   Kareler depoda yaşar (`karne/probe/*.png`); `-uiProbe` koşusuyla "
              "yeniden üretilir (scripts/sim-probe.sh).")
        return 1

    tablo: dict[str, tuple[dict, dict]] = {}
    for kare in kareler:
        try:
            a, y, _ = kare_olc(kare, kanon, ciftler)
        except ValueError as e:
            print(f"🔴 ÇÖZÜLEMEYEN KARE: {e}")
            return 1
        tablo[kare.stem] = (a, y)

    yayilim: Counter = Counter()
    for a, _ in tablo.values():
        for ad in a:
            yayilim[ad] += 1

    ihlaller: list[tuple[str, str, str]] = []
    for ad in sorted(tablo):
        aileler, yabanci = tablo[ad]
        # G1 sayımında gradyan ara-ailesi (`a~b`) AYRI bir renk sayılmaz:
        # o iki token'ın geçişidir, üçüncü bir renk değil. Uçlarına indirilir
        # ve birleşim sayılır — yoksa bildirilmiş tek bir gradyan, ekranı
        # "üç renkli" gösterirdi (ölçüm artefaktı, 2026-09-13).
        tekil: set[str] = set()
        for aile in aileler:
            tekil.update(aile.split("~")) if "~" in aile else tekil.add(aile)
        if len(tekil) > TAVAN_AKSAN:
            ihlaller.append(
                (ad, "G1", f"{len(tekil)} renk ailesi (tavan {TAVAN_AKSAN}): "
                           + ", ".join(sorted(tekil)))
            )
        for renk, pay in sorted(yabanci.items(), key=lambda kv: -kv[1]):
            ihlaller.append((ad, "G2", f"{renk} kanon dışı (%{pay*100:.2f})"))
        for aile in aileler:
            # Varlık-kapsamlı token (coin*/tier*) nadir olmak ZORUNDADIR.
            # ANLAM-KAPSAMLI TOKENLER nadir olmak ZORUNDADIR — muafiyet
            # popülerliğe değil TİPE bakar:
            #   coin*   bir paraya      · tier*   bir kademeye
            #   set*    bir kimliğe     · status* bir DURUMA bağlıdır
            # `kervanAltini` gibi ADLANDIRILMIŞ MARKA aksanları bu sınıfta
            # DEĞİLDİR ve muaf olmaz: onların nadirliği bir anlam değil bir
            # ayrışma işaretidir (2026-09-13: tam da öyle çıktı).
            # ⚠ ÜYELERE bakılır, birleşik adın ÖNEKİNE değil: `pulseEmber|
            #   tierAncient` ailesi `tierAncient` içerir ve o anlam-kapsamlı
            #   bir tokendir. Önek kontrolü birleşmeden sonra sahte bir G3
            #   doğurdu (`inventory`de "yalnız 1 karede") — ölçüm yakaladı.
            uyeler = aile.split("|")
            if any(u.startswith(("coin", "tier", "set", "status")) for u in uyeler) \
               or "~" in aile:
                continue
            if yayilim[aile] <= KOMSU:
                ihlaller.append(
                    (ad, "G3", f".{aile} yalnız {yayilim[aile]} karede — ekranı koparıyor")
                )

    if rapor:
        print(f"ⓘ KANON {len(kanon)} token · {len(tablo)} kare")
        print(f"ⓘ ÇIPA: kanon dışı {len(c_yabanci)} görüldü ✓ · kanon içi brandCyan tanındı ✓ · "
              f"gradyan {GRADYAN_UCLARI[0]}→{GRADYAN_UCLARI[1]} tanındı ✓ ({len(ciftler)} çift)\n")
        for ad in sorted(tablo):
            aileler, yabanci = tablo[ad]
            isaret = "🔴" if (len(aileler) > TAVAN_AKSAN or yabanci) else "  "
            print(f"{isaret} {ad:<22} {len(aileler)} aile" + (f" · {len(yabanci)} kanon dışı" if yabanci else ""))
            for aile, pay in sorted(aileler.items(), key=lambda kv: -kv[1]):
                print(f"      .{aile:<20} %{pay*100:5.2f}   [{yayilim[aile]} karede]")
            for renk, pay in sorted(yabanci.items(), key=lambda kv: -kv[1]):
                print(f"      🔴 {renk:<20} %{pay*100:5.2f}   KANON DIŞI")
        print()

    taban = 0
    if TABAN_DOSYASI.exists():
        taban = int(TABAN_DOSYASI.read_text(encoding="utf-8").strip() or 0)

    g1 = sum(1 for _, y, _ in ihlaller if y == "G1")
    g2 = sum(1 for _, y, _ in ihlaller if y == "G2")
    g3 = sum(1 for _, y, _ in ihlaller if y == "G3")
    birlesenler = [a for a in kanon if "|" in a]
    print(f"ⓘ ÇÖZÜNÜRLÜK: {ham_token} kanon token → {len(kanon)} AYIRT EDİLEBİLİR aile")
    if birlesenler:
        print("   ⚠ Bu araç şu tokenleri BİRBİRİNDEN AYIRAMAZ (kanonda "
              f"eşikten yakınlar) ve tek ad altında raporlar:")
        for a in sorted(birlesenler):
            print(f"     · {a}")
    print(f"ⓘ KARE UYUMU: {len(tablo)} kare · {len(ihlaller)} ihlal "
          f"(G1 {g1} · G2 {g2} · G3 {g3}) · taban {taban}")
    print("   ⚠ G1'İN BİLİNEN SINIRI: tavan, 'karmaşık ekran' ile 'işi gereği")
    print("     çok kademeli ekran'ı AYIRT ETMEZ. `inventory` altı aile taşıyor")
    print("     ama dördü KADEME rengi (Ancient/Ultimate/Primal/kimlik) ve o")
    print("     ekranın İŞİ kademeleri göstermek. Kalan G1 bayrakları bu yüzden")
    print("     birer SORU'dur, birer hüküm değil — her biri tek tek okunur.")
    print("   ⚠ BU ARAÇ YALNIZ RENK PALETİNİ ÖLÇER. Hizalama, tipografi, kap")
    print("     dili, kenar kırpılması ve RENGİN ANLAMI (aynı token hem para")
    print("     hem eylem olabilir) AYRI aletler ister ve HENÜZ YOKTUR.")
    print("     Bu yeşil 'ekran uyumlu' demek DEĞİLDİR.")
    if ihlaller and not rapor:
        for ad, yasa, ne in ihlaller[:15]:
            print(f"   {yasa} · {ad}: {ne}")
        if len(ihlaller) > 15:
            print(f"   … +{len(ihlaller) - 15} ihlal daha (--rapor ile tamamı)")

    if len(ihlaller) > taban:
        print(f"🔴 MANDAL KIRILDI: {len(ihlaller)} > taban {taban}")
        return 1
    if len(ihlaller) < taban:
        print(f"🟢 MANDAL SIKILABİLİR: {len(ihlaller)} < taban {taban} — tabanı düşür")
    return 0


sys.exit(main())
