extends RefCounted
## Token Diamond (dibeli di luar permainan). Format: DJK-<paket 3 digit>-<seri 4 karakter>-<cek 4 heks>
## Contoh: DJK-010-7QK4-3FA9 untuk paket 10 Diamond.
## Cek = 4 karakter pertama SHA-256 dari "SALT|paket|seri" (huruf besar). Satu token hanya bisa dipakai satu kali
## per perangkat/browser; token terpakai disimpan di user://djk_tokens.json (tidak ikut terhapus saat slot dihapus).
## Pembuat token: lihat file catatan token terpisah (di luar proyek game).

const SALT: String = "DJK-PakGuruAI-Diamond-2026-v1"
const PATH: String = "user://djk_tokens.json"
const ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


static func _check(amount: int, serial: String) -> String:
	return ("%s|%d|%s" % [SALT, amount, serial]).sha256_text().substr(0, 4).to_upper()


static func normalize(code: String) -> String:
	var out: String = ""
	for ch in code.to_upper():
		var c: int = String(ch).unicode_at(0)
		if (c >= 48 and c <= 57) or (c >= 65 and c <= 90):
			out += String(ch)
	return out


# Mengembalikan {"ok": bool, "amount": int, "msg": String, "key": String}
static func inspect(code: String) -> Dictionary:
	var n: String = normalize(code)
	if n.length() != 14 or not n.begins_with("DJK"):
		return {"ok": false, "amount": 0, "msg": "Format token salah. Contoh: DJK-010-ABCD-1234", "key": n}
	var amt_s: String = n.substr(3, 3)
	if not amt_s.is_valid_int():
		return {"ok": false, "amount": 0, "msg": "Format token salah.", "key": n}
	var amount: int = int(amt_s)
	var serial: String = n.substr(6, 4)
	var chk: String = n.substr(10, 4)
	if chk != _check(amount, serial):
		return {"ok": false, "amount": 0, "msg": "Token tidak valid. Periksa lagi penulisannya.", "key": n}
	return {"ok": true, "amount": amount, "msg": "", "key": n}


static func _load_used() -> Array:
	if not FileAccess.file_exists(PATH):
		return []
	var f: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return []
	var p: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(p) == TYPE_ARRAY:
		return p
	return []


static func is_used(key: String) -> bool:
	return _load_used().has(key)


static func _mark_used(key: String) -> void:
	var u: Array = _load_used()
	u.append(key)
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(u))
		f.close()


# expected = jumlah Diamond paket yang dipilih (0 = bebas).
static func redeem(code: String, expected: int) -> Dictionary:
	var r: Dictionary = inspect(code)
	if not bool(r["ok"]):
		return r
	var amount: int = int(r["amount"])
	if not [1, 10, 25, 50, 100, 500].has(amount):
		return {"ok": false, "amount": 0, "msg": "Paket token tidak dikenal.", "key": r["key"]}
	if expected > 0 and amount != expected:
		return {"ok": false, "amount": 0, "msg": "Token ini untuk paket %d Diamond, bukan %d." % [amount, expected], "key": r["key"]}
	if is_used(String(r["key"])):
		return {"ok": false, "amount": 0, "msg": "Token ini sudah pernah dipakai.", "key": r["key"]}
	_mark_used(String(r["key"]))
	G.diamonds += amount
	G.sfx("levelup")
	G.mark()
	return {"ok": true, "amount": amount, "msg": "Berhasil! +%d Diamond" % amount, "key": r["key"]}
