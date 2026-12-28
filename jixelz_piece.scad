// =====================================================================
//  Jixelz-compatible puzzle piece  --  parametric OpenSCAD model
//  Units: millimetres
// =====================================================================
//
//  Shape of one piece (H orientation, seen from above):
//
//             socket (oval bite, auto-generated)
//              ______
//            /        \             <- top side stretches OUT by waist_pinch
//        .--'            '--.
//       /                      \
//      |                      |
//  (tab)                      (tab)  <- oval side tabs; side arc bows IN
//      |                      |         by waist_pinch between tab and corner
//       \                      /
//        '--.            .--'
//            \__________/           <- bottom socket
//
//  Every number below is a FULL-PIECE dimension in millimetres. The body
//  corners form a SQUARE (body_size x body_size) and the four sides are
//  built from ONE connector profile, so pieces tile in an H/V checkerboard
//  with pitch = body_size.
//
//  The non-tab part of each side is a circular arc whose radius equals the
//  width between two body corners (body_size): the right side bows INWARD
//  along that arc, and the mirrored top side bulges OUTWARD along the same
//  circle.  The oval tab is smoothly blended into that side arc with a
//  tangent concave fillet (root_blend); the socket is the mirror image.
//
//  How the shape is constructed (the 1/8-profile mirror chain):
//    1. Model ONE building curve C: the right half-side, from the tab tip
//       on the horizontal midline (y = 0) up to the corner-blend tangency
//       point Pc, where A = body_size / 2.
//       C = oval tab arc -> tangent root-blend fillet -> circular side arc
//           of radius body_size.
//    2. Mirror C across the diagonal line y = x:  (x, y) -> (y, x).
//       This lays the same half-connector on the top side (still a bump).
//    3. Mirror that across the horizontal line y = A ("height to corner",
//       the line through the square's virtual top corners):
//       (x, y) -> (x, 2*A - y).  This turns the bump into the socket and
//       turns the inward waist arc into the outward expanding arc.
//       Together steps 2+3 are (x, y) -> (y, 2*A - x).
//    4. Join the right side arc to the mirrored top socket arc with a
//       circular corner blend of radius corner_radius, tangent to both
//       arcs.  That gives the +X,+Y quadrant (no kink at either end).
//       With corner_radius = 0 the blend vanishes: the side arc and the
//       socket arc meet at the square corner (BODY_A, BODY_A), so the
//       four body corners are sharp (square) corners.
//    5. Mirror the quadrant across the Y axis and across the X axis to get
//       the full piece (tabs on left/right, sockets on top/bottom).
//
//  Why step 2+3 matters: the right side is x_C, the top side is
//  (y_C, 2*A - x_C).  Rotating the top socket by 90 degrees reproduces the
//  right tab profile exactly, so in a 2D lattice a tab seats in its
//  neighbour's socket along the whole curve, with uniform clearance.
//
//  Clearance is a true 2D offset: the whole printed outline is eroded
//  inward by clearance/2. That shrinks the tabs and grows the sockets
//  uniformly along every curve (including the overhanging roots and lips).
//  At a lattice pitch of body_size the printed tab and socket are separated
//  by `clearance`, and a printed piece against a nominal (real) piece gets
//  clearance/2. A positive echoed snap interference means the socket mouth
//  is narrower than the tab oval, so the lips wrap past the widest part of
//  the oval and grip it. Clearance reduces that snap by 2 * clearance.
//
//  The defaults are a fit of this profile to "puzzle piece.jpg" (using one
//  shared profile for both tab and socket and enforcing a square body).
//  They are a starting point: measure a real piece with calipers and
//  replace them. See "How to measure" at the bottom of this file.
// =====================================================================


/* [Measured piece dimensions] */

// Side length of the square formed by the four body corners (shoulder to
// shoulder, left to right and top to bottom). Does NOT include the tabs.
// The non-tab side arcs also use this value as their radius.
body_size = 8.40;

// Radius of the circular corner blend that joins the concave side arc to
// the convex socket-side arc (all four corners). Set to 0 for sharp
// (square) corners: the side arc and the socket arc then meet at the
// square corner (body_size/2, body_size/2) with no rounded corner.
corner_radius = 0;

