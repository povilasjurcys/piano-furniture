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
transformed_as = "piano"; // piano | table | in-between
tabletop_angle = 90;      // in-between: board rotation about the keyboard-top hinge (deg; 0 = upright/piano, 90 = flat like table but NOT moved forward)

is_piano   = (transformed_as == "piano");
is_table   = (transformed_as == "table");
is_between = (transformed_as == "in-between");

// --- Display (preview only; alpha is ignored in F6 render / STL export) ---
global_transparency = 0.3; // alpha applied to every part except the focus part (1 = all opaque)
focus_part = "all";  // stays fully opaque. Options: all, shell, tabletop, pedals, none
                     //   tabletop = front board + keyboard holder (the whole "T" piece)
function part_alpha(name) = (focus_part == "all" || name == focus_part) ? 1 : global_transparency;

// --- Keyboard (Casio CDP-S360) ---
keyboard_width      = 1325; // Clear width the cradle holds the keyboard in
keyboard_depth      = 250;  // Keyboard depth
keyboard_height     = 110;  // Height of the keyboard unit
keyboard_top_height = 730;  // Playing-surface height: top of the keyboard above the floor

material_thickness  = 25; // structural panel thickness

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
// Width:  shell | gap | KEYBOARD | gap | shell
// (the side gaps leave room for the table support rails beside the keyboard).
kb_side_gap = 30;
total_width = keyboard_width + 2 * (material_thickness + kb_side_gap);
// Depth:  the keyboard protrudes in FRONT of the upper box; the upper box's
// front wall is the tabletop board.
upper_box_depth = 470;                              // depth of the "box on top" (back portion)
total_depth     = keyboard_depth + upper_box_depth; // upper box + keyboard area
top_shelf_depth = upper_box_depth;                  // (kept for legacy refs)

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

// X reference positions (new layout)
kb_xL = material_thickness + kb_side_gap;    // keyboard left
kb_xR = kb_xL + keyboard_width;             // keyboard right

// Legacy X refs (only used by the no-longer-drawn cabinet/leg modules)
slot_xL    = material_thickness;
cradle_xL  = slot_xL + leg_slot_width;
slot_xR    = kb_xR + cradle_wall;
wheel_cx_L = slot_xL + leg_slot_width / 2;
wheel_cx_R = slot_xR + leg_slot_width / 2;

// --- Pedal Unit ---
pedal_count     = 3;
pedal_box_width = 240; pedal_box_depth = 100; pedal_box_height = 45;
pedal_setback   = 140; pedal_length = 120; pedal_width = 42; pedal_thickness = 8;
pedal_angle     = 8;   pedal_z = 28;
support_width   = 90;  support_height = 24;

// --- Upper box ("box on top") + overall heights ---
// (upper_box_height defined near the top; upper_box_depth with the dims block)
upper_box_top    = side_height + upper_box_height;     // top of the upper box (under the lid)
piano_height     = upper_box_top + material_thickness; // highest point of the piano (lid top)
back_wall_height = upper_box_top;                       // back wall stops just under the lid
front_wall_height = 650; // (legacy) old front-board height
upper_base_z     = side_height + material_thickness;   // (legacy)

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell_outer();       // external piano cabinet (shell)
flip_table_assembly();     // tabletop board + keyboard holder + keyboard
pedal_unit();              // left floating for now — to be re-homed later

// --- Legacy modules below are no longer drawn (kept for reference) ---
// piano_shell();
// keyboard_cradle();
// pull_out_legs();
// upper_cabinet();

