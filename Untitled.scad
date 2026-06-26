// ==========================================
// PARAMETRIC PIANO SHELL CONFIGURATION
// Change these variables to fit your keyboard!
// ==========================================

// All dimensions are in millimeters (mm)
keyboard_width  = 1300; // Interior width needed for keyboard
keyboard_depth  = 300;  // Interior depth needed for keyboard
keyboard_height = 150;  // Height clearance for the keyboard keys
stand_height    = 730;  // Floor to bottom of keyboard shelf

material_thickness = 18; // e.g., 18mm plywood or MDF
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

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell();
pedal_unit();
upper_cabinet();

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
