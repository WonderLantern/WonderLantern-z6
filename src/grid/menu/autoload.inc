/* Private permanent boot task. Prefix+12 anchors its unique epoch; +16 is
 * the short admission token. No filesystem operation holds the GUI mutex. */
typedef struct {PrefTask task;uint32_t waited;} BootTask;
_Static_assert(sizeof(BootTask)==96,"permanent boot epoch");
static uint32_t PF(epoch) boot_owner(BootTask *t) {
 uint32_t o=FN(Lookup,LOOKUP_ADDRESS)();
 return o && *(volatile uint32_t *)(uintptr_t)(o-20)==(uintptr_t)t &&
  *(volatile uint32_t *)(uintptr_t)(o+24)==(uintptr_t)t?o:0;
}
BootTask *pref_arm(void) {
 uint32_t o=FN(Lookup,LOOKUP_ADDRESS)();if(!o)return 0;
 BootTask *t=*(BootTask **)(uintptr_t)(o-20);if(t)return t;
 t=FN(Alloc,0x10164a45)(sizeof(*t),0);if(!t)return 0;
 memset(t,0,sizeof(*t));t->task.magic=PREF_MAGIC;
 if(!pref_lock()) {FN(Free,0x10164a57)(t);return 0;}
 o=FN(Lookup,LOOKUP_ADDRESS)();
 if(!o || loaded_core()!=grid_self() || *(volatile uint32_t *)(uintptr_t)(o-20) ||
    *(volatile uint32_t *)(uintptr_t)(o+20)) {
  pref_unlock();FN(Free,0x10164a57)(t);return 0;
 }
 *(volatile uint32_t *)(uintptr_t)(o+24)=(uintptr_t)t;
 *(BootTask **)(uintptr_t)(o-20)=t;
 __asm__ volatile("dmb sy" ::: "memory");pref_unlock();
 if(pref_task_init(&t->task))FN(uint32_t (*)(void *,uint32_t),0x10170d39)(t,1);
 return t; /* Published task/config/epoch are never freed. */
}
static uint32_t boot_claim(BootTask *t) {
 if(!t || !pref_lock())return 0;
 uint32_t o=boot_owner(t);
 if(o && !*(volatile uint32_t *)(uintptr_t)(o-16))
  *(volatile uint32_t *)(uintptr_t)(o-16)=(uintptr_t)t;
 else o=0;
 pref_unlock();return o;
}
/* Load-only for boot, version page and every menu request. */
void pref_ensure(void) {
 BootTask *t=pref_arm();uint32_t o=boot_claim(t);if(!o)return;
 uint32_t status[6]={0x31305247,0,0,0,0,0};
 status[1]=FN(uint32_t (*)(uint32_t,const char *),BOOTSTRAP_ADDRESS)(o,(const char *)COREPATH_ADDRESS);
 if(boot_owner(t)==o && loaded_core()) {
  uint32_t c=loaded_core();
  status[2]=FN(uint32_t (*)(uint32_t,const char *,uint32_t,uint32_t),c+0x11)(0,0,0,o);
  if(boot_owner(t)==o) {
   pref_finish();
  }
 }
 uint32_t pending=0;
 if(pref_lock()) {
  uint32_t ui=menu_owner();if(ui && pref_at(ui)->loaded)pending=pref_at(ui)->request;
  if(boot_owner(t)==o && *(volatile uint32_t *)(uintptr_t)(o-16)==(uintptr_t)t)
   *(volatile uint32_t *)(uintptr_t)(o-16)=0;
  pref_unlock();
 }
 if(pending && status[2] && boot_owner(t)==o && t->task.native[13]==2)FN(uint32_t (*)(void *,uint32_t),0x10170d39)(t,1);
}
void __attribute__((section(".guide_tail"))) pref_auto(uint32_t bits,PrefTask *task) {
 BootTask *t=(BootTask *)task;
 if(!(bits&1) || t->task.magic!=PREF_MAGIC || t->task.native[13]!=2 || !boot_owner(t))return;
 if(!t->waited) {t->waited=1;FN(void (*)(uint32_t),0x10170ccb)(5000);}
 for(uint32_t i=0;i<32 && boot_owner(t);i++) {
  uint32_t d=FN(uint32_t (*)(const char *),0x1026677f)("A:");
  if(d<2 && !FN(uint32_t (*)(uint32_t),0x10266751)(d)) {pref_ensure();return;}
  FN(void (*)(uint32_t),0x10170ccb)(250);
 }
}
