# DENETİM — Giriş zinciri · kare uyumu (2026-09-28)

> Kaynak: `sk-saatli` oturumu, orkestra 2. tur kararı. **Düzeltme bu dalda YAPILMAZ → M1-E E-1 (tema).**
> Bu kareler `kare_uyumu_guard`ın resmi setine GİRMEZ (orkestra KARAR: set = oturumlu probe rotaları).

## Ölçüm
- Build: `sk-saatli` @ `7df2da81`, Debug `** BUILD SUCCEEDED **`, simülatör SK-chrome (06353197-…), TR, durum çubuğu 9:41 sabit.
- Çekim: oturumsuz, `-seedProbeDefaults -noPushPrompt -noAchievementPop -noAutoDailyReturn` + `-authProbe <ekran>` (açılıştan 6 sn sonra `simctl io screenshot`).
- Kareler (bu Mac, `karne/*` gitignore'lu): `karne/denetim-giris/auth-{threshold,signIn,createAccount,forgotPassword,createUsername}.png`.
- Araç: `python3 tools/numbers/kare_uyumu_guard.py` (kareler geçici olarak `karne/probe/`e kopyalandı, ölçümden sonra geri alındı).
- Sonuç: **5 kare · 8 ihlal (G1 4 · G2 1 · G3 3) · taban 5 → 🔴 MANDAL KIRILDI**.

## A — G1 aksan sayısı (tavan 4) · 4 kare
| kare | aile sayısı | aileler |
|---|---|---|
| auth-signIn | 5 | aksiyonZemini · brandCyan (rdlVurgu…) · brandGreen (rdlKazanc) · comboComboUst · rdlVeri |
| auth-createAccount | 5 | aynı beşli |
| auth-createUsername | 5 | aynı beşli |
| auth-threshold | 5 | bandYesili · brandCyan · brandMuted (rdlSoluk…) · comboComboUst · pulseIceLight |

Okuma: form ekranlarındaki beşli, **ortak arka plan görseli** (aurora + kedi) ile form öğelerinin toplamı. Aracın kendi uyarısı geçerli: G1 bir SORU'dur, hüküm değil; arka plan fotoğrafı "aile" sayısını yapısal olarak şişirir.

## B — G2 kanon üyeliği · 1 kare
- `auth-threshold`: **`#00F0E0` kanon dışı, karenin %5,07'si.**
- Kaynak: "Kayıt Ol" düğmesi — `CryptoHighway/View/Auth/AuthOptions.swift:200-203` `CustomButton(bgColor: .brandTunes500, textColor: .brandTunes950)`. `brandTunes500` asset'i `#00FFE6` (colorset); ekrandaki ölçülen ton `#00F0E0`. RDL kanonunda karşılığı yok (kanon turkuazı `brandCyan`).
- Aynı ekranın başlığı da `brandTunes500 → brandCyan` gradyanı (`AuthOptions.swift:166`).

## C — G3 yabancı aksan (≤ 2 karede görünen aile) · 3 bulgu, hepsi `auth-threshold`
- `bandYesili` · `brandMuted|celikNotr|rdlSoluk|rdlSolukIkincil` · `pulseIceLight` — yalnız bu karede.
- Aday kök neden: threshold'un aurora/gezegen katmanı ve logo halkası; form ekranlarında aynı görsel daha koyu örtüyle kullanılıyor, o yüzden bu tonlar yalnız ilk ekranda baskın. **Ölçülmedi:** hangi pikselin hangi katmandan geldiği (katman ayrıştırması yapılmadı).

## D — Kapsam, sınır, yönlendirme
- Giriş zinciri 1.3/Classic akışıdır (`View/Auth/`); 2.0 anatomisinin kaynağı plan §0.3 + M0. Bu bulgular **tema işi**: M1-E E-1'de `brandTunes*` → kanon token'ına göç + arka plan görselinin G1/G3 etkisi için ölçü kararı (görsel katmanı ölçüden ayırmak mı, örtüyü mü koyulaştırmak).
- Bu denetim `kare_uyumu_taban.txt`i (5) DEĞİŞTİRMEZ; taban 1.3'ün oturumlu kare setinde ölçülmüştü (`a53251f5`).
- Araç yalnız renk paletini ölçer; hizalama, tipografi, kap dili ölçülmedi.
- Yeniden üretme: yukarıdaki build + çekim satırı; `rm -f` sonra `simctl io screenshot` (simctl var olan dosyanın üstüne yazmaz).
