"""
DÜRÜSTLÜK MUTASYONU — `durustluk_guard` her düzeltmenin geri alınışını yakalıyor mu?

Kaynağa YAZMAZ: nöbetin okuduğu dosyalar geçici bir ağaca kopyalanır, her
mutasyon o kopyada uygulanır ve nöbet `SK_DURUSTLUK_KOK` ile oraya bakar.
Beklenen: değişmemiş kopya yeşil (0), her mutasyon kırmızı (1). 2 (ÖLÇÜLEMEDİ)
yakalandı SAYILMAZ.

Koşu: `python3 tools/numbers/durustluk_mutasyon.py`
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
NOBET = BURASI / "durustluk_guard.py"
KAYNAK = BURASI.parents[1] / "CryptoHighway"
sys.path.insert(0, str(BURASI))
from durustluk_guard import DOSYALAR  # noqa: E402

# (ad, dosya anahtarı, eski, yeni) — her biri bir düzeltmeyi geri alır.
MUTASYONLAR = [
    ("D1a bilet ham durum", "bilet", 'if enstruman.durum == "expired"', 'if enstruman.status == "expired"'),
    ("D1b DTO eşlemesiz", "piyasa", "var durum: String { SKEnstrumanDurumu.kucuk(status) }", "var durum: String { status }"),
    ("D1c ACTIVE yanlış", "piyasa", 'case "ACTIVE": return "bonding"', 'case "ACTIVE": return "active"'),
    ("D1d kart rozeti ham", "piyasaKarti", "SKTokenDurumRozeti(durum: enstruman.durum)", "SKTokenDurumRozeti(durum: enstruman.status)"),
    ("D2 zarfsız düşer", "istatistik", "data = try UserLeaderboardStatistics(from: decoder)",
     'throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "zarf yok"))'),
    ("D3 at zorunlu", "tally", "let at: String?", "let at: String"),
    ("D4a hata = boş", "odulVM", "        if let hata { return .hata(hata) }\n", ""),
    ("D4b hata dalında boş durum", "odulEkran", "case .hata(let error):\n                        okunamadi(error)",
     "case .hata:\n                        emptyState"),
    ("D5a VEYA kapısı", "basarimVM", "ilerleme && envanter && cuzdan", "ilerleme || envanter"),
    ("D5b cüzdan sayılmaz", "basarimVM", "cuzdan: userVM.wallet != nil", "cuzdan: true"),
    ("D5c envanter bayrağı yok", "kullaniciVM", "            if itemId == nil { self?.envanterTam = true }\n", ""),
    ("D5d kenar yok", "izleyici", ".onChange(of: veriHazir)", ".onChange(of: userVM.isLoading)"),
    ("D6a %0 geri", "seferEkran", 'satir("sefer.breakdown.streak", SeferCarpanMetni.carpan(k.seriYuz, dil: AppLocale.paraDili))',
     'satir("sefer.breakdown.streak", "%\\(k.seriYuz / 10_000)")'),
    ("D6b sunum atlanır", "seferEkran", "switch SeferKirilimDogrulama.sunum(ham) {",
     "switch SeferKirilimDogrulama.Sunum.kirilimla(ham) {"),
    # K6 · I-K6-5: probe dilli çarpanı sınar; çapa dilli gövde (dilsiz eski deprecated).
    ("D6c çarpan metni bölünür", "seferCekirdek", "SKSayi.carpan(Double(yuz) / 100, dil: dil, hane: 2...2)",
     '"%\\(yuz / 10_000)"'),
    ("D7a liste ClashView", "clashServis", "private struct ClashListResponse: Decodable { let data: [ClashOzet] }",
     "private struct ClashListResponse: Decodable { let data: [ClashView] }"),
    ("D7b özet fazla alan", "clashServis", "    let playerBId: String\n}", "    let playerBId: String\n    let stake: Int\n}"),
    ("D7c görünümsüz sıra", "clashServis", "        guard let gorunum else { return false }", "        guard let gorunum else { return true }"),
    ("D7d lobi tahmin", "clashLobi", "if ClashSiraSende.goster(vm.macGorunumleri[m.id]) {",
     "if !(vm.macGorunumleri[m.id]?.youSubmitted ?? false) {"),
    ("D8 ?? 0 geri", "clashMac", "ZeroLaw.reported(vm.kart($0.cardKey)?.power)", '"\\(vm.kart($0.cardKey)?.power ?? 0)"'),
    ("D9a yedek bağsız", "clashVM", "            self?.yedegiEsitle(inQueue: q.inQueue)\n", ""),
    ("D9b yeniden açılışta kurmaz", "clashVM", "case (true, false): return .kur", "case (true, false): return .dokunma"),
    ("D10a her başarı siler", "clashVM", "self?.hataDefteri.basardi(kaynak)", "self?.hata = nil"),
    ("D10b defter kaynaksız", "clashVM", "        guard kaynak == k else { return }\n", ""),
    ("D12a her başarı siler", "riftVM", "if !sessiz, let kaynak { self?.hataDefteri.basardi(kaynak) }", "self?.hata = nil"),
    ("D12b defter kaynaksız", "riftVM", "        guard kaynak == k else { return }\n", ""),
    ("D12c sessiz başarı siler", "riftVM", "if !sessiz, let kaynak { self?.hataDefteri.basardi(kaynak) }",
     "if let kaynak { self?.hataDefteri.basardi(kaynak) }"),
    ("D12d durum kaynaksız", "riftVM", "bearerToken: $0) }, kaynak: .durum) {", "bearerToken: $0) }) {"),
    ("D12e 409 her hatayı siler", "riftVM", "                self.hataDefteri.basardi(.giris)\n                self.devamEt(",
     "                self.hataDefteri = RiftHataDefteri()\n                self.devamEt("),
    ("D11a pencere kapalı", "emirHub", "secs > 0, secs <= TimeWindow.liveThreshold else { return nil }",
     "secs < 0 else { return nil }"),
    ("D11b kart zincirden kopuk", "emirHub", "let closesIn = convergenceClosingWindow(settlementAt),",
     'let closesIn = Optional("48H"),'),
    ("D11c alan çözülmez", "emirServis", "    let settlementAt: String?\n", "    let settlementAt: String? = nil\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_DURUSTLUK_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    sonuc: list[bool] = []
    with tempfile.TemporaryDirectory(prefix="sk-durustluk-mut-") as d:
        kok = Path(d) / "CryptoHighway"
        for ad, rel in DOSYALAR.items():
            hedef = kok / rel
            if (KAYNAK / rel).is_dir():
                shutil.copytree(KAYNAK / rel, hedef)
            else:
                hedef.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(KAYNAK / rel, hedef)
        kontrol = kos(kok)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, dosya, eski, yeni in MUTASYONLAR:
            yol = kok / DOSYALAR[dosya]
            ham = yol.read_text(encoding="utf-8")
            if ham.count(eski) != 1:
                print(f"{ad}: ÇIPA {ham.count(eski)} kez — mutasyon uygulanamadı 🔴")
                sonuc.append(False)
                continue
            yol.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            k = kos(kok)
            yol.write_text(ham, encoding="utf-8")
            print(f"{ad}: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'}")
            sonuc.append(k == 1)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
