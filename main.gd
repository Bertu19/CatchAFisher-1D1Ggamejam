extends Node3D

@onready var kamera: Camera3D = $Camera3D
@onready var yuzgec: AnimatedSprite2D = $CanvasLayer/YuzgecOlta
@onready var olta_ucu_bekle: Marker2D = $CanvasLayer/YuzgecOlta/OltaUcuBekle
@onready var olta_ucu_at: Marker2D = $CanvasLayer/YuzgecOlta/OltaUcuAt
@onready var olta_ucu_cek: Marker2D = $CanvasLayer/YuzgecOlta/OltaUcuCek
@onready var ana_menu: Control = $CanvasLayer/AnaMenu
@onready var bilgi_yazisi: Label = $CanvasLayer/BilgiYazisi

# 3D Misina ve 3D Mantar
@onready var misina_3d: MeshInstance3D = $Misina3D
@onready var mantar_3d: Sprite3D = $Mantar3D

# Ana Menü Elemanları
@onready var logo: Control = $CanvasLayer/AnaMenu/TextureRect
@onready var oyna_buton: Control = $CanvasLayer/AnaMenu/OynaButon
@onready var cikis_buton: Control = $CanvasLayer/AnaMenu/CikisButon

# Mini-Oyun Düğümleri
@onready var mini_oyun_bar: ColorRect = $CanvasLayer/MiniOyunBar
@onready var hedef_bolge: ColorRect = $CanvasLayer/MiniOyunBar/HedefBolge
@onready var imlec: ColorRect = $CanvasLayer/MiniOyunBar/Imlec

# Akvaryum Noktaları (İnsanların Dizileceği Yerler)
@onready var akvaryum_noktalari: Array[Marker3D] = [
	$AkvaryumNokta1,
	$AkvaryumNokta2,
	$AkvaryumNokta3
]

@export var insan_gorselleri: Array[Texture2D] = []
@export var balik_sahnesi: PackedScene

var kamera_yaw := 0.0
var kamera_pitch := 35.0
var fare_hassasiyeti := 0.15

enum Durum { BEKLEMEDE, OLTA_SUDA, VURUS_VAR, MINI_OYUN }
var suanki_durum := Durum.BEKLEMEDE
var oyun_basladi_mi := false
var bekleme_sayaci := 0
var yakalanan_sayisi := 0

var imlec_yonu := 1.0
var imlec_hizi := 350.0

var menu_zamani := 0.0
var logo_baslangic_y := 0.0
var oyna_baslangic_y := 0.0
var cikis_baslangic_y := 0.0

var mantar_suda_mi := false
var mantar_hedef_3d := Vector3.ZERO
var su_yuzeyi_y := 4.8
var olta_zamani := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ana_menu.visible = true
	yuzgec.visible = false
	bilgi_yazisi.visible = false
	mini_oyun_bar.visible = false
	misina_3d.visible = false
	mantar_3d.visible = false
	
	logo_baslangic_y = logo.position.y
	oyna_baslangic_y = oyna_buton.position.y
	cikis_baslangic_y = cikis_buton.position.y
	
	oyna_buton.pressed.connect(_on_oyna_pressed)
	cikis_buton.pressed.connect(_on_cikis_pressed)
	
	if balik_sahnesi:
		for i in range(18):
			var yeni_balik = balik_sahnesi.instantiate()
			yeni_balik.position = Vector3(
				randf_range(-22.0, 22.0),
				randf_range(-2.5, 4.0),
				randf_range(-8.0, -22.0)
			)
			add_child(yeni_balik)