// How far the circular body side bows INWARD from the shoulder line at its
// deepest point. The top side bows OUTWARD by the same amount, which is
// what lets the tab side and socket side lock into a 2D lattice.
// Waist width = body_size - 2 * waist_pinch.
waist_pinch = 0.2255;

// Height of the oval side tab, measured along the side of the piece
// (perpendicular to the protrusion direction).
tab_height = 2.26;

// Outward depth of the oval side tab, measured along the protrusion
// direction. The oval centre sits at tab_protrusion - tab_depth/2.
tab_depth = 1.41;

// How far the tip of the oval sticks OUT past the body shoulder line.
// MUST be more than tab_depth/2 so the oval centre lies outside the body
// and the socket lips wrap past the oval's widest part.
// MUST be less than tab_depth so the oval still overlaps the body.
// Overall width = body_size + 2 * tab_protrusion.
tab_protrusion = 1.23;

// Radius of the concave fillet that softly blends the oval tab into the
// circular side arc. 0 = sharp intersection. A larger blend looks softer,
// but it widens the socket mouth and reduces the snap interference (watch
// the echoed value). With the circular side arc, 0.12 - 0.16 gives a soft
// root while keeping a useful grip.
root_blend = 0.14;

// Thickness of the piece (calipers, flat to flat).
thickness = 2.00;


/* [3D print fit] */

// Total gap between a printed tab and its matching socket. The whole
// printed outline is eroded inward by clearance/2 (a true 2D offset), so
// tabs shrink and sockets grow uniformly all the way around, including
// the curved root/lip overhangs. At a lattice pitch of body_size the gap
// between mating printed edges is `clearance` in every direction.
// NOTE: clearance also reduces the snap interference by 2 * clearance
// (watch the echoed value; if it goes negative, reduce root_blend or
// increase tab_height/tab_protrusion/tab_depth).
clearance = 0.04;

// Chamfer on the top and bottom edges. 0 = straight vertical walls.
edge_chamfer = 0.00; // 0.2

// Curve smoothness for rendering.
$fn = 64; // [24:12:128]


/* [Preview mode] */

// single  = one piece, ready to export as STL
// pair    = two mated pieces (tab in socket)
// quad    = 2 x 2 mated checkerboard
// profile = flat 2D outline only
// quarter = flat 2D outline of one +X,+Y quadrant
part = "single"; // [single, pair, quad, profile, quarter]


/* [Derived values - do not edit] */

BODY_A       = body_size / 2;
TAB_A        = tab_height / 2;            // tangential (along-side) semi-axis
TAB_B        = tab_depth / 2;             // outward semi-axis
TAB_H        = tab_protrusion - TAB_B;    // oval centre outside shoulder line
RC_PRINT     = max(0, corner_radius - clearance / 2);
PITCH        = body_size;                 // lattice pitch (shoulder to shoulder)

// --- Circular body side + corner blend geometry ------------------------
function clamp(v, lo, hi) = min(max(v, lo), hi);
function hypot2(x, y) = sqrt(x * x + y * y);
// Smallest signed turn from angle a to angle b, in (-180, 180] degrees.
function signed_delta(a, b) =
    let (d = b - a) d > 180 ? d - 360 : (d < -180 ? d + 360 : d);

function ellipse_g(th, a, b)  = sqrt(pow(cos(th) / b, 2) + pow(sin(th) / a, 2));
function ellipse_nx(th, a, b) = (cos(th) / b) / ellipse_g(th, a, b);
function ellipse_ny(th, a, b) = (sin(th) / a) / ellipse_g(th, a, b);

// Remove consecutive duplicate points. Needed when the corner blend
// vanishes (corner_radius = 0): the side arc and the socket arc then meet
// at the same square corner point.
function dedupe(l) =
    let (n = len(l))
        [for (i = [0 : n - 1])
            if (i == 0 || (l[i][0] != l[i-1][0] || l[i][1] != l[i-1][1]))
                l[i]];

// The non-tab side is a circle of radius SIDE_R = body_size.  Its centre
// sits outside the body, so its inward-facing arc passes through
// (BODY_A - waist_pinch, ARC_CY) at its deepest point.
SIDE_R       = body_size;
SIDE_D       = sqrt(2 * SIDE_R * waist_pinch
                    - waist_pinch * waist_pinch
                    + corner_radius * corner_radius);
