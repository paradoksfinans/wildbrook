shader_type spatial;
render_mode blend_mix, depth_draw_never, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// Snow on whatever looks up: laid over houses in winter.

#include "meadow.gdshaderinc"
varying float up;
varying vec3 at;

void vertex() {
	up = normalize(mat3(MODEL_MATRIX) * NORMAL).y;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * 0.012;
}

void fragment() {
	float edge = 0.10 * sin(at.x * 2.3 + 1.7 * sin(at.z * 1.9)) + 0.06 * sin(at.z * 5.1 + at.x);
	ALBEDO = vec3(0.90, 0.94, 1.0);
	ROUGHNESS = 0.9;
	ALPHA = snow_at(at.xz) * smoothstep(0.35, 0.60, up + edge);
}
