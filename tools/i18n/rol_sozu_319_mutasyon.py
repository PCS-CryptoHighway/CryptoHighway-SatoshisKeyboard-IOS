#!/usr/bin/env python3
"""rol_sozu_319_guard MUTASYON SINAVI (iOS Blok 319, KARAR 110 L1).

Her bilinçli bozma 🔴, kontroller ✅. iOS dosyaları bayt bayt geri yazılır;
Server dosyaları ASLA yazılmaz: iki Server kaynağı geçici bir kopyaya alınır
ve nöbet o kopyaya `CHW_SERVER` ile bakar (kaynak kök `SK_SUNUCU_WORKTREE`).
Kullanım: SK_SUNUCU_WORKTREE=Server-kunye-ucu-313 python3 tools/i18n/rol_sozu_319_mutasyon.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys
import tempfile

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

NOBET = KOK / "tools" / "i18n" / "rol_sozu_319_guard.py"
DEFTER = KOK / "tools" / "i18n" / "karar110_onaysiz_tr.txt"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_BARE = LOC / "tr.lproj" / "BareChain.strings"
TR_HUNT_DICT = LOC / "tr.lproj" / "Hunt.stringsdict"
ANTE = KOK / "ContentPacks" / "anteroom" / "Anteroom.tr.strings.pending"
SEFER_PENDING = KOK / "ContentPacks" / "sefer" / "Sefer.tr.strings.pending"
COACH = KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
TOS = KOK / "CryptoHighway" / "NewComponents" / "Sheets" / "TermsOfUseSheet.swift"
DISCLAIMER = KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"
SURE = KOK / "CryptoHighway" / "Extensions&Enums" / "SureBirimi.swift"
RT = KOK / "CryptoHighway" / "Service" / "RealTime" / "RealTimeService.swift"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
SIDE_MENU = KOK / "CryptoHighway" / "Components" / "MainTab" / "SideMenuView.swift"
OPEN_M = KOK / "CryptoHighway" / "Components" / "Silkroad" / "OpenMerchant.swift"
COIN_DETAY = KOK / "CryptoHighway" / "View" / "Main" / "Pro" / "CoinDetailView.swift"
TRADE_EKRANI = KOK / "CryptoHighway" / "View" / "Main" / "Profile" / "ProfileSubViews" / "Trade.swift"
KAYIT_JSON = KOK / "ContentPacks" / "kayit-salonu" / "kayit-salonu-icerik.json"
SRV_DOSYALAR = ("src/content/gun-defteri/gun-defteri.icerik.ts", "src/content/ciplak-zincir/ciplak-zincir.yuzey.ts",
                "prisma/schema.prisma", "src/content/sk/i18n/tr/cekmece.json", "src/content/sk/i18n/tr/bolum.json",
                "src/content/sk/info/lfa.icerik.json", "src/content/sk/info-tr/lfa.icerik.tr.json")
GUN_TS, CIPLAK_TS, SCHEMA, CEKMECE_JSON, BOLUM_JSON, LFA_BILGI_EN, LFA_BILGI_TR = SRV_DOSYALAR
LFK_EN_T = LOC / "en.lproj" / "SKLfk.strings"
# Blok 390 (bakım): kapanmış Server-aynası istisnalarının çapaları iOS yüzeyine taşındı.
TR_GUN = LOC / "tr.lproj" / "DayLedger.strings"
LFA_BILGI_IOS = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik" / "lfa.icerik.json"
LFK_TR_T = LOC / "tr.lproj" / "SKLfk.strings"
SKM4 = KOK / "CryptoHighway" / "SK" / "Bilesen" / "SKM4Metin.swift"
EN_DICT = LOC / "en.lproj" / "Localizable.stringsdict"
IOS_BILGI_EN = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik" / "lfa.icerik.json"

# Onay 49 sonrası defter çapası (onay 49 yorumunun son satırı).
O49 = "# DUZELT47'nin Server şema okuması (@default(BARBELL)) olgu nöbeti olarak kalır.\n"
# (ad, hedef, eski, yeni, beklenen kırmızı). hedef: Path (iOS) ya da "srv:<göreli>".
MUTASYON = [
    ("M1 çapalı düşüş satırı «Drop»a döner (B1 + K1)", TR,
     '"lfa.card.wiifm" = "Zincir vur. Düşüş kazan.";', '"lfa.card.wiifm" = "Zincir vur. Drop kazan.";', True),
    ("M2 defter dışı satıra kesmesiz «droplarından» (B1)", TR,
     '"forge.empty.items.how" = "Omegatsu düşüşlerinden', '"forge.empty.items.how" = "Omegatsu droplarından', True),
    ("M3 büyük harf etiket «DROP» (B1)", TR,
     '"streak.tut.sec.drop" = "DÜŞÜŞ ÇARPANI";', '"streak.tut.sec.drop" = "DROP ÇARPANI";', True),
    ("M4 ContentPacks TR bekleyen tablo «drop» (B1)", ANTE,
     "ilk düşüş envanterine", "ilk drop envanterine", True),
    ("M5 ContentPacks JSON TR alanı «DROP» (B1)", KAYIT_JSON,
     '"etiket_TR": "DÜŞEN"', '"etiket_TR": "DROP"', True),
    ("M6 TR stringsdict değeri «drop'lar» (B1)", TR_HUNT_DICT,
     "<string>eşya sıralarına %d basamak</string>", "<string>drop'lar sıralarına %d basamak</string>", True),
    ("M7 gate çapası «geçidi»ne döner (A1 + A2)", TR,
     '"Misafir kapısı mühürlü.', '"Misafir geçidi mühürlü.', True),
    ("M8 çapasız gate satırı «geçidi» (A2)", TR,
     '"event.err.title" = "Arena kapısı açılmadı";', '"event.err.title" = "Arena geçidi açılmadı";', True),
    ("M9 çapasız gate satırı «kilit» (A2)", TR,
     "bu kapı artık arkanda", "bu kilit artık arkanda", True),
    ("M10 «kontrolden» gate çapasına döner (A1 + A2)", TR,
     '"forge.rfm.exempt" = "Refine Master kendi kapısından muaftır.";',
     '"forge.rfm.exempt" = "Refine Master bu kontrolden muaftır";', True),
    ("M11 PnL çapası «Gerçekleşmiş»e döner (C1)", TR,
     '"pnl.realized" = "Sonuçlanmış PnL";', '"pnl.realized" = "Gerçekleşmiş PnL";', True),
    ("M12 çapasız satıra «Gerçekleşmemiş PNL» (C1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Gerçekleşmemiş PNL\'i";', True),
    ("M13 TR'de EN «Unrealized PNL» döner (C1)", TR,
     '"Unrealized PNL" = "Açık PNL";', '"Unrealized PNL" = "Unrealized PNL";', True),
    ("M14 «son bilinen» döner (D1)", TR,
     "son görülen fiyat gösteriliyor", "son bilinen fiyat gösteriliyor", True),
    ("M15 EN çapası «dojo»ya döner (F1)", EN,
     '"dojo.return.cta" = "Return to the dōjō";', '"dojo.return.cta" = "Return to the dojo";', True),
    ("M16 çapasız EN satırı «dojo» (F1)", EN,
     "(dōjō warp emblem", "(dojo warp emblem", True),
    ("M17 TR kesmesiz ek «Dōjōda» döner (F1)", TR,
     "\"Dōjō'da kalmak için", "\"Dōjōda kalmak için", True),
    ("M18 çapasız TR satırı kesmesiz «Dōjōya» (F1)", TR,
     "\"handoff.provisions.body\" = \"Dōjō'ya dön\";", "\"handoff.provisions.body\" = \"Dōjōya dön\";", True),
    # Onay 43 sonrası (defter 0 veri satırı; onaylı ONAY39 62 + ONAY43 3): boş-defter çapası (son yorum satırı).
    ("M19 bayat satır deftere girer (K1)", DEFTER,
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\n",
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tevent.err.title\tArena kapısı açılmadı!\n", True),
    ("M20 onaylı (onay 39) çapa satırı deftere döner (K1 ters kural)", DEFTER,
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\n",
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\nCryptoHighway/Localization/tr.lproj/Localizable.strings"
     "\tforge.rfm.exempt\tRefine Master kendi kapısından muaftır.\n", True),
    ("M24 onaylı (onay 43) satır deftere döner (K1 ters kural)", DEFTER,
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\n",
     "# The market is not open… · empty.wallet.items.body) → silindi. Defter 0 satır; nöbette ONAY43 (ters kural).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tempty.wallet.items.body\tDüşüş kazanmak için LFA oyna — nadir kombo, nadir eşya.\n", True),
    ("M25 onaylı (onay 43) tablo değeri §A metninden döner (K1)", TR,
     "nadir kombo, nadir eşya.\";", "nadir kombo, nadir item.\";", True),
    # D-3 — run = koşu (RN bayt bayt) + defter
    ("M26 capReached «Turların»a döner (K1 D-3 + bayat defter)", TR,
     "doldu. Koşuların sayılmaya", "doldu. Turların sayılmaya", True),
    ("M27 capReached (onay 44 onaylı) deftere döner (K1 ters kural)", DEFTER,
     "# sonraki okuma (onay 46).\n",
     "# sonraki okuma (onay 46).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\thighway.earn.capReached\t"
     "Sönük satırların bugünkü HXP kotası doldu. Koşuların sayılmaya devam ediyor — skor, Sanal $ ve düşüş etkilenmiyor. HXP yarın yenilenir.\n",
     True),
    # iOS Blok 333 — E1 eşya (KARAR 94) · G1 TP/SL (KARAR 58 c)
    ("M28 TR değeri yine «Item'lar» (E1)", TR,
     '"purchase.subs.wiifm" = "Eşyalar senin, günler değil.";',
     '"purchase.subs.wiifm" = "Item\'lar senin, günler değil.";', True),
    ("M29 büyük harf «ITEM'I» (E1)", TR,
     '"pair.owned.buyFirst" = "İLK EŞYAYI AL";', '"pair.owned.buyFirst" = "İLK ITEM\'I AL";', True),
    ("M30 ContentPacks TR bekleyen tablo «item» (E1)", ANTE,
     "ilk düşüş envanterine", "ilk item envanterine", True),
    ("M31 «Take Profit» TR'ye döner (G1 + çapa)", TR,
     '"Take Profit" = "Kâr Al";', '"Take Profit" = "Take Profit";', True),
    ("M32 çapasız TR satırına «stop-loss» (G1)", TR,
     '"purchase.subs.wiifm" = "Eşyalar senin, günler değil.";',
     '"purchase.subs.wiifm" = "Eşyalar senin, stop-loss değil.";', True),
    ("C7 dünya adı «Item Terminal» başka satırda serbest (KARAR 94)", TR,
     '"trade.priceInfo.diff" = "Son Fiyata Fark";', '"trade.priceInfo.diff" = "Item Terminal Fiyatına Fark";', False),
    ("C8 EN değerinde «items» serbest", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops items";', False),
    # iOS Blok 336 — H1 gerçekleş
    ("M33 realize rolünde yeni «Gerçekleştir» (H1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugün gerçekleştirilen PNL";', True),
    ("M34 adlı istisna (fill) düzelir → bayat (H1)", TR,
     "Alımlar piyasa fiyatından gerçekleşir.", "Alımlar piyasa fiyatından dolar.", True),
    ("M35 realize satırı «Tümünü Gerçekleştir»e döner (H1)", TR,
     '"sk.pro.tus.realizeAll" = "Tümünü Kapat";', '"sk.pro.tus.realizeAll" = "Tümünü Gerçekleştir";', True),
    # Onay 44 — ONAY44 ters kural · DÜZELT44 çapası · E2 · T2
    ("M37 onaylı (onay 44) satır deftere döner (K1 ters kural)", DEFTER,
     "# sonraki okuma (onay 46).\n",
     "# sonraki okuma (onay 46).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tforge.selectItem\tReforge için bir eşya seç\n",
     True),
    ("M38 onaylı (onay 46) satır «Equipment»e döner (E2 + ONAY46)", TR,
     "Reforge'a hazır 1 taban teçhizat", "Reforge'a hazır 1 Equipment teçhizat", True),  # Blok 395: KARAR 120 b baytı
    ("M39 onaylı (onay 46) satır «ticaret»e döner (T2 + ONAY46)", TR,
     "Pro işlem üstünlüğünü", "Pro ticaret üstünlüğünü", True),
    # Onay 46 — 9 satır ONAY → ONAY46 ters kural (deftere dönerse ya da değer saparsa 🔴)
    ("M40 onaylı (onay 46) satır deftere döner (K1 ters kural)", DEFTER,
     "# sonraki okuma (onay 46).\n",
     "# sonraki okuma (onay 46).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\trank.empty.reason.market\t"
     "İşlem sıralaması, oyuncular pozisyon kapattıkça güncellenir.\n", True),
    ("M42 onaylı (onay 46) Sefer.strings satırı deftere döner (K1 ters kural, tablo yolu)", DEFTER,
     "# sonraki okuma (onay 46).\n",
     "# sonraki okuma (onay 46).\nCryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.empty\t"
     "Sefere yollayacak teçhizat yok. Yol yalnız kazandığını alır: LFA'da düşen ya da tablonun ödediği teçhizat.\n",
     True),
    ("M43 onaylı (onay 46) değer başka kurala değmeden sapar (yalnız ONAY46)", TR,
     '"rank.empty.reason.market" = "İşlem sıralaması, oyuncular',
     '"rank.empty.reason.market" = "İşlem sırası, oyuncular', True),
    ("M44 onaylı (onay 46) ContentPacks bekleyen sefer.empty kıvrık kesmeye döner (ONAY46)", SEFER_PENDING,
     "LFA'da düşen", "LFA\u2019da düşen", True),
    ("M41 çapasız TR satırına «Trading» (T2)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugünün Trading PNL\'i";', True),
    ("C9 pasif hasat (harvest.passive.*) «topla» serbest — HV yalnız market harvest rolü", TR,
     '"harvest.passive.p1xEarned" = "$ Kazanıldı";', '"harvest.passive.p1xEarned" = "$ Toplandı";', False),
    # iOS Blok 339 — R1 «realiz» (onay 46 §B b · KARAR 104 c) · DUZELT46 çapası
    ("M45 terminal.realizeAll «Realize Et»e döner (R1 + DUZELT46 + bayat defter)", TR,
     '"terminal.realizeAll" = "Tüm Pozisyonları Kapat";',
     '"terminal.realizeAll" = "Tüm Pozisyonları Realize Et";', True),
    ("M46 çapasız TR satırına Türkçe büyük harfli «REALİZE» (R1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugünün REALİZE PNL\'i";', True),
    ("M47 harvest düğmesi «Realize ediliyor...»ya döner (R1 + HV + çapa 113; istisna 342'de silindi)", TR,
     '"market.harvest.cta.busy" = "Hasat ediliyor…";', '"market.harvest.cta.busy" = "Realize ediliyor...";', True),
    ("M48 kardeş wallet.realizeAll kayar → aynı EN iki TR (DUZELT46 kardeş)", TR,
     '"wallet.realizeAll" = "Tüm Pozisyonları Kapat";', '"wallet.realizeAll" = "Bütün Pozisyonları Kapat";', True),
    ("M49 onaylı (onay 47) terminal.realizeAll deftere döner (K1 ters kural)", DEFTER,
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n",
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n" + "CryptoHighway/Localization/tr.lproj/Localizable.strings\tterminal.realizeAll\tTüm Pozisyonları Kapat\n", True),
    ("C10 EN değerinde «Realize» serbest", EN,
     '"Drops" = "Drops";', '"Drops" = "Realize Drops";', False),
    # iOS Blok 339 — S1 Swift literal TR (onay 46 D-3) · SWIFT_339 çapası
    ("M50 coachmark terminal.pair «item … takas»a döner (S1·E1 + S1·TK + SWIFT_339)", COACH,
     '"Hangi oyun içi eşya çiftini alıp satacağını seçmek için buraya dokun."',
     '"Hangi oyun item çiftini takas edeceğini seçmek için buraya dokun."', True),
    ("M51 ASCII-only başlık «Drop Bonusu»na döner (S1·B1 sözlük yolu + SWIFT_339)", COACH,
     '"streak.drop": ("Düşüş Artışı",', '"streak.drop": ("Drop Bonusu",', True),
    ("M52 çapasız ASCII-only coachmark başlığına «Trading» (yalnız S1·T2, sözlük yolu)", COACH,
     '"secondtap.pro": ("Pro, Bir Daha",', '"secondtap.pro": ("Pro Trading, Bir Daha",', True),
    ("M53 çapasız coachmark gövdesine «item'ların» (yalnız S1·E1)", COACH,
     '"Tüm eşyaların ve kuşanılı teçhizatın burada."', '"Tüm item\'ların ve kuşanılı teçhizatın burada."', True),
    ("M54 çapasız coachmark gövdesine «takas» (yalnız S1·TK)", COACH,
     "arasında geçiş için kartın", "arasında takas için kartın", True),
    ("M55 coachmark pro.action «Gerçekleştir» (S1·H1 + SWIFT_339)", COACH,
     '"pro.action": ("Action — Kapat",', '"pro.action": ("Action — Gerçekleştir",', True),
    ("M56 coachmark gövdesine «(realize)» döner (S1·R1 + SWIFT_339)", COACH,
     "güncel fiyattan kapatır.\"", "güncel fiyattan kapatır (realize).\"", True),
    ("M57 isTR üçlüsünün ASCII-only TR koluna «Item» (S1·E1 üçlü yolu)", COACH,
     'Text(isTR ? "Atla" : "Skip")', 'Text(isTR ? "Item Atla" : "Skip")', True),
    ("M58 `== .tr ?` ASCII-only TR koluna «trading» (S1·T2 üçlü yolu)", SURE,
     'dil == .tr ? "\\(n) sa" : "\\(n)h"', 'dil == .tr ? "\\(n) sa trading" : "\\(n)h"', True),
    # Blok 480: Şartlar gövdesi Server TERMS_TR'ye eşitlendi → hukuki çapalar Server baytına taşındı.
    ("M59 hukuki H1 istisnasının alıntısı kaybolur → bayat (S1)", TOS,
     "sonuçlanma tamamen Uygulama içinde gerçekleşir", "sonuçlanma tamamen Uygulama içinde yer alır", True),
    # iOS Blok 477: Server 476 hukuki sözü aynada; istisna yok → «ticaret»/«Trading»e dönüş 🔴.
    ("M167 17+ satırı «sanal parayla ticaret»e döner (S1·T2, istisna yok)", TOS,
     "sanal parayla işlem ve kumar", "sanal parayla ticaret ve kumar", True),
    ("M168 §8 «(Real World Trading)»a döner (S1·T2/TD, istisna yok)", TOS,
     "takas etmeye çalışmak (gerçek dünya işlemi);", "takas etmeye çalışmak (Real World Trading);", True),
    ("M169 feragat «Gerçek ticaret»e döner (S1·T2, istisna yok)", DISCLAIMER,
     "Gerçek işlem, transfer, saklama", "Gerçek ticaret, transfer, saklama", True),
    ("M170 feragat «gerçek dünya ticaret sonucu»na döner (S1·T2, istisna yok)", DISCLAIMER,
     "gerçek dünya işlem sonucu", "gerçek dünya ticaret sonucu", True),
    ("M60 onaylı (onay 47) koçmark satırı deftere döner (K1 ters kural)", DEFTER,
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n",
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n" + "CryptoHighway/Components/Tutorial/CoachmarkEngine.swift\tCoachmarkText.tr[terminal.items].title\tİşlemin\n", True),
    # Onay 47 — DUZELT47 wallet.barbell (Barbell yeni oyuncuda AÇIK) · KARAR 113 satırları ONAY47
    ("M81 wallet.barbell TR «Varsayılan kapalı.»ya döner (DÜZELT47 + bayat defter)", COACH,
     '"Oyun içi Pro işlemi açmak için Barbell\'i aç."', '"Oyun içi Pro işlemi açmak için Barbell\'i aç. Varsayılan kapalı."', True),
    ("M82 EN koçmark \"Off by default.\"a döner (yalnız DÜZELT47 EN)", COACH,
     'body: "Toggle Barbell to enable in-game Pro trading.",', 'body: "Toggle Barbell to enable in-game Pro trading. Off by default.",', True),
    ("M83 onaylı (onay 47) stringsdict hasat satırı deftere döner (K1 ters kural)", DEFTER,
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n",
     "# bekliyor (DUZELT47), sonraki okuma. EN \"Off by default.\" orkestra hükmüyle düştü (TR değil, deftere girmez).\n" + "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tmarket.harvest.confirm/p/other\t"
     "%1$@ pozisyon hasat edilecek, kâr %2$@. Ücret: %3$@ GOLD. Devam edilsin mi?\n", True),
    # Onay 49 (18/18 ONAY; defter 0 + Blok 347): DUZELT47 · BEKLENEN_344 ters kural
    ("M84 onaylı (onay 49) DUZELT47 satırı deftere döner (K1 ters kural; eski M84 'defterden düşer' tersine döndü)", DEFTER,
     O49, O49 + "CryptoHighway/Components/Tutorial/CoachmarkEngine.swift\tCoachmarkText.tr[wallet.barbell].body\tOyun içi Pro işlemi açmak için Barbell'i aç.\n", True),
    ("M93 onaylı (onay 49) Blok 345 page.trade deftere döner (K1 ters kural)", DEFTER,
     O49, O49 + "CryptoHighway/Localization/tr.lproj/Localizable.strings\tpage.trade\tİşlem\n", True),
    ("M94 onaylı (onay 49) Blok 344 stringsdict satırı deftere döner (K1 ters kural, dict yolu)", DEFTER,
     O49, O49 + "CryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tidentity.piecesHeld/p/other\t%1$d/%2$d parça sende — sahada kazan, Terminal'de al ve sat.\n", True),
    ("C11 Swift yorumunda «ticaret / item / drop» serbest", COACH,
     "        // Pro\n", "        // Pro (ticaret · item · drop notu)\n", False),
    ("C12 isTR üçlüsünün EN kolunda «item» serbest", COACH,
     'Text(isTR ? "Atla" : "Skip")', 'Text(isTR ? "Atla" : "Skip item")', False),
    ("C13 interpolasyondaki değişken adı «dropped» serbest (TR harfli log literali)", RT,
     '" (\\(dropped) tap 25sn+ eski, düşürüldü)"', '" (\\(dropped) tap 25sn+ eski, yine düşürüldü)"', False),
    # iOS Blok 342 — KARAR 113 M1 ilan · HV hasat
    ("M61 ilan sheet'i «Ticaret Aç»a döner (T2 + çapa 113; istisna kalktı)", TR,
     '"silkroad.merchant.open" = "İlan Aç";', '"silkroad.merchant.open" = "Ticaret Aç";', True),
    ("M62 «ENVANTERİNDEN İLAN VER»e döner (M1 + çapa 113)", TR,
     '"empty.market.cta.list" = "ENVANTERİNDEN LİSTELE";', '"empty.market.cta.list" = "ENVANTERİNDEN İLAN VER";', True),
    ("M63 çapasız TR satırına «Satışa Çıkar» (yalnız M1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Satışa Çıkar PNL\'i";', True),
    ("M64 çapasız TR satırına «Merchant'ı» (yalnız M1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Merchant\'ı PNL\'i";', True),
    ("M65 harvest.empty «toplanacak kar»a döner (HV + çapa 113)", TR,
     '"harvest.empty" = "Şu an hasat edilecek kâr yok.";', '"harvest.empty" = "Şu an toplanacak kar yok.";', True),
    ("M66 stringsdict onay gövdesi «kazanç»a döner (çapa 113)", TR_DICT,
     "hasat edilecek, kâr %2$@.", "hasat edilecek, kazanç %2$@.", True),
    ("M67 EN busy \"Realizing...\"e döner (çapa 113 EN)", EN,
     '"market.harvest.cta.busy" = "Harvesting…";', '"market.harvest.cta.busy" = "Realizing...";', True),
    ("M68 OpenMerchant sol düğme EN literal `Text(\"Cancel\")`a döner (M1)", OPEN_M,
     'Text(AppLocale.t("common.cancel"))', 'Text("Cancel")', True),
    ("M69 çapasız harvest anahtarına «Topla» (yalnız HV)", TR,
     '"market.harvest.cta" = "Onayla";', '"market.harvest.cta" = "Topla";', True),
    ("C14 tüccar kişi/yer rolü «TÜCCAR BÖLGESİ» serbest", TR,
     '"caravan.zone.title" = "TÜCCAR BÖLGESİ";', '"caravan.zone.title" = "TÜCCAR BÖLGESİ";\n/* yorum */', False),
    # iOS Blok 344 — TK barter dışı «takas» 0 (KARAR 103 e)
    ("M70 yuva değişimi «takas için»e döner (TK + çapa 344)", TR,
     '"showcase.limit.full" = "Dolu — değiştirmek için bir yuvayı boşalt.";',
     '"showcase.limit.full" = "Dolu — takas için bir yuvayı boşalt.";', True),
    ("M71 Trade başlığı «TAKAS»a döner (TK + çapa 344)", TR,
     '"etiket.trade" = "İŞLEM";', '"etiket.trade" = "TAKAS";', True),
    ("M72 stringsdict «Terminal'de takas et»e döner (TK dict yolu + çapa 344)", TR_DICT,
     "Terminal'de al ve sat.</string>", "Terminal'de takas et.</string>", True),
    ("M73 çapasız TR satırına «takas» (yalnız TK)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugünün takas PNL\'i";', True),
    ("M74 adlı devir satırı «takas»tan çıkar → bayat (TK)", TR,
     "Satın alınamaz, takas edilemez, bozdurulamaz.", "Satın alınamaz, satılamaz, bozdurulamaz.", True),
    ("M75 uyum satırı «takas»a döner (TK + çapa; Blok 345 istisna silindi)", TR,
     '"sim.notice.trade" = "Oyun içi işlem — sanal para birimi; gerçek para ya da bozdurma yok.";',
     '"sim.notice.trade" = "Oyun içi işlem — sanal para birimi; gerçek para ya da takas yok.";', True),
    ("M76 barter önekli olmayan anahtara «TAKAS» (TK önek dar)", TR,
     '"pair.showcase.today" = "BUGÜNÜN VİTRİNİ";', '"pair.showcase.today" = "BUGÜNÜN TAKASI";', True),
    ("M85 page.trade «Trade»e döner (çapa 345, KARAR 103 a)", TR,
     '"page.trade" = "İşlem";', '"page.trade" = "Trade";', True),
    # Blok 345 — DUZELT47 dayanağı Server şemasında
    ("M86 Server strategyMode varsayılanı değişir → DUZELT47 çapası bayat", "srv:" + SCHEMA,
     "strategyMode StrategyMode @default(BARBELL)", "strategyMode StrategyMode @default(MISSION_FOLLOW)", True),
    ("M87 Server şemasında strategyMode satırı kaybolur → ölçülemedi (temiz değil)", "srv:" + SCHEMA,
     "strategyMode StrategyMode @default(BARBELL)", "strategyModeX StrategyMode @default(BARBELL)", True),
    ("C17 Server şemasında başka alanın varsayılanı serbest", "srv:" + SCHEMA,
     "strategyMode StrategyMode @default(BARBELL)", "strategyMode StrategyMode @default(BARBELL) // not", False),
    ("M88 bildirim konusu «Trade»e döner (çapa 345, KARAR 103 b)", TR,
     '"settings.notif.topic.trade" = "İşlem";', '"settings.notif.topic.trade" = "Trade";', True),
    # Blok 347 — CT1 ad ≠ eylem (KARAR 103 d)
    ("M89 CoinDetail CTA başlık anahtarına döner (CT1)", COIN_DETAY,
     'title: AppLocale.t("page.trade.cta"),', 'title: AppLocale.t("page.trade"),', True),
    ("M90 TR page.trade.cta «İşlem»e iner (çapa 347 + K1)", TR,
     '"page.trade.cta" = "İşlem Yap";', '"page.trade.cta" = "İşlem";', True),
    ("M91 Trade ekranı başlığı eylem anahtarını okur (CT1)", TRADE_EKRANI,
     '.pageTitle(AppLocale.t("page.trade"))', '.pageTitle(AppLocale.t("page.trade.cta"))', True),
    ("M92 EN page.trade.cta değişir (CT1 EN)", EN,
     '"page.trade.cta" = "Trade";', '"page.trade.cta" = "Trade now";', True),
    # Blok 347 — TD «trade» 0 (KARAR 103 a) · Server aynası adlı istisna
    ("M95 lonca satırı «her trade»e döner (TD + çapa 347 + K1)", TR,
     '"orderhub.feeds.line" = "Her zincir, her işlem %@', '"orderhub.feeds.line" = "Her zincir, her trade %@', True),
    ("M96 ölü kategori başlığı «TRADE REFORGE»a döner (TD + çapa 347)", TR,
     '"TRADE REFORGE" = "İŞLEM REFORGE";', '"TRADE REFORGE" = "TRADE REFORGE";', True),
    ("M97 çapasız TR satırına «Trader» (yalnız TD)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugünün Trader PNL\'i";', True),
    ("M98 TR stringsdict değerine «trade'ler» (TD dict yolu)", TR_HUNT_DICT,
     "<string>eşya sıralarına %d basamak</string>", "<string>trade'ler sıralarına %d basamak</string>", True),
    ("M99 Swift TR literaline «trade» (S1·TD)", COACH,
     "arasında geçiş için kartın", "arasında trade için kartın", True),
    ("M100 hukuki TK alıntısı kaybolur → bayat (S1)", TOS,
     "Uygulama dışında satılamaz veya takas edilemez", "Uygulama dışında satılamaz veya devredilemez", True),
    # Blok 390 (bakım): Server aynası indi («İŞLEM»), TD_SERVER istisnası boş → çapalar ters yönde:
    # iOS TR'de «trade» (ek takılı biçimler dahil) geri dönerse TD 🔴.
    ("M101 çekmece «İŞLEM» yeniden TRADE olur (TD)", TR,
     '"sk.cekmece.trade" = "İŞLEM";', '"sk.cekmece.trade" = "TRADE";', True),
    ("M102 bölüm başlığı yeniden «PİYASA · TRADE» (TD)", TR,
     '"sk.bolum.market.trade" = "PİYASA · İŞLEM";', '"sk.bolum.market.trade" = "PİYASA · TRADE";', True),
    ("M103 «trading» ek takılı geri döner (TD)", TR,
     '"İşlem yapmaya başlamak için Cüzdan\'dan', '"Trading yapmaya başlamak için Cüzdan\'dan', True),
    ("M104 «trade'e» ek takılı geri döner (TD)", TR,
     "Marketi keşfet, işlem yapmaya başla.", "Marketi keşfet, trade'e başla.", True),
    # iOS Blok 348 — K1 stringsdict satırı `<giriş>/<alt anahtar…>` yoluyla (genel çözüm)
    ("M105 Blok 348 stringsdict `other` tablodan ayrışır → K1 DEFTER BAYAT (dict yolu)", TR_DICT,
     "<string>%d saatte</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%d saatte</string>",
     "<string>%d saatte</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%d saat sonra</string>", True),
    ("M106 Blok 348 stringsdict girişi kaybolur → K1 DEFTER «içinde yok»", TR_DICT,
     "<key>lfa.laser.status.capped</key>", "<key>lfa.laser.status.cappedX</key>", True),
    ("C20 Blok 348 TR `one` değişir (onay 52 yalnız other) → K1 serbest", TR_DICT,
     "<key>one</key>\n\t\t\t<string>%d saatte</string>", "<key>one</key>\n\t\t\t<string>%d saatte </string>", False),
    # Onay 50 (iOS Blok 348 sonrası): ONAY50 ters kural · DÜZELT50 · KB kategori başlığı · AS alım-satım 0
    ("M107 onaylı (onay 50) page.trade.cta deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n", "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tpage.trade.cta\tİşlem Yap\n", True),
    ("M108 onaylı (onay 52) DÜZELT50 satırı deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tlfa.tutorial.hurts.i1.d\tCanlı grafikler senden izin almadan hareket eder. Pozisyon kızardığındaki o batma — antrenman tam olarak o.\n", True),
    ("M115 onaylı (onay 52) stringsdict satırı deftere döner (K1 ters kural, dict yolu)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tlfa.laser.status.capped/hours/other\t%d saatte\n", True),
    ("M116 onaylı (onay 52) a11y.simulated değeri saparsa (ONAY52 değer)", TR,
     "oyun içi işlem, gerçek işlem yok", "oyun içi işlem, gerçek işlem yok.", True),
    # Onay 53 (DENETIM-TR-ONAY-53-2026-10-15 §A/§L): ONAY53 ters kural + değer bayt bayt
    ("M117 onaylı (onay 53) harvestBody deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tlfa.laser.harvestBody\tSen yokken lazerin ürettiği.\n", True),
    ("M118 onaylı (onay 53) stringsdict blurb.tavan other deftere döner (K1 ters kural, dict yolu)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tlfa.laser.blurb.tavan/hours/other\t%d saat\n", True),
    ("M119 onaylı (onay 53) harvestBody değeri saparsa (ONAY53 değer)", TR,
     '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettiği.";', '"lfa.laser.harvestBody" = "Sen yokken lazerin ürettikleri.";', True),
    ("M120 onaylı (onay 53) blurb.tavan other saparsa (ONAY53 değer, dict yolu)", TR_DICT,
     "<key>other</key>\n\t\t\t<string>%d saat</string>\n\t\t</dict>\n\t</dict>\n\t<!-- ── sk.*",
     "<key>other</key>\n\t\t\t<string>%d saati</string>\n\t\t</dict>\n\t</dict>\n\t<!-- ── sk.*", True),
    ("M121 onaylı (onay 54) blurb «al»a döner (ONAY54 değer; eski: K1 DEFTER BAYAT)", TR,
     "çalışır — dön ve topla.", "çalışır — dön ve al.", True),
    # Onay 54 (DENETIM-TR-ONAY-54-IOS-2026-10-15 §A/§L): ONAY54 ters kural + değer bayt bayt
    ("M122 onaylı (onay 54) blurb deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tlfa.laser.blurb\tLazer, senin kurduğun şeyle çalışır — dön ve topla.\n", True),
    ("M123 onaylı (onay 54) blurb.tavan biçimi deftere döner (K1 ters kural, dict yolu)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.stringsdict\tlfa.laser.blurb.tavan/NSStringLocalizedFormatKey\tLazer, senin kurduğun şeyle çalışır. En fazla %#@hours@ tutar — dön ve topla.\n", True),
    ("M124 onaylı (onay 54) blurb.tavan biçimi saparsa (ONAY54 değer, dict yolu)", TR_DICT,
     "En fazla %#@hours@ tutar — dön ve topla.</string>", "En fazla %#@hours@ tutar, dön ve topla.</string>", True),
    # iOS Blok 351 D-1 (onay 49 §D-1 · KARAR 92): SZ «siz» hitabı 0 · ÇAPA 351 (266 baytı) · onay 49 yeniden açılan
    ("M125 «Your Requests» «Sizin İstekleriniz»e döner (SZ + ÇAPA 351)", TR,
     '"Your Requests" = "Tekliflerin";', '"Your Requests" = "Sizin İstekleriniz";', True),
    ("M126 çapasız TR satırına «siz» zamiri (yalnız SZ)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Siz yokken düşüşler";', True),
    ("M127 çapasız TR satırına 2. çoğul emir «deneyin» (yalnız SZ)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşleri deneyin";', True),
    ("M128 S41 hukuki satır «siz»e döner (Blok 448: SZ istisnası yok)", TR,
     "kullanmak için en az 17 yaşında olmalısın.", "kullanmak için en az 17 yaşında olmalısınız.", True),
    ("M129 onaylı (onay 56; eski ACILAN_351) Securely link deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tSecurely link a wallet to trade and\\n manage your assets.\tİşlem yapmak ve varlıklarını\\n yönetmek için bir cüzdanı güvenle bağla.\n", True),
    ("M130 stringsdict TR değerine «sizin» (SZ dict yolu)", TR_DICT,
     "<string>%d saatte</string>\n\t\t\t<key>other</key>\n\t\t\t<string>%d saatte</string>",
     "<string>%d saatte</string>\n\t\t\t<key>other</key>\n\t\t\t<string>sizin %d saatte</string>", True),
    ("C22 «henüz · yalnız · önizleme» serbest (SZ izinli)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Henüz yalnız önizlemede düşüşler";', False),
    # iOS Blok 351 D-2 (KARAR 57): "didn't settle" rolü tek söz «tamamlanmadı»
    ("M131 market.err.list «İlan yerleşmedi»ye döner (ST + ÇAPA)", TR,
     '"market.err.list" = "İlan tamamlanmadı";', '"market.err.list" = "İlan yerleşmedi";', True),
    ("M132 trade.fault.acceptBid «tamamlanamadı»ya döner (ST)", TR,
     '"trade.fault.acceptBid" = "Satış tamamlanmadı";', '"trade.fault.acceptBid" = "Satış tamamlanamadı";', True),
    ("M133 EN rolü daralır (delist artık \"didn't settle\" değil) → ST VAKUM", EN,
     '"market.err.delist" = "Delisting didn\'t settle";', '"market.err.delist" = "Delisting failed";', True),
    ("M134 çapasız TR satırına «yerleşmedi» (yalnız ST)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler yerleşmedi";', True),
    ("C23 başka TR satırında «tamamlanmadı» serbest", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler tamamlanmadı";', False),
    # iOS Blok 353 (KARAR 114): LX LFK koşusu tek ad LASER · CP count=1
    ("M135 TR sekme «REFLEKS»e döner (LX + ÇAPA 353)", LFK_TR_T,
     '"lfk.tab.reflex" = "LASER";', '"lfk.tab.reflex" = "REFLEKS";', True),
    ("M136 EN enYedek \"Reflex · combo\"a döner (ÇAPA 353 enYedek + LX Swift)", SKM4,
     '"lfk.run.laser": "LASER · combo %d",', '"lfk.run.laser": "Reflex · combo %d",', True),
    ("M137 çapasız EN satırına ad \"Reflex run\" (yalnız LX)", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops in Reflex runs";', True),
    ("M138 ⓘ istisna dışı alana ad \"Reflex\" (LX ⓘ)", IOS_BILGI_EN,
     "a reflex game on the keycaps", "a Reflex game on the keycaps", True),
    # Blok 390 (bakım): Server ⓘ başlığı LASER'a indi, ayna yazıldı → çapa ters yönde (iOS eski ada döner).
    ("M139 iOS ⓘ başlığı yeniden «Reflex run» (LX)", LFA_BILGI_IOS,
     '"baslik": "LASER run"', '"baslik": "Reflex run"', True),
    ("M140 TR closeAll `one` düşer (CP)", TR_DICT,
     "<key>one</key>\n\t\t\t<string>%d pozisyonunu güncel fiyatlardan kapatır. Sanal $ bakiyesi güncellenir.</string>\n", "", True),
    ("M141 TR cüzdan biçimine «tamamını» döner (CP)", TR_DICT,
     "<string>%#@positions@ güncel fiyatlardan kapatır.", "<string>%#@positions@ tamamını güncel fiyatlardan kapatır.", True),
    ("M142 EN cüzdan biçimine \"all\" döner (CP)", EN_DICT,
     "<string>Closes %#@positions@ at current prices.", "<string>Closes all %#@positions@ at current prices.", True),
    ("C24 küçük harf betimleme \"reflex game\" serbest (LX)", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops from the reflex game";', False),
    # Onay 56 (DENETIM-TR-ONAY-56-IOS-2026-10-16 §A/§L): ONAY56 ters kural + değer bayt bayt (351 D-1 · D-2 · 353 LX · CP)
    ("M143 onaylı (onay 56) D-1 «Tekliflerin» deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tYour Requests\tTekliflerin\n", True),
    ("M144 onaylı (onay 56; eski ACILAN_351) D-2 market.err.trade deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tmarket.err.trade\tİşlem tamamlanmadı\n", True),
    ("M145 onaylı (onay 56) 353 SKLfk lfk.run.laser deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlfk.run.laser\tLASER · kombo %d\n", True),
    ("M146 onaylı (onay 56) 353 stringsdict wallet.realizeAll one deftere döner (K1 ters kural, dict yolu)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/Localizable.stringsdict\twallet.realizeAll.body/positions/one\t%d pozisyonunu\n", True),
    ("M147 onaylı (onay 56) D-1 auth.name.placeholder saparsa (ONAY56 değer + ÇAPA 351)", TR,
     '"auth.name.placeholder" = "Adını yaz";', '"auth.name.placeholder" = "Adını gir";', True),
    # Onay 56 §D-1 (KARAR 114 a eki): lsa.power.reflexOnly = web focus.reflexOnly · LX küçük harf rol sözü 0
    ("M148 TR lsa.power.reflexOnly «yalnız refleks»e döner (LX küçük + ÇAPA D-1 56 + K1 bayat)", LFK_TR_T,
     '"lsa.power.reflexOnly" = "yalnız LASER";', '"lsa.power.reflexOnly" = "yalnız refleks";', True),
    ("M149 EN enYedek \"reflex only\"ye döner (ÇAPA D-1 56 enYedek + LX Swift küçük)", SKM4,
     '"lsa.power.reflexOnly": "LASER only",', '"lsa.power.reflexOnly": "reflex only",', True),
    ("M150 çapasız EN satırına küçük harf \"reflex runs\" (yalnız LX küçük)", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops in reflex runs";', True),
    # Blok 396: boş LX_SERVER_ONCE'a isabet etmeyen yol eklenir → 0 isabet de bayat (eski kapı sessiz geçiriyordu).
    ("M166 LX_SERVER_ONCE'a bayat yol eklenir, 0 isabet (LX bayat)", NOBET,
     'LX_SERVER_ONCE: tuple[str, ...] = ()', 'LX_SERVER_ONCE: tuple[str, ...] = ("sayfalar/lfa.reflex/baslik",)', True),
    ("M151 çapasız TR satırına küçük harf «refleks koşusu» (yalnız LX küçük)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler refleks koşusunda";', True),
    ("M152 çapasız enYedek değerine küçük harf \"reflex\" (yalnız LX Swift küçük)", SKM4,
     '"lfk.sheet.mode.reflex": "LASER",', '"lfk.sheet.mode.reflex": "reflex mode",', True),
    ("M153 adlı betimleme istisnası «reflex»i kaybeder → LX BETİMLEME BAYAT", EN,
     "Train the reflex,", "Train the reflexes,", True),
    ("M154 onaylı (onay 57) D-1 satırı deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlsa.power.reflexOnly\tyalnız LASER\n", True),
    # Onay 57 §B-1: lfk.items.empty koşunun adı LASER (LX_BETIMLEME'den çıktı) · ÇAPA 57 B-1 · yeni defter satırı
    ("M155 TR lfk.items.empty «ilk refleks atışın»a döner (LX küçük + ÇAPA 57 B-1 + K1 bayat)", LFK_TR_T,
     "; ilk LASER atışın kesin eşyadır.", "; ilk refleks atışın kesin eşyadır.", True),
    ("M156 EN enYedek \"first reflex roll\"a döner (LX Swift küçük + ÇAPA 57 B-1 enYedek)", SKM4,
     "and your first LASER roll is a sure item.", "and your first reflex roll is a sure item.", True),
    ("M157 onaylı (onay 59) §B-1 satırı deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlfk.items.empty\tKombo kur: bir koşunun kombosu ilk kez 10, 20, 30 ve 40'a ulaştığında bir düşüş atılır; ilk LASER atışın kesin eşyadır.\n", True),
    # Onay 57 D-3 (orkestra KARARI, KARAR 57): afiş TR çoğul · onay 56 yeniden açık (ACILAN_57_D3)
    ("M158 TR afiş tekil «KOŞUSUNDA»ya döner (ÇAPA 353 LX + K1 bayat)", LFK_TR_T,
     '"lsa.banner.reflexOnly" = "%@ LASER KOŞULARINDA ÇALIŞIR";', '"lsa.banner.reflexOnly" = "%@ LASER KOŞUSUNDA ÇALIŞIR";', True),
    ("M159 onaylı (onay 58) afiş satırı deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlsa.banner.reflexOnly\t%@ LASER KOŞULARINDA ÇALIŞIR\n", True),
    # Onay 58 §B (orkestra KARARI · KARAR 57 + 58 b): ZR "drop roll" = «atış» · HUD §B-3 · forge zarı adıyla
    ("M160 HUD etiketi «SIRADAKİ DÜŞÜŞ ZARI»na döner (ZR + ÇAPA 58 B-3 + K1 bayat)", LFK_TR_T,
     '"laser.hud.nextDrop" = "SIRADAKİ DÜŞÜŞ ATIŞI";', '"laser.hud.nextDrop" = "SIRADAKİ DÜŞÜŞ ZARI";', True),
    ("M161 çapasız LFK satırına «zar» (yalnız ZR)", LFK_TR_T,
     '"laser.hud.nextDrop.value" = "kombo %1$d · %%%2$d";', '"laser.hud.nextDrop.value" = "kombo %1$d · zar %%%2$d";', True),
    ("M162 sigil «düşüş atışının» «zarının»a döner (ZR rol, EN drop roll)", LFK_TR_T,
     "Sonraki düşüş atışında düşüş oranı", "Sonraki düşüş zarında düşüş oranı", True),  # Blok 382 çapa (118 d)
    ("M163 forge zarı istisnası «zar»ı kaybeder → ZR BAYAT", LFK_TR_T,
     "doğrulanabilir zarıyla", "doğrulanabilir atışıyla", True),
    ("M164 onaylı (onay 59) §B-3 .done satırı deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlaser.hud.nextDrop.done\t4 atışın hepsi yapıldı\n", True),
    ("C26 LFK satırında «zararı» serbest (ZR «zarar» değil)", LFK_TR_T,
     '"laser.hud.nextDrop.value" = "kombo %1$d · %%%2$d";', '"laser.hud.nextDrop.value" = "kombo %1$d · zararı %%%2$d";', False),
    ("M165 onaylı (onay 59) HUD etiketi deftere döner (K1 ters kural)", DEFTER,
     "# değer çapalarla bayt bayt).\n",
     "# değer çapalarla bayt bayt).\nCryptoHighway/Localization/tr.lproj/SKLfk.strings\tlaser.hud.nextDrop\tSIRADAKİ DÜŞÜŞ ATIŞI\n", True),
    ("C25 küçük harf cins ad «refleks oyunu» serbest (LX küçük)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler refleks oyununda";', False),
    ("M109 rehber «İşlem kızardığındaki»ya döner (ÇAPA 347 · K1 bayat)", TR,
     "hareket eder. Pozisyon kızardığındaki o batma", "hareket eder. İşlem kızardığındaki o batma", True),
    ("M110 yan menü başlığı «Trade-Forge»a döner (KB ham anahtar)", SIDE_MENU,
     'title: "Trade-Reforge", accent: accent,', 'title: "Trade-Forge", accent: accent,', True),
    ("M111 açık bölüm hafızası başka adla (KB)", SIDE_MENU,
     'lastSection = open ? "Trade-Reforge" : ""', 'lastSection = open ? "Trade-Forge" : ""', True),
    ("M112 TR tablodan TRADE REFORGE satırı düşer (KB · ÇAPA 347)", TR,
     '"TRADE REFORGE" = "İŞLEM REFORGE";\n', "", True),
    ("M113 a11y.simulated «alım satım»a döner (AS · ÇAPA D3-50)", TR,
     "oyun içi işlem, gerçek işlem yok", "oyun içi işlem, gerçek alım satım yok", True),
    ("M114 çapasız TR satırına «alım-satım» (yalnız AS)", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler ve alım-satım";', True),
    ("C21 TR tablo yorum satırında «alım-satım» serbest", TR,
     '"Drops" = "Düşüşler";', '/* eski söz: alım-satım */\n"Drops" = "Düşüşler";', False),
    ("C18 EN değerinde «trade» serbest", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops trade";', False),
    ("C19 TR stringsdict biçim değişkeni `%#@trades@` söz sayılmaz", TR_HUNT_DICT,
     "<string>eşya sıralarına %d basamak</string>", "<string>eşya sıralarına %#@trades@ basamak</string>", False),
    ("C15 gerçek barter satırında «takas» serbest (önek)", TR,
     '"friends.barter.cta" = "TAKAS";', '"friends.barter.cta" = "TAKAS ET";', False),
    # iOS Blok 344 eki — E1 kesmesiz ekli «item» (RN 343 ölçümü)
    ("M77 guide.forge.i4 «feda itemın»a döner (E1 kesmesiz ek + çapa)", TR,
     "Copy Scroll feda eşyasının yerine geçer:", "Copy Scroll feda itemın yerine geçer:", True),  # Blok 395: KARAR 120 a baytı
    ("M78 çapasız TR satırına büyük harfli kesmesiz «ITEMLARI» (yalnız E1)", TR,
     '"pair.showcase.today" = "BUGÜNÜN VİTRİNİ";', '"pair.showcase.today" = "BUGÜNÜN ITEMLARI";', True),
    ("M79 çapasız TR satırına noktalı «İtemler» (yalnız E1)", TR,
     '"Today PNL" = "Bugünün PNL\'i";', '"Today PNL" = "Bugünün İtemler PNL\'i";', True),
    ("M80 Şartlar TR'ye «item'lar» döner (S1·E1, istisna yok)", TOS,
     "sanal eşyaları YALNIZCA", "sanal item'ları YALNIZCA", True),
    ("C16 doktrin notasyonu «ItemTerminal» başka TR satırda serbest", TR,
     '"pair.showcase.today" = "BUGÜNÜN VİTRİNİ";', '"pair.showcase.today" = "BUGÜNÜN VİTRİNİ · ItemTerminal";', False),
    # Blok 390 (bakım): Server 318 «düşüş» ile indi, ISTISNA boş (Birleşim 1022) → çapalar ters yönde:
    # iOS aynası «drop»a geri dönerse 🔴.
    ("M21 Çıplak Zincir notu yeniden «drop»", TR_BARE,
     "kombo yok, düşüş yok, sıra yok", "kombo yok, drop yok, sıra yok", True),
    ("M22 Gün Defteri kota cümlesi yeniden «drop»", TR_GUN,
     "Koşuların sayılmaya devam ediyor: skor, Sanal $ ve düşüş etkilenmiyor.",
     "Koşuların sayılmaya devam ediyor: skor, Sanal $ ve drop etkilenmiyor.", True),
    ("M23 HXP kotası cümlesi yeniden «drop»", TR,
     "Koşuların sayılmaya devam ediyor — skor, Sanal $ ve düşüş etkilenmiyor.",
     "Koşuların sayılmaya devam ediyor — skor, Sanal $ ve drop etkilenmiyor.", True),
    ("C1 TR anahtar metninde «drop» serbest", TR,
     '"Drops" = "Düşüşler";', '"Drops" = "Düşüşler";\n"Bu drop anahtarı" = "Düz değer";', False),
    ("C2 EN değerinde «drop» serbest", EN,
     '"Drops" = "Drops";', '"Drops" = "Drops drop";', False),
    ("C3 gate satırında fiil «kontrol et» serbest (EN Check)", TR,
     "Kapı yerinde — tekrar dene.", "Kapı yerinde — bağlantını kontrol et, tekrar dene.", False),
    ("C4 dōjō kesmeli ek serbest", TR,
     "\"handoff.provisions.body\" = \"Dōjō'ya dön\";", "\"handoff.provisions.body\" = \"Dōjō'suna dön\";", False),
    ("C5 piyasa rolünde «son fiyat» serbest", TR,
     '"trade.priceInfo.diff" = "Son Fiyata Fark";', '"trade.priceInfo.diff" = "Son fiyata fark";', False),
    # Blok 390: Server metni «düşüş» oldu; kontrol aynen — Server kaynağındaki yorum iOS nöbetini yakmaz.
    ("C6 Server yorum satırı serbest", "srv:" + CIPLAK_TS,
     "    tr: 'Skor yok, kombo yok, düşüş yok",
     "    // drop notu\n    tr: 'Skor yok, kombo yok, düşüş yok", False),
]


def kos(srv_kopya: pathlib.Path) -> bool:
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    env["CHW_SERVER"] = str(srv_kopya)
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode != 0


def main() -> int:
    kaynak = ortak_kok("ev")
    with tempfile.TemporaryDirectory(prefix="chw-rol-319-mut-") as d:
        kopya = pathlib.Path(d)
        for g in SRV_DOSYALAR:
            (kopya / g).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak / g, kopya / g)
        if kos(kopya):
            print("🔴 taban kırmızı — mutasyon koşulmaz")
            return 1
        hata, gecen = [], 0
        for ad, hedef, eski, yeni, kirmizi in MUTASYON:
            dosya = kopya / hedef[4:] if isinstance(hedef, str) else hedef
            asil = dosya.read_bytes()
            metin = asil.decode("utf-8")
            if metin.count(eski) != 1:
                hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
                continue
            try:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
                sonuc = kos(kopya)
            finally:
                dosya.write_bytes(asil)
            if sonuc == kirmizi:
                gecen += 1
                print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
            else:
                hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
        if kos(kopya):
            hata.append("geri alma sonrası nöbet kırmızı")
    kirmizi_n = sum(1 for m in MUTASYON if m[4])
    if hata:
        print(f"🔴 rol_sozu_319 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ rol_sozu_319 mutasyon {gecen}/{len(MUTASYON)} "
          f"({kirmizi_n} kırmızı + {len(MUTASYON) - kirmizi_n} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