ARC_CX       = BODY_A + (SIDE_R - waist_pinch);
ARC_CY       = BODY_A - SIDE_D;

// Corner blend: choose its centre so a circle of radius corner_radius is
// tangent to the right side circle at Pc and to the mirrored top circle at
// M(Pc) = (Pc.y, 2*BODY_A - Pc.x).  Solving the two tangency conditions
// gives the vector u = Pc - side-centre in closed form.
CORNER_ALPHA = (SIDE_R + corner_radius) / SIDE_R;
CORNER_BETA  = (SIDE_R - corner_radius) / SIDE_R;
CORNER_DEN   = CORNER_ALPHA * CORNER_ALPHA + CORNER_BETA * CORNER_BETA;
ARC_OX       = SIDE_R - waist_pinch;      // side centre relative to (A, A)
ARC_OY       = -SIDE_D;
ARC_UX       = (CORNER_ALPHA * (ARC_OY - ARC_OX)
                - CORNER_BETA * (ARC_OX + ARC_OY)) / CORNER_DEN;
ARC_UY       = (CORNER_BETA * (ARC_OX - ARC_OY)
                - CORNER_ALPHA * (ARC_OX + ARC_OY)) / CORNER_DEN;
CORNER_P     = [ARC_CX + ARC_UX, ARC_CY + ARC_UY];
CORNER_CENTER = [ARC_CX + CORNER_ALPHA * ARC_UX,
                 ARC_CY + CORNER_ALPHA * ARC_UY];
CORNER_PT    = [CORNER_P[1], 2 * BODY_A - CORNER_P[0]];
CORNER_ANG_P = atan2(CORNER_P[1]  - CORNER_CENTER[1],
                     CORNER_P[0]  - CORNER_CENTER[0]);
CORNER_ANG_T = atan2(CORNER_PT[1] - CORNER_CENTER[1],
                     CORNER_PT[0] - CORNER_CENTER[0]);
CORNER_DANG  = signed_delta(CORNER_ANG_P, CORNER_ANG_T);

// --- Oval tab + tangent root-blend fillet ------------------------------
TAB_XC = BODY_A + TAB_H;                  // oval centre x on the midline

function oval_x(th) = TAB_XC + TAB_B * cos(th);
function oval_y(th) = TAB_A * sin(th);

// Where the bare oval crosses the circular side arc (used when
// root_blend = 0, and as the upper bracket for the fillet solve).
function body_gap(th) =
    hypot2(oval_x(th) - ARC_CX, oval_y(th) - ARC_CY) - SIDE_R;

function solve_body_theta(lo, hi, iter) =
    iter <= 0 ? (lo + hi) / 2
    : let (mid = (lo + hi) / 2)
      body_gap(mid) < 0
          ? solve_body_theta(mid, hi, iter - 1)
          : solve_body_theta(lo, mid, iter - 1);

THETA0 = solve_body_theta(90, 180, 52);

// Fillet centre (on the empty side of the oval) for oval angle th.
function root_cx(th) = oval_x(th) + root_blend * ellipse_nx(th, TAB_A, TAB_B);
function root_cy(th) = oval_y(th) + root_blend * ellipse_ny(th, TAB_A, TAB_B);

// Tangency condition between the root fillet circle and the side circle:
// the fillet circle (radius root_blend) sits inside the side circle
// (radius SIDE_R), so the distance between centres is SIDE_R - root_blend.
function root_gap(th) =
    hypot2(root_cx(th) - ARC_CX, root_cy(th) - ARC_CY)
    - (SIDE_R - root_blend);

function solve_root_theta(lo, hi, iter) =
    iter <= 0 ? (lo + hi) / 2
    : let (mid = (lo + hi) / 2)
      root_gap(mid) < 0
          ? solve_root_theta(mid, hi, iter - 1)
          : solve_root_theta(lo, mid, iter - 1);

// Oval tangency angle of the root blend (or the bare crossing if f = 0).
THETA_T = root_blend > 0.0001
    ? solve_root_theta(90 + 1e-7, THETA0 - 1e-7, 52)
    : THETA0;

