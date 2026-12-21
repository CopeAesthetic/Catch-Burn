extends GdUnitTestSuite
## Main Menu & Intro Formulas 1 and 2 at the GDD's defaults.

const K := {"card_base_s": 1.5, "read_s_per_word": 0.35, "card_min_s": 3.0, "card_max_s": 8.0, "card_cut_s": 0.25}


func test_card_time_fourteen_words_is_6_4_s() -> void:
	assert_float(MainMenu.card_seconds(14, K)).is_equal_approx(6.4, 0.0001)


func test_card_time_zero_words_clamps_to_minimum() -> void:
	assert_float(MainMenu.card_seconds(0, K)).is_equal_approx(3.0, 0.0001)


func test_card_time_long_caption_clamps_to_maximum() -> void:
	assert_float(MainMenu.card_seconds(40, K)).is_equal_approx(8.0, 0.0001)


func test_intro_length_gdd_example_is_43_5_s() -> void:
	var cards: Array = []
	for w in [12, 14, 10, 15, 12, 14, 13]:
		cards.append({"words": w})
	assert_float(MainMenu.intro_seconds(cards, K)).is_equal_approx(43.5, 0.0001)


func test_intro_file_with_two_cards_is_refused() -> void:
	var report := DataReport.new()
	MainMenu.check({"cards": [{"picture": "a", "caption": "x", "words": 1}, {"picture": "b", "caption": "y", "words": 1}]}, report)
	assert_bool(report.ok()).is_false()


func test_shipped_intro_file_passes_the_check() -> void:
	var report := DataReport.new()
	var d := DataReader.read("res://data/content/intro.json", report)
	MainMenu.check(d, report)
	assert_bool(report.ok()).is_true()
