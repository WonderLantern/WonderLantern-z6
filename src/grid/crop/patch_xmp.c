#include <stdint.h>
/* Feature-private fixed-capacity experiment. Caller proves packet ownership,
 * format, active sensor dimensions and orientation. Unknown XML is unchanged.
 * No allocator, I/O, global mutable state or fragment-sized stack buffer. */
#define CAP 12288u
#define SCALE 1000000000u
static uint32_t length(const char *s){uint32_t n=0;while(s[n])n++;return n;}
static const char *part(const char *p,uint32_t n){while(n--){while(*p)p++;p++;}return p;}
static int equal(const uint8_t *p,const char *s,uint32_t n){for(uint32_t i=0;i<n;i++)if(p[i]!=(uint8_t)s[i])return 0;return 1;}
static int take(const uint8_t *p,uint32_t *at,uint32_t limit,const char *s){uint32_t n=length(s);if(*at>limit||n>limit-*at||!equal(p+*at,s,n))return 0;*at+=n;return 1;}
static int has(const uint8_t *p,uint32_t n,const char *s){uint32_t m=length(s);if(m>n)return 0;for(uint32_t i=0;i<=n-m;i++)if(equal(p+i,s,m))return 1;return 0;}
static void copy(uint8_t *d,const uint8_t *s,uint32_t n){for(uint32_t i=0;i<n;i++)d[i]=s[i];}
static void move(uint8_t *d,const uint8_t *s,uint32_t n){if(d>s){while(n){n--;d[n]=s[n];}}else copy(d,s,n);}
static void text(uint8_t *p,uint32_t *at,const char *s){while(*s)p[(*at)++]=(uint8_t)*s++;}
static void fraction(uint8_t *p,uint32_t *at,uint32_t v){p[(*at)++]=(uint8_t)('0'+v/SCALE);p[(*at)++]='.';v%=SCALE;for(uint32_t place=100000000;place;place/=10){p[(*at)++]=(uint8_t)('0'+v/place);v%=place;}}
/* Only the observed Nikon XML grammar is admitted. No attributes on leaves,
 * aliases, comments, entities, DTD, duplicate/unknown children or control bytes.
 * Non-ASCII camera profile names safely retain their original packet. */
static int leaves(const uint8_t *p,uint32_t *at,uint32_t limit,uint32_t group){
 static const char names[]="xmp:CreatorTool\0xmp:CreateDate\0xmp:Rating\0"
 "crd:Exposure2012\0crd:Highlights2012\0crd:Shadows2012\0crd:LuminanceSmoothing\0"
 "crd:LuminanceNoiseReductionDetail\0crd:LuminanceNoiseReductionContrast\0crd:ColorNoiseReduction\0"
 "crd:ColorNoiseReductionDetail\0crd:ColorNoiseReductionSmoothness\0crd:Sharpness\0crd:SharpenRadius\0"
 "crd:SharpenDetail\0crd:SharpenEdgeMasking\0crd:Contrast2012\0crd:Saturation\0crd:CameraProfile";
 uint32_t seen=0;
 for(;;){
  while(*at<limit&&p[*at]==' ')(*at)++;
  if(*at+2<=limit&&equal(p+*at,"</",2))return take(p,at,limit,"</rdf:Description>");
  if(!take(p,at,limit,"<"))return 0;
  uint32_t id=group?3:0,last=group?19:3;
  for(;id<last;id++){const char *name=part(names,id);uint32_t n=length(name);if(n<limit-*at&&equal(p+*at,name,n)&&p[*at+n]=='>')break;}
  if(id==last||(seen&(1u<<id)))return 0;seen|=1u<<id;
  *at+=length(part(names,id))+1;
  uint32_t begin=*at;
  while(*at<limit&&p[*at]!='<'){
   uint8_t c=p[*at];if(c<32||c>126||c=='&'||c=='>')return 0;(*at)++;
  }
  if(*at==begin||!take(p,at,limit,"</")||!take(p,at,limit,part(names,id))||!take(p,at,limit,">"))return 0;
 }
}
static const char root_head[]="<?xpacket begin=\"\xef\xbb\xbf\" id=\"W5M0MpCehiHzreSzNTczkc9d\"?><x:xmpmeta xmlns:x=\"adobe:ns:meta/\"><rdf:RDF xmlns:rdf=\"http://www.w3.org/1999/02/22-rdf-syntax-ns#\">";
static const char xmp_head[]="<rdf:Description rdf:about=\"\" xmlns:xmp=\"http://ns.adobe.com/xap/1.0/\">";
static const char crd_head[]="<rdf:Description rdf:about=\"\" xmlns:crd=\"http://ns.adobe.com/camera-raw-defaults/1.0/\">";
static const char own_head[]="<!--Z6FRAME2--><rdf:Description rdf:about=\"\" xmlns:crs=\"http://ns.adobe.com/camera-raw-settings/1.0/\" crs:HasCrop=\"True\" crs:AlreadyApplied=\"False\" crs:CropAngle=\"0\" crs:CropConstrainToWarp=\"0\" crs:CropConstrainToUnitSquare=\"1\" crs:CropTop=\"";
static const char separators[]="\" crs:CropLeft=\"\0\" crs:CropBottom=\"\0\" crs:CropRight=\"\0\" /><!--/Z6FRAME2-->";
static int own(const uint8_t *p,uint32_t *at,uint32_t limit){
 if(!take(p,at,limit,own_head))return 0;
 uint32_t v[4];
 for(uint32_t j=0;j<4;j++){
  if(*at+11>limit||p[*at]<'0'||p[*at]>'1'||p[*at+1]!='.')return 0;
  uint32_t x=(p[*at]-'0')*SCALE;*at+=2;
  for(uint32_t place=100000000;place;place/=10){if(p[*at]<'0'||p[*at]>'9')return 0;x+=(p[(*at)++]-'0')*place;}
  if(x>SCALE)return 0;v[j]=x;if(!take(p,at,limit,part(separators,j)))return 0;
 }
 return v[0]<v[2]&&v[1]<v[3]&&v[0]+v[2]==SCALE&&v[1]+v[3]==SCALE;
}
/* Returns 0 unchanged,1 inserted/updated,2 own removed,3 unknown/invalid,
 * 4 no capacity,5 foreign CRS. No packet writes before complete validation.
 * orientation is final TIFF 1/8/6. Ratios and bounds follow sensor axes.
 * User LR confirmed Orientation8 narrow portrait and full recovery with the
 * unchanged sensor coordinates. The camera adapter must skip untested TIFF6. */
