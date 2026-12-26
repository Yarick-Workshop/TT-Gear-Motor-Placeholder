/*
    Copyright (c) 2026 Yarick Workshop
        - Telegram: https://t.me/YarickWorkshop
        - YouTube: https://www.youtube.com/@yarick-workshop
        - Patreon: https://www.patreon.com/YarickWorkshop
        - Thingiverse: https://www.thingiverse.com/techno_plyushkin/
        - Repository: https://github.com/Yarick-Workshop/TT-Gear-Motor-Placeholder

    Drawings sources:
        - TT Gearbox Motor: 
            - https://grabcad.com/library/dc-3v-6v-tt-motor-1
            - https://www.adafruit.com/product/3777
*/

/* [Origin] */
origin_Lengthwise = "shaft"; // [shaft:Shaft center, front:Gearbox front]
origin_Heightwise = "shaft"; // [shaft:Shaft center, top:Top of gearbox, bottom:Bottom of gearbox]

/* [Mounting Holes] */
mountingHole_Diameter = 2.8;
mountingHole_Couple_Offset = 31.1;
mountingHole_Couple_Distance = 17.5;
mountingHole_Single_Offset = 2.4;

/* [Gear Box] */
gearBox_Length = 37;//??? measure
gearBox_Height = 22.44;
gearBox_Width = 18.7;
gearBox_Corner_Radius = 3;
gearBox_Pin_Diameter = 4;
gearBox_Pin_Height = 1.92;
gearBox_Pin_Top_Round_Radius = 0.25;
gearBox_Pin_Offset = 22.2;

/* [Motor] */
motorBase_Length = 11.2;//OK!!!
motorBase_Thickness = 17;//TODO
motor_Offset = 65;//TODO

/* [Additional Mounting Hole Box] */
// ??? measure
mountingHoleBox_Length = 5.0;
mountingHoleBox_Height = 2.0;
mountingHoleBox_Width = 5;
mountingHoleBox_Corner_Radius = 1;

/* [Wheel Shaft] */
wheelShaft_Color = "white";//TODO
wheelShaft_Length = 34;//??? measure
wheelShaft_Diameter = 5.5;
wheelShaft_Inner_Diameter = 1.95;
wheelShaft_Offset = 11.0;
wheelShaft_DD_Length = 6;// TODO
wheelShaft_DD_Thickness = 3.7;

/* [Belt] */
// measured:
belt_Thickness = 0.9;
belt_Ring_External_Diameter = 15.1;
belt_Ring_Internal_Diameter = 10.5;
belt_Width = 8;
belt_Offset_To_Buckle = 21.55;// TODO, it has to be auto-calculated instead!
belt_From_Motor_Bottom_Offset = 3.8;//TODO, do we need it?

belt_Buckle_Width = 11.8;
belt_Buckle_Length = 10.3;
belt_Buckle_Corner_Radius = 1;
belt_Buckle_Hole_Width = 8;
belt_Buckle_Hole_Length = 5;
belt_Buckle_Hole_Corner_Radius = 1;

/* [Hook] */
hook_Offset = 5;
hook_Top_Thickness = 0.8;
hook_Top_Side_Thickness = 0.4;
hook_Bottom_Side_Thickness = 1.5;
hook_Internal_Height = 1.5;
hook_Internal_Width = 1.5;
hook_Depth = 5;
hook_Cave_Width = 2;
hook_Cave_Length = 6;

/* [Placeholder] */
placeholder_Hole_Length = 100;
placeholder_Clearance = 0.5;
placeholder_Shaft_Clearance = 0.1;
placeholder_Shaft_DD_Below_Length = 20;
placeholder_Shaft_Gearbox_Clearance = 1.0;

/* [Test Enclosure] */
testEnclosure_Min_Wall_Thickness = 2;
testEnclosure_Wheel_Cylinder_Diameter = 12;

/* [Preview] */
preview_Mode = "both"; // [both:Motor & Cutout, preview:View - Motor, preview_with_wheels:View - Motor + Wheels, wheel_only:View - Demo Wheel, test_enclosure_assembled:View - Test Box (assembled), projections:2D - Projections (Side & Top), placeholder:Cutout - Motor, placeholder_shaft:Cutout - Shaft & Puck, test_enclosure:Print - Test Box (flat), shaft_test:Print - Shaft Fit, placeholder_minus_preview:Check - Clearance Gap, preview_minus_placeholder:Check - Protrusions, xor:Check - Fit Diff (XOR)]
preview_Gap = 10;
preview_Shaft_Angle = 90; // [0:1:360]
preview_Show_Body = true;
preview_Show_Shaft = true;
preview_Fn = 64;

/* [Hidden] */
EPSILON = 0.01;

function _tt_motor_str_lower(s) =
    chr([for (c = s) let(o = ord(c)) (o >= 65 && o <= 90) ? o + 32 : o]);

// TODO: consider expanding validation of remaining top-level Customizer dimensions in drawing modules (core gearbox/shaft and belt_* dimensions are validated there).
function get_tt_motor_parameter(name) =
    assert(is_string(name), "Parameter name must be a string")
    let(
        key = _tt_motor_str_lower(name),
        params = [
            // Gearbox
            ["gearbox_length", gearBox_Length],
            ["gearbox_height", gearBox_Height],
            ["gearbox_width", gearBox_Width],
            ["gearbox_pin_diameter", gearBox_Pin_Diameter],
            ["gearbox_pin_height", gearBox_Pin_Height],
            ["gearbox_pin_offset", gearBox_Pin_Offset],
            // Mounting holes & front lug
            ["mounting_hole_couple_offset", mountingHole_Couple_Offset],
            ["mounting_hole_couple_distance", mountingHole_Couple_Distance],
            ["mounting_hole_single_offset", mountingHole_Single_Offset],
            ["mounting_hole_box_length", mountingHoleBox_Length],
            ["mounting_hole_box_height", mountingHoleBox_Height],
            ["mounting_hole_box_width", mountingHoleBox_Width],
            // Wheel shaft
            ["shaft_length", wheelShaft_Length],
            ["shaft_offset", wheelShaft_Offset],
            ["shaft_round_length", wheelShaft_Round_Length],
            ["shaft_diameter", wheelShaft_Diameter],
            ["shaft_inner_diameter", wheelShaft_Inner_Diameter],
            ["shaft_dd_thickness", wheelShaft_DD_Thickness],
            ["shaft_dd_length", wheelShaft_DD_Length],
            // Motor / rear assembly
            ["motor_offset", motor_Offset],
            ["motor_base_length", motorBase_Length],
            ["motor_base_thickness", motorBase_Thickness]
        ],
        matches = [for (kv = params) if (kv[0] == key) kv[1]])
    assert(
        len(matches) > 0,
        str("Unknown TT motor parameter '", name, "', expected one of: ", [for (kv = params) kv[0]]))
    matches[0];

