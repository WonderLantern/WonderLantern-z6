/* Private card preferences. Shared ensure reads; only the native save event
 * worker writes. No code/config/state pointer into reloadable GRIDCORE. */
#define PF(name) __attribute__((section(".pref_" #name),noinline))
#define PREF_MAGIC 0x314d474eu
typedef struct {
 uint32_t task,loaded,packed,generation,active,desired,known,changed,error,blocked,core,epoch,request,revision;
} Prefs;
typedef struct {uint32_t native[14],ui,magic;uint8_t config[28];} PrefTask;
_Static_assert(sizeof(Prefs)==56,"private UI gap");
_Static_assert(sizeof(PrefTask)==92,"native task/config ownership");
static Prefs *pref_at(uint32_t ui) {return (Prefs *)(uintptr_t)(ui+0x1108);}
static uint32_t pref_lock(void) {return FN(uint32_t (*)(uint32_t),0x10170df1)(0xc29a8e4c)==1;}
static void pref_unlock(void) {FN(void (*)(uint32_t),0x10170deb)(0xc29a8e4c);}
/* Host +528/+530 are permanent across its identity rebind. No GUI callback
 * enters this file gate. An admitted old transaction may finish after reset;
 * new-generation reads/writes wait for it, without delaying native reset. */
static uint32_t file_enter(uint32_t ui) {
 if(!pref_lock())return 0;
 uint32_t o=FN(Lookup,LOOKUP_ADDRESS)(),h=0;
 if(menu_owner()==ui && o) {
  h=*(volatile uint32_t *)(uintptr_t)(o-24);
  uint32_t *initialized=(uint32_t *)(uintptr_t)(h+0x528);
  if(!*initialized) {
   FN(void (*)(void *,uint32_t),0x101ebde7)((void *)(uintptr_t)(h+0x530),0);
   *initialized=*(volatile int32_t *)(uintptr_t)(h+0x530)>0?1:2;
  }
  if(*initialized!=1)h=0;
 }
 pref_unlock();if(!h)return 0;
 uint32_t gate=h+0x530;
 if(FN(uint32_t (*)(void *),0x101ebead)((void *)(uintptr_t)gate)!=1)return 0;
 if(!pref_lock())goto rejected;
 uint32_t live=menu_owner()==ui && FN(Lookup,LOOKUP_ADDRESS)()==o;
 pref_unlock();if(live)return gate;
rejected:
 FN(void (*)(void *),0x101ebe71)((void *)(uintptr_t)gate);return 0;
}
static void file_leave(uint32_t gate) {FN(void (*)(void *),0x101ebe71)((void *)(uintptr_t)gate);}
void *PF(zero) memset(void *dst,int value,unsigned n) {volatile uint8_t *p=dst;for(unsigned i=0;i<n;i++)p[i]=(uint8_t)value;return dst;}
#include "prefs_io.inc"
/* The callback adapter passes native loop's persistent r4 as the C argument. */
void __attribute__((naked,section(".pref_callback"))) pref_callback(void) {__asm__ volatile("mov r1,r4\nldr r2,[r4,#56]\ncmp r2,#0\nbeq.w pref_auto\nb.w pref_worker");}
static uint32_t PF(task_init) pref_task_init(PrefTask *t) {
 t->native[13]=1;
 const uint8_t *stock=(const uint8_t *)0xc18fe314;
 for(uint32_t i=0;i<28;i++)t->config[i]=stock[i];
 *(uint32_t *)(t->config+16)=0x44495247; /* GRIDMEM */
 *(uint32_t *)(t->config+20)=t->ui?0x004d454d:0x00494e49;
 FN(void (*)(void *,void *),0x10171009)(&t->native[8],t->config+16);
 if((int32_t)t->native[8]<=0)goto failed;
 t->native[11]=(uintptr_t)pref_callback;t->native[12]=1;
 uint32_t result=FN(uint32_t (*)(void *,uint32_t,void *),0x10170bf7)(t,0x10170ced,t->config);
 if((int32_t)t->native[0]>0) {
  if(!result && !FN(uint32_t (*)(void *),0x10170d33)(t)) {
   __asm__ volatile("dsb sy" ::: "memory");t->native[13]=2;return 1;
  }
 }
failed:
 t->native[13]=3;return 0; /* retain task, event and config: delete is not join */
}
static void PF(notify) pref_notify(uint32_t ui) {
 Prefs *p=pref_at(ui);
 if(!p->loaded || p->blocked || !p->task || p->task==~0u)return;
 PrefTask *t=(PrefTask *)(uintptr_t)p->task;
 if(t->native[13]==2 && FN(uint32_t (*)(void *,uint32_t),0x10170d39)(t,1))p->error=2;
}
/* GUI-side update and worker snapshots share only this short native mutex. */
static void PF(change) pref_change(uint32_t ui,uint32_t mask,uint32_t value) {
 if(!pref_lock())return;
 if(menu_owner()==ui) {
  Prefs *p=pref_at(ui);
  if(mask==1){p->desired=(p->desired&~1u)|(value&1);p->request=value+1;}
  if(mask==2){*(volatile uint32_t *)(uintptr_t)(ui+0x1100)=value;p->desired=(p->desired&3)|(value<<2);}
  if(mask==4){*(volatile uint32_t *)(uintptr_t)(ui+0x1104)=value;p->desired=(p->desired&~2u)|((value&1)<<1);}
  p->changed|=mask;p->revision++;__asm__ volatile("dmb sy" ::: "memory");
 }
 pref_unlock();pref_notify(ui);
}
/* Called once inside serialized ensure. The save worker
 * cannot start file service until this read and publication have finished. */
