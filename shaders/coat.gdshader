shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

uniform vec3 coat : source_color = vec3(0.6, 0.35, 0.2);
uniform float patches = 0.0;
uniform float spots = 0.0;
uniform float seed = 0.0;
uniform float dirt = 0.0;
uniform float unit = 1.0;
uniform vec3 white : source_color = vec3(0.95, 0.93, 0.88);
uniform float stars = 0.0;
uniform float moon = 0.0;
uniform float roan = 0.0;
instance uniform vec3 pivot = vec3(0.0);
varying vec3 p;

float hash(vec3 q) {
	q = fract(q * 0.3183099 + 0.1);
	q *= 17.0;
	return fract(q.x * q.y * q.z * (q.x + q.y + q.z));
}

float noise3(vec3 q) {
	vec3 i = floor(q);
	vec3 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	p = (VERTEX + pivot) * unit;
}

void plain(vec4 color, vec3 n, vec3 v, out vec3 albedo, out float rough, out vec3 glow) {
	albedo = pow(color.rgb, vec3(2.2));
	rough = color.a > 0.3 ? 0.12 : 0.78;
	glow = moon > 0.5 ? albedo * vec3(0.40, 0.55, 0.9) * 0.7 : vec3(0.0);
}

void fragment() {
	if (COLOR.a < 0.9) {
		plain(COLOR, NORMAL, VIEW, ALBEDO, ROUGHNESS, EMISSION);
		SPECULAR = 0.3;
	} else {
	vec3 c = coat;
	// a little lighter on the belly and muzzle side, deeper along the back
	c *= mix(1.12, 0.92, smoothstep(0.9, 1.55, p.y));
	if (patches > 0.5) {
		float n = noise3(p * 1.9 + seed) + 0.25 * noise3(p * 4.5 + seed);
		n += 0.16 * (1.0 - smoothstep(0.35, 0.9, p.y));
		c = mix(c, white, smoothstep(0.655, 0.675, n));
	}
	if (spots > 0.5) {
		float blanket = smoothstep(0.25, -0.15, p.z + 0.35 * noise3(p * 3.0 + seed));
		vec3 q = p * 9.0 + seed;
		vec3 cell = floor(q);
		float d = 9.0;
		for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
			vec3 k = cell + vec3(float(x), float(y), float(z));
			vec3 o = vec3(hash(k), hash(k + 7.3), hash(k + 3.1));
			d = min(d, length(q - k - o) / mix(0.6, 1.2, hash(k + 1.7)));
		}
		c = mix(c, mix(coat * 0.8, white, smoothstep(0.36, 0.42, d)), blanket);
	}
	c = mix(c, vec3(0.30, 0.21, 0.12), dirt * smoothstep(0.45, 0.75, noise3(p * 3.4 + 4.0)) * (1.0 - smoothstep(0.7, 1.4, p.y) * 0.6));
	if (roan > 0.5) {
		float n = noise3(p * 34.0) * 0.6 + noise3(p * 13.0 + 3.0) * 0.4;
		c = mix(c, white, smoothstep(0.42, 0.62, n) * 0.62 * smoothstep(0.45, 0.9, p.y));
	}
	if (stars > 0.5) {
		vec3 q = p * 13.0 + seed;
		vec3 cell = floor(q);
		vec3 o = vec3(hash(cell), hash(cell + 7.3), hash(cell + 3.1)) * 0.6 + 0.2;
		float s = 1.0 - smoothstep(0.05, 0.16, length(q - cell - o));
		s *= step(0.62, hash(cell + 1.7)) * (0.65 + 0.35 * sin(TIME * 2.0 + hash(cell) * 40.0));
		c = mix(c, vec3(1.0, 0.95, 0.78), s);
		EMISSION += vec3(1.0, 0.9, 0.6) * s * 0.7;
	}
	if (moon > 0.5) {
		float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
		EMISSION += vec3(0.45, 0.65, 1.0) * rim * 0.55 + c * 0.05;
	}
	ALBEDO = c;
	ROUGHNESS = 0.72;
	SPECULAR = 0.22;
	}
}
