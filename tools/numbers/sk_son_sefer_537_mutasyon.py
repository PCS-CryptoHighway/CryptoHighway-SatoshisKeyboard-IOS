#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_son_sefer_537_guard.py (Brif 537, 2026-10-30)

Nöbetin yasalarını birer mutasyonla sınar. M1 10-30 hatasının (kart `bitti` → yalnız START) saf katmandaki,
M10 oynatıcıdaki birebir yeniden üretimidir.

  M1  D2 · `.bitti` → `.baslat` (10-30 hatası, saf katman)
  M2  D2 · ekranda sefer varken de açılış kararı (`seferVar` bekçisi söküldü)
  M3  D2 · ders süzgeci söküldü (başka dersin seferi sızar)
  M4  D2 · ACIK süzgeci söküldü (süren sefer «biten» sayılır)
  M5  D2 · eşitlikte sonraki öne geçer (`>` → `>=`; Server liste sırası bozulur)
  M6  D2 · `bitti` yok en başa (`nulls last` → first)
  M7  D2 · en eski seçilir (`>` → `<`)
  M8  D2 · ISO çözücü uygulamanınki değil (kesirli saniye çözülmez)
  M9  K  · oynatıcı `sonBitenSefer` dalında hiçbir şey yapmıyor
  M10 K  · oynatıcı eski hâline döndü (`oyuncuDurumu == .devam` dalı; 10-30 hatası)
  M11 K  · `guard sefer == nil` söküldü (yarışta açık seferin üstüne biten yazılır)
  M12 K  · tarih çözücüsü `SKM3Istemci.an` değil
  M13 K  · saf katman SwiftUI içe aktarıyor
  M14 K  · ikinci çağıran (Train kökü `SKSonSefer.kimlik`)
  M15 F1 · fikstürden P05 `sonBitenSefer` örnekleri düştü (kapsam daralır)
  M16 F1 · fikstür sefer anahtarı Server'dan ayrıştı (`bitti` → `bitis`)
  M17 F1 · fikstürden `kilitli` kart örneği düştü

Server tarafı F1 çapaları (son-sefer kuralı · `/ilerleme` sırası) Server worktree'si bu oturumun olmadığı için
burada mutasyona uğratılmaz; nöbet Server kaynağını salt okur.

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT
BAYT geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_son_sefer_537_guard.py")
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
SAF = TRAIN / "SKSonSefer.swift"
OYN = TRAIN / "SKDersOynatici.swift"
KOKU = TRAIN / "SKTrainKoku.swift"
FIKSTUR = Path(__file__).with_name("sk_son_sefer_537_fikstur.json")

ESKI_YUKLE = ("            if d.kart.oyuncuDurumu == .devam, sefer == nil {\n"
              "                await seferiGetir()\n"
              "            } else if let s = sefer {\n"
              "                await tazele(s.id)\n"
              "            }")
YENI_YUKLE = ("            switch SKSonSefer.acilis(d.kart.oyuncuDurumu, seferVar: sefer != nil) {\n"
              "            case .acikSefer: await seferiGetir()\n"
              "            case .sonBitenSefer: await sonBitenSeferiGetir()\n"
              "            case .baslat: break\n"
              "            case nil: if let s = sefer { await tazele(s.id) }\n"
              "            }")


def fikstur_degistir(f):
    def m(metin: str) -> str:
        v = json.loads(metin)
        f(v)
        return json.dumps(v, ensure_ascii=False, indent=1)
    return m


def p05_dus(v):
    v["ornekler"] = [o for o in v["ornekler"] if not (o["dersId"] == "P05" and o["acilis"] == "sonBitenSefer")]


def anahtar_ayir(v):
    for o in v["ornekler"]:
        for s in o["ilerleme"]["seferler"]:
            s["bitis"] = s.pop("bitti")


def kilitli_dus(v):
    v["ornekler"] = [o for o in v["ornekler"] if o["kart"] != "kilitli"]


# (ad, beklenen yasa öneki, dosya, eski, yeni) — eski/yeni dize ya da metin→metin işlevi.
MUTASYONLAR = [
    ("M1 .bitti → .baslat (10-30)", "D2", SAF, "case .bitti: return .sonBitenSefer", "case .bitti: return .baslat"),
    ("M2 seferVar bekçisi söküldü", "D2", SAF, "        guard !seferVar else { return nil }\n", ""),
    ("M3 ders süzgeci söküldü", "D2", SAF, "where s.dersId == dersId && s.durum != .acik", "where s.durum != .acik"),
    ("M4 ACIK süzgeci söküldü", "D2", SAF, "where s.dersId == dersId && s.durum != .acik", "where s.dersId == dersId"),
    ("M5 eşitlikte sonraki", "D2", SAF, "{ b > $0 }", "{ b >= $0 }"),
    ("M6 nulls first", "D2", SAF, "if let b, o.bitti.map({ b > $0 }) ?? true { secilen = (s.id, b) }",
     "if b == nil || (o.bitti.map { b! > $0 } ?? false) { secilen = (s.id, b) }"),
    ("M7 en eski", "D2", SAF, "{ b > $0 }", "{ b < $0 }"),
    ("M8 ISO çözücü kesirsiz", "D2", SAF, "let b = an(s.bitti)",
     "let b = s.bitti.flatMap { ISO8601DateFormatter().date(from: $0) }"),
    ("M9 sonBiten dalı boş", "K", OYN, "case .sonBitenSefer: await sonBitenSeferiGetir()", "case .sonBitenSefer: break"),
    ("M10 eski yukle (10-30)", "K", OYN, YENI_YUKLE, ESKI_YUKLE),
    ("M11 guard sefer == nil söküldü", "K", OYN, "            guard sefer == nil else { return }\n", ""),
    ("M12 an çözücüsü başka", "K", OYN, "an: SKM3Istemci.an)", "an: { _ in nil })"),
    ("M13 saf katman SwiftUI", "K", SAF, "import Foundation\n", "import Foundation\nimport SwiftUI\n"),
    ("M14 ikinci çağıran", "K", KOKU, "import SwiftUI\n",
     "import SwiftUI\n\nprivate func _sonSefer537() -> String? { SKSonSefer.kimlik([], dersId: \"P01\", an: SKM3Istemci.an) }\n"),
    ("M15 fikstür P05 kapsamı düştü", "F1", FIKSTUR, fikstur_degistir(p05_dus), None),
    ("M16 fikstür anahtarı ayrıştı", "F1", FIKSTUR, fikstur_degistir(anahtar_ayir), None),
    ("M17 fikstür kilitli düştü", "F1", FIKSTUR, fikstur_degistir(kilitli_dus), None),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if callable(eski):
                degisik = eski(metin)
            else:
                if metin.count(eski) < 1:
                    satirlar.append(f"⚪ {ad}: çapa yok — mutasyon uygulanamadı")
                    continue
                degisik = metin.replace(eski, yeni, 1)
            if degisik == metin:
                satirlar.append(f"⚪ {ad}: değişiklik yok")
                continue
            dosya.write_text(degisik, encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                dosya.write_bytes(asil[dosya])
            tuttu = kod == 1 and any(l.startswith(f"🔴 {yasa}") for l in cikti.splitlines())
            gecen += tuttu
            ilk = next((l for l in cikti.splitlines() if l.startswith("🔴 ")), cikti.splitlines()[-1] if cikti else "")
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {ilk[:150]}")
    finally:
        for d, b in asil.items():
            d.write_bytes(b)
    for s in satirlar:
        print(s)
    son_kod, son = kos()
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son_kod} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son_kod == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())
