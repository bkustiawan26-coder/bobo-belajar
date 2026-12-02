class_name Mats
extends RefCounted

static var _cache: Dictionary = {}
static var tex_cache_hits := 0

const FOLIAGE_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
uniform vec4 top_color : source_color = vec4(0.42, 0.72, 0.32, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.16, 0.42, 0.22, 1.0);
uniform float sway = 0.08;
uniform float height = 3.0;
uniform float speed = 1.4;
varying float h;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	h = clamp(VERTEX.y / height, 0.0, 1.0);
	float s = sin(TIME * speed + wp.x * 0.35 + wp.z * 0.27) + 0.5 * sin(TIME * speed * 2.3 + wp.z * 0.6);
	VERTEX.x += s * sway * h * h;
	VERTEX.z += cos(TIME * speed * 0.8 + wp.x * 0.4) * sway * 0.6 * h * h;
}
void fragment() {
	vec3 c = mix(bottom_color.rgb, top_color.rgb, smoothstep(0.0, 1.0, h));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c + rim * 0.12;
	ROUGHNESS = 0.9;
}
"""

const WATER_SHADER := """
shader_type spatial;
render_mode blend_mix, specular_schlick_ggx, cull_back;
uniform vec4 deep : source_color = vec4(0.12, 0.45, 0.78, 0.92);
uniform vec4 shallow : source_color = vec4(0.45, 0.82, 0.95, 0.85);
void vertex() {
	VERTEX.y += sin(TIME * 2.0 + VERTEX.x * 3.0) * 0.015 + cos(TIME * 1.7 + VERTEX.z * 2.5) * 0.015;
}
void fragment() {
	vec2 uv = UV * 6.0;
	float w = sin(uv.x * 3.1 + TIME * 1.5) * cos(uv.y * 2.7 - TIME * 1.2);
	float sparkle = smoothstep(0.85, 1.0, w);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(deep.rgb, shallow.rgb, 0.5 + 0.5 * w) + sparkle * 0.25;
	ALPHA = mix(deep.a, 1.0, fres);
	ROUGHNESS = 0.05;
	METALLIC = 0.0;
	SPECULAR = 0.8;
}
"""

const FLAG_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 top : source_color = vec4(0.86, 0.1, 0.12, 1.0);
uniform vec4 bottom : source_color = vec4(0.98, 0.98, 0.98, 1.0);
void vertex() {
	float k = UV.x;
	VERTEX.z += sin(TIME * 4.0 - UV.x * 6.0) * 0.12 * k;
	VERTEX.y += cos(TIME * 3.0 - UV.x * 5.0) * 0.03 * k;
}
void fragment() {
	ALBEDO = UV.y < 0.5 ? top.rgb : bottom.rgb;
	ROUGHNESS = 0.8;
}
"""

const CLOUD_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p * vec2(1.0, 1.8));
	float a = smoothstep(1.0, 0.35, d);
	ALBEDO = vec3(1.0);
	ALPHA = a * 0.85;
}
"""

const BLOB_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform float strength = 0.38;
void fragment() {
	float d = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(0.05, 0.07, 0.1);
	ALPHA = smoothstep(1.0, 0.1, d) * strength;
}
"""

static func shader_mat(key: String, code: String, params: Dictionary = {}) -> ShaderMaterial:
	var ck := key + JSON.stringify(params)
	if _cache.has(ck):
		return _cache[ck]
	var sh: Shader
	if _cache.has("shader:" + key):
		sh = _cache["shader:" + key]
	else:
		sh = Shader.new()
		sh.code = code
		_cache["shader:" + key] = sh
	var m := ShaderMaterial.new()
	m.shader = sh
	for k in params:
		m.set_shader_parameter(k, params[k])
	_cache[ck] = m
	return m

static func foliage(top: Color, bottom: Color, sway: float = 0.08, height: float = 3.0) -> ShaderMaterial:
	return shader_mat("foliage", FOLIAGE_SHADER, {"top_color": top, "bottom_color": bottom, "sway": sway, "height": height})

static func water() -> ShaderMaterial:
	return shader_mat("water", WATER_SHADER)

static func flag() -> ShaderMaterial:
	return shader_mat("flag", FLAG_SHADER)

static func cloud() -> ShaderMaterial:
	return shader_mat("cloud", CLOUD_SHADER)

static func blob(strength: float = 0.38) -> ShaderMaterial:
	return shader_mat("blob", BLOB_SHADER, {"strength": strength})

