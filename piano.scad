// ==========================================
// PARAMETRIC PIANO WITH KEYBOARD CRADLE + PULL-OUT LEGS
//
// Layers across the width (left to right):
//   piano shell | leg slot | cradle wall | KEYBOARD | cradle wall | leg slot | piano shell
//
//   * piano shell    : the outer cabinet (simple side panels)
//   * keyboard cradle: inner box that holds the keyboard; its side walls
//                      top out at the keyboard top (730mm)
//   * pull-out legs  : one per side, flat panels (same shape as the cradle
//                      wall) that slide out the front. Each is raised off the
//                      floor and stands on one caster that is WIDER than the
//                      leg, so the neighbouring walls (cradle + shell) have
//                      grooves for the wheel to pass through as it slides.
//                      A future tabletop will rest across the two legs.
// All dimensions in millimeters (mm).
// ==========================================

// --- Transformation state ---
//   piano      : legs tucked inside the shell, front wall standing vertical (closed)
//   table      : legs extended out front, board laid flat as a tabletop
//   in-between : board rotated about the keyboard-top hinge IN PLACE (not slid
//                forward onto the legs); legs extended
transformed_as = "in-between"; // piano | table | in-between
tabletop_angle = 90;      // in-between: board rotation about the keyboard-top hinge (deg; 0 = upright/piano, 90 = flat like table but NOT moved forward)

is_piano   = (transformed_as == "piano");
is_table   = (transformed_as == "table");
is_between = (transformed_as == "in-between");

// --- Display (preview only; alpha is ignored in F6 render / STL export) ---
global_transparency = 0.3; // alpha applied to every part except the focus part (1 = all opaque)
focus_part = "all";  // stays fully opaque. Options: all, shell, cradle, legs, pedals, upper, front_wall, none
function part_alpha(name) = (focus_part == "all" || name == focus_part) ? 1 : global_transparency;

// --- Keyboard (Casio CDP-S360) ---
keyboard_width      = 1325; // Clear width the cradle holds the keyboard in
keyboard_depth      = 250;  // Keyboard depth
keyboard_height     = 110;  // Height of the keyboard unit
keyboard_top_height = 700;  // Playing-surface height: top of the keyboard above the floor

material_thickness  = 25; // structural panel thickness (all parts except the ornaments)

// Upper-box body height (defined early so the legs' reach can match the tabletop).
upper_box_height    = 380;
tabletop_full_depth = upper_box_height + material_thickness; // full-width tabletop section that rests on the legs
front_wall_thick    = 25; // Front wall / tabletop thickness

// Floor to bottom of keyboard shelf, derived so the keyboard TOP lands at keyboard_top_height.
stand_height        = keyboard_top_height - material_thickness - keyboard_height;

box_depth = 720; // Cabinet depth, front-to-back (deep enough for the legs to fully tuck in)

// --- Keyboard cradle (inner keyboard holder) ---
cradle_wall   = 25; // Cradle side-wall thickness
cradle_border = 20; // Border behind the keyboard inside the holder (front stays flush/open)

// --- Pull-out legs (one per side) — flat panels; a future tabletop rests across them ---
leg_thick        = 25;  // Flat leg panel thickness (matches the cradle wall)
leg_side_clear   = 2;   // Clearance between the leg and each slot wall (snug sliding fit)
leg_inside       = 50;  // How much stays inside the slot when deployed (steadies it)
leg_reach        = tabletop_full_depth; // legs reach exactly to the tabletop's front edge
leg_wheel_dia    = 56;  // Caster diameter (touches the floor)
leg_wheel_width  = 44;  // Caster width — WIDER than the leg+slot, so the walls are grooved
wheel_from_front = 150; // Caster position from the leg's outboard (front) end
groove_margin    = 3;   // Extra clearance around the wheel in the wall grooves

leg_slot_width   = leg_thick + 2 * leg_side_clear; // snug slot around the leg

// --- Total Calculated Dimensions ---
total_width = keyboard_width + 2 * (material_thickness + leg_slot_width + cradle_wall);
total_depth = box_depth;
top_shelf_depth = total_depth - keyboard_depth;

