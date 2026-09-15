---
name: feedback-acilis-karnesi
description: "Authenticity - MONEY IN" duyulunca basılan 5 satırlık karne — ve karnenin OKUMA satırı bir boyut ölçümü değil, gerçek okuma olmalıdır.
metadata:
  type: feedback
---

**Komut duyulduğunda İLK İŞ karne basmaktır; satır boşsa iş BAŞLAMAZ.**

**🔴 2026-08-22 DÜZELTMESİ — KARNE OKUMUYORDU.** The Reader sordu:
*"Authenticity - MONEY IN dediğim zaman açılan motor planları okuyor mu?"*
Ölçtüm ve cevap **hayırdı**:

| Satır | Ne yapıyordu | Ne yapması gerekiyordu |
|---|---|---|
| ① Skiller | `wc -c` — **boyut** ölçümü. 51.554 bayt yazıp dosyayı hiç açmıyordum | **Read ile aç.** 1.115 + 404 satır |
| ② İmleç | `sed -n '3p'` — 2.877 satırlık dosyanın **tek satırı** | imleç bloğu yeterli, ama "okundu" demek yasak |
| ③ Yasa | tek `grep` — 336 KB'lık plandan bir satır | ilgili BÖLÜM okunur |
| ④ Envanter | JSON'un **şekli** | gövde de sorulur |

**Karne bir "dosya var mı" ölçümüydü, bir okuma değil.** Ve bu tam
[[feedback-vakum-basari]] sınıfı: karne yeşil basıyor, ben "hazırım" sanıyorum,
planlar okunmamış oluyor. Aracın başarısızlığı başarısıyla aynı şekle sahipti.

**YENİ KURAL — ① SATIRI OKUMA İSTER:**
İki skill **Read ile açılır** (`strategic-marketing/SKILL.md` 1.115 satır ·
`ai-automation-core/SKILL.md` 404 satır). Byte sayısı yazmak **kanıt değildir**.
Okunmadıysa karnenin ① satırı `🔴 OKUNMADI` yazar ve **iş başlamaz**.

**OKUMANIN İLK MEYVESİ (aynı gün):** skill okununca §9f'in MONEY IN tanımı
çıktı ve **yürüyen işi yargıladı** — *"⭐ TRAFİK + DÖNÜŞÜM, ikisi birden.
Site yenileme (trafiksiz): kimse görmüyorsa dönüşüm de yok."* Ve motorun
kalite kontrolünün 4. sorusu: *"Önerilen proje MONEY IN mi — trafik VE dönüşüm
halkasına dokunuyor mu?"* O gün uygulanan 21 kalemin **tamamı dönüşüm işiydi,
trafik terimi sıfırdı.** Skill okunmasaydı bu yargı hiç duyulmayacaktı.

**Why:** Bir motoru "aktif" saymak onu çalıştırmak değildir. Diskte durması,
bağlamda olması demek değil; boyutunu ölçmek, hükmünü bilmek demek değil.

**How to apply:** Komut duyulunca sırayla: (1) iki skill'i **Read ile aç**,
(2) imleç, (3) yasa bölümü, (4) envanter gövdesi, (5) hüküm. ① okunmadıysa
karne kırmızıdır ve iş başlamaz.

İlgili: [[glossary-autenticity-money-in]] · [[feedback-skill-always-active]] ·
[[feedback-vakum-basari]] · [[feedback-money-in]]