PX_T = oval_x(THETA_T);
PY_T = oval_y(THETA_T);
NX_T = ellipse_nx(THETA_T, TAB_A, TAB_B);
NY_T = ellipse_ny(THETA_T, TAB_A, TAB_B);

// Root fillet centre (equals the oval tangency point when f = 0).
Q_ROOT_X = root_blend > 0.0001 ? PX_T + root_blend * NX_T : PX_T;
Q_ROOT_Y = root_blend > 0.0001 ? PY_T + root_blend * NY_T : PY_T;

// Where the root blend (or bare oval) meets the circular side arc.
BODY_T_X = ARC_CX + SIDE_R * (Q_ROOT_X - ARC_CX) / (SIDE_R - root_blend);
BODY_T_Y = ARC_CY + SIDE_R * (Q_ROOT_Y - ARC_CY) / (SIDE_R - root_blend);
Y_F      = BODY_T_Y;

ROOT_ANG_P = atan2(PY_T - Q_ROOT_Y, PX_T - Q_ROOT_X);
ROOT_ANG_B = atan2(BODY_T_Y - Q_ROOT_Y, BODY_T_X - Q_ROOT_X);
ROOT_DANG  = signed_delta(ROOT_ANG_P, ROOT_ANG_B);

// Side-arc angles: from the root tangency point clockwise to the corner
// tangency point (both lie on the left branch of the side circle).
ANG_PB    = atan2(BODY_T_Y - ARC_CY, BODY_T_X - ARC_CX);
ANG_PC    = atan2(CORNER_P[1] - ARC_CY, CORNER_P[0] - ARC_CX);
BODY_DANG = signed_delta(ANG_PB, ANG_PC);

SOCKET_MOUTH_WIDTH  = 2 * Y_F;                    // nominal (zero clearance)
SNAP_NOMINAL        = tab_height - SOCKET_MOUTH_WIDTH;
// Eroding the printed outline by clearance/2 shrinks the oval height by
// clearance and widens the socket mouth by clearance.
SNAP_INTERFERENCE   = SNAP_NOMINAL - 2 * clearance;
// Percentage of the oval lying outside the shoulder line.
TAB_PAST_PCT       = 100 * (0.5 + asin(clamp(TAB_H / TAB_B, -1, 1)) / 180);


echo(str("body: square ", body_size, " x ", body_size,
         "  corner blend radius ", corner_radius,
         "  waist width ", body_size - 2 * waist_pinch,
         "  overall ", body_size + 2 * tab_protrusion, " wide (tip to tip) x ",
         body_size + 2 * waist_pinch, " tall (stretch to stretch)"));
echo(str("tab oval: height ", tab_height, " along side, depth ", tab_depth,
         " outward, protrusion ", tab_protrusion,
         " (centre offset ", TAB_H, " outside shoulder, ",
         TAB_PAST_PCT, "% of oval area past shoulder)"));
if (corner_radius > 0)
    echo(str("side arc: radius ", SIDE_R, " (= body_size)  centre (",
             ARC_CX, ", ", ARC_CY, ")  corner blend centre (",
             CORNER_CENTER[0], ", ", CORNER_CENTER[1], ")"));
else
    echo(str("side arc: radius ", SIDE_R, " (= body_size)  centre (",
             ARC_CX, ", ", ARC_CY, ")  sharp square corner (",
             BODY_A, ", ", BODY_A, ")"));
echo(str("root blend radius: ", root_blend,
         "  -> fillet meets side arc at y = ", Y_F));
echo(str("socket mouth: nominal ", SOCKET_MOUTH_WIDTH,
         " mm, printed about ", SOCKET_MOUTH_WIDTH + clearance,
         " mm; printed tab height about ", tab_height - clearance,
         " mm  ->  snap interference ", SNAP_INTERFERENCE,
         SNAP_INTERFERENCE > 0
             ? " mm (lips GRIP the tab)"
             : " mm (WARNING: no grip, mouth is too wide)"));
echo(str("mating grid pitch: ", PITCH, " mm (x and y)"));


