extends Sprite3D

# Çizdiğin tüm balık görsellerini buraya ekleyeceğiz
@export var balik_gorselleri: Array[Texture2D] = []

var hiz := 1.0
var yon := 1.0
var baslangic_y := 0.0
var zaman := 0.0

func _ready() -> void:
	modulate = Color(randf_range(0.8, 1.0), randf_range(0.8, 1.0), randf_range(0.8, 1.0))
	# Eğer listeye görsel eklendiyse içinden rastgele birini seç
	if balik_gorselleri.size() > 0:
		texture = balik_gorselleri.pick_random()
	
	# Boyut çeşitliliği (bazıları yavru, bazıları büyük balık olsun)
	var rastgele_boyut = randf_range(0.7, 1.4)
	scale = Vector3(rastgele_boyut, rastgele_boyut, rastgele_boyut)
	
	baslangic_y = position.y
	hiz = randf_range(0.6, 2.0)
	yon = 1.0 if randf() > 0.5 else -1.0
	zaman = randf_range(0.0, 10.0)
	
	if yon < 0:
		flip_h = true

func _process(delta: float) -> void:
	zaman += delta
	# Yatayda yüzme
	position.x += yon * hiz * delta
	# Suda süzülüyormuş gibi hafif dalgalanma (sinüs dalgası)
	position.y = baslangic_y + sin(zaman * 2.0) * 0.25
	
	# Ekranın çok uzağına giderse diğer taraftan geri gelsin
	if position.x > 12.0:
		position.x = -12.0
	elif position.x < -12.0:
		position.x = 12.0
