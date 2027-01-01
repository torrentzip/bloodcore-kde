#version 440
// Terminal text sliding down the owl's chest. Units: pixels of the owl pictures (760 x 880); this item covers 210,420 300x380.
layout(location=0) in vec2 qt_TexCoord0; layout(location=0) out vec4 o;
layout(std140,binding=0) uniform buf{ mat4 qt_Matrix; float qt_Opacity; float shift; vec2 page; float cell; };
layout(binding=1) uniform sampler2D text; layout(binding=2) uniform sampler2D chest;
float hash(float n){return fract(sin(n*91.7)*4375.5);}
void main(){
  vec2 q=qt_TexCoord0*vec2(300.,380.);
  float w=168.-46.*smoothstep(200.,390.,q.y)-10.*smoothstep(120.,0.,q.y);
  float s=clamp((q.x-143.)/w,-.98,.98);
  vec2 t=vec2(168.*asin(s)+106.,q.y-16.*s*s-shift);            // wrap round the body
  float in_=step(0.,t.x)*step(t.x,page.x);
  vec4 c=texture(text,vec2(t.x/page.x,fract(t.y/page.y)))*in_;
  float col=floor(t.x/cell),h=hash(col+5.);                    // bright drops running down each column
  float k=fract((q.y-shift*(2.2+2.*h))/520.+h*7.); float drop=exp(-(1.-k)*16.)+.35*exp(-(1.-k)*4.);
  vec3 a=c.rgb*(.62+.9*drop)+vec3(1.,.75,.85)*c.a*exp(-(1.-k)*40.)*.7;
  float m=texture(chest,qt_TexCoord0).r; m*=1.-.45*abs(s)*abs(s);
  o=vec4(a*m,m*.62)*qt_Opacity;
}