// TODO: decide whether to keep parameterized computation helpers as standalone get_tt_motor_*() functions
// or also expose default-argument equivalents via get_tt_motor_parameter().
function get_tt_motor_shaft_placeholder_round_length(gearbox_clearance = placeholder_Shaft_Gearbox_Clearance) =
    assert(is_num(gearbox_clearance) && gearbox_clearance >= 0, "gearbox_clearance must be a non-negative number")
    let(
        raw_len = wheelShaft_Round_Length - gearBox_Width / 2 - gearbox_clearance,
        round_len = abs(raw_len) < 1e-6 ? 0 : raw_len)
    assert(round_len >= 0, "gearbox_clearance leaves negative exposed round shaft length")
    round_len;

// TODO: see TODO above get_tt_motor_shaft_placeholder_round_length() regarding parameterized helpers.
function get_tt_motor_shaft_test_outer_diameter(hub_diameter = 0, clearance = placeholder_Shaft_Clearance) =
    assert(is_num(hub_diameter) && hub_diameter >= 0, "hub_diameter must be a non-negative number")
    assert(is_num(clearance) && clearance >= 0, "clearance must be a non-negative number")
    max(hub_diameter > 0 ? hub_diameter + 4 : 0, wheelShaft_Diameter + 2 * clearance + 8);

// pre-calculated values
wheelShaft_Round_Length = wheelShaft_Length / 2 - wheelShaft_DD_Length;
motor_Side_Offset = (gearBox_Width - motorBase_Thickness) / 2;
motor_Box_Width = max(
    motorBase_Thickness,
    motorBase_Thickness + 2 * (hook_Internal_Height + hook_Top_Thickness),
    motorBase_Thickness + 2 * belt_Thickness + EPSILON,
    belt_Ring_External_Diameter);
function _tt_motor_preview_z_extents(show_body = true, show_shaft = true) =
    let(
        shaft_min_z = show_shaft ? -wheelShaft_Length / 2 : 0,
        shaft_max_z = show_shaft ? wheelShaft_Length / 2 : 0,
        body_min_z = show_body ? min(
            -(gearBox_Width / 2 + max(0, gearBox_Pin_Height)),
            -mountingHoleBox_Height / 2,
            motor_Side_Offset - motor_Box_Width / 2) : 0,
        body_max_z = show_body ? max(
            gearBox_Width / 2,
            mountingHoleBox_Height / 2,
            motor_Side_Offset + motor_Box_Width / 2) : 0)
    [min(shaft_min_z, body_min_z), max(shaft_max_z, body_max_z)];

preview_Pos_X_Extent = -_tt_motor_preview_z_extents(preview_Show_Body, preview_Show_Shaft)[0];
placeholder_Neg_X_Extent = max(
    placeholder_Hole_Length / 2,
    gearBox_Width / 2 + placeholder_Clearance,
    mountingHoleBox_Height / 2 + placeholder_Clearance,
    motor_Side_Offset + motor_Box_Width / 2 + placeholder_Clearance);
preview_Placeholder_Offset = preview_Pos_X_Extent + placeholder_Neg_X_Extent + preview_Gap;

function get_tt_motor_origin_lengthwise_offset(mode = origin_Lengthwise) =
    mode == "shaft" ? -wheelShaft_Offset :
    mode == "front" ? 0 :
    assert(false, str("Unknown origin_Lengthwise mode: ", mode));

function _tt_motor_origin_heightwise_offset(mode) =
    mode == "shaft" ? 0 :
    mode == "top" ? gearBox_Height / 2 :
    mode == "bottom" ? -gearBox_Height / 2 :
    assert(false, str("Unknown origin_Heightwise mode: ", mode));

module _tt_motor_validate_gearbox_dimensions()
{
    assert(is_num(gearBox_Height) && gearBox_Height > 0, "gearBox_Height must be positive");
    assert(is_num(gearBox_Width) && gearBox_Width > 0, "gearBox_Width must be positive");
}

module _tt_motor_validate_shaft_dimensions()
{
    assert(is_num(wheelShaft_Diameter) && wheelShaft_Diameter > 0, "wheelShaft_Diameter must be positive");
    assert(is_num(wheelShaft_DD_Length) && wheelShaft_DD_Length > 0, "wheelShaft_DD_Length must be positive");
    assert(
        is_num(wheelShaft_Length) && wheelShaft_Length > 2 * wheelShaft_DD_Length,
        "wheelShaft_Length must be greater than 2 * wheelShaft_DD_Length");
    assert(is_num(wheelShaft_DD_Thickness) && wheelShaft_DD_Thickness > 0, "wheelShaft_DD_Thickness must be positive");
    assert(
        wheelShaft_DD_Thickness <= wheelShaft_Diameter,
        "wheelShaft_DD_Thickness must not exceed wheelShaft_Diameter");
}

module rounded_square_extruded(
    sx,
    sy,
    h,
    r)
{
    //TODO, refactor
    r_eff = max(0, min(r, sx / 2, sy / 2));

    linear_extrude(height = h, center = true)
        translate([-sx / 2, 0])
            if (r_eff == 0)
                square([sx, sy]);
            else
                union() {
                    translate([0, r_eff])
                        square([sx, sy - r_eff]);
                    if (sx > 2 * r_eff)
                    {
                        translate([r_eff, 0])
                            square([sx - 2 * r_eff, r_eff]);
                        translate([sx - r_eff, r_eff])
                            circle(r = r_eff);
                    }
                    translate([r_eff, r_eff])
                        circle(r = r_eff);
                }
}

module shaft(angle)
{
    _tt_motor_validate_shaft_dimensions();

