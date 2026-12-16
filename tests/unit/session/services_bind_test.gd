extends GdUnitTestSuite
## Story SC-008: the Services bundle and bind (ADR-0002 Decision 2, ADR-0007 Decision 4).
## A fixture scene root binds while it is not in the tree and hands each child only the
## references that child uses.


## A child that uses only the session.
class SessionProp extends Node3D:
	var session: Session
	var in_tree_at_bind: bool = true

	func bind_session(p_session: Session) -> void:
		session = p_session
		in_tree_at_bind = is_inside_tree()


## A child that uses only the event hub.
class EventsProp extends Node3D:
	var events: EventHub
	var in_tree_at_bind: bool = true

	func bind_events(p_events: EventHub) -> void:
		events = p_events
		in_tree_at_bind = is_inside_tree()


## A fixture scene root: holds the bundle, hands each child its own references.
class FixtureRoot extends Node3D:
	var services: Services
	var in_tree_at_bind: bool = true
	var session_prop := SessionProp.new()
	var events_prop := EventsProp.new()

	func _init() -> void:
		add_child(session_prop)
		add_child(events_prop)

	func bind(p_services: Services) -> void:
		services = p_services
		in_tree_at_bind = is_inside_tree()
		session_prop.bind_session(p_services.session)
		events_prop.bind_events(p_services.events)


func _bundle() -> Services:
	var s := Services.new()
	s.session = auto_free(Session.new())
	s.events = auto_free(EventHub.new())
	return s


func _field_class(field: String) -> String:
	for p: Dictionary in Services.new().get_property_list():
		if p["name"] == field:
			return p["class_name"]
	return ""


func test_services_is_a_refcounted_bundle_not_a_node() -> void:
	var s := Services.new()
	assert_bool(s is RefCounted).is_true()
	assert_bool((s as Object) is Node).is_false()


func test_every_field_is_typed_to_its_module() -> void:
	assert_str(_field_class("session")).is_equal("Session")
	assert_str(_field_class("events")).is_equal("EventHub")
	assert_str(_field_class("day")).is_equal("DayNightSleep")
	assert_str(_field_class("interaction")).is_equal("Interaction")
	assert_str(_field_class("frame")).is_equal("RetroFrame")


func test_fixture_root_binds_before_it_enters_the_tree() -> void:
	var root: FixtureRoot = auto_free(FixtureRoot.new())
	var s := _bundle()
	root.bind(s)
	assert_bool(root.in_tree_at_bind).is_false()
	assert_bool(root.session_prop.in_tree_at_bind).is_false()
	assert_bool(root.events_prop.in_tree_at_bind).is_false()
	assert_object(root.services).is_same(s)


func test_each_child_gets_only_the_references_it_uses() -> void:
	var root: FixtureRoot = auto_free(FixtureRoot.new())
	var s := _bundle()
	root.bind(s)
	assert_object(root.session_prop.session).is_same(s.session)
	assert_object(root.events_prop.events).is_same(s.events)
	assert_bool("events" in root.session_prop).is_false()
	assert_bool("session" in root.events_prop).is_false()
	assert_bool("services" in root.session_prop).is_false()
	assert_bool("services" in root.events_prop).is_false()


func test_bound_root_enters_the_tree_without_error() -> void:
	var root: FixtureRoot = auto_free(FixtureRoot.new())
	root.bind(_bundle())
	add_child(root)
	assert_bool(root.is_inside_tree()).is_true()
	assert_object(root.session_prop.session).is_not_null()
