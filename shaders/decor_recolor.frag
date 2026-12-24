#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec3 uTarget;
uniform float uLight;
uniform vec3 uCreamLevels;
uniform float uPhotoRegion;
uniform sampler2D uOriginal;
uniform sampler2D uMask;
out vec4 fragColor;

// Y'CbCr yaklaşımı: parlaklık ayrı tutulur, renk bileşeni hedef tona döner.
const vec3 lumaWeights = vec3(0.2126, 0.7152, 0.0722);

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec4 original = texture(uOriginal, uv);
  float mask = texture(uMask, uv).a;
  if (original.a <= 0.0 || mask <= 0.0) {
    fragColor = original;
    return;
  }
  vec3 source = original.rgb / original.a;
  float y = dot(source, lumaWeights);
  float targetY = dot(uTarget, lumaWeights);
  float tone = y <= 0.60
      ? targetY * y / 0.60
      : targetY + (1.0 - targetY) * (0.30 * (y - 0.60) / 0.40
                                     + 0.38 * smoothstep(0.83, 1.0, y));
  float chroma = smoothstep(0.0, 0.35, y) * (1.0 - 0.72 * smoothstep(0.70, 1.0, y));
  if (uLight > 0.5) {
    // Işık merkezinin parlaklığını koru, renk geçişini çevredeki ışıltıya taşı.
    tone = y;
    chroma = 1.15 * smoothstep(0.1, 0.58, y) * (1.0 - smoothstep(0.71, 1.05, y));
  }
  // Kremde kaynak parlaklığını taşımak yerine kumaşın kendi ton
  // dağılımını hedefin parlaklığı çevresinde yeniden eşle.
  if (uCreamLevels.y >= 0.0) {
    float contrast = y < uCreamLevels.y
        ? (y - uCreamLevels.y) / max(0.075, uCreamLevels.y - uCreamLevels.x)
        : (y - uCreamLevels.y) / max(0.075, uCreamLevels.z - uCreamLevels.y);
    float lowRange = uLight > 0.5 ? 0.20 : 0.27;
    tone = targetY + (contrast < 0.0
        ? lowRange * contrast / (0.60 + abs(contrast))
        : (0.984 - targetY) * contrast / (0.42 + contrast));
    chroma = 1.0 - 0.62 * smoothstep(0.90, 0.985, tone);
  }
  // Fotoğraf kesitinde her renk kaynak kumaşın yerel ton dağılımından
  // başlar. Kıvrımların farkı korunur, kaynak bordo tonu hedefe sızmaz.
  if (uPhotoRegion > 0.5) {
    float contrast = y < uCreamLevels.y
        ? (y - uCreamLevels.y) / max(0.075, uCreamLevels.y - uCreamLevels.x)
        : (y - uCreamLevels.y) / max(0.075, uCreamLevels.z - uCreamLevels.y);
    float shadows = min(0.30, targetY * 0.80);
    float lights = min(0.985 - targetY, mix(0.16, 0.28, smoothstep(0.12, 0.75, targetY)));
    tone = targetY + contrast * (contrast < 0.0 ? shadows : lights) / (0.55 + abs(contrast));
    chroma = smoothstep(0.012, 0.18, tone) * (1.0 - 0.55 * smoothstep(0.82, 0.985, tone));
  }
  vec3 shifted = clamp(vec3(tone) + (uTarget - vec3(targetY)) * chroma, 0.0, 1.0);
  fragColor = vec4(mix(source, shifted, mask) * original.a, original.a);
}
