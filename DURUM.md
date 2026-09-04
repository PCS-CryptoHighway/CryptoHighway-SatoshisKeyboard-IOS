# DURUM.md — save point (STÜDYO · anatomi · son güncelleme: 2026-09-04)

> **Yeni oturum buradan devam eder.** Bu dosyayı oku, `AKTİF GÖREV`in altındaki
> `SONRAKİ ADIM`ı al ve yürüt — soru sorma, plan yapma, başla. Adım bitince bu dosyayı
> **aynı turda** güncelle: iş `TAMAMLANANLAR`a taşınır, yeni `SONRAKİ ADIM` yazılır;
> `~/.claude/plans/fazlar/00-INDEKS.md`de alt-fazın `durum` + `kanıt` sütunu yazılır;
> `python3 tools/plan/damgala.py` (sunucu deposu `CryptoH1/CryptoHighwayServer`) damgayı tazeler.
> Çalışma dizini `~/Documents/CryptoHighwayIOS-anatomi`, dal `feat/ev-ekrani`.
>
> ⚠ **Tek imleç `~/.claude/plans/PLAN.md`de** (`⟶ İLERLE`). Bu dosya onun anatomi aynasıdır;
> ayrışırsa PLAN.md kazanır. **Yeni HAT Reader'ın "ilerle" kelimesini ister**; hattın içindeki
> adımlar durmadan yürür.

---

## AKTİF GÖREV — F7 · YENİ ANATOMİ (*"Nereye gideceğimi biliyorum."*, 19+5 alt-faz)

**Kaynak:** tuval `~/Documents/CryptoHighwayRaporlari/anatomi-tuvali/` (SPEC + YERLEŞİM +
17 artboard) · hükümler `…/CryptoHighwayRaporlari/HUKUM-DEFTERI.md` T8-T12.
**Durum:** A.1-A.3 indi ve telefonda (*"CH Anatomi telefonda canlı"*, 08-29); **7.1 blokajı
2026-09-04'te KANITLI kapandı** (üç kök neden; 7 parmak testinden **6'sı yeşil** + PozitifKontrol,
⑦ belgeli kırmızı = 7.20). Şerit gerçek alt kenar, sekme çubuğu gizli, harness tohumlu.

### SONRAKİ ADIM

**7.20 — madalyon × LFA tuş satırı (Reader: *"Sen yapabilirsin."* → karar bende, veto saklı).**
Ölçüldü (E25/E26): ODA'da madalyon merkezi (≈210,837) TAP/SALDIR tuşunun {167,780}-{253,840}
içinde (örtüşme 3 pt). ⚠ Önceki teşhis iki yerde yanlıştı (keşif, 2026-09-04 12:2x): dokunuş
yüzeyi `LFAMultiTouchSurface` DEĞİL `MultiTouchTapView` (`LFAPlayView:490`); TAP/ULTI/ONE SwiftUI
`Button` (`:1356/:1405/:1473`), tuş satırının `VStack :576`ı **safe-area'ya saygılı**. Asıl neden
aritmetik: kabuğun `safeAreaInset` payı (~65 pt) TabView içindeki sayfaya ULAŞMIYOR (TAP altı
840 + 42 pad = 882 ≈ 912−34; pay ulaşsaydı TAP altı ≈771, örtüşme SIFIR). Dokunulmazlar: SPEC §2.1
Konum ("her ekranda aynı yerde") · tap-zone DONUK · oda gövdesi bit-for-bit — üçü de korunur.
1. **A (ölçülüyor):** `.altSeritPayi(seritYuksekligi)` — `halkaBariyle` deseniyle sayfanın kendi
   ağacına `safeAreaInset(.bottom){ Color.clear }`; pay = şeridin `PreferenceKey` ile ölçülen
   yüksekliği. Oda gövdesi değişmez; şerit yerinde. Okuma: ⑦ yeşil · TAP çerçevesi ≤ 815 · ④ ⑥ ②.
2. A düşerse **B**: madalyon ayrı `UIWindow` (`FPSCounterHUD.swift:55-88` iskeleti + passthrough
   `hitTest`). B de düşerse **C**: şerit her ekranda eşit yükselir (Konum korunur, ~80 pt bant) —
   SKILL yazılı kabulüyle.
3. Yeşil olunca: ⑦'den `XCTExpectFailure` kalkar → tam takım → M3 (pay 0 → ⑦ kırmızı) · M4 (pay
   yalnız Terminal'e → ⑦ kırmızı, ④ yeşil) → SKILL karnesi → indeks 7.20 KANITLI → kanıt
   `fazlar/kanit/7-20-madalyon-tapzone-2026-09-04.txt`.
3. Ardından **7.21** (oda giriş penceresi ≤2 s: mekanizma — Terminal `appearOpacity` 0.3 s ·
   ODA giriş töreni 2.4 s (`LFAPlayView:406-414`); oda gövdesine dokunmadan ölçülebilen ne
   varsa) ve **7.23** (nöbet: kök-seviyesi kabuk gövdesinde `normalize*` yasak).

