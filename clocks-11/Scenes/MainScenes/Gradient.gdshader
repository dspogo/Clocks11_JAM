shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(1.0, 0.93, 0.65, 1.0);
uniform vec4 bottom_color : source_color = vec4(1.0, 0.6, 0.35, 1.0);
// Gradient range in pixels from the top of the node
uniform float gradient_start = 0.0;
uniform float gradient_end = 48.0;
// 0 = smooth, 3 = three flat bands (more pixel-art look)
uniform float steps = 0.0;

varying float local_y;

void vertex() {
	local_y = VERTEX.y;
}

void fragment() {
	float t = clamp((local_y - gradient_start) / (gradient_end - gradient_start), 0.0, 1.0);
	if (steps > 1.0) {
		t = min(floor(t * steps), steps - 1.0) / (steps - 1.0);
	}
	vec3 grad = mix(top_color, bottom_color, t).rgb;
	
	// Only recolor the white fill, leave the outline alone
	float is_fill = step(0.95, min(COLOR.r, min(COLOR.g, COLOR.b)));
	COLOR.rgb = mix(COLOR.rgb, grad, is_fill);
}