static void PF(load) pref_load(uint32_t ui) {
 Prefs *p=pref_at(ui);if(p->loaded)return;
 uint32_t transaction=file_enter(ui);if(!transaction)return;
 uint32_t r[2][4]={{0}},a=pref_fetch(2,r[0]),b=0,known=4;
 if(!a) {a=pref_fetch(0,r[0]);b=pref_fetch(1,r[1]);known=(a|b)&1?8:0;}
 uint32_t v[2]={a&1,b&1},blocked=(a|b)&16,error=((a|b)>>5)&1;
 uint32_t best=v[0]?0:1,packed=7,seq=0,active=~0u,ambiguous=0;
 if(v[0]&&v[1]) {
  uint32_t delta=r[0][1]-r[1][1];
  ambiguous=delta==0x80000000u || (!delta && r[0][2]!=r[1][2]);
  best=delta<0x80000000u?0:1;
 }
 if(ambiguous)blocked=1;
 else if(v[0]||v[1]){active=best;packed=r[best][2];seq=r[best][1];}
 if(!pref_lock()){file_leave(transaction);return;}
 if(menu_owner()==ui) {
  p->packed=packed;p->generation=seq;p->active=active;p->known=known;p->blocked=blocked;p->error=error;
  uint32_t changed=p->changed,desired=packed;
  if(changed&1)desired=(desired&~1u)|(p->desired&1);
  if(changed&2)desired=(desired&3)|(p->desired&~3u);
  if(changed&4)desired=(desired&~2u)|(p->desired&2);
  /* The serializer's try gate protects the ratio/flag pair as in v25. */
  void *gate=(void *)(uintptr_t)(ui+0x13f8);
  if(FN(uint32_t (*)(void *),0x101ebead)(gate)==1) {
   *(volatile uint32_t *)(uintptr_t)(ui+0x1100)=desired>>2;
   *(volatile uint32_t *)(uintptr_t)(ui+0x1104)=(desired>>1)&1;
   FN(void (*)(void *),0x101ebe71)(gate);
   p->desired=desired;p->loaded=1;
  }
 }
 pref_unlock();file_leave(transaction);
}
/* Serialized native event callback. Never calls GUI widgets or RAM core. */
static void guide_prepare(uint32_t ui);
void PF(worker) pref_worker(uint32_t bits,PrefTask *t) {
 if(!(bits&1) || t->magic!=PREF_MAGIC || t->native[13]!=2)return;
 uint32_t ui=t->ui;
 guide_prepare(ui);
 uint32_t transaction=file_enter(ui);if(!transaction)return;
 if(!pref_lock()){file_leave(transaction);return;}
 if(menu_owner()!=ui){pref_unlock();file_leave(transaction);return;}
 Prefs *p=pref_at(ui);
 if(p->task!=(uintptr_t)t || !p->loaded || p->blocked || (p->desired==p->packed && !(p->known&8))){pref_unlock();file_leave(transaction);return;}
 uint32_t target=2;
 uint32_t r[4]={PREF_MAGIC,p->generation+1,p->desired,0},known=p->known;
 pref_unlock();r[3]=pref_crc(r);
 uint32_t result=pref_write(target,(known&4)?0x302:0x102,r);
 if(result&1)p->known|=1u<<target; /* worker-private ownership, even if ack lock fails */
 if(!pref_lock()){file_leave(transaction);return;}
 uint32_t again=0;
 if(menu_owner()==ui && p->task==(uintptr_t)t) {
  if(result==3){p->packed=r[2];p->generation=r[1];p->active=target;p->known&=~8u;p->error=0;again=p->desired!=r[2];}
  else p->error=1; /* retain pending; a later explicit action retries */
 }
 pref_unlock();file_leave(transaction);if(again)pref_notify(ui);
}
/* Called only with shared ensure admission (boot or GUI caller). Restore is
 * completed before GRIDSTAT; the separate save worker never calls RAM code. */
