shader_type spatial;
render_mode unshaded; // Mavi ışığın kumu yeşile çevirmesini engeller

uniform vec3 kum_rengi : source_color = vec3(0.93, 0.78, 0.52); // Sıcak kum sarısı
uniform vec3 golge_rengi : source_color = vec3(0.76, 0.58, 0.35); // Çukurlardaki koyu kum
uniform float tepe_yuksekligi = 1.8; // Tepeciklerin yüksekliği
uniform float tepe_sikligi = 0.25;   // Tepeciklerin genişliği

varying float yukseklik;

void vertex() {
	// Sinüs ve kosinüs dalgalarıyla doğal, yumuşak kum tepeleri oluşturur
	float dalga1 = sin(VERTEX.x * tepe_sikligi) * cos(VERTEX.z * tepe_sikligi);
	float dalga2 = sin((VERTEX.x + VERTEX.z) * tepe_sikligi * 1.7) * 0.5;
	
	VERTEX.y += (dalga1 + dalga2) * tepe_yuksekligi;
	yukseklik = VERTEX.y;
}

void fragment() {
	// Tepe noktalarını açık sarı, çukurları daha koyu kum rengi yaparak 3D derinlik verir
	float karisim = clamp((yukseklik + tepe_yuksekligi) / (tepe_yuksekligi * 2.0), 0.0, 1.0);
	ALBEDO = mix(golge_rengi, kum_rengi, karisim);
}