// ==========================================
// EXTERNAL PIANO SHELL (the cabinet you see)
//   * two "b"-profile side panels:
//       - foot (bottom): full depth, floor up to the keyboard top
//       - stem (top):    back portion only (behind the tabletop board) = upper box
//   * back wall: full width, floor up to just under the lid
//   * top lid:   caps the upper box
//   * rear support ledge: the deployed (table-mode) tabletop slides back and
//     rests on it, level with the shell-side tops
// ==========================================
module piano_shell_outer() {
    color("SaddleBrown", part_alpha("shell"))
    difference() {
        union() {
            // --- "b"-profile side panels (left + right) ---
            for (x = [0, total_width - material_thickness]) {
                // foot: floor -> keyboard top, extended forward to support the flat table
                translate([x, 0, 0])
                    cube([material_thickness, foot_front, side_height]);
                // stem (upper box): back portion behind the tabletop board
                translate([x, 0, side_height])
                    cube([material_thickness, upper_box_depth - front_wall_thick, upper_box_height]);
            }
            // --- Back wall (full width): floor -> under the lid ---
            translate([0, 0, 0])
                cube([total_width, material_thickness, back_wall_height]);
            // --- Top lid: caps the upper box footprint ---
            translate([0, 0, upper_box_top])
                cube([total_width, upper_box_depth, material_thickness]);
            // --- Fixed upper front panel: fills above the capped tabletop board ---
            translate([material_thickness, tabletop_y0, tabletop_top])
                cube([total_width - 2 * material_thickness, front_wall_thick, upper_box_top - tabletop_top]);
            // --- Rear support ledge (top at the flat-tabletop underside) ---
            translate([material_thickness, material_thickness, table_underside_z - material_thickness])
                cube([total_width - 2 * material_thickness, support_board_depth, material_thickness]);
            // --- Side support rails (in the gaps, ahead of the upright board) ---
            for (x = [material_thickness, total_width - material_thickness - kb_side_gap])
                translate([x, tabletop_front_face, table_underside_z - material_thickness])
                    cube([kb_side_gap, foot_front - tabletop_front_face, material_thickness]);
        }
        // --- Pivot-and-slide slots through each side panel ---
        for (x = [-1, total_width - material_thickness - 1])
            translate([x, tee_pivot_y - back_clearance - pin_dia/2, tee_pivot_z - (pin_dia + 4)/2])
                cube([material_thickness + 2, back_clearance + pin_dia, pin_dia + 4]);
    }
}

// ==========================================
// "T" PIECE (rotated 90°) — tabletop board + keyboard holder  (work in progress)
//   * tabletop board = vertical FRONT board, full height: its upper part is the
//     upper box's front wall, its lower part the wall behind the pedals
//   * keyboard holder = horizontal shelf jutting FORWARD from the board at
//     playing height; the keyboard rests on it, in front of the board
// In depth cross-section this is a 90°-rotated capital "T" (⊢).
// ==========================================
tabletop_y0 = upper_box_depth - front_wall_thick;  // board back face (just behind the upper box front)
kb_y0         = upper_box_depth;                       // keyboard / holder front area begins here

// The flip pivot: an X-parallel axis near the rotating assembly's centre of mass
// (between the heavy tabletop board behind and the keyboard in front) so the flip
// is balanced. Its height is chosen so both surfaces land at 73cm.
tee_pivot_y = 535;   // ~combined CoM (board ~470, keyboard ~595) — balanced
tee_pivot_z = 640;   // so the flat tabletop top lands at keyboard_top_height (730)

// Tabletop board bottom is trimmed so that, when laid flat in table mode, its back
// end stops back_clearance short of the back wall's inner face (instead of
// piercing it). Back end (flat) = pivot_y - (pivot_z - z0); solve for z0.
back_clearance = 50;             // gap kept to the back wall when flat (in-between mode)
tabletop_z0  = tee_pivot_z - (tee_pivot_y - (material_thickness + back_clearance));
support_board_depth = back_clearance;

// Flat (table-mode) levels and reach, derived from the pivot:
tabletop_top        = 915;                                            // capped board top (THE knob: more = deeper table + bigger overhang); 915 -> 4cm overhang
tabletop_front_face = upper_box_depth;                                 // board front face Y (470)
table_underside_z   = tee_pivot_z + tee_pivot_y - tabletop_front_face; // supports' top (705); table top = +25 = 730
table_front_y       = tee_pivot_y + (tabletop_top - tee_pivot_z);      // flat tabletop's front reach (rotation only)
foot_front          = table_front_y - back_clearance;                 // deployed (slid) front; foot reaches here

