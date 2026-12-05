shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 su_rengi : source_color = vec3(0.2, 0.75, 0.9);
uniform float saydamlik = 0.45; // Gökyüzünün ve iskelenin üstten görünmesini sağlar
uniform float dalga_hizi = 2.0;
uniform float dalga_yuksekligi = 0.18;

void vertex() {
	float d1 = sin(VERTEX.x * 1.5 + TIME * dalga_hizi) * cos(VERTEX.z * 1.5 + TIME * dalga_hizi);
	VERTEX.y += d1 * dalga_yuksekligi;
}

void fragment() {
	// Dalga tepelerinde hafif köpük/ışık parlaması yaratır
	float parlama = sin(UV.x * 20.0 + TIME * 2.0) * cos(UV.y * 20.0 + TIME * 1.5) * 0.1;
	ALBEDO = su_rengi + vec3(parlama);
	ALPHA = saydamlik;
}