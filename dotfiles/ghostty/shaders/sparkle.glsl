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
const float SHOOT_PERIOD   = 12.0; // seconds per "chance" of a meteor
const float SHOOT_CHANCE   = 0.5;  // 0.5 → on average one every ~24 s
const float SHOOT_DURATION = 1.3;  // seconds each meteor is visible
const float SHOOT_STRENGTH = 1.0;  // brightness
const float AURORA_STRENGTH = 0.03;  // how visible the ribbons are
const float AURORA_SPEED    = 0.02;  // lower = slower drift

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

float hash12(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash12(i);
    float b = hash12(i + vec2(1.0, 0.0));
    float c = hash12(i + vec2(0.0, 1.0));
    float d = hash12(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * vnoise(p);
        p = p * 2.03 + 17.1;
        a *= 0.5;
    }
    return v;
}

// smooth loop through Pink → Lilac → Sky → Lavender
vec3 auroraColor(float x) {
    vec3 c[4] = vec3[4](ACCENTS[11], ACCENTS[10], ACCENTS[5], ACCENTS[9]);
    x = fract(x) * 4.0;
    int i = int(x);
    return mix(c[i], c[(i + 1) % 4], smoothstep(0.0, 1.0, fract(x)));
}

// returns vec4(color, intensity)
vec4 aurora(vec2 uv, float t) {
    float px = uv.x * iResolution.x / iResolution.y;

    // slow large-scale warping so the ribbons bend and wander
    float w = fbm(vec2(px * 1.5 + t, t * 0.5));
    float band = uv.y * 2.5 + (w - 0.5) * 1.6 + sin(px * 1.3 + t * 1.7) * 0.25;

    // soft ribbons with gaps between them
    float r = 0.5 + 0.5 * sin(band * 3.14159);
    r = r * r * r;

    // faint vertical curtain streaks
    float streak = 0.6 + 0.4 * fbm(vec2(px * 8.0 + t * 2.0, band * 0.5));

    vec3 col = auroraColor(band * 0.25 + px * 0.08 + t * 0.3);
    return vec4(col, r * streak);
}

// returns vec4(color, intensity) for the meteor in this time slot, if any
vec4 shootingStar(vec2 fragCoord, float slot, float light) {
    vec2 h  = hash22(vec2(slot, 3.7));
    vec2 h2 = hash22(vec2(slot, 9.1));
    vec2 h3 = hash22(vec2(slot, 21.3));

    if (h.x > SHOOT_CHANCE) return vec4(0.0);

    // start somewhere in the slot so it always finishes before the next one
    float start = slot * SHOOT_PERIOD + h.y * (SHOOT_PERIOD - SHOOT_DURATION);
    float age = (iTime - start) / SHOOT_DURATION;
    if (age < 0.0 || age > 1.0) return vec4(0.0);

    vec2 res = iResolution.xy;

    // begins in the upper part of the screen, heads down-left or down-right
    vec2 startPos = vec2(mix(0.1, 0.9, h2.x), mix(0.55, 0.95, h2.y)) * res;
    float ang = radians(mix(200.0, 235.0, h3.x));
    vec2 dir = vec2(cos(ang), sin(ang));
    if (h3.y > 0.5) dir.x = -dir.x;

    float travel = length(res) * mix(0.25, 0.45, fract(h2.x * 5.3));

    // ease-out: fast at first, slowing slightly
    float p = 1.0 - (1.0 - age) * (1.0 - age);
    vec2 head = startPos + dir * travel * p;

    vec2 rel = fragCoord - head;
    float along  = -dot(rel, dir);                            // distance behind head
    float across = abs(dot(rel, vec2(-dir.y, dir.x)));        // distance from the line

    float tailLen = travel * 0.35;
    float t = clamp(along / tailLen, 0.0, 1.0);
    float width = mix(1.2, 0.3, t);                           // tail thins out
    float trail = exp(-across * across / (width * width))
                * (1.0 - t) * (1.0 - t)
                * step(0.0, along) * step(along, tailLen);

    float headGlow = exp(-dot(rel, rel) / 4.0);

    float fade = sin(age * 3.14159);                          // fade in and out
    float intensity = (trail * 0.8 + headGlow) * fade;

    int idx = min(int(fract(h3.y * 7.0) * 12.0), 11);
    vec3 c = ACCENTS[idx];
    c = mix(mix(c, vec3(1.0), 0.3), mix(c, TEXT_COL, 0.4), light);

    return vec4(c, intensity);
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

  vec4 meteor = shootingStar(fragCoord, floor(iTime / SHOOT_PERIOD), light);
  float meteorA = meteor.a * SHOOT_STRENGTH * bgmask;
  col = blendFx(col, meteor.rgb, meteorA, light);
  vec4 au = aurora(uv, iTime * AURORA_SPEED);
  col = blendFx(col, au.rgb, au.a * AURORA_STRENGTH * bgmask, light);
  // ---- starfield: three depths, many tiny stars ----
  vec4 s1 = starLayer(fragCoord, 34.0, 0.35, 0.0,  light);
  vec4 s2 = starLayer(fragCoord, 55.0, 0.30, 7.0,  light);
  vec4 s3 = starLayer(fragCoord, 90.0, 0.25, 13.0, light);

  float starA = (s1.a + s2.a + s3.a) * STAR_STRENGTH * bgmask;
  vec3 starC  = (s1.rgb * s1.a + s2.rgb * s2.a + s3.rgb * s3.a)
    / max(s1.a + s2.a + s3.a, 1e-4);
  col = blendFx(col, starC, starA, light);

  float alpha = max(term.a, clamp(max(starA, meteorA), 0.0, 1.0) * 0.8);
  fragColor = vec4(clamp(col, 0.0, 1.0), alpha);
}
