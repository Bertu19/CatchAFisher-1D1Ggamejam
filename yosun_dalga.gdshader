shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D yosun_dokusu : source_color, filter_nearest;
uniform float sallanma_hizi = 2.0;
uniform float sallanma_miktari = 0.25;

void vertex() {
	// Görselin sadece üst kısmı (UV.y < 1.0) sallansın, kuma gömülü kök kısmı sabit kalsın
	float kok_sabitleme = 1.0 - UV.y;
	VERTEX.x += sin(TIME * sallanma_hizi + NODE_POSITION_WORLD.x) * sallanma_miktari * kok_sabitleme;
}

void fragment() {
	vec4 renk = texture(yosun_dokusu, UV);
	if (renk.a < 0.1) {
		discard; // Şeffaf arka planı keser
	}
	ALBEDO = renk.rgb;
}