extends GdUnitTestSuite
## Save/Load file envelope (ADR-0012 points 2 and 5): build, then check, pure byte functions.


func _body() -> Dictionary:
	return {"header": {"game_version": "0.1", "summary": {"day_number": 3, "area_id": "lil_puffin_pond"}},
		"save": {"format": 1, "world": {"day": {"v": 1, "data": {"day_number": 3}}}, "players": {}}}


func test_built_file_reads_back_ok() -> void:
	# Arrange
	var bytes := SaveLoad.build_file_bytes(_body())
	# Act
	var r := SaveLoad.parse_file_bytes(bytes)
	# Assert
	assert_str(String(r["status"])).is_equal("ok")
	assert_int(int(r["body"]["header"]["summary"]["day_number"])).is_equal(3)


func test_flipped_body_byte_is_damaged() -> void:
	var bytes := SaveLoad.build_file_bytes(_body())
	bytes[bytes.size() - 3] = bytes[bytes.size() - 3] ^ 0x01
	assert_str(String(SaveLoad.parse_file_bytes(bytes)["status"])).is_equal("damaged")


func test_truncated_file_is_damaged() -> void:
	var bytes := SaveLoad.build_file_bytes(_body())
	assert_str(String(SaveLoad.parse_file_bytes(bytes.slice(0, bytes.size() - 10))["status"])).is_equal("damaged")


func test_newer_envelope_is_refused_as_newer() -> void:
	var bytes := SaveLoad.build_file_bytes(_body())
	var nl := bytes.find(10)
	var head := bytes.slice(0, nl).get_string_from_utf8().split(" ")
	head[1] = str(SaveLoad.ENVELOPE + 1)
	var out := " ".join(head).to_utf8_buffer()
	out.append_array(bytes.slice(nl))
	assert_str(String(SaveLoad.parse_file_bytes(out)["status"])).is_equal("newer")


func test_newer_registry_format_is_refused_as_newer() -> void:
	var b := _body()
	b["save"]["format"] = SaveLoad.REGISTRY_FORMAT + 1
	assert_str(String(SaveLoad.parse_file_bytes(SaveLoad.build_file_bytes(b))["status"])).is_equal("newer")


func test_garbage_is_damaged() -> void:
	assert_str(String(SaveLoad.parse_file_bytes("hello".to_utf8_buffer())["status"])).is_equal("damaged")


func test_body_is_canonical_sorted_json() -> void:
	# Two dictionaries with the same content in different key order give identical bytes.
	var a := {"header": {"b": 1, "a": 2}, "save": {"format": 1}}
	var b := {"save": {"format": 1}, "header": {"a": 2, "b": 1}}
	assert_bool(SaveLoad.build_file_bytes(a) == SaveLoad.build_file_bytes(b)).is_true()
