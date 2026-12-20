#define GUIDE_PAINT (evf ? 0xc8c8c8ffu : 0xd8d8d8ffu)
#define GUIDE_OPACITY 255
/* Draw only on the first live shooting HUD submission under the stock GPU lock.
 * Each output retains its own A8 mask and key over panel switches. */
#define LCD_BYTES (1024u*688u)
#define EVF_BYTES (1280u*960u)
#define EVF_OFFSET (LCD_BYTES+64u)
#define WORD(x) (*(volatile uint32_t *)(uintptr_t)(x))
#ifndef GUIDE_PAINT
#define GUIDE_PAINT 0xffffffffu
#define GUIDE_OPACITY 240
#endif
static void build_mask(uintptr_t pixels,unsigned evf,unsigned top,unsigned slot);
/* The host is retained across a binding change. Its allocation is shared by
 * successive Grid owners; an admitted old draw can finish on the old host. */
static volatile uint32_t *guide_buffer_cell(void) {
    uint32_t owner=FN(Lookup,LOOKUP_ADDRESS)();
    if(!owner) return 0;
    uint32_t host=*(volatile uint32_t *)(uintptr_t)(owner-24);
    return host ? (volatile uint32_t *)(uintptr_t)(host+0x560) : 0;
}

/* Called by the existing preference tasks, with no display lock held. */
static void guide_prepare(uint32_t ui) {
    if(!pref_lock()) return;
    volatile uint32_t *cell=guide_buffer_cell();
    const uint32_t slot=*(volatile uint32_t *)(uintptr_t)(ui+0x1100);
    const uint32_t reserve=cell && !*cell && slot>=6 && slot<=8 && menu_owner()==ui;
    if(reserve) *cell=1;
    pref_unlock();
    if(!reserve) return;
    uintptr_t raw=(uintptr_t)FN(Alloc,0x10164a45)(EVF_OFFSET+EVF_BYTES+127,0);
    if(raw) {
        raw=(raw+127)&~63u;
        WORD(raw-8)=0;
        build_mask(raw,0,0,slot);
        build_mask(raw+EVF_OFFSET,1,53,slot);
    }
    __asm__ volatile("dmb sy" ::: "memory");
    *cell=raw;
}

/* Pixel centres are half-integers. Mirror about the space between the two
 * centre pixels. Max coverage keeps crossings at the same intensity. */
static void quad(uint8_t *p,int w,int h,int x,int y,int a) {
    /* Stop at the borders of the picture with room for the EVF sampler. */
    if(w==1280 && (x<12 || y<12)) return;
    if(a<=0) return;
    if(a>GUIDE_OPACITY) a=GUIDE_OPACITY;
    int u=w-1-x,v=h-1-y;
    if(p[y*w+x]<a) p[y*w+x]=p[y*w+u]=p[v*w+x]=p[v*w+u]=a;
}
static void lines(uint8_t *p,int w,int h,int slot) {
    /* Two solid samples per axis. Fractions are rounded at pixel boundaries. */
    for(unsigned d=2;d<=4;d++) {
        if((slot==8 && d==4) || (slot==7 && d==3)) continue;
        /* Avoid the sampler's discarded LCD quarter row in 688 -> 682. */
        int line=(h+d/2)/d;
        for(int x=0;x<w/2;x++)
            for(int k=1;k>=-(line==172);k--) quad(p,w,h,x,line-k,GUIDE_OPACITY);
        for(int y=0;y<h/2;y++)
            for(int k=1;k>=0;k--) quad(p,w,h,(w+d/2)/d-k,y,GUIDE_OPACITY);
    }
    /* 3:2 diagonals, integrated coverage over a 2-pixel perpendicular stroke. */
    for(int x=0;x<w/2;x++) {
        int q=(unsigned)(2*x+1)*h*128u/(unsigned)w-128;
        for(int y=(q>>8)-1;y<=(q>>8)+2;y++) {
            if((unsigned)y>=(unsigned)h) continue;
            int d=__builtin_abs(y*256-q);
            quad(p,w,h,x,y,384-((d*213)>>8));
        }
    }
    if(slot!=7) return;
    /* Traverse only the annulus. Distances use half-pixel units. */
    int r=h/2,x=r+3;
    x|=1;
    for(int y=1;y<=r+3;y+=2) {
        while(x>0 && x*x+y*y>(r+3)*(r+3)) x-=2;
        for(int j=x;j>0 && j*j+y*y>=(r-3)*(r-3);j-=2) {
            int e=__builtin_abs(j*j+y*y-r*r);
            quad(p,w,h,(w-1-j)/2,(h-1-y)/2,384-(int)((unsigned)e*64/(unsigned)r));
        }
    }
}

