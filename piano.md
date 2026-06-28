# Piano — build notes, decisions & open questions

Companion notes for `piano.scad` (parametric piano cabinet with a keyboard cradle,
pull-out legs, and a board that converts to a tabletop). All units mm unless noted.

> This file is the human side of the model: what's decided, what's still open,
> how much material it needs, and the alternatives we've considered but not built.

---

## 1. Concept in one line

A digital-keyboard cabinet shaped like an upright piano. The front board hinges
at the keyboard top; the legs slide out the front on casters so the board can
become a tabletop / desk surface across the legs.

Width layers (left → right):
`shell | leg slot | cradle wall | KEYBOARD | cradle wall | leg slot | shell`

Three transformation states (`transformed_as`):
- **piano** — legs tucked in, front board vertical (closed).
- **in-between** — board rotated about the keyboard-top hinge in place; legs out.
- **table** — legs extended, board laid flat across the legs as a tabletop.

---

## 2. Key parameters (current values)

### Keyboard
| Param | Value | Meaning |
|---|---|---|
| `keyboard_width` | 1300 | clear width the cradle holds |
| `keyboard_depth` | 300 | front-to-back |
| `keyboard_height` | 200 | keyboard unit height |
| `keyboard_top_height` | 730 | playing surface above floor |

### Cabinet / structure
| Param | Value | Meaning |
|---|---|---|
| `material_thickness` | 25 | structural panels (all but ornaments) |
| `box_depth` | 720 | cabinet depth (deep enough to tuck legs) |
| `upper_box_height` | 380 | upper "box on top" body |
| `front_wall_height` | 650 | front board height (grows downward) |
| `front_wall_thick` | 25 | front board / tabletop thickness |

### Cradle (inner keyboard holder)
| Param | Value | Meaning |
|---|---|---|
| `cradle_wall` | 25 | side-wall thickness |
| `cradle_border` | 20 | border behind keyboard (front open) |

### Pull-out legs + casters
| Param | Value | Meaning |
|---|---|---|
| `leg_thick` | 25 | flat leg panel |
| `leg_side_clear` | 2 | clearance per side in slot |
| `leg_inside` | 50 | stays in slot when deployed |
| `leg_wheel_dia` | 56 | caster diameter |
| `leg_wheel_width` | 44 | caster width (wider than slot → grooved walls) |
| `wheel_from_front` | 150 | caster pos from outboard end |
| `groove_margin` | 3 | clearance around wheel in grooves |

### Ornaments (front panel)
| Param | Value | Meaning |
|---|---|---|
| `ornament_thick` | 10 | how far molding stands proud |
| `ornament_count` | 3 | square panels in a row |
| `frame_w` | 50 | surround-frame rail width |
| `orn_gap` | 45 | gap around/between ornaments |
| `orn_border` | 28 | raised border of each square |

### Pedals
3 pedals, box 240 × 100 × 45, setback 140, pedal 120 × 42 × 8 at 8°.

### Derived overall size (with current values)
- `leg_slot_width` = 25 + 2·2 = **29**
- `total_width` = 1300 + 2·(25 + 29 + 25) = **1458**
- `total_depth` = **720**
- `side_height` (= playing height) = **730**
- Top of upper box ≈ 755 + 380 + 25 = **~1160 tall**

---

## 3. Material take-off (computed)

Computed from the current parameter values in `piano.scad`. Each area is the
panel's **footprint** (the broad face that nests on a sheet); thickness is
separate. Grooves and the leg axle holes are subtracted where they matter
(negligible) and otherwise ignored.

### 25 mm panels (plywood / MDF assumed)
| Part | Qty | Each (mm) | Area |
|---|---:|---|---:|
| Shell side panel | 2 | 720 × 730 | 1.05 m² |
| Top lid / music shelf | 1 | 1458 × 420 | 0.61 m² |
| Cradle side wall | 2 | 345 × 730 | 0.50 m² |
| Cradle back panel | 1 | 1300 × 730 | 0.95 m² |
| Keyboard base shelf | 1 | 1300 × 320 | 0.42 m² |
| Pull-out leg | 2 | 455 × 677 | 0.62 m² |
| Upper-box side | 2 | 420 × 380 | 0.32 m² |
| Upper-box top lid | 1 | 1458 × 430 | 0.63 m² |
| Tabletop — full-width section | 1 | 1408 × 405 | 0.57 m² |
| Tabletop — narrow section | 1 | 1300 × 245 | 0.32 m² |
| **25 mm subtotal** | | | **5.98 m²** |

### 10 mm trim + small parts
| Part | Area | Notes |
|---|---:|---|
| Ornament frame + 3 squares | 0.22 m² | 10 mm proud molding |
| Pedal box + support | ~0.12 m² | modeled as solid block (approx box surface) |

**Grand total face area: ≈ 6.3 m²** (5.98 m² @ 25 mm + 0.22 m² @ 10 mm + ~0.12 m² pedal box).

**Sheet estimate (2440 × 1220 = 2.98 m²/sheet):**
- 25 mm board: **5.98 m² net ≈ 2 sheets**, but the cradle back panel and tabletop
  are wide (1300–1458 mm), so order **~7.5 m² (≈ 2.5–3 sheets)** for offcuts and
  the awkward long pieces.
- 10 mm board: **~0.25 m²** for the front frame + ornaments.

> Recompute whenever `keyboard_width`, `box_depth`, `material_thickness`,
> `cradle_border`, or the upper-box / front-board params change.

