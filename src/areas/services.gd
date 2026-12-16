class_name Services
extends RefCounted
## What a scene root receives in [code]bind(services: Services)[/code] (ADR-0002 Decision 2,
## ADR-0007 Decision 4).
##
## The rule: a scene Scene Flow instantiates (a pond, the shack) gets its dependencies only
## through its root's [code]bind[/code], the one entry point. The root holds this bundle and
## hands each child only the references that child uses; no scene object finds a module
## through a group, [code]get_node[/code] or [code]/root[/code]. Scene Flow calls
## [code]bind[/code] before [code]add_child[/code], so [code]bind[/code] reads only references
## and ids, never a global transform or the world; positions and area queries run after the
## scene enters the tree. A module that adds a field adds it here, typed, in the same change
## that introduces the module.

## Players, game time and the command seam (ADR-0002).
var session: Session
## The typed signal hub (ADR-0003).
var events: EventHub
## The clock, for scene props such as lamps (ADR-0007 Decision 4).
var day: DayNightSleep
## The retro frame's material factories (pre-alpha addition: the pond paints its land and
## water in bind; not in ADR-0007's MVP list, owed an ADR-0007 amendment).
var frame: RetroFrame
## Where an area registers its interactables in bind (ADR-0006, ADR-0007).
var interaction: Interaction
