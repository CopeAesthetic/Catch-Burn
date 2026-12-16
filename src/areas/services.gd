class_name Services
extends RefCounted
## What a scene root receives in bind() (ADR-0002 D2, ADR-0007).

var session: Session
var events: EventHub
var day: DayNightSleep
var frame: RetroFrame
var interaction: Interaction