// Pivot-and-slide hardware: an axle stub on each side rides in a slot in the side
// panel — rotate in place, then slide back by back_clearance onto the supports.
pin_dia = 16;
pin_len = material_thickness + kb_side_gap;   // through the side panel + the side gap

// Both table and in-between lay the rigid "T" flat (rotate 90° about the pivot).
// table mode ALSO slides the tabletop back by back_clearance so it comes to rest
// on the rear support ledge; in-between stays put. Piano mode = upright.
module tee_flip() {
    a  = (is_table || is_between) ? -90 : 0;
    dy = is_table ? -back_clearance : 0;
    translate([0, dy, 0])
        translate([0, tee_pivot_y, tee_pivot_z])
            rotate([a, 0, 0])
                translate([0, -tee_pivot_y, -tee_pivot_z])
                    children();
}

module flip_table_assembly() {
    tee_flip() {
        // Tabletop board: vertical front board (full interior width), z0 -> capped top
        color("SaddleBrown", part_alpha("tabletop"))
            translate([material_thickness, tabletop_y0, tabletop_z0])
                cube([total_width - 2 * material_thickness, front_wall_thick, tabletop_top - tabletop_z0]);

        // Keyboard holder = a solid CONSOLE BLOCK. The keyboard sits on top; the
        // pivot axle is mounted in its side cheeks (so the axle isn't floating).
        block_bot = stand_height - 95;            // console reaches below the keys
        color("Sienna", part_alpha("tabletop")) {
            // console under the keyboard
            translate([kb_xL, kb_y0, block_bot])
                cube([keyboard_width, keyboard_depth, (stand_height + material_thickness) - block_bot]);
            // side cheeks (in the gaps) rising to carry the axle
            for (gx = [material_thickness, total_width - material_thickness - kb_side_gap])
                translate([gx, tee_pivot_y - 35, block_bot])
                    cube([kb_side_gap, 70, (tee_pivot_z + 22) - block_bot]);
        }

        // Tablet / book groove: a lip behind the keys; a tablet stands against the board
        color("Peru", part_alpha("tabletop"))
            translate([kb_xL, upper_box_depth + 22, side_height])
                cube([keyboard_width, material_thickness, 45]);

        // Pivot axle stubs — mounted in the cheeks, ride in the side slots
        color("Silver", part_alpha("tabletop"))
        for (x0 = [0, total_width - pin_len])
            translate([x0, tee_pivot_y, tee_pivot_z])
                rotate([0, 90, 0])
                    cylinder(h = pin_len, r = pin_dia / 2, $fn = 24);

        // Keyboard placeholder, resting on the holder (in front of the board).
        // Hidden entirely unless nothing is being focused.
        if (focus_part == "all")
            %translate([kb_xL, kb_y0, stand_height + material_thickness])
                color("DimGray", 0.5)
                cube([keyboard_width, keyboard_depth, keyboard_height]);
    }
}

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
        // Top lid.
        translate([0, 0, upper_base_z + upper_box_height])
            cube([total_width, upper_box_depth, material_thickness]);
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
    ["Upper cabinet top lid",          1,  total_width,                          upper_box_depth,                         material_thickness, "horizontal",                   ""],
    ["Tabletop full-width section",    1,  total_width - 2 * material_thickness,  tabletop_full_depth,                     front_wall_thick,   "rests across the legs",        ""],
    ["Tabletop narrow section",        1,  keyboard_width,                       front_wall_height - tabletop_full_depth, front_wall_thick,   "lands over the keys",          ""],
    ["Pedal box (solid block)",        1,  pedal_box_width,                      pedal_box_depth,                         pedal_box_height,   "block; thick = height",        ""],
];

if (emit_parts)
    for (i = [0 : len(parts) - 1])
        echo(str("PART|", parts[i][0], "|", parts[i][1], "|", parts[i][2], "|",
                 parts[i][3], "|", parts[i][4], "|", parts[i][5], "|", parts[i][6]));
