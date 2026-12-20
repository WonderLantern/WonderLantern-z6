/* Appended private code in the same paired GRIDCORE, not a new module ABI. */
#include <stdint.h>
#define ENTRY __attribute__((section(".entry")))
static uint32_t ptr(uint32_t p,uint32_t n,uint32_t align){return !(p&align)&&p>=0xc1000000u&&p<=0xcfffffffu-n;}
static uint32_t word(uint32_t p){return *(volatile uint32_t *)(uintptr_t)p;}
static uint32_t half(uint32_t p){return *(volatile uint16_t *)(uintptr_t)p;}
static uint32_t pair(uint32_t p){return half(p)|(half(p+2)<<16);}
static uint32_t overlaps(uint32_t p,uint32_t n,uint32_t q,uint32_t m){return p>=q?p-q<m:q-p<n;}
static uint32_t hash(uint32_t p,uint32_t n){uint32_t h=2166136261u;for(uint32_t i=0;i<n;i++)h=(h^*(volatile uint8_t *)(uintptr_t)(p+i))*16777619u;return h;}
uint32_t patch_xmp(uint8_t *,uint32_t,uint32_t,uint32_t,uint32_t);
/* Caller owns the existing nonblocking gate and proves ctx/entry/input/payload.
 * One slot read defines serializer-time choice, not an exposure-time snapshot.
 * row may be NULL when diagnostics are full; writing still proceeds. */
uint32_t ENTRY crop_capture(uint32_t ctx,uint32_t entry,uint32_t payload,uint32_t input,uint32_t ui,volatile uint32_t *row,uint32_t core){
 uint32_t fmt=*(volatile uint8_t *)(uintptr_t)ctx,cap=fmt==1||fmt==2?12288:13279;
 if(overlaps(payload,cap,ui,0x1400)||overlaps(ctx,0x34,ui,0x1400)||overlaps(entry,12,ui,0x1400)||overlaps(input,12,ui,0x1400))return 18;
 uint32_t slot=word(ui+0x1100),meta=word(input+4),image=word(input+8),raw=0;
 uint32_t orientation=255,thumb=0xffffffffu,wh=0xffffffffu,lt=0xffffffffu,rb=0xffffffffu,prefix=65535,mode=255;
 uint32_t source=0xffffffffu,source_n=0xffffffffu;
 if(ptr(image,0x28,3)){
  raw=word(image+4);uint32_t d=word(image+0x18);
  if(ptr(d,10,1))thumb=pair(d+6);
 }
 if(ptr(raw,6,1)){wh=pair(raw+2);prefix=half(raw);}
 if(ptr(meta,0x27ac,3)){
  orientation=*(volatile uint8_t *)(uintptr_t)(meta+0x24fd);mode=*(volatile uint8_t *)(uintptr_t)(meta+0x170);
  lt=pair(meta+0x182);rb=pair(meta+0x186);source_n=word(meta+0x27a4);source=word(meta+0x27a8);
 }
 uint32_t pre=row?hash(payload,cap):0,status=16;
 if(word(ui+0x1104)!=1){status=21;goto done;}
 if(fmt!=1||*(volatile uint8_t *)(uintptr_t)(ctx+0x19)!=0||word(ctx+0x30)!=1)goto done;
 status=17;
 if(wh!=(6064u|(4040u<<16))||prefix!=1025||mode!=0||lt!=(8u|(8u<<16))||rb!=(6056u|(4032u<<16)))goto done;
 status=20;if(orientation>1)goto done;
 status=18;
 if(overlaps(payload,cap,0xc27f3f60,0x3400)||overlaps(payload,cap,ctx,0x34)||overlaps(payload,cap,entry,12)||
    overlaps(payload,cap,input,12)||overlaps(payload,cap,ui,0x1400)||overlaps(payload,cap,meta,0x27ac)||
    overlaps(payload,cap,image,0x28)||overlaps(payload,cap,raw,6)||overlaps(payload,cap,core,8192))goto done;
 if(source_n && (!ptr(source,source_n,0)||source_n>12288||overlaps(payload,cap,source,source_n)))goto done;
 status=patch_xmp((uint8_t *)(uintptr_t)payload,cap,slot,(6048u|(4024u<<16)),orientation?8:1);
done:
 if(row){
  row[1]=fmt|((uint32_t)*(volatile uint8_t *)(uintptr_t)(ctx+0x19)<<8)|((word(ctx+0x30)>254?255:word(ctx+0x30))<<16)|(orientation<<24);
  row[2]=slot;row[3]=pair(entry+8);row[4]=status==1||status==2?hash(payload,cap):pre;row[5]=thumb;row[6]=pre;row[7]=wh;
  row[8]=prefix|(mode<<16);row[9]=source;row[10]=source_n;row[11]=lt;row[12]=rb;row[13]=meta;row[14]=image;
  row[15]=payload;row[16]=ctx;row[17]=entry;row[18]=status;
 }
 return status;
}
#include "patch_xmp.c"
