import json,sys,statistics as st
L=[json.loads(l) for l in open(sys.argv[1])]
ac=[x for x in L if x['yon']=='istek' and x['yontem']=='POST' and x['yol']=='/sk/onboarding/strike']
t0=ac[-1]['t']
g=[x for x in L if x['t']>=t0 and x['yol']=='/sk/onboarding/strike/:id']
ist=[x['t'] for x in g if x['yon']=='istek']
yan=[x for x in g if x['yon']=='yanit']
son=[x for x in yan if x['sonuc']][0]
ist=[t for t in ist if t<=son['t']]
bitisler=[x['t']+x['kalanMs'] for x in yan if isinstance(x.get('kalanMs'),(int,float)) and x['kalanMs']==x['kalanMs'] and not x['sonuc']]
bitis=st.median(bitisler)
aral=[b-a for a,b in zip(ist,ist[1:])]
rtt=[y['t']-i for i,y in zip(ist,yan)]
sure=(ist[-1]-ist[0])/1000
print(f"GET sayısı {len(ist)} · süre {sure:.2f} sn · hız {(len(ist)-1)/sure:.2f} istek/sn")
print(f"aralık ms: medyan {st.median(aral):.0f} · min {min(aral)} · max {max(aral)}")
print(f"RTT ms: medyan {st.median(rtt):.0f} · max {max(rtt)}")
print(f"bitiş (sunucu remainingMs'ten, medyan) → sonuç yanıtı: {son['t']-bitis:.0f} ms")
print(f"açılış POST → sonuç: {(son['t']-t0)/1000:.2f} sn")
