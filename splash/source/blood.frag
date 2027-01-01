#version 440
// Blood that falls from the apple and fills the loading bar. Works in the pixel grid of the rendered frames.
layout(location=0) in vec2 qt_TexCoord0; layout(location=0) out vec4 o;
layout(std140,binding=0) uniform buf{ mat4 qt_Matrix; float qt_Opacity; float time; float level; float sharp; vec2 origin; vec2 size; vec2 tip; vec3 bar; };
// bar = left, right, y.   time counts from the moment the first drop lets go
const float R=10.;
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float seg(vec2 p,vec2 a,vec2 b,float r1,float r2){vec2 q=p-a,d=b-a;float h=clamp(dot(q,d)/max(dot(d,d),1e-3),0.,1.);return length(q-d*h)-mix(r1,r2,h);}
float hash(float n){return fract(sin(n*91.7)*4375.5);}
const float FALL=.26,EVERY=.62;
float blood(vec2 p){
  float d=1e4;
  if(level>.0005){
    float l=mix(tip.x,bar.x,level),r=mix(tip.x,bar.y,level),grow=min(1.,level*14.);
    float wave=(sin(p.x*.045-time*5.)+.6*sin(p.x*.083+time*6.5))*1.1*(1.-smoothstep(.93,1.,level));
    d=seg(p+vec2(0.,wave*step(p.y,bar.z)),vec2(l,bar.z),vec2(r,bar.z),R*grow,R*grow);
    float bead=(R+3.5*(1.-smoothstep(.9,1.,level)))*grow; // fat leading edges
    d=smin(d,min(length(p-vec2(l,bar.z)),length(p-vec2(r,bar.z)))-bead,9.);
    for(int i=0;i<9;i++){ float f=float(i),x=mix(bar.x+28.,bar.y-28.,(f+.25+.5*hash(f+3.))/9.); // runs hanging below the bar
      float in_=min(x-l,r-x); if(in_<0.) continue;
      float g=1.-exp(-in_*.012*(.5+hash(f))); float len=g*(16.+46.*hash(f+7.));
      d=smin(d,seg(p,vec2(x,bar.z+4.),vec2(x,bar.z+6.+len),4.2,2.2),12.); d=smin(d,length(p-vec2(x,bar.z+7.+len))-(2.+3.2*g),6.); }
  }
  if(time>-.25){ // falling drops: swell at the tip, stretch, land
    for(int i=0;i<2;i++){ float n=floor((time+.25)/EVERY)-float(i); if(n<0.) continue; float a=time-n*EVERY;
      float s=smoothstep(-.25,0.,a),k=max(a,0.)/FALL; if(k>1.) continue; float y=mix(tip.y,bar.z,k*k);
      d=smin(d,seg(p,vec2(tip.x,y+4.*s),vec2(tip.x,y-8.-20.*k),7.*s,.8*s),5.); }
    float a=mod(time-FALL,EVERY); if(time>FALL&&a<.3){ float k=a/.3; // small crown where each one lands
      for(int i=-1;i<2;i+=2) d=smin(d,length(p-vec2(tip.x+float(i)*(6.+30.*k),bar.z-R-34.*k*(1.-k)*1.6))-3.2*(1.-k),4.); }
  }
  return d;
}
void main(){
  vec2 p=origin+qt_TexCoord0*size; float aa=.75/sharp;
  float tr=seg(p,vec2(bar.x,bar.z),vec2(bar.y,bar.z),R,R);            // empty glass tube
  float tm=smoothstep(aa,-aa,tr); vec3 c=tm*(vec3(.030,.014,.045)+vec3(.20,.09,.30)*smoothstep(-2.6,-.4,tr)*mix(1.,.35,smoothstep(-R,R,p.y-bar.z)));
  float d=blood(p),m=smoothstep(aa,-aa,d);
  if(d<18.){ vec2 e=vec2(.7,0.); vec2 g=vec2(blood(p+e.xy)-blood(p-e.xy),blood(p+e.yx)-blood(p-e.yx))/1.4;
    float h=clamp(-d/9.,0.,1.); float z=sqrt(max(1.-(1.-h)*(1.-h),0.)); vec3 n=normalize(vec3(g*(1.-h),z+.08));
    vec3 b=mix(vec3(.30,0.,.020),vec3(.86,.012,.075),clamp(.55-.55*n.y+.25*n.z,0.,1.));
    b+=vec3(1.,.72,.78)*pow(max(dot(n,normalize(vec3(-.25,-.72,.62))),0.),38.)*.85;   // wet highlight
    b+=vec3(.95,.05,.22)*pow(1.-n.z,2.5)*.35*step(0.,n.y);
    c=mix(c,b,m); c+=vec3(.55,.0,.05)*exp(-max(d,0.)/6.)*.16*(1.-m)*(1.-smoothstep(12.,18.,d)); }
  o=vec4(c,max(tm,m))*qt_Opacity;
}