    rotate([0, 0, angle])
        difference ()
        {
            // shaft body
            union()
            {
                axle_shaft();
                mirror([0, 0, 1])
                    axle_shaft();
            }

            // internal hole for the shaft, TODO, refactor, really there are 2 parts but not one
            cylinder(d = wheelShaft_Inner_Diameter, h = wheelShaft_Length + 2 * EPSILON, center=true);
        }
    

    module axle_shaft()
    {
        round_part_length = wheelShaft_Round_Length;

        cylinder(d = wheelShaft_Diameter, h = round_part_length, center=false);

        translate([0, 0, round_part_length])
            dd_shaft(length = wheelShaft_DD_Length, diameter = wheelShaft_Diameter, thickness = wheelShaft_DD_Thickness);
    }
}

module round_end_profile_2d(r, h, rb, rt)
{
    // R-Z half-profile: rectangles + quarter circles; any rb/rt combination.
    // rb=0, rt=0 → plain rectangle; rb only / rt only / both → body + end caps.
    body_h = h - rb - rt;

    union()
    {
        if (rb == 0 && rt == 0)
            square([r, h]);
        else
        {
            if (body_h > 0)
                translate([0, rb])
                    square([r, body_h]);

            if (rb > 0)
            {
                square([r - rb, rb]);
                intersection()
                {
                    translate([r - rb, rb])
                        circle(r = rb);
                    translate([r - rb, 0])
                        square([rb, rb]);
                }
            }

            if (rt > 0)
            {
                translate([0, h - rt])
                    square([r - rt, rt]);
                intersection()
                {
                    translate([r - rt, h - rt])
                        circle(r = rt);
                    translate([r - rt, h - rt])
                        square([rt, rt]);
                }
            }
        }
    }
}

module round_end_cylinder(
    diameter,
    length,
    bottom_round_radius = 0,
    top_round_radius = 0,
    center = false)
{
    r = diameter / 2;
    rb = bottom_round_radius > 0 ? min(bottom_round_radius, r, length / 2) : 0;
    rt = top_round_radius > 0 ? min(top_round_radius, r, length / 2) : 0;
    z0 = center ? -length / 2 : 0;

    translate([0, 0, z0])
        rotate_extrude()
            round_end_profile_2d(r, length, rb, rt);
}

module dd_shaft(
    length,
    diameter,
    thickness,
    bottom_round_radius = 0,
    top_round_radius = 0,
    center = false)
{
    // TODO, to an external library
    // TODO, validation of the parameters
    intersection()
    {
        round_end_cylinder(
            diameter = diameter,
            length = length,
            bottom_round_radius = bottom_round_radius,
            top_round_radius = top_round_radius,
            center = center);
        translate([0, 0, center ? 0 : length/2])
            cube([diameter + 1, thickness, length + EPSILON], center = true);
    }
}

module d_shaft(length, diameter, thickness, bottom_round_radius = 0, center = false)
{
    // TODO, check and optimize!
    // Single-flat D profile (thickness = flat-to-peak height).
    r = diameter / 2;
    intersection()
    {
        round_end_cylinder(
            diameter = diameter,
            length = length,
            bottom_round_radius = bottom_round_radius,
            center = center);
        translate([-(diameter + 1) / 2, -r + (diameter - thickness), center ? -length/2 : 0])
            cube([diameter + 1, thickness + EPSILON, length + EPSILON], center = false);
    }
}

include <Motor-130-Library.scad>

module tt_motor_preview(
    shaft_angle = 0,
    origin_lengthwise = origin_Lengthwise,
    origin_heightwise = origin_Heightwise,
    show_body = preview_Show_Body,
    show_shaft = preview_Show_Shaft,
    show_seam = true)
{
    assert($children <= 2, str("tt_motor_preview expects 0, 1, or 2 wheel children, got ", $children));
    assert(is_bool(show_body), "show_body must be a boolean");
    assert(is_bool(show_shaft), "show_shaft must be a boolean");
    assert(is_bool(show_seam), "show_seam must be a boolean");
    _tt_motor_validate_gearbox_dimensions();
    _tt_motor_validate_shaft_dimensions();

    origin_x = _tt_motor_origin_heightwise_offset(origin_heightwise);
    origin_y = get_tt_motor_origin_lengthwise_offset(origin_lengthwise);

    if (show_body || show_shaft || $children > 0)
        translate([origin_x, origin_y, 0])
        {
            if (show_body)
            {
                color([0.953, 0.725, 0.263])// TODO, move this and other colors to input parameters :)
                difference()
                {
                    union()
                    {
                        // gear box body
                        rounded_square_extruded(
                            sx = gearBox_Height,
                            sy = gearBox_Length,
                            h = gearBox_Width,
                            r = gearBox_Corner_Radius
                        );

                        // side pin
                        translate([0, gearBox_Pin_Offset, -gearBox_Width / 2])
                            rotate([0, 180])
                                round_end_cylinder(
                                    diameter = gearBox_Pin_Diameter,
                                    length = gearBox_Pin_Height,
                                    top_round_radius = gearBox_Pin_Top_Round_Radius,
                                    center = false);

                        // additional mounting hole box
                        translate([0, -mountingHoleBox_Length])
                            rounded_square_extruded(
                                sx = mountingHoleBox_Width,
                                sy = mountingHoleBox_Length,
                                h = mountingHoleBox_Height,
                                r = mountingHoleBox_Corner_Radius);
                        
                        // motor base
                        translate([0, gearBox_Length, motor_Side_Offset])
                            rotate([-90, 0, 0])
                                motor_mounting_part();
                    }

                    // mounting holes
                    translate([0, mountingHole_Couple_Offset])
                    {
                        translate([mountingHole_Couple_Distance/2, 0])
                            cylinder(d = mountingHole_Diameter, h = 34, center=true);
                        translate([-mountingHole_Couple_Distance/2, 0])
                            cylinder(d = mountingHole_Diameter, h = 34, center=true);
                    }

                    // additional mounting hole
                    translate([0, -mountingHole_Single_Offset])
                        cylinder(d = mountingHole_Diameter, h = 34, center=true);

                    // shaft hole
                    translate([0, wheelShaft_Offset])
                    {
                        cylinder(d = wheelShaft_Diameter + 2 * EPSILON, h = gearBox_Width + 2 * EPSILON, center = true);
                    }

                    // separate 2 halves of the gearbox and motor base along Z = 0
                    if (show_seam)
                    {
                        split_sx = max(gearBox_Height, mountingHoleBox_Width, hook_Depth) + 2 * EPSILON;
                        split_sy = mountingHoleBox_Length + gearBox_Length + motorBase_Length + 2 * EPSILON;
                        translate([0, (gearBox_Length + motorBase_Length - mountingHoleBox_Length) / 2, 0])
                            cube([split_sx, split_sy, 0.1], center = true);
                    }
                }

                // 130 motor
                translate([0, motor_Offset, motor_Side_Offset])
                    rotate([-90, 0, 180])
                        motor130_preview();

                // retaining belt
                color("gray", 0.5)
                    translate([0, motor_Offset - belt_From_Motor_Bottom_Offset + belt_Thickness, motor_Side_Offset])
                        rotate([90, 0, 0])
                            if ($preview)
                            {
                                render() // to get rid of artifacts, TODO try another way to speed-up
                                    belt();
                            }
                            else
                            {
                                belt();
                            }
            }

            // shaft and optional wheel callbacks
            if (show_shaft || $children > 0)
                translate([0, wheelShaft_Offset])
                {
                    if (show_shaft)
                        color(wheelShaft_Color)
                            shaft(shaft_angle);

                    if ($children > 0)
                        rotate([0, 0, shaft_angle])
                        {
                            round_part_length = wheelShaft_Round_Length;

                            translate([0, 0, round_part_length])
                                children(0);

                            rotate([180, 0, 0])
                                translate([0, 0, round_part_length])
                                    if ($children == 2)
                                        children(1);
                                    else
                                        children(0);
                        }
                }
        }
}

