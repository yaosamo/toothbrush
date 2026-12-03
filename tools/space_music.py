"""Generates the space music loop (writes space.wav; encode with ffmpeg -af volume=-5.9dB to BrushWatch/Sounds/music_space.m4a)."""
import numpy as np, wave
SR=44100; BPM=80; beat=60/BPM; bar=4*beat; L=16*bar  # 48 s
N=int(L*SR); tail=int(8*SR)
out=np.zeros(N+tail); bells=np.zeros(N+tail)
def f(m): return 440*2**((m-69)/12)
t_all=np.arange(N+tail)/SR
# 8 chords, 2 bars each (MIDI notes)
chords=[[57,64,67,71,72],[53,60,64,67,71],[48,55,59,62,64],[52,59,62,66,67],
        [57,64,67,71,74],[53,60,64,69,71],[50,57,60,64,65],[52,59,64,68,71]]
roots=[45,41,36,40,45,41,38,40]
rng=np.random.default_rng(7)
seg=2*bar
for i,(ch,root) in enumerate(zip(chords,roots)):
    s0=i*seg; n=int((seg+2.5)*SR); t=np.arange(n)/SR
    env=np.minimum(1,t/1.6)*np.where(t>seg,np.maximum(0,1-(t-seg)/2.5),1)
    pad=np.zeros(n)
    for m in ch:
        for d in (-0.12,0,0.12):
            fr=f(m)*2**(d/12)
            pad+=np.sin(2*np.pi*fr*t+rng.random()*6)*0.6+0.12*np.sin(4*np.pi*fr*t)
    pad*=env*(1+0.15*np.sin(2*np.pi*0.25*t))/len(ch)/3
    bass=np.sin(2*np.pi*f(root-12)*t)*env*0.35+np.sin(2*np.pi*f(root)*t)*env*0.08
    a=int(s0*SR); out[a:a+n]+=pad*0.5+bass
    # twinkling bell arpeggio: 8th notes, sparse
    pat=[0,2,4,3,1,4,2,3]
    for k in range(16):
        if (k*7+i*3)%5==1: continue
        m=ch[pat[k%8]%len(ch)]+12+(12 if k%4==3 else 0)
        st=s0+k*beat/2; n2=int(1.6*SR); tt=np.arange(n2)/SR
        fr=f(m); v=0.5+0.5*rng.random()
        b=(np.sin(2*np.pi*fr*tt)+0.3*np.sin(2*np.pi*fr*2.76*tt)*np.exp(-tt*6))*np.exp(-tt*3.2)*v*0.22
        b*=np.minimum(1,tt/0.004)
        a=int(st*SR); bells[a:a+n2]+=b
# shooting stars: high glide down, quiet
for st in (5.0,21.5,37.0):
    n2=int(1.2*SR); tt=np.arange(n2)/SR
    fr=2600*np.exp(-tt*1.4); ph=2*np.pi*np.cumsum(fr)/SR
    s=np.sin(ph)*np.sin(np.pi*tt/1.2)**2*0.06
    a=int(st*SR); bells[a:a+n2]+=s
# echo on bells (dotted eighth), then mix
d=int(beat*0.75*SR); e=bells.copy()
for k in range(1,6): e[d*k:]+=bells[:-d*k]*(0.42**k)
mix=out+e
# simple reverb: a few comb filters
rev=np.zeros_like(mix)
for dl,g in ((0.0297,0.7),(0.0371,0.68),(0.0411,0.66),(0.0437,0.64)):
    D=int(dl*SR); y=mix.copy()
    for k in range(1,25): y[D*k:]+=mix[:-D*k]*(g**k) if D*k<len(mix) else 0
    rev+=y
mix=mix*0.7+rev*0.08
# wrap the tail onto the start so it loops seamlessly
loop=mix[:N].copy(); loop[:tail]+=mix[N:N+tail]
loop/=np.max(np.abs(loop))*1.12
# stereo: slight width via tiny delay
R=np.roll(loop,int(0.011*SR))
st=np.stack([loop,R],1)
w=wave.open('space.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(SR)
w.writeframes((st*32767).astype('<i2').tobytes());w.close()
print('ok',N/SR)
