/* Native-grid menu and LCD source window. No image-buffer writes or GPU API. */
#include <stdint.h>
#define FN(type,addr) ((type)(uintptr_t)(addr))
#define MENU_SELECT __attribute__((section(".menu_ready"),noinline))
#define MENU_OPS __attribute__((section(".menu_ops"),noinline))
typedef uint32_t (*Lookup)(void);
typedef void *(*Alloc)(uint32_t,uint32_t);
typedef void (*Free)(void *);
#include "menu_resource.h"
#include "locale.inc"
extern uint32_t grid_self(void);
uint32_t menu_owner(void);
void nef_probe_init(uint8_t *raw);
static uint32_t loaded_core(void) {
 uint32_t owner=FN(Lookup,LOOKUP_ADDRESS)();
 if(!owner || *(volatile uint32_t *)(uintptr_t)owner!=1) return 0;
 uint32_t core=((volatile uint32_t *)(uintptr_t)owner)[2];
 if(!core || *(volatile uint32_t *)(uintptr_t)(core+0x8e4)!=GRID_PAIR) return 0;
 return core;
}
/* Visibility/capture admission is separate from raw init/control state.
 * Default-enabled core publication must never bypass a saved OFF preference. */
static uint32_t current_core(void) {
 uint32_t p=menu_owner();
 return p && *(volatile uint32_t *)(uintptr_t)(p+0x110c)==1 &&
  (*(volatile uint32_t *)(uintptr_t)(p+0x111c)&1)?loaded_core():0;
}
void native_refresh(void) {
 if(loaded_core()) FN(void (*)(uint32_t),0x1037990d)(1);
}
uint32_t native_count(uint32_t unused,uint32_t axis,uint32_t original) {
 (void)unused;uint32_t core=current_core();if(!core || axis>1) return original;
 uint32_t state=*(volatile uint32_t *)(uintptr_t)(core+0x8e0);
 if(!state || *(volatile uint32_t *)(uintptr_t)state!=1) return original;
 uint32_t menu=menu_owner();uint32_t slot=menu?*(volatile uint32_t *)(uintptr_t)(menu+0x1100):1;
 if(slot>=2 && slot<=10) return 0;
 return FN(uint32_t (*)(uint32_t,uint32_t,uint32_t),core+0x801)(unused,axis,original);
}
/* Called after stock clipping, before stock layer4 publication. The stock
 * clip count limit cannot represent two opposite full-span borders. */