/*
    Negative-volume placeholder for difference() cutouts (cavities, shaft, and screw holes).
    `clearance` adds an outward fit margin per side to the boxes, pin, and wheel shaft cylinder.
    `hole_length` is the total centered length along local Z (must exceed `gearBox_Width + 2 * clearance`
    for the rear screw holes and wheel shaft opening to extend beyond the gearbox cavity).
*/
function _tt_motor_placeholder_motor_rear_y() =
    max(motor_Offset, motor_Offset - belt_From_Motor_Bottom_Offset + belt_Thickness);

function _tt_motor_body_height() =
    max(
        gearBox_Height,
        belt_Ring_External_Diameter,
        belt_Buckle_Width,
        belt_Width,
        hook_Depth,
        get_motor130_body_diameter());

function _tt_motor_placeholder_motor_box_height() = _tt_motor_body_height();

function _tt_motor_placeholder_extents(clearance = placeholder_Clearance) =
    let(
        motor_rear_y = _tt_motor_placeholder_motor_rear_y(),
        motor_box_height = _tt_motor_placeholder_motor_box_height(),
        half_x = max(gearBox_Height, mountingHoleBox_Width, motor_box_height, gearBox_Pin_Diameter) / 2 + clearance,
        min_y = -mountingHoleBox_Length - clearance,
        max_y = motor_rear_y + clearance,
        min_z = min(
            -(gearBox_Width / 2 + gearBox_Pin_Height + clearance),
            motor_Side_Offset - (motor_Box_Width + 2 * clearance) / 2,
            -(gearBox_Width + 2 * clearance) / 2,
            -(mountingHoleBox_Height + 2 * clearance) / 2),
        max_z = max(
            (gearBox_Width + 2 * clearance) / 2,
            motor_Side_Offset + (motor_Box_Width + 2 * clearance) / 2,
            (mountingHoleBox_Height + 2 * clearance) / 2))
    [-half_x, half_x, min_y, max_y, min_z, max_z];

module tt_motor_placeholder(
    origin_lengthwise = origin_Lengthwise,
    origin_heightwise = origin_Heightwise,
    hole_length = placeholder_Hole_Length,
    clearance = placeholder_Clearance,
    hole_diameter = mountingHole_Diameter)
{
    assert(hole_length > 0, "hole_length must be positive");
    assert(clearance >= 0, "clearance must be non-negative");
    assert(hole_diameter > 0, "hole_diameter must be positive");
    _tt_motor_validate_gearbox_dimensions();
    assert(is_num(wheelShaft_Diameter) && wheelShaft_Diameter > 0, "wheelShaft_Diameter must be positive");

    motor_rear_y = _tt_motor_placeholder_motor_rear_y();
    assert(motor_rear_y > gearBox_Length, "motor rear extent must exceed gearBox_Length");
    motor_box_front_y = max(-clearance, gearBox_Length - clearance - EPSILON);
    motor_box_length = motor_rear_y + clearance - motor_box_front_y;
    motor_box_height = _tt_motor_placeholder_motor_box_height();

    translate([_tt_motor_origin_heightwise_offset(origin_heightwise), get_tt_motor_origin_lengthwise_offset(origin_lengthwise), 0])
        union()
        {
            // main gearbox box
            translate([
                -(gearBox_Height + 2 * clearance) / 2,
                -clearance,
                -(gearBox_Width + 2 * clearance) / 2])
                cube([
                    gearBox_Height + 2 * clearance,
                    gearBox_Length + 2 * clearance,
                    gearBox_Width + 2 * clearance]);

            // front mounting lug box
            translate([
                -(mountingHoleBox_Width + 2 * clearance) / 2,
                -mountingHoleBox_Length - clearance,
                -(mountingHoleBox_Height + 2 * clearance) / 2])
                cube([
                    mountingHoleBox_Width + 2 * clearance,
                    mountingHoleBox_Length + clearance + EPSILON,
                    mountingHoleBox_Height + 2 * clearance]);

            // motor, base, hooks and belt cover box
            translate([
                -(motor_box_height + 2 * clearance) / 2,
                motor_box_front_y,
                motor_Side_Offset - (motor_Box_Width + 2 * clearance) / 2])
                cube([
                    motor_box_height + 2 * clearance,
                    motor_box_length,
                    motor_Box_Width + 2 * clearance]);

            // side pin placeholder
            translate([0, gearBox_Pin_Offset, -gearBox_Width / 2 + EPSILON])
                rotate([0, 180, 0])
                    cylinder(
                        d = gearBox_Pin_Diameter + 2 * clearance,
                        h = gearBox_Pin_Height + clearance + EPSILON,
                        center = false);

            // mounting screw hole cylinders
            translate([0, mountingHole_Couple_Offset, 0])
            {
                translate([mountingHole_Couple_Distance / 2, 0, 0])
                    cylinder(d = hole_diameter, h = hole_length, center = true);
                translate([-mountingHole_Couple_Distance / 2, 0, 0])
                    cylinder(d = hole_diameter, h = hole_length, center = true);
            }

            translate([0, -mountingHole_Single_Offset, 0])
                cylinder(d = hole_diameter, h = hole_length, center = true);

            // wheel shaft pass-through cylinder
            translate([0, wheelShaft_Offset, 0])
                cylinder(d = wheelShaft_Diameter + 2 * clearance, h = hole_length, center = true);
        }
}

