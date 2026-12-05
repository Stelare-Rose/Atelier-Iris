// Pink dream: soft bloom on text + a quiet starfield behind it.
// Adapts automatically to light and dark terminal themes.
// Colors: #EDB7CA (rose) and #DBB4D3 (lilac).

const vec3 PINK       = vec3(0.929, 0.718, 0.792); // #EDB7CA
const vec3 LILAC      = vec3(0.859, 0.706, 0.827); // #DBB4D3
const vec3 DEEP_ROSE  = vec3(0.780, 0.380, 0.540);
const vec3 DEEP_LILAC = vec3(0.600, 0.400, 0.680);

const vec3 ACCENTS[12] = vec3[12](
  vec3(0.812, 0.510, 0.510), // Strawberry #cf8282
  vec3(0.831, 0.635, 0.400), // Orange     #d4a266
  vec3(0.890, 0.804, 0.498), // Lemon      #e3cd7f
  vec3(0.612, 0.800, 0.588), // Leaf       #9ccc96
  vec3(0.600, 0.812, 0.675), // Mint       #99cfac
  vec3(0.565, 0.804, 0.871), // Sky        #90cdde
  vec3(0.608, 0.690, 0.871), // Blueberry  #9bb0de
  vec3(0.608, 0.596, 0.839), // Grape      #9b98d6
  vec3(0.667, 0.600, 0.820), // Plum       #aa99d1
  vec3(0.800, 0.639, 0.839), // Lavender   #cca3d6
  vec3(0.859, 0.706, 0.827), // Lilac      #dbb4d3
  vec3(0.929, 0.718, 0.792)  // Pink       #edb7ca
);
const vec3 TEXT_COL = vec3(0.251, 0.216, 0.196); // Text #403732

// ---- tweak these ----
const float GLOW_STRENGTH = 0.4;  // halo around text
const float TINT_STRENGTH = 0.000;  // faint rosy wash on the background
const float STAR_STRENGTH = 0.9;   // overall star brightness
const float STAR_DRIFT    = 0.004; // 0.0 = perfectly still sky

float luma(vec3 c) { return dot(c, vec3(0.299, 0.587, 0.114)); }

vec2 hash22(vec2 p) {
  p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
  return fract(sin(p) * 43758.5453);
}

// Additive glow on dark themes, tint-toward-color on light themes
vec3 blendFx(vec3 base, vec3 c, float amt, float light) {
  vec3 additive = base + c * amt;
  vec3 tinted   = mix(base, c, clamp(amt, 0.0, 1.0));
  return mix(additive, tinted, light);
}

// One layer of small stars. Returns vec4(color, intensity).
vec4 starLayer(vec2 fragCoord, float cellPx, float density, float seed, float light) {
  vec2 p = fragCoord / cellPx;
  p.y -= iTime * STAR_DRIFT;

  vec2 id = floor(p);
  vec2 f  = fract(p);

  vec2 h  = hash22(id + seed);
  vec2 h2 = hash22(id + seed + 17.0);
  vec2 h3 = hash22(id + seed + 43.0);

  float present = step(h2.x, density);
  vec2 d = (f - (0.15 + 0.7 * h)) * cellPx;

  float bright = h3.x * h3.x * h3.x;

  float r = 0.55 + 1.1 * bright;
  float core = exp(-dot(d, d) / (r * r));

  float len = 0.5 + 4.5 * bright;
  float flare = exp(-abs(d.y) * 2.5) * exp(-abs(d.x) / len)
    + exp(-abs(d.x) * 2.5) * exp(-abs(d.y) / len);
  flare *= smoothstep(0.35, 0.8, bright) * 0.45;

  float tw = 0.7 + 0.3 * sin(iTime * (0.4 + 1.6 * h3.y) + h.x * 60.0);
  tw *= 0.85 + 0.15 * sin(iTime * 3.1 + h.y * 90.0);

  float intensity = (core + flare) * (0.25 + 0.75 * bright) * tw * present;

  // pick one of the 12 accents per star
  int idx = min(int(h2.y * 12.0), 11);
  vec3 color = ACCENTS[idx];
  // dark theme: a touch of white so they glint; light theme: deepen toward Text
  color = mix(mix(color, vec3(1.0), 0.15), mix(color, TEXT_COL, 0.4), light);

  return vec4(color, intensity);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord / iResolution.xy;
  vec4 term = texture(iChannel0, uv);
  float lum = luma(term.rgb);

  // ---- estimate the background from the four corners (median luma) ----
  float l0 = luma(texture(iChannel0, vec2(0.01, 0.01)).rgb);
  float l1 = luma(texture(iChannel0, vec2(0.99, 0.01)).rgb);
  float l2 = luma(texture(iChannel0, vec2(0.01, 0.99)).rgb);
  float l3 = luma(texture(iChannel0, vec2(0.99, 0.99)).rgb);
  float mn = min(min(l0, l1), min(l2, l3));
  float mx = max(max(l0, l1), max(l2, l3));
  float bgLum = (l0 + l1 + l2 + l3 - mn - mx) * 0.5;

  // 0 = dark theme, 1 = light theme
  float light = smoothstep(0.4, 0.6, bgLum);

  // 1 on background, 0 on text (text = anything that contrasts with bg)
  float bgmask = 1.0 - smoothstep(0.08, 0.3, abs(lum - bgLum));

  // theme-aware palette
  vec3 colA  = mix(PINK,  DEEP_ROSE,  light);
  vec3 colB  = mix(LILAC, DEEP_LILAC, light);
  vec3 white = mix(vec3(1.0), vec3(0.45, 0.3, 0.45), light);

  // ---- bloom: pixels that contrast with the background contribute ----
  float glowAmt = 0.0, total = 0.0;
  for (int i = 0; i < 12; i++) {
    float ang = float(i) * 0.5236;
    vec2 dir = vec2(cos(ang), sin(ang));
    for (int r = 1; r <= 2; r++) {
      vec2 off = dir * float(r) * 4.0 / iResolution.xy;
      float w = 1.0 / float(r);
      vec3 s = texture(iChannel0, uv + off).rgb;
      glowAmt += smoothstep(0.25, 0.8, abs(luma(s) - bgLum)) * w;
      total += w;
    }
  }
  glowAmt /= total;

  vec3 tintCol = mix(colA, colB, 0.5 * (uv.x + uv.y));
  vec3 col = term.rgb;

  col = blendFx(col, tintCol, TINT_STRENGTH * bgmask, light);
  col = blendFx(col, tintCol, glowAmt * GLOW_STRENGTH, light);

  // ---- starfield: three depths, many tiny stars ----
  vec4 s1 = starLayer(fragCoord, 34.0, 0.35, 0.0,  light);
  vec4 s2 = starLayer(fragCoord, 55.0, 0.30, 7.0,  light);
  vec4 s3 = starLayer(fragCoord, 90.0, 0.25, 13.0, light);

  float starA = (s1.a + s2.a + s3.a) * STAR_STRENGTH * bgmask;
  vec3 starC  = (s1.rgb * s1.a + s2.rgb * s2.a + s3.rgb * s3.a)
    / max(s1.a + s2.a + s3.a, 1e-4);
  col = blendFx(col, starC, starA, light);

  float alpha = max(term.a, clamp(starA, 0.0, 1.0) * 0.8);
  fragColor = vec4(clamp(col, 0.0, 1.0), alpha);
}
