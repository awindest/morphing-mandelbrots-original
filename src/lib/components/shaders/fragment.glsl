precision highp float;
uniform float time;
uniform vec2  res;
uniform float uvScale;
uniform float uvOffX;
  uniform float uvOffY;
  uniform float depthStep;
  uniform float rotSpeed;
  uniform int   outerIter;
  uniform int   innerIter;
  uniform float sInit;
  uniform float minFold;
  uniform float foldStr;
  uniform float foldOff;
  uniform float foldBX;
  uniform float foldBY;
  uniform float foldBZ;
  uniform float modScale;
  uniform float sLogMul;
  uniform float brightness;
  uniform float hueOff;
  uniform float hueScale;
  uniform float satMult;

  #define MAX_OUTER 600
  #define MAX_INNER  70

  vec3 hsv(float h, float s, float v) {
    vec4 K = vec4(1., 2./3., 1./3., 3.);
    vec3 p = abs(fract(vec3(h) + K.xyz) * 3. - K.www);
    return v * mix(K.xxx, clamp(p - K.xxx, 0., 2.), s);
  }
  mat2 rotate2D(float a){ float c=cos(a),s=sin(a); return mat2(c,-s,s,c); }

  void main(){
    vec4  o = vec4(0.0);
    vec2 FC = gl_FragCoord.xy;
    float t = time;
    float g = 0.0;

    for(int oi = 0; oi < MAX_OUTER; oi++){
      if(oi >= outerIter) break;
      float e = 0.0;
      vec3 p = vec3(((FC.xy*2.8 - res)/res.x)*uvScale + vec2(uvOffX,uvOffY), g + depthStep);
      p.zx *= rotate2D(t * rotSpeed);
      float s = sInit;
      for(int ii = 0; ii < MAX_INNER; ii++){
        if(ii >= innerIter) break;
        s *= e = max(minFold, foldStr / dot(p,p));
        p  = vec3(foldBX,foldBY,foldBZ) - abs(abs(p)*e - vec3(foldOff));
      }
      g += mod(length(p.xz), p.y + modScale) / s;
      s = log(s * sLogMul);
      o.rgb += hsv(hueOff + g*hueScale, p.z*satMult, s/brightness);
    }
    o.a = 1.0;
    gl_FragColor = o;
  }