/*
    Printable two-half test enclosure for tt_motor_placeholder(), split at Z = 0.
*/
module tt_motor_test_enclosure(
    min_wall_thickness = testEnclosure_Min_Wall_Thickness,
    wheel_cylinder_diameter = testEnclosure_Wheel_Cylinder_Diameter,
    clearance = placeholder_Clearance,
    hole_diameter = mountingHole_Diameter,
    part = "both",
    assembled = false,
    gap = preview_Gap,
    origin_lengthwise = origin_Lengthwise,
    origin_heightwise = origin_Heightwise)
{
    assert(min_wall_thickness > 0, "min_wall_thickness must be positive");
    assert(wheel_cylinder_diameter >= 0, "wheel_cylinder_diameter must be non-negative");
    assert(clearance >= 0, "clearance must be non-negative");
    assert(hole_diameter > 0, "hole_diameter must be positive");
    assert(gap >= 0, "gap must be non-negative");
    assert(
        part == "both" || part == "pos_z" || part == "neg_z",
        str("Unknown part '", part, "', expected one of: both, pos_z, neg_z"));
    assert(is_bool(assembled), "assembled must be a boolean");

    origin_x = _tt_motor_origin_heightwise_offset(origin_heightwise);
    origin_y = get_tt_motor_origin_lengthwise_offset(origin_lengthwise);

    ext = _tt_motor_placeholder_extents(clearance);
    outer_min_x = ext[0] - min_wall_thickness;
    outer_max_x = ext[1] + min_wall_thickness;
    outer_min_y = ext[2] - min_wall_thickness;
    outer_max_y = ext[3] + min_wall_thickness;
    outer_min_z = ext[4] - min_wall_thickness;
    outer_max_z = ext[5] + min_wall_thickness;

    outer_size_x = outer_max_x - outer_min_x;
    outer_size_y = outer_max_y - outer_min_y;
    outer_size_z = outer_max_z - outer_min_z;
    cut_hole_length = 2 * max(abs(outer_min_z), abs(outer_max_z)) + 4 * EPSILON;
    assembled_seam_gap = 0.1;

    assert(
        wheel_cylinder_diameter == 0 || (
            wheel_cylinder_diameter <= ext[1] - ext[0] &&
            wheelShaft_Offset - wheel_cylinder_diameter / 2 >= ext[2] &&
            wheelShaft_Offset + wheel_cylinder_diameter / 2 <= ext[3]),
        "wheel_cylinder_diameter leaves less than min_wall_thickness around enclosure walls");

    module enclosure_body()
    {
        difference()
        {
            translate([outer_min_x, outer_min_y, outer_min_z])
                cube([outer_size_x, outer_size_y, outer_size_z]);

            tt_motor_placeholder(
                origin_lengthwise = "front",
                origin_heightwise = "shaft",
                hole_length = cut_hole_length,
                clearance = clearance,
                hole_diameter = hole_diameter);

            if (wheel_cylinder_diameter > 0)
                translate([0, wheelShaft_Offset, 0])
                    cylinder(d = wheel_cylinder_diameter, h = cut_hole_length, center = true);
        }
    }

    module enclosure_half(z_start, z_height)
    {
        intersection()
        {
            enclosure_body();
            translate([outer_min_x - EPSILON, outer_min_y - EPSILON, z_start])
                cube([outer_size_x + 2 * EPSILON, outer_size_y + 2 * EPSILON, z_height]);
        }
    }

    if (assembled)
    {
        translate([origin_x, origin_y, 0])
        {
            if (part == "both" || part == "neg_z")
                translate([0, 0, -assembled_seam_gap / 2])
                    enclosure_half(outer_min_z - EPSILON, -outer_min_z + EPSILON);
            if (part == "both" || part == "pos_z")
                translate([0, 0, assembled_seam_gap / 2])
                    enclosure_half(0, outer_max_z + EPSILON);
        }
    }
    else
    {
        y_center = (outer_min_y + outer_max_y) / 2;
        neg_z_x_offset = (part == "both") ? -(outer_size_x + gap) / 2 : 0;
        pos_z_x_offset = (part == "both") ? (outer_size_x + gap) / 2 : 0;

        if (part == "both" || part == "neg_z")
            translate([neg_z_x_offset, -y_center, -outer_min_z])
                enclosure_half(outer_min_z - EPSILON, -outer_min_z + EPSILON);
        if (part == "both" || part == "pos_z")
            translate([pos_z_x_offset, 0, outer_max_z])
                rotate([180, 0, 0])
                    translate([0, -y_center, 0])
                        enclosure_half(0, outer_max_z + EPSILON);
    }
}

function _tt_motor_preview_half_height() =
    max(_tt_motor_body_height(), mountingHoleBox_Width) / 2;

