shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform vec4 clean_color : source_color = vec4(0.05, 0.35, 0.30, 1.0);
uniform vec4 dirty_color : source_color = vec4(0.12, 0.18, 0.08, 1.0);
uniform float pollution_t : hint_range(0.0, 1.0) = 0.0;

uniform float wave_amp = 1;
uniform float wave_freq = 0.6;
uniform float wave_speed = 1.2;

uniform float rough_clean = 0.05;
uniform float rough_dirty = 0.25;

void vertex() {
	// Two simple wave layers
	float w1 = sin((VERTEX.x * wave_freq) + (TIME * wave_speed));
	float w2 = cos((VERTEX.z * (wave_freq * 0.9)) + (TIME * (wave_speed * 0.8)));
	VERTEX.y += (w1 + w2) * wave_amp;
}

void fragment() {
	vec3 col = mix(clean_color.rgb, dirty_color.rgb, pollution_t);

	ALBEDO = col;
	ROUGHNESS = mix(rough_clean, rough_dirty, pollution_t);
	METALLIC = 0.02;
	SPECULAR = 0.8;
}