void aspect_geometry(uint32_t mask,uint16_t *g) {
 if((mask!=1 && mask!=2 && mask!=4) || (uintptr_t)g!=0xc2020f08) return;
 uint32_t core=current_core();if(!core) return;
 uint32_t state=*(volatile uint32_t *)(uintptr_t)(core+0x8e0);
 if(!state || *(volatile uint32_t *)(uintptr_t)state!=1) return;
 uint32_t menu=menu_owner();if(!menu) return;
 uint32_t slot=*(volatile uint32_t *)(uintptr_t)(menu+0x1100);
 if(slot>=6 && slot<=10) {
  /* The native converter encodes count minus one. Park both groups
   * outside the display as in the aspect-ratio path. */
  g[1]=g[6]=8192;
  g[5]=g[11]=1;
  return;
 }
 if(mask==1) g[13]=2;
 if(slot<2 || slot>5) return;
 const volatile uint32_t *rect=(const volatile uint32_t *)0xc2020f28;
 uint32_t edge[4];
 for(uint32_t i=0;i<4;i++) {
  uint32_t bits=rect[i],abs=bits&0x7fffffffu;
  /* Exact floor/ceil of nonnegative IEEE754 binary32, including -0.
   * Avoid pulling a generic soft-float runtime into the fixed ROM cave. */
  if((bits>>31 && abs) || abs>0x46fffc00u)return;
  int32_t exponent=(int32_t)(abs>>23)-127;
  uint32_t value=0,remainder=abs!=0;
  if(exponent>=0) {
   uint32_t shift=23-(uint32_t)exponent,mantissa=0x800000u|(abs&0x7fffffu);
   value=mantissa>>shift;remainder=(mantissa&((1u<<shift)-1))!=0;
  }
  edge[i]=value+((i<2)?remainder:0);
 }
 uint32_t left=(edge[0]+1)&~1u,top=(edge[1]+1)&~1u;
 uint32_t right=edge[2]&~1u,bottom=edge[3]&~1u;
 if(right<=left || bottom<=top) return;
 uint32_t width=right-left,height=bottom-top;
 const uint16_t numerators[4]={21,65,4,235},denominators[4]={9,25,3,100};
 uint32_t n=numerators[slot-2],d=denominators[slot-2];
 if(width*d>height*n) width=(height*n/d)&~1u;
 else height=(width*d/n)&~1u;
 /* Keep origins, extents and repeat distances even. LCD stock width1
  * becomes width2 for ratio borders; native palette/flags stay unchanged. */
 uint32_t thickness=(g[13]+1u)&~1u;
 if(!thickness || thickness>16 || width<8 || height<8 || width<=2*thickness || height<=2*thickness) return;
 uint32_t viewport_left=left,viewport_top=top;
 left+=((right-left-width)/2)&~1u;top+=((bottom-top-height)/2)&~1u;
 g[0]=left;g[1]=top;g[2]=width;g[3]=0;g[4]=height-thickness;g[5]=2;
 g[6]=left;g[7]=top;g[8]=height;g[9]=0;g[10]=width-thickness;g[11]=2;
 /* Omit each border coincident with the inward-aligned viewport edge. */
 if(top==viewport_top) {g[1]=top+height-thickness;g[5]--;}
 if(top+height==bottom) g[5]--;
 if(left==viewport_left) {g[6]=left+width-thickness;g[11]--;}
 if(left+width==right) g[11]--;
 /* Count zero underflows in stock converter. Park a valid single
  * rectangle outside all known <=3840x2160 display targets instead. */
 if(!g[5]) {g[1]=8192;g[5]=1;}
 if(!g[11]) {g[6]=8192;g[11]=1;}
 g[13]=thickness;
}
uint32_t menu_owner(void) {
    /* Pinned callbacks belong to one instance, never a newly rebound UI. */
    if(loaded_core()!=grid_self())return 0;
    return FN(Lookup,HOST_GET_GRID_OWNER)();
}
uint32_t menu_init(void) {
    uint32_t p=menu_owner();if(p) return p;
    uint32_t core=loaded_core();if(!core)return 0;
    if(!FN(Lookup,LOOKUP_ADDRESS)()) return 0;
    if(FN(uint32_t (*)(uint32_t),0x10170df1)(0xc29a8e4c)!=1) return 0;
    uint8_t *raw=0;
    if(FN(Lookup,HOST_ENSURE_LOCKED)() && !menu_owner()) {
        raw=FN(Alloc,0x10164a45)(0x1400,0);
        if(raw) {
            for(uint32_t i=0;i<0x1400;i++) raw[i]=0;
            const uint8_t *b=menu_bytes;
            for(uint32_t i=0;i<MENU_CHUNKS;i++) {
                uint32_t off=b[0]|((uint32_t)b[1]<<8),len=b[2]|((uint32_t)b[3]<<8);b+=4;
                const uint8_t *source=b;
                if(off&0x8000) {off&=0x7fff;source=raw+b[0]+((uint32_t)b[1]<<8);b+=2;}
                else b+=len;
                for(uint32_t j=0;j<len;j++) raw[off+j]=source[j];
            }
            for(uint32_t i=0;i<sizeof(menu_relocs)/sizeof(menu_relocs[0]);i++) {
                uint32_t *v=(uint32_t *)(raw+menu_relocs[i]);*v+=(uintptr_t)raw;
            }
            menu_bind(raw);
            if(!grid_locale_copy(raw,core)) {FN(Free,0x10164a57)(raw);raw=0;goto menu_done;}
            nef_probe_init(raw);
            __asm__ volatile("dmb sy" ::: "memory");
            if(loaded_core()!=core || core!=grid_self() ||
               !FN(uint32_t (*)(void *),HOST_REGISTER_GRID_LOCKED)(raw))
                FN(Free,0x10164a57)(raw);
        }
    }
menu_done:
    FN(void (*)(uint32_t),0x10170deb)(0xc29a8e4c);
    return menu_owner();
}
uint32_t MENU_SELECT menu_ready(uint32_t node) {
    uint32_t p=menu_owner();
    return p && (node==p+0x560 || node==p+0x800 || node==p+0x900);
}
static uint32_t enabled_now(void) {
    uint32_t c=loaded_core();if(!c) return 0;
    uint32_t s=*(volatile uint32_t *)(uintptr_t)(c+0x8e0);
    return s && *(volatile uint32_t *)(uintptr_t)s==1;
}
static uint32_t enabled_now(void);
void grid_request(void);
#include "prefs.inc"
uint32_t __attribute__((section(".guide_aux"),noinline)) menu_on(uint32_t unused) {
    (void)unused;return pref_action(1);
}
uint32_t __attribute__((section(".guide_aux"),noinline)) menu_off(uint32_t unused) {
    (void)unused;return pref_action(0);
}
uint32_t menu_choose(uint32_t unused) {
    (void)unused;uint32_t p=menu_owner();if(!p) return 0;
    uint32_t n=FN(uint32_t (*)(void),0x10408e7d)();
    if(n!=p+0x900) return 0;
    uint32_t index=*(volatile uint16_t *)(uintptr_t)(n+22)+*(volatile uint16_t *)(uintptr_t)(n+24);
    if(index>=10) return 0;
    uint32_t slot=index<8 ? (0x54328761u>>(index*4))&15u : index+1;
    pref_change(p,2,slot);
    __asm__ volatile("dmb sy" ::: "memory");
    native_refresh();
    return 0;
}
static void __attribute__((noinline)) menu_status(uint32_t p,uint32_t offset,uint32_t choice) {
 for(uint32_t i=0;i<2;i++) {
  if(*(uint32_t *)(uintptr_t)(p+0x63c)) {
  /* Four-character padded prefix, three-character mark, then retained NUL.
   * Word store is aligned; the last character uses an aligned halfword. */
  uint32_t *s=(uint32_t *)(uintptr_t)(p+offset+i*16+8);
  s[0]=i==choice?0x002a0028:0x00200020;
  *(uint16_t *)(s+1)=i==choice?0x0029:0x0020;
  } else {
  uint32_t *s=(uint32_t *)(uintptr_t)(p+offset+i*16+4);
  s[0]=i==choice?0x5f53ff08:0x00200020;
  s[1]=i==choice?0xff09524d:0x00200020;
  }
 }
}
static uint32_t select_item(uint32_t node,uint32_t first,uint32_t count,uint32_t choice) {
    if(!menu_ready(node) || !*(volatile uint32_t *)(uintptr_t)(node+36)) return 0;
    for(uint32_t i=0;i<count;i++) FN(void (*)(uint32_t,uint32_t,uint32_t),0x10407965)(node,first+i,0);
    FN(void (*)(uint32_t,uint32_t),0x1040584f)(node,first+choice);
    FN(void (*)(uint32_t,uint32_t,uint32_t),0x10407965)(node,first+choice,1);
    return 0;
}
static uint32_t mark_pair(uint32_t node,uint32_t first,uint32_t choice) {
 for(uint32_t i=0;i<2;i++) FN(void (*)(uint32_t,uint32_t,uint32_t),0x10407965)(node,first+i,i==choice);
 return 0;
}
uint32_t menu_main_select(uint32_t node) {
    uint32_t p=menu_owner();if(!p || node!=p+0x560) return 0;
    if(!*(volatile uint32_t *)(uintptr_t)(node+36)) return 0;
    uint32_t choice=enabled_now()?0:1;
    menu_status(p,0x640,choice);
    /* Stock invokes this callback on updates too. Never reset cursor here. */
    return mark_pair(node,0xf145,choice);
}
uint32_t menu_switch_select(uint32_t node) {
    uint32_t p=menu_owner();if(!p || node!=p+0x800) return 0;
    uint32_t choice=*(volatile uint32_t *)(uintptr_t)(p+0x1104)==1?0:1;
    menu_status(p,0x660,choice);return mark_pair(node,0xf152,choice);
}
static uint32_t MENU_OPS crop_set(uint32_t value) {
    uint32_t p=menu_owner();if(!p)return 0;
    void *gate=(void *)(uintptr_t)(p+0x13f8);
    if(FN(uint32_t (*)(void *),0x101ebead)(gate)!=1)return 0;
    pref_change(p,4,value);
    __asm__ volatile("dmb sy" ::: "memory");
    FN(void (*)(void *),0x101ebe71)(gate);native_refresh();return 0;
}
uint32_t __attribute__((section(".guide_aux"),noinline)) menu_crop_on(uint32_t unused) {(void)unused;return crop_set(1);}
uint32_t MENU_OPS menu_crop_off(uint32_t unused) {(void)unused;return crop_set(0);}
uint32_t menu_slot_select(uint32_t node) {
    uint32_t p=menu_owner();if(!p || node!=p+0x900) return 0;
    uint32_t c=*(volatile uint32_t *)(uintptr_t)(p+0x1100);
    if(c<1 || c>10) c=1;
    return select_item(node,0xf147,10,c-1);
}