// --- Parameter checks --------------------------------------------------
assert(body_size > 0, "body_size must be > 0");
assert(corner_radius >= 0 && corner_radius < body_size / 2,
       "corner_radius must be >= 0 and smaller than body_size / 2");
assert(waist_pinch >= 0 && waist_pinch < body_size / 2,
       "waist_pinch must be >= 0 and smaller than body_size / 2");
assert(tab_height > 0 && tab_depth > 0 && tab_protrusion > 0,
       "tab_height, tab_depth and tab_protrusion must be > 0");
assert(tab_protrusion > TAB_B,
       str("tab_protrusion (", tab_protrusion,
           ") must be larger than tab_depth/2 (", TAB_B,
           "): the oval centre has to sit outside the shoulder so the socket wraps past the equator"));
assert(tab_protrusion < tab_depth,
       str("tab_protrusion (", tab_protrusion,
           ") must be smaller than tab_depth (", tab_depth,
           ") so the oval still overlaps the body"));
assert(root_blend >= 0, "root_blend cannot be negative");
assert(root_blend < 0.0001 || root_blend < 0.95 * TAB_H,
       str("root_blend (", root_blend, ") must be smaller than 0.95 * oval centre offset (",
           0.95 * TAB_H, "); reduce root_blend or increase tab_protrusion / reduce tab_depth"));
assert(Y_F > 0.05 && Y_F < CORNER_P[1] - 0.02,
       str("the side arc between root blend (y=", Y_F, ") and corner blend (y=",
           CORNER_P[1], ") is too short; reduce root_blend or waist_pinch"));
if (corner_radius > 0)
    assert(CORNER_DANG > 1 && CORNER_DANG < 179,
           str("corner blend arc span is ", CORNER_DANG, " deg; adjust corner_radius or waist_pinch"));
assert(SNAP_INTERFERENCE > 0,
       str("printed snap interference is ", SNAP_INTERFERENCE,
           " mm (nominal tab_height - socket_mouth = ", SNAP_NOMINAL,
           " mm, minus 2 * clearance = ", 2 * clearance,
           " mm): reduce clearance or root_blend, or increase tab_height / tab_protrusion / tab_depth"));
assert(clearance >= 0, "clearance cannot be negative");
assert(RC_PRINT >= 0, "clearance is too large for corner_radius");
assert(thickness > 0, "thickness must be > 0");
assert(edge_chamfer >= 0, "edge_chamfer cannot be negative");


// =====================================================================
//  One building curve C (the "1/8" half-connector, right side)
//  Nominal (zero-clearance) points from tab tip on y=0 up to the corner
//  blend tangency point CORNER_P, ordered TIP -> CORNER TANGENCY.
// =====================================================================
function profile_points(n_ell, n_fil, n_body) =
    concat(
        // 1. outer arc of the oval tab, from tip (th = 0) to root tangency
        [for (i = [0 : n_ell])
            let (th = THETA_T * i / n_ell)
            [oval_x(th), oval_y(th)]],
        // 2. concave root blend (omitted when root_blend = 0); tangent to
        //    both the oval and the circular side arc
        root_blend > 0.0001
            ? [for (i = [1 : n_fil])
                let (ang = ROOT_ANG_P + ROOT_DANG * i / n_fil)
                [Q_ROOT_X + root_blend * cos(ang),
                 Q_ROOT_Y + root_blend * sin(ang)]]
            : [],
        // 3. circular body side of radius SIDE_R = body_size, from the
        //    root tangency point to the corner blend tangency point Pc
        [for (i = [1 : n_body])
            let (ang = ANG_PB + BODY_DANG * i / n_body)
            [ARC_CX + SIDE_R * cos(ang), ARC_CY + SIDE_R * sin(ang)]]
    );


// =====================================================================
//  Mirror chain -> full outline polygon
// =====================================================================

// Resolution counts derived from $fn.
function qpts(fn) =
    quarter_points(
        max(10, ceil(fn * THETA_T / 360)),   // oval arc
        max(4,  ceil(fn / 8)),               // root fillet
        max(8,  ceil(fn / 4)),               // circular body side
        corner_radius > 0 ? max(6, ceil(fn / 8)) : 0   // corner blend arc (none if corner_radius = 0)
    );

