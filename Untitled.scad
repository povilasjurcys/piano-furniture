// ==========================================
// PARAMETRIC PIANO SHELL CONFIGURATION
// Change these variables to fit your keyboard!
// ==========================================

// All dimensions are in millimeters (mm)
keyboard_width  = 1350; // Interior width needed for keyboard
keyboard_depth  = 350;  // Interior depth needed for keyboard
keyboard_height = 150;  // Height clearance for the keyboard keys
stand_height    = 730;  // Floor to bottom of keyboard shelf

material_thickness = 18; // e.g., 18mm plywood or MDF
back_panel_height  = 650; // Privacy screen height
top_shelf_depth    = 200; // Depth of top lid shelf

// --- Pedal Unit Configuration ---
pedal_count        = 3;   // 3 = soft / sostenuto / sustain
pedal_box_width    = 220; // Width of the pedal housing
pedal_box_depth    = 130; // Depth (front-to-back) of the housing
pedal_box_height   = 60;  // Height of the housing off the floor
pedal_length       = 80;  // How far each pedal sticks out toward player
pedal_width        = 40;  // Width of a single pedal
pedal_thickness    = 6;   // Thickness of the pedal plate
pedal_angle        = 12;  // Downward tilt of the pedals (degrees)
pedal_z            = 35;  // Height of pedal pivot off the floor

// Total Calculated Dimensions
total_width = keyboard_width + (2 * material_thickness);
total_depth = keyboard_depth + material_thickness;

// ==========================================
// RENDERING THE PARTS
// ==========================================

piano_shell();
pedal_unit();

module piano_shell() {
    color("SaddleBrown") {
        // 1. Left Side Panel Leg
        translate([0, 0, 0])
            cube([material_thickness, total_depth, stand_height + keyboard_height + material_thickness]);
        
        // 2. Right Side Panel Leg
        translate([keyboard_width + material_thickness, 0, 0])
            cube([material_thickness, total_depth, stand_height + keyboard_height + material_thickness]);
        
        // 3. Keyboard Base Shelf
        translate([material_thickness, material_thickness, stand_height])
            cube([keyboard_width, keyboard_depth, material_thickness]);
            
        // 4. Back Privacy Panel
        translate([material_thickness, 0, stand_height + material_thickness - back_panel_height])
            cube([keyboard_width, material_thickness, back_panel_height]);
            
        // 5. Top Lid / Music Stand Shelf
        translate([0, 0, stand_height + keyboard_height + material_thickness])
            cube([total_width, top_shelf_depth, material_thickness]);
    }
    
    // Visual aid: Placeholder representation of your digital keyboard
    %translate([material_thickness, material_thickness, stand_height + material_thickness])
        color("DimGray", 0.5) 
        cube([keyboard_width, keyboard_depth, keyboard_height]);
}