// Keyboard holder (cradle) hugs the keyboard: front-flush, only as deep as the
// keyboard + a border, then closed by a back panel that joins the two side walls.
holder_back  = total_depth - keyboard_depth - cradle_border - material_thickness; // back face (where the back panel sits)
holder_depth = total_depth - holder_back;                                          // = keyboard_depth + border + back panel thickness
side_height = stand_height + keyboard_height + material_thickness; // top of side panels (= keyboard_top_height)
leg_top_z   = side_height - front_wall_thick; // legs shortened by the tabletop thickness, so the tabletop on top tops out at side_height

leg_length = leg_reach + leg_inside;      // sized so the tip reaches leg_reach beyond the front face
// Leg back position (Y) by mode:
//   table      -> extended: leg_inside stays inside, tip reaches leg_reach beyond the front face
//   piano      -> retracted: front edge flush with the front face (legs tucked into the side slots)
//   in-between -> legs stay tucked exactly as in piano mode (only the board rotates)
leg_back_y = (is_piano || is_between)
    ? total_depth - leg_length    // tucked inside the shell
    : total_depth - leg_inside;   // extended (table only)
groove_top = leg_wheel_dia + 6;           // height of the wheel grooves in the walls

// X reference positions
slot_xL   = material_thickness;        // left leg slot start
cradle_xL = slot_xL + leg_slot_width;  // left cradle wall start
kb_xL     = cradle_xL + cradle_wall;   // keyboard left
kb_xR     = kb_xL + keyboard_width;    // keyboard right = right cradle wall start
slot_xR   = kb_xR + cradle_wall;       // right leg slot start

wheel_cx_L = slot_xL + leg_slot_width / 2; // left wheel centre (X)
wheel_cx_R = slot_xR + leg_slot_width / 2; // right wheel centre (X)

// --- Pedal Unit ---
pedal_count     = 3;
pedal_box_width = 240; pedal_box_depth = 100; pedal_box_height = 45;
pedal_setback   = 140; pedal_length = 120; pedal_width = 42; pedal_thickness = 8;
pedal_angle     = 8;   pedal_z = 28;
support_width   = 90;  support_height = 24;

// --- Upper Cabinet (the "box on top") ---  (upper_box_height defined near the top)
upper_box_depth  = top_shelf_depth;
front_wall_height = 650; // Front board height; grows DOWNWARD from the box top (box height unchanged)
upper_base_z     = side_height + material_thickness; // top of the top shelf

// --- Front-panel ornaments + surround frame (stand proud of the front wall) ---
ornament_thick = 10; // how far the ornaments / frame stand proud of the front wall
ornament_count = 3;  // number of square panels in a row
frame_w        = 50; // surround-frame rail width (left / right / bottom — no top)
orn_gap        = 45; // gap around and between the ornaments
orn_border     = 28; // raised-frame border width of each square ornament

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell();
keyboard_cradle();
pull_out_legs();
pedal_unit();
upper_cabinet();
front_ornaments();

// Cutter: a bottom groove channel for the wheel, running the full cabinet depth.
module wheel_groove(x_lo, x_hi) {
    translate([x_lo, -1, -1])
        cube([x_hi - x_lo, total_depth + 2, groove_top + 1]);
}

// ==========================================
// PIANO SHELL (outer cabinet) — side panels grooved for the wheels
// ==========================================
module piano_shell() {
    color("SaddleBrown", part_alpha("shell")) {
        difference() {
            union() {
                translate([0, 0, 0])
                    cube([material_thickness, total_depth, side_height]);
                translate([total_width - material_thickness, 0, 0])
                    cube([material_thickness, total_depth, side_height]);
            }
            // Wheel grooves on the inner-bottom edge of each side panel.
            wheel_groove(wheel_cx_L - leg_wheel_width / 2 - groove_margin, material_thickness);
            wheel_groove(slot_xR + leg_slot_width, wheel_cx_R + leg_wheel_width / 2 + groove_margin);
        }
        // (The keyboard back wall now lives in keyboard_cradle(), joining the
        // two cradle side walls so it stops at the keyboard holder, not the
        // cabinet back. The leg slots stay open at the back for retraction.)
        // Top lid / music shelf
        translate([0, 0, side_height])
            cube([total_width, top_shelf_depth, material_thickness]);
    }
}