/*
    2D orthographic projections of tt_motor_preview() onto the X-Y plane (for inspection or SVG/DXF export).
    view:
      - "both" (default): side and top projections placed side-by-side on the same page along X separated by `gap`
        (the 2D origin belongs to the side view; export "side" and "top" separately for origin-aligned CAD drawings)
      - "side": side profile (shaft hidden so the shaft bore is open; side pin shown as an outline ring marker cutout)
      - "top": top-down profile (matching rotate([0, -90, 0]) top view; shows dual DD shafts, side pin profile, belt, and motor;
        unaffected by `origin_heightwise`)
    `shaft_angle` only affects the top view and defaults to 0 so the DD shaft flats (±Y) are visible in profile.
    `pin_ring_thickness` must satisfy 0 < pin_ring_thickness < gearBox_Pin_Diameter / 2 (when gearBox_Pin_Diameter > 0 && gearBox_Pin_Height > 0).
*/
module tt_motor_projection(
    view = "both",
    shaft_angle = 0,
    origin_lengthwise = origin_Lengthwise,
    origin_heightwise = origin_Heightwise,
    gap = preview_Gap,
    pin_ring_thickness = 0.4)
{
    assert(
        view == "both" || view == "side" || view == "top",
        str("Unknown view '", view, "', expected one of: both, side, top"));
    assert(is_num(shaft_angle), "shaft_angle must be a number");
    assert(is_num(gap) && gap >= 0, "gap must be a non-negative number");
    assert(is_num(pin_ring_thickness) && pin_ring_thickness > 0, "pin_ring_thickness must be a positive number");
    draw_pin_ring = gearBox_Pin_Diameter > 0 && gearBox_Pin_Height > 0;
    assert(
        !draw_pin_ring || pin_ring_thickness < gearBox_Pin_Diameter / 2,
        "pin_ring_thickness must be less than gearBox_Pin_Diameter / 2");

    if (($fn > 0 && $fn < 32) || ($fn == 0 && ($fa > 11.25 || $fs > 0.3)))
        echo(str(
            "WARNING: tt_motor_projection(): low curve resolution ($fn=", $fn, ", $fa=", $fa, ", $fs=", $fs,
            "); circular holes and corner roundings may export as coarse polygons. Set e.g. $fn = 64."));

    origin_x = _tt_motor_origin_heightwise_offset(origin_heightwise);
    origin_y = get_tt_motor_origin_lengthwise_offset(origin_lengthwise);

    side_half_x = _tt_motor_preview_half_height();
    // rotate([0, -90, 0]) maps local Z -> X' = -Z, so top view min X = -(max local Z)
    top_min_x = -_tt_motor_preview_z_extents(show_body = true, show_shaft = true)[1];
    top_offset_x = (view == "both") ? (origin_x + side_half_x - top_min_x + gap) : 0;

    if (view == "both" || view == "side")
        difference()
        {
            projection(cut = false)
                tt_motor_preview(
                    origin_lengthwise = origin_lengthwise,
                    origin_heightwise = origin_heightwise,
                    show_body = true,
                    show_shaft = false,
                    show_seam = false);

            if (draw_pin_ring)
            {
                pin_inner_d = gearBox_Pin_Diameter - 2 * pin_ring_thickness;
                translate([origin_x, origin_y + gearBox_Pin_Offset])
                    difference()
                    {
                        circle(d = gearBox_Pin_Diameter);
                        circle(d = pin_inner_d);
                    }
            }
        }

    if (view == "both" || view == "top")
        translate([top_offset_x, 0])
            projection(cut = false)
                rotate([0, -90, 0])
                    tt_motor_preview(
                        shaft_angle = shaft_angle,
                        origin_lengthwise = origin_lengthwise,
                        origin_heightwise = origin_heightwise,
                        show_body = true,
                        show_shaft = true,
                        show_seam = false);
}

/*
    Vertical shaft cutting placeholder (Z = 0 at DD tip; DD [-dd_below_length, dd_length], round above; flats +-Y).
    TODO: add optional M2 retaining screw through-hole and outer screw-head recess support.
*/
module tt_motor_shaft_placeholder(
    clearance = placeholder_Shaft_Clearance,
    dd_length = wheelShaft_DD_Length,
    round_length = wheelShaft_Round_Length,
    dd_below_length = placeholder_Shaft_DD_Below_Length)
{
    assert(clearance >= 0, "clearance must be non-negative");
    assert(dd_length > 0, "dd_length must be positive");
    assert(round_length >= 0, "round_length must be non-negative");
    assert(dd_below_length >= 0, "dd_below_length must be non-negative");
    _tt_motor_validate_shaft_dimensions();

    effective_diameter = wheelShaft_Diameter + 2 * clearance;
    effective_dd_thickness = wheelShaft_DD_Thickness + 2 * clearance;
    has_round_collar = round_length > 1e-6;

    union()
    {
        translate([0, 0, -dd_below_length])
            dd_shaft(
                length = dd_below_length + dd_length + (has_round_collar ? min(EPSILON, round_length) : 0),
                diameter = effective_diameter,
                thickness = effective_dd_thickness,
                center = false);

        if (has_round_collar)
            translate([0, 0, dd_length])
                round_end_cylinder(
                    diameter = effective_diameter,
                    length = round_length,
                    center = false);
    }
}

/*
    Calibration puck for a single cutting-placeholder child (must extend >= shaft_depth above Z = 0).
    TODO: support optional M2 retaining screw hole / head recess once added to tt_motor_shaft_placeholder().
*/
module tt_motor_shaft_hole_test(
    shaft_depth = wheelShaft_DD_Length + get_tt_motor_shaft_placeholder_round_length(),
    height = 2 * wheelShaft_DD_Length,
    outer_diameter = undef,
    hub_diameter = 0,
    base_height = 2.0,
    shaft_slot_angle = 0)
{
    assert(
        $children == 1,
        str("tt_motor_shaft_hole_test requires exactly 1 child (cutting placeholder), got ", $children));
    _tt_motor_validate_shaft_dimensions();

    eff_outer_diameter = is_undef(outer_diameter)
        ? get_tt_motor_shaft_test_outer_diameter(hub_diameter = hub_diameter)
        : outer_diameter;

    assert(shaft_depth >= 0, "shaft_depth must be non-negative");
    assert(height > 0, "height must be positive");
    assert(eff_outer_diameter > wheelShaft_Diameter, "outer_diameter must exceed shaft diameter");
    assert(hub_diameter >= 0, "hub_diameter must be non-negative");
    assert(base_height > 0, "base_height must be positive");
    if (hub_diameter > 0)
    {
        assert(eff_outer_diameter >= hub_diameter, "outer_diameter must be at least hub_diameter");
        assert(hub_diameter > wheelShaft_Diameter, "hub_diameter must exceed shaft diameter");
    }

    total_height = max(height, shaft_depth);
    test_base_height = min(base_height, total_height);
    test_hub_height = total_height - test_base_height;
    use_hub_step = hub_diameter > 0 && hub_diameter < eff_outer_diameter && test_hub_height > 0;

    difference()
    {
        union()
        {
            cylinder(h = use_hub_step ? test_base_height : total_height, d = eff_outer_diameter);

            if (use_hub_step)
                translate([0, 0, test_base_height - EPSILON])
                    cylinder(h = test_hub_height + EPSILON, d = hub_diameter);
        }

        if (shaft_depth > 0)
        {
            is_through_socket = shaft_depth >= total_height - EPSILON * 0.5;
            cut_start_z = total_height - shaft_depth;
            slice_eps = min(EPSILON / 2, shaft_depth / 2);

            rotate([0, 0, shaft_slot_angle])
                union()
                {
                    translate([0, 0, cut_start_z])
                        children(0);

                    // Extend the top cross-section past total_height without shifting internal child geometry.
                    translate([0, 0, total_height - EPSILON])
                        linear_extrude(height = 2 * EPSILON)
                            projection(cut = true)
                                translate([0, 0, -shaft_depth + slice_eps])
                                    children(0);

                    if (is_through_socket)
                        translate([0, 0, -EPSILON])
                            linear_extrude(height = 2 * EPSILON)
                                projection(cut = true)
                                    translate([0, 0, -cut_start_z - slice_eps])
                                        children(0);
                }
        }
    }
}

