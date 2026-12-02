"""Synthetic QA fixture: lower Layer III global gain, preserving frame timing/text."""
def attenuate(raw):
 data=bytearray(raw);i=0;changed=0
 if data[:3]==b'ID3':i=10+sum((data[6+k]&127)<<(7*(3-k)) for k in range(4))
 while i+4<len(data):
  h=int.from_bytes(data[i:i+4],'big')
  if h>>21!=2047:break
  version=(h>>19)&3;layer=(h>>17)&3;assert version in (2,3) and layer==1
  rate=[44100,48000,32000][(h>>10)&3]//(1 if version==3 else 2)
  bitrate=([0,32,40,48,56,64,80,96,112,128,160,192,224,256,320] if version==3 else [0,8,16,24,32,40,48,56,64,80,96,112,128,144,160])[(h>>12)&15]*1000
  size=(144 if version==3 else 72)*bitrate//rate+((h>>9)&1);channels=1 if (h>>6)&3==3 else 2
  assert (h>>16)&1,'CRC fixture unsupported';start=i+4;bits=(9+(5 if channels==1 else 3)+4*channels) if version==3 else (8+channels)
  for g in range((2 if version==3 else 1)*channels):
   pos=bits+g*(59 if version==3 else 63)+21
   value=sum(((data[start+(pos+k)//8]>>(7-(pos+k)%8))&1)<<(7-k) for k in range(8));value=max(0,value-4)
   for k in range(8):
    offset=start+(pos+k)//8;mask=1<<(7-(pos+k)%8);data[offset]=(data[offset]&~mask)|(((value>>(7-k))&1)<<(7-(pos+k)%8))
  changed+=1;i+=size
 assert changed>10,'No complete audio fixture';return bytes(data)
