/* Called only before publishing the permanent UI. Core bytes never become
 * permanent GUI pointers. BOOTSTRAP has checked exact7860-byte body length. */
static uint32_t __attribute__((section(".locale"),noinline)) grid_locale_copy(uint8_t *p,uint32_t core) {
 const uint8_t *s=(const uint8_t *)(uintptr_t)(core+GRID_LOCALE_OFFSET);
 const uint32_t *h=(const uint32_t *)s;
 if(h[0]!=0x334c474e || h[1]>1 || h[2]!=384 || h[3])return 0;
 const uint16_t *table=(const uint16_t *)(s+16);
 for(uint32_t i=0;i<20;i++) {
  uint32_t off=table[i*2],len=table[i*2+1];
  if((off|len)&1)return 0;
  if(off<96 || off>=384 || len>382-off || *(const uint16_t *)(s+off+len))return 0;
  if((0xc0060u>>i)&1u) {
   uint32_t slot=i<7?i-5:i-16;
   if(off!=320+slot*16 || len!=(h[1]?14u:12u))return 0;
  } else if(off>=320 || len>318-off)return 0;
 }
 for(uint32_t i=0;i<224;i++)p[0x720+i]=s[96+i];
 for(uint32_t i=0;i<64;i++)p[0x640+i]=s[320+i];
 for(uint32_t i=0;i<20;i++) {
  uint32_t off=table[i*2];
  *(uint32_t *)(p+0x680+i*8)=(uintptr_t)p+(off<320?0x720+off-96:0x640+off-320);
  *(uint32_t *)(p+0x684+i*8)=table[i*2+1];
 }
 *(uint32_t *)(p+0x63c)=h[1];
 return 1;
}

void __attribute__((section(".locale"),noinline)) menu_text_style(uint8_t *w,uint32_t en) {
 *(uint32_t *)(w+52)=en?1:8;
 w[25]=en?16:2;
 *(uint16_t *)(w+12)=*(uint16_t *)(w+14)=en?36:38;
 w[18]=en?75:98;
}
