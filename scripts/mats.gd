extends RefCounted


static var _cache: Dictionary = {}

const SURFACE_SHADER: = """
shader_type spatial;
uniform int kind = 99;
uniform vec4 tint : source_color = vec4(1.0);
uniform float rough = 0.9;
uniform float metal = 0.0;
uniform float bump = 1.0;
uniform float grain = 0.07;
varying vec3 opos;
varying vec3 onrm;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
#ifdef LITE
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
float vnoise(vec2 p) { return texture(noise_tex, p * 0.03125).r; }
#define OCT 2
#else
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
#define OCT 4
#endif
// derau yang memudar saat frekuensinya melebihi resolusi layar (anti kedip)
float fn(vec2 p, float freq, float fw) {
	return mix(0.5, vnoise(p * freq), clamp(1.0 - fw * freq * 0.8, 0.0, 1.0));
}
float fh(vec2 p, float freq, float fw) {
	return mix(0.5, hash12(floor(p * freq)), clamp(1.0 - fw * freq * 0.8, 0.0, 1.0));
}
float fbmf(vec2 p, float freq, float fw) {
	float s = 0.0;
	float a = 0.5;
	float tot = 0.0;
	for (int i = 0; i < OCT; i++) {
		s += a * fn(p + vec2(float(i) * 17.1, float(i) * 9.7), freq, fw);
		tot += a;
		freq *= 2.03;
		a *= 0.5;
	}
	return s / tot;
}
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }

void vertex() {
	opos = VERTEX;
	onrm = NORMAL;
}

void fragment() {
	vec3 an = abs(onrm);
	vec2 uv;
	if (an.y >= an.x && an.y >= an.z) uv = opos.xz;
	else if (an.x >= an.z) uv = opos.zy;
	else uv = opos.xy;
	float fw = max(fwidth(uv.x), fwidth(uv.y)) + 0.0001;
	vec3 col = vec3(0.5);
	float h = 0.0;
	float r = rough;
	float bs = bump;
	if (kind == 0) {
		float macro = fbmf(uv, 0.05, fw);
		float mid = fbmf(uv, 0.45, fw);
		float fine = fn(uv, 5.0, fw);
		float blades = fn(vec2(uv.x * 4.0, uv.y * 0.4), 6.0, fw);
		bs = 0.3;
		vec3 dark = vec3(0.18, 0.36, 0.12);
		vec3 base = vec3(0.31, 0.49, 0.16);
		vec3 light = vec3(0.45, 0.60, 0.22);
		vec3 dry = vec3(0.66, 0.62, 0.34);
		col = mix(dark, base, smoothstep(0.30, 0.62, macro));
		col = mix(col, light, mid * 0.4);
		col = mix(col, dry, smoothstep(0.58, 0.8, fbmf(uv + 40.0, 0.11, fw)) * 0.5);
		col *= 0.92 + 0.14 * fine;
		h = fine * 0.5 + blades * 0.5;
		r = 1.0;
	} else if (kind == 1) {
		float g = 0.27 + 0.07 * fbmf(uv, 2.5, fw) + 0.05 * fh(uv, 55.0, fw);
		float crack = abs(vnoise(uv * 1.7 + 4.0) - 0.5);
		g *= mix(0.6, 1.0, smoothstep(0.0, max(0.02, fw * 1.2), crack));
		g += 0.05 * smoothstep(0.58, 0.8, fbmf(uv + 7.0, 0.35, fw));
		col = vec3(g, g, g * 1.05);
		h = fh(uv, 55.0, fw) * 0.5 + fbmf(uv, 6.0, fw) * 0.5;
		bs = 0.5;
		r = 0.92;
	} else if (kind == 2) {
		vec2 sz = vec2(0.32, 0.16);
		float row = floor(uv.y / sz.y);
		float bx = (uv.x + mod(row, 2.0) * 0.5 * sz.x) / sz.x;
		vec2 id = vec2(floor(bx), row);
		vec2 f = vec2(fract(bx), fract(uv.y / sz.y));
		float edge = min(min(f.x, 1.0 - f.x) * sz.x, min(f.y, 1.0 - f.y) * sz.y);
		float wd = max(0.010, fw * 1.6);
		float inside = smoothstep(wd * 0.3, wd, edge);
		inside = mix(inside, 0.88, clamp(fw * 14.0 - 0.6, 0.0, 0.8));
		float hv = hash12(id);
		vec3 c1 = vec3(0.80, 0.63, 0.53);
		vec3 c2 = vec3(0.78, 0.70, 0.58);
		vec3 c3 = vec3(0.64, 0.61, 0.58);
		vec3 bc = mix(c1, c2, smoothstep(0.2, 0.6, hv));
		bc = mix(bc, c3, smoothstep(0.78, 1.0, hv) * 0.8);
		bc *= 0.93 + 0.14 * fn(uv, 18.0, fw);
		bc *= 0.9 + 0.1 * fbmf(uv, 1.3, fw);
		col = mix(vec3(0.34, 0.31, 0.29), bc, inside);
		h = inside * 0.7 + 0.3 * fn(uv, 14.0, fw);
		r = 0.85;
	} else if (kind == 3) {
		col = mix(vec3(0.42, 0.29, 0.17), vec3(0.66, 0.49, 0.30), fbmf(uv, 1.6, fw));
		float peb = step(0.93, hash12(floor(uv * 22.0))) * clamp(1.0 - fw * 22.0, 0.0, 1.0);
		col = mix(col, vec3(0.58, 0.53, 0.47), peb * 0.6);
		col *= 0.9 + 0.2 * fn(uv, 26.0, fw);
		h = fbmf(uv, 8.0, fw) + peb * 0.4;
		r = 1.0;
	} else if (kind == 4) {
		float rowh = 0.2;
		float rw = 0.17;
		float rr = uv.y / rowh;
		float ri = floor(rr);
		float rf = fract(rr);
		float cx = (uv.x + mod(ri, 2.0) * 0.5 * rw) / rw;
		float ci = floor(cx);
		float cf = fract(cx);
		float hv = hash12(vec2(ci, ri));
		vec3 c1 = vec3(0.62, 0.23, 0.13);
		vec3 c2 = vec3(0.82, 0.38, 0.20);
		vec3 tc = mix(c1, c2, hv);
		float curve = 0.76 + 0.24 * sin(cf * 3.14159);
		float sh = mix(0.55, 1.0, smoothstep(0.0, 0.4, rf));
		float gw = clamp(fw / rw * 1.6, 0.05, 0.5);
		float gap = smoothstep(0.0, gw, cf) * smoothstep(1.0, 1.0 - gw, cf);
		float moss = smoothstep(0.55, 0.8, fbmf(uv + 2.0, 0.9, fw));
		tc = mix(tc, vec3(0.32, 0.36, 0.21), moss * 0.35);
		tc *= 0.93 + 0.14 * fn(uv, 20.0, fw);
		col = tc * curve * sh * (0.35 + 0.65 * gap);
		h = curve * 0.6 + sh * 0.4;
		r = 0.7;
		if (tint.r != tint.g || tint.g != tint.b) {
			float lum = dot(col, vec3(0.33, 0.45, 0.22));
			col = vec3(lum) * 1.3;
		}
	} else if (kind == 5) {
		col = mix(vec3(0.95, 0.90, 0.78), vec3(0.84, 0.77, 0.64), fbmf(uv, 0.8, fw));
		col *= 0.95 + 0.08 * fn(uv, 18.0, fw);
		float stain = smoothstep(0.55, 0.85, fbmf(uv + 5.0, 0.35, fw));
		col = mix(col, col * vec3(0.78, 0.76, 0.70), stain * 0.5);
		h = fbmf(uv, 12.0, fw) * 0.5;
		r = 0.95;
	} else if (kind == 6) {
		float pw = 0.16;
		float py = uv.y / pw;
		float pid = floor(py);
		float pf = fract(py);
		float hv = hash12(vec2(pid, 3.0));
		float gr = fn(vec2(uv.x * 1.6 + hv * 40.0, uv.y * 30.0), 1.0, fw * 1.0);
		float gr2 = fn(vec2(uv.x * 7.0, uv.y * 90.0), 1.0, fw * 3.0);
		vec3 w1 = vec3(0.42, 0.27, 0.13);
		vec3 w2 = vec3(0.64, 0.44, 0.24);
		col = mix(w1, w2, gr * 0.7 + hv * 0.3);
		col *= 0.88 + 0.22 * gr2;
		float gw = clamp(fw / pw * 1.6, 0.05, 0.5);
		col *= mix(0.5, 1.0, smoothstep(0.0, gw, pf) * smoothstep(1.0, 1.0 - gw, pf));
		h = gr * 0.5 + smoothstep(0.0, gw, pf) * 0.5;
		r = 0.78;
	} else if (kind == 7) {
		float cs = 0.07;
		vec2 c = uv / cs;
		vec2 id = floor(c);
		vec2 f = fract(c);
		float diag = mod(id.x + id.y, 2.0);
		float strip = mix(f.x, f.y, diag);
		vec3 b1 = vec3(0.80, 0.64, 0.40);
		vec3 b2 = vec3(0.68, 0.52, 0.30);
		float aa = clamp(1.0 - fw / cs * 0.9, 0.0, 1.0);
		col = mix(b1, b2, diag) * mix(0.9, 0.78 + 0.3 * strip, aa);
		col *= mix(1.0, 0.9 + 0.2 * hash12(id), aa);
		col *= mix(1.0, mix(0.55, 1.0, smoothstep(0.0, 0.1, min(f.x, f.y))), aa);
		h = (strip * 0.6 + diag * 0.2) * aa;
		r = 0.9;
	} else if (kind == 8) {
		float st = fn(vec2(uv.x * 1.0, uv.y * 0.06), 55.0, fw);
		float st2 = fn(vec2(uv.x * 1.0, uv.y * 0.06), 140.0, fw);
		float g = 0.13 + 0.13 * st + 0.06 * st2;
		col = vec3(g * 1.15, g, g * 0.8);
		h = st * 0.6 + st2 * 0.4;
		r = 1.0;
	} else if (kind == 9) {
		float st = fn(vec2(uv.x * 1.0, uv.y * 0.09), 45.0, fw);
		col = mix(vec3(0.66, 0.52, 0.24), vec3(0.90, 0.78, 0.42), st) * (0.85 + 0.25 * fn(uv, 12.0, fw));
		h = st;
		r = 1.0;
	} else if (kind == 10) {
		vec2 c = uv / 0.38;
		vec2 id = floor(c + vec2(floor(c.y) * 0.5, 0.0));
		float hv = hash12(id);
		vec3 sc = mix(vec3(0.48, 0.47, 0.44), vec3(0.64, 0.62, 0.57), hv);
		vec2 f = fract(c + vec2(floor(c.y) * 0.5, 0.0));
		float wd = clamp(fw / 0.38 * 1.6, 0.07, 0.5);
		float m = smoothstep(0.0, wd, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
		col = mix(vec3(0.28), sc * (0.88 + 0.22 * fbmf(uv, 6.0, fw)), m);
		h = m * 0.7 + fbmf(uv, 9.0, fw) * 0.3;
		r = 0.95;
	} else if (kind == 11) {
		col = mix(vec3(0.30, 0.26, 0.16), vec3(0.42, 0.40, 0.26), fbmf(uv, 3.0, fw));
		h = fbmf(uv, 10.0, fw);
		r = 0.6;
	} else {
		float n = fbmf(uv, 7.0, fw);
		col = vec3(1.0) * (1.0 - grain + 2.0 * grain * n);
		h = n * 0.4;
		bs = (metal > 0.05 || rough < 0.55) ? 0.12 : 0.45;
	}
	col = lin(clamp(col, 0.0, 1.0));
	vec3 vc = COLOR.rgb;
	if (kind == 4 && (tint.r != tint.g || tint.g != tint.b)) {
		ALBEDO = col * lin(tint.rgb) * vc;
	} else {
		ALBEDO = col * tint.rgb * vc;
	}
	ROUGHNESS = r;
	METALLIC = metal;
#ifndef LITE
	vec3 sx = dFdx(VERTEX);
	vec3 sy = dFdy(VERTEX);
	float dbs = dFdx(h);
	float dbt = dFdy(h);
	vec3 r1 = cross(sy, NORMAL);
	vec3 r2 = cross(NORMAL, sx);
	float det = dot(sx, r1);
	vec3 grad = sign(det) * (dbs * r1 + dbt * r2);
	NORMAL = normalize(abs(det) * NORMAL - bs * 0.22 * grad);
#endif
}
"""

