#!/usr/bin/env python3
"""SİLME ONAYI NE GİDECEĞİNİ SAYAR — ve "bilmiyorum" ile "sıfır"u AYIRIR.

═══ KAPATILAN KUSUR (PK-guvenlik-12) ═══════════════════════════════════════
Hesap silme onayı yalnız şunu diyordu: *"Bu işlem geri alınamaz."* NE'nin geri
alınamayacağını SÖYLEMİYORDU. Oyuncu, hiç GÖRMEDİĞİ şeyleri kaybetmeye onay
veriyordu. Kazanım bir MÜLKİYET KANITIDIR ([[user_zorluk_gece_bekcisi]]) ve
sayılmadan silinmesi sessiz kayıptır.

═══ VE ASIL TEHLİKE SAYIMIN KENDİSİNDE ═════════════════════════════════════
Envanter HENÜZ ÇEKİLMEDİYSE `userItems` BOŞTUR. O anda "0 eşya" yazmak yalnız
yanlış değil, oyuncuyu silmeye CESARETLENDİREN bir yalandır — "zaten hiçbir
şeyim yok" diye onaylar ve dolu bir hesabı siler.
⇒ KURAL: sayım YOKSA SATIR HİÇ BASILMAZ. "Bilmiyorum" ile "sıfır" aynı şey
  değildir ([[feedback_dolu_alan_dogru_deger_degil]]).

Bu nöbet o kuralı METİNDE değil YAPIDA arar:
  K1 sayım yardımcısı VAR ve onay metnine BAĞLI (yazılmış ama bağlanmamış
     olması, bu depoda kendi başına bir kusur ailesidir)
  K2 BOŞ ENVANTER KAPISI var — `isEmpty` erken çıkışı
  K3 kapı SAYIMDAN ÖNCE gelir (sonra gelirse 0 basılır ve kapı süs olur)
  K4 üç dize anahtarı İKİ tabloda birden var (lock-step)

MUTASYON KANITI: `--kendini-sina` bilinen-kötü dört gövdeyi üretir ve
DÖRDÜNÜN DE yakalandığını gösterir; bilinen-iyi gövdede SUSAR.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent.parent
EKRAN = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/AccountInfo.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
ANAHTARLAR = ["account.delete.loss.title",
              "account.delete.loss.gold",
              "account.delete.loss.items"]

YARDIMCI = re.compile(r"private var kaybolacakSatiri: String \{")
BAGLI = re.compile(r"\+\s*kaybolacakSatiri")
BOS_KAPISI = re.compile(r"if\s+userVM\.userItems\.isEmpty\s*\{\s*return\s*\"\"\s*\}")


def govde_denetle(govde: str):
    """→ kusur listesi (boş = temiz). Yorumlar AYIKLANIR: yorum kodu taklit eder."""
    kod = re.sub(r"//.*", "", govde)
    kusur = []
    if not YARDIMCI.search(kod):
        kusur.append("K1a: `kaybolacakSatiri` sayım yardımcısı YOK")
    if not BAGLI.search(kod):
        kusur.append("K1b: sayım yazılmış ama ONAY METNİNE BAĞLANMAMIŞ")
    m_bos = BOS_KAPISI.search(kod)
    if not m_bos:
        kusur.append("K2: BOŞ ENVANTER kapısı YOK — çekilmemiş envanter '0' basar")
    else:
        # K3 — kapı, sayıyı ÜRETEN satırlardan ÖNCE mi?
        m_say = re.search(r"parcalar\.append", kod)
        if m_say and m_bos.start() > m_say.start():
            kusur.append("K3: boş kapısı SAYIMDAN SONRA — '0' zaten basılmış olur")
    return kusur


def main() -> int:
    if "--kendini-sina" in sys.argv:
        IYI = (
            'private var kaybolacakSatiri: String {\n'
            '  if userVM.userItems.isEmpty { return "" }\n'
            '  parcalar.append(x)\n}\n'
            '+ kaybolacakSatiri\n'
        )
        KOTU = {
            "yardımcı yok": '+ kaybolacakSatiri\n',
            "bağlanmamış": ('private var kaybolacakSatiri: String {\n'
                            '  if userVM.userItems.isEmpty { return "" }\n'
                            '  parcalar.append(x)\n}\n'),
            "boş kapısı yok": ('private var kaybolacakSatiri: String {\n'
                               '  parcalar.append(x)\n}\n+ kaybolacakSatiri\n'),
            "kapı sonra": ('private var kaybolacakSatiri: String {\n'
                           '  parcalar.append(x)\n'
                           '  if userVM.userItems.isEmpty { return "" }\n}\n'
                           '+ kaybolacakSatiri\n'),
            "yalnız YORUMDA": ('// private var kaybolacakSatiri: String {\n'
                               '// if userVM.userItems.isEmpty { return "" }\n'
                               '// + kaybolacakSatiri\n'),
        }
        hata = 0
        if govde_denetle(IYI):
            print(f"🔴 ÖZ-SINAV: bilinen-İYİ gövde kusurlu sayıldı → {govde_denetle(IYI)}")
            hata = 1
        for ad, g in KOTU.items():
            if not govde_denetle(g):
                print(f"🔴 ÖZ-SINAV: bilinen-KÖTÜ ({ad}) YAKALANMADI")
                hata = 1
        print("✅ ÖZ-SINAV: 1 iyi + 5 kötü gövde doğru sınıflandı" if not hata else "")
        return hata

    if not EKRAN.exists():
        print(f"🔴 VAKUM: ekran dosyası YOK ({EKRAN}) — nöbet KOŞMADI")
        return 1
    govde = EKRAN.read_text(encoding="utf-8")
    if len(govde) < 5000:
        print(f"🔴 VAKUM: ekran {len(govde)} bayt — okuma kırık")
        return 1

    kusur = govde_denetle(govde)

    for lang, yol in TABLOLAR.items():
        if not yol.exists():
            kusur.append(f"K4: {lang} tablosu YOK")
            continue
        t = yol.read_text(encoding="utf-8")
        for a in ANAHTARLAR:
            if f'"{a}"' not in t:
                kusur.append(f"K4: `{a}` {lang} tablosunda YOK (lock-step kırık)")

    if kusur:
        print(f"🔴 SİLME SAYIMI — {len(kusur)} KUSUR")
        for k in kusur:
            print(f"   · {k}")
        return 1
    print("✅ SİLME SAYIMI: onay ne gideceğini SAYIYOR · boş envanter '0' BASMIYOR "
          f"· {len(ANAHTARLAR)} anahtar iki tabloda")
    return 0


if __name__ == "__main__":
    sys.exit(main())
