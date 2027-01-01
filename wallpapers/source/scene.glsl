// Black lacquer apple, bitten, bleeding. Path traced signed-distance scene.
#define PI 3.14159265
uniform vec2 shift; uniform float aspect; uniform float bgk; uniform float mask; uniform float drop; uniform float ico; uniform float gloss;
uint sd; float rnd(){ sd=sd*747796405u+2891336453u; uint w=((sd>>((sd>>28)+4u))^sd)*277803737u; return float((w>>22)^w)/4294967296.; }
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float smax(float a,float b,float k){return -smin(-a,-b,k);}
float cap(vec3 p,vec3 a,vec3 b,float r1,float r2){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h)-mix(r1,r2,h);}
float body(vec3 p){
  float a=atan(p.z,p.x);
  float t=1.+.20*p.y-.06*p.y*p.y;
  float lob=1.+.022*cos(5.*a+.6)*smoothstep(.35,-.65,p.y)+.012*cos(5.*a+.6)*smoothstep(.2,.6,p.y);
  float rho=length(p.xz)/(t*lob);
  float y=p.y*.76;
  rho=sqrt(rho*rho+.0009);
  return (length(vec2(rho-.35,y))-.585)*.84;
}
vec3 bc=vec3(.84,.13,.74);
float bite(vec3 p){ // three clean scallops
  float d=length(p-bc)-.36;
  d=min(d,length(p-(bc+vec3(-.07,.25,-.08)))-.27);
  d=min(d,length(p-(bc+vec3(-.17,.00,-.17)))-.27);
  d=min(d,length(p-(bc+vec3(-.07,-.25,-.08)))-.27);
  return d;
}
bool prim=true;
const vec3 DROP=vec3(.52,-1.02,.50);
float stem(vec3 p){ // one smooth curve, flared at the tip
  vec3 A=vec3(0,.40,0),B=vec3(.02,.80,0),C=vec3(.25,1.06,-.04);
  vec3 a=B-A,b=A-2.*B+C,c=a*2.,d=A-p; float kk=1./dot(b,b),kx=kk*dot(a,b),ky=kk*(2.*dot(a,a)+dot(d,b))/3.,kz=kk*dot(d,a);
  float P=ky-kx*kx,q=kx*(2.*kx*kx-3.*ky)+kz,h=q*q+4.*P*P*P,t;
  if(h>=0.){h=sqrt(h);vec2 x=(vec2(h,-h)-q)/2.;vec2 uv=sign(x)*pow(abs(x),vec2(1./3.));t=clamp(uv.x+uv.y-kx,0.,1.);}
  else{float z=sqrt(-P),v=acos(clamp(q/(P*z*2.),-1.,1.))/3.;float m=cos(v),n=sin(v)*1.732050808;vec2 tt=clamp(vec2(m+m,-n-m)*z-kx,0.,1.);
    vec3 e1=d+(c+b*tt.x)*tt.x,e2=d+(c+b*tt.y)*tt.y;t=dot(e1,e1)<dot(e2,e2)?tt.x:tt.y;}
  vec3 e=d+(c+b*t)*t; return (length(e)-(.030-.006*t+.022*smoothstep(.72,1.,t)+.028*step(.5,ico)))*.8;
}
// blood: fills the bite and runs down the skin
float drip(vec3 p,float ang,float y0,float y1,float r){
  // follow the skin: distance to the surface combined with angular distance
  vec3 dir=vec3(sin(ang),0,cos(ang)); float side=dot(p,vec3(cos(ang),0,-sin(ang)));
  if(dot(p,dir)<0.) return 1e3;
  float s=body(p); float w=r*(1.-.35*smoothstep(y1,y0,p.y));
  float c=length(vec2(side,s*1.15))-w;
  float ends=max(p.y-y0,y1-p.y);
  float tipd=length(vec3(side,p.y-y1,s))-r*1.28;
  return smin(smax(c,ends,.03),tipd,.05);
}
vec2 map(vec3 p){
  float b=body(p), bt=bite(p);
  float skin=smax(b,-bt,.018);
  float st=stem(p);
  float r=max(b+.050,-(bt-.012)); // flesh lies just inside the cut
  float flesh=smax(b+.012,-(bt+.010),.02);
  float d=1e9;
  if(b<.25){
    d=drip(p,.80,-.26,-.55,.034);
    d=min(d,drip(p,1.00,-.24,-.47,.024));
    d=min(d,drip(p,.64,-.22,-.40,.020));
  } else d=b-.1;
  float blood=smin(flesh,d,.035);
  if(prim&&drop>.5){ vec3 c=p-DROP; float dr=length(c)-.040; dr=smin(dr,cap(c,vec3(0.),vec3(0,.085,0),.034,.004),.03); blood=min(blood,dr); }
  vec2 q=vec2(skin,1.);
  if(blood<q.x) q=vec2(blood,2.);
  if(st<q.x) q=vec2(st,3.);
  return q;
}
vec3 nrm(vec3 p){vec2 e=vec2(.0006,-.0006);return normalize(e.xyy*map(p+e.xyy).x+e.yyx*map(p+e.yyx).x+e.yxy*map(p+e.yxy).x+e.xxx*map(p+e.xxx).x);}
float box(vec3 ro,vec3 rd,vec3 c,vec3 n,vec3 u,vec2 h,float s){ // soft-edged area light
  float dn=dot(rd,n); if(dn>-1e-3) return 0.; float t=dot(c-ro,n)/dn; if(t<0.) return 0.;
  vec3 q=ro+rd*t-c; vec3 v=cross(n,u); vec2 a=abs(vec2(dot(q,u),dot(q,v)))-h;
  return smoothstep(s,-s,max(a.x,a.y));
}
float feather(vec3 ro,vec3 rd,vec3 c,vec3 n,vec2 h){ // hard on one long edge, fading across and to the ends
  vec3 u=normalize(vec3(0,1,0)-n*n.y),v=cross(n,u); float dn=dot(rd,n); if(dn>-1e-3) return 0.; float t=dot(c-ro,n)/dn; if(t<0.) return 0.;
  vec3 q=ro+rd*t-c; float a=dot(q,u)/h.x,b=dot(q,v)/h.y; if(abs(a)>1.||abs(b)>1.) return 0.;
  float e=1.-a*a; return e*e*smoothstep(-1.,1.,b)*smoothstep(1.,.96,b);
}
vec3 lights(vec3 ro,vec3 rd){
  vec3 L=vec3(0);
  L+=vec3(.36,.09,1.)*7.*feather(ro,rd,vec3(-4.4,.2,-1.9),normalize(vec3(1.,-.02,.42)),vec2(7.,1.5));
  L+=vec3(1.,.018,.075)*13.*feather(ro,rd,vec3(4.2,.2,-2.9),normalize(vec3(-1.,-.02,.68)),vec2(7.,-1.6));
  L+=gloss*vec3(1.,.88,.94)*2.6*feather(ro,rd,vec3(-3.6,.9,2.2),normalize(vec3(.80,-.12,-.50)),vec2(4.2,.42));
  vec3 n3=normalize(vec3(-.05,-1.,.25)); vec3 up3=normalize(vec3(1,0,0)-n3*n3.x);
  L+=vec3(1.,.88,.95)*1.1*box(ro,rd,vec3(.0,4.0,-1.9),n3,up3,vec2(1.9,.45),.8);
  L+=vec3(.40,.08,.9)*.55*box(ro,rd,vec3(-.6,-4.,-1.7),normalize(vec3(.1,1.,.3)),vec3(1,0,0),vec2(1.8,.35),.7);
  return L;
}
vec3 cosdir(vec3 n){float z=rnd()*2.-1.,a=rnd()*2.*PI;float r=sqrt(max(0.,1.-z*z));return normalize(n+.999*vec3(r*cos(a),r*sin(a),z));}
#define APPLE vec2(0.,.0)
// black glass folds: each one is dark, with a single lit edge
vec3 folds(vec2 q){
  float w=q.y*.92-q.x*.50+.20*sin(q.x*2.1+q.y*1.1+.5)+.07*sin(q.x*4.3-q.y*2.2+1.7);
  float v=w*5.6+.55*sin(w*3.+.8); float id=floor(v),f=v-id;
  float e=1.-f; float edge=exp(-e*26.)*1.+exp(-e*5.5)*.20+exp(-e*2.2)*.035;
  float along=q.x*.86+q.y*.5; float g=.5+.5*sin(along*2.4+id*1.9); g=.22+.78*g*g;
  float hue=smoothstep(-.75,.75,q.x*.9-q.y*.35+.22*sin(id*2.3));
  vec3 c=mix(vec3(.22,.05,.95),vec3(.95,.015,.10),hue); c=mix(c,vec3(1.,.55,.80),.25*exp(-e*60.));
  return c*edge*g;
}
vec3 trace(vec3 ro,vec3 rd,vec2 uv){
  vec3 thr=vec3(1),col=vec3(0);
  for(int b=0;b<6;b++){ prim=b==0;
    float t=0.; vec2 h=vec2(1.,0.); bool hit=false;
    for(int i=0;i<220;i++){ h=map(ro+rd*t); if(h.x<.00025*(1.+t*.3)){hit=true;break;} t+=h.x*.85; if(t>14.)break; }
    if(mask>.5) return vec3(hit?1.:0.);
    if(!hit){ if(b>0) col+=thr*lights(ro,rd);
      else { vec2 a=uv-APPLE; float halo=smoothstep(.34,.80,length(a*vec2(1.,.92)));
        float left=mix(1.,.62,smoothstep(-.2*aspect,.45*aspect,uv.x+shift.x)); float low=smoothstep(-.52,-.05,uv.y+shift.y);
        col+=folds(uv+shift)*halo*left*mix(.25,1.,low)*bgk; } break; }
    vec3 p=ro+rd*t; vec3 n=nrm(p); if(dot(n,rd)>0.) n=normalize(n-1.01*dot(n,rd)*rd);
    if(ico>.5&&b==0){ // small-size version: lit edge all round, lighter body
      float e=1.-max(dot(n,-rd),0.); vec3 rc=mix(vec3(.50,.16,1.),vec3(1.,.04,.16),smoothstep(-.35,.45,n.x));
      if(h.y<1.5) col+=rc*(ico*pow(smoothstep(.45,1.,e),1.6))+mix(vec3(.030,.012,.075),vec3(.15,.085,.27),.5+.5*n.y)*.16*ico;
      else if(h.y<2.5) col+=vec3(.55,.006,.04)*.42*ico;
      else col+=mix(vec3(.45,.30,.85),vec3(1.,.45,.60),smoothstep(-.4,.6,n.x))*.32*ico; }
    float f0=.05,rough=.0; vec3 alb=vec3(.0015);
    if(h.y<1.5){ f0=.062; rough=.006; }
    else if(h.y<2.5){ f0=.05; rough=.03; alb=vec3(.62,.004,.022); }
    else if(h.y<3.5){ f0=.045; rough=.10; alb=vec3(.004); }
    else { f0=.030; rough=.045+.05*smoothstep(.5,3.,length(p.xz)); alb=vec3(.0); }
    if(h.y>1.5&&h.y<2.5){ float w=.5+.5*dot(n,normalize(vec3(.35,.75,.55))); float ao=clamp(map(p+n*.12).x/.12,0.,1.); float dp=smoothstep(.0,.36,-body(p)); col+=thr*mix(1.05,.03,pow(dp,.55))*mix(vec3(.16,.0,.012),vec3(.95,.006,.045),w*w)*(.10+.62*w*w)*mix(.25,1.,ao); alb=vec3(0.); }
    float F=f0+(1.-f0)*pow(1.-max(dot(n,-rd),0.),5.);
    if(h.y>3.5) F*=smoothstep(4.2,.7,length(p.xz-vec2(0.,.2)));
    float pr=alb.x<.01?1.:clamp(F,.25,.95);
    ro=p+n*.002;
    if(rnd()<pr){ thr*=F/pr; rd=reflect(rd,normalize(n+rough*(cosdir(n)-n)*.5)); if(dot(rd,n)<0.) break; }
    else { thr*=(1.-F)*alb/(1.-pr); rd=cosdir(n); }
    if(max(thr.x,max(thr.y,thr.z))<.0004) break;
  }
  return min(col,vec3(24.));
}
