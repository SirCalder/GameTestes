shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// This shader uses INSTANCE_CUSTOM to create low-cost variation 
// and basic sway (simulate idle animation) on the GPU without CPU cost.

uniform vec4 base_color : source_color = vec4(1.0);
uniform float sway_speed = 2.0;
uniform float sway_amount = 0.1;

void vertex() {
	// INSTANCE_CUSTOM.r is the random seed we set per instance in GDScript
	float random_seed = INSTANCE_CUSTOM.r;
	
	// Add a slight vertex sway based on time and the instance's unique random seed
	// This makes the crowd look "alive" even when standing still.
	float time_offset = TIME * sway_speed + (random_seed * 100.0);
	
	// Apply sway primarily to the top of the model (assuming origin is at bottom, y > 0)
	if (VERTEX.y > 0.1) {
		VERTEX.x += sin(time_offset) * sway_amount * VERTEX.y;
		VERTEX.z += cos(time_offset * 0.8) * sway_amount * VERTEX.y;
	}
}

void fragment() {
	// Mix the material's base color with the instance color passed from CPU
	ALBEDO = base_color.rgb * COLOR.rgb;
	ROUGHNESS = 0.8;
	METALLIC = 0.0;
}
