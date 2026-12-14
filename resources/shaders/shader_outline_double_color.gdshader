shader_type canvas_item;
render_mode unshaded;

uniform float width : hint_range(0.0, 16.0) = 3.0;
uniform float alpha : hint_range(0.0, 1.0) = 1.0;
uniform float desaturation : hint_range(0.0, 1.0) = 0.0;
uniform vec2 texture_size = vec2(0.0, 0.0);

// uniform arrays are not supported in Godot 3. Shader needs to be adapted for additional outlines
uniform vec4 outline_color_0 : source_color = vec4(0.0);
uniform vec4 outline_color_1 : source_color = vec4(0.0);
uniform vec4 outline_color_2 : source_color = vec4(0.0);
uniform vec4 outline_color_3 : source_color = vec4(0.0);

uniform vec4 color_A : source_color = vec4(0.000000, 0.000000, 0.000000, 1.000000);
uniform vec4 color_B : source_color = vec4(1.000000, 1.000000, 1.000000, 1.000000);


void fragment() {
	
	vec3 color_text;
	float alpha_text;
	{
		vec4 TEXTURE_tex_read = texture(TEXTURE, UV.xy);
		color_text = TEXTURE_tex_read.rgb;
		alpha_text = TEXTURE_tex_read.a;
	}

	vec3 color_text_A = color_A.rgb * (vec3(1.0, 1.0, 1.0) - color_text);
	vec3 color_text_B = color_B.rgb * color_text;

	vec4 sprite_color = texture(TEXTURE, UV);
    COLOR = vec4(color_text_A.r,color_text_A.g,color_text_A.b,alpha_text)  + vec4(color_text_B.r,color_text_B.g,color_text_B.b,0);
    vec2 offsets[13] = {vec2(0, 1), vec2(1, 0), vec2(0, -1), vec2(-1, 1), vec2(-1, 0.5), vec2(-0.5, 1), vec2(0.5, 1), vec2(-1, -1), vec2(-1, -0.5), vec2(-0.5, -1), vec2(1, -1), vec2(1, -0.5), vec2(0.5, -1)};
    if (outline_color_0.a > 0.0) {
        vec2 size = vec2(width) / texture_size;
        float a = alpha_text;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_0.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_1.a > 0.0) {
        vec2 size = vec2(width * 2.0) / texture_size;
        float a = alpha_text;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_1.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_2.a > 0.0) {
        vec2 size = vec2(width * 3.0) / texture_size;
        float a = alpha_text;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_2.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_3.a > 0.0) {
        vec2 size = vec2(width * 4.0) / texture_size;
        float a = alpha_text;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_3.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }

	float grayscale = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(COLOR.rgb, vec3(grayscale), desaturation);

	float alpha_texture = (color_A.a * (1.0 - color_text.r) + (color_B.a * color_text.r)) * alpha_text ;

	COLOR.a *= alpha;
}