Sonra sırayla tuvale göre: 7.2 EV kökü ölç · 7.3 kart **büyüyerek** ODA (T12 Fork 1) ·
7.4 TERMINAL · 7.5 MARKET tek kapı · 7.6 PRO derinlik · 7.7 ESC sözleşmesi · … · 7.18 canlıya iniş.

## GÖREV LİSTESİ (00-INDEKS F7 · durumlar oradan)

| # | Kalem | Durum |
|---|---|---|
| 7.1 | kabuk dokunuş sağırlığı | ✅ KANITLI (2026-09-04) |
| 7.20 | madalyon × LFA tuş satırı (pay sayfaya ulaşmıyor) | 🔴 Reader: "Sen yapabilirsin." → A ölçülüyor → **SONRAKİ ADIM** |
| 7.21 | oda giriş penceresi (≤2 s dokunuş kaybı) | ÖLÇÜLDÜ — açık |
| 7.22 | A.2 sekme çubuğu çizilmez | ✅ KOD İNMİŞ |
| 7.23 | `normalize*` kuralı + nöbet | AÇIK — alet |
| 7.24 | parmak testi harness'i | ✅ KOD İNMİŞ |
| 7.2-7.19 | EV · ODA · TERMINAL · MARKET · PRO · ESC · ÇEKMECE · BİLDİRİM · VİTRİN · TME SAHNE · STREAK HUB · segmentler · CHAIN COMPLETE/DROP · 49 rota (MOD) · 16 tören (TÖR) · katmanlı geri + canlıya iniş · üç açık karar | ÖLÇÜLMEDİ (tuvale göre sırayla) |

## TAMAMLANANLAR (dalın tarihçesi, yeni üstte)

- **2026-09-04 · F7.1** — `89a9b3bd` (WIP devralındı) · `bb5260df` (girişsiz kabuk) ·
  `2063b0b0` (üç kök neden: gölge kopya · TabView Binding · `normalizeHeight` gövde çağrısı;
  şerit `safeAreaInset`; çubuk gizli) · `5e2b842d` (harness + tohum + PozitifKontrol +
  ⑦ beklenen-kırmızı). FINAL-3 `TEST EXECUTE SUCCEEDED`; M1 ③ kırmızı · M2 ⑥ kırmızı.
  Kanıt `~/.claude/plans/fazlar/kanit/7-1-anatomi-parmak-testi-2026-09-04.txt`.
- **2026-08-31** — `297fce8a` halka barı · Market kapısı · halka geçişleri · `564736ab` EV
  tuvale göre yeniden (router `.activity`de kalma kusuru kapandı) · `ba8d1be9` kartın
  `.fixedSize`ı tüm ekranın dokunuşunu kesiyordu (ters bisect).
- **2026-08-30** — `d9095292` kök sebep: `activeTab/selectedBottomTab` `.main`de kalıyordu →
  `BottomTab.landing` tek kaynak · VİTRİN itilmez geçilir (çökme önlendi) · madalyon yer
  kaplar (`safeAreaInset`, Guideline 1.4.1/3.1.5a) · **gerçek parmak testi doğdu**.
- **2026-08-29** — `d37f8c79` A.2 TEK TUŞ + A.3 EV KÖKÜ; *"CH Anatomi telefonda canlı"*.

## BACKLOG (bu hattan doğan, sırasız)

- Sekme çubuğu gizlenince sayfa içerikleri alta uzuyor: `CoinDetailView` işlem uyarısı +
  "Trade" tuşu madalyonun altında mı (08-30 ③ notu) — şerit artık `safeAreaInset`, ölçülmeli.
- Kabuk yolunda (`-uiProbe kabuk`) LFA şeridi "RECONNECTING" (oturumsuz WS) — ölçüm gürültüsü.
- Bayat notlar: `MainTabView.swift:24 iniş_tek_kaynak_guard` diye nöbet YOK ·
  `MainFlowRouter.swift:30-32` "`MainTabView.selectedTab` oradan doğar" (kopya kalktı) ·
  `MainFlowRouter` init'inde View tipi (`MainTabView.inisYuzeyi()`) → `BottomTab.inis()`.
- `tabBinding` artık okunmuyor. İki ayrı kader: **silinecek** çift-dokunuş → derinlik (YASAK 7);
  **taşınacak** aynı-ekran başa kaydır/yenile → tek tuşa (SPEC §2.1 satır 4; bugün `escTapped`
  aynı yüzeyde yalnız `popToRoot`, desen eksik) — 7.7'de.
- Bayat not (alet): `AnatomiUITests.swift` `madalyonEtiketi` yorumu şeridin `.id` ile yeniden
  kurulduğunu söylüyordu; şerit artık `safeAreaInset`, `.id` yok — yorum 2026-09-04'te düzeltildi.
- Sondaj sonuçları (doğrudan iniş: `halka.geri` Terminal'de/ODA'da/koordinatla çalışır)
  kanıt dosyasında; sondaj dosyası silindi.
