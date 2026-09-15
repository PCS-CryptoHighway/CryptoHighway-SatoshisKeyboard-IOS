/**
 * TEKRAR TERİMİ ÖLÇÜMÜ — SALT OKUR. Hiçbir şey yazmaz.
 *   set -a && . ./.env && set +a && npx tsx scripts/tekrar-olcum.ts
 */
import prisma from '../src/core/config/db';

const G = 86_400_000;
const now = new Date();
const gunOnce = (n: number) => new Date(+now - n * G);

async function main() {
  const out: string[] = [];
  const y = (s: string) => out.push(s);

  // ══ 1. ABONELİK: kim, hangi ay, gerçek mi hediye mi ══
  y('═══ 1. ABONELİK KADEMESİ ═══');
  const subs = await prisma.userSubscription.findMany({
    include: { subscriptionPlan: true, grantLogs: true },
    orderBy: { startsAt: 'asc' },
  });
  y(`  toplam UserSubscription: ${subs.length}`);
  const byStatus: Record<string, number> = {};
  for (const s of subs) byStatus[s.status] = (byStatus[s.status] ?? 0) + 1;
  y(`  status: ${JSON.stringify(byStatus)}`);
  for (const s of subs) {
    const yas = Math.floor((+now - +s.startsAt) / G);
    const gercek = s.originalTransactionId ? 'ODEYEN' : 'HEDIYE';
    const aylik = s.grantLogs.filter(g => g.reason === 'MONTHLY_RENEWAL');
    const idx = aylik.map(g => g.monthIndex).sort((a, b) => a - b);
    y(
      `   · tier${s.subscriptionPlan.tierLevel} ${s.status.padEnd(8)} ${gercek.padEnd(7)} ` +
        `yas=${yas}g autoRenew=${s.isAutoRenewing} exp=${s.expiresAt?.toISOString().slice(0, 10) ?? 'null'} ` +
        `MONTHLY_RENEWAL=[${idx.join(',')}] toplamGrant=${s.grantLogs.length}`,
    );
  }
  const gl = await prisma.subscriptionGrantLog.groupBy({
    by: ['reason', 'monthIndex', 'tierLevel'],
    _count: { _all: true },
  });
  y(`  GrantLog kirilimi:`);
  for (const g of gl.sort((a, b) => a.monthIndex - b.monthIndex))
    y(`   · ${g.reason} month=${g.monthIndex} tier=${g.tierLevel} adet=${g._count._all}`);
  const fiyatli = await prisma.subscriptionGrantLog.count({ where: { priceMilliunits: { not: null } } });
  y(`  priceMilliunits DOLU olan grant: ${fiyatli} / ${await prisma.subscriptionGrantLog.count()}`);

  // ══ 2. SEZON ══
  y('');
  y('═══ 2. SEZON ZİNCİRİ ═══');
  const sezonlar = await prisma.seasonDefinition.findMany({ orderBy: { startsAt: 'asc' } });
  for (const s of sezonlar) {
    const prog = await prisma.userSeasonProgress.findMany({ where: { seasonId: s.id } });
    const premium = prog.filter(p => p.premium).length;
    const xpVar = prog.filter(p => p.xp > 0).length;
    const claims = await prisma.userSeasonRewardClaim.groupBy({
      by: ['track'],
      where: { seasonId: s.id },
      _count: { _all: true },
    });
    const xpEvt = await prisma.seasonXpEvent.count({ where: { seasonId: s.id } });
    y(
      `  ${s.code}: status=${s.status} active=${s.active} ${s.startsAt.toISOString().slice(0, 10)}→${s.endsAt.toISOString().slice(0, 10)}`,
    );
    y(
      `     ilerleme=${prog.length} (xp>0: ${xpVar}) premiumSahip=${premium} claim=${JSON.stringify(claims.map(c => [c.track, c._count._all]))} xpEvent=${xpEvt} pack=${s.premiumPackKey ?? 'YOK'}`,
    );
  }

  // ══ 3. GÜNLÜK DÖNGÜ ══
  y('');
  y('═══ 3. GÜNLÜK DÖNGÜ (daily return + quest) ═══');
  for (const gun of [7, 30]) {
    const dr = await prisma.dailyReturnClaim.findMany({
      where: { createdAt: { gte: gunOnce(gun) } },
      select: { userId: true, streak: true, cycleDay: true },
    });
    const tekil = new Set(dr.map(d => d.userId));
    const streakDag: Record<number, number> = {};
    for (const d of dr) streakDag[d.streak] = (streakDag[d.streak] ?? 0) + 1;
    y(`  daily_return ${gun}g: claim=${dr.length} tekilOyuncu=${tekil.size} streakDagilimi=${JSON.stringify(streakDag)}`);
  }
  const drAll = await prisma.dailyReturnClaim.count();
  const drMaxStreak = await prisma.dailyReturnClaim.aggregate({ _max: { streak: true, cycleDay: true } });
  y(`  daily_return TÜM ZAMAN: claim=${drAll} maxStreak=${drMaxStreak._max.streak} maxCycleDay=${drMaxStreak._max.cycleDay}`);

  for (const gun of [7, 30]) {
    const q = await prisma.userQuestAssignment.findMany({
      where: { createdAt: { gte: gunOnce(gun) } },
      select: { userId: true, completedAt: true, claimedAt: true, dayKeyUtc: true },
    });
    const tekil = new Set(q.map(a => a.userId));
    const claimed = q.filter(a => a.claimedAt);
    const claimTekil = new Set(claimed.map(a => a.userId));
    const gunSayisi = new Map<string, Set<string>>();
    for (const a of claimed) {
      if (!gunSayisi.has(a.userId)) gunSayisi.set(a.userId, new Set());
      gunSayisi.get(a.userId)!.add(a.dayKeyUtc.toISOString().slice(0, 10));
    }
    y(
      `  quest ${gun}g: atama=${q.length} tekilOyuncu=${tekil.size} tamamlanan=${q.filter(a => a.completedAt).length} claim=${claimed.length} claimTekilOyuncu=${claimTekil.size}`,
    );
    y(`     claim eden oyuncu basina AYRI GUN: ${JSON.stringify([...gunSayisi.values()].map(s => s.size))}`);
  }
  const qd = await prisma.questDefinition.findMany({ select: { code: true, active: true, metric: true, target: true, rewardGold: true } });
  y(`  QuestDefinition: ${JSON.stringify(qd)}`);

  // ══ 4. DÖNÜŞ (app_open kohort proxy) ══
  y('');
  y('═══ 4. DÖNÜŞ — app_open install bazlı ═══');
  const opens = await prisma.analyticsEvent.findMany({
    where: { name: 'app_open', createdAt: { gte: gunOnce(30) } },
    select: { installId: true, userId: true, createdAt: true },
  });
  const gunSet = new Map<string, Set<string>>();
  for (const o of opens) {
    const k = o.installId ?? `u:${o.userId ?? '?'}`;
    if (!gunSet.has(k)) gunSet.set(k, new Set());
    gunSet.get(k)!.add(o.createdAt.toISOString().slice(0, 10));
  }
  const dagilim: Record<number, number> = {};
  for (const [, d] of gunSet) dagilim[d.size] = (dagilim[d.size] ?? 0) + 1;
  const cokGunlu = [...gunSet.values()].filter(d => d.size >= 2).length;
  y(`  30g app_open=${opens.length} tekilKurulum=${gunSet.size}`);
  y(`  AYRI GÜN SAYISI dagilimi (kurulum adedi): ${JSON.stringify(dagilim)}`);
  y(`  ≥2 ayrı günde dönen kurulum: ${cokGunlu} / ${gunSet.size}`);

  // ══ 5. BİLDİRİM HATTI ══
  y('');
  y('═══ 5. BİLDİRİM / HATIRLATMA HATTI ═══');
  const dt = await prisma.deviceToken.groupBy({ by: ['platform', 'enabled'], _count: { _all: true } });
  y(`  DeviceToken: ${JSON.stringify(dt.map(d => [d.platform, `enabled=${d.enabled}`, d._count._all]))}`);
  const dtToplam = await prisma.deviceToken.count();
  const dtCanli = await prisma.deviceToken.count({ where: { enabled: true, revokedAt: null } });
  y(`  DeviceToken toplam=${dtToplam} canli(enabled&!revoked)=${dtCanli}`);
  const nt = await prisma.notificationTemplate.findMany({
    select: { key: true, title: true, deepLink: true, variants: { select: { locale: true } } },
  });
  y(`  NotificationTemplate: ${nt.length} adet`);
  for (const t of nt)
    y(`   · key=${t.key} deepLink=${t.deepLink ?? 'YOK'} locales=[${t.variants.map(v => v.locale).join(',')}] title="${t.title}"`);
  const nd = await prisma.notificationDelivery.groupBy({ by: ['status'], _count: { _all: true } });
  y(`  NotificationDelivery TÜM ZAMAN: ${JSON.stringify(nd.map(d => [d.status, d._count._all]))}`);
  const nd7 = await prisma.notificationDelivery.count({ where: { createdAt: { gte: gunOnce(7) } } });
  y(`  NotificationDelivery 7g: ${nd7}`);
  const pref = await prisma.userNotificationPreference.count();
  const prefOn = await prisma.userNotificationPreference.count({ where: { pushEnabled: true } });
  y(`  UserNotificationPreference: ${pref} (pushEnabled=true: ${prefOn})`);

  // ══ 6. VIP / OFFERS / REWARD KAMPANYA ══
  y('');
  y('═══ 6. VIP / OFFERS / KAMPANYA ═══');
  const vipCfg = await prisma.vipTierConfig.count();
  const vipUser = await prisma.userVipStatus.groupBy({ by: ['tier'], _count: { _all: true } });
  const vipGrant = await prisma.vipPerkGrantLog.count();
  y(`  VipTierConfig=${vipCfg} UserVipStatus=${JSON.stringify(vipUser.map(v => [`tier${v.tier}`, v._count._all]))} VipPerkGrantLog=${vipGrant}`);
  const ot = await prisma.offerTemplate.findMany({
    select: { code: true, kind: true, active: true, windowHours: true, priority: true },
  });
  y(`  OfferTemplate: ${ot.length} → ${JSON.stringify(ot)}`);
  const os = await prisma.userOfferState.count();
  const oe = await prisma.offerEvent.groupBy({ by: ['type'], _count: { _all: true } });
  y(`  UserOfferState=${os} OfferEvent=${JSON.stringify(oe.map(o => [o.type, o._count._all]))}`);
  const rc = await prisma.rewardCampaign.findMany({
    select: { name: true, type: true, isActive: true, durationDays: true, currentParticipants: true },
  });
  y(`  RewardCampaign: ${JSON.stringify(rc)}`);
  const urc = await prisma.userRewardCampaign.groupBy({ by: ['status'], _count: { _all: true } }).catch(() => []);
  y(`  UserRewardCampaign: ${JSON.stringify(urc.map((u: { status: string; _count: { _all: number } }) => [u.status, u._count._all]))}`);

  // ══ 7. FLAG'LER ══
  y('');
  y('═══ 7. CONFIGURATION FLAGLERI ═══');
  const cfg = await prisma.configuration.findMany();
  for (const c of cfg) y(`   · ${JSON.stringify(c)}`);

  console.log(out.join('\n'));
  await prisma.$disconnect();
}

main().catch(async e => {
  console.error('HATA:', e?.message ?? e);
  await prisma.$disconnect().catch(() => undefined);
  process.exit(1);
});
