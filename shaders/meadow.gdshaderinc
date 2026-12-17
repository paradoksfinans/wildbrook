// The colour of the meadow at a place, shared by the ground and the grass on it.
global uniform float snow;
global uniform float autumn;
global uniform float spring;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 345.45));
	p += dot(p, p + 34.345);
	return fract(p.x * p.y);
}

float soft_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float in_rect(vec2 p, vec4 r, float soft) {
	p += (soft_noise(p * 0.12) - 0.5) * 14.0;
	vec2 d = max(r.xy - p, p - r.zw);
	return 1.0 - smoothstep(-soft, soft, max(d.x, d.y));
}

// 1 in the Frost Valley, where it is always winter
float frost_at(vec2 p) {
	return in_rect(p, vec4(-140.0, -330.0, 27.0, -146.0), 7.0);
}

float snow_at(vec2 p) {
	return max(snow, frost_at(p));
}

// 1 on the bare ground of the Silver Mountains
float rock_at(vec2 p) {
	return in_rect(p, vec4(33.0, -330.0, 250.0, -158.0), 10.0);
}

// 1 on the sand around the Crystal Lake and on its island
float beach_at(vec2 p) {
	float d = length(p - vec2(118.0, 118.0)) + (soft_noise(p * 0.2) - 0.5) * 5.0;
	return 1.0 - smoothstep(46.0, 50.0, d);
}

vec3 meadow_color(vec2 p) {
	float a = soft_noise(p * 0.045);
	float b = soft_noise(p * 0.16 + 7.0);
	vec3 c = mix(vec3(0.135, 0.430, 0.075), vec3(0.340, 0.640, 0.100), a);
	c = mix(c, vec3(0.560, 0.700, 0.130), smoothstep(0.55, 0.95, b) * 0.45);
	// autumn: still green, with golden and russet patches
	c = mix(c, mix(vec3(0.80, 0.36, 0.08), vec3(0.95, 0.66, 0.12), a), autumn * (0.16 + 0.55 * smoothstep(0.45, 0.85, b)));
	c = mix(c, vec3(0.24, 0.60, 0.13), spring * 0.35);
	c *= 0.94 + 0.12 * soft_noise(p * 1.7);
	c = mix(c, mix(vec3(0.42, 0.62, 0.10), vec3(0.66, 0.72, 0.14), a), in_rect(p, vec4(-140.0, 62.0, 52.0, 300.0), 9.0) * 0.55);
	return mix(c, mix(vec3(0.34, 0.44, 0.33), vec3(0.50, 0.50, 0.52), b), rock_at(p) * 0.82);
}