module belt()
{
    assert(belt_Thickness > 0, "belt_Thickness must be positive");
    assert(belt_Width > 0, "belt_Width must be positive");
    assert(
        belt_Ring_Internal_Diameter < belt_Ring_External_Diameter,
        "belt_Ring_Internal_Diameter must be less than belt_Ring_External_Diameter");
    assert(
        belt_Buckle_Hole_Width < belt_Buckle_Width,
        "belt_Buckle_Hole_Width must be less than belt_Buckle_Width");
    assert(
        belt_Buckle_Hole_Length < belt_Buckle_Length,
        "belt_Buckle_Hole_Length must be less than belt_Buckle_Length");

    // ring + strap/buckles with a single shared bore cutout along Z
    difference()
    {
        union()
        {
            cylinder(d = belt_Ring_External_Diameter, h = belt_Thickness);

            rotate([90, 0, -90])
            {
                // belt strap
                belt_strap_outer_sx = motorBase_Thickness + 2 * belt_Thickness + EPSILON;
                belt_strap_outer_sy = belt_Offset_To_Buckle - belt_Buckle_Length + 2 * EPSILON;
                belt_strap_corner_radius = max(0, min(belt_Buckle_Corner_Radius, belt_strap_outer_sx / 2, belt_strap_outer_sy / 2));
                belt_strap_inner_corner_radius = max(0, belt_strap_corner_radius - belt_Thickness);
                difference()
                {
                    rounded_square_extruded(
                        sx = belt_strap_outer_sx,
                        sy = belt_strap_outer_sy,
                        h = belt_Width,
                        r = belt_strap_corner_radius);
                    translate([0, belt_Thickness])
                        rounded_square_extruded(
                            sx = motorBase_Thickness + EPSILON,
                            sy = belt_strap_outer_sy - belt_Thickness + EPSILON,
                            h = belt_Width + 2 * EPSILON,
                            r = belt_strap_inner_corner_radius);
                }

                // belt buckles
                belt_buckle();
                mirror([1, 0, 0])
                    belt_buckle();
            }
        }

        translate([0, 0, -EPSILON])
            cylinder(
                d = belt_Ring_Internal_Diameter,
                h = belt_Thickness + 2 * EPSILON);
    }

    module belt_buckle()
    {
        translate(
            [
                motorBase_Thickness / 2 + belt_Thickness / 2 + EPSILON / 2,
                belt_Offset_To_Buckle
            ])
            rotate([0, -90, 180])
                difference()
                {
                    rounded_square_extruded(
                        sx = belt_Buckle_Width,
                        sy = belt_Buckle_Length,
                        h = belt_Thickness,
                        r = belt_Buckle_Corner_Radius);
                    translate([0, (belt_Buckle_Length - belt_Buckle_Hole_Length) / 2])
                        rounded_square_extruded(
                            sx = belt_Buckle_Hole_Width,
                            sy = belt_Buckle_Hole_Length,
                            h = belt_Thickness + 2 * EPSILON,
                            r = belt_Buckle_Hole_Corner_Radius);
                }
    }
}

module motor_mounting_part()
{
    hook_position_on_base = motorBase_Length - hook_Offset;// along motor base from gearbox face
    hook_flat_face_offset = motorBase_Thickness / 2;// D-shaft flat face, from center

    union()
    {
        difference()
        {
            // D-shaft motor base
            dd_shaft(
                length = motorBase_Length,
                diameter = gearBox_Height,
                thickness = motorBase_Thickness,
                center = false);

            // cave between mirrored hooks
            translate([0, 0, hook_position_on_base - hook_Cave_Width / 2])
                cube(
                    [
                        hook_Cave_Length,
                        motorBase_Thickness + EPSILON,
                        hook_Cave_Width
                    ],
                    center = true);
        }

        // belt hooks
        hook_on_flat_face();
        mirror([0, 1, 0])
            hook_on_flat_face();
    }

    module hook_on_flat_face()
    {
        translate([0, hook_flat_face_offset, hook_position_on_base])
            rotate([0, -90])
                linear_extrude(height = hook_Depth, center = true)
                    polygon(points = [
                        [0, 0],
                        [0, hook_Internal_Height],
                        [-hook_Internal_Width, hook_Internal_Height],
                        [-hook_Internal_Width, hook_Internal_Height + hook_Top_Thickness],
                        [hook_Top_Side_Thickness, hook_Internal_Height + hook_Top_Thickness],
                        [hook_Bottom_Side_Thickness, 0]
                    ]);
    }
}