static __attribute__((noinline,section(".guide_tail"))) void build_mask(
    uintptr_t pixels,unsigned evf,unsigned top,unsigned slot) {
    unsigned bytes=evf ? EVF_BYTES : LCD_BYTES;
    FN(void (*)(uintptr_t,unsigned),0x10170f2d)(pixels,bytes);
    lines((uint8_t *)(pixels+top*1280),evf ? 1280 : 1024,evf ? 960-2*top : 688,slot);
    FN(void (*)(uintptr_t,unsigned),0x100398b0)(pixels,bytes);
    __asm__ volatile("dsb sy" ::: "memory");
    WORD(pixels-4)=slot+(top<<8);
}

static __attribute__((section(".guide_tail"),noinline)) unsigned choice(unsigned output) {
    unsigned root=WORD(0xc201e680);
    if((root!=0xc201e6a0 && root!=0xc201e830) ||
       *(volatile int16_t *)0xc24dc3dc!=1) return 0;
    /* Event 0x6e spans the stock hand-off. The scaler can receive the
     * incoming panel's HUD before its root and grid layer are published. */
    if(!WORD(0xc201d7a0) &&
       (WORD(0xc181c778)!=output || root!=(output==4 ? 0xc201e830 : 0xc201e6a0))) return 0;
    if(!current_core() || !enabled_now()) return 0;
    unsigned ui=menu_owner();
    return ui ? WORD(ui+0x1100) : 0;
}

void __attribute__((section(".guide_entry"))) guide_submit(
    const uint32_t *stock,unsigned layer,unsigned output,unsigned sub) {
    typedef void (*Image)(const uint32_t *);
    Image draw=FN(Image,0x104335c9);
    if(layer!=1 || sub || (output!=1 && output!=4) || !stock) goto pass;
    int evf=output==4;
    unsigned wh=evf ? 0x03c00500 : 0x02aa0400;
    uint32_t tmp[17]={0};
    tmp[1]=tmp[11]=1;
    tmp[2]=0xd045f200;
    tmp[5]=evf ? wh : 0x01e002d0;
    tmp[7]=wh;
    for(unsigned i=0;i<16;i++) if(stock[i]!=tmp[i]) goto pass;
    /* Preserve the stock colour selector, including EVF LUT 2. */
    if(stock[16] & ~0x200u) goto pass;
    unsigned slot=choice(output);
    if(slot<6 || slot>8) goto pass;
    volatile uint32_t *cell=guide_buffer_cell();
    uintptr_t raw=cell ? *cell : 0;
    if(!raw || (raw&63)) goto pass;
    if(evf) raw+=EVF_OFFSET;
    else {
        /* Native 0x103366FA clears the switch event before 0x1033673A
         * turns the guide layer on. Cover at most four HUD submissions. */
        if(WORD(0xc201d7a0)) WORD(raw-8)=4;
        else if(WORD(0x20145620)&1) WORD(raw-8)=0;
        else if(WORD(raw-8)) --WORD(raw-8);
        else goto pass;
    }
    /* The stock LCD texture sampler uses the entire 688-row aligned domain.
     * EVF uses the centered FX rectangle from the live layout when available.
     * Read it without taking its lock. On a transitional layout keep the
     * centred FX estimate so a partial publication does not blank the mask. */
    unsigned top=0;
    if(evf) {
        top=53;
        if(WORD(0xc23514f8)==wh) {
            unsigned xy=WORD(0xc23514fc);
            unsigned end=WORD(0xc2351500);
            unsigned inset=xy>>16;
            if(inset>=40 && inset<=160 && !(uint16_t)xy && (uint16_t)end==1280 &&
               (end>>16)+inset-959u<=2u) top=inset;
        }
    }
    unsigned key=slot+(top<<8);
    if(WORD(raw-4)!=key) {
        /* Finish all earlier readers before recycling. No allocation, file I/O,
         * public queue replacement, or display snapshot lock on the draw path. */
        FN(void (*)(void),0x104315cb)();
        build_mask(raw,evf,top,slot);
        if(slot!=choice(output) || cell!=guide_buffer_cell()) goto pass;
    }
    /* Clear with the stock transparent fill, then A8 stencil then HUD.
     * The queued API copies each request synchronously. Leave original data alone. */
    tmp[1]=tmp[5]=tmp[11]=0;
    tmp[2]=wh&65535;tmp[3]=wh>>16;tmp[6]=stock[16];
    FN(Image,0x104321a9)(tmp);
    tmp[1]=7;tmp[2]=raw;tmp[3]=tmp[6]=0;tmp[5]=tmp[7]=wh;tmp[8]=GUIDE_PAINT;tmp[16]=stock[16];
    draw(tmp);
    tmp[1]=1;tmp[2]=stock[2];tmp[5]=stock[5];tmp[8]=0;
    draw(tmp);
    return;
pass:
    draw(stock);
}
