shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;

uniform vec3 low : source_color = vec3(0.25, 0.45, 0.2);
uniform vec3 high : source_color = vec3(0.6, 0.75, 0.3);
uniform float bottom = 1.6;
uniform float top = 5.2;
uniform float sway = 0.05;
uniform float evergreen = 0.0;
#include "meadow.gdshaderinc"
varying float up;
varying float hue;
varying float h;
varying float white;

void vertex() {
	white = snow_at(MODEL_MATRIX[3].xz);
	h = clamp((VERTEX.y - bottom) / (top - bottom), 0.0, 1.0);
	vec3 at = MODEL_MATRIX[3].xyz;
	up = normalize(mat3(MODEL_MATRIX) * NORMAL).y;
	hue = fract(sin(dot(floor(at.xz), vec2(12.98, 78.2))) * 437.5);
	float t = TIME + at.x * 0.3 + at.z * 0.21;
	VERTEX.x += (sin(t * 1.1) + 0.4 * sin(t * 2.6 + VERTEX.y * 2.0)) * sway * VERTEX.y * 0.35;
	VERTEX.z += cos(t * 0.9 + 1.0) * sway * VERTEX.y * 0.25;
}

void fragment() {
	vec3 c = mix(low, high, h) * COLOR.rgb;
	float k = 1.0 - evergreen;
	vec3 fall = mix(mix(vec3(0.62, 0.16, 0.06), vec3(0.85, 0.36, 0.06), hue), mix(vec3(0.82, 0.30, 0.05), vec3(0.95, 0.66, 0.14), hue), h);
	c = mix(c, fall, autumn * k);
	c = mix(c, mix(vec3(0.88, 0.36, 0.50), vec3(1.0, 0.68, 0.78), h), spring * k * step(0.62, hue));
	c = mix(c, vec3(0.45, 0.38, 0.33), white * k * 0.55);
	c = mix(c, vec3(0.90, 0.94, 1.0), white * smoothstep(0.05, 0.55, up + 0.15));
	ALBEDO = c;
	ROUGHNESS = 0.95;
	BACKLIGHT = vec3(0.10, 0.13, 0.03);
}