/* LCD processed-source path only, at the last call in 1023D6F6. The stock
 * caller has freshly submitted Y/UV bank0 and built its descriptor on stack.
 * Never change the shared layout, the descriptor supplied by the caller,
 * image memory, capture settings, overlay planes, or constant-colour control.
 * Each invocation starts from fresh stock addresses, so no saved-image state
 * or cumulative offset is needed when selection/enable/geometry changes. */
uint32_t view_mask_submit(uint32_t device,const uint8_t *stock) {
    typedef uint32_t (*Submit)(uint32_t,const uint8_t *);
    typedef uint32_t (*Address)(uint32_t,uint32_t,uint32_t,uint32_t);
    Submit submit=FN(Submit,0x10243607);
    Address address=FN(Address,0x10243599);
    uint32_t core=current_core(),menu;
    if(!core || !stock || stock[0]!=4 || stock[1] || stock[2] || stock[3]!=3 ||
       stock[4] || stock[5] || stock[6] || stock[20] || stock[21] || stock[22])
        return submit(device,stock);
    uint32_t state=*(volatile uint32_t *)(uintptr_t)(core+0x8e0);
    if(!state || *(volatile uint32_t *)(uintptr_t)state!=1 || !(menu=menu_owner()))
        return submit(device,stock);
    uint32_t slot=*(volatile uint32_t *)(uintptr_t)(menu+0x1100);
    if(*(volatile uint32_t *)(uintptr_t)(menu+0x1104)!=1 || slot<2 || slot>5 || !device ||
       device!=*(volatile uint32_t *)0xc180a57c ||
       *(volatile uint32_t *)(uintptr_t)(device+4)!=0x4000)
        return submit(device,stock);
    const volatile uint32_t *regs=(const volatile uint32_t *)0x20144000;
    /* The native layer4 enable is read without property/GUI locks. It is
     * cleared by the native visibility/guide-switch path; no cached DSID. */
    /* Native 102454C2 uses the same bank selector for planes 0 and 1. */
    if(!(regs[0x1620/4]&1) || (regs[0x260/4]&0x30300u)) return submit(device,stock);
    const uint16_t *s=(const uint16_t *)stock;
    uint32_t w=s[4],h=s[5],ys=s[6],us=s[7],x=s[8],y=s[9];
    if(w<130 || h<18 || w>4096 || h>2160 || ((w|h|x|y)&1) ||
       ys<w || us<w || ys>16384 || us>16384 ||
       x+w>regs[0x132c/4] || y+h>regs[0x1328/4]) return submit(device,stock);
    const uint16_t ns[4]={21,65,4,235},ds[4]={9,25,3,100};
    uint32_t cw=w,ch=h,n=ns[slot-2],d=ds[slot-2];
    if(w*d>h*n) cw=(h*n/d)&~1u;
    else ch=(w*d/n)&~1u;
    if(cw<130 || ch<18 || (cw==w && ch==h)) return submit(device,stock);
    uint32_t dx=((w-cw)/2)&~1u,dy=((h-ch)/2)&~1u;
    uint32_t ya=regs[0x210/4],uv=regs[0x220/4];
    uint32_t yo=dy*ys+dx,uo=(dy/2)*us+dx;
    if(!ya || !uv || ya>0xffffffffu-yo || uv>0xffffffffu-uo)
        return submit(device,stock);
    uint16_t local[12];
    for(uint32_t i=0;i<12;i++) local[i]=s[i];
    local[4]=cw;local[5]=ch;local[8]=x+dx;local[9]=y+dy;
    if(!FN(uint32_t (*)(const uint16_t *),0x1025a8ad)(local))
        return submit(device,stock);
    uint32_t failed=address(device,0,0,ya+yo);
    if(!failed) failed=address(device,1,0,uv+uo);
    if(!failed) {
        uint32_t result=submit(device,(const uint8_t *)local);
        if(!result) return result;
    }
    /* Defensive rejection: restore both stock addresses and submit stock.
     * No retries, waiting, heap allocation, or asynchronous work. */
    address(device,0,0,ya);address(device,1,0,uv);
    return submit(device,stock);
}
#include "nef_probe.inc"