// Nominal quadrant (+X, +Y), ordered from right tab tip -> corner blend ->
// socket bottom (clearance is applied afterwards as an inward offset):
//   right side  = building curve C
//   corner      = arc of radius corner_radius, tangent to the right side
//                 arc at CORNER_P and to the top socket arc at CORNER_PT
//   top socket  = diagonal mirror of C, then mirror across y = BODY_A:
//                 (x, y) -> (y, 2*BODY_A - x)
function quarter_points(n_ell, n_fil, n_body, n_corner) =
    let (C0 = profile_points(n_ell, n_fil, n_body),
         N0 = len(C0),
         // With no corner blend (corner_radius = 0) the side arc's last
         // point is replaced by the exact square corner (BODY_A, BODY_A).
         // The socket list then starts at that same point (i = N0 - 1).
         C = corner_radius > 0 ? C0
             : concat([for (i = [0 : N0 - 2]) C0[i]],
                      [[BODY_A, BODY_A]]),
         N = len(C),
         // With no corner blend the socket list starts at the square
         // corner (i = N - 1) instead of skipping it (i = N - 2).
         top_first = corner_radius > 0 ? N - 2 : N - 1)
    dedupe(
        concat(
            // right half: oval tab + root blend + circular side arc
            C,
            // rounded corner blend (first point duplicates CORNER_P)
            n_corner > 0
                ? [for (i = [1 : n_corner])
                    let (ang = CORNER_ANG_P + CORNER_DANG * i / n_corner)
                    [CORNER_CENTER[0] + corner_radius * cos(ang),
                     CORNER_CENTER[1] + corner_radius * sin(ang)]]
                : [],
            // top half: socket profile, from CORNER_PT back to socket bottom
            [for (i = [top_first : -1 : 0])
                let (p = C[i])
                [p[1], 2 * BODY_A - p[0]]]
        )
    );

// Full outline: mirror the quadrant across the Y axis, then across the
// X axis. Ordered counter-clockwise starting at the right tab tip.
function full_outline(Q) =
    let (N = len(Q))
    concat(
        Q,
        [for (i = [N - 2 : -1 : 1]) [-Q[i][0],  Q[i][1]]],
        [for (i = [1 : N - 2])     [-Q[i][0], -Q[i][1]]],
        [for (i = [N - 2 : -1 : 1]) [ Q[i][0], -Q[i][1]]]
    );


// =====================================================================
//  2D outlines
// =====================================================================
// Nominal outline (exact measured geometry, zero clearance).
module piece_2d_nominal() {
    polygon(points = full_outline(qpts($fn)));
}

// Printed outline: the nominal outline eroded inward by clearance/2.
// Eroding shrinks every convex part (tabs) and enlarges every concave part
// (sockets) by the same normal distance, including the overhanging lips.
module piece_2d_printed() {
    if (clearance > 0.0001)
        offset(delta = -clearance / 2) piece_2d_nominal();
    else
        piece_2d_nominal();
}

// Printed outline (kept as the old name used by the 3D builder).
module piece_2d() {
    piece_2d_printed();
}

// Nominal building quadrant (+X, +Y), before clearance erosion.
module piece_quadrant_2d() {
    polygon(points = qpts($fn));
}

// Printed +X,+Y quadrant (for the "quarter" preview mode).
module piece_printed_quadrant_2d() {
    intersection() {
        piece_2d_printed();
        translate([0, 0])
            square([BODY_A + tab_protrusion + 2, BODY_A + waist_pinch + 2]);
    }
}


// =====================================================================
//  3D piece (flat on z = 0, extrusion height = thickness)
// =====================================================================
module piece_3d() {
    // limit the chamfer so it cannot eat through thin tabs or sockets
    c_max = min(thickness / 2 - 0.01,
                0.45 * TAB_B,
                0.45 * Y_F,
                0.9 * RC_PRINT);
    c = min(edge_chamfer, c_max);