func _process(delta: float) -> void:
	if ana_menu.visible:
		menu_zamani += delta
		logo.position.y = logo_baslangic_y + sin(menu_zamani * 1.8) * 10.0
		logo.rotation_degrees = cos(menu_zamani * 1.2) * 2.5
		oyna_buton.position.y = oyna_baslangic_y + sin(menu_zamani * 2.2 + 1.0) * 7.0
		oyna_buton.rotation_degrees = sin(menu_zamani * 1.5) * 2.0
		cikis_buton.position.y = cikis_baslangic_y + sin(menu_zamani * 2.2 + 2.5) * 7.0
		cikis_buton.rotation_degrees = cos(menu_zamani * 1.5) * 2.0

	if misina_3d.visible:
		olta_zamani += delta
		if mantar_suda_mi:
			var dalga_siddeti = 0.35 if suanki_durum == Durum.VURUS_VAR else 0.1
			var dalga_hizi = 18.0 if suanki_durum == Durum.VURUS_VAR else 2.5
			mantar_3d.global_position.y = mantar_hedef_3d.y + sin(olta_zamani * dalga_hizi) * dalga_siddeti
		
		var ekran_pos = aktif_olta_ucunu_al()
		var uc_3d = kamera.project_ray_origin(ekran_pos) + kamera.project_ray_normal(ekran_pos) * 1.2
		
		var hedef_3d = mantar_3d.global_position
		var mesafe = uc_3d.distance_to(hedef_3d)
		if mesafe > 0.01:
			misina_3d.global_position = (uc_3d + hedef_3d) / 2.0
			misina_3d.look_at(hedef_3d, Vector3.UP)
			misina_3d.rotate_object_local(Vector3.RIGHT, deg_to_rad(90.0))
			misina_3d.scale = Vector3(1.0, mesafe, 1.0)

	if suanki_durum == Durum.MINI_OYUN:
		imlec.position.x += imlec_yonu * imlec_hizi * delta
		var max_x = mini_oyun_bar.size.x - imlec.size.x
		if imlec.position.x >= max_x:
			imlec.position.x = max_x
			imlec_yonu = -1.0
		elif imlec.position.x <= 0:
			imlec.position.x = 0
			imlec_yonu = 1.0

func _on_oyna_pressed() -> void:
	oyun_basladi_mi = true
	ana_menu.visible = false
	yuzgec.visible = true
	bilgi_yazisi.visible = true
	oltayi_sifirla()
	bilgi_yazisi.text = "Left Click to cast your line above the water!"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_cikis_pressed() -> void:
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not oyun_basladi_mi:
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		kamera_yaw -= event.relative.x * fare_hassasiyeti
		kamera_pitch -= event.relative.y * fare_hassasiyeti
		kamera_yaw = clamp(kamera_yaw, -75.0, 75.0)
		kamera_pitch = clamp(kamera_pitch, -20.0, 75.0)
		kamera.rotation_degrees = Vector3(kamera_pitch, kamera_yaw, 0.0)

	if event.is_action_pressed("ui_cancel"):
		oyun_basladi_mi = false
		bekleme_sayaci += 1
		oltayi_sifirla()
		ana_menu.visible = true
		yuzgec.visible = false
		bilgi_yazisi.visible = false
		mini_oyun_bar.visible = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			return
			
		match suanki_durum:
			Durum.BEKLEMEDE:
				oltayi_at()
			Durum.OLTA_SUDA:
				bekleme_sayaci += 1
				oltayi_sifirla()
				bilgi_yazisi.text = "Pulled too early! Nothing on the hook. Cast again."
			Durum.VURUS_VAR:
				mini_oyunu_baslat()
			Durum.MINI_OYUN:
				mini_oyunu_kontrol_et()

func oltayi_at() -> void:
	suanki_durum = Durum.OLTA_SUDA
	bekleme_sayaci += 1
	var bu_atis_id = bekleme_sayaci
	mantar_suda_mi = false
	bilgi_yazisi.text = "Casting line to the surface..."
	
	yuzgec.play("at")
	
	await get_tree().create_timer(0.25).timeout
	if bu_atis_id != bekleme_sayaci or suanki_durum != Durum.OLTA_SUDA:
		return
	
	var ekran_pos = aktif_olta_ucunu_al()
	var uc_3d = kamera.project_ray_origin(ekran_pos) + kamera.project_ray_normal(ekran_pos) * 1.2
	
	var bakis_yonu = -kamera.global_transform.basis.z
	bakis_yonu.y = 0
	bakis_yonu = bakis_yonu.normalized()
	var ileri_mesafe = randf_range(4.5, 7.5)
	
	mantar_hedef_3d = kamera.global_position + (bakis_yonu * ileri_mesafe)
	mantar_hedef_3d.y = su_yuzeyi_y
	
	mantar_3d.global_position = uc_3d
	mantar_3d.visible = true
	misina_3d.visible = true
	
	var atis_tween = create_tween()
	atis_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	atis_tween.tween_property(mantar_3d, "global_position", mantar_hedef_3d, 0.85)
	await atis_tween.finished
	
	if bu_atis_id != bekleme_sayaci or suanki_durum != Durum.OLTA_SUDA:
		return
	mantar_suda_mi = true
	bilgi_yazisi.text = "Bobber is floating... Be patient..."
	
	var bekleme = randf_range(2.5, 5.5)
	await get_tree().create_timer(bekleme).timeout
	
	if bu_atis_id == bekleme_sayaci and suanki_durum == Durum.OLTA_SUDA and oyun_basladi_mi:
		suanki_durum = Durum.VURUS_VAR
		bilgi_yazisi.text = "(!) A HUMAN BIT THE HOOK! CLICK NOW!"
		
		await get_tree().create_timer(1.8).timeout
		if bu_atis_id == bekleme_sayaci and suanki_durum == Durum.VURUS_VAR:
			oltayi_sifirla()
			bilgi_yazisi.text = "Too slow, they escaped! Cast again."

