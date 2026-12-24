// Leaf and needle cards of the trees round the hall. The normals come from the crown's volume, so light rolls over a tree as one body.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform sampler2D leaf : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint = vec3(1.0);
varying vec3 vn; varying float hue;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz; float ph = o.x * 0.05 + o.z * 0.07; float k = clamp(VERTEX.y / 18.0, 0.0, 1.0);
	VERTEX.xz += vec2(sin(TIME * 0.9 + ph), cos(TIME * 0.7 + ph * 1.3)) * k * k * 0.18;
	vn = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); hue = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453);
}
void fragment() {
	vec4 t = texture(leaf, UV); vec2 tx = UV * vec2(textureSize(leaf, 0)); float mip = max(0.0, 0.5 * log2(max(dot(dFdx(tx), dFdx(tx)), dot(dFdy(tx), dFdy(tx)))));
	ALPHA = clamp(t.a * (1.0 + mip * 0.28), 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.42;
	ALBEDO = t.rgb * tint * COLOR.rgb * mix(vec3(0.9, 1.0, 0.94), vec3(1.12, 1.03, 0.86), hue); NORMAL = normalize(vn); ROUGHNESS = 0.9;
}
