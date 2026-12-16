# Sprint 1 — 2026-12-17 to 2026-12-30

> Milestone: Alpha — Full North East (`production/milestones/alpha.md`, Phase 1)
> PR-SPRINT: skipped — Lean mode.
> QA plan: `production/qa/qa-plan-sprint-001-2026-12-16.md`

## Sprint Goal
Lay the foundation the whole alpha sits on: Session & Composition and the Event Hub,
taken from pre-alpha code to Done stories with passing gdUnit4 tests, under ADR-0002 and ADR-0003.

## Goal Prerequisites
| Needed to show the goal | Status |
|-------------------------|--------|
| gdUnit4 test framework | exists (`addons/gdUnit4`, 26/26 passing) |
| `run/main_scene` → `res://src/main/main.tscn` (Integration stories) | exists |

## Capacity
- Total days: 10 (two working weeks; spans the holidays, so shorten it if availability drops)
- Buffer (20%): 2 days reserved for unplanned work
- Available: 8 days
- Estimate scale (no velocity yet): S = 0.5 d, M = 1 d, L = 2 d

## Tasks

### Must Have (Critical Path)
| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| SC-001 | Session players, stream seeds and FNV-1a derivation | gameplay-programmer | 1 | — | `session-composition/story-001` |
| SC-004 | GameCommand and the request seam | gameplay-programmer | 1 | SC-001 | `session-composition/story-004` |
| SC-005 | Main composition root, zero autoloads, ordered build | engine-programmer | 1 | SC-001 | `session-composition/story-005` |
| SC-008 | Services bundle and the bind() entry point | gameplay-programmer | 0.5 | SC-001 | `session-composition/story-008` |
| EH-001 | Dispatch verification probes (ADR-0003 items 1–5) | engine-programmer | 1 | — | `event-hub/story-001` |
| EH-002 | CatchResult plain-value record and dict round trip | gameplay-programmer | 0.5 | — | `event-hub/story-002` |
| EH-003 | EventHub signals and announce_* wrappers | gameplay-programmer | 1 | EH-001, EH-002 | `event-hub/story-003` |

### Should Have
| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| EH-006 | Main builds EventHub at step 2 and injects it | engine-programmer | 0.5 | EH-003, SC-005, SC-008 | `event-hub/story-006` |
| SC-003 | Game time and named time stops | gameplay-programmer | 0.5 | SC-001 | `session-composition/story-003` |

### Nice to Have
| ID | Task | Agent/Owner | Est. Days | Dependencies | Acceptance Criteria |
|----|------|-------------|-----------|-------------|-------------------|
| SC-007 | Main.shutdown and reverse-order teardown | engine-programmer | 1 | SC-005 | `session-composition/story-007` |

Planned total: 8 days. Next in line for Sprint 2: SC-002, SC-006, EH-004, EH-005.

## Parallel track (not stories, so not in the sprint's scope)
Phase 1 work the milestone schedules alongside this sprint. None is a story yet:
- **GodotSteam transport spike** (ADR-0015 NOT SOURCEABLE items, Godot 4.7.2). Needs a spike story first, then a go/no-go review.
- **Five missing GDDs**: Flip Phone & FishMail, Home & Dock Menus, Pond & Area Travel, Shop (Jane), Lost Legends (`/design-system` or `/quick-design`).
- **One batched owner-question session**: Windows PC (ADR-0001 1b, 2), Mac signing, Steam app ID, the 10 Blocked stories, Gear OQ2, Day/Night OQ13, the ADR-0005 amendment.
- **`/architecture-review` of ADR-0009..0015**, plus registering ADR-0001's 9 TRs. The milestone needs both before any story can be marked Done.

## Carryover from Previous Sprint
| Task | Reason | New Estimate |
|------|--------|-------------|
| — | First sprint | — |

## Risks
| Risk | Probability | Impact | Mitigation |
|------|------------|--------|------------|
| Pre-alpha code was written before the stories; closing them surfaces rework | Medium | Medium | `/story-readiness` and `/code-review` per story before Done |
| ADR-0009..0015 review is owed, and the milestone gates "Done" on it | High | Medium | Run `/architecture-review` in week 1 |
| Holiday availability shrinks capacity | Medium | Medium | Move Nice/Should Have stories to Sprint 2 first |
| Estimates are unanchored (no velocity) | High | Low | Record actuals; Sprint 2 uses them |

## Dependencies on External Factors
- None for these stories. The parallel track depends on owner decisions (see above).

## Definition of Done for this Sprint
- [ ] All Must Have tasks completed
- [ ] All tasks pass acceptance criteria
- [ ] QA plan exists (`production/qa/qa-plan-sprint-001-[date].md`, from `/qa-plan sprint`)
- [ ] All Logic/Integration stories have passing unit/integration tests
- [ ] Smoke check passed (`/smoke-check sprint`)
- [ ] QA sign-off report: APPROVED or APPROVED WITH CONDITIONS (`/team-qa sprint`)
- [ ] No S1 or S2 bugs in delivered features
- [ ] Design documents updated for any deviations
- [ ] Code reviewed and merged
