shader_type canvas_item;

// Recolors only the green/olive accent areas of a structure texture.
// Neutral concrete, wood, glass, sandbags, and black outlines are left
// untouched so faction color reads as painted trim/roofs rather than an
// overall tint.  Allied structures keep a green accent; German structures
// shift the same accent areas to a brown tone.
uniform bool german = false;
uniform float strength : hint_range(0.0, 1.0) = 0.7;
uniform float allied_hue : hint_range(0.0, 1.0) = 0.26;
uniform float german_hue : hint_range(0.0, 1.0) = 0.08;

vec3 rgb_to_hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec3 hsv = rgb_to_hsv(COLOR.rgb);
	float green_hue = smoothstep(0.15, 0.19, hsv.x) * (1.0 - smoothstep(0.38, 0.45, hsv.x));
	float saturation = smoothstep(0.08, 0.20, hsv.y);
	float brightness = smoothstep(0.06, 0.15, hsv.z);
	float accent = green_hue * saturation * brightness * strength;
	if (accent > 0.0) {
		float target_hue = german ? german_hue : allied_hue;
		hsv.x = mix(hsv.x, target_hue, accent);
		COLOR.rgb = hsv_to_rgb(hsv);
	}
}
