static uint32_t PF(crc) pref_crc(const uint32_t *r) {
 return FN(uint32_t (*)(const void *,uint32_t,uint32_t),CRC_ADDRESS)(r,12,0);
}
static const char pref_paths[2][16] __attribute__((section(".pref_paths")))={"A:\\GRIDSET0.BIN","A:\\GRIDSET1.BIN"};
static const char *pref_path(uint32_t index) {return index<2?pref_paths[index]:(const char *)CONFIGPATH_ADDRESS;}
static int32_t PF(size) pref_size(int32_t h) {
 uint32_t size=~0u,pos=~0u;
 uint32_t ok=FN(uint32_t (*)(int32_t,int32_t,uint32_t,uint32_t *),0x1027dc07)(h,0,2,&size)==1 && size<=16;
 if(ok)ok=FN(uint32_t (*)(int32_t,int32_t,uint32_t,uint32_t *),0x1027dc07)(h,0,0,&pos)==1 && pos==0;
 return ok?(int32_t)size:-1;
}
/* -1 unknown/read failure; -2 known missing; >=0 exact closed length. */
static int32_t PF(read) pref_read(uint32_t index,uint32_t r[4]) {
 int32_t h=FN(int32_t (*)(const char *,uint32_t,uint32_t),0x1027db33)(pref_path(index),0,32);
 if(h<0)return (uint32_t)h==0x80000010u?-2:-1;
 int32_t size=pref_size(h);uint32_t actual=~0u,ok=size>=0;
 if(ok)ok=FN(int32_t (*)(int32_t,void *,uint32_t,uint32_t *),0x1027dba9)(h,r,16,&actual)==0 && actual==(uint32_t)size;
 int32_t closed=FN(int32_t (*)(int32_t),0x1027db5d)(h);
 return ok && closed==0?(int32_t)size:-1;
}
static uint32_t PF(write) pref_write(uint32_t index,uint32_t flags,const uint32_t r[4]) {
 int32_t h=FN(int32_t (*)(const char *,uint32_t,uint32_t),0x1027db33)(pref_path(index),flags,32);
 if(h<0)return 0;
 uint32_t actual=~0u;
 FN(void (*)(const void *,uint32_t),0x101ebd3d)(r,16);
 uint32_t ok=FN(int32_t (*)(int32_t,const void *,uint32_t,uint32_t *),0x1027dbd9)(h,r,16,&actual)==0 && actual==16;
 if(FN(int32_t (*)(int32_t),0x1027db5d)(h)!=0)ok=0;
 if(!ok)return 1;
 uint32_t check[4]={0};if(pref_read(index,check)!=16)return 1;
 for(uint32_t i=0;i<4;i++)if(check[i]!=r[i])return 1;
 return 3;
}
static uint32_t PF(valid) pref_valid(const uint32_t r[4]) {
 uint32_t packed=r[2],slot=packed>>2;
 return r[0]==PREF_MAGIC && !(packed&~63u) && slot>=1 && slot<=10 && r[3]==pref_crc(r);
}

/* 0=missing, bit0=valid, bit1=owned/present, bit4=blocked, bit5=I/O error. */
static uint32_t PF(fetch) pref_fetch(uint32_t index,uint32_t r[4]) {
 int32_t n=pref_read(index,r);
 if(n==-2)return 0;
 if(n==-1)return 48;
 if(n>=4 && r[0]!=PREF_MAGIC)return 16;
 return 2u+(n==16 && pref_valid(r));
}
