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


void fragment()
{
    vec4 sprite_color = texture(TEXTURE, UV);
    COLOR = sprite_color;
    vec2 offsets[13] = {vec2(0, 1), vec2(1, 0), vec2(0, -1), vec2(-1, 1), vec2(-1, 0.5), vec2(-0.5, 1), vec2(0.5, 1), vec2(-1, -1), vec2(-1, -0.5), vec2(-0.5, -1), vec2(1, -1), vec2(1, -0.5), vec2(0.5, -1)};
    if (outline_color_0.a > 0.0) {
        vec2 size = vec2(width) / texture_size;
        float a = sprite_color.a;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_0.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_1.a > 0.0) {
        vec2 size = vec2(width * 2.0) / texture_size;
        float a = sprite_color.a;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_1.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_2.a > 0.0) {
        vec2 size = vec2(width * 3.0) / texture_size;
        float a = sprite_color.a;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_2.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }
    if (outline_color_3.a > 0.0) {
        vec2 size = vec2(width * 4.0) / texture_size;
        float a = sprite_color.a;
        for (int i = 0; i < 13; i++) { a += texture(TEXTURE, UV + offsets[i] * size).a; }
        vec3 mixed_color = mix(outline_color_3.rgb, COLOR.rgb, COLOR.a);
        COLOR = vec4(mixed_color, clamp(a, 0.0, 1.0));
    }

	float grayscale = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb = mix(COLOR.rgb, vec3(grayscale), desaturation);

	COLOR.a *= alpha;
}
