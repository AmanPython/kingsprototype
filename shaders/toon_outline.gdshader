shader_type spatial;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D albedo_texture : source_color, hint_default_white, filter_linear_mipmap;

uniform int toon_levels : hint_range(1, 8) = 3;
uniform vec4 rim_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float rim_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float rim_smoothness : hint_range(0.001, 0.5) = 0.05;

void fragment() {
	vec4 tex_color = texture(albedo_texture, UV);
	ALBEDO = albedo_color.rgb * tex_color.rgb;
	ALPHA = albedo_color.a * tex_color.a;
}

void light() {
	float NdotL = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float levels = float(toon_levels);
	float quantized_light = floor(NdotL * levels) / max(levels - 1.0, 1.0);
	quantized_light = clamp(quantized_light, 0.15, 1.0); // Ambient minimum shadow intensity
	
	// Rim lighting calculation
	float NdotV = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = smoothstep(rim_threshold - rim_smoothness, rim_threshold + rim_smoothness, NdotV) * NdotL;
	
	vec3 base_light = ALBEDO * LIGHT_COLOR * (quantized_light * ATTENUATION);
	vec3 rim_light = rim_color.rgb * rim * LIGHT_COLOR * ATTENUATION;
	
	DIFFUSE_LIGHT += base_light + rim_light;
}