// ==========================================
// KEYBOARD CRADLE (inner holder) — walls grooved for the wheels
// ==========================================
module keyboard_cradle() {
    color("Sienna", part_alpha("cradle")) {
        difference() {
            union() {
                // Side walls — just the fit: only as deep as the keyboard + border
                // (+ back panel), flush to the front face.
                translate([cradle_xL, holder_back, 0])
                    cube([cradle_wall, holder_depth, side_height]);
                translate([kb_xR, holder_back, 0])
                    cube([cradle_wall, holder_depth, side_height]);
            }
            // Wheel grooves on the slot-facing bottom edge of each cradle wall.
            wheel_groove(cradle_xL, wheel_cx_L + leg_wheel_width / 2 + groove_margin);
            wheel_groove(wheel_cx_R - leg_wheel_width / 2 - groove_margin, slot_xR);
        }
        // Back panel — joins the two side walls and closes the holder at the back,
        // so the cradle stops right behind the keyboard + border.
        translate([kb_xL, holder_back, 0])
            cube([keyboard_width, material_thickness, side_height]);
        // Base shelf the keyboard sits on (fits the holder cavity)
        translate([kb_xL, holder_back + material_thickness, stand_height])
            cube([keyboard_width, holder_depth - material_thickness, material_thickness]);
    }

    // Keyboard placeholder, resting on the cradle base, flush to the front.
    %translate([kb_xL, total_depth - keyboard_depth, stand_height + material_thickness])
        color("DimGray", 0.5)
        cube([keyboard_width, keyboard_depth, keyboard_height]);
}

// ==========================================
// PULL-OUT LEGS — one per side, flat panels that slide out the front
// ==========================================
module pull_out_legs() {
    side_leg(slot_xL);
    side_leg(slot_xR);
}

module side_leg(slot_x) {
    floor_gap = leg_wheel_dia / 2;                  // panel bottom z = caster centre height
    lx        = slot_x + leg_side_clear;            // leg centred in the snug slot
    ly        = leg_back_y;                          // panel back position (Y) when extended
    wheel_cx  = slot_x + leg_slot_width / 2;        // caster centre (X)
    wheel_y   = ly + leg_length - wheel_from_front; // caster near the outboard end
    hole_top  = leg_wheel_dia + 6;                  // top of the wheel hole in the leg

    // Flat leg panel (same shape as the cradle wall, raised off the floor),
    // with a hole through it where the wheel's axle/body passes.
    color("Peru", part_alpha("legs"))
    difference() {
        translate([lx, ly, floor_gap])
            cube([leg_thick, leg_length, leg_top_z - floor_gap]);
        translate([lx - 1, wheel_y - (leg_wheel_dia + 10) / 2, floor_gap - 2])
            cube([leg_thick + 2, leg_wheel_dia + 10, hole_top - (floor_gap - 2)]);
    }

    // Single caster — wider than the leg — touching the floor; its sides run
    // in the grooves cut into the cradle wall and the shell panel.
    translate([wheel_cx, wheel_y, leg_wheel_dia / 2])
        rotate([0, 90, 0])
            color("DimGray", part_alpha("legs"))
                cylinder(h = leg_wheel_width, r = leg_wheel_dia / 2, center = true, $fn = 32);
}

// ==========================================
// PEDAL UNIT
// ==========================================
module pedal_unit() {
    box_x     = (total_width - pedal_box_width) / 2;
    box_y     = total_depth - pedal_box_depth - pedal_setback;
    box_front = box_y + pedal_box_depth;

    color("SaddleBrown", part_alpha("pedals")) {
        translate([box_x, box_y, 0])
            cube([pedal_box_width, pedal_box_depth, pedal_box_height]);
        translate([(total_width - support_width) / 2, 0, 0])
            cube([support_width, box_y, support_height]);
    }

