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

// --- Mode ---
piano_mode = true; // false = table (legs extended out front); true = piano (legs tucked inside the shell)

// --- Display (preview only; alpha is ignored in F6 render / STL export) ---
global_transparency = 0.3; // alpha applied to every part except the focus part (1 = all opaque)
focus_part = "front_wall";  // stays fully opaque. Options: shell, cradle, legs, pedals, upper, front_wall, none
function part_alpha(name) = (name == focus_part) ? 1 : global_transparency;

// --- Keyboard ---
keyboard_width      = 1300; // Clear width the cradle holds the keyboard in
keyboard_depth      = 300;  // Keyboard depth
keyboard_height     = 200;  // Height of the keyboard unit
keyboard_top_height = 730;  // Playing-surface height: top of the keyboard above the floor

material_thickness  = 18; // e.g., 18mm plywood or MDF

// Floor to bottom of keyboard shelf, derived so the keyboard TOP lands at keyboard_top_height.
stand_height        = keyboard_top_height - material_thickness - keyboard_height;

box_depth = 720; // Cabinet depth, front-to-back (deep enough for the legs to fully tuck in)

// --- Keyboard cradle (inner keyboard holder) ---
cradle_wall = 18; // Cradle side-wall thickness

// --- Pull-out legs (one per side) — flat panels; a future tabletop rests across them ---
leg_thick        = 18;  // Flat leg panel thickness (matches the cradle wall)
leg_side_clear   = 2;   // Clearance between the leg and each slot wall (snug sliding fit)
leg_inside       = 50;  // How much stays inside the slot when deployed (steadies it)
leg_reach        = 650; // How far the leg's far end extends beyond the front face
leg_wheel_dia    = 56;  // Caster diameter (touches the floor)
leg_wheel_width  = 44;  // Caster width — WIDER than the leg+slot, so the walls are grooved
wheel_from_front = 150; // Caster position from the leg's outboard (front) end
groove_margin    = 3;   // Extra clearance around the wheel in the wall grooves

leg_slot_width   = leg_thick + 2 * leg_side_clear; // snug slot around the leg

// --- Total Calculated Dimensions ---
total_width = keyboard_width + 2 * (material_thickness + leg_slot_width + cradle_wall);
total_depth = box_depth;
top_shelf_depth = total_depth - keyboard_depth;
side_height = stand_height + keyboard_height + material_thickness; // top of side panels (= keyboard_top_height)

leg_length = leg_reach + leg_inside;      // sized so the tip reaches leg_reach beyond the front face
// Leg back position (Y) by mode:
//   table  -> extended: leg_inside stays inside, tip reaches leg_reach beyond the front face
//   piano  -> retracted: front edge flush with the front face (legs tucked into the side slots)
leg_back_y = piano_mode
    ? total_depth - leg_length
    : total_depth - leg_inside;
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

// --- Upper Cabinet (the "box on top") ---
upper_box_height = 380;
upper_box_depth  = top_shelf_depth;
front_wall_height = 650; // Front board height; grows DOWNWARD from the box top (box height unchanged)
upper_base_z     = side_height + material_thickness; // top of the top shelf

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell();
keyboard_cradle();
pull_out_legs();
pedal_unit();
upper_cabinet();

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
        // Back wall (behind the keyboard only; the leg slots stay open at the
        // back so the legs can retract through them in piano mode)
        translate([kb_xL, 0, 0])
            cube([keyboard_width, material_thickness, side_height]);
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
                translate([cradle_xL, 0, 0])
                    cube([cradle_wall, total_depth, side_height]);
                translate([kb_xR, 0, 0])
                    cube([cradle_wall, total_depth, side_height]);
            }
            // Wheel grooves on the slot-facing bottom edge of each cradle wall.
            wheel_groove(cradle_xL, wheel_cx_L + leg_wheel_width / 2 + groove_margin);
            wheel_groove(wheel_cx_R - leg_wheel_width / 2 - groove_margin, slot_xR);
        }
        // Base shelf the keyboard sits on
        translate([kb_xL, material_thickness, stand_height])
            cube([keyboard_width, total_depth - material_thickness, material_thickness]);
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
            cube([leg_thick, leg_length, side_height - floor_gap]);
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
// UPPER CABINET ("the box on top")
// ==========================================
module upper_cabinet() {
    // Sides + top lid (ghosted with the rest of the cabinet).
    color("SaddleBrown", part_alpha("upper")) {
        translate([0, 0, upper_base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);
        translate([total_width - material_thickness, 0, upper_base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);
        translate([0, 0, upper_base_z + upper_box_height])
            cube([total_width, upper_box_depth, material_thickness]);
    }
    // Front board / tabletop (the part we're working on). Stepped in width:
    //   * full-width section  -> spans the whole interior, rests across the legs
    //   * narrow section      -> keyboard width only, lands straight on the keys
    //     (excludes shell + leg + cradle, so it doesn't cover the wooden sides)
    full_part_depth   = (upper_base_z + upper_box_height) - side_height; // rests on the legs
    narrow_part_depth = front_wall_height - full_part_depth;             // covers the keys

    color("SaddleBrown", part_alpha("front_wall")) {
        if (piano_mode) {
            // Vertical front wall (closed): full-width on top, narrow below over the keys.
            fw_y = upper_box_depth - material_thickness;
            translate([material_thickness, fw_y, side_height])
                cube([total_width - 2 * material_thickness, material_thickness, full_part_depth]);
            translate([kb_xL, fw_y, side_height - narrow_part_depth])
                cube([keyboard_width, material_thickness, narrow_part_depth]);
        } else {
            // Table mode: laid flat on top of the extended legs / keys (z = keys top).
            // Narrow section sits on the keys; full-width section rests across the legs.
            translate([kb_xL, total_depth - narrow_part_depth, side_height])
                cube([keyboard_width, narrow_part_depth, material_thickness]);
            translate([material_thickness, total_depth, side_height])
                cube([total_width - 2 * material_thickness, full_part_depth, material_thickness]);
        }
    }
}
