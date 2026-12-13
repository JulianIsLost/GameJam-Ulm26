shader_type canvas_item;

uniform vec4 lighter_color : source_color = vec4(0.804, 0.29, 0.243, 1.0); // Color to replace
uniform vec4 lighter_new : source_color = vec4(0.804, 0.29, 0.243, 1.0); // New color
uniform vec4 darker_color : source_color = vec4(0.663, 0.18, 0.137, 1.0); // Color to replace
uniform vec4 darker_new : source_color = vec4(0.663, 0.18, 0.137, 1.0); // New color
uniform float tolerance : hint_range(0.0, 1.0) = 0.05; // Handles slight compression/anti-aliasing

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	
	if (distance(tex_color.rgb, lighter_color.rgb) <= tolerance) {
		COLOR = lighter_new;
	} else if (distance(tex_color.rgb, darker_color.rgb) <= tolerance) {
		COLOR = darker_new;
	} else {
		COLOR = tex_color;
	}
}