    spacing = pedal_box_width / pedal_count;
    for (i = [0 : pedal_count - 1]) {
        px = box_x + spacing * (i + 0.5) - pedal_width / 2;
        translate([px, box_front, pedal_z])
            rotate([-pedal_angle, 0, 0])
                color("Silver", part_alpha("pedals"))
                    cube([pedal_width, pedal_length, pedal_thickness]);
    }
}

// ==========================================
// TABLETOP TILT — hinge where the board meets the keyboard top
// X-parallel axis at (y = upper_box_depth, z = side_height).
// Only the in-between state tilts; piano keeps the board vertical (angle 0).
// +tabletop_angle tips the board's TOP toward the front (toward table mode).
// ==========================================
module tabletop_tilt() {
    a = is_between ? -tabletop_angle : 0; // -ve so +angle = top forward (+Y)
    translate([0, upper_box_depth, side_height])
        rotate([a, 0, 0])
            translate([0, -upper_box_depth, -side_height])
                children();
}

// ==========================================
// UPPER CABINET ("the box on top")
// ==========================================
module upper_cabinet() {
    // Sides + top lid (ghosted with the rest of the cabinet).
    color("SaddleBrown", part_alpha("upper")) {
        translate([0, 0, upper_base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);
        translate([total_width - material_thickness, 0, upper_base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);
        // Top lid — extended forward to match the ornaments' front face.
        translate([0, 0, upper_base_z + upper_box_height])
            cube([total_width, upper_box_depth + ornament_thick, material_thickness]);
    }
    // Front board / tabletop (the part we're working on). Stepped in width:
    //   * full-width section  -> spans the whole interior, rests across the legs
    //   * narrow section      -> keyboard width only, lands straight on the keys
    //     (excludes shell + leg + cradle, so it doesn't cover the wooden sides)
    full_part_depth   = tabletop_full_depth; // rests on the legs (= leg reach)
    narrow_part_depth = front_wall_height - full_part_depth;             // covers the keys

    color("SaddleBrown", part_alpha("front_wall")) {
        if (is_table) {
            // Table: laid flat on top of the extended legs / keys (z = keys top).
            // Narrow section sits on the keys; full-width section rests across the legs.
            translate([kb_xL, total_depth - narrow_part_depth, leg_top_z])
                cube([keyboard_width, narrow_part_depth, front_wall_thick]);
            translate([material_thickness, total_depth, leg_top_z])
                cube([total_width - 2 * material_thickness, full_part_depth, front_wall_thick]);
        } else {
            // Piano (vertical) or in-between (vertical board tilted about the
            // keyboard-top hinge): full-width on top, narrow below over the keys.
            fw_y = upper_box_depth - front_wall_thick;
            tabletop_tilt() {
                translate([material_thickness, fw_y, side_height])
                    cube([total_width - 2 * material_thickness, front_wall_thick, full_part_depth]);
                translate([kb_xL, fw_y, side_height - narrow_part_depth])
                    cube([keyboard_width, front_wall_thick, narrow_part_depth]);
            }
        }
    }
}

// ==========================================
// FRONT-PANEL ORNAMENTS + SURROUND FRAME
// Raised square frames (molding) on the upper-box front, with a surround
// frame on the left/right/bottom. Drawn when the board stands up (piano) or is
// tilting (in-between), where they ride along with the front wall.
// ==========================================
module front_ornaments() {
    if (is_piano || is_between) {
        face_y = upper_box_depth;                  // front wall's front face
        pz0 = side_height;                         // bottom of the upper front panel
        pz1 = side_height + tabletop_full_depth;   // top (box top)
        px0 = material_thickness;
        px1 = total_width - material_thickness;
        pw  = px1 - px0;

        // each square ornament's footprint
        inner_x0 = px0 + frame_w + orn_gap;
        inner_x1 = px1 - frame_w - orn_gap;
        orn_w    = (inner_x1 - inner_x0 - (ornament_count - 1) * orn_gap) / ornament_count;
        orn_h    = (pz1 - pz0 - frame_w) - 2 * orn_gap;
        orn_z0   = pz0 + frame_w + orn_gap;

        tabletop_tilt()
        color("SaddleBrown", part_alpha("front_wall")) {
            // Surround frame: left, right, bottom rails (no top).
            translate([px0, face_y, pz0]) cube([pw, ornament_thick, frame_w]);              // bottom
            translate([px0, face_y, pz0]) cube([frame_w, ornament_thick, pz1 - pz0]);       // left
            translate([px1 - frame_w, face_y, pz0]) cube([frame_w, ornament_thick, pz1 - pz0]); // right

            // Square ornaments — a raised border around a recessed centre.
            for (i = [0 : ornament_count - 1]) {
                ox = inner_x0 + i * (orn_w + orn_gap);
                translate([ox, face_y, orn_z0]) cube([orn_w, ornament_thick, orn_border]);              // bottom
                translate([ox, face_y, orn_z0 + orn_h - orn_border]) cube([orn_w, ornament_thick, orn_border]); // top
                translate([ox, face_y, orn_z0]) cube([orn_border, ornament_thick, orn_h]);              // left
                translate([ox + orn_w - orn_border, face_y, orn_z0]) cube([orn_border, ornament_thick, orn_h]); // right
            }
        }
    }
}

// ==========================================
// PARTS SCHEDULE (2D cut-sheet data)  — single source of truth for parts_sheet.py
// Run:  openscad -D emit_parts=true -o parts.echo piano.scad   (parts_sheet.py does this)
// Each dimension references the model variables above, so the cut sheet stays
// in sync automatically. To add a part, append one row to `parts`.
//
// Record per panel (pipe-delimited):
//   PART|name|qty|w|h|thick|notes|notches
//     w,h,thick : flat-panel face dimensions as cut (mm)
//     notches   : through-cutouts, "x,y,w,h;..." in panel-local mm
//                 (origin bottom-left of the face). Empty if none.
//   Grooves/dados that don't pass through the panel are left as a text note,
//   not a notch, since they don't change the cut outline.
// ==========================================
emit_parts = false;

// Leg wheel through-cutout, in the leg-panel face (length x height), origin bottom-left.
leg_notch = str(leg_length - wheel_from_front - (leg_wheel_dia + 10) / 2, ",",
                0, ",",
                leg_wheel_dia + 10, ",",
                (leg_wheel_dia + 6) - (leg_wheel_dia / 2));

parts = [
    //  name                          qty  w                                     h                                        thick               notes                          notches
    ["Shell side panel",               2,  total_depth,                          side_height,                             material_thickness, "bottom dado for wheel",        ""],
    ["Top lid / music shelf",          1,  total_width,                          top_shelf_depth,                         material_thickness, "horizontal",                   ""],
    ["Cradle side wall",               2,  holder_depth,                         side_height,                             cradle_wall,        "bottom dado for wheel",        ""],
    ["Cradle back panel",              1,  keyboard_width,                       side_height,                             material_thickness, "",                             ""],
    ["Cradle base shelf",              1,  keyboard_width,                       holder_depth - material_thickness,       material_thickness, "horizontal",                   ""],
    ["Leg panel",                      2,  leg_length,                           leg_top_z - leg_wheel_dia / 2,           leg_thick,          "raised off floor; wheel cut",  leg_notch],
    ["Upper cabinet side",             2,  upper_box_depth,                      upper_box_height,                        material_thickness, "",                             ""],
    ["Upper cabinet top lid",          1,  total_width,                          upper_box_depth + ornament_thick,        material_thickness, "horizontal",                   ""],
    ["Tabletop full-width section",    1,  total_width - 2 * material_thickness,  tabletop_full_depth,                     front_wall_thick,   "rests across the legs",        ""],
    ["Tabletop narrow section",        1,  keyboard_width,                       front_wall_height - tabletop_full_depth, front_wall_thick,   "lands over the keys",          ""],
    ["Pedal box (solid block)",        1,  pedal_box_width,                      pedal_box_depth,                         pedal_box_height,   "block; thick = height",        ""],
];

if (emit_parts)
    for (i = [0 : len(parts) - 1])
        echo(str("PART|", parts[i][0], "|", parts[i][1], "|", parts[i][2], "|",
                 parts[i][3], "|", parts[i][4], "|", parts[i][5], "|", parts[i][6]));