    if (c <= 0.001) {
        linear_extrude(height = thickness) piece_2d();
    } else {
        n = 4;          // slices per chamfer
        eps = 0.01;     // tiny overlap to keep the union watertight

        // bottom chamfer: inset shrinks from c at z = 0 to 0 at z = c
        for (i = [0 : n - 1]) {
            z0 = c * i / n;
            z1 = c * (i + 1) / n;
            inset = c * (1 - (i + 0.5) / n);
            translate([0, 0, z0])
                linear_extrude(height = z1 - z0 + eps)
                    offset(delta = -inset) piece_2d();
        }
        // straight middle section
        translate([0, 0, c])
            linear_extrude(height = thickness - 2 * c + 2 * eps) piece_2d();
        // top chamfer: inset grows from 0 at z = thickness - c to c at the top
        for (i = [0 : n - 1]) {
            z0 = thickness - c + c * i / n;
            z1 = thickness - c + c * (i + 1) / n;
            inset = c * (1 - (i + 0.5) / n);
            translate([0, 0, z0 - eps])
                linear_extrude(height = z1 - z0 + eps)
                    offset(delta = -inset) piece_2d();
        }
    }
}


// =====================================================================
//  Orientations and preview layouts
// =====================================================================

// "H" piece: tabs left/right, sockets top/bottom (the photo orientation).
module piece_h() {
    piece_3d();
}

// "V" piece: identical part rotated 90 degrees, tabs top/bottom.
module piece_v() {
    rotate([0, 0, 90]) piece_3d();
}

if (part == "single") {
    piece_h();
} else if (part == "profile") {
    piece_2d();
} else if (part == "quarter") {
    piece_printed_quadrant_2d();
} else if (part == "pair") {
    // H piece, with a V piece mated on its right side
    color("#e8b62a") piece_h();
    color("#3f8fd6") translate([PITCH, 0, 0]) piece_v();
} else if (part == "quad") {
    // 2 x 2 checkerboard: H V / V H
    color("#e8b62a") piece_h();
    color("#3f8fd6") translate([PITCH, 0, 0]) piece_v();
    color("#56a868") translate([0, PITCH, 0]) piece_v();
    color("#d95f55") translate([PITCH, PITCH, 0]) piece_h();
} else {
    echo("Unknown 'part' value; use single, pair, quad, profile or quarter.");
}


// =====================================================================
//  How to measure a real piece (calipers, millimetres)
// =====================================================================
//
//  1. thickness       -> 'thickness'
//  2. body_size       -> distance between opposite body corners/shoulders,
//                        left-to-right and top-to-bottom. The four body
//                        corners should form a square; use the average.
//  3. corner_radius   -> radius of a rounded shoulder corner.
//                        Set 0 for sharp (square) corners.
//  4. tab_height      -> height of one oval tab along the side of the piece
//                        (across its widest part).
//  5. tab_depth       -> outward depth of the oval tab, tip to the point
//                        where the oval would end inside the body.
//  6. tab_protrusion  -> how far the tab tip sticks out past the body's
//                        shoulder line.
//     Required: tab_depth/2 < tab_protrusion < tab_depth.
//     Overall width = body_size + 2 * tab_protrusion.
//  7. waist_pinch     -> (body_size - width of the body side midway between
//                        tab and corner) / 2. Set 0 for a straight side.
//     The top/bottom socket side stretches outward by the same amount,
//     so overall height = body_size + 2 * waist_pinch.
//  8. root_blend      -> soft blend radius where the oval joins the body.
//     Start at 0.05 - 0.10. Increase for a softer look, but watch the echoed
//     "snap interference": it must stay positive so the socket lips grip
//     the oval. If it goes negative, reduce root_blend or increase
//     tab_height / tab_protrusion / tab_depth.
//  9. clearance       -> print fit gap. The socket is generated as the exact
//                        complement of the tab (+ clearance), so there are no
//                        separate socket dimensions to measure. For printing
//                        start around 0.08 - 0.15; tune from test prints.
//
//  Using the default "part" values:
//    part = "single"  -> export STL for printing (lies flat on z=0)
//    part = "pair"    -> check tab-in-socket fit of two printed pieces
//    part = "quad"    -> 2x2 checkerboard fit check (pitch = body_size)
//    part = "profile" -> 2D outline (DXF/SVG export)
//    part = "quarter" -> one +X,+Y quadrant (2D)
// =====================================================================
