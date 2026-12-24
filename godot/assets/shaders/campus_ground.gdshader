// The ground of the campus: asphalt with painted lines round the hall, a ring road, mown grass, fields to the horizon. World metres.
shader_type spatial;
uniform sampler2D asphalt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 yard = vec4(-20.0, -20.0, 30.0, 40.0);   // x0, z0, x1, z1 of the paved yard
uniform float road = 7.0;                             // width of the ring road, 9 m outside the yard
uniform vec3 pool = vec3(1.0, 0.82, 0.55);            // lamplight on the road
uniform float lamps = 1.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float bx(vec2 p, vec4 r) { vec2 c = (r.xy + r.zw) * 0.5; vec2 q = abs(p - c) - (r.zw - r.xy) * 0.5; return max(q.x, q.y); }
float ln(float d, float hw, float fw) { return 1.0 - smoothstep(hw - fw, hw + fw, abs(d)); }
void fragment() {
	vec2 p = w.xz; float fw = max(length(fwidth(p)), 0.01); float dy = bx(p, yard); float dr = dy - 9.0 - road * 0.5;
	vec3 gr = texture(grass, p / 5.0).rgb * mix(0.75, 1.15, texture(grass, p / 61.0).g) * mix(0.8, 1.25, texture(grass, p.yx / 17.0).r) * vec3(0.62, 1.12, 0.62);
	float field = smoothstep(60.0, 110.0, dy); vec2 cell = floor(p / vec2(140.0, 95.0)); float h = fract(sin(dot(cell, vec2(12.9, 78.2))) * 43758.5);
	gr = mix(gr, mix(vec3(0.10, 0.12, 0.045), vec3(0.17, 0.145, 0.06), h) * (0.8 + 0.4 * texture(grass, p / 30.0).g), field * 0.85);
	vec3 as = texture(asphalt, p / 4.0).rgb * 0.62 * mix(0.8, 1.1, texture(asphalt, p / 37.0).r);
	float paved = max(1.0 - smoothstep(-0.05, 0.05 + fw, dy), 1.0 - smoothstep(road * 0.5 - 0.05, road * 0.5 + 0.05 + fw, abs(dr)));
	vec3 c = mix(gr, as, paved); float vis = 1.0 - smoothstep(0.10, 0.45, fw);
	float kerb = max(ln(dy, 0.12, fw), ln(abs(dr) - road * 0.5, 0.12, fw)); c = mix(c, vec3(0.34), kerb * 0.8);
	float along = p.x + p.y; float dash = step(0.5, fract(along / 6.0)); float paint = ln(dr, 0.07, fw) * dash + ln(abs(dr) - road * 0.5 + 0.45, 0.06, fw);
	vec2 bay = vec2(yard.z - 5.6, yard.w - 1.4); float inb = step(bay.x, p.x) * step(p.x, bay.x + 5.0) * step(yard.y + 24.0, p.y) * step(p.y, bay.y - 6.0);   // parking bays along the right edge
	paint += inb * (1.0 - smoothstep(0.05, 0.05 + fw, abs(fract(p.y / 2.6 + 0.5) - 0.5) * 2.6)) + inb * 0.0; c = mix(c, vec3(0.80, 0.78, 0.68), clamp(paint, 0.0, 1.0) * 0.8 * paved * (0.4 + 0.6 * vis));
	// lamplight: a soft pool under every post (posts stand 24 m apart on the road's outer edge)
	float a = abs(p.x - clamp(p.x, yard.x, yard.z)) > abs(p.y - clamp(p.y, yard.y, yard.w)) ? p.y : p.x; float k = abs(fract(a / 24.0) - 0.5) * 24.0; float d2 = k * k + dr * dr;
	c *= 0.62;
	EMISSION = c * pool * lamps * exp(-d2 / 30.0) * 3.2 * step(0.0, dy + 1.0) * mix(0.35, 1.0, paved);
	ALBEDO = c; ROUGHNESS = mix(0.95, 0.78, paved); SPECULAR = mix(0.15, 0.35, paved);
}
