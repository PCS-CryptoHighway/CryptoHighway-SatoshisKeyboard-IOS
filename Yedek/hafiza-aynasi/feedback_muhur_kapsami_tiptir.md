---
name: feedback-muhur-kapsami-tiptir
description: "Bir mührün kapsamı TİPTİR, dosya değil — dosyaya genişletilen muafiyet kimsenin vermediği bir aftır; ve mühür lehçeleri ayrışınca nöbetler aynı gerçeği farklı okur."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-24T23:41:50.581Z
---

Bir mühür/muafiyet **hangi sembole** verildiyse orada geçerlidir. Dosya
granülaritesinde uygulanırsa, aynı dosyadaki **canlı kardeş tipler** de
sessizce muaf olur — ve bu, insanın vermediği bir aftır.

**Why:** `CustomSegmentedPicker.swift` iki tip bildiriyordu. Mühür doğruydu
(`CustomSegmentedPicker` gerçekten çağrısız) ama muafiyet dosyaya uygulandı;
kardeşi `RoundedSegmentedPicker` **canlıydı** — `AvatarSelection.swift:102`,
AN-0 kayıt zincirinin avatar kategori seçicisi. O tetiğe *"bu dokunuş hiç
yaşanmıyor"* yazılmıştı. Yaşanıyordu: oyuncu kayıt olurken ona basıyor.
Sessiz kayıp, huninin en zayıf halkasında, bir gün önce "kapatılmış" bir
zincirin ortasında oturuyordu.

Aynı ailenin ikinci yüzü **lehçe ayrışması**: depoda mühür yedi biçimde
yazılıydı (`his:[YOK]` · `MÜHÜR (tarih) — ÇAĞRISIZ` · `i18n:[ÖLÜ]` ·
`ÖLÜ YÜZEY/AİLE MÜHÜRÜ` · `MÜHÜRLÜ — ÇAĞRISIZ YÜZEY/ÜYE/SLOT`) ve üç nöbet
üç ayrı elle-yazılmış regex kullanıyordu. Sonuç: bir nöbet 15 tetiği ölü
kodda borç saydı, bir başkası 6 mühürlü dosyayı hiç izlemedi.

**How to apply:**
- Muafiyet/mühür yazarken **kapsamı başlığa yaz** (`\`X\` TİPİ ÇAĞRISIZ`), ve
  dosyada başka tip varsa canlı olup olmadığını ÖLÇ.
- Mühür sözlüğü elle yazılmaz: `tools/ortak/muhur.py` tek kaynaktır ve import
  anında kendini sınar. Yeni lehçe çıkarsa oraya eklenir, nöbete değil.
- Mühür bir **iddia**, ölü olmak bir **ölçümdür** — `muhur_kapsami_guard`
  ikisi ayrıştığında kırmızı verir.
- Mühür ölüm belgesi değildir: [[glossary-muhur]] üç anlam (kazanıldı · kapı ·
  yok); yalnız üçüncüsü dışlama gerekçesidir. Ölüm SÖZCÜĞÜ aranır.
- Ulaşılabilirlik **sembolle** ölçülür, dosya adıyla değil: 582 dosyanın
  39'unda ad ile bildirilen tip ayrışıyor ([[feedback-satir-referansi-curur]]).
- Ulaşılabilirlik geçişlidir: ölüden ölüye giden çağrı oyuncuya varmaz —
  bayatlık hükmü **sabit nokta kurulduktan SONRA** verilir.

İlgili: [[feedback-vakum-basari]] · [[feedback-hatirlamak-mekanizma-degil]] ·
[[feedback-ikiz-ekran]] · [[feedback-ham-sayi-yaniltir]]
