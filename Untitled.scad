// ==========================================
// PARAMETRIC PIANO SHELL CONFIGURATION
// Change these variables to fit your keyboard!
// ==========================================

// All dimensions are in millimeters (mm)
keyboard_width  = 1300; // Interior width needed for keyboard
keyboard_depth  = 300;  // Interior depth needed for keyboard
keyboard_height = 200;  // Height of the keyboard unit
keyboard_top_height = 730; // Playing-surface height: top of the keyboard above the floor

material_thickness = 18; // e.g., 18mm plywood or MDF

// Floor to bottom of keyboard shelf, derived so the keyboard TOP lands at keyboard_top_height.
stand_height       = keyboard_top_height - material_thickness - keyboard_height;
back_panel_height  = stand_height + material_thickness; // Full back wall: floor to keyboard shelf

// Bottom box (cabinet) depth — front-to-back.
box_depth = 650; // 65 cm

// Total Calculated Dimensions (defined before anything that depends on them)
total_width = keyboard_width + (2 * material_thickness);
total_depth = box_depth;

top_shelf_depth    = total_depth - keyboard_depth; // Lid + upper box reach back to the keys

// --- Pedal Unit Configuration ---
pedal_count        = 3;   // 3 = soft / sostenuto / sustain
pedal_box_width    = 240; // Width of the pedal housing
pedal_box_depth    = 100; // Depth (front-to-back) of the housing
pedal_box_height   = 45;  // Height of the housing off the floor
pedal_setback      = 140; // How far the box is tucked back under the keyboard
pedal_length       = 120; // How far each pedal sticks out toward player
pedal_width        = 42;  // Width of a single pedal
pedal_thickness    = 8;   // Thickness of the pedal plate
pedal_angle        = 8;   // Downward tilt of the pedals (degrees)
pedal_z            = 28;  // Height of pedal pivot off the floor
support_width      = 90;  // Width of the horizontal support board
support_height     = 24;  // Thickness of the horizontal support board

// --- Upper Cabinet (the "box on top") ---
upper_box_height   = 380; // Height of the upper body above the cabinet top
upper_box_depth    = top_shelf_depth; // Matches the top shelf footprint

// --- Roll-out Table (rolls in/out of the lower cabinet) ---
table_clearance    = 20; // Gap around the table inside the cabinet
table_panel        = 18; // Table panel thickness
table_wheel_dia    = 50; // Caster wheel diameter
table_caster_height = 78; // Floor to mounting plate (wheel + fork + swivel)
table_wheel_inset  = 70; // Wheel set-in from the table corners
table_pull_out     = 400; // 0 = stowed inside; increase to roll it out the front (mm)

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell();
pedal_unit();
upper_cabinet();
rolling_table();

module piano_shell() {
    color("SaddleBrown") {
        // 1. Left Side Panel Leg
        translate([0, 0, 0])
            cube([material_thickness, total_depth, stand_height + keyboard_height + material_thickness]);
        
        // 2. Right Side Panel Leg
        translate([keyboard_width + material_thickness, 0, 0])
            cube([material_thickness, total_depth, stand_height + keyboard_height + material_thickness]);
        
        // 3. Keyboard Base Shelf (spans the full cabinet depth)
        translate([material_thickness, material_thickness, stand_height])
            cube([keyboard_width, total_depth - material_thickness, material_thickness]);
            
        // 4. Back Wall (full height: floor up to the keyboard shelf)
        translate([material_thickness, 0, 0])
            cube([keyboard_width, material_thickness, back_panel_height]);
            
        // 5. Top Lid / Music Stand Shelf
        translate([0, 0, stand_height + keyboard_height + material_thickness])
            cube([total_width, top_shelf_depth, material_thickness]);
    }
    
    // Visual aid: Placeholder representation of your digital keyboard.
    // Kept flush with the front face so its playing position is unchanged.
    %translate([material_thickness, total_depth - keyboard_depth, stand_height + material_thickness])
        color("DimGray", 0.5)
        cube([keyboard_width, keyboard_depth, keyboard_height]);
}

// ==========================================
// PEDAL UNIT
// Floor-standing pedal box, centered in width and
// tucked under the keyboard, joined to the cabinet
// by a center support post — like a console e-piano.
// ==========================================
module pedal_unit() {
    box_x     = (total_width - pedal_box_width) / 2;
    // Tucked back under the keyboard so the pedals reach out to the front.
    box_y     = total_depth - pedal_box_depth - pedal_setback;
    box_front = box_y + pedal_box_depth;

    color("SaddleBrown") {
        // 1. Pedal housing resting on the floor
        translate([box_x, box_y, 0])
            cube([pedal_box_width, pedal_box_depth, pedal_box_height]);

        // 2. Horizontal support board tying the pedal box back to the cabinet base.
        // Runs along the floor from the back of the box all the way to the back wall.
        translate([(total_width - support_width) / 2, 0, 0])
            cube([support_width, box_y, support_height]);
    }

