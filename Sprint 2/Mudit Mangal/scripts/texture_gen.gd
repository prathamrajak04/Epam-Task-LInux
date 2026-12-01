class_name TextureGen
extends RefCounted
## Procedural pixel helper for ground tiles, lights, and particle dots.

static func ground_texture(w: int = 1200, h: int = 200) -> ImageTexture:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var g0 := Color(0.24, 0.48, 0.18)
	var g1 := Color(0.28, 0.54, 0.22)
	var g2 := Color(0.20, 0.42, 0.15)
	var path_col := Color(0.38, 0.32, 0.22)
	var path_hi := Color(0.44, 0.38, 0.26)

	var rng := RandomNumberGenerator.new()
	rng.seed = 777

	for y in h:
		for x in w:
			# Dirt jungle trail in the middle (Y: 50 to 150)
			var is_path: bool = (y >= 50 and y <= 150)
			var c: Color
			if is_path:
				c = path_col if rng.randf() > 0.3 else path_hi
			else:
				var n := rng.randf()
				c = g0 if n < 0.6 else (g1 if n < 0.85 else g2)
			img.set_pixel(x, y, c)

	# Scattered lush grass tufts along trail edges
	var tuft := Color(0.42, 0.72, 0.30)
	for i in 300:
		var gx := rng.randi_range(0, w - 1)
		var gy := rng.randi_range(0, h - 1)
		if gy < 45 or gy > 155 or rng.randf() < 0.15:
			for dy in rng.randi_range(2, 4):
				if gy - dy >= 0:
					img.set_pixel(gx, gy - dy, tuft)

	return ImageTexture.create_from_image(img)

static func light_texture(radius: int = 128) -> ImageTexture:
	var s := radius * 2
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var ctr := Vector2(radius, radius)
	for y in s:
		for x in s:
			var d := Vector2(x, y).distance_to(ctr) / float(radius)
			var a := clampf(1.0 - d, 0.0, 1.0)
			a *= a
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

static func particle_dot(size: int = 4) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var ctr := float(size) * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(ctr, ctr)) / ctr
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

static func worry_stone_texture() -> ImageTexture:
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(2, 14):
		for x in range(2, 14):
			img.set_pixel(x, y, Color(0.12, 0.09, 0.16))
	for y in range(4, 12):
		for x in range(4, 12):
			img.set_pixel(x, y, Color(0.22, 0.17, 0.28))
	return ImageTexture.create_from_image(img)
