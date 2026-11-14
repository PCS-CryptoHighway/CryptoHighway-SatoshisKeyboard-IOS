#!/usr/bin/env python3
"""sk_p18_akis_guard — I-P18b (P18-PLAN §3 · S-P18-2) P18 «Delta reading» kart durum makinesi ekranı.

Kaynak kodda «doğru görünen» satır davranışı kanıtlamaz (534-d6 dersi): saf kapı (`SKP18Kapi`, `SKP18Parcalari.swift`
`P18-SAF:BAS…SON`) swiftc'de derlenip sınanır; kablo ve sözlük kaynaktan, Server tarafı Server kökünden okunur.

Yasalar:
  D1 · probe derlenir ve koşar.
  D2 · davranış: 2 sn kısa ritim (yalnız PENCERE/KAYIT, kapanış + 30 sn dahil; öncesinde kapanışa uyanış 1…15 sn) ·
       pencere başı · kendiliğinden kart kapısı (sefer açık · okuma düşmemiş · etkin kart yok · pencerenin kartı yok ·
       aynı pencere bir kez) · şerit ekseni.
  K  · kablo: karne (`SKP18Karnesi` `{tur, ders}` · SURESI_DOLDU rozeti + süre satırı · parasız bayrak · tur cümlesi) ·
       defterde offline VOID «veri yok» değil; kalıp iskelet değil; iki eylem de `SKTrainAkisIstek.kart/.sec` + `baglam.turAc` (`kararVer` yok); kendiliğinden
       kart `SKP18Kapi.kartAcilir` ile ve istekten ÖNCE `denenen.insert`; dört okuma `allCases` alt alta, bileşen haptiği
       kapalı; 409 `WINDOW_CLOSED` tuşların yerinde; geri sayım `sonKararMs`ten; oynatıcı P18 kartında basış/kabul sesi
       çalmaz, seçim tahmin kilidi (`bolgeKilidi` `.akis`), ritim `SKP18Kapi.ritim`; servis iki yeni 409'u tanır.
  X224 · KARAR 158: D2 `kisaAdet`/`kisaAdetCifti` (EN+TR, gerçek `SKSayi`) · `pencereGecerli` · `fiyatBirimi` · `cipAlti` ·
       K üç hücre (P16 sözleri) · çip 2. satırı · «This window» üç satır pilot sırasıyla · ALINAN / SATILAN tek kural.
  X211 · DELTA · SHARE sabit hane: D2 `farkPayi` vektörleri EN+TR (gerçek `SKSayi` ile) · K tek kural + `farkHanesi = 0`.
  X210 · SIRADAKİ seçimi kalıcı: D2 `kayitliSecim`/`secimKaydiSilinir` · K ekran init'te kayıttan, seçim yazıldıkça kayda,
       sefer değişince kayıttan, sefer kapanınca silme (ekran + karne) — kural `SKP18Kapi`, erişim `SKP18SecimKaydi`.
  566 · açılışta yanlış OFFLINE (564 canlı ölçüm): D2 istem sınıfı (`SKTrainIstem.cikmadi`: iptal ≠ ağ hatası) + kart geri
       çekilmesi (2 · 4 · 8 sn, 4 deneme, kalıcı sonuç yinelenmez) · K `istemde` kendi satırında, `ilkDeger` iptali yükseltir,
       kapı görevin kendi anahtarından, istek görevden ayrı, geçici sonuçta pencere yeniden denenir, iptal edilen okuma
       `okumaHatasi` yazmaz, pencere saati yerel `HH:mm`.
  S  · sözlük: ekranın çağırdığı her `sk.train.*` anahtarı EN + TR `Localizable.strings`te.
  R  · Server: `TRAIN_HATA_HTTP` `PENCERE_KULLANILDI` · `KART_ACIK` 409; `AKIS_KART_DURUMLARI` probun enum'uyla birebir;
       `hata.*` sözleri Server i18n'inde.
  V1 · vakum: dosya/blok/kaynak yoksa ölçülemedi.

Koşum: python3 tools/numbers/sk_p18_akis_guard.py · Mutasyon: `sk_p18_akis_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = BURASI.parent.parent
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
PARCA = TRAIN / "SKP18Parcalari.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipAkis.swift"
OYN = TRAIN / "SKDersOynatici.swift"
SERVIS = TRAIN / "SKTrainServisi.swift"
KARNE = TRAIN / "SKP18Karnesi.swift"
KALIP_KARNE = TRAIN / "SKKalipKarnesi.swift"
SKKARNE = TRAIN / "SKKarne.swift"
PROBE = BURASI / "sk_p18_akis_probe.swift"
# X211: saf kapının `farkPayi`sı gerçek `SKSayi` çekirdeğiyle derlenir (x156 nöbetinin dosya kümesi).
SAYI = [UYG / y for y in ("SK/Cekirdek/SKSayi.swift", "SK/Cekirdek/SKSanalDolar.swift",
                          "Extensions&Enums/SymbolFormatting.swift", "Utils/BuyukHarf.swift")]
DERS_KARTI = TRAIN / "SKDersKarti.swift"
TABLO = TRAIN / "SKP18PiyasaTablosu.swift"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SRV_ARAYUZ = "src/features/sk-train/kalip.arayuz.ts"
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_I18N = {d: f"src/content/sk/i18n/{d}/train.json" for d in ("en", "tr")}
YASALAR = ("D1", "D2", "K", "S", "R", "V1")
BAS, SON = "// P18-SAF:BAS", "// P18-SAF:SON"
ISTEM_BAS, ISTEM_SON = "// TRAIN-ISTEM-SAF:BAS", "// TRAIN-ISTEM-SAF:SON"
ASGARI_IDDIA = 30
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"dosya yok: {p.relative_to(KOK)}")
        return ""


def yorumsuz(s: str) -> str:
    """`//` satır yorumlarını ve `/* */` bloklarını atar (dize içindeki `//` korunur)."""
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    cikti = []
    for satir in s.splitlines():
        dizede = False
        i = 0
        while i < len(satir):
            c = satir[i]
            if c == '"' and (i == 0 or satir[i - 1] != "\\"):
                dizede = not dizede
            if not dizede and satir.startswith("//", i):
                satir = satir[:i]
                break
            i += 1
        cikti.append(satir)
    return "\n".join(cikti)


def saf_blok(kod: str) -> str | None:
    if kod.count(BAS) != 1 or kod.count(SON) != 1:
        return None
    a, b = kod.index(BAS), kod.index(SON)
    return kod[a:b] if a < b else None


def islev(kod: str, imza: str) -> str:
    """`imza` ile başlayan işlevin dengeli gövdesi (yoksa boş)."""
    i = kod.find(imza)
    if i < 0:
        return ""
    j = kod.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(kod)):
        if kod[k] == "{":
            d += 1
        elif kod[k] == "}":
            d -= 1
            if d == 0:
                return kod[i:k + 1]
    return ""


def probe(yasa: dict[str, list[str]], saf: str) -> int:
    if not PROBE.is_file():
        yasa["V1"].append("probe dosyası yok")
        return 0
    kaynak = PROBE.read_text(encoding="utf-8") + "\n" + saf + "\n"
    try:
        sayi = "".join(f.read_text(encoding="utf-8") for f in SAYI)
    except OSError as e:
        yasa["V1"].append(f"SKSayi çekirdeği okunamadı: {e}")
        return 0
    ozet = hashlib.sha256((kaynak + sayi).encode()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-p18-akis-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p18-akis-") as d:
            kes = Path(d) / "probe.swift"
            kes.write_text(kaynak, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *map(str, SAYI), str(kes), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return 0
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        m = re.match(r"\s*(D\d) (.*)", l)
        if m and m.group(1) in yasa:
            yasa[m.group(1)].append(m.group(2))
    m = re.search(r"PROBE (✅|🔴) (\d+) iddia", kos.stdout)
    if not m:
        yasa["D1"].append(f"probe hüküm satırı yok (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
        return 0
    n = int(m.group(2))
    if n < ASGARI_IDDIA:
        yasa["V1"].append(f"probe {n} iddia < {ASGARI_IDDIA} (vakum)")
    if kos.returncode != 0 and not yasa["D2"]:
        yasa["D1"].append(f"probe çıkış {kos.returncode}, bulgu satırı yok")
    return n


def kablo(yasa: dict[str, list[str]], ekran: str, parca: str, oyn: str, servis: str) -> None:
    e = yorumsuz(ekran)
    p = yorumsuz(parca)
    o = yorumsuz(oyn)
    s = yorumsuz(servis)
    if "SKKalipIskeleti()" in e or "struct SKKalipAkis" not in e:
        yasa["K"].append("SKKalipAkis iskelet çiziyor ya da yok")
    if "baglam.kararVer" in e:
        yasa["K"].append("P18 eylemi `POST /tur/:id/karar`a gidiyor (oyuncuya kapalı; iki eylem `POST /sefer/:id/tur`)")
    kk = islev(e, "private func kendiligindenKart(")
    if "SKP18Kapi.kartAcilir(" not in kk or "SKTrainAkisIstek.kart(" not in kk or "baglam.turAc(" not in kk:
        yasa["K"].append("kendiliğinden kart `SKP18Kapi.kartAcilir` + `SKTrainAkisIstek.kart` + `baglam.turAc` ile değil")
    elif not (0 <= kk.find("denenen.insert(") < kk.find("baglam.turAc(")):
        yasa["K"].append("kendiliğinden kart pencereyi istekten ÖNCE `denenen`e yazmıyor (yinelenen istek seli)")
    sc = islev(e, "private func sec(")
    if "SKTrainAkisIstek.sec(" not in sc or "baglam.turAc(" not in sc:
        yasa["K"].append("okuma seçimi `SKTrainAkisIstek.sec` + `baglam.turAc` ile değil")
    if "kararHatasi == .pencereKapali { kapananW = k.W }" not in sc or "kapananW == k.W" not in e:
        yasa["K"].append("409 WINDOW_CLOSED o kartta tuşların yerine satır değil")
    tus = islev(e, "private func okumaTuslari(")
    if not re.search(r"VStack\(spacing: normalizeHeight\(\d+\)\)\s*\{\s*ForEach\(SKTrainAkisOkuma\.allCases", tus) or "basisHaptigi: false" not in tus:
        yasa["K"].append("dört okuma `allCases` alt alta VStack değil ya da bileşen haptiği açık")
    if "k.sonKararMs.map" not in e:
        yasa["K"].append("çağrı geri sayımı sunucunun `sonKararMs`inden değil")
    if "SKTrainAkisGorunurDurumu(" not in e or "baglam.sefer.p18Izleme" not in e:
        yasa["K"].append("ekran sunucunun `gorunurDurum` / `p18Izleme`sini okumuyor")
    # X224: «This window» pilot bekleme kartının üç satırı; ölçü yoksa «—» (sessizce düşmez, uydurulmaz).
    bp = islev(e, "private func buPencereBolumu(")
    if not bp or "SKP18Kapi.fiyatBirimi(p?.pX, dil: dil)" not in bp or 'p.map { SKP18Kapi.farkPayi($0.dX, dil: dil) } ?? "—"' not in bp \
            or 'p.map { SKP18Kapi.alinanSatilan($0.alinan, $0.satilan, dil: dil) } ?? "—"' not in bp \
            or not (bp.find("sk.train.p18.olcu.fiyat") < bp.find("sk.train.p18.olcu.fark") < bp.find("sk.train.p18.olcu.alinanSatilan")):
        yasa["K"].append("X224 «This window» pilot sırasıyla üç satır (FİYAT · BİRİM · FARK · PAY · ALINAN / SATILAN) ya da «—» değil")
    ta = islev(o, "func turAc(")
    if 'let akisKarti = ders.kart.kalip == .akis && karar["islem"] == .metin("kart")' not in ta:
        yasa["K"].append("oynatıcı P18 kendiliğinden kartını ayırt etmiyor")
    if "if !akisKarti { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) }" not in ta:
        yasa["K"].append("P18 kendiliğinden kart basış sesi çalıyor (oyuncu basmadı, 535-a)")
    if "if !akisKarti { kabulSesi(" not in ta or "ders.kart.kalip == .akis)" not in ta:
        yasa["K"].append("P18 kabul sesi: kart sessiz değil ya da seçim tahmin kilidi (`bolgeKilidi` .akis) değil")
    # T8-idem (S-P18-2 · c0fc39f7): Server ilk kartın idem anahtarını `p18:<sefer>:<W>:<Idempotency-Key>` kurar →
    # her P18 açılışı (kart · seç) oynatıcının `turAc`ından geçer ve başlığı taşır; ağda düşen deneme aynı anahtarla yinelenir.
    i_an = ta.find("let anahtar = bekleyenAnahtarlar[kapsam] ?? SKTrainServisi.yeniAnahtar()")
    i_cg = ta.find("SKTrainServisi.ortak.turAc(seferId: s.id, kalip: ders.kart.kalip, karar: karar, anahtar: anahtar)")
    if not (0 <= i_an < i_cg) or "return" in ta[i_an:i_cg]:
        yasa["K"].append("T8-idem: P18 açılışı oynatıcının `Idempotency-Key` anahtarını (bekleyen ?? yeni) servise taşımıyor")
    if "if h != .ulasilamadi { bekleyenAnahtarlar[kapsam] = nil }" not in ta:
        yasa["K"].append("T8-idem: ağda düşen P18 açılışı yeni anahtarla yineleniyor (Server ikinci kart açar → KART_ACIK)")
    # N1 (DENETIM-INIS-IP18): anahtar deneme kapsamı başına — kart / seçim ayrı, kapsam eylemin kartından (saf kapı D2'de sınanır).
    i_kp = ta.find("let kapsam = idemKapsami(ders, karar)")
    if not (0 <= i_kp < i_an) or "bekleyenAnahtarlar[kapsam] = anahtar" not in ta or ta.count("bekleyenAnahtarlar[kapsam] = nil") != 2:
        yasa["K"].append("N1: oynatıcı bekleyen anahtarı deneme kapsamı (eylem + kart) başına tutmuyor — düşen kartın anahtarı seçimi yutar")
    ik = islev(o, "private func idemKapsami(")
    if "SKP18Kapi.idemKapsami(islem: islem, etkinW: g?.etkinKart?.W, sonW: g?.kartlar.map(\\.W).max())" not in ik or "guncelTur" not in ik:
        yasa["K"].append("N1: P18 kapsamı sunucunun görünür durumundaki kartlardan (`SKP18Kapi.idemKapsami`) kurulmuyor")
    st = islev(s, "func turAc(seferId:")
    if 'basliklar: ["Idempotency-Key": anahtar]' not in st:
        yasa["K"].append("T8-idem: servis `turAc` `Idempotency-Key` başlığını göndermiyor")
    if "SKTrainServisi" in e:
        yasa["K"].append("T8-idem: P18 ekranı servise doğrudan gidiyor (oynatıcının idem anahtarı atlanır)")
    rt = islev(o, "private func tazelemeRitmi(")
    if "SKP18Kapi.ritim(" not in rt or "k.kalip == .akis" not in rt:
        yasa["K"].append("oynatıcı ritmi P18 kısa ritmini (`SKP18Kapi.ritim`) kullanmıyor")
    for kod, vaka, anahtar in (("PENCERE_KULLANILDI", "pencereKullanildi", "sk.train.hata.PENCERE_KULLANILDI"),
                               ("KART_ACIK", "kartAcik", "sk.train.hata.KART_ACIK")):
        if f'case (409, "{kod}"): return .{vaka}' not in s or f'case .{vaka}: return ("{anahtar}"' not in s:
            yasa["K"].append(f"servis 409 `{kod}` → `.{vaka}` / `{anahtar}` değil")
    # N2 (DENETIM-INIS-IP18): kare 1 ders kartı satırı + kare 4 piyasa tablosu.
    dk = islev(yorumsuz(oku(DERS_KARTI, yasa)), "static func sureMetni(")
    i_ak, i_it = dk.find("if let a = kart.akis {"), dk.find("if let i = kart.itki {")
    if not (0 <= i_ak < i_it) or 'AppLocale.plural("sk.train.p18.kart.sefer"' not in dk[i_ak:i_it] or 'guard a.aralik == "15m" else { return nil }' not in dk[i_ak:i_it]:
        yasa["K"].append("N2: ders kartı P18 satırını (`p18.kart.sefer`, yalnız 15m) çizmiyor — kare 1 eksik")
    tb = yorumsuz(oku(TABLO, yasa))
    if "SKP18PiyasaTablosu(seferId: baglam.sefer.id, winMs: winMs)" not in e:
        yasa["K"].append("N2: P18 ekranı piyasa tablosunu (kare 4) çizmiyor")
    if "SKTrainServisi.ortak.akisOnizleme(seferId: seferId)" not in tb or 'al("/sefer/\\(seferId)/onizleme")' not in islev(s, "func akisOnizleme("):
        yasa["K"].append("N2: piyasa tablosu sunucunun `GET /sefer/:id/onizleme`ini okumuyor")
    if "case .kesik: k += 1" not in tb or "where h.okuma != .bilinmeyen" not in tb or 'AppLocale.plural("sk.train.p18.sayac"' not in tb:
        yasa["K"].append("N2: piyasa tablosu sayımı (okuma · KESİK · rozet) sunucu satırlarından değil")
    # X132: PAY sütunu sunucunun `piyasaPayi` oranından; istemci oran türetmez, tek birim çevirisi `payMetni`.
    pm = islev(tb, "static func payMetni(")
    if ("SKP18PiyasaSayimi.payMetni(onizleme?.piyasaPayi?.oran(o), dil: dil)" not in tb or '"sk.train.p16.tablo.pay"' not in tb
            or "guard let v, v.isFinite, v >= 0, v <= 1 else" not in pm or len(re.findall(r"\* 100\b", tb)) != 1 or not re.search(r"\* 100\b", pm)):
        yasa["K"].append("X132: PAY sütunu sunucunun `piyasaPayi`sından değil ya da oran istemcide türetiliyor / aralık denetimsiz")
    kr = yorumsuz(oku(KARNE, yasa))
    kk2 = yorumsuz(oku(KALIP_KARNE, yasa))
    sk = yorumsuz(oku(SKKARNE, yasa))
    if 'case "P18": SKP18Karnesi(karne: karne, seferAcik: seferAcik, seferId: seferId)' not in kk2 or '"P16", "P18"]' not in kk2:
        yasa["K"].append("P18 karnesi `SKKalipKarnesi`nde çizilmiyor")
    if "SKTrainAkisKarnesi(.nesne(karne))" not in kr or "t.sureSatiri?.metin([:])" not in kr or 'k?.tur.rozet == "SURESI_DOLDU"' not in kr:
        yasa["K"].append("P18 karnesi sunucunun `{tur, ders}`ini / SURESI_DOLDU rozetini ve süre satırını okumuyor")
    if "ders?.kart.kalip == .akis" not in islev(sk, "private var rejim: Bool"):
        yasa["K"].append("P18 karnesinde para satırı (brüt/ücret/net) çiziliyor — `akis` parasız bayrakta değil")
    if 'k["tur"]?.nesneDegeri?["cumle"]?.dizi' not in islev(sk, "private var cumleler:"):
        yasa["K"].append("P18 karne cümlesi tur cümlesinden değil")
    # X63: geçici «—» kalktı — okuma adı `etiket`, dağılım `onEtiket` ortak biçimleyicide (`sk_p07_karne_guard` swiftc vektörleri).
    if "x63Beklet" in p or not re.search(r"return ana\.compactMap\(SKCumleSatiri\.init\)\s*\n\s*\}", islev(sk, "private var cumleler:")):
        yasa["K"].append("X63: P18 karne cümlesi hâlâ geçici «—» süzgecinden geçiyor (etiket/onEtiket çizilmez)")
    vd = islev(p, "static func voidDipnotu(")
    if 'case .offline?: return AppLocale.t("sk.train.p18.void.offline"' not in vd:
        yasa["K"].append("X63: P18 VOID offline dipnotu kendi satırını (`p18.void.offline`) değil başka dersin satırını kullanıyor")
    if "k.voidNeden == .nodata ?" not in islev(p, "static func defterSozu("):
        yasa["K"].append("defterde offline VOID «VOID · NO DATA» diye yazılıyor")
    if "SKP18Sunum.okumaAdi(" not in e or "o?.anahtar" not in islev(p, "static func okumaAdi("):
        yasa["K"].append("okuma adı sunucunun anahtarından değil")


def sozluk(yasa: dict[str, list[str]], kod: str) -> int:
    anahtarlar = sorted(set(re.findall(r'"(sk\.train\.[A-Za-z0-9_.]+)"', kod)))
    if not anahtarlar:
        yasa["V1"].append("ekranda dil anahtarı bulunamadı")
        return 0
    for d, p in STRINGS.items():
        try:
            metin = p.read_text(encoding="utf-8")
        except OSError:
            yasa["V1"].append(f"{d} Localizable.strings yok")
            continue
        var = set(re.findall(r'^"([^"]+)"\s*=', metin, flags=re.M))
        for a in anahtarlar:
            if a not in var:
                yasa["S"].append(f"{d}: `{a}` Localizable.strings'te yok")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]], kok: Path, probe_kod: str) -> None:
    try:
        arayuz = (kok / SRV_ARAYUZ).read_text(encoding="utf-8")
        sema = (kok / SRV_SEMA).read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"Server dosyası okunamadı: {e}")
        return
    for kod in ("PENCERE_KULLANILDI", "KART_ACIK"):
        if not re.search(rf"^\s*{kod}: 409,", arayuz, flags=re.M):
            yasa["R"].append(f"Server `TRAIN_HATA_HTTP` `{kod}: 409` yok")
    m = re.search(r"AKIS_KART_DURUMLARI\s*=\s*\[([^\]]*)\]", sema)
    srv = re.findall(r"'([A-Z_]+)'", m.group(1)) if m else []
    pm = re.search(r"enum SKTrainAkisKartDurumu[^{]*\{\s*case ([^\n]+)", probe_kod)
    prb = [x.strip() for x in pm.group(1).split(",")] if pm else []
    if not srv or srv != prb:
        yasa["R"].append(f"`AKIS_KART_DURUMLARI` {srv} ≠ probun enum'u {prb}")
    for d, yol in SRV_I18N.items():
        try:
            metin = (kok / yol).read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"Server {d} i18n okunamadı: {e}")
            continue
        for a in ("hata.PENCERE_KULLANILDI", "hata.KART_ACIK", "p18.sure.hatirlat", "p18.sure.kapandi"):
            if f'"{a}"' not in metin:
                yasa["R"].append(f"Server {d} i18n `{a}` yok")


def istem_566(yasa: dict[str, list[str]], ekran: str, servis: str) -> str:
    """566 (P18 açılışta yanlış OFFLINE): istem sınıfı + kapı görevin anahtarından + istek görevden ayrı + geri çekilme.
    Saf `TRAIN-ISTEM-SAF` bloğunu döndürür (probe'a eklenir); yoksa V1."""
    e = yorumsuz(ekran)
    s = yorumsuz(servis)
    blok = ""
    if servis.count(ISTEM_BAS) == 1 and servis.count(ISTEM_SON) == 1 and servis.index(ISTEM_BAS) < servis.index(ISTEM_SON):
        blok = servis[servis.index(ISTEM_BAS):servis.index(ISTEM_SON)]
    else:
        yasa["V1"].append("SKTrainServisi `TRAIN-ISTEM-SAF` bloğu yok (istem sınıfı ölçülemedi)")
    ik = islev(s, "private func istek<")
    i_g, i_is, i_ag, i_t = ik.find("istekGovdesi(e, govde: govde, basliklar: basliklar)"), \
        ik.find("if SKTrainIstem.cikmadi(error) { throw SKTrainHatasi.istemde }"), \
        ik.find("if case .network(let u)? = error as? APIError, SKTrainIstem.cikmadi(u) { throw SKTrainHatasi.istemde }"), \
        ik.rfind("throw error")
    if not (0 <= i_ag < ik.find("if SKTrainIstem.oturumYok(error) { throw SKTrainHatasi.hesapGerekli }") < i_t):
        yasa["K"].append("566: oturumsuz jeton (ağa çıkmayan istek) «ulaşılamadı»ya (OFFLINE) düşüyor, hesap gerekli değil")
    if "    case istemde\n" not in servis or not (0 <= i_g < i_is < i_t and i_g < i_ag < i_t) \
            or "if let h = e as? SKTrainHatasi { return h }" not in islev(s, "static func sinifla(_ e: Error)"):
        yasa["K"].append("566: iptal edilen istek `istemde` sınıfına değil «ulaşılamadı»ya (OFFLINE) düşüyor")
    if 'case .istemde:       return ("errors.api.requestStopped",' not in s:
        yasa["K"].append("566: `istemde` satırı kendi anahtarında (`errors.api.requestStopped`) değil")
    for d, p in STRINGS.items():
        if not re.search(r'^"errors\.api\.requestStopped"\s*=', oku(p, yasa), flags=re.M):
            yasa["S"].append(f"566: {d} `errors.api.requestStopped` Localizable.strings'te yok")
    if "var yinelenir: Bool { self == .ulasilamadi || self == .istemde || self == .sinirli || self == .eszamanli }" not in s:
        yasa["K"].append("566: `yinelenir` geçici sonuçları (ağ · istemde · 429 · eşzamanlı) saymıyor")
    il = islev(s, "private static func ilkDeger<")
    i_d, i_c, i_t = il.find("for try await v in p.values { return v }"), il.find("try Task.checkCancellation()"), il.find("throw URLError(.cannotParseResponse)")
    if not (0 <= i_d < i_c < i_t):
        yasa["K"].append("566: `ilkDeger` iptali «çözülemeyen cevap»a çeviriyor (iptal `CancellationError` olarak yükselmeli)")
    if ".task(id: acmaAnahtari) { [acmaAnahtari] in" not in e or "await kendiligindenKart(acmaAnahtari)" not in e \
            or "yeniden: yenidenDeneme)" not in e:
        yasa["K"].append("566: açma görevi kendi anahtarını (yeniden deneme sayacı dahil) kendiliğinden karta vermiyor")
    kk = islev(e, "private func kendiligindenKart(_ a: AcmaAnahtari)")
    if "SKP18Kapi.kartAcilir(seferAcik: a.acik, okumaDustu: a.okumaDustu, etkinVar: a.etkinVar," not in kk \
            or "kartlarW: a.kartlarW, pencere: a.pencere, denenen: denenen)" not in kk or "guard let sym = a.sembol," not in kk:
        yasa["K"].append("566: kart kapısı canlı durumdan okunuyor (iptal edilmiş eski görev yeni pencereyi dener)")
    if "let h = await Task { await baglam.turAc(govde) }.value" not in kk:
        yasa["K"].append("566: kart isteği görünüm görevine bağlı (anahtar değişince istek yarıda iptal edilir)")
    i_g = kk.find("SKP18Kapi.kartGeriCekilme(yinelenir: h?.yinelenir ?? false, deneme: n)")
    i_s, i_r, i_y = kk.find("try? await Task.sleep(for: .seconds(bekle))"), kk.find("denenen.remove(w)"), kk.find("yenidenDeneme += 1")
    if not (0 <= i_g < i_s < i_r < i_y) or "denemeler[w] = n" not in kk:
        yasa["K"].append("566: geçici sonuçta aynı pencere geri çekilerek yeniden denenmiyor")
    st = islev(yorumsuz(oku(PARCA, yasa)), "static func saat(_ ms: Int")
    if "saatDilimi: TimeZone = .current" not in st or "f.timeZone = saatDilimi" not in st or "UTC" in st \
            or 'f.dateFormat = "HH:mm"' not in st:
        yasa["K"].append("566: P18 pencere saati cihazın yerel `HH:mm`'i değil")
    tz = islev(yorumsuz(oku(OYN, yasa)), "private func tazele(_ id: String)")
    i_h, i_i, i_y = tz.find("let h = SKTrainHatasi.sinifla(error)"), tz.find("if h == .istemde { return false }"), tz.find("okumaHatasi = h")
    if not (0 <= i_h < i_i < i_y):
        yasa["K"].append("566: iptal edilen okuma `okumaHatasi` yazıyor (P18 kartı OFFLINE'a döner)")
    return blok


def x195(yasa: dict[str, list[str]], ekran: str, parca: str, probe_kod: str) -> None:
    """X195 · X196 (2026-11-13): PENCERE kartında şerit + «This window» tek kuraldan; BOUGHT / SOLD aynı sabit hanede."""
    if "SKP18Kapi.seritNoktalari(kart:" not in ekran or re.search(r"if let k = etkin \{ return k\.seri \}", ekran):
        yasa["K"].append("X195 şerit `SKP18Kapi.seritNoktalari`dan değil (PENCERE kartında şerit boş kalır)")
    if "if SKP18Kapi.buPencereGorunur(etkinDurum: etkin?.durum), seferAcik" not in ekran or "if etkin == nil, seferAcik" in ekran:
        yasa["K"].append("X195 «This window» `buPencereGorunur`dan değil (kart PENCERE iken gizlenir)")
    # X196 → KARAR 158 (a): ALINAN / SATILAN iki ekranda tek kural — adet kısa biçimi, hane çiftin büyüğünden.
    if "alinanSatilan: SKP18Kapi.alinanSatilan(o.alinan, o.satilan, dil: dil)," not in parca \
            or "let c = SKSayi.kisaAdetCifti(a, s, dil: dil)" not in parca:
        yasa["K"].append("X196/KARAR 158 a: ALINAN / SATILAN `SKSayi.kisaAdetCifti`den değil (çiftte iki hane: `412 / 99,10`)")
    # X224 (KARAR 158 b, c): üç hücre + çip 2. satırı + canlı fiyat; pencere yalnız şimdiki pencereninse.
    if 'SKP18Uclusu(atr: izlemeSatiri(s)?.atr, fiyat: canliFiyatlar[SKTerminalBeslemeSaati.temizle(s)],' not in ekran \
            or "hacim: gecerliPencere(s)?.hacim)" not in ekran:
        yasa["K"].append("X224 üç hücre (RANGE UNIT · PRICE · WINDOW VOL.) ekranda değil ya da kaynakları yanlış")
    ucl = parca[parca.find("struct SKP18Uclusu"):parca.find("// MARK: - Fark şeridi")]
    if 'AppLocale.t("sk.train.p16.aralikBirim"' not in ucl or 'AppLocale.t("sk.train.p15.fiyat"' not in ucl \
            or 'AppLocale.t("sk.train.p18.pencereHacmi"' not in ucl or "hacim.map { SKSayi.kisaAdet($0, dil: dil) }" not in ucl \
            or "atr.map { SKSayi.fark($0, referans: fiyat, dil: dil) }" not in ucl:
        yasa["K"].append("X224 üç hücrenin sözü / biçimi P16 yolundan değil (aralikBirim · p15.fiyat · pencereHacmi · kisaAdet)")
    if "altSatir: cipAltSozu(s)" not in ekran or 'case .cagri: return AppLocale.t("sk.train.p18.cagri.kisa", value: "CALL")' not in ekran \
            or "SKP18Kapi.cipAlti(sembol: sembol, cagriSym: cagriSym, dX: gecerliPencere(sembol)?.dX)" not in ekran \
            or "let cagriSym = etkin?.durum == .CAGRI ? etkin?.sym : nil" not in ekran:
        yasa["K"].append("X224 çip 2. satırı `SKP18Kapi.cipAlti`dan değil (CALL / dX 0 hane / «—»)")
    if "guard let p = izlemeSatiri(sembol)?.pencere, SKP18Kapi.pencereGecerli(p.W, simdiW: pencere) else { return nil }" not in ekran:
        yasa["K"].append("X224 pencere ölçüsü şimdiki pencereye bağlı değil (eski pencere ölçüsü gösterilir)")
    if "marketPriceUpdates" not in ekran or "canliFiyatGuncelle(fiyatlar)" not in ekran:
        yasa["K"].append("X224 PRICE canlı tikten değil")
    # X211: DELTA · SHARE tek kuraldan (`SKP18Kapi.farkPayi`), hanesi tek SABİT tam sayı (pilot `pcS(dX*100,0)`).
    if "fark: SKP18Kapi.farkPayi(o.dX, dil: dil)," not in parca:
        yasa["K"].append("X211 DELTA · SHARE `SKP18Kapi.farkPayi`dan değil (değişken hane: `-13%` / `-10.6%`)")
    if not re.search(r"static let farkHanesi = 0\n", parca) \
            or "SKSayi.yuzde(dX * 100, dil: dil, hane: farkHanesi)" not in parca:
        yasa["K"].append("X211 `farkPayi` sabit `farkHanesi = 0` ile biçimlemiyor (pilot `pcS(dX*100,0)`)")
    if re.search(r"SKSayi\.yuzde\([^\n]*dX[^\n]*hane: \d+\.\.\.", parca + ekran):
        yasa["K"].append("X211 fark yüzdesi değişken hanede (`hane: a...b`) biçimleniyor")
    # X210 (KARAR 155 b ruhu): SIRADAKİ seçimi sefer sürdükçe yeniden açılışta korunur; tek kural `SKP18Kapi`, tek erişim
    # `SKP18SecimKaydi`; sefer bitince oyuncu karneyi gördüğünden silme karnede de.
    karne18 = oku(KARNE, yasa)
    kk = oku(KALIP_KARNE, yasa)
    if "_secili = State(initialValue: kayitliSecim(seferId: baglam.sefer.id))" not in ekran \
            or "SKP18SecimKaydi.oku(seferId: seferId, seferAcik: seferAcik, semboller: semboller)" not in ekran:
        yasa["K"].append("X210 açılışta seçim yerel kayıttan dönmüyor (yeniden açılınca SIRADAKİ sıfırlanır)")
    if not re.search(r"\.onChange\(of: secili\) \{ _, yeni in\n[^\n]*\n\s*guard let yeni, seferAcik else \{ return \}\n\s*"
                     r"SKP18SecimKaydi\.yaz\(seferId: baglam\.sefer\.id, sembol: yeni\)", ekran):
        yasa["K"].append("X210 seçim yazılınca bu seferin kaydına yazılmıyor")
    if ".task(id: SecimKaydiAnahtari(sefer: baglam.sefer.id, acik: seferAcik))" not in ekran \
            or "SKP18SecimKaydi.temizle(seferId: baglam.sefer.id, seferAcik: seferAcik)" not in ekran:
        yasa["K"].append("X210 ekranda sefer kapanınca kayıt silinmiyor")
    if "if let seferId { SKP18SecimKaydi.temizle(seferId: seferId, seferAcik: seferAcik) }" not in karne18 \
            or 'case "P18": SKP18Karnesi(karne: karne, seferAcik: seferAcik, seferId: seferId)' not in kk:
        yasa["K"].append("X210 karnede sefer bitince kayıt silinmiyor (sefer bitince ekran değil karne görünür)")
    erisim = parca[parca.find("enum SKP18SecimKaydi"):]
    if "SKP18Kapi.kayitliSecim(UserDefaults.standard.string(forKey: SKP18Kapi.secimAnahtari)" not in erisim \
            or "SKP18Kapi.secimKaydi(seferId: seferId, sembol: sembol), forKey: SKP18Kapi.secimAnahtari)" not in erisim \
            or "if SKP18Kapi.secimKaydiSilinir(d.string(forKey: SKP18Kapi.secimAnahtari), seferId: seferId, seferAcik: seferAcik) {" not in erisim:
        yasa["K"].append("X210 `SKP18SecimKaydi` kuralı `SKP18Kapi`dan almıyor")
    if "secili = kayitliSecim(seferId: yeni)" not in ekran or re.search(r"\n\s*secili = nil\n", ekran) \
            or "UserDefaults" in ekran + karne18 or (parca + ekran + karne18).count("removeObject(forKey: SKP18Kapi.secimAnahtari)") != 1:
        yasa["K"].append("X210 seçim kendiliğinden siliniyor ya da kayda `SKP18SecimKaydi` dışından dokunuluyor")
    # X200 (KARAR 155): çip her an dokunulur, seçimi tek kural yazar; seçim kartın sembolüne geri çekilmez.
    if "secili = SKP18Kapi.cipDokunusu(dokunulan: s)" not in ekran or "if etkin == nil { secili = s }" in ekran \
            or ".allowsHitTesting(etkin == nil)" in ekran or "SKP18Kapi.cipHali(sembol: s, etkinSym: etkin?.sym" not in ekran:
        yasa["K"].append("X200 çip kart açıkken seçmiyor ya da `SKP18Kapi.cipHali/cipDokunusu`dan değil (bütün kartlar BTC)")
    i_cip = ekran.find("private var sembolCipleri")
    cip_blok = ekran[i_cip:ekran.find("// MARK:", i_cip)] if i_cip >= 0 else ""
    if not cip_blok or "etkin == nil" in cip_blok or "allowsHitTesting" in cip_blok \
            or not re.search(r"\{\s*\n\s*secili = SKP18Kapi\.cipDokunusu\(dokunulan: s\)\s*\n\s*\}", cip_blok):
        yasa["K"].append("X200 çip dokunuşu koşullu ya da kapalı (kart açıkken seçim yazılmaz)")
    if re.search(r"secili\s*=\s*[^\n]*\.sym\b", ekran):
        yasa["K"].append("X200 seçim kartın sembolüne geri çekiliyor (KARAR 155 b: kalıcı)")
    if "SKP18Kapi.grafikSembolu(etkinSym: etkin?.sym" not in ekran or "SKP18Kapi.acmaSembolu(secili: secili" not in ekran:
        yasa["K"].append("X200 grafik/açma sembolü `SKP18Kapi`dan değil")
    if 'siradaki: hal == .siradaki ? AppLocale.t("sk.train.p18.siradaki", value: "NEXT") : nil' not in ekran:
        yasa["K"].append("X200 SIRADAKİ rozeti `sk.train.p18.siradaki`den değil")
    mm = re.search(r"struct SKTrainAkisSeritNoktasi: Decodable, Equatable \{\s*let dakikaMs: Int\s*let birikimli: Double\?\s*\}",
                   oku(TRAIN / "SKTrainModelleri.swift", yasa))
    pm = re.search(r"struct SKTrainAkisSeritNoktasi: Equatable \{\s*let dakikaMs: Int\s*let birikimli: Double\?\s*\}", probe_kod)
    if not (mm and pm):
        yasa["R"].append("X195 `SKTrainAkisSeritNoktasi` alanları model ↔ probe birebir değil")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        kok = ortak_kok("ev")
        (kok / SRV_SEMA).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    parca = oku(PARCA, yasa)
    saf = saf_blok(parca) if parca else None
    if not saf:
        print("🔴 ÖLÇÜLEMEDİ: SKP18Parcalari.swift / P18-SAF bloğu yok")
        return 2
    ekran = oku(EKRAN, yasa)
    oyn = oku(OYN, yasa)
    servis = oku(SERVIS, yasa)
    probe_kod = PROBE.read_text(encoding="utf-8") if PROBE.is_file() else ""
    kablo(yasa, ekran, parca, oyn, servis)
    # Vitrin YALNIZ DEBUG (orkestra 11-08): `p18.vitrin|<hal>` etiketi ve fikstür oyuncu build'inde (Release) derlenmez.
    for vd in (TRAIN / "SKP18Vitrini.swift", TRAIN / "SKP18VitrinFiksturu.swift"):
        vk = [l for l in oku(vd, yasa).splitlines() if l.strip() and not l.lstrip().startswith("//")]
        if not vk or vk[0].strip() != "#if DEBUG" or vk[-1].strip() != "#endif" \
                or sum(l.strip().startswith("#if") for l in vk) != sum(l.strip() == "#endif" for l in vk):
            yasa["K"].append(f"{vd.name} baştan sona `#if DEBUG` içinde değil (vitrin etiketi Release'e sızar)")
    ac = oku(UYG / "Coordinators" / "AppCoordinator.swift", yasa)
    i = ac.find("if SKP18Vitrini.acik {")
    onu = ac[:i]
    if i < 0 or onu.rfind("#if DEBUG") < max(onu.rfind("#endif"), 0) or ac.find("#endif", i) < 0:
        yasa["K"].append("AppCoordinator `-sk_p18_vitrin` kancası `#if DEBUG` içinde değil")
    n_anahtar = sozluk(yasa, ekran + "\n" + parca + "\n" + oku(KARNE, yasa))
    sunucu(yasa, kok, probe_kod)
    x195(yasa, ekran, parca, probe_kod)
    istem = istem_566(yasa, ekran, servis)
    n_iddia = probe(yasa, saf + "\n" + istem)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p18_akis_guard: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    print(f"✅ sk_p18_akis_guard: {len(YASALAR)} yasa yeşil · probe {n_iddia} iddia · {n_anahtar} anahtar EN+TR (Server {kok.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
