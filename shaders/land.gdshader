shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
#include "meadow.gdshaderinc"

uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec2 origin;
uniform vec2 extent;
uniform float water_level = -0.55;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// facets, softened by the smooth normal
	vec3 facet = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	if (dot(facet, NORMAL) < 0.0) facet = -facet;
	NORMAL = normalize(mix(NORMAL, facet, 0.55));
	vec3 m = texture(mask, (world.xz - origin) / extent).rgb;
	vec3 c = meadow_color(world.xz);
	float n = soft_noise(world.xz * 0.9);
	vec3 earth = mix(vec3(0.68, 0.43, 0.22), vec3(0.80, 0.56, 0.30), n);
	vec3 sand = mix(vec3(0.74, 0.46, 0.25), vec3(0.82, 0.55, 0.32), soft_noise(world.xz * 0.35));
	c = mix(c, mix(vec3(0.90, 0.74, 0.44), vec3(0.97, 0.84, 0.56), n), beach_at(world.xz) * (1.0 - smoothstep(1.2, 2.2, world.y)));
	c = mix(c, earth, smoothstep(0.25, 0.6, m.r));
	c = mix(c, sand, smoothstep(0.3, 0.65, m.g));
	c = mix(c, vec3(0.16, 0.30, 0.08), m.b * 0.55);
	// pebbly bank
	float bank = 1.0 - smoothstep(water_level + 0.05, water_level + 0.48, world.y);
	c = mix(c, mix(vec3(0.80, 0.68, 0.44), vec3(0.62, 0.55, 0.40), n), bank);
	// the high hills grow darker and bluer
	c = mix(c, mix(vec3(0.10, 0.38, 0.20), vec3(0.40, 0.46, 0.58), rock_at(world.xz)), smoothstep(6.0, 26.0, world.y) * 0.75);
	float lie = snow_at(world.xz) * smoothstep(0.1, 0.5, 0.85 + 0.4 * n - 0.45 * m.r - 0.5 * m.g) * smoothstep(water_level + 0.1, water_level + 0.4, world.y);
	c = mix(c, mix(vec3(0.80, 0.88, 0.99), vec3(0.93, 0.96, 1.0), n), lie * 0.97);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
