shader_type canvas_item;

// Captures what is currently rendered behind the ColorRect
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Assign a seamless noise texture or hand-drawn mud splatter PNG here
uniform sampler2D mud_texture : repeat_enable, filter_linear;

// Controls how dirty the screen is (0.0 = clean, 1.0 = completely covered)
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 mud_color : source_color = vec4(0.24, 0.16, 0.09, 1.0);
uniform float distortion_strength : hint_range(0.0, 0.1) = 0.015;

void fragment() {
	// Sample the mud texture (using Red channel as a thickness mask)
	vec4 mud_sample = texture(mud_texture, UV);
	float mask = mud_sample.r;
	
	// Calculate mud thickness based on dirt_amount
	// smoothstep creates sharper, clumpy edges like dried or wet mud
	float mud_alpha = smoothstep(1.0 - dirt_amount, (1.0 - dirt_amount) + 0.25, mask);
	
	// Slightly refract/blur the game world behind the mud clumps
	vec2 distorted_uv = SCREEN_UV + (mud_sample.rg - 0.5) * distortion_strength * mud_alpha;
	vec4 bg_color = texture(screen_texture, distorted_uv);
	
	// Darken the mud color slightly in thicker areas for depth
	vec3 final_mud = mix(mud_color.rgb * 0.7, mud_color.rgb, mud_sample.g);
	
	// Blend the distorted background with the mud
	COLOR = vec4(mix(bg_color.rgb, final_mud, mud_alpha * mud_color.a), 1.0);
}