#include "autoload.inc"
#include "guides.inc"

uint32_t __attribute__((section(".guide_aux"))) grid_getnode(uint32_t type,uint32_t node) {
 uint32_t p=menu_owner();if(type!=2 || !p)return 0;
 if(node==0x3b4)return p+0x560;
 if(node==0x3b5)return p+0x800;
 return node==0x3b6?p+0x900:0;
}
uint32_t __attribute__((section(".grid_text"),noinline)) grid_text(uint32_t *request,uint32_t *out) {
 uint32_t id=request[2],index=id-0xf140,p;
 if(request[3]!=1 || index>=20 || !(p=menu_owner()))
  return FN(uint32_t (*)(void *,void *),0x10489f57)(request,out);
 request[2]=10;
 uint32_t result=FN(uint32_t (*)(void *,void *),0x10489f57)(request,out);
 request[2]=id;
 const uint32_t *label=(const uint32_t *)(uintptr_t)(p+0x680+index*8);
 out[8]=label[0];out[9]=out[10]=label[1];
 menu_text_style((uint8_t *)out,*(uint32_t *)(uintptr_t)(p+0x63c));
 return result;
}
void __attribute__((section(".guide_tail"))) grid_request(void) {
 uint32_t o=FN(Lookup,LOOKUP_ADDRESS)();if(!o || loaded_core()!=grid_self())return;
 BootTask *t=*(BootTask **)(uintptr_t)(o-20);
 if(t && boot_owner(t)==o && t->task.native[13]==2)
  FN(uint32_t (*)(void *,uint32_t),0x10170d39)(t,1);
}
uint32_t __attribute__((section(".guide_aux"))) grid_boot(void) {
 if(loaded_core()!=grid_self())return 0;
 pref_ensure();uint32_t p=menu_owner();
 return p && pref_at(p)->loaded;
}