// demo spoked wheel with DD bore and indicator spoke so shaft rotation is clearly visible
module _preview_demo_wheel(diameter = 34, width = 8)
{
    tire_thickness = 2.5;
    rim_outer_d = diameter - 2 * tire_thickness;
    rim_inner_d = rim_outer_d - 3;
    hub_diameter = max(10, wheelShaft_Diameter + 3);
    spoke_count = 5;
    spoke_width = 2.4;
    rim_thickness = width - 1.5;
    spoke_thickness = rim_thickness - 2 * EPSILON;
    spoke_length = rim_inner_d / 2 - hub_diameter / 2 + 1;

    assert(diameter > 0 && width > 1.5 + 2 * EPSILON, "Demo wheel width must exceed 1.5 + 2 * EPSILON");
    assert(rim_inner_d > hub_diameter, "Demo wheel diameter is too small for the inner rim and hub");

    // outer rubber tire with radial tread ribs
    color("#2b2b2b")
    {
        difference()
        {
            cylinder(d = diameter, h = width);
            translate([0, 0, -EPSILON])
                cylinder(d = rim_outer_d - EPSILON, h = width + 2 * EPSILON);
        }

        for (i = [0 : 11])
            rotate([0, 0, i * 30])
                translate([diameter / 2 - 0.3, 0, width / 2])
                    cube([1.0, 2.0, width], center = true);
    }

    // hub with DD shaft bore cut by tt_motor_shaft_placeholder()
    color("#f2c94c")
    {
        difference()
        {
            cylinder(d = hub_diameter, h = width);
            translate([0, 0, wheelShaft_DD_Length])
                rotate([180, 0, 0])
                    tt_motor_shaft_placeholder(
                        round_length = EPSILON,
                        dd_below_length = max(width, placeholder_Shaft_DD_Below_Length));
        }

        // inner rim
        translate([0, 0, (width - rim_thickness) / 2])
            difference()
            {
                cylinder(d = rim_outer_d, h = rim_thickness);
                translate([0, 0, -EPSILON])
                    cylinder(d = rim_inner_d, h = rim_thickness + 2 * EPSILON);
            }
    }

    // 5 spokes (spoke 0 highlighted in red to show exact shaft angle)
    for (i = [0 : spoke_count - 1])
        color(i == 0 ? "#d94a38" : "#f2c94c")
            rotate([0, 0, i * 360 / spoke_count])
                translate([hub_diameter / 2 - 0.5 + spoke_length / 2, 0, width / 2])
                    cube([spoke_length, spoke_width, spoke_thickness], center = true);
}

// the main rendering part
module _tt_motor_scene()
{
    assert(preview_Fn >= 3, "preview_Fn must be at least 3");

    module preview_aligned(
        with_wheels = false,
        angle = 90,
        show_body = true,
        show_shaft = true)
    {
        rotate([0, -90, 0])
            if (with_wheels)
                tt_motor_preview(
                    shaft_angle = angle,
                    show_body = show_body,
                    show_shaft = show_shaft)
                    _preview_demo_wheel();
            else
                tt_motor_preview(
                    shaft_angle = angle,
                    show_body = show_body,
                    show_shaft = show_shaft);
    }

    module placeholder_aligned()
    {
        rotate([0, -90, 0])
            tt_motor_placeholder();
    }

    if (preview_Mode == "both")
    {
        preview_aligned(
            angle = preview_Shaft_Angle,
            show_body = preview_Show_Body,
            show_shaft = preview_Show_Shaft);
        translate([preview_Placeholder_Offset, 0, 0])
            placeholder_aligned();
    }
    else if (preview_Mode == "preview")
    {
        preview_aligned(
            angle = preview_Shaft_Angle,
            show_body = preview_Show_Body,
            show_shaft = preview_Show_Shaft);
    }
    else if (preview_Mode == "preview_with_wheels")
    {
        preview_aligned(
            with_wheels = true,
            angle = preview_Shaft_Angle,
            show_body = preview_Show_Body,
            show_shaft = preview_Show_Shaft);
    }
    else if (preview_Mode == "wheel_only")
    {
        _preview_demo_wheel();
    }
    else if (preview_Mode == "test_enclosure_assembled")
    {
        rotate([0, -90, 0])
            tt_motor_test_enclosure(assembled = true);
    }
    else if (preview_Mode == "projections")
    {
        echo(str(
            "WARNING: preview_Mode=\"projections\" uses projection(), which forces full CGAL rendering even in F5 preview ",
            "(may take ~1 minute at preview_Fn = 64). Lower preview_Fn or adjust parameters in another mode first."));
        tt_motor_projection(view = "both", shaft_angle = 0);
    }
    else if (preview_Mode == "placeholder")
    {
        placeholder_aligned();
    }
    else if (preview_Mode == "placeholder_shaft")
    {
        shaft_test_offset =
            (wheelShaft_Diameter + 2 * placeholder_Shaft_Clearance) / 2 +
            get_tt_motor_shaft_test_outer_diameter() / 2 +
            preview_Gap;

        rotate([0, 0, preview_Shaft_Angle])
            tt_motor_shaft_placeholder();
        translate([shaft_test_offset, 0, 0])
            tt_motor_shaft_hole_test(shaft_slot_angle = preview_Shaft_Angle)
                tt_motor_shaft_placeholder();
    }
    else if (preview_Mode == "test_enclosure")
    {
        tt_motor_test_enclosure(assembled = false);
    }
    else if (preview_Mode == "shaft_test")
    {
        tt_motor_shaft_hole_test()
            tt_motor_shaft_placeholder();
    }
    else if (preview_Mode == "placeholder_minus_preview")
    {
        difference()
        {
            placeholder_aligned();
            preview_aligned();
        }
    }
    else if (preview_Mode == "preview_minus_placeholder")
    {
        difference()
        {
            preview_aligned();
            placeholder_aligned();
        }
    }
    else if (preview_Mode == "xor")
    {
        union()
        {
            difference()
            {
                placeholder_aligned();
                preview_aligned();
            }
            difference()
            {
                preview_aligned();
                placeholder_aligned();
            }
        }
    }
    else
    {
        assert(
            false,
            str(
                "Unknown preview_Mode '", preview_Mode,
                "', expected one of: both, preview, preview_with_wheels, wheel_only, test_enclosure_assembled, projections, placeholder, placeholder_shaft, test_enclosure, shaft_test, placeholder_minus_preview, preview_minus_placeholder, xor"));
    }
}

_tt_motor_scene($fn = preview_Fn);