func mini_oyunu_baslat() -> void:
	bekleme_sayaci += 1
	suanki_durum = Durum.MINI_OYUN
	bilgi_yazisi.text = "REELING IN! Click when the marker is in the colored zone!"
	
	yuzgec.play("cek")
	
	hedef_bolge.size.x = randf_range(45.0, 85.0)
	var max_hedef_x = mini_oyun_bar.size.x - hedef_bolge.size.x - 10.0
	hedef_bolge.position.x = randf_range(10.0, max_hedef_x)
	
	imlec_hizi = randf_range(280.0, 460.0)
	imlec.position.x = 0.0
	imlec_yonu = 1.0
	mini_oyun_bar.scale = Vector2.ONE
	mini_oyun_bar.visible = true

func mini_oyunu_kontrol_et() -> void:
	var imlec_merkez = imlec.position.x + (imlec.size.x / 2.0)
	var hedef_sol = hedef_bolge.position.x
	var hedef_sag = hedef_bolge.position.x + hedef_bolge.size.x
	
	if imlec_merkez >= hedef_sol and imlec_merkez <= hedef_sag:
		var tween = create_tween()
		tween.tween_property(mini_oyun_bar, "scale", Vector2(1.15, 1.15), 0.1)
		tween.tween_property(mini_oyun_bar, "scale", Vector2.ZERO, 0.15)
		await tween.finished
		mini_oyun_bar.visible = false
		mini_oyun_bar.scale = Vector2.ONE
		insani_yakala()
	else:
		var eski_x = mini_oyun_bar.position.x
		var tween = create_tween()
		tween.tween_property(mini_oyun_bar, "position:x", eski_x - 10, 0.05)
		tween.tween_property(mini_oyun_bar, "position:x", eski_x + 10, 0.05)
		tween.tween_property(mini_oyun_bar, "position:x", eski_x, 0.05)
		await tween.finished
		mini_oyun_bar.visible = false
		oltayi_sifirla()
		bilgi_yazisi.text = "The line snapped! Cast again to try."

func insani_yakala() -> void:
	oltayi_sifirla()
	bilgi_yazisi.text = "CAUGHT ONE! A new human was pulled underwater!"
	
	if yakalanan_sayisi < akvaryum_noktalari.size() and insan_gorselleri.size() > 0:
		var yeni_insan = Sprite3D.new()
		yeni_insan.texture = insan_gorselleri.pick_random()
		yeni_insan.rotation_degrees.z = 180
		yeni_insan.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		yeni_insan.pixel_size = 0.01
		
		var hedef_nokta = akvaryum_noktalari[yakalanan_sayisi]
		hedef_nokta.add_child(yeni_insan)
		yakalanan_sayisi += 1

func oltayi_sifirla() -> void:
	suanki_durum = Durum.BEKLEMEDE
	mantar_suda_mi = false
	mantar_3d.visible = false
	misina_3d.visible = false
	yuzgec.play("bekle")

func aktif_olta_ucunu_al() -> Vector2:
	match yuzgec.animation:
		"at":
			return olta_ucu_at.global_position
		"cek":
			return olta_ucu_cek.global_position
		_:
			return olta_ucu_bekle.global_position
