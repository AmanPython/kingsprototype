shader_type spatial;

uniform vec4 grass_color : source_color = vec4(0.2, 0.6, 0.2, 1.0);
uniform sampler2D grass_texture : source_color, hint_default_white, filter_linear_mipmap;

uniform vec4 dirt_color : source_color = vec4(0.45, 0.3, 0.15, 1.0);
uniform sampler2D dirt_texture : source_color, hint_default_white, filter_linear_mipmap;

uniform sampler2D blend_mask_texture : hint_default_white, filter_linear_mipmap;

uniform float blend_min : hint_range(0.0, 1.0) = 0.3;
uniform float blend_max : hint_range(0.0, 1.0) = 0.7;
uniform vec2 uv_scale = vec2(1.0, 1.0);

uniform int toon_levels : hint_range(1, 8) = 3;

void fragment() {
	vec2 scaled_uv = UV * uv_scale;
	vec4 g_tex = texture(grass_texture, scaled_uv) * grass_color;
	vec4 d_tex = texture(dirt_texture, scaled_uv) * dirt_color;
	
	float mask_val = texture(blend_mask_texture, UV).r;
	
	// Soft gradient transition replacing hard path edges
	float blend_factor = smoothstep(blend_min, blend_max, mask_val);
	
	vec4 final_color = mix(g_tex, d_tex, blend_factor);
	
	ALBEDO = final_color.rgb;
	ALPHA = final_color.a;
}

void light() {
	float NdotL = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float levels = float(toon_levels);
	float quantized_light = floor(NdotL * levels) / max(levels - 1.0, 1.0);
	quantized_light = clamp(quantized_light, 0.2, 1.0);
	
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * (quantized_light * ATTENUATION);
}
