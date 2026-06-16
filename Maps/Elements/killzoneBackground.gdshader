shader_type canvas_item;
//
//uniform vec4 base_color : source_color = vec4(1.0, 0.0, 0.0, 0.2); 
//// for the moving reed lines
//uniform vec4 line_color : source_color = vec4(1.0, 0.0, 0.0, 0.5); 
//
//uniform float speed = 50.0; // line moving speed
//uniform float line_spacing = 40.0; // distance between lines
//uniform float line_thickness = 0.5; // thickness
//uniform float angle : hint_range(0.0, 360.0) = 45.0;
//uniform vec2 rect_size = vec2(100.0, 100.0);
//
//void fragment() {
//vec2 pixel_pos = UV * rect_size;
	//
	//// Convert the angle to math coordinates
	//float rad = radians(angle);
	//vec2 dir = vec2(cos(rad), sin(rad));
	//
	//// Project the pixel position along that exact angle
	//float pos = dot(pixel_pos, dir);
	//
	//// Create the moving pattern
	//float pattern = fract((pos - TIME * speed) / line_spacing);
	//
	//if (pattern < line_thickness) {
		//COLOR = line_color;
	//} else {
		//COLOR = base_color;
	//}
//}

uniform vec4 color_gap : source_color = vec4(0.25, 0.25, 0.25, 1.0);
uniform vec4 color_stripe : source_color = vec4(1.0, 0.75, 0.0, 1.0);

uniform float divisions = 8.0; 
uniform float stripe_bias = 2.5; 
uniform float speed = 0.1;
uniform float angle = 0.7854; 

void fragment() {
	float w = cos(angle) * UV.x + sin(angle) * UV.y - speed * TIME;
	if (floor(mod(w * divisions, stripe_bias)) < 0.0001) {
		COLOR = color_gap;
	} else {
		COLOR = color_stripe;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
