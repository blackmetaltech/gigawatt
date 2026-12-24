// The sky over the campus: a gradient with a lit horizon where the sun went down, thin streaks of cloud, stars at night. The hall below is the bright thing.
shader_type sky;
render_mode use_debanding;
uniform vec3 top : source_color = vec3(0.02, 0.05, 0.13);
uniform vec3 mid : source_color = vec3(0.10, 0.19, 0.33);
uniform vec3 low : source_color = vec3(0.50, 0.36, 0.30);
uniform vec3 glow : source_color = vec3(1.0, 0.45, 0.2);
uniform vec3 ground : source_color = vec3(0.02, 0.025, 0.03);
uniform vec3 sun = vec3(-0.75, 0.03, -0.65);
uniform float stars = 0.2;
uniform float cloud = 0.6;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
void sky() {
	vec3 d = EYEDIR; float up = d.y; float c = clamp(dot(normalize(vec3(d.x, 0.0, d.z) + 1e-5), normalize(vec3(sun.x, 0.0, sun.z))), 0.0, 1.0);
	vec3 col = mix(low * mix(0.45, 1.0, c * c), mid, smoothstep(0.0, 0.20, up)); col = mix(col, top, smoothstep(0.10, 0.75, up));
	col += glow * pow(c, 5.0) * exp(-max(up, 0.0) * 9.0) * 0.9;
	if (up > 0.01) {
		vec2 p = d.xz / (up + 0.12); vec2 q = vec2(p.x * 0.8 + p.y * 0.6, p.y * 0.8 - p.x * 0.6) + TIME * 0.0012;
		float n = texture(noise, q * vec2(0.06, 0.22)).r * 0.6 + texture(noise, q * vec2(0.19, 0.6) + 0.3).r * 0.3 + texture(noise, q * vec2(0.6, 1.6) + 0.7).r * 0.1;
		float a = smoothstep(0.50, 0.74, n) * smoothstep(0.01, 0.14, up) * cloud; vec3 cc = mix(mid * 1.25, low * 1.1 + glow * 0.55, pow(c, 1.5) * exp(-up * 2.2)); col = mix(col, cc, a * 0.8);
		vec3 s = floor(d * 330.0); float h = fract(sin(dot(s, vec3(12.9898, 78.233, 37.719))) * 43758.5453); col += vec3(0.85, 0.9, 1.0) * step(0.9972, h) * fract(h * 911.0) * stars * smoothstep(0.08, 0.4, up) * (1.0 - a);
	} else col = mix(low * 0.5, ground, clamp(-up * 6.0, 0.0, 1.0));
	COLOR = col;
}