static func _noise_tex(key: String, size: int, freq: float, ramp: Array, octaves: int = 4, kind: int = FastNoiseLite.TYPE_SIMPLEX_SMOOTH, cellular: bool = false) -> Texture2D:
	if _cache.has("tex:" + key):
		return _cache["tex:" + key]
	var sig := "v1|%s|%d|%.4f|%s|%d|%d|%s" % [key, size, freq, str(ramp), octaves, kind, cellular]
	var path := "user://texcache/%s.png" % sig.md5_text()
	if FileAccess.file_exists(path):
		var cached := Image.load_from_file(path)
		if cached and not cached.is_empty():
			cached.generate_mipmaps()
			var it := ImageTexture.create_from_image(cached)
			_cache["tex:" + key] = it
			tex_cache_hits += 1
			return it
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_CELLULAR if cellular else kind
	n.frequency = freq
	n.fractal_octaves = octaves
	n.seed = hash(key) % 10000
	var t := NoiseTexture2D.new()
	t.width = size
	t.height = size
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for r in ramp:
		offs.append(r[0])
		cols.append(r[1])
	g.offsets = offs
	g.colors = cols
	t.color_ramp = g
	t.generate_mipmaps = true
	_cache["tex:" + key] = t
	t.changed.connect(func():
		var img := t.get_image()
		if img and not img.is_empty():
			DirAccess.make_dir_recursive_absolute("user://texcache")
			var copy := img.duplicate()
			copy.clear_mipmaps()
			copy.save_png(path), CONNECT_ONE_SHOT)
	return t

static func textured(key: String, tex: Texture2D, scale: float, rough: float = 0.9, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var ck := "mat:%s:%.2f" % [key, scale]
	if _cache.has(ck):
		return _cache[ck]
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_cache[ck] = m
	return m

static func grass() -> StandardMaterial3D:
	return textured("grass", _noise_tex("grass", 256, 0.035, [[0.0, Color("#3f8a3a")], [0.45, Color("#5aa846")], [0.8, Color("#79bf55")], [1.0, Color("#93cc63")]]), 0.08, 0.95)

static func paving() -> StandardMaterial3D:
	return textured("paving", _noise_tex("paving", 256, 0.06, [[0.0, Color("#9e8a70")], [0.08, Color("#c4b296")], [0.6, Color("#d2c2a7")], [1.0, Color("#dccdb3")]], 1, FastNoiseLite.TYPE_CELLULAR, true), 0.45, 0.85)

static func path_stone() -> StandardMaterial3D:
	return textured("pathstone", _noise_tex("pathstone", 256, 0.09, [[0.0, Color("#8a939c")], [0.1, Color("#b4bbc2")], [1.0, Color("#cdd2d6")]], 1, FastNoiseLite.TYPE_CELLULAR, true), 0.5, 0.85)

static func wood(c: Color = Color("#b07a4a")) -> StandardMaterial3D:
	return textured("wood%s" % c.to_html(), _noise_tex("wood%s" % c.to_html(), 128, 0.02, [[0.0, c.darkened(0.25)], [0.5, c], [1.0, c.lightened(0.12)]], 2), 0.6, 0.7)

static func floor_tiles(c: Color) -> StandardMaterial3D:
	return textured("floor%s" % c.to_html(), _noise_tex("floor%s" % c.to_html(), 256, 0.05, [[0.0, c.darkened(0.3)], [0.06, c.darkened(0.08)], [0.5, c], [1.0, c.lightened(0.06)]], 1, FastNoiseLite.TYPE_CELLULAR, true), 0.35, 0.55)

static func plaster(c: Color) -> StandardMaterial3D:
	return textured("plaster%s" % c.to_html(), _noise_tex("plaster%s" % c.to_html(), 128, 0.08, [[0.0, c.darkened(0.06)], [1.0, c.lightened(0.04)]], 3), 0.25, 0.92)

static func brick(c: Color) -> StandardMaterial3D:
	return textured("brick%s" % c.to_html(), _noise_tex("brick%s" % c.to_html(), 256, 0.12, [[0.0, Color("#e9e2d6")], [0.07, c.darkened(0.15)], [0.6, c], [1.0, c.lightened(0.1)]], 1, FastNoiseLite.TYPE_CELLULAR, true), 0.9, 0.95)

static func roof(c: Color) -> StandardMaterial3D:
	return textured("roof%s" % c.to_html(), _noise_tex("roof%s" % c.to_html(), 128, 0.15, [[0.0, c.darkened(0.3)], [0.15, c.darkened(0.1)], [1.0, c.lightened(0.08)]], 1, FastNoiseLite.TYPE_CELLULAR, true), 1.2, 0.8)

static func batik(base: Color, accent: Color) -> StandardMaterial3D:
	var key := "batik%s%s" % [base.to_html(), accent.to_html()]
	if _cache.has(key):
		return _cache[key]
	var tex := _noise_tex(key, 128, 0.14, [[0.0, accent], [0.25, accent.lerp(base, 0.4)], [0.32, base], [0.85, base], [0.9, accent.lightened(0.2)], [1.0, base]], 1, FastNoiseLite.TYPE_CELLULAR, true)
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.uv1_scale = Vector3(3, 3, 3)
	m.roughness = 0.85
	_cache[key] = m
	return m

static func glass(c: Color = Color(0.55, 0.8, 0.95)) -> StandardMaterial3D:
	var key := "glass%s" % c.to_html()
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.6
	m.roughness = 0.08
	m.emission_enabled = true
	m.emission = c.darkened(0.6)
	m.emission_energy_multiplier = 0.25
	_cache[key] = m
	return m
