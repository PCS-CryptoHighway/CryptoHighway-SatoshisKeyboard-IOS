#!/usr/bin/env python3
"""X476 GEÇİŞ DAR GÖZLEM — mutasyon koşusu (2026-11-26) · tools/numbers/x476_gecis_dar_gozlem_guard.py

Nöbetin okuduğu dört Swift dosyasının GEÇİCİ kopyası bozulur; nöbet `SK_X476_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. M0 düzeltmenin GERİ ALINMIŞ hâlidir
(dört dosya taban 6bacacb31, `git show` ile). M44–M57 + K4–K12: #527 (M56–M59 · K11–K14: #526 mod dilimi) (kök `pilDegeri` yalnız olay işleyicisinde). Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x476_gecis_dar_gozlem_guard.py"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"
KABUK = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
DURUM = "CryptoHighway/SK/Kabuk/SKKabukDurumu.swift"
EFEKT = "CryptoHighway/Utils/EffectsSettings.swift"
DOSYALAR = [ROUTER, KABUK, DURUM, EFEKT]
TABAN = "6bacacb31"
YENI = "CryptoHighway/SK/Terminal/SKAjanDunyasi.swift"  # kontrol için kopyada YENİ yazılır

GUARD = "        guard !activePath.isEmpty else { yiginYazildi(activeTab, eski: []); return }\n"
KOK_DILIM = "    @ObservedObject private var dilim = SKKabukDilimi.kok\n    private var durum: SKKabukDurumu { .ortak }\n"
SEKME_DILIM = "    @ObservedObject private var dilim: SKKabukDilimi\n    private var durum: SKKabukDurumu { .ortak }\n"
SEKME_KUR = "        _dilim = ObservedObject(wrappedValue: SKKabukDilimi.dunya(dunya))\n"
TRAIN = "        .onChange(of: dilim.trainPili) { _, _ in dunyaYanEtkileri() }\n"
YAYIN = "        abone = yayin.removeDuplicates().dropFirst().sink { [weak self] _ in self?.objectWillChange.send() }\n"

MUTANTLAR = [
    ("M1 boş yığın koruması silindi", ROUTER, GUARD, "", "D1"),
    ("M2 boş dalda yan etki çağrılmıyor", ROUTER, GUARD, "        guard !activePath.isEmpty else { return }\n", "D1"),
    ("M3 koruma boşaltmadan sonra", ROUTER, GUARD + "        activePath.removeAll()\n",
     "        activePath.removeAll()\n" + GUARD, "D1"),
    ("M4 kök yine bütün nesneyi gözlüyor", KABUK, KOK_DILIM,
     "    @ObservedObject private var durum = SKKabukDurumu.ortak\n", "D2"),
    ("M5 kök dilimi gözlemiyor (yalnız gözlemsiz erişim)", KABUK, KOK_DILIM,
     "    private var durum: SKKabukDurumu { .ortak }\n", "D2"),
    ("M6 kök dilimin yanında bütün nesneyi de gözlüyor", KABUK, KOK_DILIM,
     KOK_DILIM + "    @ObservedObject private var hepsi = SKKabukDurumu.ortak\n", "D2"),
    ("M7 sekme yine bütün nesneyi gözlüyor", KABUK, SEKME_DILIM,
     "    @ObservedObject private var dilim: SKKabukDilimi\n    @ObservedObject private var durum = SKKabukDurumu.ortak\n", "D3"),
    ("M8 sekme kök dilimini gözlüyor", KABUK, SEKME_KUR,
     "        _dilim = ObservedObject(wrappedValue: SKKabukDilimi.kok)\n", "D3"),
    ("M9 sekme hep terminal dilimini gözlüyor", KABUK, SEKME_KUR,
     "        _dilim = ObservedObject(wrappedValue: SKKabukDilimi.dunya(.terminal))\n", "D3"),
    ("M10 terminal pili dilimde yok", DURUM, "case .terminal: pil = d.$mod.map { Optional($0.rawValue) }",
     "case .terminal: pil = d.$proPiyasa.map { Optional($0) }", "D4"),
    ("M11 açık çip dilimde yok", DURUM, "d.$rayCipi.map { $0[dunya] }, d.$cipAcilisi.map { $0[dunya] }",
     "d.$cipAcilisi.map { $0[dunya] }, d.$cipAcilisi.map { $0[dunya] }", "D4"),
    ("M12 çip açılışı dilimde yok", DURUM, "d.$rayCipi.map { $0[dunya] }, d.$cipAcilisi.map { $0[dunya] }",
     "d.$rayCipi.map { $0[dunya] }, d.$rayCipi.map { $0[dunya].map(\\.count) }", "D4"),
    ("M13 kök dilimi dünya isteğini izlemiyor", DURUM, "Publishers.CombineLatest(d.$dunyaIstegi, d.$altPil.map { $0[.train] })",
     "Publishers.CombineLatest(d.$mod.map { _ in SKDunya?.none }, d.$altPil.map { $0[.train] })", "D4"),
    ("M14 kök dilimi Train pilini izlemiyor", DURUM, "d.$altPil.map { $0[.train] })\n", "d.$altPil.map { $0[.signal] })\n", "D4"),
    ("M15 dilim her yazımda yayınlıyor (yineleme süzülmüyor)", DURUM, YAYIN,
     "        abone = yayin.dropFirst().sink { [weak self] _ in self?.objectWillChange.send() }\n", "D4"),
    ("M16 dilim hiç yayınlamıyor", DURUM, YAYIN,
     "        abone = yayin.removeDuplicates().dropFirst().sink { _ in }\n", "D4"),
    ("M17 öteki dünyaların pili yanlış dünyadan", DURUM, "default:        pil = d.$altPil.map { $0[dunya] }",
     "default:        pil = d.$altPil.map { $0[.train] }", "D4"),
    ("M18 sekme dilimde olmayan alan okuyor", KABUK,
     "            SKRayKoku.icerik(dunya: dunya, pilDegeri: pilDegeri, cip: durum.rayCipi[dunya])\n",
     "            SKRayKoku.icerik(dunya: dunya, pilDegeri: durum.proCoin, cip: durum.rayCipi[dunya])\n", "D5"),
    ("M19 kök dilimde olmayan alan okuyor", KABUK, TRAIN, TRAIN + "        .onChange(of: durum.mod) { _, _ in dunyaYanEtkileri() }\n", "D5"),
    ("M20 kök başka dünyanın pilini okuyor", KABUK, TRAIN, "        .onChange(of: durum.altPil[.signal]) { _, _ in dunyaYanEtkileri() }\n", "D5"),
    ("M42 kök Train pilini izlemiyor", KABUK, TRAIN, "", "D2"),
    ("M43 dilimin Train alanı başka dünyayı döndürüyor", DURUM, "var trainPili: String? { SKKabukDurumu.ortak.altPil[.train] }",
     "var trainPili: String? { SKKabukDurumu.ortak.altPil[.signal] }", "D2"),
    # #527 (denetci-3): kök `pilDegeri(…)`ni yalnız olay işleyicisinde okur.
    ("M44 kök gövdesinde pilDegeri okuyor", KABUK, "            .tint(tabRengi)\n",
     "            .tint(durum.pilDegeri(.terminal, proCoin: \"\") == \"fun\" ? tabRengi : .clear)\n", "D5"),
    ("M45 kök onChange ARGÜMANINDA pilDegeri okuyor", KABUK, TRAIN,
     TRAIN + "        .onChange(of: durum.pilDegeri(.terminal, proCoin: \"\")) { _, _ in dunyaYanEtkileri() }\n", "D5"),
    ("M46 kök hesaplanan var'da pilDegeri okuyor", KABUK, "        Self.tabRengi(dunya, proCoin: router.proSelectedCoin,\n",
     "        _ = durum.pilDegeri(.terminal, proCoin: \"\")\n        return Self.tabRengi(dunya, proCoin: router.proSelectedCoin,\n", "D5"),
    ("M47 kök gövdeden pilDegeri okuyan yöntemi çağırıyor", KABUK, "            .tint(tabRengi)\n",
     "            .tint(pilEtiketi().isEmpty ? .clear : tabRengi)\n", "D5", "    private func pilEtiketi() -> String { durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
    ("M48 kök gövdeden lekeli yöntemi zincirle çağırıyor", KABUK, "            .tint(tabRengi)\n",
     "            .tint(zincir().isEmpty ? .clear : tabRengi)\n", "D5",
     "    private func pilEtiketi() -> String { durum.pilDegeri(.terminal, proCoin: \"\") }\n    private func zincir() -> String { pilEtiketi() }\n"),
    ("M49 kök gövdesinde tek kaynaktan doğrudan pilDegeri okuyor", KABUK, "            .tint(tabRengi)\n",
     "            .tint(SKKabukDurumu.ortak.pilDegeri(.terminal, proCoin: \"\") == \"fun\" ? tabRengi : .clear)\n", "D5"),
    # #527 denetci-3 RET: `Button(action:) { … }` arkadaki kapanış ETİKETTİR (gövdede koşar).
    ("M50 kök Button(action:) etiketinde pilDegeri okuyor", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            Button(action: {}) { Text(durum.pilDegeri(.terminal, proCoin: \"\")) }\n", "D5"),
    ("M51 kök gövdede parantezsiz yöntem başvurusu (.map(pilF))", KABUK, "            .tint(tabRengi)\n",
     "            .tint([\"a\"].map(pilF).isEmpty ? .clear : tabRengi)\n", "D5",
     "    private func pilF(_ s: String) -> String { durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
    ("M52 işleyicideki dize «{» sonraki gövde okumasını gizliyor", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            Color.clear.onAppear { print(\"{\") }\n"
     "            Text(durum.pilDegeri(.terminal, proCoin: \"\"))\n", "D5"),
    # #527 denetci-3 ikinci RET: yorum ve dize tek geçişte ayrıştırılır.
    ("M53 yorumdaki iki «\"\"\"» arasındaki gövde okuması", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            // örnek \"\"\"\n"
     "            Text(durum.pilDegeri(.terminal, proCoin: \"\"))\n            // bitti \"\"\"\n", "D5"),
    ("M54 raw dizeden sonra aynı satırda okuma", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            Text(#\"a\"b\"#); Text(durum.pilDegeri(.terminal, proCoin: \"\"))\n", "D5"),
    ("M55 raw dize aradeğerinde okuma", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            Text(##\"a \\##(durum.pilDegeri(.terminal, proCoin: \"\")) b\"##)\n", "D5"),
    # #526 notu (a): mod dilimi yalnız SKAjanDunyasi.swift'te gözlenir.
    ("M56 kök mod dilimini gözlüyor", KABUK, KOK_DILIM,
     KOK_DILIM + "    @ObservedObject private var modDilim = SKKabukDilimi.mod\n", "D8"),
    ("M57 sekme mod dilimini tür çıkarımıyla gözlüyor", KABUK, SEKME_DILIM,
     SEKME_DILIM + "    @ObservedObject private var modDilim: SKKabukDilimi = .mod\n", "D8"),
    ("M58 sekme init'te tür adsız .mod gözlüyor", KABUK, SEKME_KUR,
     "        _dilim = ObservedObject(wrappedValue: .mod)\n", "D8"),
    ("M59 çağrı yerinde dilim: .mod", KABUK, "                    SKDunyaSekmesi(dunya: d,\n",
     "                    SKDunyaSekmesi(dilim: .mod, dunya: d,\n", "D8"),
    ("M21 dilim sınıfı silindi", DURUM, "final class SKKabukDilimi: ObservableObject {", "final class SKKabukDilimiX: ObservableObject {", "D4"),
    ("M24 mod kaydı yine didSet'te", DURUM, "        didSet { modKaydiniErtele() }\n",
     "        didSet { yaz(SKDunya.terminal, mod.rawValue) }\n", "D6"),
    ("M25 didSet hem erteler hem yazar", DURUM, "        didSet { modKaydiniErtele() }\n",
     "        didSet { modKaydiniErtele(); yaz(SKDunya.terminal, mod.rawValue) }\n", "D6"),
    ("M26 önceki bekleyen iptal edilmiyor", DURUM, "        bekleyenModKaydi?.cancel()\n        bekleyenModKaydi = Task {",
     "        bekleyenModKaydi = Task {", "D6"),
    ("M27 iptal edilen görev yine yazıyor", DURUM, "            guard !Task.isCancelled else { return }\n            self?.modKaydiniYaz()\n",
     "            self?.modKaydiniYaz()\n", "D6"),
    ("M28 kayıt hiç yazılmıyor", DURUM, "        yaz(SKDunya.terminal, mod.rawValue)\n    }\n", "    }\n", "D6"),
    ("M29 arka plana giderken yazılmıyor", DURUM, "            MainActor.assumeIsolated { self?.modKaydiniYaz() }\n",
     "            _ = self\n", "D6"),
    ("M30 erteleme çok uzun", DURUM, "modKayitErtelemesi: Duration = .milliseconds(300)", "modKayitErtelemesi: Duration = .milliseconds(5000)", "D6"),
    ("M31 erteleme beklemiyor", DURUM, "            try? await Task.sleep(for: Self.modKayitErtelemesi)\n", "", "D6"),
    ("M32 bekleyen düşürülmüyor", DURUM, "        bekleyenModKaydi?.cancel()\n        bekleyenModKaydi = nil\n", "", "D6"),
    ("M33 bayrak her çağrıda UserDefaults'tan", EFEKT,
     "        if let b = bayrakBellegi[key] {\n            bayrakKilidi.unlock()\n            return b\n        }\n", "", "D7"),
    ("M34 gözcü kurulmuyor", EFEKT, "        _ = bayrakGozcusu\n", "", "D7"),
    ("M35 bayatlama belleği boşaltmıyor", EFEKT, "        bayrakBellegi.removeAll(keepingCapacity: true)\n", "", "D7"),
    ("M36 bayatlama nesli artırmıyor", EFEKT, "        bayrakNesli &+= 1\n", "", "D7"),
    ("M37 nesil denetimi yok (yarışta bayat değer yazılır)", EFEKT, "        if bayrakNesli == okunan { bayrakBellegi[key] = b }\n",
     "        bayrakBellegi[key] = b\n", "D7"),
    ("M38 «yoksa AÇIK» kuralı bozuldu", EFEKT, "        let b = d.object(forKey: key) == nil ? true : d.bool(forKey: key)\n",
     "        let b = d.bool(forKey: key)\n", "D7"),
    ("M39 gözcü yalnız standard örneği dinliyor", EFEKT, "forName: UserDefaults.didChangeNotification, object: nil, queue: nil",
     "forName: UserDefaults.didChangeNotification, object: UserDefaults.standard, queue: nil", "D7"),
    ("M40 bayatlama ana kuyruğa erteleniyor", EFEKT, "forName: UserDefaults.didChangeNotification, object: nil, queue: nil",
     "forName: UserDefaults.didChangeNotification, object: nil, queue: .main", "D7"),
    ("M41 gözcü bayatlamıyor", EFEKT, "    ) { _ in bayraklariBayatla() }\n", "    ) { _ in }\n", "D7"),
    ("M22 SKKokKabuk okunamaz", KABUK, None, None, "V1"),
    ("M23 popToRoot bulunamaz", ROUTER, "    func popToRoot() {\n", "    func kokeDon() {\n", "V1"),
]

KONTROLLER = [
    ("K3 erteleme sınırda", DURUM, "modKayitErtelemesi: Duration = .milliseconds(300)", "modKayitErtelemesi: Duration = .milliseconds(1000)"),
    ("K1 eski gözlem yorumda anılır", KABUK, KOK_DILIM,
     "    // eskiden: @ObservedObject private var durum = SKKabukDurumu.ortak\n" + KOK_DILIM),
    ("K2 kök kapanışta izinli çağrı kullanır", KABUK, "            durum.dunyaIstegiAlindi()\n",
     "            durum.dunyaIstegiAlindi()\n            _ = durum.pilDegeri(.train, proCoin: \"\")\n"),
    ("K4 kök onReceive kapanışında pilDegeri okur", KABUK, TRAIN,
     TRAIN + "        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in _ = durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
    ("K5 kök task kapanışında pilDegeri okur", KABUK, TRAIN,
     TRAIN + "        .task { _ = durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
    ("K6 kök Button eyleminde pilDegeri okur", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     # Eylem ARGÜMANDA (`action:`), etiket sabit → yeşil. Etikette okuma M50'de kırmızı.
     "            SKCekmece(acik: $cekmeceAcik)\n            Button(action: { _ = durum.pilDegeri(.terminal, proCoin: \"\") }) { Text(\"x\") }\n"
     "            Button { _ = durum.pilDegeri(.pro, proCoin: \"\") } label: { Text(\"y\") }\n"),
    ("K8 işleyicide dize «}» ile okuma", KABUK, TRAIN,
     TRAIN + "        .onAppear { print(\"}\"); _ = durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
    ("K9 onChange perform: kapanışında okuma", KABUK, TRAIN,
     TRAIN + "        .onChange(of: dunya, perform: { _ in _ = durum.pilDegeri(.terminal, proCoin: \"\") })\n"),
    ("K10 raw dizede «\\(» aradeğer değildir", KABUK, "            SKCekmece(acik: $cekmeceAcik)\n",
     "            SKCekmece(acik: $cekmeceAcik)\n            Text(#\"a \\(durum.pilDegeri(.terminal, proCoin: \"\")) b\"#)\n"),
    ("K11 mod dilimi yorumda anılır", KABUK, KOK_DILIM, "    // SKKabukDilimi.mod yalnız ajan dünyasında\n" + KOK_DILIM),
    ("K12 mod dilimi kendi evinde (SKAjanDunyasi.swift)", YENI, None,
     "struct SKAjanDunyasi: View {\n    @ObservedObject private var dilim = SKKabukDilimi.mod\n}\n"),
    ("K13 başka türün ilişkili değerli .mod(…) case'i", KABUK, TRAIN,
     TRAIN + "        .onChange(of: dunya) { _, _ in _ = SKAjanEylem.mod(.ranked); if case .mod(let m) = eylem { _ = m } }\n"),
    ("K14 optional zincirde .mod üyesi", KABUK, TRAIN, TRAIN + "        .onChange(of: dunya) { _, _ in _ = taban?.mod.rawValue }\n"),
    ("K7 lekeli yöntem yalnız işleyiciden çağrılır", KABUK, TRAIN,
     TRAIN + "        .onChange(of: dunya) { _, _ in _ = pilEtiketi() }\n",
     "    private func pilEtiketi() -> String { durum.pilDegeri(.terminal, proCoin: \"\") }\n"),
]
EK_CAPA = "    private func dunyaYanEtkileri() {\n"


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X476_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski: str | None, yeni: str | None) -> bool:
    p = kok / dosya
    if dosya == YENI:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(yeni or "", encoding="utf-8")
        return True
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    sonuc = []
    with tempfile.TemporaryDirectory(prefix="x476-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        sonuc.append(("K0 temiz kopya yeşil", rc == 0, f"rc={rc}"))

        # M0 — düzeltme geri alınır: üç dosyanın tabandaki hâli.
        m0 = Path(t) / "m0"
        kopya(m0)
        try:
            for d in DOSYALAR:
                eski = subprocess.run(["git", "-C", str(KOK), "show", f"{TABAN}:{d}"], capture_output=True,
                                      text=True, timeout=30, check=True).stdout
                (m0 / d).write_text(eski, encoding="utf-8")
            rc, out = kos(m0)
            sonuc.append((f"M0 düzeltme geri alındı (taban {TABAN})", rc == 1 and all(f"🔴 {k}" in out for k in ("D1", "D2", "D3", "D4", "D6", "D7")),
                          f"rc={rc}"))
        except (subprocess.SubprocessError, OSError) as e:
            sonuc.append((f"M0 düzeltme geri alındı (taban {TABAN})", False, f"taban okunamadı: {e}"))

        for i, (ad, dosya, eski_, yeni, beklenen, *ek) in enumerate(MUTANTLAR):
            d = Path(t) / f"m{i + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni) or (ek and not bozul(d, KABUK, EK_CAPA, ek[0] + EK_CAPA)):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, out = kos(d)
            isaret = "⚪ V1" if beklenen == "V1" else f"🔴 {beklenen}"
            hedef_rc = 2 if beklenen == "V1" else 1
            sonuc.append((ad, rc == hedef_rc and isaret in out, f"rc={rc}"))

        for j, (ad, dosya, eski_, yeni, *ek) in enumerate(KONTROLLER):
            d = Path(t) / f"k{j + 1}"
            kopya(d)
            if not bozul(d, dosya, eski_, yeni) or (ek and not bozul(d, KABUK, EK_CAPA, ek[0] + EK_CAPA)):
                sonuc.append((ad, False, "çapa bulunamadı"))
                continue
            rc, _ = kos(d)
            sonuc.append((ad, rc == 0, f"rc={rc}"))

    ok = sum(1 for _, b, _ in sonuc if b)
    for ad, b, n in sonuc:
        print(f"  {'✓' if b else '✕'} {ad} ({n})", flush=True)
    print(f"X476 mutasyon: {ok}/{len(sonuc)}")
    return 0 if ok == len(sonuc) else 1


# Nöbet keşif desenini taşımaz (kuyruk iki satır; emsal odul_seridi_mutasyon.py).
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
