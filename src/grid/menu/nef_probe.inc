/* v24 controlled writer; logger and writer share the existing native gate. */
#define DG_OFFSET 0x11e0u
#define DG_BYTES 536u
#define DG_ROWS 6u
#define DG_GATE 0x13f8u
#define DG_MAGIC 0x3544474eu
#define PROBE __attribute__((section(".probe"),noinline))
#define AUX __attribute__((section(".probe_aux"),noinline))
#define DUMP __attribute__((section(".probe_dump"),noinline))
void AUX nef_probe_init(uint8_t *raw) {
 volatile uint32_t *d=(volatile uint32_t *)(raw+DG_OFFSET);
 FN(void (*)(void *,uint32_t),0x101ebde7)(raw+DG_GATE,0);
 if(*(volatile int32_t *)(raw+DG_GATE)<=0)return;
 d[1]=5;d[0]=DG_MAGIC;
}
static uint32_t AUX dg_ptr(uint32_t p,uint32_t n,uint32_t align) {
 return !(p&align)&&p>=0xc1000000u&&p<=0xcfffffffu-n;
}
static uint32_t AUX dg_overlap(uint32_t p,uint32_t n,uint32_t ui) {
 return p>=ui?p-ui<0x1400u:ui-p<n;
}
void PROBE nef_probe(uint32_t ctx,uint32_t entry,uint32_t payload,uint32_t input) {
 uint32_t ui=menu_owner();if(!ui)return;
 /* Reject owner aliases before the semaphore or even reject statistics write.
  * Largest native capacity is conservative for non-format1 inputs too. */
 if(dg_overlap(ctx,0x34,ui)||dg_overlap(entry,12,ui)||dg_overlap(input,12,ui)||dg_overlap(payload,13279,ui))return;
 volatile uint32_t *d=(volatile uint32_t *)(uintptr_t)(ui+DG_OFFSET);
 if(d[0]!=DG_MAGIC||d[1]!=5)return;
 void *gate=(void *)(uintptr_t)(ui+DG_GATE);
 if(FN(uint32_t (*)(void *),0x101ebead)(gate)!=1)return;
 if(!enabled_now())goto release;
 if(!dg_ptr(ctx,0x34,3))goto release;
 if(!dg_ptr(entry,12,1))goto release;
 if(!dg_ptr(input,12,3))goto release;
 uint32_t fmt=*(volatile uint8_t *)(uintptr_t)ctx,cap=fmt==1||fmt==2?12288:13279;
 if(!dg_ptr(payload,cap,3))goto release;
 uint32_t core=current_core();if(!core)goto release;
 typedef uint32_t (*Capture)(uint32_t,uint32_t,uint32_t,uint32_t,uint32_t,volatile uint32_t *,uint32_t);
 FN(Capture,core+0x901)(ctx,entry,payload,input,ui,0,core);
release:
 FN(void (*)(void *),0x101ebe71)(gate);
}
