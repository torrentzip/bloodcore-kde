#version 440
// A glass tube of blood, filled from the left. Same look as the splash screen; units are logical pixels.
layout(location=0) in vec2 qt_TexCoord0; layout(location=0) out vec4 o;
layout(std140,binding=0) uniform buf{ mat4 qt_Matrix; float qt_Opacity; float time; float level; float sharp; float seed; vec2 size; vec3 bar; };
// bar = left, right, y
const float R=6.5;
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float seg(vec2 p,vec2 a,vec2 b,float r1,float r2){vec2 q=p-a,d=b-a;float h=clamp(dot(q,d)/max(dot(d,d),1e-3),0.,1.);return length(q-d*h)-mix(r1,r2,h);}
float hash(float n){return fract(sin(n*91.7)*4375.5);}
float blood(vec2 p){
  float d=1e4;
  if(level>.0005){
    float l=bar.x,r=mix(bar.x,bar.y,level),grow=1.;
    float wave=(sin(p.x*.07-time*5.+seed)+.6*sin(p.x*.13+time*6.5))*.7*(1.-smoothstep(.93,1.,level));
    d=seg(p+vec2(0.,wave*step(p.y,bar.z)),vec2(l,bar.z),vec2(r,bar.z),R*grow,R*grow);
    float bead=(R-1.5+3.1*smoothstep(.05,.2,level)*(1.-smoothstep(.9,1.,level)))*grow; // fat leading edges
    d=smin(d,length(p-vec2(r,bar.z))-bead,6.);
    for(int i=0;i<7;i++){ float f=float(i)+seed*10.,x=mix(bar.x+14.,bar.y-14.,(float(i)+.2+.6*hash(f+3.))/7.); // runs hanging below
      float in_=r-x; if(in_<0.) continue;
      float g=1.-exp(-in_*.05*(.5+hash(f))); float len=g*(5.+19.*hash(f+7.)*hash(f+1.));
      d=smin(d,seg(p,vec2(x,bar.z+3.),vec2(x,bar.z+4.+len),2.5,1.2),7.); d=smin(d,length(p-vec2(x,bar.z+4.5+len))-(1.1+1.7*g),3.5); }
  }
  return d;
}
void main(){
  vec2 p=qt_TexCoord0*size; float aa=.75/sharp;
  float tr=seg(p,vec2(bar.x,bar.z),vec2(bar.y,bar.z),R,R);            // empty glass tube
  float tm=smoothstep(aa,-aa,tr); vec3 c=tm*(vec3(.020,.010,.030)+vec3(.20,.09,.30)*smoothstep(-1.7,-.2,tr)*mix(1.,.35,smoothstep(-R,R,p.y-bar.z)));
  float d=blood(p),m=smoothstep(aa,-aa,d);
  if(d<12.){ vec2 e=vec2(.7,0.); vec2 g=vec2(blood(p+e.xy)-blood(p-e.xy),blood(p+e.yx)-blood(p-e.yx))/1.4;
    float h=clamp(-d/6.,0.,1.); float z=sqrt(max(1.-(1.-h)*(1.-h),0.)); vec3 n=normalize(vec3(g*(1.-h),z+.08));
    vec3 b=mix(vec3(.30,0.,.020),vec3(.86,.012,.075),clamp(.55-.55*n.y+.25*n.z,0.,1.));
    b+=vec3(1.,.72,.78)*pow(max(dot(n,normalize(vec3(-.25,-.72,.62))),0.),38.)*.85;   // wet highlight
    b+=vec3(.95,.05,.22)*pow(1.-n.z,2.5)*.35*step(0.,n.y);
    c=mix(c,b,m); c+=vec3(.55,.0,.05)*exp(-max(d,0.)/4.)*.16*(1.-m)*(1.-smoothstep(7.,12.,d)); }
  o=vec4(c,max(tm*.62,m))*qt_Opacity;
}
