shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, shadows_disabled;
#include "meadow.gdshaderinc"

uniform vec3 walker;
uniform vec3 horse;
varying float tip;
varying float white;
varying vec3 ground_color;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	white = snow_at(root.xz);
	tip = VERTEX.y / 0.42;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX * vec3(1.0, 1.0 - 0.72 * white, 1.0), 1.0)).xyz;
	float gust = sin(TIME * 1.3 + root.x * 0.16 + root.z * 0.11) * 0.6 + sin(TIME * 2.7 + root.x * 0.5 - root.z * 0.3) * 0.4;
	w.xz += vec2(0.11, 0.05) * gust * tip * tip;
	vec2 a = root.xz - walker.xz;
	vec2 b = root.xz - horse.xz;
	float da = length(a);
	float db = length(b);
	w.xz += a / max(da, 0.01) * (1.0 - smoothstep(0.2, 0.75, da)) * 0.28 * tip;
	w.xz += b / max(db, 0.01) * (1.0 - smoothstep(0.4, 1.3, db)) * 0.30 * tip;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	ground_color = meadow_color(root.xz);
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	if (!FRONT_FACING) NORMAL = -NORMAL;
	ALBEDO = mix(ground_color * mix(0.92, 1.42, tip), vec3(0.93, 0.96, 1.0), white * 0.9);
	ROUGHNESS = 1.0;
}