    // 3. Individual pedals projecting forward toward the player.
    spacing = pedal_box_width / pedal_count;
    for (i = [0 : pedal_count - 1]) {
        px = box_x + spacing * (i + 0.5) - pedal_width / 2;
        // Hinge at the front face of the box and tilt down toward the floor.
        translate([px, box_front, pedal_z])
            rotate([-pedal_angle, 0, 0])
                color("Silver")
                    cube([pedal_width, pedal_length, pedal_thickness]);
    }
}

// ==========================================
// UPPER CABINET ("the box on top")
// The tall upper body above the keyboard, as on an
// upright piano: two sides, a front board and a top lid.
// ==========================================
module upper_cabinet() {
    base_z = stand_height + keyboard_height + (2 * material_thickness); // top of the top shelf

    color("SaddleBrown") {
        // Left side panel
        translate([0, 0, base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);

        // Right side panel
        translate([total_width - material_thickness, 0, base_z])
            cube([material_thickness, upper_box_depth, upper_box_height]);

        // Front panel (the decorative upper board, facing the player)
        translate([material_thickness, upper_box_depth - material_thickness, base_z])
            cube([keyboard_width, material_thickness, upper_box_height]);

        // Top lid
        translate([0, 0, base_z + upper_box_height])
            cube([total_width, upper_box_depth, material_thickness]);
    }
}

// ==========================================
// ROLL-OUT TABLE
// A wheeled box (3 sides + top, open front & bottom)
// sized to nest in the lower cabinet where the pedals
// are, and roll out the front like a drawer/desk.
// Set table_pull_out to slide it in (0) or out (>0).
// ==========================================
module rolling_table() {
    c = table_clearance;
    t = table_panel;
    w = keyboard_width - 2 * c;                 // width: fits between the side panels
    d = box_depth - material_thickness - 2 * c; // depth: fits between back wall and front
    h = stand_height - c;                       // overall height: top clears the shelf
    body_bottom = table_caster_height;          // body rides on top of the casters

    // Stowed back-left interior corner, plus pull-out travel toward the front (+Y).
    ox = material_thickness + c;
    oy = material_thickness + c + table_pull_out;

    translate([ox, oy, 0]) {
        color("Peru") {
            // Back side (faces the back wall)
            translate([0, 0, body_bottom])
                cube([w, t, h - body_bottom]);
            // Left side
            translate([0, 0, body_bottom])
                cube([t, d, h - body_bottom]);
            // Right side
            translate([w - t, 0, body_bottom])
                cube([t, d, h - body_bottom]);
            // Top surface
            translate([0, 0, h - t])
                cube([w, d, t]);
        }

        // Four swivel casters at the bottom corners.
        wi = table_wheel_inset;
        for (wx = [wi, w - wi], wy = [wi, d - wi])
            translate([wx, wy, 0])
                caster();
    }
}

// ==========================================
// SWIVEL CASTER
// Wheel + fork + king-pin + mounting plate, built from
// the floor up to z = table_caster_height (the body sits
// on the plate). Wheel rolls in Y with a trailing offset.
// ==========================================
module caster() {
    wr  = table_wheel_dia / 2;          // wheel radius
    wt  = 18;                           // wheel thickness
    ft  = 5;                            // fork plate thickness
    off = wr * 0.45;                    // trailing offset behind the swivel axis
    crown_z = table_caster_height - 18; // top of the fork arms / crown
    pin_r   = 7;                        // king-pin radius
    plate   = 56;                       // mounting plate side

    // Rubber wheel — rolls in Y, offset behind the swivel axis.
    translate([0, -off, wr])
        rotate([0, 90, 0])
            color("DimGray")
                cylinder(h = wt, r = wr, center = true, $fn = 32);

    color("Silver") {
        // Fork: two side plates straddling the wheel.
        for (x0 = [-(wt / 2 + ft), wt / 2])
            translate([x0, -off - wr, wr])
                cube([ft, 2 * wr, crown_z - wr]);

        // Fork crown connecting the arms.
        translate([-(wt / 2 + ft), -off - wr, crown_z - ft])
            cube([wt + 2 * ft, 2 * wr, ft]);

        // Swivel king-pin up to the mounting plate.
        translate([0, 0, crown_z - ft])
            cylinder(h = table_caster_height - (crown_z - ft) - ft, r = pin_r, $fn = 20);

        // Mounting plate fixed to the underside of the table.
        translate([-plate / 2, -plate / 2, table_caster_height - ft])
            cube([plate, plate, ft]);
    }
}