void PF(finish) pref_finish(void) {
 uint32_t ui=menu_init();if(!ui)return;
 Prefs *p=pref_at(ui);pref_load(ui);if(!p->loaded)return;
 uint32_t c=loaded_core(),owner=FN(Lookup,LOOKUP_ADDRESS)();if(!c || !owner)return;
 if(!pref_lock())return;
 if(menu_owner()!=ui || c!=grid_self() || loaded_core()!=c || FN(Lookup,LOOKUP_ADDRESS)()!=owner) {pref_unlock();return;}
 uint32_t epoch=*(volatile uint32_t *)(uintptr_t)(owner+24);
 uint32_t state=*(volatile uint32_t *)(uintptr_t)(c+0x8e0);
 if(!state) {pref_unlock();return;}
 /* Init has completed before admission. This control path only toggles and
  * cleans cache; no allocator or filesystem call may run under this lock. */
 uint32_t want=p->desired&1;
 if(enabled_now()!=want)FN(void (*)(uint32_t,uint32_t),c|1)(owner,0);
 p->core=c;p->epoch=epoch;p->request=0;
 pref_unlock();
 if(!p->task) {
  p->task=~0u;
  PrefTask *t=FN(Alloc,0x10164a45)(sizeof(PrefTask),0);
  if(t) {
   memset(t,0,sizeof(*t));t->ui=ui;t->magic=PREF_MAGIC;
   p->task=(uintptr_t)t;pref_task_init(t);
  }
 }
 guide_prepare(ui);pref_notify(ui);native_refresh();
}
uint32_t PF(action) pref_action(uint32_t want) {
 uint32_t ui=menu_owner();if(!ui)return 0;
 pref_change(ui,1,want);
 /* State is already initialized: toggling cannot enter a loader here. */
 uint32_t c=loaded_core(),o=FN(Lookup,LOOKUP_ADDRESS)();
 if(c && o && *(volatile uint32_t *)(uintptr_t)(c+0x8e0) && pref_lock()) {
  if(menu_owner()==ui && c==grid_self() && loaded_core()==c && FN(Lookup,LOOKUP_ADDRESS)()==o && enabled_now()!=want)
   FN(void (*)(uint32_t,uint32_t),c|1)(o,0);
  pref_unlock();
 }
 grid_request();
 menu_main_select(ui+0x560);
 FN(void (*)(uint32_t,uint32_t,uint32_t),0x103fd90f)(0x103fd425,3,7);return 0;
}