uint32_t patch_xmp(uint8_t *p,uint32_t capacity,uint32_t slot,uint32_t size,uint32_t orientation){
 if(!p||capacity!=CAP||slot>10||(orientation!=1&&orientation!=8&&orientation!=6))return 3;
 uint32_t at=0,limit=CAP-19;
 if(!equal(p+limit,"<?xpacket end=\"w\"?>",19))return 3;
 if(!take(p,&at,limit,root_head)||!take(p,&at,limit,xmp_head)||!leaves(p,&at,limit,0))return 3;
 if(at<limit&&equal(p+at,"<rdf:Description",16)){
  if(!take(p,&at,limit,crd_head)||!leaves(p,&at,limit,1))return 3;
 }
 uint32_t start=at,old=0;
 if(at+14<=limit&&equal(p+at,"<!--Z6FRAME2-->",14)){
  if(!own(p,&at,limit))return 3;old=at-start;
 }
 uint32_t rdf=at;
 if(!take(p,&at,limit,"</rdf:RDF></x:xmpmeta>")){
  /* Namespace URI catches alternate prefixes as well as literal crs. */
  return has(p,limit,"http://ns.adobe.com/camera-raw-settings/1.0/")?5:3;
 }
 uint32_t end=at;while(at<limit&&p[at]==' ')at++;if(at!=limit)return 3;
 /* A settings URI anywhere outside the exact canonical own fragment blocks. */
 if(has(p,start,"http://ns.adobe.com/camera-raw-settings/1.0/")||has(p+rdf,end-rdf,"http://ns.adobe.com/camera-raw-settings/1.0/"))return 5;
 uint32_t enabled=slot>=2&&slot<=5;
 if(!enabled&&!old)return 0;
 uint32_t top=0,left=0,bottom=SCALE,right=SCALE;
 if(enabled){
  uint32_t w=size&65535,h=size>>16;if(w<8||h<8)return 3;
  static const uint16_t numer[]={21,65,4,235},denom[]={9,25,3,100};
  uint32_t a=w*denom[slot-2],b=h*numer[slot-2];
  if(a>b){uint32_t f=(uint32_t)(((uint64_t)b*SCALE+a/2)/a);left=(SCALE-f)/2;right=SCALE-left;}
  else{uint32_t f=(uint32_t)(((uint64_t)a*SCALE+b/2)/b);top=(SCALE-f)/2;bottom=SCALE-top;}
 }
 uint32_t n=enabled?length(own_head)+44+length(part(separators,0))+length(part(separators,1))+length(part(separators,2))+length(part(separators,3)):0;
 if(end-old+n>limit)return 4;
 move(p+start+n,p+start+old,end-start-old);
 at=start;
 if(enabled){text(p,&at,own_head);fraction(p,&at,top);text(p,&at,part(separators,0));fraction(p,&at,left);text(p,&at,part(separators,1));fraction(p,&at,bottom);text(p,&at,part(separators,2));fraction(p,&at,right);text(p,&at,part(separators,3));}
 for(uint32_t i=end-old+n;i<limit;i++)p[i]=' ';
 return enabled?1:2;
}