### Hardware / non-panel
| Item | Qty | Spec | Status |
|---|---|---|---|
| Casters | **2** | Ø56, width 44 | ⬜ source — must be wider than slot by design |
| Hinge (board ↔ keyboard top) | ? | heavy-duty, full-width? | ❓ not modeled yet |
| Leg slide guides / stops | ? | keep legs from over-extending | ❓ |
| Screws / fasteners | — | per joint | ⬜ |
| Glue | — | — | ⬜ |
| Pedals (real, optional) | 0–3 | currently decorative | ❓ |

### Auto-generated 2D cut sheet

A visual cut sheet (every panel drawn to scale with its dimensions, quantity,
notes, and through-cutouts) regenerates straight from the model — no hand-editing:

```sh
python3 parts_sheet.py        # -> parts.html, then: open parts.html
```

How it stays in sync:
- **Single source of truth** is the `parts` list at the bottom of `piano.scad`.
  Each panel's `w / h / thick` references the model variables (`total_depth`,
  `side_height`, `leg_length`, …), so changing geometry updates the sheet too.
- `parts_sheet.py` runs `openscad -D emit_parts=true …`, reads the echoed
  `PART|…` records, and writes a self-contained **HTML + inline SVG** sheet.
  Print it to PDF from the browser for a shop copy.
- The `emit_parts` flag defaults to `false`, so normal rendering is untouched.

Maintaining it:
- Change a dimension → just re-run the script.
- **Add a part** → append one row to `parts`:
  `["name", qty, w, h, thick, "note", "notches"]`.
- **Cutouts** use `"x,y,w,h;…"` in panel-local mm (origin bottom-left) and draw
  as red-dashed holes (currently the leg wheel cut). Non-through grooves/dados
  (the shell + cradle wheel dados) are left as a text note, since they don't
  change the cut outline.

> The sheet shows flat-pack **face outlines** — the honest representation for
> rectangular panels. For true exported geometry per part (DXF/SVG via
> `projection()`, dados included), see the heavier `projection()` route (not built).

---

## 4. Decisions made

- ✅ **Self-contained cradle** — the keyboard holder is its own box (front-flush,
  only keyboard+border deep, closed by a back panel), not the full cabinet depth.
- ✅ **Wheels wider than legs** — one caster per leg, wider than the leg+slot, so
  the neighbouring shell + cradle walls carry grooves the wheel passes through.
- ✅ **Hinge at keyboard top** — board rotates about the X-axis line at
  `(y = upper_box_depth, z = side_height)`.
- ✅ **`transformed_as` enum** replaced the old boolean `piano_mode`; added the
  `in-between` state for rotation testing.
- ✅ **Preview at full opacity** by default (`global_transparency` toggle, ignored
  in F6/STL).
- ✅ **Stepped front board** — full-width top section rests across the legs; narrow
  keyboard-width section lands on the keys (doesn't cover the wooden sides).

---

## 5. Open questions

- ❓ **Does the board clear everything when tilting?** Prior analysis: at **+9°**
  forward tilt the board top is only ~1.1 mm under the lid (too tight) and the
  lower corner hits the cradle back panel. At **−9°** clearance ~5 mm, no
  collision. → Which direction do we actually want, and what's the real target
  angle? `tabletop_angle` is currently 90 (full flat) for visualization.
- ❓ **Kinematics of table mode** — does the board *slide forward* onto the legs,
  or only rotate in place? The full translate+rotate path isn't modeled.
- ❓ **Hinge hardware** — single full-width piano hinge vs. two end hinges? Load?
- ❓ **Leg stability** — `leg_inside = 50` enough overhang to not tip when the
  tabletop is loaded? Need a load/moment check.
- ❓ **Caster sourcing** — does a Ø56 × 44 caster exist off-the-shelf, or do we
  pick a real caster and back-fit the parameters?
- ❓ **Pedals** — decorative only, or wired to the keyboard? Affects pedal box.
- ❓ **Material** — plywood vs MDF vs solid? Weight at this size matters for the
  convertible mechanism.
- ❓ **Non-manifold warning** — earlier compile reported non-manifold geometry.
  Source? Does it block STL export?

---

## 6. TODO

- [ ] Decide tilt direction (+/−) and final `tabletop_angle`; re-check clearances.
- [ ] Lay out parts on sheets → real material count (cut sheet via `parts_sheet.py`).
- [ ] Model the hinge and leg slide stops.
- [ ] Source real casters; reconcile `leg_wheel_*` with the actual part.
- [ ] Add a clearance/collision assertion or visual marker in the model.
- [ ] Resolve the non-manifold warning before any STL export.
- [ ] Leg stability / tip-over check under tabletop load.
- [ ] Decide pedals: decorative vs functional.
- [ ] Cut list with grain direction + joinery notes.

---

## 7. Alternatives considered

| Area | Current | Alternative(s) | Note |
|---|---|---|---|
| Convert motion | rotate about keyboard-top hinge | slide board forward then lower; fold-down on gas struts | translate path unmodeled |
| Legs | flat panel + 1 wide caster each | folding legs; fixed legs + separate stool | wide-caster needs grooved walls |
| Tilt direction | +angle (top forward) | −angle (top back) — better clearance | per −9° analysis |
| Cradle | self-contained box | full-depth shelf inside shell | rejected: heavier, more material |
| Front board width | stepped (full + keyboard width) | single full-width board | stepped avoids covering wood sides |
| Material | 25 mm ply/MDF (assumed) | thinner panels + internal frame | weight vs strength |
| Ornaments | raised molding, 3 squares | flat / printed; CNC relief | cosmetic only |
| Pedals | decorative block | functional sustain pedal | wiring + access |

---

## 8. References

- Model: `piano.scad` (this directory)
- Cut sheet: `parts_sheet.py` → `parts.html` (parts list at the bottom of `piano.scad`)
- Hinge axis: X-parallel at `(y = upper_box_depth, z = side_height = 730)`
- States: `piano` | `in-between` | `table` via `transformed_as`