const LEAF_SHADER: = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 opos;
varying vec3 wpos;
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}
#ifdef LITE
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
float vnoise(vec2 p) { return texture(noise_tex, p * 0.03125).r; }
#else
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash12(i), hash12(i + vec2(1.0, 0.0)), f.x), mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), f.x), f.y);
}
#endif
void vertex() {
	opos = VERTEX;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float big = vnoise(wpos.xz * 0.9 + wpos.y * 0.7);
	float fine = vnoise(opos.xz * 16.0 + opos.y * 13.0);
	float vein = vnoise(vec2(opos.x * 30.0 + opos.z * 9.0, opos.y * 4.0));
	vec3 c = COLOR.rgb * (0.72 + 0.4 * big) * (0.86 + 0.28 * fine);
	c *= 0.9 + 0.2 * vein;
	c = pow(clamp(c, 0.0, 1.0), vec3(1.05));
	ALBEDO = pow(c, vec3(2.1)) * 0.92;
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	BACKLIGHT = ALBEDO * 0.3;
	RIM = 0.08;
	RIM_TINT = 0.5;
}
"""

static var _surface_shader: Shader = null
static var _leaf_shader: Shader = null
static var _noise_tex: ImageTexture = null


# Mode ringan: noise dibaca dari satu tekstur kecil (1 sampel) alih-alih dihitung puluhan kali per piksel.
static func _lite_code(code: String) -> String:
	if not G.lite:
		return code
	return code.replace("shader_type spatial;", "shader_type spatial;\n#define LITE")


# Noise nilai yang bisa diulang mulus: 128 px, 32 sel kisi (4 px per sel), interpolasi smoothstep.
static func noise_tex() -> ImageTexture:
	if _noise_tex != null:
		return _noise_tex
	var n: = 128
	var cells: = 32
	var rng: = RandomNumberGenerator.new()
	rng.seed = 424242
	var lat: = PackedFloat32Array()
	lat.resize(cells * cells)
	for i in lat.size():
		lat[i] = rng.randf()
	var data: = PackedByteArray()
	data.resize(n * n)
	var step: = float(cells) / float(n)
	for y in n:
		var fy: = float(y) * step
		var iy: = int(fy)
		var ty: = fy - float(iy)
		ty = ty * ty * (3.0 - 2.0 * ty)
		var y0: = (iy % cells) * cells
		var y1: = ((iy + 1) % cells) * cells
		for x in n:
			var fx: = float(x) * step
			var ix: = int(fx)
			var tx: = fx - float(ix)
			tx = tx * tx * (3.0 - 2.0 * tx)
			var x0: = ix % cells
			var x1: = (ix + 1) % cells
			var a: = lerpf(lat[y0 + x0], lat[y0 + x1], tx)
			var b: = lerpf(lat[y1 + x0], lat[y1 + x1], tx)
			data[y * n + x] = int(clampf(lerpf(a, b, ty), 0.0, 1.0) * 255.0)
	var img: = Image.create_from_data(n, n, false, Image.FORMAT_R8, data)
	img.generate_mipmaps()
	_noise_tex = ImageTexture.create_from_image(img)
	return _noise_tex
const KIND_IDS: = {"grass": 0, "asphalt": 1, "tile": 2, "dirt": 3, "roof_tile": 4, "plaster": 5, "wood": 6, "bilik": 7, "ijuk": 8, "straw": 9, "stone": 10, "mud": 11}


static func _surf(kind_id: int, tint: Color, rough: float, metal: float, grain: float = 0.07) -> ShaderMaterial:
	if _surface_shader == null:
		_surface_shader = Shader.new()
		_surface_shader.code = _lite_code(SURFACE_SHADER)
	var m: = ShaderMaterial.new()
	m.shader = _surface_shader
	if G.lite:
		m.set_shader_parameter("noise_tex", noise_tex())
	m.set_shader_parameter("kind", kind_id)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("rough", rough)
	m.set_shader_parameter("metal", metal)
	m.set_shader_parameter("grain", grain)
	return m


static func leaf() -> ShaderMaterial:
	if _cache.has("leaf"):
		return _cache["leaf"]
	if _leaf_shader == null:
		_leaf_shader = Shader.new()
		_leaf_shader.code = _lite_code(LEAF_SHADER)
	var m: = ShaderMaterial.new()
	m.shader = _leaf_shader
	if G.lite:
		m.set_shader_parameter("noise_tex", noise_tex())
	_cache["leaf"] = m
	return m




static func solid(col: Color, rough: float = 0.85, metal: float = 0.0) -> Material:
	var key: = "s%s_%s_%s" % [col.to_html(true), rough, metal]
	if _cache.has(key):
		return _cache[key]
	if col.a >= 0.99:
		var sm: = _surf(99, col, rough, metal, 0.06 if rough > 0.6 else 0.03)
		_cache[key] = sm
		return sm
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cache[key] = m
	return m


static func glow(col: Color, energy: float = 1.5) -> StandardMaterial3D:
	var key: = "g%s_%s" % [col.to_html(true), energy]
	if _cache.has(key):
		return _cache[key]
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	m.vertex_color_use_as_albedo = true
	_cache[key] = m
	return m



static func tex(kind: String, tile_m: float = 4.0, tint: Color = Color.WHITE) -> Material:
	var key: = "t%s_%s_%s" % [kind, tile_m, tint.to_html(true)]
	if _cache.has(key):
		return _cache[key]
	if KIND_IDS.has(kind):
		var sm: = _surf(int(KIND_IDS[kind]), tint, 0.9, 0.0)
		_cache[key] = sm
		return sm
	var m: = StandardMaterial3D.new()
	m.albedo_texture = _texture(kind)
	m.albedo_color = tint
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3.ONE / tile_m
	m.roughness = 0.9
	m.vertex_color_use_as_albedo = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if kind == "tile":
		m.roughness = 0.55
	_cache[key] = m
	return m


static func water() -> StandardMaterial3D:
	if _cache.has("water"):
		return _cache["water"]
	var m: = StandardMaterial3D.new()
	m.albedo_texture = _texture("water")
	m.albedo_color = Color(0.32, 0.6, 0.7, 0.9)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.metallic = 0.15
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE / 6.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cache["water"] = m
	return m


static func _texture(kind: String) -> ImageTexture:
	var key: = "img_" + kind
	if _cache.has(key):
		return _cache[key]
	var n: = 128
	var img: = Image.create(n, n, false, Image.FORMAT_RGB8)
	var noise: = FastNoiseLite.new()
	noise.seed = hash(kind)
	noise.frequency = 0.06
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var fine: = FastNoiseLite.new()
	fine.seed = hash(kind) + 7
	fine.frequency = 0.35
	for y in n:
		for x in n:
			var a: = noise.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			var b: = fine.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			img.set_pixel(x, y, _pixel(kind, x, y, n, a, b))
	img.generate_mipmaps()
	var t: = ImageTexture.create_from_image(img)
	_cache[key] = t
	return t


static func _pixel(kind: String, x: int, y: int, n: int, a: float, b: float) -> Color:
	match kind:
		"grass":
			var c: = Color("3f7f2a").lerp(Color("6bb43c"), a)
			return c.lightened((b - 0.5) * 0.18)
		"asphalt":
			var g: = 0.27 + a * 0.06 + (b - 0.5) * 0.1
			return Color(g, g, g * 1.04)
		"tile":
			var gx: = x % 32
			var gy: = y % 32
			var base: = Color("d9c3a0").lerp(Color("c9b08a"), a)
			if gx < 2 or gy < 2:
				return Color("a58f6d")
			return base.lightened((b - 0.5) * 0.08)
		"dirt":
			return Color("9c6f3e").lerp(Color("c29a62"), a).lightened((b - 0.5) * 0.15)
		"roof_tile":
			var row: = y % 16
			var col: = (x + (8 if (y / 16) % 2 == 1 else 0)) % 16
			var base: = Color("b5472a").lerp(Color("d6633a"), a)
			var shade: = 1.0 - float(row) / 16.0 * 0.35
			if row < 2 or col < 1:
				return Color("7a2a17")
			return base * shade
		"ijuk":
			var g: = 0.12 + a * 0.08 + (b * 0.1) * (1.0 if x % 3 == 0 else 0.3)
			return Color(g * 1.2, g, g * 0.8)
		"straw":
			var s: = 0.5 + (b - 0.5) * 0.5 + (0.1 if x % 4 == 0 else 0.0)
			return Color("c9a652").lerp(Color("e6cf7a"), s).darkened((1.0 - a) * 0.25)
		"bilik":
			var w: = ((x / 8) + (y / 8)) % 2
			var c: = Color("c9a26a") if w == 0 else Color("b48a52")
			if x % 8 == 0 or y % 8 == 0:
				c = Color("8a6a3c")
			return c.lightened((b - 0.5) * 0.12)
		"wood":
			var line: = 1.0 if y % 16 < 1 else 0.0
			var c: = Color("8a5a2f").lerp(Color("a87a44"), a)
			c = c.lightened((b - 0.5) * 0.12)
			return c.darkened(line * 0.4)
		"plaster":
			return Color("eadfc6").lerp(Color("d9cba9"), a).lightened((b - 0.5) * 0.06)
		"plaid":
			var inx: = (x / 16) % 2
			var iny: = (y / 16) % 2
			var c: = Color("2f6b3a")
			if inx == 1 and iny == 1:
				c = Color("1d4a2b")
			elif inx == 1 or iny == 1:
				c = Color("3f8a4c")
			if x % 16 == 0 or y % 16 == 0:
				c = Color("e8e0c0")
			return c.lightened((b - 0.5) * 0.1)
		"plaid_brown":
			var inx2: = (x / 16) % 2
			var iny2: = (y / 16) % 2
			var c2: = Color("6a4a2a")
			if inx2 == 1 and iny2 == 1:
				c2 = Color("3f2a16")
			elif inx2 == 1 or iny2 == 1:
				c2 = Color("8a6a3c")
			if x % 16 == 0 or y % 16 == 0:
				c2 = Color("d8c9a0")
			return c2
		"stripe":
			return Color("f2f2f2") if (x / 16) % 2 == 0 else Color("2b2d33")
		"water":
			var w: = Color("2f7fa8").lerp(Color("5cb6d8"), a)
			if b > 0.78:
				w = w.lightened(0.35)
			return w
		"mud":
			return Color("5e5a3a").lerp(Color("7a7a52"), a).lightened((b - 0.5) * 0.1)
	return Color.MAGENTA
