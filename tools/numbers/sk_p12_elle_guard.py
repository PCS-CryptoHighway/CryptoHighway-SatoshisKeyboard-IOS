#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
P12 ELLE KAPATMA NÖBETİ — iOS I-P12a (P12-PLAN §2 kare 2–3 · §2.1 · §3 «iOS kip koşulu» d1 E4 · I-P12a kabulü)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P12 «Loss mirror» oyuncuya tek karar verir: açık turu ŞİMDİ KAPAT ya da TUT. Pilot D5-b: iki seçenek EŞİT ağırlıkta görünür
 (aynı sınıf, aynı boy, aynı kilit; TUT hiçbir şey yollamaz). Kip yalnız ders sabitlerinden doğar ve eski kiplerin dalları
 bayt bayt kalır. Bu nöbet bunları DAVRANIŞLA (swiftc) ve kablo metniyle ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K  KİP (swiftc) — `SKKalipTpSlTur.kip` + `p12Kipi` + `p12YasakAdlar` AYNEN derlenir; girdi Server'ın GERÇEK ders
     sabitleri: p01 → p01 · p05 → p05 · p11 (TP_KAT'lı) → p11 · p12 → p12 · p12 ∪ {yasak ad} → nil (FLAG_MS hariç: P05 dalı
     bayt bayt, → p05) · p12 ELLE_KAPANIS 0 / SL_ATR 0 / TP_KAT yok → nil. Sıra p01 → p11 → p12 → p05. Eski dallar: taban
     `b5326027` kip gövdesi = bugünkü gövde − tek `p12Kipi` satırı (bayt bayt).
  H  HÂL (swiftc, `P12A-SAF`) — ara hâl tablosu (offline cevap önce · canlı yok → besleme canlıysa kayıttan okunuyor, değilse
     OFFLINE · istek → kapanıyor · yoksa açık) · çiftin TEK kilidi (yalnız açık ∧ meşgul değil) · karar cevabı (ROUND_CLOSED
     → yenile, satır yok · MARKET_OFFLINE → OFFLINE · öteki → hata) · «Son tur, sonrası» (Server fikstürünün üç `sonTur`u:
     vardı + süre = `sonraMs − t1` sn aşağı · izleniyor · okunamadı; HAND değil / tanınmayan `sonra` → henüz yok).
  C  ÇİFT — `SKP12KararCifti`: iki tuş TEK `ortak(` görünümünden (etiket · VoiceOver · eylem dışı parametre ortak), kilit tek
     `acik` · VoiceOver P12 anahtarları · TUT eylemi yalnız `SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi)` (istek yok,
     durum yok; ŞİMDİ KAPAT'ın basışı oynatıcının `kararVer`inde aynı ses — §3 ders 14) · ŞİMDİ KAPAT
     `baglam.kararVer(t.id, SKTrainP12Istek.kapatKarari)` = `{islem:"kapat"}` · terminal/P08 kapat sözü P12'de yok.
  R  CEVAP — `p12Kapat`: kabul + yenile → satır nil · OFFLINE → `p12OfflineCevap` (yeni canlı anında kalkar) · öteki →
     `kararHatasi` · meşgulken ikinci istek yok.
  A  ARA HÂLLER — START kilidi (ATR/plan yok → LOADING · canlı yok → OFFLINE, `p12OnizlemeHali` → `SKP01Sunum.tus`) · kapanan turun bileti (pilot kare 3 `tk = S.last`: ELLE KAPANDI · TUTMA `sureS` · NET · kapandı notu) · tur öncesi önizleme P01 ritmi (5 sn, `p12Onizleme`, boş sorgu) · LOADING (`p12.yukleniyor`) · OFFLINE
     satırı · VOID satırı (`p12.turVoid`) · kapanıyor notu · kayıttan okunuyor (besleme) · rozet KAPANIYOR · tur kararı
     `SKTrainP12Istek.turKarari` (boş).
  D  DEFTER YOK — I-P12a P12 bloğu `SKP12Karnesi`'ni çizmez (tek sahip I-P12b).
  S  SÖZLÜK — P12 kare 2–3 kodunun her `sk.train.p12.*` anahtarı EN + TR + Server `train` kataloğunda (iOS'ta doğan yok).
  F  FİKSTÜR — `SKP12aGenislikFiksturu.swift` = `sk_p12a_375_fikstur_uret.py` çıktısı (bayt bayt) ve kaynağı Server
     çıktısı (`sk_p12a_fikstur.json` › `sunucu`); 375 ölçümü parçaları ekler.
  V  VAKUM — dosya / Server / swiftc yoksa ÖLÇÜLEMEDİ (2).

Mutasyon: `python3 tools/numbers/sk_p12_elle_mutasyon.py`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = Path(os.environ.get("SK_TRAIN_KOK") or BURASI.parents[1])
GIT_KOK = BURASI.parents[1]
sys.path.insert(0, str(BURASI.parent / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

TABAN = "b5326027"   # I-P12a dalının tabanı (I-P12b inişi): P01/P11/P05 kip dalları buradan bayt bayt
T = KOK / "CryptoHighway/SK/Train"
KALIP = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
KIP_BAS = "    private var kip: Kip? {\n"
P12_BAS, P12_SON = "    // MARK: - P12 · elle kapatma (I-P12a · kare 2–3)\n", "    // MARK: - P05 · işaret penceresi\n"
P12_SATIR = "        if Self.p12Kipi(s) { return .p12 }\n"


def oku(p: Path, v: list[str]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        v.append(f"okunamadı: {p}")
        return ""


def kip_govdesi(k: str) -> str | None:
    i = k.find(KIP_BAS)
    j = k.find("\n    }\n", i) if i >= 0 else -1
    return None if j < 0 else k[i + len(KIP_BAS):j + 1]


def dengeli(k: str, i: int) -> str:
    """`k[i]` `{` ise eşleşen `}`e dek."""
    d = 0
    for j in range(i, len(k)):
        d += {"{": 1, "}": -1}.get(k[j], 0)
        if d == 0:
            return k[i:j + 1]
    return ""


def islev(k: str, imza: str) -> str:
    i = k.find(imza)
    return "" if i < 0 else imza + dengeli(k, k.index("{", i + len(imza) - 1))


def swiftc(kod: str, v: list[str]) -> list[str] | None:
    with tempfile.TemporaryDirectory() as t:
        (Path(t) / "main.swift").write_text(kod, encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", str(Path(t) / "main.swift"), "-o", str(Path(t) / "k")],
                               capture_output=True, text=True, env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR}, timeout=600)
        except (OSError, subprocess.TimeoutExpired) as e:
            v.append(f"swiftc koşmadı: {e}")
            return None
        if r.returncode != 0:
            return ["DERLENMEDI " + " ".join(l for l in r.stderr.split("\n") if "error" in l)[:500]]
        return subprocess.run([str(Path(t) / "k")], capture_output=True, text=True, timeout=60).stdout.split("\n")


def swift_sabitler(d: dict) -> str:
    s = []
    for a, x in sorted(d.items()):
        x = x.get("deger") if isinstance(x, dict) else x
        if isinstance(x, (int, float)) and not isinstance(x, bool):
            s.append(f'"{a}": D(deger: .s({float(x)!r}))')
        elif isinstance(x, str):
            s.append(f'"{a}": D(deger: .metin({json.dumps(x)}))')
        else:
            s.append(f'"{a}": D(deger: .yok)')
    return "[" + ", ".join(s) + "]" if s else "[:]"


def main() -> int:
    y: dict[str, list[str]] = {k: [] for k in "KHCRADSFV"}
    v = y["V"]
    kalip = oku(KOK / KALIP, v)
    parca = oku(T / "SKP12Parcalari.swift", v)
    model = oku(T / "SKTrainModelleri.swift", v)
    olcum = oku(T / "SKP12GenislikOlcumu.swift", v)
    en = oku(KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings", v)
    tr = oku(KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings", v)
    srv = ortak_kok()
    ders = {}
    for d in ("p01", "p05", "p11", "p12"):
        try:
            ders[d] = json.loads((srv / f"src/content/sk/train/dersler/{d}.json").read_text(encoding="utf-8"))["sabitler"]
        except (OSError, KeyError, ValueError):
            v.append(f"Server {d}.json sabitleri okunamadı ({srv})")
    try:
        katalog = json.loads((srv / "src/content/sk/i18n/en/train.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        katalog = None
        v.append(f"Server train kataloğu okunamadı ({srv})")
    i, j = kalip.find(P12_BAS), kalip.find(P12_SON)
    blok = kalip[i:j] if 0 <= i < j else ""
    if not blok:
        v.append("P12 bloğu (`// MARK: - P12 · elle kapatma`) bulunamadı")

    # ── K · kip ──
    govde = kip_govdesi(kalip)
    taban = subprocess.run(["git", "-C", str(GIT_KOK), "show", f"{TABAN}:{KALIP}"], capture_output=True, text=True)
    tg = kip_govdesi(taban.stdout) if taban.returncode == 0 else None
    if govde is None or tg is None:
        v.append("kip gövdesi okunamadı (bugün ya da taban)")
    else:
        if govde.count(P12_SATIR) != 1 or govde.replace(P12_SATIR, "", 1) != tg:
            y["K"].append("P01/P11/P05 kip dalları tabandan bayt bayt değil ya da `p12Kipi` satırı tek değil")
        a, b, c = govde.find(".p11(P11Kurulum("), govde.find(P12_SATIR), govde.find('s["FLAG_MS"]')
        if not (0 <= a < b < c):
            y["K"].append("kip sırası p01 → p11 → p12 → p05 değil")
    yasak = re.search(r"static let p12YasakAdlar = \[([^\]]*)\]", kalip)
    yasak_adlar = re.findall(r'"([A-Z0-9_]+)"', yasak.group(1)) if yasak else []
    if sorted(yasak_adlar) != sorted(["TP_SL_MIN", "TP_SL_MAX", "TP_SL_ADIM", "TP_SL_VARSAYILAN", "FLAG_MS", "STOP_MIN",
                                      "STOP_MAX", "STOP_ADIM", "STOP_VARSAYILAN", "IVLER"]) or "TP_KAT" in yasak_adlar:
        y["K"].append(f"yasak ad listesi d1 E4 değil (TP_KAT ortak kalır): {yasak_adlar}")
    p12kipi = islev(kalip, "    static func p12Kipi(_ s: [String: SKTrainDersSabitiDTO]) -> Bool ")
    yapilar = "".join(islev(kalip, f"    struct {ad}: Equatable ") + "\n" for ad in ("P11Kurulum", "Izgara"))
    if not p12kipi or not yasak or "struct Izgara" not in yapilar:
        v.append("`p12Kipi` / `p12YasakAdlar` / kip yapıları kesilemedi")
    elif govde and len(ders) == 4:
        p12 = ders["p12"]
        vakalar = [("p01", ders["p01"], "p01"), ("p05", ders["p05"], "p05"), ("p11", ders["p11"], "p11"), ("p12", p12, "p12"),
                   ("p12-elle0", {**p12, "ELLE_KAPANIS": {"deger": 0}}, "nil"),
                   ("p12-sl0", {**p12, "SL_ATR": {"deger": 0}}, "nil"),
                   ("p12-tpkatyok", {k: x for k, x in p12.items() if k != "TP_KAT"}, "nil")]
        vakalar += [(f"p12+{a}", {**p12, a: {"deger": "1m,15m" if a == "IVLER" else 1}}, "p05" if a == "FLAG_MS" else "nil")
                    for a in yasak_adlar]
        kod = ("import Foundation\nenum Deger { case s(Double), metin(String), yok\n"
               "  var sayi: Double? { if case .s(let d) = self { return d }; return nil } }\n"
               "struct D { let deger: Deger }\ntypealias SKTrainDersSabitiDTO = D\n"
               "enum SKTrainGrafikSunum { static func aralik(_ s: String) -> String? { [\"1m\", \"15m\", \"1h\"].contains(s) ? s : nil } }\n"
               "struct K {\n  let s0: [String: D]\n" + yapilar
               + "  enum Kip { case p01(Izgara); case p11(P11Kurulum); case p12; case p05 }\n"
               + yasak.group(0).join(["  ", "\n"]) + p12kipi + "\n  var kip: Kip? {\n"
               + govde.replace("let s = baglam.ders.sabitler", "let s = s0") + "  }\n}\n"
               "func ad(_ k: K.Kip?) -> String { switch k { case .p01?: return \"p01\"; case .p11?: return \"p11\"; "
               "case .p12?: return \"p12\"; case .p05?: return \"p05\"; case nil: return \"nil\" } }\n"
               + "".join(f'print("{n}=" + ad(K(s0: {swift_sabitler(d)}).kip))\n' for n, d, _ in vakalar))
        cikti = swiftc(kod, v)
        if cikti is not None:
            gercek = dict(x.split("=", 1) for x in cikti if "=" in x)
            for n, _, bek in vakalar:
                if gercek.get(n) != bek:
                    y["K"].append(f"kip {n} = {gercek.get(n, cikti[:1])}, beklenen {bek}")

    # ── H · saf hâl tablosu ──
    m = re.search(r"// P12A-SAF:BAS\n(.*?)// P12A-SAF:SON", parca, re.S)
    saf = m.group(1) if m else ""
    if not saf:
        v.append("P12A-SAF bloğu yok")
    elif re.search(r"\b(SwiftUI|Color|View|AppLocale|SKSanalDolar)\b", saf):
        y["H"].append("saf blok Foundation dışı tür taşıyor")
    try:
        fk = json.loads((BURASI / "sk_p12a_fikstur.json").read_text(encoding="utf-8"))
        son = {x["ad"]: {**x["sonTur"], "t1": x["tur"]["sonuc"]["t1"]} for x in fk["kapanan"]}
    except (OSError, KeyError, ValueError):
        son = {}
        v.append("sk_p12a_fikstur.json okunamadı")
    if saf and son:
        def opt(x):
            return "nil" if x is None else (json.dumps(x) if isinstance(x, str) else repr(float(x)))
        def st(s):
            return (f"S.sonTur(i: {opt(s.get('i'))}, res: {opt(s.get('res'))}, cikis: {opt(s.get('cikis'))}, tp: {opt(s.get('tp'))}, "
                    f"sl: {opt(s.get('sl'))}, sonra: {opt(s.get('sonra'))}, sonraMs: {opt(s.get('sonraMs'))}, t1Ms: {opt(s.get('t1'))})")
        c, z, vd = son["sonraCozuldu"], son["izleniyor"], son["sonraVoid"]
        sure = int((c["sonraMs"] - c["t1"]) // 1000)
        iddialar = [
            ('S.acikHal(kapatIstegiMs: nil, canliVar: true, beslemeCanli: false, offlineCevap: false) == .acik', "açık"),
            ('S.acikHal(kapatIstegiMs: 5, canliVar: true, beslemeCanli: true, offlineCevap: false) == .kapaniyor', "istek → kapanıyor"),
            ('S.acikHal(kapatIstegiMs: 5, canliVar: false, beslemeCanli: true, offlineCevap: false) == .kayitOkunuyor', "canlı yok + besleme → kayıt"),
            ('S.acikHal(kapatIstegiMs: nil, canliVar: false, beslemeCanli: false, offlineCevap: false) == .cevrimdisi', "veri yok → OFFLINE"),
            ('S.acikHal(kapatIstegiMs: nil, canliVar: true, beslemeCanli: true, offlineCevap: true) == .cevrimdisi', "409 OFFLINE önce"),
            ('S.ciftAcik(acikTur: true, hal: .acik, mesgul: false)', "çift açık"),
            ('!S.ciftAcik(acikTur: true, hal: .acik, mesgul: true)', "meşgulken kilitli"),
            ('!S.ciftAcik(acikTur: false, hal: .acik, mesgul: false)', "tur yokken kilitli"),
            ('[S.AcikHal.kapaniyor, .kayitOkunuyor, .cevrimdisi].allSatisfy { !S.ciftAcik(acikTur: true, hal: $0, mesgul: false) }', "ara hâl 3·5·6 kilitli"),
            ('S.kararCevabi(turKapali: false, fiyatYok: false, hataVar: false) == .kabul', "kabul"),
            ('S.kararCevabi(turKapali: true, fiyatYok: false, hataVar: true) == .yenile', "ROUND_CLOSED → yenile"),
            ('S.kararCevabi(turKapali: false, fiyatYok: true, hataVar: true) == .cevrimdisi', "MARKET_OFFLINE → OFFLINE"),
            ('S.kararCevabi(turKapali: false, fiyatYok: false, hataVar: true) == .hata', "öteki → hata"),
            (f'{st(c)} == .vardi(i: {c["i"]}, cikis: {float(c["cikis"])!r}, seviye: "{c["sonra"]}", sureSn: {sure})', "vardı + süre"),
            (f'{st(z)} == .izleniyor(i: {z["i"]}, cikis: {float(z["cikis"])!r}, tp: {float(z["tp"])!r}, sl: {float(z["sl"])!r})', "izleniyor"),
            (f'{st(vd)} == .okunamadi(i: {vd["i"]})', "okunamadı"),
            (f'{st({**c, "res": "TP"})} == .yok', "HAND değil → yok"),
            (f'{st({**c, "sonra": "XX"})} == .yok', "tanınmayan sonra → yok"),
            (f'{st({**c, "t1": None})} == .vardi(i: {c["i"]}, cikis: {float(c["cikis"])!r}, seviye: "{c["sonra"]}", sureSn: nil)', "t1 yok → süre —"),
            ('S.sonraSuresi(sonraMs: 1_000, t1Ms: 2_000) == nil', "ters sıra → —"),
            ('S.sonraSuresi(sonraMs: 62_999, t1Ms: 1_000) == 61', "aşağı yuvarlar"),
        ]
        kod = ("import Foundation\n" + saf + "typealias S = SKP12Sunum\n"
               + "".join(f'print(({a}) ? "OK" : "KO {ad}")\n' for a, ad in iddialar))
        cikti = swiftc(kod, v)
        if cikti is not None:
            ko = [x for x in cikti if x.startswith("KO") or x.startswith("DERLENMEDI")]
            if ko or sum(x == "OK" for x in cikti) != len(iddialar):
                y["H"].append("; ".join(ko[:4]) or f"{sum(x == 'OK' for x in cikti)}/{len(iddialar)} iddia")

    # ── C · çift ──
    cift = islev(parca, "struct SKP12KararCifti: View ")
    ortak = islev(cift, "    private func ortak(etiket: String, vo: String, eylem: @escaping () -> Void) -> some View ")
    if cift.count("ortak(etiket:") != 3 or ortak.count("SKAksiyonTusu(") != 1 or "acik: acik," not in ortak \
            or "basildi: eylem)" not in ortak or ".accessibilityLabel(Text(verbatim: vo))" not in ortak or "etiket: etiket" not in ortak:
        y["C"].append("ŞİMDİ KAPAT / TUT tek `ortak` görünümünden değil (boy/rol/kilit ayrışabilir)")
    for a in ('"sk.train.p12.kapat"', '"sk.train.p12.tut"', '"sk.train.p12.kapat.a11y"', '"sk.train.p12.tut.a11y"'):
        if a not in cift:
            y["C"].append(f"çiftte {a} yok")
    if "tut: { SKTrainRolSunum.cal(SKTrainRolSunum.basisSesi) })" not in blok:
        y["C"].append("TUT eylemi yalnız basış sesi değil (istek/durum değişikliği olmamalı)")
    if "kapat: { Task { await p12Kapat(t) } }," not in blok or "acik: SKP12Sunum.ciftAcik(acikTur: true, hal: hal, mesgul: mesgul)," not in blok:
        y["C"].append("ŞİMDİ KAPAT kablosu ya da çiftin tek kilidi değişti")
    if 'static let kapatKarari: [String: SKHamJSON] = ["islem": .metin("kapat")]' not in model \
            or "static let turKarari: [String: SKHamJSON] = [:]" not in model:
        y["C"].append("`SKTrainP12Istek` gövdeleri Server sözleşmesi değil (`{}` · `{islem:\"kapat\"}`)")
    if re.search(r"sk\.terminal\.poz\.kapat|sk\.train\.p08\.kapat", blok + parca):
        y["C"].append("P12 ekranında terminal/P08 kapat sözü okunuyor")

    # ── R · karar cevabı ──
    kapat = islev(blok, "    private func p12Kapat(_ t: SKTrainTurDTO) async ")
    if not re.search(r"guard !mesgul else \{ return \}\s*mesgul = true\s*let h = await baglam\.kararVer\(t\.id, SKTrainP12Istek\.kapatKarari\)", kapat) \
            or "case .kabul, .yenile: kararHatasi = nil" not in kapat \
            or not re.search(r"case \.cevrimdisi:\s*kararHatasi = nil\s*p12OfflineCevap = true", kapat) \
            or "case .hata: kararHatasi = h" not in kapat \
            or "SKP12Sunum.kararCevabi(turKapali: h == .turKapali, fiyatYok: h == .fiyatYok, hataVar: h != nil)" not in kapat:
        y["R"].append("`p12Kapat` cevap eşlemesi değişti (ROUND_CLOSED satır yok · OFFLINE ara hâl 3 · tek istek)")
    if ".onChange(of: p12CanliAni) { _, _ in p12OfflineCevap = false }" not in kalip:
        y["R"].append("409 OFFLINE ara hâli yeni canlı fiyatla kalkmıyor")

    # ── A · ara hâller ──
    for a, ad in (("SKTrainServisi.ortak.p12Onizleme(seferId: baglam.sefer.id)", "önizleme ucu"),
                  ("guard case .p12? = kip, surenTur == nil, baglam.sefer.durum == .acik else { return false }", "önizleme kapısı"),
                  ('bekleniyorMetni: AppLocale.t("sk.train.p12.yukleniyor", value: "LOADING")', "LOADING"),
                  ("SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)", "OFFLINE satırı"),
                  ('AppLocale.t("sk.train.p12.turVoid"', "VOID satırı"),
                  ("SKTerminalBeslemeOkuyucu(sembol: SKTerminalBeslemeSaati.temizle(t.sembol))", "besleme ayrımı"),
                  ('"sk.train.p12.yol.kapaniyor"', "rozet KAPANIYOR"),
                  ("baglam.turAc(SKTrainP12Istek.turKarari)", "tur kararı boş"),
                  ("case .p12:\n                p12Karti", "kip → kart"),
                  ("SKP12KapananBilet(sonuc: s, netP1x: net, dolum: son.dolumlar.first)", "kapanan tur bileti (pilot kare 3 `tk = S.last`)")):
        if a not in blok + kalip:
            y["A"].append(f"{ad} yok")
    kb = islev(parca, "struct SKP12KapananBilet: View ")
    if 'res == "HAND" ? AppLocale.t("sk.train.p12.elleKapandi"' not in kb or 'AppLocale.t("sk.train.p12.kapandi"' not in kb \
            or "deger: sureS.map(SKM3Bicim.gecen)" not in kb or "Text(verbatim: SKP12Bicim.pnl(netP1x))" not in kb:
        y["A"].append("kapanan bilet: rozet ELLE KAPANDI · TUTMA `sureS` · NET · «… fiyatından kapandı» notu eksik")
    # Ara hâl 2 · 3 (START kilidi): önizleme hâli → P01 tuş tablosu (`SKP01Sunum.tus`: bekleniyor → LOADING, fiyatYok → OFFLINE;
    # ikisi de basılmaz). ATR ya da plan yokken `.canli` dönerse START açılır.
    if "if let o = p12Onizleme { return o.canli == nil ? .fiyatYok : (o.atr == nil || o.plan == nil ? .bekleniyor : .canli) }" not in kalip \
            or "private var p12Tus: SKP01Sunum.Tus { tpSlTus(p12OnizlemeHali) }" not in kalip \
            or "SKP01Tusu(tus: p12Tus, mesgul: mesgul,\n" not in blok:
        y["A"].append("START kilidi: ATR/plan yok → LOADING (ara hâl 2) · canlı yok → OFFLINE (ara hâl 3) tablodan değil")
    if 'case .kapaniyor: return AppLocale.t("sk.train.p12.kapaniyor"' not in parca:
        y["A"].append("ara hâl 6 notu yok")

    # ── D · defter yok ──
    if "SKP12Karnesi" in blok or "SKP12Karnesi" in parca:
        y["D"].append("I-P12a bloğu defter/aynayı çiziyor (tek sahip I-P12b)")

    # ── S · sözlük ──
    anahtarlar = sorted(set(re.findall(r'"(sk\.train\.p12\.[\w.]+)"', blok + parca)))
    if not anahtarlar:
        v.append("P12 anahtarı bulunamadı")
    for a in anahtarlar:
        if f'"{a}" =' not in en or f'"{a}" =' not in tr:
            y["S"].append(f"{a} EN/TR'de yok")
        if katalog is not None and a.removeprefix("sk.train.") not in katalog:
            y["S"].append(f"{a} Server `train` kataloğunda yok (iOS'ta doğan söz)")

    # ── F · fikstür ──
    sys.path.insert(0, str(BURASI))
    try:
        import sk_p12a_375_fikstur_uret as u
        if (T / "SKP12aGenislikFiksturu.swift").read_text(encoding="utf-8") != u.swift():
            y["F"].append("SKP12aGenislikFiksturu.swift üretecin çıktısı değil (elle düzenlenmiş ya da bayat)")
        if not json.loads(u.KAYNAK.read_text(encoding="utf-8")).get("sunucu", "").startswith("Server "):
            y["F"].append("fikstürün kaynağı Server değil")
    except (OSError, ImportError, KeyError, ValueError) as e:
        v.append(f"fikstür üreteci koşmadı: {e}")
    if "p += SKP12aGenislikParcalari.parcalar()" not in olcum:
        y["F"].append("375 ölçümü I-P12a parçalarını eklemiyor")

    if v:
        print("⚠️ sk_p12_elle ÖLÇÜLEMEDİ:\n  " + "\n  ".join(v))
        return 2
    kirmizi = [f"{k}: {x}" for k in "KHCRADSF" for x in y[k]]
    if kirmizi:
        print("🔴 sk_p12_elle:\n  " + "\n  ".join(kirmizi))
        return 1
    print(f"✅ sk_p12_elle: K kip (swiftc, Server sabitleri, {len(yasak_adlar)} yasak ad, eski dallar taban {TABAN}'den bayt bayt) · "
          f"H saf hâl tablosu (swiftc) · C ŞİMDİ KAPAT / TUT tek görünüm + tek kilit, TUT istek yok · R 409 ROUND_CLOSED yenile · "
          f"A ara hâller · D defter yok · S {len(anahtarlar)} anahtar EN/TR/Server · F fikstür Server'dan")
    return 0


if __name__ == "__main__":
    sys.exit(main())
