shader_type canvas_item;

uniform vec4 background_color : source_color = vec4(0.15, 0.15, 0.15, 1.0);
uniform vec4 grid_color : source_color = vec4(0.3, 0.3, 0.3, 1.0);
uniform float grid_size = 20.0; 
uniform float line_thickness = 2.0; 
uniform vec2 rect_size = vec2(1920.0, 1080.0);

void fragment() {
	vec2 pixel_pos = UV * rect_size;
	
	// Create a repeating grid based on the pixel size
	vec2 grid = mod(pixel_pos, grid_size);
	
	// Draw the lines using exact pixel thickness
	if (grid.x < line_thickness || grid.y < line_thickness) {
		COLOR = grid_color;
	} else {
		COLOR = background_color;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
