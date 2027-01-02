//////////////////////////////////////////////////////////////////////
// LibFile: bottlecaps.scad
//   Threaded bottle necks, mating caps, and adapters for beverage bottles and jars.
// Includes:
//   include <BOSL2/std.scad>
//   include <BOSL2/bottlecaps.scad>
// FileGroup: Threaded Parts
// FileSummary: Bottle and jar caps, necks, specifications, and adapters.
//////////////////////////////////////////////////////////////////////


_BOSL2_BOTTLECAPS = is_undef(_BOSL2_STD) && (is_undef(BOSL2_NO_STD_WARNING) || !BOSL2_NO_STD_WARNING) ?
       echo("Warning: bottlecaps.scad included without std.scad; dependencies may be missing\nSet BOSL2_NO_STD_WARNING = true to mute this warning.") true : true;

include <threading.scad>
include <structs.scad>

// Section: Bottle Threading Standards
//   Bottle necks for a wide range of glass and plastic bottles have threadings defined
//   by numerous different standards. Typically the standards specify the neck geometry
//   but do not specify the mating cap geometry, which is often proprietary to individual manufacturers.
//   The BOSL2 library provides bottle neck models based on the published standards
//   and mating caps designed for BOSL2 to fit with the bottle necks.
//   The including threading designs feature continuous single and multi-start threads that
//   mate to continuous threaded caps.  Bottles whose metal lids have lugs instead of threads
///  use different standards and are not supported.  
//   .
//   You can use the standard designs as provided, or you can start with a standard
//   and make modifications.  The basic interface is through {{bottle_neck()}}, {{bottle_cap()}}
//   and {{bottle_adapter()}}, which joins any combination of two cap or neck ends.  More general designs or adjustments
//   to the built-in designs are possible using {{bottle_neck_spec()}} and {{bottle_cap_spec()}},
//   or using {{generic_bottle_cap()}} and {{generic_bottle_neck()}}.  
// Subsection: Bottle Neck Anatomy
//   The mouth is the opening at the top of the neck. Its rim and nearby surfaces provide the sealing
//   contact for a cap or liner.  The thread crest is the tip of a ridge and the root is where the
//   thread joins the neck or cap wall.
//   .
//   The support ring is a flange below the threads used to support and handle the container
//   during manufacturing and filling.  The tamper bead is a ridge below the threads and above the support
//   ring if one is present.  
//   A tamper-evident cap may have a drop band positioned below the tamper bead and connected to the
//   cap by small breakable bridges.
//   On first opening, the tamper bead prevents the drop band from rising with the cap, breaking
//   the bridges and leaving the band on the neck below the tamper bead. 
//   Not all bottles have these features.  When a neck design specifies a support ring or tamper
//   bead, the model includes these features, but you can suppress them with `support=false` or `tamper=false`.
//   .
//   Vent slots interrupt the threads to allow gas to escape before the cap disengages
//   from the threads. They are commonly found on bottles intended for carbonated beverages.
//   You can suppress them with `vents=false`.
// Figure(3D,Big,NoAxes,VPR=[72,0,0],VPT=[18,0,12],VPD=150,ColorScheme=Tomorrow): Neck anatomy. The cap's tamper-evident band is a separate closure component.
//   $fn = 72;
//   $vpr = [72,0,0];
//   $vpt = [18,0,12];
//   $vpd = 150;
//   recolor("LightSteelBlue") bottle_neck("pco1881",anchor=BOTTOM);
//   module anatomy_label(p,q,label) {
//       recolor("green") {
//           hull() {
//               translate(p) sphere(r=.14,$fn=12);
//               translate(q) sphere(r=.14,$fn=12);
//           } recolor("blue")
//           translate(q+[1,0,0]) xrot(90)
//               linear_extrude(.08) text(label,size=1.8,font="Arial",valign="center");
//       }
//   }
//   anatomy_label([7,-9,21.6],[25,-22,27],"Mouth / sealing lip");
//   anatomy_label([13.3,-5,17.2],[25,-22,21],"Thread ridge");
//   anatomy_label([5.8,-11.5,17.8],[25,-22,15],"Vent slot");
//   anatomy_label([10,-5,11.4],[25,-22,9],"Tamper bead");
//   anatomy_label([15,-5,5.6],[25,-22,3],"Support ring");
// Subsection: CETIE and EN Beverage Bottle Threading
//   These threadings are common on PET plastic bottles for water, juice, soft drinks and other beverages.
//   Many use two or three start threads for rapid opening and closing with a partial turn.  The threads
//   typically have a rounded asymmetric profile, and the necks have a tamper bead and a support ring.
//   The specifications are published by the Centre International Technique de l’Embouteillage (CETIE)
//   or as European Standards (EN).  You can specify these thread types using
//   the standard document identifier or using a name based on its outer diameter, inner diameter
//   and number of starts.
// Subsection: PCO Beverage Bottle Threading
//   The PCO (Plastic Closure Only) family of threadings was developed for PET bottles containing
//   carbonated beverages and using tamper-evident plastic caps (in contrast to earlier
//   standards using metal caps).  The threads have vent
//   slots to allow pressure to escape during opening.  The BOSL2 library supports two
//   widely used 28mm designs, PCO1810 and PCO1881, whose specifications
//   are published by the International Society of Beverage Technologists (ISBT)
//   in drawings 1165362-2 and 3784253-21.  See
//   [ISBT Threadspecs catalog](https://www.isbt.com/resources/isbt-threadspecs).
//   The PCO1881 standard specifies a shorter, lighter-weight design compared to PCO1810.
//   Both use a wider lip above the thread-root cylinder. Mating cap tips must leave room to pass over
//   that lip. The PCO1810 standard specifies a gradual transition at the upper end of the thread, which is
//   approximated in the model by clipping the thread.  
// Subsection: PCF Threading
//   The [ISBT PCF hot-fill drawings](https://www.isbt.com/resources/isbt-threadspecs) describe
//   necks used with beverage closures, including juice, fruit-drink,
//   tea, and sports-drink packaging. They have nominal diameters of 33mm, 38mm and 43mm.
//   Most of these designs use two-start threads with asymmetric profiles
//   having 10° locking flanks and either 30° or 45° trailing flanks.
//   The PCF-38P-4 design uses a single-start thread.
//   .
//   The drawings specify the threads and tamper bead but allow manufacturer-specific
//   geometry below the bead. The models use a straight tube in this region.
// Subsection: SPI Threading
//   These general purpose single start threadings are widely used on glass and plastic bottles for food, cosmetics,
//   pharmaceuticals and household products.  The threadings are identified by a nominal thread
//   diameter in millimeters followed by a series number, e.g. 28-410.
//   The SPI (Society of the Plastics Industry) SP-400, SP-410, and SP-415 drawings are available in the
//   [ISBT catalog](https://www.isbt.com/resources/isbt-threadspecs). The SP-425 and SP-444 threads
//   are described in ASTM D2911-94.
//   The 400 series has one turn, 410 has one and a half turns, and 415 has two turns. The longer series have taller necks.
//   The 425 series is a compact threading for the 13 mm and 15 mm necks and the 444 series is a taller threading compared
//   to the 400 series, with 1.125 turns.  The SP-444A series, which has a pouring lip, is not supported.
//   .
//   The standard specifies two thread forms, L and M.  The L thread form is symmetric with 30° flanks, which is listed
//   as a "general purpose" thread for plastic or metal closures.  
//   The M form is a modified buttress form, with a 45° trailing flank and a 10° locking flank, which is
//   listed for plastic closures. It may be possible 
//   for caps and necks with mismatched forms to mate, but ideally the cap and neck should have the same thread form.
// Subsection: Mason Jars and GPI Glass Threading
//   The Glass Packaging Institute (GPI) specifies thread forms for glass bottles, including
//   the home canning Mason Jar thread form.  Like the SPI threading, these threads have
//   a diameter and a series number.  The BOSL2 library supports the 460 series for home-canning Mason
//   jars and the 450 series, which is described in the standard
//   as "Deep continuous thread".   The dimensions for these
//   threadings are from GPI drawings 4536 and 4614.  The 460 series specifies the regular (70-460)
//   and wide mouth (86-460) Mason jar threadings.  The 70-450 thread is almost identical to 70-460,
//   so caps are likely to be interchangeable between these two, and container companies often
//   list mason jar caps as 70-450 or they add a G somewhere, possibly a reference to glass, and
//   offer 70G-450 or 70-450G cap.  Standards govern necks whereas caps are proprietary, so the cap
//   makers can do whatever they want.  The wide mouth mason threading has deeper threads than
//   the 86-450 threading, so caps are less likely to be interchangeable.  
//   .
//   For the 450 series only one thread profile is available for the 132 mm diameter.
//   For the other three sizes you can choose the "standard" profile, which is fully rounded,
//   or the B profile, which has a narrower thread with a flat crest and according to the standard
//   is "preferred for plastic closures".  The default is the standard profile.
//   For the 460 series, each size has two thread profiles.
//   The 70mm size has the A profile and the narrower B profile.  The 86mm size
//   has the wider D profile and narrower C profile.  The default chooses the wider profile,
//   A for 70mm and D for 86mm.  These profiles change the shape of the thread but do
//   not alter the thread pitch.
//   .
//   These necks use one full turn plus circular end tapers.  The standard does not specify
//   the neck ID: the default creates a 2mm neck wall under the threads.  The support ring is called
//   a "transfer bead" in these standards and as usual can be omitted with `support=false`.  
// Subsection: GF316 / GME21.00 Glass Threading
//   The CETIE GME21.00 standard follows the British Glass GF316 for continuous-thread glass
//   necks in sizes from 43mm to 90mm. These relatively tall necks are mainly intended for plastic caps and dry
//   products, particularly coffee.  These are single start threads with symmetric rounded profiles
//   and one full depth turn plus tapered ends.
// Subsection: Thread Taper Construction
//   Thread ends taper using a circular arc with two different specification methods.
//   You can give the radius of the circular arc used
//   for the taper with `lead_in_radius`.  The actual length is determined by the intersection point of the
//   taper circle with the thread root circle.  Many bottle threading standards specify tapering in this manner.
//   Alternatively, `lead_in` directly specifies the circumferential length of the taper and
//   the appropriate radius is computed for you.  
//   Positive `lead_in`  values extend the run, negative values taper within it, and zero disables tapering.
// Figure(2D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[0,0,0],VPT=[-3.5,2.5,0],VPD=178): The same taper specified by circumferential length (left) or circle radius (right). The yellow arc follows the taper.
//   $fn = 192;
//   $vpr = [0,0,0];
//   $vpt = [-3.5,2.5,0];
//   $vpd = 178;
//   
//   root_r = 30;
//   crest_r = 34;
//   taper_r = 12;
//   join_angle = 15;
//   cut_x = 20;
//   panel_spacing = 52;
//   font = "Arial";
//   
//   body_color = "LightSteelBlue";
//   thread_color = [0.27,0.46,0.65];
//   edge_color = "black";//[0.12,0.22,0.32];
//   circle_color = "yellow" ;//[1,1,0];//"yellow";//[1,1,1];
//   
//   function polar(r,a) = r*[cos(a),sin(a)];
//   
//   // The taper circle is internally tangent to the full-depth crest circle.
//   center_distance = crest_r-taper_r;
//   taper_angle = acos((root_r^2+center_distance^2-taper_r^2)
//                      /(2*root_r*center_distance));
//   end_angle = join_angle-taper_angle;
//   circle_center = polar(center_distance,join_angle);
//   join_point = polar(crest_r,join_angle);
//   root_crossing = polar(root_r,end_angle);
//   circle_end_angle = atan2(root_crossing.y-circle_center.y,
//                            root_crossing.x-circle_center.x);
//   root_cut_angle = acos(cut_x/root_r);
//   crest_cut_angle = acos(cut_x/crest_r);
//   
//   body_arc = arc(n=121,r=root_r,angle=[-root_cut_angle,root_cut_angle]);
//   crest_arc = arc(n=101,r=crest_r,angle=[crest_cut_angle,join_angle]);
//   taper_arc = arc(n=81,r=taper_r,cp=circle_center,
//                   angle=[join_angle,circle_end_angle]);
//   thread_edge = concat(crest_arc,taper_arc);
//   thread_outline = concat(thread_edge,
//       arc(n=101,r=root_r,angle=[end_angle,root_cut_angle]));
//   
//   for(panel=[0:1]) translate([(panel-.5)*panel_spacing-24,0]) {
//       recolor(body_color) polygon(body_arc);
//       recolor(thread_color) polygon(thread_outline);
//       recolor(edge_color) {
//           stroke(body_arc,width=.25,endcaps="butt");
//           stroke(thread_edge,width=.48,endcaps="butt");
//           for(p=[join_point,root_crossing]) translate(p) circle(r=.42);
//       }
//       if(panel==0) {
//           dim_r = root_r-2.6;
//           recolor("yellow")
//               for(p=[join_point,root_crossing])
//                   stroke([unit(p)*(dim_r-.8),p],width=.50,endcaps="butt");
//           recolor([1,1,0]) {
//               stroke(arc(n=61,r=dim_r,angle=[end_angle,join_angle]),
//                      width=.26,endcaps="arrow2",endcap_width=5.4,endcap_length=6.2);
//               recolor("black")translate([24.6,2.2])
//                   text("lead_in",size=3,font=font,halign="right",valign="center");
//           }
//       } else recolor(circle_color){
//           // Solid 200-degree arc, with the radius aimed at the taper.
//           stroke(arc(n=161,r=taper_r,cp=circle_center,angle=[-100,100]),
//                  width=.32,endcaps="butt");
//           recolor("black") stroke(taper_arc,width=.65,endcaps="butt");
//           radius_end = circle_center+polar(taper_r,(join_angle+circle_end_angle)/2);
//           stroke([circle_center,radius_end],width=.28,
//                  endcap1="butt",endcap2="arrow3",endcap_width2=5.5,endcap_length2=6.5);
//           translate(circle_center) circle(r=.46);
//           translate(circle_center+[-2.8,0])
//               recolor("black")text("lead_in_radius",size=3,font=font,halign="right",valign="center");
//       }
//   }
// Continues:
//   Tapering can be done in two ways: recession and scaling.  With `lead_in_shape="recession"` (the default)
//   the thread recedes progressively into its base without changing its shape.  This means that root rounding
//   gets buried.  Inspection of threads suggested that this was the typical form because thread crests
//   stayed the same width all the way to the base.  The alternative is  `lead_in_shape="scaling"` where the section
//   shrinks in height and width along the taper.  This tend to preserve root roundings and may
//   give a more attractive thread.  You can select either shape in combination with either length control method. 
//   .
// Figure(3D,Big,NoAxes,ColorScheme=Tomorrow,VPR=[75,0,0],VPD=165,VPT=[0,0,12]): Circular scaling (left) and recession (right), using the identical trapezoidal threads.
//   $fn=144;
//   for (i=[0:1])
//       right((i-.5)*42)
//           recolor("LightSteelBlue")
//               generic_bottle_neck(wall=2,neck_od=30,root_d=30,thread_od=36,
//                   height=22,pitch=10,flank_angle=30,turn_angle=180,thread_phase=-80,
//                   thread_top_gap=2,lip_r=.5,support_d=0,vents=false,
//                   lead_in_radius=12,lead_in_shape=i==0?"scaling":"recession");
// Figure(3D,Med,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,-31,13],VPD=65): Rounded Mason thread ends with recession show the root fillet disappearing at the taper. 
//   $fn=256;
//   $vpr=[72,0,0];
//   $vpt=[0,-31,13];
//   $vpd=65;
//   recolor("LightSteelBlue")
//       zrot(-90) bottle_neck("mason", lead_in_radius=8.5,
//           lead_in_shape="recession", anchor=BOTTOM);
// Figure(3D,Med,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,-31,13],VPD=65): Rounded Mason thread ends with scaling show the root fillet continuing into the taper.
//   $fn=256;
//   $vpr=[72,0,0];
//   $vpt=[0,-31,13];
//   $vpd=65;
//   recolor("LightSteelBlue")
//       zrot(-90) bottle_neck("mason", lead_in_radius=8.5,
//           lead_in_shape="scaling", anchor=BOTTOM);
// Subsection: Supported Types
//   With so many standards, it may be difficult to determine which ones matches a bottle
//   in hand.  The tables below may help identify the most likely candidates.
//   Measure the diameter over the thread crests and the neck ID just below the rounded mouth. Count
//   independent thread starts and determine how many turns (or degrees) the threads cover.
//   Pitch is the distance between adjacent threads.  Some standards specify this spacing in
//   threads per inch (TPI) instead.  Take note of vents in the threads on your bottle.
//   .
//   The quoted names and aliases below are accepted by the `type` argument of {{bottle_cap()}},
//   {{bottle_neck()}}, {{bottle_cap_spec()}}, and {{bottle_neck_spec()}}. The CETIE names have the form
//   `<thread OD>/<neck ID>-starts`.  This table is sorted by thread OD. All lengths are in millimeters. The height is
//   measured from the mouth of the bottle to the underside of the support ring.  
//   .
//   Type | Aliases | Thread OD | Root OD | Neck ID | Starts | Pitch / TPI | Vents | Height
//   ---- | ------- | --------- | ------- | ------- | ------ | ----------- | ----- | -------
//   `"25/22-3"` | `"gme30.39"` | 24.90 | 23.40 | 21.83 | 3 | 1.73 mm |  | 9.50
//   `"26/22-3"` | `"en16594"` | 25.84 | 24.24 | 21.74 | 3 | 2.167 mm |  | 12.00
//   `"26/22-1"` | `"gme30.40"` | 26.44 | 24.20 | 21.74 | 1 | 2.30 mm | 6 | 15.06
//   `"pco1881"` |  | 27.40 | 24.20 | 21.72† | 1 | 2.70 mm | 4 | 17.00
//   `"pco1810"` |  | 27.43 | 24.51 | 21.74 | 1 | 8 TPI | 4 | 21.00
//   `"29/25-3"` | `"en16592"`, `"29/25-3-standard"` | 29.40 | 27.60 | 25.10 | 3 | 2.167 mm |  | 12.60
//   `"29/25-3-light"` | `"gme30.44"` | 29.40 | 27.10 | 25.10 | 3 | 2.167 mm |  | 12.60
//   `"32/26-2"` | `"gme30.31"` | 31.80 | 29.30 | 26.50 | 2 | 2.70 mm | 4 | 15.85
//   `"32/27-2"` | `"gme30.36"` | 31.80 | 29.50 | 27.00 | 2 | 2.70 mm | 6 | 14.90
//   `"pcf-33p-1"` |  | 31.88 | 29.49 | 24.54 | 2 | 8 TPI |  |  |
//   `"pcf-38p-2"` |  | 37.06 | 34.67 | 29.72 | 2 | 8 TPI |  |  |
//   `"pcf-38p-4"` |  | 37.06 | 34.67 | 29.72 | 1 | 6 TPI |  |  |
//   `"37/32-2"` | `"gme30.29"` | 37.10 | 34.80 | 32.40 | 2 | 3.63 mm | 4 | 17.55
//   `"pcf-38p-1"` |  | 37.19 | 34.80 | unspecified‡ | 2 | 7 TPI |  |  |
//   `"38/33-3"` | `"gme30.25"` | 38.00 | 36.00 | 33.40 | 3 | 3.00 mm |  | 16.50
//   `"pcf-43p-1"` |  | 41.63 | 39.24 | unspecified‡ | 2 | 7 TPI |  |  |
//   `"47/41-3"` | `"gme30.43"` | 47.25 | 44.80 | 41.10 | 3 | 3.40 mm |  | 19.50
//   .
//   † PCO1881 ID is measured 4 mm below the mouth; the drawing also specifies 21.67 mm at 14 mm.
//   .
//   ‡ PCF-38P-1 and PCF-43P-1 leave the mouth ID to the manufacturer. Their model defaults are
//   30.00 mm and 34.00 mm respectively, with a cylindrical interior below the rounded lip.
//   .
//   The SP thread names have the form `sp<diam>-<series>` using the nominal diameter and the
//   series number.  For example, "sp20-410" has a nominal 20mm diameter and is series 410.
//   Series 400 defaults to one turn, 410 to 1.5 turns, 415 to two turns, and 444 to 1.125 turns.
//   Series 425 is specfiied as at least 2 turns with a bead or at least 1.5 turns without a bead.  The library
//   produces 2 turns by default in either case.  All of the SP forms have one start.  
//   Append L or M to specify the profile; L is the default.  Series 444 supports L only.
//   The table lists the supported diameters with their teeth per inch and the supported series.  
//   .
//   Nominal OD (mm) | Thread OD (mm) | TPI | Supported Series
//   --------------- | -------------- | --- | ----------------
//   13              | 12.90          | 12  | 415, 425
//   15              | 14.61          | 12  | 415, 425
//   18              | 17.68          | 8   | 400, 410, 415
//   20              | 19.69          | 8   | 400, 410, 415
//   22              | 21.69          | 8   | 400, 410, 415
//   24              | 23.67          | 8   | 400, 410, 415
//   24              | 23.67          | 6   | 444
//   28              | 27.38          | 6   | 400, 410, 415, 444
//   30              | 28.37          | 6   | 400
//   33              | 31.83          | 6   | 400, 415, 444
//   35              | 34.34          | 6   | 400
//   38              | 37.19          | 6   | 400, 444
//   40              | 39.75          | 6   | 400
//   43              | 41.63          | 6   | 400, 444
//   45              | 43.82          | 6   | 400, 444
//   48              | 47.12          | 6   | 400, 444
//   51              | 49.54          | 6   | 400
//   53              | 52.06          | 6   | 400, 444
//   56              | 54.04          | 6   | 444
//   58              | 56.05          | 6   | 400, 444
//   60              | 59.04          | 6   | 400
//   63              | 62.06          | 6   | 400, 444
//   66              | 65.06          | 6   | 400
//   70              | 69.05          | 6   | 400
//   70              | 69.91          | 4   | 444
//   73              | 72.30          | 6   | 444
//   75              | 73.55          | 6   | 400, 444
//   77              | 76.64          | 6   | 400
//   83              | 82.56          | 5   | 400, 444
//   89              | 88.73          | 5   | 400
//   100             | 99.56          | 5   | 400
//   110             | 109.56         | 5   | 400
//   120             | 119.55         | 5   | 400
//   .
//   The GPI threads all have one start and 4 tpi.   
//   The  optional profile suffixes supported by each type appear in the table.
//   They are explained in [Mason Jars and GPI Glass Threading](#subsection-mason-jars-and-gpi-glass-threading).
//   .
//   Type | Aliases | Suffix | Thread OD (mm) | Root OD (mm) | Height (mm)
//   ---- | ------- | ------ | -------------- | ------------ | -------------
//   `"gp70-460"`  | `"mason"` | A (default),B | 69.850 | 66.675 | 16.510
//   `"gp86-460"`  | `"mason-wide"` | C,D (default)  | 86.360 | 81.610 | 17.323
//   `"gp70-450"`  |  | B | 69.850 | 66.675 | 16.459
//   `"gp86-450"`  |  | B | 86.360 | 83.185 | 17.577
//   `"gp96-450"`  |  | B | 95.199 | 92.024 | 17.729
//   `"gp132-450"` |  |   | 131.267 | 127.254 | 19.787
//   .
//   Height is measured from the mouth to the upper surface of the support ring at the thread crest diameter.
//   The thread form for the 450 series is the standard form, which doesn't have a letter suffix. 
//   .
//   The GF316 bottles have single-start threads with one full depth turn plus tapered ends.
//   .
//   Type | Aliases | Thread OD (mm) | Root OD (mm) | Pitch (mm) 
//   ---- | ------- | -------------- | ------------ | ---------- 
//   `"gf316-43"` | `"gme21.00-43"` | 41.525 | 39.125 | 4.25 
//   `"gf316-48"` | `"gme21.00-48"` | 47.025 | 44.625 | 4.25 
//   `"gf316-53"` | `"gme21.00-53"` | 52.025 | 49.625 | 4.25 
//   `"gf316-58"` | `"gme21.00-58"` | 56.025 | 53.625 | 4.25 
//   `"gf316-60"` | `"gme21.00-60"` | 59.025 | 56.625 | 4.25 
//   `"gf316-66"` | `"gme21.00-66"` | 65.025 | 62.625 | 4.25 
//   `"gf316-70"` | `"gme21.00-70"` | 69.025 | 66.625 | 4.25 
//   `"gf316-80"` | `"gme21.00-80"` | 79.150 | 76.150 | 5.10 
//   `"gf316-83"` | `"gme21.00-83"` | 82.500 | 79.500 | 5.10 
//   `"gf316-90"` | `"gme21.00-90"` | 89.750 | 86.750 | 5.10 
// Subsection: Visual Index
//   The visual index below shows representives of every threading type at the same scale.  
// Figure(3D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,0,0],VPD=320): Beverage necks (Part 1/2): compact finishes and PCO
//   $fn = 128;
//   $vpr = [72,0,0];
//   $vpt = [0,0,0];
//   $vpd = 320;
//   types = ["25/22-3", "26/22-3", "26/22-1", "pco1810", "pco1881", "32/26-2"];
//   positions = [[-54, 21.6309], [0, 21.7468], [54, 21.94], [-54, -41.9534], [0, -41.9534], [54, -41.442]];
//   name_positions = [[-54, 15.5], [0, 15.5], [54, 15.5], [-54, -48.5], [0, -48.5], [54, -48.5]];
//   meta_positions = [[-54, 9], [0, 9], [54, 9], [-54, -55], [0, -55], [54, -55]];
//   // Placement coordinates are in the image plane; the necks remain upright.
//   supports = [undef, undef, undef, undef, undef, undef];
//   // Coordinates here are in the camera's image plane. The necks themselves stay upright.
//   for (i=[0:len(types)-1]) {
//       p = positions[i];
//       spec = bottle_neck_spec(types[i],support=undef);  
//       od = round(100*struct_val(spec,"thread_od"))/100;
//       starts = struct_val(spec,"starts");
//       translate([p.x,p.y*cos(72),p.y*sin(72)])
//           recolor("LightSteelBlue")
//               bottle_neck(types[i],support=undef,anchor=BOTTOM);
//       rotate([72,0,0]) translate([name_positions[i].x,name_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(types[i],size=4.7,font="Arial:style=Bold",halign="center",valign="top");
//       rotate([72,0,0]) translate([meta_positions[i].x,meta_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(str("OD ",od," mm | ",starts,starts==1?" start":" starts"),
//                    size=3.2,font="Arial",halign="center",valign="top");
//   }
//   rotate([72,0,0]) translate([75,59,80])
//       color("black") linear_extrude(.02) {
//           translate([-5,0]) square([10,.4]);
//           translate([-5,-.8]) square([.4,2]);
//           translate([4.6,-.8]) square([.4,2]);
//           translate([0,-2.4]) text("10 mm",size=3,font="Arial",halign="center",valign="top");
//   }
// Figure(3D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,0,0],VPD=320): Beverage necks (part 2/2): remaining CETIE / EN finishes.
//   $fn = 128;
//   $vpr = [72,0,0];
//   $vpt = [0,0,0];
//   $vpd = 320;
//   types = ["29/25-3", "29/25-3-light", "32/27-2", "37/32-2", "38/33-3", "47/41-3"];
//   positions = [[-54, 22.3262], [0, 22.249], [54, 22.558], [-54, -40.3604], [0, -40.4377], [54, -38.9699]];
//   name_positions = [[-54, 15.5], [0, 15.5], [54, 15.5], [-54, -48.5], [0, -48.5], [54, -48.5]];
//   meta_positions = [[-54, 9], [0, 9], [54, 9], [-54, -55], [0, -55], [54, -55]];
//   // Placement coordinates are in the image plane; the necks remain upright.
//   for (i=[0:len(types)-1]) {
//       p = positions[i];
//       spec = bottle_neck_spec(types[i],support=undef);
//       od = round(100*struct_val(spec,"thread_od"))/100;
//       starts = struct_val(spec,"starts");
//       translate([p.x,p.y*cos(72),p.y*sin(72)])
//           recolor("LightSteelBlue")
//               bottle_neck(types[i],support=undef,anchor=BOTTOM);
//       rotate([72,0,0]) translate([name_positions[i].x,name_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(types[i],size=4.7,font="Arial:style=Bold",halign="center",valign="top");
//       rotate([72,0,0]) translate([meta_positions[i].x,meta_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(str("OD ",od," mm | ",starts,starts==1?" start":" starts"),
//                    size=3.2,font="Arial",halign="center",valign="top");  
//   }
//   rotate([72,0,0]) translate([75,59,80])
//       color("black") linear_extrude(.02) {
//           translate([-5,0]) square([10,.4]);
//           translate([-5,-.8]) square([.4,2]);
//           translate([4.6,-.8]) square([.4,2]);
//           translate([0,-2.4]) text("10 mm",size=3,font="Arial",halign="center",valign="top");
//   }
// Figure(3D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,0,0],VPD=320): PCF Threading.
//   $fn = 128;
//   $vpr = [72,0,0];
//   $vpt = [0,0,0];
//   $vpd = 320;
//   types = ["pcf-33p-1", "pcf-38p-1", "pcf-38p-2", "pcf-38p-4", "pcf-43p-1"];
//   positions = [[-54, 23.0555], [0, 23.397], [54, 23.8481], [-31, -40.1519], [31, -39.4967]];
//   name_positions = [[-54, 15.5], [0, 15.5], [54, 15.5], [-31, -48.5], [31, -48.5]];
//   meta_positions = [[-54, 9], [0, 9], [54, 9], [-31, -55], [31, -55]];
//   // Placement coordinates are in the image plane; the necks remain upright.
//   for (i=[0:len(types)-1]) {
//       p = positions[i];
//       spec = bottle_neck_spec(types[i],support=undef);
//       od = round(100*struct_val(spec,"thread_od"))/100;
//       starts = struct_val(spec,"starts");
//       translate([p.x,p.y*cos(72),p.y*sin(72)])
//           recolor("LightSteelBlue")
//               zrot(-90)bottle_neck(types[i],support=undef,anchor=BOTTOM);
//       rotate([72,0,0]) translate([name_positions[i].x,name_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(types[i],size=4.7,font="Arial:style=Bold",halign="center",valign="top");
//       rotate([72,0,0]) translate([meta_positions[i].x,meta_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(str("OD ",od," mm | ",starts,starts==1?" start":" starts"),
//                    size=3.2,font="Arial",halign="center",valign="top");
//   }
//   rotate([72,0,0]) translate([75,59,80])
//       color("black") linear_extrude(.02) {
//           translate([-5,0]) square([10,.4]);
//           translate([-5,-.8]) square([.4,2]);
//           translate([4.6,-.8]) square([.4,2]);
//           translate([0,-2.4]) text("10 mm",size=3,font="Arial",halign="center",valign="top");
//   }
// Figure(3D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,0,0],VPD=320): SP threading (all but one with support enabled). 
//   $fn = 128;
//   $vpr = [72,0,0];
//   $vpt = [0,0,0];
//   $vpd = 320;
//   types = ["sp28-400", "sp28-410", "sp28-415", "sp15-425", "sp38-444", "sp63-400"];
//   positions = [[-54,21.8612],[0,21.8612],[54,21.8612],[-54,-44],[-8,-40],[50,-36.7774]];
//   name_positions = [[-54,15.5],[0,15.5],[54,15.5],[-54,-48.5],[-8,-48.5],[50,-48.5]];
//   meta_positions = [[-54,9],[0,9],[54,9],[-54,-55],[-8,-55],[50,-55]];
//   // Placement coordinates are in the image plane; the necks remain upright.
//   for (i=[0:len(types)-1]) {
//       p = positions[i];
//       spec = bottle_neck_spec(types[i],support=true);
//       od = round(100*struct_val(spec,"thread_od"))/100;
//       starts = struct_val(spec,"starts");
//       if (i==3) {
//           // The two small SP-425 variants share one cell and the common scale.
//           for (j=[0:1]) {
//               q = [-67,-18-22*j];
//               translate([q.x,q.y*cos(72),q.y*sin(72)])
//                   recolor("LightSteelBlue")
//                       zrot(-90) bottle_neck(types[i],support=j==0,
//                           turns=j==0?2:1.5,anchor=BOTTOM);
//               for (k=[0:1])
//                   rotate([72,0,0]) translate([-57,q.y+6-4.5*k,80])
//                       color("black") linear_extrude(.02)
//                           text(k==0?(j==0?"beaded":"beadless"):(j==0?"2 turns":"1.5 turns"),
//                               size=3.5,font="Arial",valign="center");
//           }
//       } else
//           translate([p.x,p.y*cos(72),p.y*sin(72)])
//               recolor("LightSteelBlue")
//                   zrot(-90)bottle_neck(types[i],support=true,anchor=BOTTOM);
//       rotate([72,0,0]) translate([name_positions[i].x,name_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(types[i],size=4.7,font="Arial:style=Bold",halign="center",valign="top");
//       rotate([72,0,0]) translate([meta_positions[i].x,meta_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(str("OD ",od," mm | ",starts,starts==1?" start":" starts"),
//                    size=3.2,font="Arial",halign="center",valign="top");  
//   }
//   rotate([72,0,0]) translate([75,59,80])
//       color("black") linear_extrude(.02) {
//           translate([-5,0]) square([10,.4]);
//           translate([-5,-.8]) square([.4,2]);
//           translate([4.6,-.8]) square([.4,2]);
//           translate([0,-2.4]) text("10 mm",size=3,font="Arial",halign="center",valign="top");
//   }
// Figure(3D,Big,NoAxes,NoScales,ColorScheme=Tomorrow,VPR=[72,0,0],VPT=[0,0,0],VPD=320): Glass and Mason threading: representative GPI-450 and GF316 sizes, regular and wide-mouth Mason.  
//   $fn = 128;
//   $vpr = [72,0,0];
//   $vpt = [0,0,0];
//   $vpd = 320;
//   types = ["gp70-450", "mason", "gf316-70", "mason-wide"];
//   positions = [[-42.7, 28.3019], [40.9, 28.3019], [-47.65, -36.0651], [36.51, -33.3905]];
//   name_positions = [[-42.7, 15.5], [40.9, 15.5], [-47.65, -48.5], [36.51, -48.5]];
//   meta_positions = [[-42.7, 9], [40.9, 9], [-47.65, -55], [36.51, -55]];
//   // Placement coordinates are in the image plane; the necks remain upright.
//   for (i=[0:len(types)-1]) {
//       p = positions[i];
//       spec = bottle_neck_spec(types[i],support=undef);
//       od = round(100*struct_val(spec,"thread_od"))/100;
//       starts = struct_val(spec,"starts");
//       translate([p.x,p.y*cos(72),p.y*sin(72)])
//           recolor("LightSteelBlue")
//               zrot(-90)bottle_neck(types[i],support=undef,anchor=BOTTOM);
//       rotate([72,0,0]) translate([name_positions[i].x,name_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(types[i],size=4.7,font="Arial:style=Bold",halign="center",valign="top");
//       rotate([72,0,0]) translate([meta_positions[i].x,meta_positions[i].y,80])
//           color("black") linear_extrude(.02)
//               text(str("OD ",od," mm | ",starts,starts==1?" start":" starts"),
//                    size=3.2,font="Arial",halign="center",valign="top");
//   }
//   rotate([72,0,0]) translate([75,59,80])
//       color("black") linear_extrude(.02) {
//           translate([-5,0]) square([10,.4]);
//           translate([-5,-.8]) square([.4,2]);
//           translate([4.6,-.8]) square([.4,2]);
//           translate([0,-2.4]) text("10 mm",size=3,font="Arial",halign="center",valign="top");
//   }

// Section: Bottle Threading
// Module: bottle_cap()
// Synopsis: Creates a cap for a named bottle threading.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_cap(type, [wall], [texture], ...) [ATTACHMENTS];
// Description:
//   Creates a cap for a threading in [Supported Types](#subsection-supported-types), with its opening pointed up.
//   The selected `type` supplies the threading, including its position in the cap relative to the top.
//   You can change the cap height using `height=` which extends or shrinks the shell of the cap while preserving the
//   thread geometry.  A shorter shell must still contain the threading.
//   Set `top_wall=0` for an open sleeve. 
// Arguments:
//   type = Threading name from [Supported Types](#subsection-supported-types).
//   wall = Side wall thickness. Default: 2
//   texture = Surface `texture`: "none", "knurled", "sharp_knurled", "ribbed", "sharp_ribbed", or "hex_faces". Default: "none"
//   ---
//   height = Interior `height`. Omit to use the `height` provided for `type`.
//   top_wall = Thickness of the top of the cap, or zero for an open sleeve.  Default: `wall`
//   clearance = Radial distance to shift the cap threads outward, in addition to `$slop`. Default: determined by `type` (0 for non-SP threadings).
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
//   anchor = Attachment anchor. Default: BOTTOM
//   spin = Rotation about Z after anchoring. Default: 0
//   orient = Direction of the opening after anchoring and `spin`. Default: UP
//   $slop = Additional radial manufacturing clearance. Default: 0
// Named Anchors:
//   "inside-top" = Interior surface of the top panel, or its reference plane for an open sleeve.
//   "thread-top" = Thread edge nearest the closed end.
//   "thread-bottom" = Thread edge nearest the opening.
// Example:
//   bottle_cap("pcf-38p-1", wall=2.4);
// Example(3D,NoAxes,NoScales): A thicker side wall with an independently specified top thickness.
//   $fn = 72;
//   bottle_cap("pco1881", wall=3, top_wall=1);
// Example(3D,NoAxes,NoScales): An open threaded sleeve for a regular-mouth Mason jar.
//   $fn = 72;
//   bottle_cap("mason", top_wall=0);
// Example(3D,Med,NoAxes,NoScales,VPR=[84,0,22],VPD=170.06,VPT=[19.62,9.27,10.52]): Default cap on the left and taller cap on the right.  Increasing height extends the skirt without moving the threads.
//   $fn = 72;
//   for (i=[0:1])
//       translate([45*i,0,0])
//           back_half()
//               bottle_cap("38/33-3", height=i==0 ? undef : 25);
// Example(3D,NoAxes,NoScales): An SP-425 M cap, shown in cutaway.
//   $fn=72;
//   back_half() bottle_cap("sp15-425m",lead_in_shape="scaling");
module bottle_cap(type, wall, texture, _, height, top_wall, clearance, lead_in, lead_in1, lead_in2, lead_in_radius, lead_in_radius1, lead_in_radius2, lead_in_shape, anchor, spin=0, orient=UP) {
    _poscheck = assert(_==undef, "\nToo many positional arguments (only 3 are accepted)");
    s=bottle_cap_spec(type,wall=wall,texture=texture,height=height,top_wall=top_wall,clearance=clearance,
        lead_in=lead_in,lead_in1=lead_in1,lead_in2=lead_in2,lead_in_radius=lead_in_radius,
        lead_in_radius1=lead_in_radius1,lead_in_radius2=lead_in_radius2,lead_in_shape=lead_in_shape);
    r=_bc_resolve_cap([],s,named_height=_bc_get(_bc_named_spec(type,"cap"),"height"));
    _bc_cap(r,anchor,spin,orient) children();
}
function bottle_cap(type, wall, texture, _, height, top_wall, clearance, lead_in, lead_in1, lead_in2, lead_in_radius, lead_in_radius1, lead_in_radius2, lead_in_shape, anchor, spin=0, orient=UP) = no_function("bottle_cap");

// Module: bottle_neck()
// Synopsis: Creates a neck for a named bottle threading.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_neck(type, [wall], ...) [ATTACHMENTS];
// Description:
//   Creates a neck for a threading in [Supported Types](#subsection-supported-types), with its mouth at the top.
//   The selected `type` supplies the thread, lip and exterior outline. 
//   The `tamper` and `support` switches control the presenceof a tamper bead or support ring if one is included in the type.
//   If the type does not include these features, setting these switches to `true` has no effect.  For SP threading the support
//   ring is off by default and can be enabled with `support=true`.  
//   The  `base` adjustment extends (or if negative, shortens) the bottom of the selected neck.
//   You can suppress vents by setting `vents=false` or you can add (or move) them by giving vents as a list of angles where vents should be
//   cut, in which case `vent_width` must be set, either by the type or using that parameter.  
//   You can override the type's value for the interior diameter using either `wall` or `id`.
// Arguments:
//   type = Threading name from [Supported Types](#subsection-supported-types).
//   wall = Radial wall thickness at `neck_od`, as an alternative to `id`. Omit both to use the `type`'s interior.
//   ---
//   id = Neck inside diameter for a cylindrical interior.
//   tamper = Include the selected retaining bead. Default: true
//   support = Include or omit the selected support ring. Default: the threading's normal configuration (false for SP).
//   vents = List of angles in degrees where vertical vent slots are cut through the threads, with each slot centered on its angle. Set to `false` for no slots. Omit to retain the selected slots.
//   vent_width = Width of each vent slot in mm at the thread root. Required when slots are requested.
//   base = Length to extend the neck at its bottom. Negative values shorten the neck without cutting into the threads. Default: 0
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
//   turns = Override the selected full-depth thread run. SP-425 defaults to 2.
//   anchor = Attachment anchor. Default: `BOTTOM`
//   spin = Rotation about Z after anchoring. Default: 0
//   orient = Direction of the mouth after anchoring and `spin`. Default: UP
// Named Anchors:
//   "support-ring" = Underside datum of the selected support ring, when present.
//   "thread-top" = Upper thread edge after trimming.
//   "thread-bottom" = Lower thread edge.
//   "tamper-top" = Top of the retaining `bead` when present.
//   "tamper-bottom" = Bottom of the retaining `bead` when present.
// Example:
//   bottle_neck("38/33-3", wall=2, tamper=false);
// Example(3D,NoAxes,NoScales): An SP neck with the M thread profile and the optional support bead enabled.
//   $fn = 72;
//   bottle_neck("sp63-400M", wall=2, support=true);
// Example(3D,NoAxes,NoScales): A cylindrical 28 mm bore and an extended base, without the support ring or tamper bead.
//   $fn = 72;
//   bottle_neck("38/33-3", id=28, base=12,
//       support=false, tamper=false);
// Example(3D,NoAxes,NoScales): Four added vent slots in a neck that normally has no vents.
//   $fn = 72;
//   bottle_neck("38/33-3", vents=[0,90,180,270], vent_width=2);
// Example(3D,Big,NoAxes,NoScales,VPR=[65, 0, 0],VPT=[0, 0, 0],VPD=260): The same neck with default features, support off, tamper off, and both off. Only the feature switches change.
//   $fn = 72;
//   positions = [[-28,20],[28,20],[-28,-30],[28,-30]];
//   labels = ["Default", "Support off", "Tamper off", "Both off"];
//   supports = [true,false,true,false];
//   tampers = [true,true,false,false];
//   for (i=[0:3]) {
//       p = positions[i];
//       translate([p.x,p.y*cos(65),p.y*sin(65)])
//           bottle_neck("38/33-3", support=supports[i], tamper=tampers[i]);
//       rotate([65,0,0]) translate([p.x,p.y-9.5,60])
//           color("black") linear_extrude(.02)
//               text(labels[i],size=3.8,font="Arial",halign="center",valign="top");
//   }
// Example(3D,Med,NoAxes,NoScales,VPR=[69.50,0.00,15.00],VPD=80.81,VPT=[10.01,-38.91,20.00]): SP-425 with its two-turn default and a shorter beadless alternative.
//   $fn=72;
//   left(12) bottle_neck("sp15-425",support=true);
//   right(12) bottle_neck("sp15-425",support=false,turns=1.5);
// Example(3D,Med,NoAxes,NoScales,VPR=[80.50,0.00,117.50],VPD=317.93,VPT=[-16.03,-7.73,7.37]): SP-400 and SP-444 are not interchangeable (SP-400 on the left, SP-444 on the right)
//   $fn=72;
//   fwd(45) bottle_neck("sp70-400",support=true);
//   back(45) bottle_neck("sp70-444",support=true);
// Example(3D,Med,NoAxes,NoScales): Mason recession (left) and fuller scaling (right) with shorter tapers.
//   $fn=128;
//   left(42) bottle_neck("mason",lead_in_radius=8.5);
//   right(42) bottle_neck("mason",lead_in_radius=8.5,lead_in_shape="scaling");
module bottle_neck(type, wall, _, id, tamper=true, support, vents, vent_width, base, turns, lead_in, lead_in1, lead_in2, lead_in_radius, lead_in_radius1, lead_in_radius2, lead_in_shape, anchor=BOTTOM, spin=0, orient=UP) {
    _poscheck = assert(_==undef, "\nToo many positional arguments (only 2 are accepted)");
    assert(is_bool(default(tamper,true)) && (is_undef(support) || is_bool(support)), "\ntamper and support must be boolean.");
    s=bottle_neck_spec(type,wall=wall,id=id,tamper=default(tamper,true),
        support=support,vents=vents,vent_width=vent_width,base=base,turns=turns,
        lead_in=lead_in,lead_in1=lead_in1,lead_in2=lead_in2,lead_in_radius=lead_in_radius,
        lead_in_radius1=lead_in_radius1,lead_in_radius2=lead_in_radius2,lead_in_shape=lead_in_shape);
    _bc_neck(_bc_resolve_neck([],s),anchor,spin,orient) children();
}
function bottle_neck(type, wall, _, id, tamper=true, support, vents, vent_width, base, turns, lead_in, lead_in1, lead_in2, lead_in_radius, lead_in_radius1, lead_in_radius2, lead_in_shape, anchor=BOTTOM, spin=0, orient=UP) = no_function("bottle_neck");


// Function: bottle_cap_spec()
// Synopsis: Builds a reusable cap specification.
// Topics: Bottles, Threading
// Usage:
//   spec = bottle_cap_spec([type], ...);
// Description:
//   Builds a cap specification from a named `type`, another specification, or explicit parameters.
//   Explicit arguments override `spec`, which overrides the selected `type`. If you give `type`,
//   set it to one of the [Supported Types](#subsection-supported-types).
//   .
//   You can supply the required parameters explicitly to build an entirely custom threading or you can
//   inherit them from `type` or `spec` and then provide overrides to modify an existing threading.
//   A threading design requires:
//   * `height`
//   * `wall`
//   * `pitch`
//   * Exactly two of `thread_od`, `neck_od`, and `thread_depth`. If you replace any of these values then you must give two of them explicitly: none of them will be inherited.
//   * `clearance`
//   * `turns` or `turn_angle` to specify the amount of thread.
//   * `thread_top_gap` or `thread_helix_offset` to specify where the threads start relative to the inside top surface of the cap. The former measures to the edge of the thread and the latter measures to axial coordinate zero of the profile.
//   * `lead_in` or `lead_in_radius`. 
//   .
//   You can supply `profile` to define the shape of the threads as a list of [axial, radial] point pairs
//   normalized by `pitch`. Both endpoints must lie at the thread root and bound the axial extent of the
//   profile. The profile must be narrower than one pitch and its radial extent must match the specified
//   thread depth. If no profile is supplied or inherited then the profile is a trapezoid and you must give
//   `flank_angle`.
//   .
//   Bottle adapters use `mate_id` to determine the corresponding neck inner diameter for the threading. This parameter
//   is optional. If you override the thread dimensions, pitch, number of starts, profile, flank angle or handedness then
//   it will not be inherited.
//   .
//   Choose `lead_in_shape="recession"` (the default) or `"scaling"` for both thread ends.
//   Give a circular `lead_in_radius` or a circumferential `lead_in` length, with numbered overrides
//   for lower end 1 and upper end 2. Positive lengths extend the run; negative lengths taper within it.
//   Zero length disables that end. A specific end overrides a common or inherited dimension.
//   See [Thread Taper Construction](#subsection-thread-taper-construction) for the two methods.
//   .
//   Without `thread_reference_d`, radial zero in the profile is at `neck_od` before clearance is applied.
//   A supplied `thread_reference_d` puts radial zero on that diameter instead and permits negative radial coordinates.
//   The threads are shifted radially outward by `clearance + $slop`.
// Arguments:
//   type = Threading name.
//   ---
//   spec = Cap specification, overrides `type`.
//   wall = Sidewall thickness.
//   top_wall = Thickness of the cap top, or zero for an open sleeve. Default: `wall`
//   texture = Surface texture: `"none"`, `"knurled"`, `"sharp_knurled"`, `"ribbed"`, `"sharp_ribbed"`, or `"hex_faces"`. Default: `"none"`
//   height = Interior height of the cap.
//   thread_od = Diameter at the thread roots before clearance.
//   neck_od = Diameter at the thread tips before clearance.
//   thread_depth = Radial thread depth. Supply exactly two of `thread_od`, `neck_od`, and `thread_depth`.
//   clearance = Radial distance to shift the cap threads outward, in addition to `$slop`.
//   mate_id = Mating neck inside diameter for the default adapter passage.
//   pitch = Axial distance between adjacent threads in mm.
//   starts = Number of thread starts. Default: 1
//   turns = Revolutions per thread start, excluding any added end tapers.
//   turn_angle = Angular travel per thread start in degrees, as an alternative to `turns`.
//   left_handed = Create left-handed threads. Default: `false`
//   thread_phase = Rotation of the threading about Z, in degrees. Default: 0
//   thread_top_gap = Axial distance from the inside top surface to the nearest edge of the thread profile at the wall.
//   thread_helix_offset = Axial distance from the inside top surface to the helix reference endpoint. Alternative to `thread_top_gap`.
//   profile = Normalized `[axial, radial]` thread cross-section. Both endpoints lie at the root.
//   thread_reference_d = Diameter at radial coordinate zero of a supplied thread profile.
//   flank_angle = Flank angle in degrees from the radial direction for a generated trapezoid. Ignored when a `profile` is supplied or inherited.
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
// Example(3D):
//   s = bottle_cap_spec("38/33-3", wall=3, top_wall=0);
//   generic_bottle_cap(spec=s);
function bottle_cap_spec(
    type,
    _,
    spec,
    wall,
    top_wall,
    texture,
    height,
    thread_od,
    neck_od,
    thread_depth,
    clearance,
    mate_id,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2
) =
    assert(is_undef(_), "\nToo many positional arguments (only 1 is accepted)")
    _bc_build_spec("cap",type,[
        ["wall",wall],
        ["texture",texture],
        ["height",height],
        ["thread_depth",thread_depth],
        ["thread_od",thread_od],
        ["clearance",clearance],
        ["neck_od",neck_od],
        ["flank_angle",flank_angle],
        ["pitch",pitch],
        ["starts",starts],
        ["turns",turns],
        ["turn_angle",turn_angle],
        ["thread_phase",thread_phase],
        ["thread_top_gap",thread_top_gap],
        ["top_wall",top_wall],
        ["left_handed",left_handed],
        ["lead_in",lead_in],["lead_in1",lead_in1],["lead_in2",lead_in2],["lead_in_shape",lead_in_shape],
        ["profile",profile],
        ["lead_in_radius",lead_in_radius],["lead_in_radius1",lead_in_radius1],["lead_in_radius2",lead_in_radius2],
        ["thread_reference_d",thread_reference_d],
        ["thread_helix_offset",thread_helix_offset],
        ["mate_id",mate_id]
    ],spec);


// Function: bottle_neck_spec()
// Synopsis: Builds a reusable neck specification.
// Topics: Bottles, Threading
// Usage:
//   spec = bottle_neck_spec([type], ...);
// Description:
//   Builds a neck specification from a named `type`, another specification, or explicit parameters.
//   Explicit arguments override `spec`, which overrides the selected `type`. If you give `type`,
//   set it to one of the [Supported Types](#subsection-supported-types).
//   .
//   You can supply the required parameters explicitly to build an entirely custom threading or you can
//   inherit them from `type` or `spec` and then provide overrides to modify an existing threading.
//   A threading design requires:
//   * `body_profile` or both `height` and `neck_od`.
//   * `wall`, `id`, or `inside_profile` to specify the neck interior.
//   * `root_d`, and `thread_od` for a trapezoidal thread, or `profile` with either `root_d` or  `thread_reference_d`.
//   * `thread_od` if `profile` is not supplied.
//   * `pitch`
//   * `turns` or `turn_angle` to specify the amount of thread.
//   * `thread_top_gap` or `thread_helix_offset` to specify where the threads start relative to the mouth. The former measures to the edge of the thread and the latter measures to axial coordinate zero of the profile.
//   * `lead_in` or `lead_in_radius`.
//   .
//   You can supply `profile` to define the shape of the threads as a list of [axial, radial] point pairs
//   normalized by `pitch`. Both endpoints must lie at the thread root and bound the axial extent of the
//   profile. The profile must be narrower than one pitch and its radial extent must match the thread
//   depth `(thread_od - root_d) / 2`. Without a `thread_od`, the profile determines the thread depth.
//   If no profile is supplied or inherited then the profile is a trapezoid and you must give `flank_angle`.
//   .
//   You can define the shape of the neck in two ways. The most general method is to
//   provide `body_profile`, and optionally any of `support_profile`, `inside_profile` and `tamper`.
//   These profiles provide a list of [radial, axial] points in millimeters tracing out the unthreaded
//   geometry of the neck exterior body, support ring, interior, and tamper bead.
//   Axial zero is at the bottom of the neck, with positive values toward the mouth.
//   The body profile starts at axial zero and proceeds in nondecreasing axial order to the mouth.
//   Its last point of the profile determines the neck height and its minimum radius determines `neck_od`.
//   The interior profile must span the same height.
//   The support ring profile and tamper profile are unioned with the body and can be toggled using
//   `support=false` or `tamper=false` when the specification is used.
//   Both profiles must overlap the body and leave the interior opening unobstructed.
//   If `inside_profile` is omitted then the interior is cylindrical with diameter determined by `id`
//   or `wall`. In this case `wall` specifies the minimum wall thickness.
//   You can also provide `tamper` as a triple as described below.
//   .
//   The second method to define the neck geometry is with neck parameters which specify its dimensions
//   and optional support ring and tamper bead dimensions. You must provide `neck_od` and `height`,
//   which specifies the height above the support ring. You can round or chamfer the mouth using
//   either `lip_r` or `lip_chamfer`.
//   .
//   If you want a support ring then use `support_d` to specify its outside diameter and `support_h`
//   to specify its thickness. The `support_chamfer` value gives the size of a 45 degree chamfer on
//   both outer edges of the support ring. Alternatively you can round one or both edges using
//   `support_r` which can be a rounding radius or a pair of rounding radii `[r_bot, r_top]`.
//   Either radius can be 0 for a sharp edge or `"auto"` for automatically computed rounding based
//   on the support and neck size.   You cannot combine these parameters with `body_profile`.  
//   You can disable an inherited support ring with `support=false`. 
//   .
//   You can add a tamper bead with a flat underside, vertical outer face, and 45 degree top slope.
//   You specify its dimensions with `tamper = [bottom_depth, diameter, face_height]`, where `bottom_depth`
//   is the distance from the mouth to the underside of the tamper bead, `diameter` is the outer
//   diameter of the bead, and `face_height` is the vertical height of the outer face.
//   You can disable an inherited tamper bead with `tamper=false`.
//   .
//   To create vents set `vents` to a list of angles where each vent should be centered and supply
//   or inherit `vent_width`. You can set `vents=false` to disable inherited vents.
//   .
//   The signed `base` adjustment adjusts the neck, extending the bottom as a tube for positive values or
//   clipping the bottom for negative values. You can clip lower neck features but you cannot clip any threads.
//   .
//   Choose `lead_in_shape="recession"` (the default) or `"scaling"` for both thread ends.
//   Give a circular `lead_in_radius` or a circumferential `lead_in` length, with numbered overrides
//   for lower end 1 and upper end 2. Positive lengths extend the run; negative lengths taper within it.
//   Zero length disables that end. A specific end overrides a common or inherited dimension.
//   See [Thread Taper Construction](#subsection-thread-taper-construction) for the two methods.
//   .
//   The `root_d` parameter gives the thread root diameter. By default, radial zero in a
//   supplied thread profile is at the thread root. You can instead use `thread_reference_d`
//   to specify the diameter at radial coordinate zero, in which case `root_d` is
//   calculated from the profile. If you also supply `root_d`, it must match the calculated value.
// Arguments:
//   type = Threading name.
//   ---
//   spec = Neck specification, overrides `type`.
//   wall = Radial neck-wall thickness, as an alternative to `id`. With `body_profile`, this is the minimum wall thickness.
//   id = Inside diameter of a cylindrical neck interior. Alternative to `wall`.
//   inside_profile = Interior `[radius, height]` path in mm spanning the body height. Supplying `wall` or `id` replaces an inherited interior profile.
//   neck_od / neck_d = Outside diameter of a dimensional neck body. Cannot be supplied with `body_profile`. `neck_d` is an argument synonym; specifications use `neck_od`.
//   root_d = Diameter at the thread roots. Calculated from `thread_reference_d` and `profile` when both are supplied.
//   thread_od = Outside diameter of the thread crests. Calculated from `root_d` and `profile` when a profile supplies the depth.
//   height = Neck height above the support ring. Cannot be supplied with `body_profile`.
//   body_profile = Exterior `[radius, height]` path in mm from bottom to mouth. The minimum radius determines `neck_od`, and the last point determines body height.
//   base = Length to extend the neck at its bottom. Negative values shorten the neck without cutting into the threads. Default: `0`
//   support = Include or omit the support ring. Omit to retain the inherited choice, or use the dimensional ring for a fresh definition.
//   support_anchor_z = Axial position of the "support-ring" anchor measured from the nominal bottom of the neck. Default: lowest point of the support ring.
//   support_d = Support-ring outside diameter for a dimensional neck. Default: `0`
//   support_h = Axial support-ring thickness for a dimensional neck. Required for a projecting support ring.
//   support_r = Outer-edge rounding radius, or `[bottom, top]` radii. A number rounds both equally. `"auto"` requests automatic rounding. Default: `0`
//   support_chamfer = 45-degree chamfer size on both outer support-ring edges, as an alternative to `support_r`. Default: `0`
//   support_profile = Separate support-ring outline as `[radius, height]` points in mm. Negative heights extend the body below its nominal bottom when the ring is enabled.
//   lip_r = Rounding radius on the outside mouth edge, for a dimensional neck. Default: `0`
//   lip_chamfer = 45-degree chamfer size on the outside mouth edge, as an alternative to `lip_r`. Default: `0`
//   tamper = Retaining bead: `false`, `true` to keep an inherited bead, `[bottom_depth, diameter, face_height]`, or a path of `[radius, height]` points in mm. Default: `false`
//   vents = List of angles in degrees where vertical vent slots are cut through the threads, with each slot centered on its angle. Set to `false` for no slots. Default: `false`
//   vent_width = Straight-line width in mm between the radial sides of each vent slot at the thread root. Required when slots are requested.
//   pitch = Axial distance between adjacent threads in mm. The lead is `pitch * starts`.
//   starts = Number of thread starts. Default: `1`
//   turns = Revolutions per thread start, excluding any added end tapers.
//   turn_angle = Angular travel per thread start in degrees, as an alternative to `turns`.
//   left_handed = Create left-handed threads. Default: `false`
//   thread_phase = Rotation of the threading about Z, in degrees. Default: `0`
//   thread_top_gap = Axial distance from the mouth to the upper edge of the thread profile where it meets the neck.
//   thread_helix_offset = Axial distance from the mouth to the helix reference endpoint. Alternative to `thread_top_gap`.
//   thread_top_trim = Clip the threading above this distance below the mouth.
//   profile = Normalized `[axial, radial]` thread cross-section. Both endpoints lie at the root.
//   thread_reference_d = Diameter at radial coordinate zero of a supplied thread profile. Determines `root_d` together with `profile`.
//   flank_angle = Flank angle in degrees from the radial direction for a generated trapezoid. Ignored when a `profile` is supplied or inherited.
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
// Example(3D):
//   s = bottle_neck_spec("pcf-33p-1", wall=2, tamper=false);
//   generic_bottle_neck(spec=s);
function bottle_neck_spec(
    type,
    _,
    spec,
    wall,
    id,
    inside_profile,
    neck_od,
    neck_d,
    root_d,
    thread_od,
    height,
    body_profile,
    base,
    support,
    support_anchor_z,
    support_d,
    support_h,
    support_r,
    support_chamfer,
    support_profile,
    lip_r,
    lip_chamfer,
    tamper,
    vents,
    vent_width,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    thread_top_trim,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2
) =
    assert(is_undef(_), "\nToo many positional arguments (only 1 is accepted)")
    assert(num_defined([neck_od,neck_d])<=1, "\nGive neck_od or neck_d, not both.")
    _bc_build_spec("neck",type,[
        ["wall",wall],
        ["id",id],
        ["thread_od",thread_od],
        ["height",height],
        ["support_d",support_d],
        ["pitch",pitch],
        ["neck_od",first_defined([neck_od,neck_d])],
        ["starts",starts],
        ["turns",turns],
        ["turn_angle",turn_angle],
        ["thread_phase",thread_phase],
        ["thread_top_gap",thread_top_gap],
        ["root_d",root_d],
        ["flank_angle",flank_angle],
        ["left_handed",left_handed],
        ["lead_in",lead_in],["lead_in1",lead_in1],["lead_in2",lead_in2],["lead_in_shape",lead_in_shape],
        ["profile",profile],
        ["support_h",support_h],
        ["support_r",support_r],
        ["lip_r",lip_r],
        ["tamper",tamper],
        ["vents",vents],
        ["vent_width",vent_width],
        ["base",base],
        ["support",support],
        ["support_anchor_z",support_anchor_z],
        ["support_chamfer",support_chamfer],
        ["lip_chamfer",lip_chamfer],
        ["body_profile",body_profile],
        ["inside_profile",inside_profile],
        ["support_profile",support_profile],
        ["lead_in_radius",lead_in_radius],["lead_in_radius1",lead_in_radius1],["lead_in_radius2",lead_in_radius2],
        ["thread_reference_d",thread_reference_d],
        ["thread_helix_offset",thread_helix_offset],
        ["thread_top_trim",thread_top_trim]
    ],spec);


// Module: bottle_adapter()
// Synopsis: Creates an adapter with two neck or cap ends.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_adapter(neck1=|cap1=, neck2=|cap2=, [transition=], [extension=], ...) [ATTACHMENTS];
// Description:
//   Creates an adapter from two threaded ends joined back to back.  
//   Give either `neck1` or `cap1` to specify the bottom end and either `neck2` or `cap2` to specify the top end.
//   Each end accepts a threading name from
//   [Supported Types](#subsection-supported-types) or a bottle specification structure created using
//   {{bottle_neck_spec()}} or {{bottle_cap_spec()}}.
//   .
//   The end names describe the geometry of the adapter, not the parts it connects.
//   A neck end has external theads and mates with a matching cap or internally threaded part.  A cap end
//   has internal threads and screws onto a matching bottle neck.  Thus two cap ends connect two bottles.
//   In between the threaded ends sections is a central usually conical transition and two optional cylindrical extensions.
//   The length of the conical transition is `transition`, and `extension` gives the lengths of the two
//   cylindrical lengths, either as a pair `[bottom, top]` or a scalar to set both the same.
//   Set `transition=0` for an abrupt step between unequal connector diameters. With both extensions
//   also zero, the threaded ends join directly and their cross sections must overlap. 
//   .
//   The connector normally matches each end's outside diameter. Give `max_wall` to limits the wall thickness.
//   (This doesn't affect the walls at the ends, which is determined by the end specifications.)
//   .
//   A neck passage defaults to the inside diameter at the bottom of that neck. A cap passage defaults
//   to `mate_id` from its specification; a custom cap needs `mate_id` or an explicit passage diameter.
//   The passage is cut through each cap top, leaving a surrounding seating rim unless `top_wall=0`.
//   A passage smaller than a neck inner diameter or cape sleeve leaves an internal step at that joint.
//   This internal step needs connector material to form the step, so the connector must have positive
//   length when you create such a constricting passage.  
//   .
// Arguments:
//   ---
//   neck1 = Neck at bottom, a name or neck specification.
//   cap1 = Cap at bottom, a name or cap specification.
//   neck2 = Neck at top, a name or neck specification.
//   cap2 = Cap at top, a name or cap specification.
//   taper_len = Axial length of the tapered portion of the connector, excluding the straight sections. Default: 5
//   max_wall = Maximum radial wall thickness of the connector. Default: match the outside diameters of the connected parts.
//   passage_d1 = Passage diameter at bottom. Default: neck base ID or cap `mate_id`
//   passage_d2 = Passage diameter at top. Default: neck base ID or cap `mate_id`
//   taper_lead_in = Length of the straight connector sections, given as a scalar or a [bottom, top] pair. Default: 0
//   anchor = Attachment anchor for the overall adapter. Default: CENTER
//   spin = Rotation about Z after anchoring. Default: 0
//   orient = Direction of end 2 after anchoring and `spin`. Default: UP
//   $slop = Additional radial manufacturing clearance in cap ends. Default: 0
// Named Anchors:
//   "end1" = Outward-facing opening plane at Z-.
//   "end2" = Outward-facing opening plane at Z+.
//   "connector1" = Connection plane at the bottom of the connector, facing Z-.
//   "connector2" = Connection plane at the top of the connector, facing Z+.
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=180): A cap end and a neck end joined by an 8 mm transition. The cutaway exposes the cap seating rim and tapered passage.
//   $fn = 72;
//   back_half()
//       bottle_adapter(cap1="pco1881", neck2="38/33-3", transition=8);
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=205): The same cap/neck adapter with 2 mm and 5 mm cylindrical extensions around the transition, shown in cutaway.
//   $fn = 72;
//   back_half()
//       bottle_adapter(cap1="pco1881", neck2="38/33-3",
//           transition=8, extension=[2,5]);
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=140): Two cap ends joined directly, with no connector length. The cutaway shows the passage through both cap tops.
//   $fn = 72;
//   back_half()
//       bottle_adapter(cap1="pco1881", cap2="pco1881",
//           transition=0, extension=0);
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=175): Two equal cap ends separated by a straight connector: zero transition and a 6 mm extension at each end. Shown in cutaway.
//   $fn = 72;
//   back_half()
//       bottle_adapter(cap1="pco1881", cap2="pco1881",
//           transition=0, extension=6);
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=180): Two cap ends for coupling two existing bottle necks of different types. The cutaway shows the tapered passage; max_wall limits the connector wall independently of the cap walls.
//   $fn = 72;
//   back_half()
//       bottle_adapter(cap1="pco1881", cap2="38/33-3",
//           transition=8, max_wall=2);
// Example(3D,Med,NoAxes,NoScales,VPR=[65, 0, 25],VPT=[0, 0, 0],VPD=190): An adapter made from two externally threaded neck ends, for mating with two matching caps or internally threaded parts. This is not a coupler for two existing bottle necks.
//   $fn = 72;
//   bottle_adapter(neck1="sp28-400", neck2="38/33-3", transition=8);
// Example(3D,Med,NoAxes,NoScales,VPR=[93, 0, 355],VPT=[0, 0, 0],VPD=175): A connector passage smaller than the neck bores. The cutaway shows the internal steps created by setting both passage diameters to 18 mm.
//   $fn = 72;
//   lower = bottle_neck_spec("sp28-400", wall=2, support=true);
//   upper = bottle_neck_spec("38/33-3", id=24,
//       support=false, tamper=false);
//   back_half()
//       bottle_adapter(neck1=lower, neck2=upper, transition=8,
//           passage_d1=18, passage_d2=18);
module bottle_adapter(_, neck1, cap1, neck2, cap2, transition=5, max_wall, passage_d1, passage_d2, extension=0, anchor=CENTER, spin=0, orient=UP) {
    _poscheck = assert(_==undef, "\nToo many positional arguments (only 0 are accepted)");
    r1=_bc_adapter_end(neck1,cap1,1);
    r2=_bc_adapter_end(neck2,cap2,2);
    p=_bc_adapter_plan(r1,r2,default(transition,5),max_wall,passage_d1,passage_d2,default(extension,0));
    _bc_join_adapter(r1,r2,p,default(anchor,CENTER),default(spin,0),default(orient,UP)) children();
}
function bottle_adapter(_, neck1, cap1, neck2, cap2, transition=5, max_wall, passage_d1, passage_d2, extension=0, anchor=CENTER, spin=0, orient=UP) = no_function("bottle_adapter");

// Section: Compatibility Interfaces
//   These supported interfaces use the same threading definitions as {{bottle_cap()}} and {{bottle_neck()}}
//   while accepting family-specific arguments. Use the common constructors for selection by threading name.
//   The entries below explain their equivalent selections and any parameter translations.
//   These interfaces remain supported. The retiring adapters are listed in [Legacy Adapters](#section-legacy-adapters).


// Module: pco1810_neck()
// Synopsis: Creates a neck for a PCO1810 standard bottle.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   pco1810_neck([wall]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same PCO threading definitions as {{bottle_neck()}}.
//   `wall` selects the cylindrical interior. The historical `"tamper-ring"` `anchor` is retained.
//   For example, the corresponding named selection is `bottle_neck("pco1810")`.
//   See [PCO Threading](#subsection-pco-threading) for the family explanation. This interface remains supported.
//   .
//   Creates a PCO1810 neck with the specified rounded thread and neck outline. See [PCO
//   Threading](#subsection-pco-threading) and [Supported Types](#subsection-supported-types). An explicit
//   `wall` replaces the shaped interior with a cylindrical inside surface.
// Arguments:
//   wall = Neck `wall` thickness. Omit to use the interior specified by the neck drawing.
//   ---
//   anchor = Translate so `anchor` point is at origin (0,0,0). See [anchor](attachments.scad#subsection-anchor).  Default: "support-ring"
//   spin = Rotate this many degrees around the Z axis after `anchor`.  See [spin](attachments.scad#subsection-spin). Default: 0
//   orient = Vector to rotate top toward, after `spin`.  See [orient](attachments.scad#subsection-orient).  Default: `UP`
// Named Anchors:
//   "support-ring" = Underside of the support ring when that datum is present.
//   "thread-top" = Upper edge of the thread, after any trim.
//   "thread-bottom" = Lower edge of the thread profile.
//   "tamper-ring" = Top of the retaining-`bead` channel.
// Examples:
//   pco1810_neck();
module pco1810_neck(wall, _named, anchor="support-ring", spin=0, orient=UP) {
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 1 is accepted)");
    _bc_pco_neck_wrapper("pco1810",wall,anchor,spin,orient) children();
}

function  pco1810_neck(wall=2, anchor="support-ring", spin=0, orient=UP) =
    no_function("pco1810_neck");


// Module: pco1810_cap()
// Synopsis: Creates a cap for a PCO1810 standard bottle.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   pco1810_cap([h], [r|d], [wall], [texture]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same PCO threading definitions as {{bottle_cap()}}.
//   Creates a PCO1810 mating cap with the selected `wall` thickness and outside `texture`. See [PCO
//   Threading](#subsection-pco-threading) and [Supported Types](#subsection-supported-types). The h argument
//   is total `height`; it includes a top `wall` equal to the side `wall`. Specifying r or d determines that `wall`
//   thickness from the cavity diameter.
// Arguments:
//   h = Total `height`, including the top `wall`. Default: specified interior `height` plus resolved `wall`
//   r = Outside radius; sets `wall` thickness when supplied. Default: derived from `wall`
//   d = Outside diameter; sets `wall` thickness when supplied. Default: derived from `wall`
//   wall = Side and top-wall thickness. Default: 2, or derived from r/d
//   texture = Surface `texture`: "none", "knurled", "sharp_knurled", "ribbed", "sharp_ribbed", or "hex_faces". Default: "none"
//   ---
//   anchor = Translate so `anchor` point is at origin (0,0,0).  See [anchor](attachments.scad#subsection-anchor).  Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after `anchor`. See [spin](attachments.scad#subsection-spin)  Default: 0
//   orient = Vector to rotate top toward, after `spin`. See [orient](attachments.scad#subsection-orient). Default: `UP`
//   $slop = Additional radial manufacturing clearance. Default: 0
// Named Anchors:
//   "inside-top" = Inside surface of the closed end, or its reference plane for `top_wall=0`.
//   "thread-top" = Thread edge nearest the closed end.
//   "thread-bottom" = Thread edge nearest the opening.
// Examples:
//   pco1810_cap();
module pco1810_cap(h, r, d, wall, texture="none", _named, anchor=BOTTOM, spin=0, orient=UP)
{
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 5 are accepted)");
    spec=bottle_cap_spec("pco1810");
    cap_id=_bc_get(spec,"thread_od")+2*(_bc_get(spec,"clearance",0)+get_slop());
    rr=get_radius(r=r,d=d,dflt=undef);
    side=is_undef(rr)?default(wall,2):rr-cap_id/2;
    interior=is_undef(h)?_bc_get(spec,"height"):h-side;
    assert(_bc_positive(side), "\nThe outside diameter must leave a positive cap wall.");
    assert(_bc_positive(interior), "\nThe total height must exceed the top-wall thickness.");
    generic_bottle_cap(spec=spec,wall=side,top_wall=side,height=interior,texture=texture,
                       anchor=anchor,spin=spin,orient=orient) children();
}

function pco1810_cap(h, r, d, wall, texture="none", anchor=BOTTOM, spin=0, orient=UP) =
    no_function("pco1810_cap");


// Module: pco1881_neck()
// Synopsis: Creates a neck for a PCO1881 standard bottle.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   pco1881_neck([wall]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same PCO threading definitions as {{bottle_neck()}}.
//   Creates a PCO1881 neck with the specified rounded thread and neck outline. See [PCO
//   Threading](#subsection-pco-threading) and [Supported Types](#subsection-supported-types). An explicit
//   `wall` replaces the shaped interior with a cylindrical inside surface.
// Arguments:
//   wall = Neck `wall` thickness. Omit to use the interior specified by the PCO standard. 
//   ---
//   anchor = Translate so `anchor` point is at origin (0,0,0).  See [anchor](attachments.scad#subsection-anchor).  Default: "support-ring"
//   spin = Rotate this many degrees around the Z axis after `anchor`.  See [spin](attachments.scad#subsection-spin). Default: 0
//   orient = Vector to rotate top toward, after `spin`.  See [orient](attachments.scad#subsection-orient).  Default: `UP`
// Named Anchors:
//   "support-ring" = Underside of the support ring when that datum is present.
//   "thread-top" = Upper edge of the thread, after any trim.
//   "thread-bottom" = Lower edge of the thread profile.
//   "tamper-ring" = Top of the retaining-`bead` channel.
// Examples:
//   pco1881_neck();
function pco1881_neck(wall, anchor, spin, orient) = no_function("pco1881_neck");

module pco1881_neck(wall, _named, anchor="support-ring", spin=0, orient=UP) {
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 1 is accepted)");
    _bc_pco_neck_wrapper("pco1881",wall,anchor,spin,orient) children();
}


// Module: pco1881_cap()
// Synopsis: Creates a cap for a PCO1881 standard bottle.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   pco1881_cap(wall, [texture]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same PCO threading definitions as {{bottle_cap()}}.
//   Creates a PCO1881 mating cap with the selected `wall` thickness and outside `texture`. See [PCO
//   Threading](#subsection-pco-threading) and [Supported Types](#subsection-supported-types).
// Arguments:
//   wall = Side and top-wall thickness in mm. Default: 2
//   texture = Surface `texture`: "none", "knurled", "sharp_knurled", "ribbed", "sharp_ribbed", or "hex_faces". Default: "none"
//   ---
//   anchor = Translate so `anchor` point is at origin (0,0,0).  See [anchor](attachments.scad#subsection-anchor).  Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after `anchor`. See [spin](attachments.scad#subsection-spin). Default: 0
//   orient = Vector to rotate top toward, after `spin`.  See [orient](attachments.scad#subsection-orient).  Default: `UP`
//   $slop = Additional radial manufacturing clearance. Default: 0
// Named Anchors:
//   "inside-top" = Inside surface of the closed end, or its reference plane for `top_wall=0`.
//   "thread-top" = Thread edge nearest the closed end.
//   "thread-bottom" = Thread edge nearest the opening.
// Examples:
//   pco1881_cap();
function pco1881_cap(wall, texture, anchor, spin, orient) = no_function("pco1881_cap");

module pco1881_cap(wall=2, texture="none", _named, anchor=BOTTOM, spin=0, orient=UP)
{
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 2 are accepted)");
    bottle_cap("pco1881",wall=wall,texture=texture,anchor=anchor,spin=spin,orient=orient) children();
}


// Module: sp_neck()
// Synopsis: Creates an SPI threaded bottle neck.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   sp_neck(diam, type, wall|id=, [style=], [bead=]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same SP threading definitions as {{bottle_neck()}}.
//   Creates an externally threaded SP bottle or jar neck. Supply `wall` or `id` to set its interior; `bead` adds a
//   ring below the threads. See [SPI Threading](#subsection-spi-threading) and [Supported
//   Types](#subsection-supported-types).
// Arguments:
//   diam = Nominal thread diameter in mm. See [Supported Types](#subsection-supported-types).
//   type = Thread series: 400, 410, 415, 425, or 444. See [Supported Types](#subsection-supported-types).
//   wall = Radial `wall` thickness; supply `wall` or `id`.
//   ---
//   id = Neck inside diameter in mm, as an alternative to `wall`.
//   style = Either "L" or "M" to specify the thread `style`.  Default: "L"
//   bead = if true apply a `bead` to the neck.  Default: false
//   anchor = Translate so `anchor` point is at origin (0,0,0).  See [anchor](attachments.scad#subsection-anchor).  Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after `anchor`.  See [spin](attachments.scad#subsection-spin). Default: 0
//   orient = Vector to rotate top toward, after `spin`.  See [orient](attachments.scad#subsection-orient).  Default: `UP`
// Examples:
//   sp_neck(48,400,2,style="M");
function sp_neck(diam,type,wall,id,style="L",bead=false, anchor, spin, orient) = no_function("sp_neck");

module sp_neck(diam,type,wall,_named, id,style="L",bead=false, anchor=BOTTOM, spin, orient)
{
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 3 are accepted)");
    _bc_sp_neck_wrapper(diam,type,wall,id,style,bead,anchor,spin,orient) children();
}


// Module: sp_cap()
// Synopsis: Creates an SPI threaded bottle cap.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   sp_cap(diam, type, wall, [style=], [top_adj=], [bot_adj=], [texture=], [$slop=]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same SP threading definitions as {{bottle_cap()}}.
//   Creates a mating SP cap. The radial cavity allowance is 10% of thread depth plus `$slop`. The `top_adj` parameter reduces
//   the space above the threading and `bot_adj` shortens the skirt below it. Both adjustments affect the seated
//   position. See [SPI Threading](#subsection-spi-threading) and [Supported
//   Types](#subsection-supported-types).
// Arguments:
//   diam = Nominal thread diameter in mm. See [Supported Types](#subsection-supported-types).
//   type = Thread series: 400, 410, 415, 425, or 444. See [Supported Types](#subsection-supported-types).
//   wall = Radial `wall` thickness. Default: 2
//   ---
//   style = Either "L" or "M" to specify the thread `style`.  Default: "L"
//   top_adj = Amount to reduce top space in the cap, which means it doesn't screw down as far.  Default: 0
//   bot_adj = Amount to reduce extension of cap at the bottom, which also means it doesn't screw down as far.  Default: 0
//   texture = Surface `texture`: "none", "knurled", "sharp_knurled", "ribbed", "sharp_ribbed", or "hex_faces". Default: "none"
//   $slop = Increase inner diameter by `2 * $slop`.  
//   anchor = Translate so `anchor` point is at origin (0,0,0).  See [anchor](attachments.scad#subsection-anchor).  Default: `BOTTOM`
//   spin = Rotate this many degrees around the Z axis after `anchor`.  See [spin](attachments.scad#subsection-spin). Default: 0
//   orient = Vector to rotate top toward, after `spin`.  See [orient](attachments.scad#subsection-orient).  Default: `UP`
// Examples:
//   sp_cap(48,400,2,style="M");
module sp_cap(diam,type,wall,_named, style="L",top_adj=0, bot_adj=0, texture="none", anchor=BOTTOM, spin=0, orient=UP)
{
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 3 are accepted)");
    generic_bottle_cap(wall=wall,texture=texture,
        spec=_bc_sp_cap_spec(diam,type,style,top_adj,bot_adj),
        anchor=anchor,spin=spin,orient=orient) children();
}


// Function: sp_diameter()
// Synopsis: Returns the tabulated thread-crest diameter of an SP bottle neck.
// Topics: Bottles, Threading
// Usage:
//   true_diam = sp_diameter(diam,type)
// Description:
//   Returns the tabulated thread-crest diameter for a nominal SP diameter and series. The supported
//   combinations and their thread extent are in [Supported Types](#subsection-supported-types).
// Arguments:
//   diam = Nominal thread diameter in mm. See [Supported Types](#subsection-supported-types).
//   type = Thread series: 400, 410, 415, 425, or 444. See [Supported Types](#subsection-supported-types).
// Example(NORENDER):
//   echo(sp_diameter(48,400));
function sp_diameter(diam,type) =
  let(
      table = struct_val(_sp_specs,type)
  )
  assert(is_def(table),"\nUnknown SP closure type. Must be one of 400, 410, 415, 425, or 444.")
  let(
      entry = struct_val(table, diam)
  )
  assert(is_def(entry), str("\nUnknown closure nominal diameter. Allowed diameters for SP",type,": ",struct_keys(table)))
  entry[0];


// Module: mason_neck()
// Synopsis: Creates a GPI glass neck using separate size and series arguments.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   mason_neck(diam, type, [wall], [id=], [style=], [bead=]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper for {{bottle_neck()}} using the GPI glass definitions.
//   See [Mason Jars and GPI Glass Threading](#subsection-mason-jars-and-gpi-glass-threading)
//   for the series and profiles, and [Supported Types](#subsection-supported-types) for dimensions.
// Arguments:
//   diam = Nominal glass-threading size. See [Supported Types](#subsection-supported-types).
//   type = GPI series, 450 or 460.
//   wall = Radial neck wall thickness, as an alternative to `id`.
//   ---
//   id = Cylindrical neck inside diameter, as an alternative to `wall`.
//   style = GPI profile letter: A/B for 70-460, C/D for 86-460, or B for 70/86/96-450. Omit to use the selected size's default.
//   bead = Include the separate transfer bead. Default: true
//   anchor = Attachment anchor. Default: `BOTTOM`
//   spin = Rotation about Z after anchoring. Default: 0
//   orient = Direction of the mouth. Default: `UP`
// Example:
//   mason_neck(70,460,wall=2,style="B");
function mason_neck(diam,type,wall,id,style,bead=true,anchor,spin,orient) = no_function("mason_neck");
module mason_neck(diam,type,wall,_named, id,style,bead=true,anchor=BOTTOM,spin=0,orient=UP) {
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 3 are accepted)");
    assert(num_defined([wall,id])<=1,"\nGive wall or id, not both.");
    assert(is_bool(bead),"\nbead must be boolean.");
    bottle_neck(_bc_mason_type(diam,type,style),wall=wall,id=id,support=bead,
                anchor=anchor,spin=spin,orient=orient) children();
}


// Module: mason_cap()
// Synopsis: Creates a GPI glass-threaded cap using separate size and series arguments.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   mason_cap(diam, type, [wall], [style=], [top_adj=], [bot_adj=], [texture=]) [ATTACHMENTS];
// Description:
//   Compatibility wrapper using the same GPI cap definitions as {{bottle_cap()}}.
//   See [Mason Jars and GPI Glass Threading](#subsection-mason-jars-and-gpi-glass-threading)
//   and [Supported Types](#subsection-supported-types).
//   .
//   The `top_adj` parameter moves the thread toward the inside top; `bot_adj` shortens the skirt at its opening.
//   These adjustments must leave the complete thread inside the shell. Use {{bottle_cap_spec()}}
//   and {{generic_bottle_cap()}} for other custom construction choices.
// Arguments:
//   diam = Nominal glass-threading size. See [Supported Types](#subsection-supported-types).
//   type = GPI series, 450 or 460.
//   wall = Cap side and top-wall thickness. Default: 2
//   ---
//   style = GPI profile letter: A/B for 70-460, C/D for 86-460, or B for 70/86/96-450. Omit to use the selected size's default.
//   top_adj = Axial displacement of the thread toward the inside top. Default: 0
//   bot_adj = Reduction in skirt height. Default: 0
//   texture = Exterior texture: `"none"`, `"knurled"`, `"sharp_knurled"`, `"ribbed"`, `"sharp_ribbed"`, or `"hex_faces"`. Default: `"none"`
//   anchor = Attachment anchor. Default: `BOTTOM`
//   spin = Rotation about Z after anchoring. Default: 0
//   orient = Direction of the opening. Default: `UP`
//   $slop = Additional radial printing clearance. Default: 0
// Example:
//   mason_cap(86,460,wall=2,style="C");
function mason_cap(diam,type,wall,style,top_adj=0,bot_adj=0,texture="none",anchor,spin,orient) = no_function("mason_cap");
module mason_cap(diam,type,wall=2,_named, style,top_adj=0,bot_adj=0,texture="none",anchor=BOTTOM,spin=0,orient=UP) {
    _poscheck = assert(_named==undef, "\nToo many positional arguments (only 3 are accepted)");
    assert(_bc_finite(top_adj) && _bc_finite(bot_adj),"\ntop_adj and bot_adj must be finite.");
    spec=bottle_cap_spec(_bc_mason_type(diam,type,style),wall=wall,texture=texture);
    generic_bottle_cap(spec=spec,thread_top_gap=_bc_get(spec,"thread_top_gap")-top_adj,
        height=_bc_get(spec,"height")-bot_adj,anchor=anchor,spin=spin,orient=orient) children();
}


// Section: Generic Bottle Threading
//   Construct threadings from dimensions and profiles or from a bottle specification structure.
//   Named types are listed in [Supported Types](#subsection-supported-types).


// Module: generic_bottle_neck()
// Synopsis: Creates a generic threaded bottle neck.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   generic_bottle_neck([wall], [id=], [neck_od=|neck_d=], ...) [ATTACHMENTS];
// Description:
//   Creates an externally threaded neck with its mouth at the top.
//   You can supply the neck parameters directly or inherit them from `spec` and then provide overrides.
//   Use {{bottle_neck_spec()}} to create a specification, including one based on a named threading.
//   Unlike the specification maker, this module supplies legacy defaults for omitted dimensions and features.
//   .
//   A complete threading design requires the following choices, either supplied, inherited, or filled in by
//   the defaults:
//   * `body_profile`, or both `height` and `neck_od`.
//   * `wall`, `id`, or `inside_profile` to specify the neck interior.
//   * `root_d`, or `thread_reference_d` if a `profile` is supplied.
//   * `thread_od` if no `profile` is supplied.
//   * `pitch`.
//   * `turns` or `turn_angle` to specify the amount of thread.
//   * `thread_top_gap` or `thread_helix_offset` to specify where the threads start relative to the mouth. The former measures to the edge of the thread and the latter measures to axial coordinate zero of the profile.
//   * `lead_in` or `lead_in_radius`.
//   .
//   You can supply `profile` to define the shape of the threads as a list of [axial, radial] point pairs
//   normalized by `pitch`. Both endpoints must lie at the thread root and bound the axial extent of the
//   profile. The profile must be narrower than one pitch and its radial extent must match the thread
//   depth `(thread_od - root_d) / 2`. Without a `thread_od`, the profile determines the thread depth.
//   If no profile is supplied or inherited then the profile is a trapezoid defined by `flank_angle`.
//   .
//   You can define the shape of the neck in two ways. The most general method is to
//   provide `body_profile`, and optionally any of `support_profile`, `inside_profile` and `tamper`.
//   These profiles provide a list of [radial, axial] points in mm tracing out the unthreaded
//   geometry of the neck exterior body, support ring, interior, and tamper bead.
//   Axial zero is at the nominal bottom of the neck, with positive values toward the mouth.
//   The body profile starts at axial zero and proceeds in nondecreasing axial order to the mouth.
//   Its last point determines the neck height and its minimum radius determines `neck_od`.
//   The interior profile must span the same height. If `inside_profile` is omitted then the
//   interior is cylindrical with diameter determined by `id` or `wall`. In this case `wall`
//   specifies the minimum wall thickness. Supplying `wall` or `id` replaces an inherited interior profile.
//   The support ring and tamper bead profiles are unioned with the body. Both must overlap the
//   body and leave the interior opening unobstructed. You can disable either feature with
//   `support=false` or `tamper=false`. 
//   Replacing `body_profile` removes inherited dimensional neck parameters and separate support
//   and tamper outlines.  Dimensional neck parameters cannot
//   be supplied with `body_profile`, even if the profile is inherited.
//   .
//   The second method to define the neck geometry is with `neck_od` and `height`, which specifies
//   the height above the support ring. You can round or chamfer the mouth using either `lip_r` or
//   `lip_chamfer`. If you want a support ring then use `support_d` to specify its outside diameter
//   and `support_h` to specify its thickness. The `support_chamfer` value gives the size of a 45 degree
//   chamfer on both outer edges of the support ring. Alternatively you can round one or both edges
//   using `support_r`, which can be a radius or a pair of radii `[r_bot, r_top]`. Either radius can
//   be 0 for a sharp edge or `"auto"` for automatically computed rounding.
//   These parameters cannot be used with `body_profile`.  
//   .
//   You can add a tamper bead with a flat underside, vertical outer face, and 45 degree top slope.
//   You specify its dimensions with `tamper = [bottom_depth, diameter, face_height]`, where `bottom_depth`
//   is the distance from the mouth to the underside of the bead, `diameter` is the outer diameter,
//   and `face_height` is the vertical height of the outer face. You can also supply the tamper profile
//   directly, using the same coordinates as `body_profile`.
//   .
//   To create vents set `vents` to a list of angles where each vent should be centered and supply or
//   inherit `vent_width`, or use its default. You can set `vents=false` to disable inherited vents.
//   .
//   The signed `base` adjustment adjusts the neck, extending the bottom as a tube for positive values or
//   clipping the bottom for negative values. You can clip lower neck features but you cannot clip any threads.
//   .
//   Thread shape can be `lead_in_shape="recession"` (the default) or `"scaling"`.
//   The amount of lead_in is given by the 
//   `lead_in_radius` or a circumferential `lead_in` length.
//   Positive lengths extend the run; negative lengths taper within it.
//   Zero length disables lead in.  
//   See [Thread Taper Construction](#subsection-thread-taper-construction) for details on the two methods.
//   Automatic negative `lead_in` lengths are limited to one quarter of the circumferential run
//   at each end. 
//   .
//   Without `thread_reference_d`, radial zero in the profile is at the neck's thread-root diameter `root_d`.
//   A supplied `thread_reference_d` puts radial zero on that diameter instead and permits negative radial coordinates.
//   The reference diameter and profile determine `root_d`.
//   If you also supply `root_d`, it must match the calculated value. Lead-in lengths are measured
//   around the thread root diameter.
//   The thread roots must overlap the body throughout the threaded region.
//   Thread root backing is automatic. Very coarse facet settings may be increased when needed
//   to fit the backing within the wall.
// Arguments:
//   wall = Radial neck-wall thickness, as an alternative to `id`. With `body_profile`, this is the minimum wall thickness.
//   ---
//   id = Inside diameter of a cylindrical neck interior. Alternative to `wall`. Default: interior-profile reference when supplied, otherwise `21.74`
//   inside_profile = Interior `[radius, height]` path in mm spanning the body height. Supplying `wall` or `id` replaces an inherited interior profile.
//   spec = Neck specification. Explicit arguments override its values.
//   neck_od / neck_d = Outside diameter of a dimensional neck body. Cannot be supplied with `body_profile`. `neck_d` is an argument synonym; specifications use `neck_od`. Default: `26.19`
//   root_d = Diameter at the thread roots. Calculated from `thread_reference_d` and `profile` when both are supplied. Otherwise default: `neck_od - 0.8 * neck_od / 26.19`
//   thread_od = Outside diameter of the thread crests. Calculated from `root_d` and `profile` when a profile supplies the depth. Default without a `profile`: `27.4`
//   height = Neck height above the support ring. Cannot be supplied with `body_profile`. Default: `17`
//   body_profile = Exterior `[radius, height]` path in mm from bottom to mouth. The minimum radius determines `neck_od`, and the last point determines body height.
//   base = Length to extend the neck at its bottom. Negative values shorten the neck without cutting into the threads. Default: `0`
//   support = Include or omit the support ring. Omit to retain the inherited choice, or use the dimensional ring for a fresh definition.
//   support_anchor_z = Axial position of the "support-ring" anchor measured from the nominal bottom of the neck. Default: lowest point of the support ring.
//   support_d = Support-ring outside diameter for a dimensional neck. Default: `33`
//   support_h = Axial support-ring thickness for a dimensional neck. Default: `max(1, height / 17)`
//   support_r = Outer-edge rounding radius, or `[bottom, top]` radii. A number rounds both equally. `"auto"` requests automatic rounding. Default: `[0,"auto"]`; `round_supp=true` selects `"auto"`
//   round_supp = Compatibility switch for calculated support rounding: `true` rounds both outer edges; `false` rounds the top only. Alternative to `support_r`. Default: `false`
//   support_chamfer = 45-degree chamfer size on both outer support-ring edges, as an alternative to `support_r`. Default: `0`
//   support_profile = Separate support-ring outline as `[radius, height]` points in mm. Negative heights extend the body below its nominal bottom when the ring is enabled.
//   lip_r = Rounding radius on the outside mouth edge, for a dimensional neck. Default: `0.58 * neck_od / 26.19` when it fits, otherwise `0`
//   lip_chamfer = 45-degree chamfer size on the outside mouth edge, as an alternative to `lip_r`. Default: `0`
//   tamper = Retaining bead: `false`, `true` to keep an inherited bead, `[bottom_depth, diameter, face_height]`, or a path of `[radius, height]` points in mm. Default: `false`
//   vents = List of angles in degrees where vertical vent slots are cut through the threads, with each slot centered on its angle. Set to `false` for no slots. Default: `[62,118,242,298]`
//   vent_width = Straight-line width in mm between the radial sides of each vent slot at the thread root. Default: `1.82 * neck_od / 26.19`. Used when slots are requested.
//   pitch = Axial distance between adjacent threads in mm. The lead is `pitch * starts`. Default: `2.7`
//   starts = Number of thread starts. Default: `1`
//   turns = Revolutions per thread start, excluding any added end tapers. Default: `0.6167 * (height - pitch - lip_r) / (pitch * starts)`
//   turn_angle = Angular travel per thread start in degrees, as an alternative to `turns`.
//   left_handed = Create left-handed threads. Default: `false`
//   thread_phase = Rotation of the threading about Z, in degrees. Default: `0`
//   thread_top_gap = Axial distance from the mouth to the upper edge of the thread profile where it meets the neck. Default: calculated to leave a small space above the threads below the lip rounding
//   thread_helix_offset = Axial distance from the mouth to the helix reference endpoint. Alternative to `thread_top_gap`.
//   thread_top_trim = Clip the threading above this distance below the mouth.
//   profile = Normalized `[axial, radial]` thread cross-section. Both endpoints lie at the root.
//   thread_reference_d = Diameter at radial coordinate zero of a supplied thread profile. Determines `root_d` together with `profile`.
//   flank_angle = Flank angle in degrees from the radial direction for a generated trapezoid. Ignored when a `profile` is supplied or inherited. Default: `15`
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
//   anchor = Attachment anchor. Default: `BOTTOM`
//   spin = Rotation about Z after anchoring. Default: `0`
//   orient = Direction of the opening after anchoring and `spin`. Default: `UP`
// Named Anchors:
//   "support-ring" = Support-ring reference plane, when the ring is present.
//   "thread-top" = Upper thread edge after trimming.
//   "thread-bottom" = Lower thread edge.
//   "tamper-top" = Top of the retaining `bead` when present.
//   "tamper-bottom" = Bottom of the retaining `bead` when present.
// Example:
//   generic_bottle_neck(wall=2,neck_od=36,thread_od=39,height=15,support_d=42,
//       pitch=3.2,starts=3,turn_angle=360,support_r=[0,"auto"],vents=false);
module generic_bottle_neck(
    wall,
    _,
    id,
    inside_profile,
    spec,
    neck_od,
    neck_d,
    root_d,
    thread_od,
    height,
    body_profile,
    base,
    support,
    support_anchor_z,
    support_d,
    support_h,
    support_r,
    round_supp,
    support_chamfer,
    support_profile,
    lip_r,
    lip_chamfer,
    tamper,
    vents,
    vent_width,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    thread_top_trim,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2,
    anchor=BOTTOM,
    spin=0,
    orient=UP
) {
    resolved=assert(is_undef(_), "\nToo many positional arguments (only 1 is accepted)")
        assert(num_defined([neck_od,neck_d])<=1, "\nGive neck_od or neck_d, not both.")
        _bc_resolve_neck([
        ["wall",wall],
        ["id",id],
        ["thread_od",thread_od],
        ["height",height],
        ["support_d",support_d],
        ["pitch",pitch],
        ["neck_od",first_defined([neck_od,neck_d])],
        ["starts",starts],
        ["turns",turns],
        ["turn_angle",turn_angle],
        ["thread_phase",thread_phase],
        ["thread_top_gap",thread_top_gap],
        ["root_d",root_d],
        ["flank_angle",flank_angle],
        ["left_handed",left_handed],
        ["lead_in",lead_in],["lead_in1",lead_in1],["lead_in2",lead_in2],["lead_in_shape",lead_in_shape],
        ["profile",profile],
        ["support_h",support_h],
        ["support_r",_bc_legacy_rounding(support_r,round_supp)],
        ["lip_r",lip_r],
        ["tamper",tamper],
        ["vents",vents],
        ["vent_width",vent_width],
        ["base",base],
        ["support",support],
        ["support_anchor_z",support_anchor_z],
        ["support_chamfer",support_chamfer],
        ["lip_chamfer",lip_chamfer],
        ["body_profile",body_profile],
        ["inside_profile",inside_profile],
        ["support_profile",support_profile],
        ["lead_in_radius",lead_in_radius],["lead_in_radius1",lead_in_radius1],["lead_in_radius2",lead_in_radius2],
        ["thread_reference_d",thread_reference_d],
        ["thread_helix_offset",thread_helix_offset],
        ["thread_top_trim",thread_top_trim]
    ],spec);
    _bc_neck(resolved,anchor,spin,orient) children();
}

function generic_bottle_neck(
    wall,
    _,
    id,
    inside_profile,
    spec,
    neck_od,
    neck_d,
    root_d,
    thread_od,
    height,
    body_profile,
    base,
    support,
    support_anchor_z,
    support_d,
    support_h,
    support_r,
    round_supp,
    support_chamfer,
    support_profile,
    lip_r,
    lip_chamfer,
    tamper,
    vents,
    vent_width,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    thread_top_trim,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2,
    anchor=BOTTOM,
    spin=0,
    orient=UP
) = no_function("generic_bottle_neck");


// Module: generic_bottle_cap()
// Synopsis: Creates a generic threaded bottle cap.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   generic_bottle_cap([wall], [texture], ...) [ATTACHMENTS];
// Description:
//   Creates an internally threaded cap with its top panel toward Z- and opening toward Z+.
//   The total cap height is `height + top_wall`. Set `top_wall=0` for an open sleeve.
//   You can supply the cap parameters directly or inherit them from `spec` and then provide overrides.
//   Use {{bottle_cap_spec()}} to create a specification, including one based on a named threading.
//   Unlike the specification maker, this module supplies legacy defaults for omitted dimensions.
//   .
//   A complete threading design requires the following choices, either supplied, inherited, or filled in by
//   the defaults in Arguments:
//   * `height` (required, with no default).
//   * `wall`.
//   * `pitch`.
//   * Exactly two of `thread_od`, `neck_od`, and `thread_depth` (required, with no defaults). If you replace any of
//     these values then you must give two of them explicitly: none of them will be inherited.
//   * `clearance`.
//   * `turns` or `turn_angle` to specify the amount of thread.
//   * `thread_top_gap` or `thread_helix_offset` to specify where the threads start relative to the inside top surface of the cap. The former measures to the edge of the thread and the latter measures to axial coordinate zero of the profile.
//   * `lead_in` or `lead_in_radius`.
//   .
//   You can supply `profile` to define the shape of the threads as a list of [axial, radial] point pairs
//   normalized by `pitch`. Both endpoints must lie at the thread root and bound the axial extent of the
//   profile. The profile must be narrower than one pitch and its radial extent must match the specified
//   thread depth.
//   If no profile is supplied or inherited then the profile is a trapezoid defined by `flank_angle`.
//   .
//   Bottle adapters use `mate_id` to determine the corresponding neck inner diameter for the threading. This parameter
//   is optional. If you override the thread dimensions, pitch, number of starts, profile, flank angle or handedness then
//   it will not be inherited.
//   .
//   Thread shape can be `lead_in_shape="recession"` (the default) or `"scaling"`.
//   The amount of lead_in is given by the 
//   `lead_in_radius` or a circumferential `lead_in` length.
//   Positive lengths extend the run; negative lengths taper within it.
//   Zero length disables lead in.  
//   See [Thread Taper Construction](#subsection-thread-taper-construction) for details on the two methods.
//   Automatic negative `lead_in` lengths are limited to one quarter of the circumferential run
//   at each end. 
//   .
//   Without `thread_reference_d`, radial zero in the profile is at `neck_od` before clearance is applied.
//   A supplied `thread_reference_d` puts radial zero on that diameter instead and permits negative radial coordinates.
//   The threads are shifted radially outward by `clearance + $slop`.
// Arguments:
//   wall = Sidewall thickness. Default: `2`
//   texture = Surface texture: `"none"`, `"knurled"`, `"sharp_knurled"`, `"ribbed"`, `"sharp_ribbed"`, or `"hex_faces"`. Default: `"none"`
//   ---
//   top_wall = Thickness of the cap top, or zero for an open sleeve. Default: `wall`
//   spec = Cap specification. Explicit arguments override its values.
//   height = Interior height of the cap.
//   thread_od = Diameter at the thread roots before clearance.
//   neck_od = Diameter at the thread tips before clearance.
//   thread_depth = Radial thread depth. Supply exactly two of `thread_od`, `neck_od`, and `thread_depth`.
//   clearance = Radial distance to shift the cap threads outward, in addition to `$slop`. Default: `0.2`
//   tolerance = Deprecated alias for `clearance`. Do not supply both.
//   mate_id = Mating neck inside diameter for the default adapter passage.
//   pitch = Axial distance between adjacent threads in mm. The lead is `pitch * starts`. Default: `2.7`
//   starts = Number of thread starts. Default: `1`
//   turns = Revolutions per thread start, excluding any added end tapers. Default: `(height - pitch) / (pitch * starts)`
//   turn_angle = Angular travel per thread start in degrees, as an alternative to `turns`.
//   left_handed = Create left-handed threads. Default: `false`
//   thread_phase = Rotation of the threading about Z, in degrees. Default: `0`
//   thread_top_gap = Axial distance from the inside top surface to the nearest edge of the thread profile at the wall. Default: `pitch / 2 + pitch * min(column(profile, 0))`
//   thread_helix_offset = Axial distance from the inside top surface to the helix reference endpoint. Alternative to `thread_top_gap`.
//   profile = Normalized `[axial, radial]` thread cross-section. Both endpoints lie at the root.
//   thread_reference_d = Diameter at radial coordinate zero of a supplied thread profile.
//   flank_angle = Flank angle in degrees from the radial direction for a generated trapezoid. Ignored when a `profile` is supplied or inherited. Default: `15`
//   lead_in = Common circumferential taper length at the thread root. Positive extends the run; negative tapers within it; zero disables it. Alternative to `lead_in_radius`.
//   lead_in1 = Lower-end length override, before orientation.
//   lead_in2 = Upper-end length override, before orientation.
//   lead_in_radius = Common circular taper radius, as an alternative to length. Radius-defined ends extend the run.
//   lead_in_radius1 = Lower-end circular radius override, before orientation.
//   lead_in_radius2 = Upper-end circular radius override, before orientation.
//   lead_in_shape = Section adjustment at both ends: `"recession"` or `"scaling"`. Default: `"recession"`
//   anchor = Attachment anchor. Default: `BOTTOM`
//   spin = Rotation about Z after anchoring. Default: `0`
//   orient = Direction of the opening after anchoring and `spin`. Default: `UP`
//   $slop = Additional radial manufacturing clearance. Default: `0`
// Named Anchors:
//   "inside-top" = Interior top-panel surface, or its reference plane for an open sleeve.
//   "thread-top" = Thread edge nearest the top panel.
//   "thread-bottom" = Thread edge nearest the opening.
// Example:
//   generic_bottle_cap(neck_od=25,thread_od=27.4,height=12,wall=2);
module generic_bottle_cap(
    wall,
    texture,
    _,
    top_wall,
    spec,
    height,
    thread_od,
    neck_od,
    thread_depth,
    clearance,
    mate_id,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2,
    anchor,
    spin=0,
    orient=UP,
    tolerance
) {
    if (is_def(tolerance)) echo("WARNING: tolerance is deprecated; use clearance instead.");
    resolved=assert(is_undef(_), "\nToo many positional arguments (only 2 are accepted)")
        assert(is_undef(clearance) || is_undef(tolerance), "\nGive clearance or its deprecated alias tolerance, not both.")
        _bc_resolve_cap([
        ["wall",wall],
        ["texture",texture],
        ["height",height],
        ["thread_depth",thread_depth],
        ["thread_od",thread_od],
        ["clearance",default(clearance,tolerance)],
        ["neck_od",neck_od],
        ["flank_angle",flank_angle],
        ["pitch",pitch],
        ["starts",starts],
        ["turns",turns],
        ["turn_angle",turn_angle],
        ["thread_phase",thread_phase],
        ["thread_top_gap",thread_top_gap],
        ["top_wall",top_wall],
        ["left_handed",left_handed],
        ["lead_in",lead_in],["lead_in1",lead_in1],["lead_in2",lead_in2],["lead_in_shape",lead_in_shape],
        ["profile",profile],
        ["lead_in_radius",lead_in_radius],["lead_in_radius1",lead_in_radius1],["lead_in_radius2",lead_in_radius2],
        ["thread_reference_d",thread_reference_d],
        ["thread_helix_offset",thread_helix_offset],
        ["mate_id",mate_id]
    ],spec);
    _bc_cap(resolved,anchor,spin,orient) children();
}

function generic_bottle_cap(
    wall,
    texture,
    _,
    top_wall,
    spec,
    height,
    thread_od,
    neck_od,
    thread_depth,
    clearance,
    mate_id,
    pitch,
    starts,
    turns,
    turn_angle,
    left_handed,
    thread_phase,
    thread_top_gap,
    thread_helix_offset,
    profile,
    thread_reference_d,
    flank_angle,
    lead_in, lead_in1, lead_in2, lead_in_shape,
    lead_in_radius, lead_in_radius1, lead_in_radius2,
    anchor,
    spin=0,
    orient=UP,
    tolerance
) = no_function("generic_bottle_cap");


// Function: bottle_thread_profile()
// Synopsis: Converts a measured thread cross-section into a normalized thread profile.
// Topics: Bottles, Threading
// Usage:
//   profile = bottle_thread_profile(points, pitch, [internal=]);
// Description:
//   Converts a measured axial cross-section in [radial, axial] millimeters to the [axial, radial]
//   coordinates normalized by `pitch` that thread_helix() and the generic bottle constructors use. The axial
//   extent is centered at zero. For a cap, the axial direction is reflected and the radial origin moves from
//   the `wall` to the inward thread tip.
//   .
//   List the points from bottom to top as the thread sits on an upright bottle. Both endpoints are at the
//   root with radial coordinate zero. Neck offsets extend outward and are positive; cap offsets extend
//   inward and are negative. The result is the nominal `profile` used before construction overlap is added.
// Arguments:
//   points = Measured [radial, axial] points, including both root edges.
//   pitch = Axial distance between adjacent threads.
//   ---
//   internal = True for a cap `profile` with negative radial offsets. Default: false
// Example(NORENDER):
//   profile = bottle_thread_profile([[0,0],[1.2,.4],[1.2,.9],[0,1.9]],3.63);
function bottle_thread_profile(points,pitch,_,internal=false) =
    assert(is_undef(_), "\nToo many positional arguments (only 2 are accepted)")
    assert(_bc_positive(pitch), "\npitch must be positive.")
    let(inside=default(internal,false))
    assert(is_bool(inside), "\ninternal must be boolean.")
    assert(_bc_path(points,3), "\npoints must contain at least three finite [radial, axial] points.")
    assert(points[0].x==0 && points[len(points)-1].x==0,
           "\nBoth endpoints of a measured thread profile must have radial zero.")
    assert(inside ? _bc_max(points,0)==0 && _bc_min(points,0)<0 : _bc_min(points,0)==0 && _bc_max(points,0)>0,
           "\nExternal profiles need positive radial offsets; internal profiles need negative offsets.")
    let(depth=inside?-_bc_min(points,0):_bc_max(points,0),
        mid=(_bc_min(points,1)+_bc_max(points,1))/2,
        p=[for(v=points) [ (inside?-1:1)*(v.y-mid)/pitch, (inside?depth+v.x:v.x)/pitch ]])
    _bc_profile(_bc_reverse(p),inside);


// Internal specification resolution and construction.
_sp_specs = [
  [400, //diam     T      I      H     S    tpi
        [[ 18, [ 17.68,  8.26,  9.42, 0.94, 8]],
         [ 20, [ 19.69, 10.26,  9.42, 0.94, 8]],
         [ 22, [ 21.69, 12.27,  9.42, 0.94, 8]],
         [ 24, [ 23.67, 13.11, 10.16, 1.17, 8]],
         [ 28, [ 27.38, 15.60, 10.16, 1.17, 6]],
         [ 30, [ 28.37, 16.59, 10.24, 1.17, 6]],
         [ 33, [ 31.83, 20.09, 10.24, 1.17, 6]],
         [ 35, [ 34.34, 22.23, 10.24, 1.17, 6]],
         [ 38, [ 37.19, 25.07, 10.24, 1.17, 6]],
         [ 40, [ 39.75, 27.71, 10.24, 1.17, 6]],
         [ 43, [ 41.63, 29.59, 10.24, 1.17, 6]],
         [ 45, [ 43.82, 31.78, 10.24, 1.17, 6]],
         [ 48, [ 47.12, 35.08, 10.24, 1.17, 6]],
         [ 51, [ 49.56, 37.57, 10.36, 1.17, 6]],
         [ 53, [ 52.07, 40.08, 10.36, 1.17, 6]],
         [ 58, [ 56.06, 44.07, 10.36, 1.17, 6]],
         [ 60, [ 59.06, 47.07, 10.36, 1.17, 6]],
         [ 63, [ 62.08, 50.09, 10.36, 1.17, 6]],
         [ 66, [ 65.07, 53.09, 10.36, 1.17, 6]],
         [ 70, [ 69.06, 57.07, 10.36, 1.17, 6]],
         [ 75, [ 73.56, 61.57, 10.36, 1.17, 6]],
         [ 77, [ 76.66, 64.67, 12.37, 1.52, 6]],
         [ 83, [ 82.58, 69.93, 12.37, 1.52, 5]],
         [ 89, [ 88.75, 74.12, 13.59, 1.52, 5]],
         [100, [ 99.57, 84.94, 15.16, 1.52, 5]],
         [110, [109.58, 94.92, 15.16, 1.52, 5]],
         [120, [119.56,104.93, 17.40, 1.52, 5]],
        ]],
  [410, //diam     T      I      H     S    tpi  L      W
        [[ 18, [ 17.68,  8.26, 13.28, 0.94, 8,  9.17, 2.13]],
         [ 20, [ 19.69, 10.26, 14.07, 0.94, 8,  9.17, 2.13]],
         [ 22, [ 21.69, 12.27, 14.86, 0.94, 8,  9.55, 2.13]],
         [ 24, [ 23.67, 13.11, 16.41, 1.17, 8, 11.10, 2.13]],
         [ 28, [ 27.38, 15.60, 17.98, 1.17, 6, 11.76, 2.39]],
         ]],
  [415, //diam     T      I      H     S    tpi  L      W
        [[ 13, [ 12.90,  5.54, 11.48, 0.94,12,  7.77, 1.14]],
         [ 15, [ 14.61,  6.55, 14.15, 0.94,12,  8.84, 1.14]],
         [ 18, [ 17.68,  8.26, 15.67, 0.94, 8, 10.90, 2.13]],
         [ 20, [ 19.69, 10.26, 18.85, 0.94, 8, 11.58, 2.13]],
         [ 22, [ 21.69, 12.27, 21.26, 0.94, 8, 13.87, 2.13]],
         [ 24, [ 23.67, 13.11, 24.31, 1.17, 8, 14.25, 2.13]],
         [ 28, [ 27.38, 15.60, 27.48, 1.17, 6, 16.64, 2.39]],
         [ 33, [ 31.83, 20.09, 32.36, 1.17, 6, 19.61, 2.39]],
         ]],
  [425, [
    [13, [(0.514+0.502)/2*INCH, 0.218*INCH, (0.325+0.295)/2*INCH, (0.052+0.022)/2*INCH, 12]],
    [15, [(0.581+0.569)/2*INCH, 0.258*INCH, (0.325+0.295)/2*INCH, (0.052+0.022)/2*INCH, 12]]
  ]],
  [444, [
    [24, [(0.94+0.924)/2*INCH, 0.516*INCH, (0.587+0.557)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [28, [(1.088+1.068)/2*INCH, 0.614*INCH, (0.602+0.572)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [33, [(1.265+1.241)/2*INCH, 0.791*INCH, (0.62+0.59)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [38, [(1.476+1.452)/2*INCH, 0.987*INCH, (0.671+0.641)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [43, [(1.654+1.624)/2*INCH, 1.165*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [45, [(1.74+1.71)/2*INCH, 1.251*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [48, [(1.87+1.84)/2*INCH, 1.381*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [53, [(2.067+2.032)/2*INCH, 1.578*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [56, [(2.145+2.11)/2*INCH, 1.656*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [58, [(2.224+2.189)/2*INCH, 1.735*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [63, [(2.461+2.426)/2*INCH, 1.972*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [70, [(2.77+2.735)/2*INCH, 2.247*INCH, (0.678+0.648)/2*INCH, (0.109+0.079)/2*INCH, 4]],
    [73, [(2.864+2.829)/2*INCH, 2.375*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [75, [(2.913+2.878)/2*INCH, 2.424*INCH, (0.678+0.648)/2*INCH, (0.19+0.16)/2*INCH, 6]],
    [83, [(3.268+3.233)/2*INCH, 2.753*INCH, (0.678+0.648)/2*INCH, (0.155+0.125)/2*INCH, 5]]
  ]]
];

_sp_twist = [ [400, 360],
              [410, 540],
              [415, 720],
              [425, 720],
              [444, 405]
            ];

// profile data: tpi, total width, depth,
_sp_thread_width= [
                [5, 3.05],
                [6, 2.39],
                [8, 2.13],
                [12, 1.14],  // But note style M is different
               ];

function _sp_thread_profile(tpi, a, S, style, flip=false) =
    tpi==12 ? _bc_sp12_profile(S,style,flip) :
    let(
        pitch = 1/tpi*INCH,
        cL = a*(1-1/sqrt(3)),
        cM = (1-tan(10))*a/2,
        // SP specified roundings for the thread profile have special case for tpi=12
        roundings = style=="L" && tpi < 12 ? 0.5
                  : style=="M" && tpi < 12 ? [0.25, 0.25, 0.75, 0.75]
                  : style=="L" ? [0.38, 0.13, 0.13, 0.38]
                  : /* style=="M" */  [0.25, 0.25, 0.2, 0.5],
        path1 = style=="L"
                  ? round_corners([[-1/2*pitch,-a/2],
                                   [-a/2,-a/2],
                                   [-cL/2,0],
                                   [cL/2,0],
                                   [a/2,-a/2],
                                   [1/2*pitch,-a/2]], radius=roundings, closed=false,$fn=24)
                  : round_corners(
                       [[-1/2*pitch,-a/2],
                                   [-a/2, -a/2],
                                   [-cM, 0],
                                   [0,0],
                                   [a/2,-a/2],
                                   [1/2*pitch,-a/2]], radius=roundings, closed=false, $fn=24),
        path2 = flip ? reverse(xflip(path1)) : path1
   )
   // Shift so that the profile is S mm from the right end to create proper length S top gap
   select(right(-a/2+1/2-S,p=path2),1,-2)/pitch;

// Standards-based presets. Sources and cap-design assumptions are recorded below.
function _bc_specs(type) =
    let(t=_bc_type(type))
    _bc_prefix_string(t,"sp") ? _bc_sp_specs(t) :
    _bc_prefix_string(t,"gp") || _bc_prefix_string(t,"gme21.00-") || _bc_prefix_string(t,"gf316-") ? _bc_glass_specs(t) :
    _bc_prefix_string(t,"mason") ? assert(false,"\nUse mason, mason-wide, or an explicit gp<size>-450/460 threading. Approximate mason<size>-400/450L/M names have been retired.") undef :
    in_list(t,["pco1810","pco1881"]) ? _bc_pco_specs(t) :
    in_list(t,_bc_pcf_types()) ? _bc_pcf_specs(t) : _bc_standard_specs(t);

// Private resolution helpers. Public specs contain only public argument names.
function _bc_finite(x) = is_num(x) && x==x && abs(x)<1/0;
function _bc_positive(x) = _bc_finite(x) && x>0;
function _bc_nonnegative(x) = _bc_finite(x) && x>=0;
// Undefined entries inherit; the first defined duplicate retains the earlier spec convention.
// Canonicalize once at an input boundary so all resolved structures have unique keys.
function _bc_list(spec) = is_undef(spec) ? [] :
    assert(is_list(spec) && len([for(e=spec) if(!is_list(e) || len(e)!=2 || !is_string(e[0])) 1])==0,
           "\nspec must be a bottle specification structure with named values.")
    let(s=[for(e=spec) if(!is_undef(e[1])) e])
    [for(i=[0:1:len(s)-1]) if(search([s[i][0]],s)[0]==i) s[i]];
function _bc_get(spec,key,dflt=undef) = default(struct_val(default(spec,[]),key),dflt);
function _bc_has(spec,key) = !is_undef(_bc_get(spec,key));
function _bc_body_dim_keys() = ["neck_od","height","support_d","support_h","support_r","support_chamfer","lip_r","lip_chamfer"];
function _bc_neck_groups() = [["thread_top_gap","thread_helix_offset"],["wall","id"],["turns","turn_angle"],["lip_r","lip_chamfer"],["support_r","support_chamfer"],["lead_in1","lead_in_radius1"],["lead_in2","lead_in_radius2"]];
function _bc_cap_groups() = [["thread_top_gap","thread_helix_offset"],["thread_od","neck_od","thread_depth"],["turns","turn_angle"],["lead_in1","lead_in_radius1"],["lead_in2","lead_in_radius2"]];

// Ordinary values use struct_set(). Clear a coupled group only when this layer replaces it.
function _bc_merge(base,updates,groups=[]) =
    let(u0=_bc_expand_tapers(_bc_list(updates)),
        // true preserves an inherited bead; false is an explicit removal.
        u=[for(e=u0) if(!(e[0]=="tamper" && e[1]==true)) e],
        remove=concat([for(group=groups) if(len([for(k=group) if(_bc_has(u,k)) 1])) each group],
            _bc_has(u,"body_profile") ? concat(_bc_body_dim_keys(),
                ["support_profile","support_anchor_z","tamper"]) : [],
            _bc_has(u,"support_profile") ? ["support_anchor_z"] : [],
            _bc_has(u,"wall") || _bc_has(u,"id") ? ["inside_profile"] : [],
            _bc_has(u,"profile") && !_bc_has(u,"thread_reference_d") ? ["thread_reference_d"] : [],
            groups==_bc_neck_groups() && _bc_has(u,"thread_reference_d") ? ["root_d"] : [],
            len([for(k=["thread_od","neck_od","thread_depth","pitch","starts","profile","flank_angle","left_handed"])
                if(_bc_has(u,k)) 1]) ? ["mate_id"] : []),
        kept=struct_remove(_bc_expand_tapers(_bc_list(base)),remove))
    struct_set(kept,[for(e=u) each e]);

function _bc_taper_keys() = ["lead_in","lead_in1","lead_in2","lead_in_radius","lead_in_radius1","lead_in_radius2"];
function _bc_expand_tapers(s) =
    let(v=[_bc_get(s,"lead_in"),_bc_get(s,"lead_in_radius")],
        ends=[for(i=[1:2]) _ss_end_dimension(v[0],undef,v[1],
            _bc_get(s,str("lead_in",i)),undef,_bc_get(s,str("lead_in_radius",i)))])
    concat([for(e=s) if(!in_list(e[0],_bc_taper_keys())) e],
        [for(i=[0:1]) each concat(is_def(ends[i][0])?[[str("lead_in",i+1),ends[i][0]]]:[],
                                is_def(ends[i][2])?[[str("lead_in_radius",i+1),ends[i][2]]]:[])]);
function _bc_taper_shape(s) =
    let(shape=_bc_get(s,"lead_in_shape","recession"))
    assert(in_list(shape,["scaling","recession"]),
           "\nBottle lead_in_shape must be scaling or recession.") shape;
// Plans are lower/upper, in the un-oriented construction frame.
// Bottle taper lengths use the nominal root, independently of profile placement.
function _bc_taper_plan(s,automatic,tip,root,turns,internal=false) =
    let(run=2*PI*root*turns,
        plans=[for(i=[1:2]) let(L=_bc_get(s,str("lead_in",i)),R=_bc_get(s,str("lead_in_radius",i)),
            request=is_def(R)?[undef,undef,R]:[default(L,max(automatic,-run/4)),undef,undef])
            _ss_circle_end(request,root,tip,root,internal)])
    assert(sum([for(p=plans) max(0,-p[0])])<360*turns,
           "\nThe inward lead-ins must total less than the thread run.") plans;

function _bc_check_spec(spec,keys) =
    let(s=_bc_list(spec), unknown=[for(e=s) if(!in_list(e[0],keys)) e[0]])
    assert(!_bc_has(s,"thread_taper_radius"), "\nthread_taper_radius has been renamed lead_in_radius.")
    assert(!_bc_has(s,"support_z"), "\nUse support_anchor_z instead of support_z.")
    assert(!_bc_has(s,"base_h"), "\nbase_h has been replaced by the signed base adjustment; update the specification.")
    assert(!in_list("clearance",keys) || !_bc_has(s,"tolerance"),
           "\nUse clearance instead of tolerance in cap specifications.")
    assert(!in_list("clearance",keys) || !_bc_has(s,"id"),
           "\nCap specifications no longer accept id. Set clearance=(id-thread_od)/2 using the previous cavity diameter.")
    len(unknown) ? echo(str("WARNING: Ignoring unknown bottle specification key(s): ",unknown))
        struct_remove(s,"thread_root_overlap") : s;
function _bc_nkeys() = ["wall","neck_od","id","thread_od","height","support_d","pitch",
    "starts","turns","turn_angle","thread_phase","thread_top_gap","root_d","flank_angle","left_handed",
    "lead_in","lead_in1","lead_in2","lead_in_shape","lead_in_radius1","lead_in_radius2","profile","support_h","support_r","lip_r","tamper","vents","vent_width","base","support","support_anchor_z",
    "support_chamfer","lip_chamfer","body_profile","inside_profile","support_profile","lead_in_radius","thread_reference_d","thread_helix_offset","thread_top_trim"];
function _bc_ckeys() = ["wall","texture","height","thread_depth","thread_od","neck_od","clearance",
    "flank_angle","pitch","starts","turns","turn_angle","thread_phase","thread_top_gap","left_handed",
    "lead_in","lead_in1","lead_in2","lead_in_shape","lead_in_radius1","lead_in_radius2","profile","top_wall","lead_in_radius","thread_reference_d","thread_helix_offset","mate_id"];
function _bc_common(a,s,keys,groups) =
    let(args=_bc_expand_tapers(_bc_list(a)),spec=_bc_expand_tapers(_bc_check_spec(s,keys)))
    assert(!(_bc_has(args,"turns") && _bc_has(args,"turn_angle")), "\nCannot give both turns and turn_angle.")
    assert(!(_bc_has(spec,"turns") && _bc_has(spec,"turn_angle")), "\nspec cannot define both turns and turn_angle.")
    assert(!(_bc_has(args,"thread_top_gap") && _bc_has(args,"thread_helix_offset")), "\nGive thread_top_gap or thread_helix_offset, not both.")
    assert(!(_bc_has(spec,"thread_top_gap") && _bc_has(spec,"thread_helix_offset")), "\nspec cannot define both thread_top_gap and thread_helix_offset.")
    assert(!(_bc_has(args,"support_r") && _bc_get(args,"support_chamfer",0)>0 && _bc_support_active(_bc_get(args,"support_r"))),
           "\nGive support_r or support_chamfer, not both.")
    assert(!(_bc_has(spec,"support_r") && _bc_get(spec,"support_chamfer",0)>0 && _bc_support_active(_bc_get(spec,"support_r"))),
           "\nspec cannot request both support rounding and chamfers.")
    _bc_merge(spec,args,groups);
function _bc_turns(s,dflt) =
    let(t=_bc_get(s,"turns",_bc_has(s,"turn_angle") ? _bc_get(s,"turn_angle")/360 : dflt))
    assert(_bc_positive(t), "\nThread turns must be a positive finite number.") t;
function _bc_path(p,n=2) = is_list(p) && len(p)>=n &&
    len([for(v=p) if(!is_list(v) || len(v)!=2 || !_bc_finite(v[0]) || !_bc_finite(v[1])) 1])==0;
function _bc_min(p,k) = min([for(v=p) v[k]]);
function _bc_max(p,k) = max([for(v=p) v[k]]);
function _bc_reverse(p) = [for(i=[len(p)-1:-1:0]) p[i]];
function _bc_cross(a,b,c) = (b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
function _bc_on_seg(a,b,c) = abs(_bc_cross(a,b,c))<1e-9 &&
    c.x>=min(a.x,b.x)-1e-9 && c.x<=max(a.x,b.x)+1e-9 && c.y>=min(a.y,b.y)-1e-9 && c.y<=max(a.y,b.y)+1e-9;
function _bc_hit(a,b,c,d) =
    (_bc_cross(a,b,c)*_bc_cross(a,b,d)<0 && _bc_cross(c,d,a)*_bc_cross(c,d,b)<0) ||
    _bc_on_seg(a,b,c) || _bc_on_seg(a,b,d) || _bc_on_seg(c,d,a) || _bc_on_seg(c,d,b);
function _bc_simple(p) =
    let(n=len(p)) len([for(i=[0:n-1],j=[0:n-1])
        if(j>i+1 && !(i==0 && j==n-1) && _bc_hit(p[i],p[(i+1)%n],p[j],p[(j+1)%n])) 1])==0;
function _bc_dedup(p) = [for(i=[0:len(p)-1]) if(i==0 || norm(p[i]-p[i-1])>1e-9) p[i]];
function _bc_trapezoid(pitch,depth,flank,internal=false) =
    assert(_bc_finite(flank) && flank>=0 && flank<90, "\nflank_angle must be between 0 (inclusive) and 90 degrees.")
    let(q=depth/pitch, delta=q*tan(flank), tip=.25-delta/2, root=.25+delta/2)
    assert(tip>0, "\nThread depth and flank_angle leave no crest width; reduce either or increase pitch.")
    internal ? [[-root,q],[-tip,0],[tip,0],[root,q]]
             : [[root,0],[tip,q],[-tip,q],[-root,0]];
function _bc_profile(p,internal=false,reference=false) =
    assert(_bc_path(p,3), "\nprofile must contain at least three finite [axial, radial] points.")
    assert(reference ? _bc_max(p,1)>_bc_min(p,1) :
           _bc_min(p,1)>=0 && _bc_max(p,1)>0 && abs(_bc_min(p,1))<1e-8,
           "\nprofile radial coordinates must start at zero and have positive depth.")
    let(root=internal?_bc_max(p,1):_bc_min(p,1), ends=[p[0].x,p[len(p)-1].x])
    assert(abs(p[0].y-root)<1e-8 && abs(p[len(p)-1].y-root)<1e-8,
           "\nBoth profile endpoints must lie at the thread root.")
    assert(abs(min(ends)-_bc_min(p,0))<1e-8 && abs(max(ends)-_bc_max(p,0))<1e-8,
           "\nThe profile's root edges must bound its axial extent.")
    assert(_bc_max(p,0)-_bc_min(p,0)<1, "\nThe thread profile must be narrower than one pitch.")
    assert(_bc_simple(p), "\nThe thread profile must not self-intersect.") p;

// The legacy generic cap has a small tip clearance. Trim its trapezoid crest at
// constant radial depth instead of tilting the flanks by moving the root vertices.
function _bc_cap_tip(profile,amount) = amount==0 ? profile :
    let(q=amount/_bc_max(profile,1))
    [profile[0], lerp(profile[1],profile[0],q), lerp(profile[2],profile[3],q), profile[3]];

function _bc_pair(x) = is_list(x)?x:[x,x];
function _bc_extra(lead,pitch,starts,r) = max(0,lead)*pitch*starts/(2*PI*r);
function _bc_arc(c,r,a,b) = r==0 ? [c] :
    let(n=max(1,ceil(segs(r)*(b-a)/360)))
    [for(i=[0:n]) c+r*[cos(a+(b-a)*i/n),sin(a+(b-a)*i/n)]];


// Convert the old lower-edge switch at the constructor boundary only.
function _bc_legacy_rounding(r,legacy) =
    assert(is_undef(r) || is_undef(legacy), "\nGive support_r or round_supp, not both.")
    assert(is_undef(legacy) || is_bool(legacy), "\nround_supp must be boolean.")
    is_def(r) ? r : is_undef(legacy) ? undef : legacy ? "auto" : [0,"auto"];
function _bc_radius_request(v) = _bc_nonnegative(v) || v=="auto";
function _bc_support_pair(v) =
    let(p=is_list(v)?v:[v,v])
    assert(len(p)==2 && _bc_radius_request(p[0]) && _bc_radius_request(p[1]),
        "\nsupport_r must be a nonnegative radius, \"auto\", or a [bottom, top] pair of those values.") p;
function _bc_support_active(v) =
    let(p=_bc_support_pair(v)) len([for(x=p) if(x=="auto" || x>0) 1])>0;
function _bc_support_radii(v,height,thickness,projection) =
    let(p=_bc_support_pair(v),
        fixed=[for(x=p) x=="auto"?0:x], count=len([for(x=p) if(x=="auto") 1]),
        total=fixed[0]+fixed[1],
        // Same height/projection sizing rule as the dimensional generic neck.
        sized=floor(min(.30*max(1,height/17),projection)*5000)/10000)
    assert(max(fixed)<=projection+1e-9 && total<=thickness+1e-9,
        "\nThe support radii must fit the ring projection and their sum must fit support_h.")
    let(auto=count==0?0:max(0,min(sized,projection-.001,(thickness-total)/count-.001)))
    [for(x=p) x=="auto"?auto:x];

// Body exterior, from the bottom up. The inside is completed by the renderer.
function _bc_body(n,sd,sh,b,h,sr,sc,lr,lc) =
    let(r=n/2,s=sd/2,ring=sd>n && sh>0,rb=sr[0],rt=sr[1])
    _bc_dedup(concat(
        ring ? concat(
            b>0 ? [[r,0],[r,b]] : [],
            sc>0 ? [[s-sc,b],[s,b+sc],[s,b+sh-sc],[s-sc,b+sh],[r,b+sh]] :
                concat([[s-rb,b]],_bc_arc([s-rb,b+rb],rb,-90,0),
                       [[s,b+sh-rt]],_bc_arc([s-rt,b+sh-rt],rt,0,90),[[r,b+sh]])
        ) : [[r,0]],
        lc>0 ? [[r,h-lc],[r-lc,h]] : concat([[r,h-lr]],_bc_arc([r-lr,h-lr],lr,0,90))
    ));
function _bc_body_check(p,id) =
    assert(_bc_path(p), "\nbody_profile must contain at least two finite [radius, height] points.")
    assert(p[0].y==0 && p[len(p)-1].y>0, "\nbody_profile must run from height zero to a positive top height.")
    assert(len([for(i=[1:len(p)-1]) if(p[i].y<p[i-1].y-1e-9) 1])==0,
           "\nbody_profile heights must be nondecreasing.")
    assert(_bc_min(p,0)>id/2, "\nThe inside diameter must fit within every part of body_profile.")
    _bc_dedup(p);
function _bc_body_r(p,z) = min([for(i=[0:len(p)-2])
    if(z>=p[i].y-1e-8 && z<=p[i+1].y+1e-8)
        abs(p[i].y-p[i+1].y)<1e-9 ? min(p[i].x,p[i+1].x) :
        p[i].x+(p[i+1].x-p[i].x)*(z-p[i].y)/(p[i+1].y-p[i].y)]);
function _bc_thread_body_r(p,z0,z1) = min(concat([_bc_body_r(p,z0),_bc_body_r(p,z1)],
    [for(v=p) if(v.y>=z0 && v.y<=z1) v.x]));
function _bc_tamper(t,n,h,id,ext=0) = t==false || t==true ? [] :
    let(q=is_list(t) && len(t)==3 && is_num(t[0]) ?
             assert(_bc_positive(t[1]-n) && _bc_positive(t[2]) && _bc_finite(t[0]),
                    "\ntamper must be [bottom_depth, diameter, face_height] with diameter > neck_od and face_height > 0.")
             [[n/2,h-t[0]],[t[1]/2,h-t[0]],[t[1]/2,h-t[0]+t[2]],
              [n/2,h-t[0]+t[2]+(t[1]-n)/2]] :
             assert(_bc_path(t,3), "\ntamper must be false, true, a three-number bead, or a path of [radius, height] points.")
             // A separate support ring can extend the nominal bottom downward.
             [for(v=t) v+[0,ext]])
    assert(_bc_min(q,1)>=0 && _bc_max(q,1)<=h && _bc_min(q,0)>id/2,
           "\nThe tamper profile must fit outside the interior and within the neck height.")
    assert(_bc_simple(_bc_back_feature(q)), "\nThe tamper profile must not self-intersect.")
    let(e=min(.05,(_bc_min(q,0)-id/2)/4))
    concat([[_bc_min(q,0)-e,q[0].y]],q,[[_bc_min(q,0)-e,q[len(q)-1].y]]);

function _bc_resolve_neck(a=[],spec=undef) =
    let(s=_bc_common(a,spec,_bc_nkeys(),_bc_neck_groups()),adj=_bc_get(s,"base",0))
    assert(_bc_finite(adj),"\nbase must be a finite number.")
    _bc_adjust_neck(_bc_resolve_neck_nominal(s,a,spec),adj);

function _bc_resolve_neck_nominal(s,a,spec) =
    let(custom=_bc_get(s,"body_profile"),
        conflicts=[for(k=_bc_body_dim_keys()) if(_bc_has(s,k)) k])
    assert(is_undef(custom) || len(conflicts)==0,
           str("\nCannot use dimensional neck parameters with body_profile: ",conflicts))
    let(n=is_undef(custom)?_bc_get(s,"neck_od",26.19):
            assert(_bc_path(custom), "\nbody_profile must contain at least two finite [radius, height] points.") 2*_bc_min(custom,0),
        pitch=_bc_get(s,"pitch",2.7), starts=_bc_get(s,"starts",1),
        hh=is_undef(custom)?_bc_get(s,"height",17):custom[len(custom)-1].y,
        sd=is_undef(custom)?_bc_get(s,"support_d",33):0,
        support=_bc_get(s,"support",true),support_anchor_z=_bc_get(s,"support_anchor_z"),
        w=_bc_get(s,"wall"), idi=_bc_get(s,"id"),
        prof=_bc_get(s,"profile"), flank=_bc_get(s,"flank_angle",15),
        phase=_bc_get(s,"thread_phase",0), hand=_bc_get(s,"left_handed",false))
    assert(!(_bc_has(_bc_list(a),"wall") && _bc_has(_bc_list(a),"id")), "\nGive either wall or id, not both.")
    assert(!(_bc_has(_bc_list(spec),"wall") && _bc_has(_bc_list(spec),"id")), "\nspec cannot define both wall and id.")
    assert(_bc_positive(n) && _bc_positive(pitch) && _bc_positive(hh), "\nneck_od, pitch and height must be positive finite numbers.")
    assert(_bc_nonnegative(sd), "\nsupport_d must be a nonnegative finite number.")
    assert(is_bool(support), "\nsupport must be boolean.")
    assert(is_undef(support_anchor_z) || _bc_finite(support_anchor_z), "\nsupport_anchor_z must be a finite number.")
    assert(is_num(starts) && starts>=1 && floor(starts)==starts, "\nstarts must be a positive integer.")
    assert(is_bool(hand), "\nleft_handed must be boolean.")
    assert(_bc_finite(phase), "\nthread_phase must be a finite angle.")
    assert(is_undef(w) || (_bc_positive(w) && 2*w<n), "\nwall must be positive and less than half neck_od.")
    let(inner=_bc_get(s,"inside_profile"),
        derived_id=is_undef(inner)?undef:
            assert(_bc_path(inner), "\ninside_profile must contain finite [radius, height] points.")
            let(openings=[for(p=inner) if(p.x>0) p.x])
            assert(len(openings)>0, "\ninside_profile must include a positive opening.") 2*min(openings),
        id=is_undef(w)?first_defined([idi,derived_id,21.74]):n-2*w)
    assert(_bc_positive(id) && id<n, "\nid must be positive and smaller than neck_od.")
    let(sh=sd>0 ? _bc_get(s,"support_h",max(1,hh/17)) : 0,
        lr0=is_undef(custom)?_bc_get(s,"lip_r"):0, lc=is_undef(custom)?_bc_get(s,"lip_chamfer",0):0,
        lr=lc>0 ? 0 : default(lr0, .58*n/26.19>(n-id)/2 ? 0 : .58*n/26.19),
        sc=is_undef(custom) && sd>n ? _bc_get(s,"support_chamfer",0):0,
        sri=is_undef(custom)?_bc_get(s,"support_r"):0,
        request=default(sri,[0,"auto"]),
        sr=sc>0 || sd<=n || sh==0 ? [0,0] : _bc_support_radii(request,hh,sh,(sd-n)/2),
        h0=sh+hh)
    assert(_bc_nonnegative(sh) && (sd<=n || sh>0), "\nA projecting support ring requires positive support_h.")
    assert(_bc_nonnegative(lr) && _bc_nonnegative(lc) && max(lr,lc)<=(n-id)/2,
           "\nThe lip rounding or chamfer must fit within the neck wall.")
    assert(is_undef(sri) || len(_bc_support_pair(sri))==2, "\nInvalid support_r.")
    assert(_bc_nonnegative(sc), "\nsupport_chamfer must be nonnegative.")
    assert(sc==0 || (sd>n && 2*sc<=sh && sc<(sd-n)/2), "\nThe support chamfer must fit within the support ring.")
    assert(!(is_def(lr0) && lr0>0 && lc>0), "\nGive lip_r or lip_chamfer, not both.")
    assert(!(is_def(sri) && _bc_support_active(sri) && sc>0), "\nGive support_r or support_chamfer, not both.")
    let(body0=_bc_body_check(is_undef(custom) ?
              let($fn=segs(max(33,sd)/2)) _bc_body(n,support?sd:0,sh,0,h0,sr,sc,lr,lc) : custom,id),
        hnom=body0[len(body0)-1].y,
        inside0=_bc_inside_check(_bc_get(s,"inside_profile",[[id/2,0],[id/2,hnom]]),body0),
        sp0=support?_bc_get(s,"support_profile",[]):[],
        validsp=assert(is_list(sp0) && (len(sp0)==0 || _bc_path(sp0)),"\nsupport_profile must be a radial/height path.") true,
        // A support profile may extend below the nominal body (SP-400).
        ext=validsp && len(sp0)?max(0,-_bc_min(sp0,1)):0,
        body=_bc_rebase_path(body0,ext),h=hnom+ext,
        inside=_bc_rebase_path(inside0,ext),
        support_profile=_bc_feature_check([for(v=sp0) v+[0,ext]],body,"support_profile"),
        support_poly=len(support_profile)?_bc_back_feature(support_profile):[],
        integral_ring=is_undef(custom) && support && sd>n && sh>0,
        datum=len(support_profile)?(is_def(support_anchor_z)?support_anchor_z+ext:_bc_min(support_profile,1)):
              integral_ring?0:undef,
        reference=_bc_get(s,"thread_reference_d"), raw=is_def(reference),
        checked=is_undef(prof)?undef:_bc_profile(prof,false,raw),
        depth_from_prof=is_undef(prof)?undef:pitch*(_bc_max(checked,1)-_bc_min(checked,1)),
        root=_bc_get(s,"root_d",raw && is_def(checked)?reference+2*pitch*_bc_min(checked,1):n-.8*n/26.19),
        tod=_bc_get(s,"thread_od",is_undef(prof)?27.4:root+2*depth_from_prof))
    assert(_bc_positive(root) && root>id && _bc_positive(tod) && tod>root,
           "\nRequire id < root_d < thread_od.")
    assert(is_def(custom) || (root<=n && tod>n),
           "\nRequire root_d <= neck_od < thread_od for a dimensional neck.")
    let(depth=(tod-root)/2,
        nominal=is_undef(prof)?_bc_trapezoid(pitch,depth,flank):checked,
        plen=pitch*(_bc_max(nominal,0)-_bc_min(nominal,0)))
    assert(is_undef(prof) || abs(depth_from_prof-depth)<1e-7*max(1,depth),
           "\nThe profile depth must equal (thread_od-root_d)/2.")
    assert(!raw || (_bc_positive(reference) && is_def(prof)), "\nthread_reference_d needs a positive diameter and an explicit profile.")
    assert(!raw || abs(reference+2*pitch*_bc_min(nominal,1)-root)<1e-7,
           "\nThe reference diameter and profile must reproduce root_d.")
    let(turns=_bc_turns(s,((is_undef(custom)?hh:hnom)-pitch-lr)*.6167/pitch/starts),
        thread_d=raw?reference:root,
        taper=_bc_taper_plan(s,-2*depth,tod/2,root/2,turns),
        shape=_bc_taper_shape(s),
        extra=[max(0,taper[1][0]),max(0,taper[0][0])]*pitch*starts/360,
        offset=_bc_get(s,"thread_helix_offset"),
        gap=is_def(offset)?offset-pitch*_bc_max(nominal,0)-extra[0]:
                            _bc_get(s,"thread_top_gap",pitch/2+lr-pitch*_bc_max(nominal,0)),
        run=pitch*starts*turns,
        rawtop=h-gap, trim=_bc_get(s,"thread_top_trim"),
        ztop=is_undef(trim)?rawtop:min(rawtop,h-trim),
        zbot=rawtop-run-plen-extra[0]-extra[1],
        floor_z=is_undef(custom) && sd>n ? sh : 0,
        maxturns=(h-gap-floor_z-plen-extra[0]-extra[1])/(pitch*starts))
    assert(root/2>_bc_max(inside,0), "\nThread roots must remain outside the neck interior.")
    assert(is_undef(offset) || _bc_finite(offset), "\nthread_helix_offset must be finite.")
    assert(is_undef(trim) || (_bc_nonnegative(trim) && trim<h && ztop>zbot), "\nthread_top_trim must leave a nonempty thread below the neck top.")
    assert((raw && is_def(offset)) ? _bc_finite(gap) : _bc_nonnegative(gap), "\nthread_top_gap must be nonnegative.")
    assert(zbot>=floor_z-1e-7,
           str("\nThread is too long for the neck. Use turn_angle <= ",max(0,floor(maxturns*3600)/10),
               " (turns <= ",max(0,floor(maxturns*1000)/1000),"), or increase height or reduce thread_top_gap."))
    let(thread_inner=_bc_max(inside,0),thread_outer=_bc_thread_body_r(body,max(0,zbot),min(h,ztop)))
    assert(thread_outer>thread_inner, "\nThe body profile must leave material throughout the threaded region.")
    assert(tod/2>thread_outer, "\nThe thread crests must project beyond the body in the threaded region.")
    assert(thread_outer>root/2-min(.1,(root/2-thread_inner)/4),
           "\nThe body profile must overlap the thread roots throughout the threaded region.")
    assert(is_undef(datum) || (datum>=0 && datum<=h), "\nThe support-ring datum must lie within the neck height.")
    let(tamper=_bc_tamper(_bc_get(s,"tamper",false),n,h,id,ext),
        vents=_bc_get(s,"vents",[62,118,242,298]), vw=_bc_get(s,"vent_width",1.82*n/26.19))
    assert(vents==false || (is_list(vents) && len([for(v=vents) if(!_bc_finite(v)) 1])==0),
           "\nvents must be false or a list of finite angles.")
    assert(vents==false || len(vents)==0 || (_bc_positive(vw) && vw<root),
           "\nvent_width must be positive and less than root_d when vents are requested.")
    concat([
        ["neck_od",n],["id",id],["wall",(n-id)/2],["thread_od",tod],["root_d",root],
        ["pitch",pitch],["starts",starts],["turns",turns],["thread_phase",phase],["left_handed",hand],
        ["height",hh],["support_d",sd],["support_h",sh],["support_r",sr],
        ["base",0],["support",support],["lip_r",lr],["_taper",taper],["lead_in_shape",shape],["thread_top_gap",gap],
        ["profile",nominal],["vents",vents],["vent_width",vw],
        ["_kind","neck"],["_height",h],["_body",body],["_inside",inside],["_support_profile",support_profile],["_support_poly",support_poly],["_tamper",tamper],
        ["_support",datum],["_integral_ring",integral_ring],
        ["thread_reference_d",reference],["thread_helix_offset",offset],["thread_top_trim",trim],
        ["_thread_tip_d",tod],["_thread_root_d",root],
        ["_thread_d",thread_d],["_thread_profile",nominal],
        ["_thread_wall_inner",thread_inner],["_thread_wall_outer",thread_outer],
        ["_thread_z",h-gap-pitch*_bc_max(nominal,0)-extra[0]],
        ["_thread_bottom",zbot],["_thread_top",ztop],
        ["_bottom_od",2*body[0].x],["_bottom_id",2*inside[0].x],
        ["_extent_d",max(tod,2*_bc_max(body,0),len(tamper)?2*_bc_max(tamper,0):0,len(support_profile)?2*_bc_max(support_profile,0):0)],
        ["_facets_d",max(33,sd,2*_bc_max(body,0),len(support_profile)?2*_bc_max(support_profile,0):0)]
    ]);

function _bc_resolve_cap(a=[],spec=undef,named_height=undef) =
    let(s=_bc_common(a,spec,_bc_ckeys(),_bc_cap_groups()),
        wall=_bc_get(s,"wall",2), top=_bc_get(s,"top_wall",wall), h=_bc_get(s,"height"),
        pitch=_bc_get(s,"pitch",2.7), starts=_bc_get(s,"starts",1),
        td=_bc_get(s,"thread_depth"), nd=_bc_get(s,"neck_od"), od=_bc_get(s,"thread_od"),
        prof=_bc_get(s,"profile"), flank=_bc_get(s,"flank_angle",15),
        hand=_bc_get(s,"left_handed",false), phase=_bc_get(s,"thread_phase",0),
        texture=_bc_get(s,"texture","none"), clearance=_bc_get(s,"clearance",.2)+get_slop())
    assert(_bc_positive(wall), "\nwall must be a positive finite number.")
    assert(_bc_nonnegative(top), "\ntop_wall must be a nonnegative finite number.")
    assert(_bc_positive(h), "\nheight must be supplied as a positive interior height, directly or in spec.")
    assert(_bc_positive(pitch), "\npitch must be positive.")
    assert(is_num(starts) && starts>=1 && floor(starts)==starts, "\nstarts must be a positive integer.")
    assert(is_bool(hand) && _bc_finite(phase), "\nleft_handed must be boolean and thread_phase must be finite.")
    assert(in_list(texture,["none","knurled","sharp_knurled","ribbed","sharp_ribbed","hex_faces"]), "\nUnknown cap texture.")
    assert(num_defined([td,nd,od])==2, "\nMust define exactly two of thread_od, neck_od and thread_depth.")
    assert((is_undef(td) || _bc_positive(td)) && (is_undef(nd) || _bc_positive(nd)) && (is_undef(od) || _bc_positive(od)),
           "\nThread diameters and thread_depth must be positive.")
    let(depth=is_undef(td)?(od-nd)/2:td, nod=is_undef(nd)?od-2*depth:nd, tod=is_undef(od)?nd+2*depth:od)
    assert(_bc_positive(depth) && _bc_positive(nod), "\nThe thread depth must leave positive neck_od, smaller than thread_od.")
    assert(_bc_finite(clearance), "\nclearance + $slop must be finite.")
    assert(!_bc_has(s,"mate_id") || _bc_positive(_bc_get(s,"mate_id")), "\nmate_id must be a positive diameter.")
    let(id=tod+2*clearance, total=h+top,
        reference=_bc_get(s,"thread_reference_d"), raw=is_def(reference),
        nominal=is_undef(prof)?_bc_trapezoid(pitch,depth,flank,true):_bc_profile(prof,true,raw))
    assert(_bc_positive(id) && id>2*depth, "\nThe cap cavity must be wider than twice the thread depth.")
    assert(abs(pitch*(_bc_max(nominal,1)-_bc_min(nominal,1))-depth)<1e-7*max(1,depth),
           "\nThe profile depth must match thread_depth.")
    let(turns=_bc_turns(s,(h-pitch)/pitch/starts),
        // Keep the generic trapezoid's small tip allowance without changing either flank.
        tip_allow=is_undef(prof)?min(.01,depth/4,wall/4):0,
        thread_d=raw?reference+id-tod:id-2*depth+2*tip_allow,
        tip_profile=_bc_cap_tip(nominal,tip_allow/pitch),
        actual=[for(p=tip_profile) [p.x,p.y-tip_allow/pitch]],
        thread_root=raw?thread_d/2+pitch*_bc_max(nominal,1):id/2,
        thread_tip=thread_d/2+pitch*_bc_min(actual,1),
        // Retain the short automatic cap taper, expressed on the root circumference.
        taper=_bc_taper_plan(s,-depth*thread_root/thread_tip,thread_tip,thread_root,turns,true),
        shape=_bc_taper_shape(s),
        extra=[max(0,taper[0][0]),max(0,taper[1][0])]*pitch*starts/360,
        offset=_bc_get(s,"thread_helix_offset"),
        gap=is_def(offset)?offset+pitch*_bc_min(nominal,0)-extra[0]:
                            _bc_get(s,"thread_top_gap",pitch/2+pitch*_bc_min(nominal,0)),
        run=pitch*starts*turns,
        span=pitch*(_bc_max(nominal,0)-_bc_min(nominal,0)),
        required_height=gap+run+span+extra[0]+extra[1],
        // Imported SP helices retain the legacy nominal-height convention.
        named_min=raw && is_def(offset) && is_def(named_height) ?
            min(named_height,required_height) : required_height,
        maxturns=(h-gap-span-extra[0]-extra[1])/(pitch*starts))
    assert(!raw || (_bc_positive(reference) && is_def(prof)), "\nthread_reference_d needs a positive diameter and an explicit profile.")
    assert(is_undef(offset) || _bc_finite(offset), "\nthread_helix_offset must be finite.")
    assert(!raw || (_bc_positive(thread_d) && thread_root>id/2-min(.1,wall/4) && thread_root<id/2+wall &&
                   thread_d/2+pitch*_bc_min(nominal,1)>0),
           "\nThe reference diameter and profile must leave a positive thread tip radius and room for backing within the cap wall.")
    assert(is_undef(named_height) || h>=named_min-1e-7,
           str("\nheight is too small. Minimum interior height is ",ceil(1000*named_min)/1000," mm."))
    assert(!raw || (gap<h && required_height>0),
           "\nThe positioned thread must overlap the cap wall height.")
    assert((raw && is_def(offset)) ? _bc_finite(gap) : _bc_nonnegative(gap), "\nthread_top_gap must be nonnegative.")
    assert((raw && is_def(offset)) || required_height<=h+1e-7,
           str("\nThread is too long for the cap. Use turn_angle <= ",max(0,floor(maxturns*3600)/10),
               " (turns <= ",max(0,floor(maxturns*1000)/1000),"), or increase height or reduce thread_top_gap."))
    [
        ["wall",wall],["top_wall",top],["height",h],["id",id],["thread_od",tod],["neck_od",nod],["thread_depth",depth],
        ["clearance",clearance],["pitch",pitch],["starts",starts],["turns",turns],["profile",nominal],
        ["thread_phase",phase],["left_handed",hand],["_taper",taper],["lead_in_shape",shape],["thread_top_gap",gap],["texture",texture],
        ["mate_id",_bc_get(s,"mate_id")],["_kind","cap"],["_height",total],["_extent_d",id+2*wall],["_bottom_od",id+2*wall],
        ["thread_reference_d",reference],["thread_helix_offset",offset],
        ["_thread_tip_d",raw?thread_d+2*pitch*_bc_min(nominal,1):thread_d],
        ["_thread_root_d",raw?thread_d+2*pitch*_bc_max(nominal,1):id],
        ["_thread_d",thread_d],["_thread_profile",actual],
        ["_thread_wall_inner",id/2],["_thread_wall_outer",id/2+wall],
        ["_thread_z",top+gap-pitch*_bc_min(nominal,0)+extra[0]],
        ["_thread_bottom",top+gap],["_thread_top",top+gap+run+span+extra[0]+extra[1]],
        ["_facets_d",max(33,id+2*wall)]
    ];

module _bc_neck(r,anchor,spin,orient) {
    h=_bc_get(r,"_height");
    body=_bc_get(r,"_body");
    tamper=_bc_get(r,"_tamper");
    support=_bc_get(r,"_support");
    aa=default(anchor,BOTTOM);
    anchors=concat([
        named_anchor("thread-top",[0,0,_bc_get(r,"_thread_top")-h/2]),
        named_anchor("thread-bottom",[0,0,_bc_get(r,"_thread_bottom")-h/2])],
        is_undef(support)?[]:[named_anchor("support-ring",[0,0,support-h/2])],
        len(tamper)?[named_anchor("tamper-top",[0,0,_bc_max(tamper,1)-h/2]),
                    named_anchor("tamper-bottom",[0,0,_bc_min(tamper,1)-h/2])]:[]);
    $fn=_bc_thread_fn(r);
    attachable(aa,default(spin,0),default(orient,UP),d=_bc_get(r,"neck_od"),l=h,anchors=anchors) {
        down(h/2) union() {
            // Union the coaxial sections before revolving: fewer coincident 3D faces.
            rotate_extrude(angle=360,convexity=10) union() {
                polygon(concat(body,_bc_reverse(_bc_get(r,"_inside"))));
                if(len(_bc_get(r,"_support_poly"))) polygon(_bc_get(r,"_support_poly"));
                if(len(tamper)) polygon(tamper);
            }
            difference() {
                _bc_thread_trim(r) _bc_thread_solid(r);
                if(_bc_get(r,"vents")!=false)
                    for(v=_bc_get(r,"vents"))
                        zrot(v) _bc_vent_cutter(r);
            }
        }
        children();
    }
}
module _bc_cap(r,anchor,spin,orient) {
    h=_bc_get(r,"_height");
    top=_bc_get(r,"top_wall");
    $fn=_bc_thread_fn(r);
    attachable(default(anchor,BOTTOM),default(spin,0),default(orient,UP),d=_bc_get(r,"_extent_d"),l=h,
               anchors=[named_anchor("inside-top",[0,0,top-h/2]),
                        named_anchor("thread-top",[0,0,_bc_get(r,"_thread_bottom")-h/2]),
                        named_anchor("thread-bottom",[0,0,_bc_get(r,"_thread_top")-h/2])]) {
        down(h/2) union() {
            difference() {
                _tex_cyl(_bc_get(r,"_extent_d"),h,_bc_get(r,"texture"),BOTTOM,"generic_bottle_cap");
                // Extend the cavity through both ends when the closed end is omitted.
                up(top==0 ? -.01 : top)
                    cyl(d=_bc_get(r,"id"),h=top==0 ? h+.02 : h,anchor=BOTTOM);
            }
            _bc_thread_solid(r,true);
        }
        children();
    }
}

// Adapters share the constructors' resolution rules. Legacy scalar cap dimensions
// replace one member of a resolved pair, rather than introduce a third dimension.
// Analytic geometry used by the standards-based specifications.
// All drawing construction points are in millimetres, before numerical overlap.
function _bc_sort(v) = len(v)<=1 ? v :
    let(p=v[floor(len(v)/2)]) concat(_bc_sort([for(x=v) if(x<p) x]),
        [for(x=v) if(x==p) x],_bc_sort([for(x=v) if(x>p) x]));
function _bc_unique(v) = let(s=_bc_sort(v))
    [for(i=[0:1:len(s)-1]) if(i==0 || abs(s[i]-s[i-1])>1e-9) s[i]];
function _bc_clamp(x,a,b) = min(b,max(a,x));
function _bc_cross2(a,b) = a.x*b.y-a.y*b.x;
function _bc_fillet_data(a,b,c,r) = r==0 ? [b,b,b,0,0] :
    let(u=(a-b)/norm(a-b),v=(c-b)/norm(c-b), co=_bc_clamp(u*v,-1,1),
        angle=acos(co), dist=r/tan(angle/2),
        centre=b+(u+v)/norm(u+v)*r/sin(angle/2),
        p=b+dist*u,q=b+dist*v, turn=sign(_bc_cross2(-u,v))*(180-angle))
    [p,q,centre,atan2(p.y-centre.y,p.x-centre.x),turn];
function _bc_curve_arc(c,r,a,da) =
    let(n=max(2,ceil(abs(da)/max(2,min(10,360/segs(max(r,.01)))))),
        ts=_bc_unique(concat([for(i=[0:n]) i/n],
            [for(k=[-8:8]) let(t=(90*k-a)/da) if(t>0 && t<1) t])))
    [for(t=ts) c+r*[cos(a+t*da),sin(a+t*da)]];
function _bc_fillet_corner(a,b,c,r) = r<=0 ? [b] :
    let(f=_bc_fillet_data(a,b,c,r)) _bc_curve_arc(f[2],r,f[3],f[4]);
function _bc_round_path(p,radii,trim=false) =
    assert(len(p)==len(radii), "\nProfile points and rounding radii must have the same length.")
    let(f=[for(i=[0:len(p)-1]) i==0 || i==len(p)-1 || radii[i]==0 ? [p[i],p[i]] :
                _bc_fillet_data(p[i-1],p[i],p[i+1],radii[i])],
        bad=[for(i=[0:len(p)-2]) if(norm(f[i][1]-p[i])+norm(f[i+1][0]-p[i+1])>norm(p[i+1]-p[i])+1e-6) i])
    assert(len(bad)==0,str("\nRounding radii overlap along profile edge(s): ",bad))
    _bc_dedup([for(i=[(trim?1:0):1:(trim?len(p)-2:len(p)-1)]) each
        i==0 || i==len(p)-1 ? [p[i]] : _bc_fillet_corner(p[i-1],p[i],p[i+1],radii[i])]);

// External axial section. The virtual upper root intersection is z=0.
// The single-radius nose is constructed to reach depth exactly, not rounded inward from it.
function _bc_standard_thread(depth,upper,lower,root_upper,root_lower,
                             tip_width=undef,tip_upper=undef,tip_lower=undef,tip_radius=undef) =
    is_def(tip_radius) ?
        let(R=tip_radius, cx=depth-R,
            cz=-(cx*tan(upper)+R/cos(upper)),
            W=cx*(tan(upper)+tan(lower))+R*(1/cos(upper)+1/cos(lower)),
            apex=W/(tan(upper)+tan(lower)))
        _bc_round_path([[0,-W-10],[0,-W],[apex,-apex*tan(upper)],[0,0],[0,10]],
                       [0,root_lower,R,root_upper,0],true)
    : let(W=tip_width+depth*(tan(upper)+tan(lower)))
        _bc_round_path([[0,-W-10],[0,-W],[depth,-depth*tan(upper)-tip_width],
                       [depth,-depth*tan(upper)],[0,0],[0,10]],
                       [0,root_lower,tip_lower,tip_upper,root_upper,0],true);

// Nominal dimensional helpers are also used when preparing standard specifications.
function _bc_end_angles(root,tip,radii,internal=false) =
    [for(R=radii) _ss_circle_angle(tip,root,R,internal)];
function _bc_end_radii(x) = is_num(x) ? [x,x] : x;

// Prepare the original flanks once, in clockwise contour order. A pointed
// crest belongs to both flanks so they can separate at a radial cutoff.
// Only the two root endpoints are extended into the buried backing strip.
function _bc_thread_flanks(p,root,overlap,internal) =
    let(q=(p[0].y>p[len(p)-1].y)!=internal ? p : _bc_reverse(p),
        crest=internal?_bc_min(q,0):_bc_max(q,0),
        tips=[for(i=[0:len(q)-1]) if(q[i].x==crest) i],
        first=tips[0], second=len(tips)==1?first:first+1,
        back=root+(internal?overlap:-overlap))
    [concat([[back,q[0].y]],[for(i=[0:first]) q[i]]),
     concat([for(i=[second:len(q)-1]) q[i]],[[back,q[len(q)-1].y]])];

// Each monotone flank has at most one crossing. Calculate that intersection
// once, then reuse it for every removed vertex, retaining fixed correspondence.
function _bc_project_flank(flank,limit,internal) =
    let(outside=[for(q=flank) internal?q.x<limit:q.x>limit],
        crossings=[for(i=[0:len(flank)-2]) if(outside[i]!=outside[i+1]) i])
    len(crossings)==0 ? flank :
    let(i=crossings[0], a=flank[i], b=flank[i+1],
        cut=[limit,a.y+(b.y-a.y)*(limit-a.x)/(b.x-a.x)])
    [for(j=[0:len(flank)-1]) outside[j]?cut:flank[j]];


// Only the hidden roots are clipped after recession; exposed flank slopes are unchanged.
function _bc_taper_section(flanks,back,tip,center,limit,internal,shape) =
    let(full=concat(flanks[0],flanks[1]),k=_ss_taper_coeff(shape,back,tip,center,limit))
    shape=="scaling" ? [for(q=full) [k[0]*q.x+k[2],k[1]*q.y+k[3]]] :
    concat(_bc_project_flank([for(q=flanks[0]) q+[k[2],0]],back,!internal),
           _bc_project_flank([for(q=flanks[1]) q+[k[2],0]],back,!internal));
function _bc_taper_limit(tip,root,end,taper,extra,a,internal) =
    a<=abs(taper[0]) ? _ss_circle_limit(tip,taper[1],a,internal) :
    lerp(root,end,min(1,(a-abs(taper[0]))/extra));
function _bc_taper_thread_vnf(r,internal=false,start=0) =
    let(P=_bc_get(r,"pitch"),starts=_bc_get(r,"starts"),L=P*starts,A=360*_bc_get(r,"turns"),
        root=_bc_get(r,"_thread_root_d")/2,ref=_bc_get(r,"_thread_d")/2,
        p=[for(q=_bc_get(r,"_thread_profile")) [ref+P*q.y,P*q.x]],
        tip=internal?_bc_min(p,0):_bc_max(p,0),
        steps=[for(i=[0:len(p)-2]) if(abs(p[i+1].x-p[i].x)>1e-8) sign(p[i+1].x-p[i].x)],
        changes=len([for(i=[1:len(steps)-1]) if(steps[i]!=steps[i-1]) 1]))
    assert(changes==1,"\nCircular thread ends require a profile with one radial crest.")
    let(plan=_bc_round_plan(r),n=plan[0],back=root+(internal?plan[1]:-plan[1]),c=cos(180/n),
        inner=_bc_get(r,"_thread_wall_inner"),outer=_bc_get(r,"_thread_wall_outer"),
        margin=min(.005,(outer-inner)/100),
        hidden=internal?max(root,inner)/c+margin/2:min(root,outer)*c-margin/2,
        end=(back+hidden)/2,flanks=_bc_thread_flanks(p,root,plan[1],internal),
        full=concat(flanks[0],flanks[1]),center=_ss_crest_center(p,internal),
        shape=_bc_get(r,"lead_in_shape"),tapers=_bc_get(r,"_taper"),
        // After the nominal wall crossing only buried material remains. A short
        // hidden continuation need not stay on a circle that may end at tangency.
        extra=[for(t=tapers) t[0]==0?0:min(1.5,abs(t[0])/10)],
        angles=[for(i=[0:1]) abs(tapers[i][0])+extra[i]],
        lo=max(0,-tapers[0][0]),hi=A-max(0,-tapers[1][0]),D=hi-lo,
        hand=_bc_get(r,"left_handed")?-1:1,
        phase=_bc_get(r,"thread_phase")+360*start/starts+hand*lo,
        mapper=function(profile,z,ref_r)
            let(t=360*z/L,
                limit=t<0?_bc_taper_limit(tip,root,end,tapers[0],extra[0],-t,internal):
                      t>D?_bc_taper_limit(tip,root,end,tapers[1],extra[1],t-D,internal):tip,
                points=t>=0 && t<=D?full:
                    _bc_taper_section(flanks,back,tip,center,min(max(limit,min(end,tip)),max(end,tip)),internal,shape))
            [for(q=points) [q.x-ref_r,q.y]],
        v=spiral_sweep([for(q=full) [q.x-root,q.y]],h=L*D/360,r=root,
            turns=hand*D/360,phase=phase,lead_in_ang1=angles[0],lead_in_ang2=angles[1],
            lead_in_sample=max(1,(360/n)/1.5),profile_map=mapper,anchor=CENTER,$fn=n),
        zbase=_bc_get(r,"_thread_z")-(internal?0:L*A/360)+L*lo/360)
    up(zbase+L*D/720,p=v);
module _bc_taper_thread(r,internal=false) {
    starts=_bc_get(r,"starts");
    if(_bc_round_plan(r)[0]%starts==0) {
        v=_bc_taper_thread_vnf(r,internal);
        for(i=[0:starts-1]) zrot(i*360/starts) vnf_polyhedron(v,convexity=12);
    } else for(i=[0:starts-1])
        vnf_polyhedron(_bc_taper_thread_vnf(r,internal,i),convexity=12);
}

// Nominal drawing data, transcribed from the cited pages; not commercial cap dimensions.
function _bc_standard_types() = ["gme30.25","gme30.29","gme30.31","gme30.36","gme30.39","gme30.40","gme30.43","gme30.44","en16592","en16594"];
function _bc_standard_dimensions(type) =
    assert(is_string(type) && in_list(type,_bc_standard_types()),
        str("\nUnknown bottle threading type. Supported types: ",_bc_standard_types()))
    type=="gme30.25" ? [
        ["base_h",3.5],
        ["inside_draft",0],
        ["parting_height",0.6],
        ["lip_r",0.5],
        ["inner_lip_r",0.3],
        ["starts",3],
        ["full_angle",180],
        ["lead_in_radius",7.5],
        ["upper_flank",40],
        ["lower_flank",15],
        ["root_radius_upper",0.2],
        ["root_radius_lower",0.2],
        ["tip_radius",undef],
        ["vents",false],
        ["vent_width",2],
        ["source_page",4],
        ["thread_od",38],
        ["root_d",36],
        ["id",33.4],
        ["x_height",16.5],
        ["support_d",42],
        ["dus",36],
        ["upper_ring_d",36],
        ["lower_ring_d",36],
        ["pitch",3],
        ["thread_start",1.9],
        ["tip_width",0.45],
        ["tip_upper",0.2],
        ["tip_lower",0.2],
        ["A",38.5],
        ["B",36.8],
        ["J",8.8],
        ["D",10.8],
        ["bead_style","3025"],
        ["bead_root_upper",0.4],
        ["bead_tip_upper",0.2],
        ["bead_tip_lower",0.2],
        ["bead_root_lower",0.2],
        ["support_style","straight"],
        ["support_top_at_outer",15.5],
        ["support_angle",10],
        ["support_root_upper",1],
        ["support_tip_upper",0.3],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.4],
        ["source","Cetie_GME3025_032026_RIII_EN_p.pdf"],
        ["revision","March 2026, Revision III"]
    ] :
    type=="gme30.29" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.6],
        ["lip_r",0.3],
        ["inner_lip_r",0.3],
        ["starts",2],
        ["full_angle",180],
        ["lead_in_radius",8.5],
        ["upper_flank",45],
        ["lower_flank",10],
        ["root_radius_upper",0.76],
        ["root_radius_lower",0.25],
        ["tip_radius",undef],
        ["vents",[45,135,225,315]],
        ["vent_width",1.82],
        ["source_page",4],
        ["thread_od",37.1],
        ["root_d",34.8],
        ["id",32.4],
        ["x_height",17.55],
        ["support_d",42.5],
        ["dus",36.5],
        ["upper_ring_d",34.77],
        ["lower_ring_d",34.8],
        ["pitch",3.63],
        ["thread_start",1.4],
        ["tip_width",0.7872239721852656],
        ["tip_upper",0.76],
        ["tip_lower",0.25],
        ["A",37.65],
        ["B",35.75],
        ["J",9.34],
        ["D",11.4],
        ["bead_style","simple"],
        ["bead_angle",40],
        ["bead_bottom_angle",0],
        ["bead_root_upper",0.63],
        ["bead_tip_upper",0.63],
        ["bead_tip_lower",0.13],
        ["bead_root_lower",0.2],
        ["support_style","straight"],
        ["support_gauge_height",15.92],
        ["support_angle",10],
        ["support_root_upper",1],
        ["support_tip_upper",0.4],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.5],
        ["source","Cetie_GME3029_032026_RV_EN_p.pdf"],
        ["revision","March 2026, Revision V"]
    ] :
    type=="gme30.31" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.7],
        ["lip_r",0.38],
        ["inner_lip_r",0.3],
        ["starts",2],
        ["full_angle",180],
        ["lead_in_radius",9.5],
        ["upper_flank",30],
        ["lower_flank",10],
        ["root_radius_upper",0.6],
        ["root_radius_lower",0.6],
        ["tip_radius",undef],
        ["vents",[45,135,225,315]],
        ["vent_width",2],
        ["source_page",4],
        ["thread_od",31.8],
        ["root_d",29.3],
        ["id",26.5],
        ["x_height",15.85],
        ["support_d",35.5],
        ["dus",29.5],
        ["upper_ring_d",29.47],
        ["lower_ring_d",29.5],
        ["step_start",0.88],
        ["step_radii",[0.2,0.1]],
        ["pitch",2.7],
        ["thread_start",1.4],
        ["tip_width",0.64],
        ["tip_upper",0.6],
        ["tip_lower",0.25],
        ["A",32.7],
        ["B",30.4],
        ["B2",29.5],
        ["recess_start",11.9],
        ["recess_end",12.35],
        ["J",8.32],
        ["D",10.4],
        ["bead_style","simple"],
        ["bead_angle",40],
        ["bead_bottom_angle",2],
        ["bead_root_upper",0.64],
        ["bead_tip_upper",0.64],
        ["bead_tip_lower",0.2],
        ["bead_root_lower",0.3],
        ["support_style","straight"],
        ["support_gauge_height",14.2],
        ["support_angle",15],
        ["support_root_upper",1.5],
        ["support_tip_upper",0.72],
        ["support_tip_lower",0.72],
        ["support_root_lower",1],
        ["source","Cetie_GME3031_032026_RIII_EN_p.pdf"],
        ["revision","March 2026, Revision III"]
    ] :
    type=="gme30.36" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.7],
        ["lip_r",0.38],
        ["inner_lip_r",0.3],
        ["starts",2],
        ["full_angle",180],
        ["lead_in_radius",9],
        ["upper_flank",30],
        ["lower_flank",10],
        ["root_radius_upper",0.6],
        ["root_radius_lower",0.6],
        ["tip_radius",undef],
        ["vents",[30,90,150,210,270,330]],
        ["vent_width",2],
        ["source_page",4],
        ["thread_od",31.8],
        ["root_d",29.5],
        ["id",27],
        ["x_height",14.9],
        ["support_d",34.7],
        ["dus",29.5],
        ["upper_ring_d",29.57],
        ["lower_ring_d",29.6],
        ["step_start",0.83],
        ["step_radii",[0.2,0.1]],
        ["pitch",2.7],
        ["thread_start",1.4],
        ["tip_width",0.64],
        ["tip_upper",0.6],
        ["tip_lower",0.25],
        ["A",32.7],
        ["B",30.4],
        ["B2",29.5],
        ["recess_start",11.9],
        ["recess_end",12.35],
        ["J",8.46],
        ["D",10.4],
        ["bead_style","simple"],
        ["bead_angle",40],
        ["bead_bottom_angle",2],
        ["bead_root_upper",0.64],
        ["bead_tip_upper",0.64],
        ["bead_tip_lower",0.2],
        ["bead_root_lower",0.3],
        ["support_style","straight"],
        ["support_gauge_height",13.7],
        ["support_angle",10],
        ["support_root_upper",1],
        ["support_tip_upper",0.2],
        ["support_tip_lower",0.5],
        ["support_root_lower",1],
        ["source","Cetie_GME3036_032026_RIII_EN_p.pdf"],
        ["revision","March 2026, Revision III"]
    ] :
    type=="gme30.39" ? [
        ["base_h",3.5],["inside_draft",8/60],["parting_height",.40],
        ["lip_r",.15],["inner_lip_r",.25],
        ["starts",3],["full_angle",180],["lead_in_radius",6],
        ["upper_flank",20],["lower_flank",5],
        ["root_radius_upper",.40],["root_radius_lower",.40],["tip_radius",.25],
        ["vents",false],["vent_width",2],
        ["thread_od",24.90],["root_d",23.40],["id",21.83],
        ["x_height",9.50],["support_d",26.60],["dus",23.50],
        ["upper_ring_d",23.40],["lower_ring_d",23.40],
        ["pitch",1.73],["thread_start",1.61-(24.9/2-.35-23.4/2)*tan(20)],
        ["A",25.58],["B",23.50],["J",5.73],["D",6.50],
        ["bead_style","simple"],["bead_angle",10],["bead_bottom_angle",0],
        ["bead_root_upper",.65],["bead_tip_upper",.20],
        ["bead_tip_lower",.13],["bead_root_lower",.20],
        ["support_style","straight"],["support_gauge_height",8.73],
        ["support_gauge_d",26.60-2*.75],["support_angle",10],
        ["support_root_upper",.50],["support_tip_upper",.25],
        ["support_tip_lower",.25],["support_root_lower",.50],
        ["source","Cetie_GME3039_032026_RII_EN_p.pdf"],
        ["source_page",4],["revision","March 2026, Revision II"]
    ] :
    type=="gme30.40" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.8],
        ["lip_r",0.3],
        ["inner_lip_r",0.3],
        ["starts",1],
        ["full_angle",678],
        ["lead_in_radius",6.5],
        ["upper_flank",32.5],
        ["lower_flank",5],
        ["root_radius_upper",0.4],
        ["root_radius_lower",0.4],
        ["tip_radius",0.25],
        ["vents",[30,90,150,210,270,330]],
        ["vent_width",2],
        ["source_page",4],
        ["thread_od",26.44],
        ["root_d",24.2],
        ["id",21.74],
        ["x_height",15.06],
        ["support_d",33],
        ["dus",25.5],
        ["upper_ring_d",24.2],
        ["lower_ring_d",24.2],
        ["pitch",2.3],
        ["thread_start",1.5],
        ["A",27],
        ["B",24.2],
        ["J",9.65],
        ["D",10.59],
        ["bead_style","shelf"],
        ["bead_mid_d",25.8],
        ["bead_first_angle",8],
        ["bead_angle",40],
        ["bead_bottom_angle",2],
        ["bead_root_upper",0.2],
        ["bead_mid_r",0.3],
        ["bead_tip_upper",0.3],
        ["bead_tip_lower",0.15],
        ["bead_root_lower",0.4],
        ["support_style","straight"],
        ["support_gauge_height",13.7],
        ["support_angle",11.633333333333333],
        ["support_root_upper",1],
        ["support_tip_upper",0.3],
        ["support_tip_lower",0.3],
        ["support_root_lower",1],
        ["source","Cetie_GME3040_032026_RII_EN_p.pdf"],
        ["revision","March 2026, Revision II"]
    ] :
    type=="gme30.43" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",1],
        ["lip_r",0.65],
        ["inner_lip_r",0.25],
        ["starts",3],
        ["full_angle",148],
        ["lead_in_radius",9.53],
        ["upper_flank",45],
        ["lower_flank",10],
        ["root_radius_upper",0.8],
        ["root_radius_lower",0.5],
        ["tip_radius",undef],
        ["vents",false],
        ["vent_width",2],
        ["source_page",3],
        ["thread_od",47.25],
        ["root_d",44.8],
        ["id",41.1],
        ["x_height",19.5],
        ["support_d",51.6],
        ["dus",45.5],
        ["upper_ring_d",44.8],
        ["lower_ring_d",44.8],
        ["pitch",3.4],
        ["thread_start",2.45],
        ["tip_width",0.94],
        ["tip_upper",0.8],
        ["tip_lower",0.5],
        ["A",48.2],
        ["B",45.45],
        ["J",10.64],
        ["D",13.1],
        ["bead_style","simple"],
        ["bead_angle",53],
        ["bead_bottom_angle",0],
        ["bead_root_upper",0.15],
        ["bead_tip_upper",0.15],
        ["bead_tip_lower",0.15],
        ["bead_root_lower",0.75],
        ["support_style","elbow"],
        ["support_gauge_height",17.3],
        ["support_angle",10],
        ["support_outer_angle",35.3],
        ["support_mid_radius",0.4],
        ["support_root_upper",0.75],
        ["support_tip_upper",0.4],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.65],
        ["source","Cetie_GME3043_032026_RI_EN_p.pdf"],
        ["revision","March 2026, Revision I"]
    ] :
    type=="gme30.44" ? [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.3],
        ["lip_r",0.3],
        ["inner_lip_r",0.5],
        ["starts",3],
        ["full_angle",180],
        ["lead_in_radius",6.25],
        ["upper_flank",20],
        ["lower_flank",5],
        ["root_radius_upper",0.4],
        ["root_radius_lower",0.4],
        ["tip_radius",0.25],
        ["vents",false],
        ["vent_width",2],
        ["source_page",4],
        ["thread_od",29.4],
        ["root_d",27.1],
        ["id",25.1],
        ["x_height",12.6],
        ["support_d",32.5],
        ["dus",27.5],
        ["upper_ring_d",27.37],
        ["lower_ring_d",27.4],
        ["step_start",0.58],
        ["step_radii",[0.2,0.2]],
        ["pitch",2.1666666666666665],
        ["thread_start",1.04],
        ["A",30.5],
        ["B",27.1],
        ["J",7.25],
        ["D",8.2],
        ["bead_style","shelf"],
        ["bead_mid_d",29.6],
        ["bead_first_angle",8],
        ["bead_angle",40],
        ["bead_bottom_angle",0],
        ["bead_root_upper",0.5],
        ["bead_mid_r",0.2],
        ["bead_tip_upper",0.2],
        ["bead_tip_lower",0.13],
        ["bead_root_lower",0.75],
        ["support_style","straight"],
        ["support_gauge_height",11.54],
        ["support_angle",8.85],
        ["support_root_upper",0.7],
        ["support_tip_upper",0.4],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.7],
        ["source","Cetie_GME3044_032026_RI_EN_p.pdf"],
        ["revision","March 2026, Revision I"]
    ] :
    type=="en16592" ? [
        ["base_h",3.5],
        ["inside_draft",0],
        ["parting_height",0.3],
        ["lip_r",0.3],
        ["inner_lip_r",0.5],
        ["starts",3],
        ["full_angle",180],
        ["lead_in_radius",6.25],
        ["upper_flank",20],
        ["lower_flank",5],
        ["root_radius_upper",0.5],
        ["root_radius_lower",0.4],
        ["tip_radius",0.25],
        ["vents",false],
        ["vent_width",2],
        ["source_page",9],
        ["thread_od",29.4],
        ["root_d",27.6],
        ["id",25.1],
        ["x_height",12.6],
        ["support_d",32.5],
        ["dus",28],
        ["upper_ring_d",27.37],
        ["lower_ring_d",27.4],
        ["step_slope_end",0.96],
        ["pitch",2.1666666666666665],
        ["thread_start",1.04],
        ["A",30.5],
        ["B",27.7],
        ["J",7.28],
        ["D",8.2],
        ["bead_style","shelf"],
        ["bead_mid_d",29.6],
        ["bead_first_angle",8],
        ["bead_angle",40],
        ["bead_bottom_angle",0],
        ["bead_root_upper",0.2],
        ["bead_mid_r",0.2],
        ["bead_tip_upper",0.2],
        ["bead_tip_lower",0.1],
        ["bead_root_lower",0.4],
        ["support_style","straight"],
        ["support_gauge_height",11.34],
        ["support_angle",9],
        ["support_root_upper",1],
        ["support_tip_upper",0.4],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.5],
        ["source","SIST EN 16592:2023, EN 16592:2022"],
        ["revision","EN 16592:2022"]
    ] :
    [
        ["base_h",3.5],
        ["inside_draft",0.13333333333333333],
        ["parting_height",0.3],
        ["lip_r",0.2],
        ["inner_lip_r",0.3],
        ["starts",3],
        ["full_angle",180],
        ["lead_in_radius",6.25],
        ["upper_flank",20],
        ["lower_flank",5],
        ["root_radius_upper",0.4],
        ["root_radius_lower",0.4],
        ["tip_radius",0.25],
        ["vents",false],
        ["vent_width",2],
        ["source_page",8],
        ["thread_od",25.84],
        ["root_d",24.24],
        ["id",21.74],
        ["x_height",12],
        ["support_d",29.25],
        ["dus",24.25],
        ["upper_ring_d",24.21],
        ["lower_ring_d",24.24],
        ["pitch",2.1666666666666665],
        ["thread_start",1.08],
        ["A",26.39],
        ["B",24.24],
        ["J",6.43],
        ["D",7.4],
        ["bead_style","shelf"],
        ["bead_mid_d",25.2],
        ["bead_first_angle",8],
        ["bead_angle",40],
        ["bead_bottom_angle",0],
        ["bead_root_upper",0.2],
        ["bead_mid_r",0.2],
        ["bead_tip_upper",0.2],
        ["bead_tip_lower",0.15],
        ["bead_root_lower",0.5],
        ["support_style","straight"],
        ["support_gauge_height",10.83],
        ["support_angle",18.083333333333332],
        ["support_root_upper",0.8],
        ["support_tip_upper",0.4],
        ["support_tip_lower",0.4],
        ["support_root_lower",0.5],
        ["source","SIST EN 16594:2015, EN 16594:2014"],
        ["revision","EN 16594:2014"]
    ];

// Data-derived profiles use [radius, depth below the top] while they are built.
function _bc_d(s,k,d=undef) = _bc_get(s,k,d);
function _bc_from_top(path,H) = _bc_reverse([for(p=path) [p.x,H-p.y]]);
function _bc_standard_thread_path(s) =
    let(p=_bc_standard_thread(
    (_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,
    _bc_d(s,"upper_flank"),_bc_d(s,"lower_flank"),
    _bc_d(s,"root_radius_upper"),_bc_d(s,"root_radius_lower"),
    _bc_d(s,"tip_width"),_bc_d(s,"tip_upper"),_bc_d(s,"tip_lower"),_bc_d(s,"tip_radius")))
    [for(i=[0:len(p)-1]) [i==0 || i==len(p)-1 ? 0 : p[i].x,p[i].y]];

// A tangent pair of circular arcs makes the small F/G-to-E step below the lip.
function _bc_step(r1,r2,z,radii) =
    let(a=radii[0],b=radii[1],dx=abs(r2-r1),sg=sign(r2-r1),theta=acos(1-dx/(a+b)),dz=(a+b)*sin(theta),
        p=concat(_bc_curve_arc([a,z],a,180,-theta),
                 _bc_curve_arc([dx-b,z+dz],b,-theta,theta)))
    [for(v=_bc_dedup(p)) [r1+sg*v.x,v.y]];
function _bc_standard_lip(s) =
    let(f=_bc_d(s,"upper_ring_d")/2,g=_bc_d(s,"lower_ring_d")/2,e=_bc_d(s,"root_d")/2,
        pl=_bc_d(s,"parting_height"),R=_bc_d(s,"lip_r"),step=_bc_d(s,"step_start"),
        lip=_bc_curve_arc([f-R,R],R,-90,90),
        transition=is_def(step)?concat([[g,step]],_bc_step(g,e,step,_bc_d(s,"step_radii"))):
             is_def(_bc_d(s,"step_slope_end"))?[[e,_bc_d(s,"step_slope_end")]]:
             [[e,max(R,pl)+abs(g-f)+max(.01,abs(e-g))]])
    _bc_dedup(concat(lip,[[f,max(R,pl)],[g,max(R,pl)+abs(g-f)]],transition));

function _bc_standard_bead(s) =
    _bc_d(s,"pco",0)==1810 ? _bc_pco1810_bead(s) :
    let(e=_bc_d(s,"root_d")/2,a=_bc_d(s,"A")/2,b=_bc_d(s,"B")/2,j=_bc_d(s,"J"),d=_bc_d(s,"D"),
        style=_bc_d(s,"bead_style"),
        mid=_bc_d(s,"bead_mid_d",2*e)/2,
        zm=j+(mid-e)*tan(_bc_d(s,"bead_first_angle",0)),
        za=style=="shelf"?zm+(a-mid)*tan(_bc_d(s,"bead_angle")):
                              j+(a-e)*tan(_bc_d(s,"bead_angle",0)),
        zb=d+(a-b)*tan(_bc_d(s,"bead_bottom_angle",0)),
        q=style=="3025" ? [[e,j-3],[e,j],[37.6/2,j+.8*tan(40.5)],
                    [a,j+.8*tan(40.5)+.45*tan(60)],[a,d],[b,d],[b,d+.54],[e,d+1.1],[e,d+3]]:
          style=="shelf" ? [[e,j-3],[e,j],[mid,zm],[a,za],[a,zb],[b,d],[b,d+3]]:
                            [[e,j-3],[e,j],[a,za],[a,zb],[b,d],[b,d+3]],
        rr=style=="3025"?[0,.4,.8,.2,.2,.2,.2,.2,0]:
          style=="shelf"?[0,_bc_d(s,"bead_root_upper"),_bc_d(s,"bead_mid_r"),
            _bc_d(s,"bead_tip_upper"),_bc_d(s,"bead_tip_lower"),_bc_d(s,"bead_root_lower"),0]:
            [0,_bc_d(s,"bead_root_upper"),_bc_d(s,"bead_tip_upper"),
             _bc_d(s,"bead_tip_lower"),_bc_d(s,"bead_root_lower"),0])
    _bc_round_path(q,rr,true);
function _bc_standard_recess(s) =
    let(b=_bc_d(s,"B")/2,b2=_bc_d(s,"B2",2*b)/2,x=_bc_d(s,"x_height"),
        a=_bc_d(s,"recess_start"),z=_bc_d(s,"recess_end"))
    is_undef(a)?[]:_bc_round_path([[b,a-1],[b,a],[b2,z],[b2,z+1]],[0,.2,.2,0],true);
function _bc_standard_support(s) =
    _bc_d(s,"pco",0)==1881 ? _bc_pco1881_support(s) :
    let(r=(_bc_d(s,"bead_style")=="3025"?_bc_d(s,"root_d"):_bc_d(s,"B2",_bc_d(s,"B")))/2, ro=_bc_d(s,"support_d")/2,
        under=_bc_d(s,"dus")/2, a=_bc_d(s,"support_gauge_d",_bc_d(s,"A"))/2, x=_bc_d(s,"x_height"),
        ang=_bc_d(s,"support_angle"),H=_bc_d(s,"support_gauge_height"),
        z0=is_def(H)?H-(a-r)*tan(ang):_bc_d(s,"support_top_at_outer")-(ro-r)*tan(ang),
        elbow=_bc_d(s,"support_style")=="elbow",
        zo=elbow?H+(ro-a)*tan(_bc_d(s,"support_outer_angle")):z0+(ro-r)*tan(ang),
        q=concat([[r,z0-4],[r,z0]],elbow?[[a,H]]:[],[[ro,zo],[ro,x],[under,x],[under,x+4]]),
        rr=concat([0,_bc_d(s,"support_root_upper")],elbow?[_bc_d(s,"support_mid_radius")]:[],
            [_bc_d(s,"support_tip_upper"),_bc_d(s,"support_tip_lower"),_bc_d(s,"support_root_lower"),0]))
    _bc_round_path(q,rr,true);
function _bc_standard_body(s,bead,support) =
    let(e=_bc_d(s,"root_d")/2,b=_bc_d(s,"B")/2,x=_bc_d(s,"x_height"),
        total=x+_bc_d(s,"base_h"),under=_bc_d(s,"dus")/2,
        recess=_bc_standard_recess(s), b2=_bc_d(s,"bead_style")=="3025"?e:_bc_d(s,"B2",2*b)/2,
        lastbead=bead[len(bead)-1], ringbase=support[len(support)-1])
    _bc_dedup(concat(_bc_standard_lip(s),
        // The baseline lies behind the separately removable retaining bead.
        [bead[0],[min(bead[0].x,lastbead.x),lastbead.y],lastbead],recess,
        concat(_bc_d(s,"pco",0)==1881?[[lastbead.x,support[0].y]]:[],
               [[b2,support[0].y],[min(b2,under),x],[under,ringbase.y],[under,total]])));
function _bc_standard_inside(s) =
    let(H=_bc_d(s,"x_height")+_bc_d(s,"base_h"),c=_bc_d(s,"id")/2,
        slope=tan(_bc_d(s,"inside_draft")),R=_bc_d(s,"inner_lip_r"))
    _bc_round_path([[c-H*slope,H],[c,0],[c+5,0]],[0,R,0]);

// Cap design uses complementary rounded neck contours with separate tip and wall blends.
// These clearances are BOSL2 design choices, not neck-standard cap dimensions.
function _bc_thread_root_width(s) =
    let(d=(_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,
        a=_bc_d(s,"upper_flank"),b=_bc_d(s,"lower_flank"),R=_bc_d(s,"tip_radius"))
    is_def(R)?(d-R)*(tan(a)+tan(b))+R*(1/cos(a)+1/cos(b)):
               _bc_d(s,"tip_width")+d*(tan(a)+tan(b));
// Rounded mating contours come from the actual neck section, not its virtual
// sharp corners. Each flank is stored from the neck root toward its crest.
function _bc_cap_neck_flank(p,upper=false) =
    let(d=_bc_max(p,0), crest=[for(i=[0:len(p)-1]) if(abs(p[i].x-d)<1e-8) i])
    upper ? [for(i=[len(p)-1:-1:crest[len(crest)-1]]) p[i]]
          : [for(i=[0:crest[0]]) p[i]];
function _bc_cap_flank_at(q,x) =
    let(hits=[for(i=[0:len(q)-2])
        if(q[i+1].x-q[i].x>1e-10 && x>=q[i].x-1e-9 && x<=q[i+1].x+1e-9) i])
    assert(len(hits)>0,"\nCap contour query lies outside the neck profile.")
    let(i=hits[0],a=q[i],b=q[i+1],m=(b.y-a.y)/(b.x-a.x))
    [[x,a.y+(x-a.x)*m],m];

// Retain a central mating contour. The tip uses a uniform scaling; the wall
// blend uses a tangent-preserving affine transform of the neck crest arc.
// Its positive determinant preserves curvature sign, unlike a radial-only warp.
// A cap tip must also pass over the unthreaded lip/collar during insertion.
// Those diameters can exceed the thread-root diameter, notably on PCO necks.
function _bc_cap_entry_radius(s,radial) =
    max(_bc_d(s,"root_d"),_bc_d(s,"upper_ring_d"),_bc_d(s,"lower_ring_d"))/2+radial;
function _bc_cap_blend_limits(s,upper,radial) =
    let(d=(_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,
        angle=_bc_d(s,upper?"lower_flank":"upper_flank"),
        tipr=_bc_d(s,"tip_radius",_bc_d(s,upper?"tip_lower":"tip_upper")),
        inner=_bc_cap_entry_radius(s,radial)-_bc_d(s,"root_d")/2,
        last=d-tipr*(1-sin(max(angle,30))),
        // Give the non-locking side more rounding, while retaining a useful
        // central contour on both sides even for a short radial thread depth.
        first=inner+min(upper?.10:.30,(upper?.25:.40)*(last-inner)))
    assert(radial>0 && inner<first && first<last && last<d,
        "\nThe rounded cap contour needs room between its tip and wall blends.")
    [inner,first,last];
function _bc_cap_rounded_flank(s,p,upper,radial,axial) =
    let(d=(_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,
        q=_bc_cap_neck_flank(p,!upper),
        shift=upper?-axial:-_bc_d(s,"pitch")+axial,
        limits=_bc_cap_blend_limits(s,upper,radial),
        inner=limits[0],first=limits[1],last=limits[2],
        tipjoin=_bc_cap_flank_at(q,first)[0],tipscale=(first-inner)/first,
        rootinfo=_bc_cap_flank_at(q,last),rootjoin=rootinfo[0],m=rootinfo[1],
        rootscale=(d+radial-last)/(d-last),
        dy=q[len(q)-1].y-rootjoin.y,
        // Only half the reference axial allowance is used to widen each root.
        // This leaves room between adjacent ridges and retains the wall tangent.
        yscale=(dy+sign(dy)*axial/2-m*(d+radial-last))/(dy-m*(d-last)),
        nose=[for(v=concat([for(v=q) if(v.x<first-1e-9) v],[tipjoin]))
                  tipjoin+tipscale*(v-tipjoin)],
        middle=concat([tipjoin],[for(v=q) if(v.x>first+1e-9 && v.x<last-1e-9) v],[rootjoin]),
        root=[for(v=concat([rootjoin],[for(v=q) if(v.x>last+1e-9) v]))
                  let(w=v-rootjoin)
                  rootjoin+[rootscale*w.x,yscale*w.y+(rootscale-yscale)*m*w.x]])
    assert(yscale>0 && yscale<=rootscale,
        "\nThe cap wall blend must preserve curvature and mating clearance.")
    [for(v=_bc_dedup(concat(nose,middle,root))) [v.x,v.y+shift]];
function _bc_standard_cap_profile(s,p,radial=.10,axial=.08) =
    let(d=(_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,
        lower=_bc_cap_rounded_flank(s,p,false,radial,axial),
        upper=_bc_cap_rounded_flank(s,p,true,radial,axial),
        path=concat(_bc_reverse(lower),upper))
    assert(upper[0].y>lower[0].y,
        "\nThe chosen cap clearances leave no rounded thread tip.")
    [for(i=[0:len(path)-1]) [i==0 || i==len(path)-1 ? 0 : path[i].x-d-radial,path[i].y]];

function _bc_standard_specs(type) = _bc_pet_specs(_bc_standard_dimensions(type));

// First depth at which a body/feature reaches the cap cavity. This avoids
// throwing away usable skirt height merely because a small root fillet starts.
function _bc_first_reach(path,r,fallback) = len(path)<2 ? fallback :
    let(hits=[for(i=[0:len(path)-2])let(a=path[i],b=path[i+1])
        if(max(a.x,b.x)>=r) a.x>=r ? a.y : a.y+(b.y-a.y)*(r-a.x)/(b.x-a.x)])
    len(hits)?min(hits):fallback;
function _bc_pet_specs(s) =
    let(P=_bc_d(s,"pitch"),starts=_bc_d(s,"starts"),L=P*starts,
        e=_bc_d(s,"root_d")/2,t=_bc_d(s,"thread_od")/2,A=_bc_d(s,"full_angle"),
        H=_bc_d(s,"x_height")+_bc_d(s,"base_h"),
        p=_bc_standard_thread_path(s),pco1810=_bc_d(s,"pco",0)==1810,
        S=pco1810 ? 1.7-P/4+_bc_max(p,1) : _bc_d(s,"thread_start"),
        pcf=_bc_d(s,"pcf",false),
        bead=pcf?_bc_pcf_bead(s):_bc_standard_bead(s),
        support=pcf?[]:_bc_standard_support(s),
        body=pcf?_bc_pcf_body(s,bead):_bc_standard_body(s,bead,support),inner=_bc_standard_inside(s),
        np=bottle_thread_profile(p,P),
        rad=_bc_d(s,"lead_in_radius"),
        nends=pco1810?[0,0]:_bc_end_angles(e,t,[rad,rad]),
        ngap=S-_bc_max(p,1)-L*nends[0]/360,
        cp=_bc_standard_cap_profile(s,p),cr=t+.10,ct=cr+_bc_min(cp,0),capR=3,
        cends=_bc_end_angles(cr,ct,[capR,capR],true),
        ch=min(_bc_first_reach(bead,cr,_bc_d(s,"x_height")),
               _bc_first_reach(support,cr,_bc_d(s,"x_height")))-.25,
        ca=min(A,360*(ch-S+_bc_min(cp,1)-.15)/L-cends[1]),
        cg=S-_bc_max(cp,1)-L*cends[0]/360,
        neck=concat([["id",_bc_d(s,"id")],["root_d",2*e],["thread_od",2*t],
            ["profile",np],["pitch",P],["starts",starts],["turns",(pco1810?840:A)/360],
            ["thread_phase",-(pco1810?840:A)],["thread_top_gap",ngap],
            ["support_anchor_z",_bc_d(s,"base_h")],
            ["body_profile",_bc_from_top(body,H)],
            ["inside_profile",_bc_reverse(_bc_from_top([for(i=[0:len(inner)-2])inner[i]],H))],
            ["support_profile",_bc_from_top(support,H)],
            ["tamper",[for(v=bead) [v.x,H-v.y]]],["vents",_bc_d(s,"vents")],["vent_width",_bc_d(s,"vent_width")]],
            pco1810 ? [["lead_in1",-PI*(2*e)*30/360],["lead_in2",-PI*(2*e)*90/360],
                        ["thread_top_trim",1.7]] : [["lead_in_radius",rad]]),
        cap=[["thread_od",2*cr],["thread_depth",cr-ct],
            ["profile",bottle_thread_profile(cp,P,internal=true)],
            ["pitch",P],["starts",starts],["turns",ca/360],["thread_phase",0],
            ["thread_top_gap",cg],["lead_in_radius",capR],["height",ch],["clearance",0]])
    assert(ngap>=0 && cg>=0 && ca>30,"\nThreading geometry does not fit the available neck/cap height.")
    [["neck",neck],["cap",cap]];

// Radial side planes meet the cylindrical thread root normally. The cutter
// reaches the axis; only the thread solid (not the neck body) is subtracted.
module _bc_vent_cutter(r) {
    angle=asin(_bc_get(r,"vent_width")/_bc_get(r,"root_d"));
    x=_bc_get(r,"thread_od")/2+1;
    y=x*tan(angle);
    z0=min(0,_bc_get(r,"_thread_bottom"))-1;
    z1=max(_bc_get(r,"_height"),_bc_get(r,"_thread_top"))+1;
    up(z0) linear_extrude(height=z1-z0,convexity=2)
        polygon([[0,0],[x,-y],[x,y]]);
}
function _bc_inside_check(p,body) =
    assert(_bc_path(p), "\ninside_profile must contain finite [radius, height] points.")
    let(h=body[len(body)-1].y)
    assert(abs(p[0].y)<1e-7 && abs(p[len(p)-1].y-h)<1e-7,
           "\ninside_profile must span the body's bottom and top.")
    assert(len([for(i=[1:len(p)-1]) if(p[i].y<p[i-1].y-1e-8) 1])==0,
           "\ninside_profile heights must be nondecreasing.")
    assert(_bc_min(p,0)>=0 && _bc_max(p,0)>0, "\ninside_profile radii must be nonnegative, with a positive opening.")
    assert(min([for(z=_bc_unique(concat([for(q=body) q.y],[for(q=p) q.y])))
                   _bc_body_r(body,z)-_bc_body_r(p,z)])>1e-7,
           "\ninside_profile must leave positive material inside the exterior.") p;
function _bc_feature_check(p,body,name) = len(p)==0 ? [] :
    assert(_bc_path(p),str("\n",name," must be a radial/height path."))
    assert(_bc_min(p,1)>=0 && _bc_max(p,1)<=body[len(body)-1].y,
           str("\n",name," must fit within the body height."))
    assert(_bc_simple(_bc_back_feature(p)),str("\n",name," must not self-intersect.")) p;
function _bc_back_feature(p) =
    concat([[_bc_min(p,0)-.05,p[0].y]],p,[[_bc_min(p,0)-.05,p[len(p)-1].y]]);

// Family selectors. Compact names are fixed aliases, never dimension generators.
function _bc_lower(s) = chr([for(i=[0:len(s)-1]) let(c=ord(s[i])) c>=65 && c<=90 ? c+32 : c]);
function _bc_substr(s,a,b) = b<=a ? "" : chr([for(i=[a:b-1]) ord(s[i])]);
function _bc_prefix_string(s,p) = len(s)>=len(p) && _bc_substr(s,0,len(p))==p;
function _bc_split(s,c,i=0,part="",out=[]) = i==len(s) ? concat(out,[part]) :
    s[i]==c ? _bc_split(s,c,i+1,"",concat(out,[part])) : _bc_split(s,c,i+1,str(part,s[i]),out);
function _bc_number(s,i=0,value=0) =
    assert(len(s)>0,"\nA threading size or series is missing.")
    i==len(s) ? value :
    assert(ord(s[i])>=48 && ord(s[i])<=57,"\nThreading sizes and series must contain decimal digits.")
    _bc_number(s,i+1,10*value+ord(s[i])-48);
function _bc_aliases() = [
    ["38/33-3","gme30.25"],["37/32-2","gme30.29"],
    ["32/26-2","gme30.31"],["32/27-2","gme30.36"],
    ["25/22-3","gme30.39"],["26/22-1","gme30.40"],
    ["47/41-3","gme30.43"],["29/25-3-light","gme30.44"],
    ["29/25-3","en16592"],["29/25-3-standard","en16592"],["26/22-3","en16594"],
    ["mason","gp70-460"],
    ["masona","gp70-460a"],
    ["masonb","gp70-460b"],
    ["mason-wide","gp86-460"],
    ["mason-widec","gp86-460c"],
    ["mason-wided","gp86-460d"]
];
function _bc_type(type) =
    assert(is_string(type) && len(type)>0,"\nA nonempty threading name is required.")
    let(t=_bc_lower(type),a=struct_val(_bc_aliases(),t)) is_undef(a)?t:a;
function _bc_sp_selector(t) =
    let(parts=_bc_split(_bc_substr(t,2,len(t)),"-"))
    assert(len(parts)==2,"\nUse a name such as sp48-400 or sp48-400M.")
    let(last=parts[1][len(parts[1])-1],hasform=in_list(last,["l","m"]),
        series=_bc_number(_bc_substr(parts[1],0,len(parts[1])-(hasform?1:0))))
    [_bc_number(parts[0]),series,hasform?_bc_lower(last):"l"];
function _bc_sp_entry(diam,type) =
    let(table=struct_val(_sp_specs,type))
    assert(is_def(table),"\nUnknown SP series. Use 400, 410, 415, 425, or 444.")
    let(e=struct_val(table,diam))
    assert(is_def(e),str("\nUnknown nominal diameter. Supported sizes for ","SP ",type,": ",struct_keys(table))) e;
function _bc_sp_style(style) =
    assert(is_string(style) && in_list(_bc_lower(style),["l","m"]),"\nstyle must be L or M.")
    _bc_lower(style)=="l"?"L":"M";
function _bc_sp_width(tpi,style,type=undef) =
    type==425 ? (style=="M"?.051:.045)*INCH :
    type==444 ? (tpi==4?.125:tpi==5?.120:.094)*INCH :
    style=="M" && tpi==12 ? 1.3 : struct_val(_sp_thread_width,tpi);
function _bc_sp_depth(tpi,style,type=undef) =
    type==425?.030*INCH:type==444?_bc_sp_width(tpi,style,type)/2:
    tpi==12?.75:_bc_sp_width(tpi,style)/2;
function _bc_sp_cutter_radius(diam,type) = (diam<=24?.375:.500)*INCH/2;
function _bc_sp_profile(tpi,a,S,style,type,flip=false) =
    !in_list(type,[425,444]) ? _sp_thread_profile(tpi,a,S,style,flip) :
    assert(type!=444 || style=="L", "\nSP-444 supports only the L thread form.")
    let(P=INCH/tpi,b=_bc_sp_depth(tpi,style,type),
        // SP-425 L has one rounded nose, not SP-415's two-corner flat crown.
        p=type==425 && style=="L" ?
            let(q=_bc_standard_thread(b,30,30,.015*INCH,.015*INCH,tip_radius=.005*INCH))
            [for(v=q) [v.y,v.x-b]] :
          type==425 ?
            let(c=.016*INCH,x0=-c,x1=0,
                q=[[x0-b*tan(10)-2,-b],[x0-b*tan(10),-b],[x0,0],[x1,0],
                   [x1+b,-b],[x1+b+2,-b]])
            _bc_round_path(q,[0,.010*INCH,.010*INCH,.008*INCH,.020*INCH,0],true) :
            let(c=a-2*b*tan(30))
            _bc_round_path([[-P/2,-b],[-a/2,-b],[-c/2,0],[c/2,0],[a/2,-b],[P/2,-b]],
                          [0,.020*INCH,.020*INCH,.020*INCH,.020*INCH,0],true),
        q=flip?reverse(xflip(p)):p,top=max([for(v=q) v.x]))
    [for(v=q) [v.x-top-S,v.y]/P];
function _bc_sp12_section(style) =
    let(L=style=="L",b=.75,c=L?.28:.41,
        x0=L?-c/2:-c,x1=L?c/2:0,
        a0=L?30:10,a1=L?30:45,
        r=L?[.38,.13,.13,.38]:[.25,.25,.20,.50],
        p=[[x0-b*tan(a0)-2,-b],[x0-b*tan(a0),-b],
           [x0,0],[x1,0],[x1+b*tan(a1),-b],[x1+b*tan(a1)+2,-b]])
    _bc_round_path(p,concat([0],r,[0]),true);
function _bc_sp12_profile(S,style,flip=false) =
    let(p=_bc_sp12_section(style),q=flip?reverse(xflip(p)):p,
        top=max([for(v=q) v.x]))
    [for(v=q) [v.x-top-S,v.y]/(INCH/12)];
function _bc_sp_specs(t) =
    let(q=_bc_sp_selector(t),data=_bc_sp_neck_data(q[0],q[1],q[2]))
    [["neck",data[0]], ["cap",_bc_sp_cap_spec(q[0],q[1],q[2],0,0)]];

// SP profiles use their drawing reference cylinders and explicit end tapers.
function _bc_sp_neck_data(diam,type,style="L",bead=false,id=undef) =
    let(e=_bc_sp_entry(diam,type),form=_bc_sp_style(style),
        T=e[0],I=default(id,e[1]),H=e[2],S=e[3],P=INCH/e[4],
        a=_bc_sp_width(e[4],form,type),depth=_bc_sp_depth(e[4],form,type),
        A=struct_val(_sp_twist,type),
        raw=_bc_sp_profile(e[4],a,S,form,type),
        br=in_list(type,[400,425,444]) ? (T/2-depth)+depth*1.25 : diam<=15?(T-.15)/2:(T-.05)/2,
        W=in_list(type,[400,425,444]) ? a*1.5 : e[6],
        curve=arc(16,points=[[T/2-depth,-W/2],[br,0],[T/2-depth,W/2]]),
        isect=[for(seg=pair(curve)) let(p=line_intersection([[T/2,0],[T/2,1]],seg,LINE,SEGMENT)) if(is_def(p))p.y],
        extra=in_list(type,[400,425,444]) && bead ? W/2+max(isect) : 0,
        center=in_list(type,[400,425,444])?-max(isect):H-e[5]-W/2,
        r=T/2-depth, ring=[for(p=curve) [p.x,p.y+center]],
        // Use the same separate ring for named necks and the compatibility
        // wrapper. It may extend below the nominal body or have an overhang.
        // The resolver extends the cylindrical bore with the body.
        spec=[["id",I],["root_d",T-.01-2*depth],["thread_od",T-.01],
              ["body_profile",[[r,0],[r,H]]],
              ["support",bead],["support_profile",ring],
              ["pitch",P],["starts",1],["turns",A/360],["profile",raw],
              ["thread_reference_d",T-.01],
              ["thread_helix_offset",0],["lead_in_radius",_bc_sp_cutter_radius(diam,type)],["thread_phase",0],
              ["tamper",false],["vents",false]])
    assert(is_bool(bead),"\nbead must be boolean.")
    assert(I>0 && I<2*r,"\nThe inside diameter must leave positive neck wall thickness.")
    [spec,bead?2*br:T,H+extra];
function _bc_sp_cap_spec(diam,type,style="L",top_adj=0,bot_adj=0) =
    let(e=_bc_sp_entry(diam,type),form=_bc_sp_style(style),
        T=e[0],H=e[2]-.5,S=e[3],P=INCH/e[4],a=_bc_sp_width(e[4],form,type),depth=_bc_sp_depth(e[4],form,type),
        A=struct_val(_sp_twist,type),
        original=_bc_sp_profile(e[4],a,S+.75*a-top_adj,form,type,flip=true),
        bounds=pointlist_bounds(original),
        inward=fwd(-bounds[0].y,yflip(original)),
        raw=_bc_reverse([for(p=inward)[-p.x,p.y]]))
    assert(_bc_finite(top_adj) && _bc_finite(bot_adj),"\ntop_adj and bot_adj must be finite.")
    assert(top_adj<S+.75*a,str("\ntop_adj must be smaller than ",S+.75*a,"."))
    [["thread_od",T],["thread_depth",depth],["height",H-bot_adj],
     ["clearance",e[4]==12 ? depth/10 : a/20],["profile",raw],["pitch",P],["starts",1],["turns",A/360],
     ["thread_reference_d",T],["thread_helix_offset",0],["thread_phase",-A],
     // Put the nominal rounded root on the cavity wall. Backing is added only
     // after sweeping the nominal profile, so it cannot move the taper pivot.
     ["lead_in_radius",_bc_sp_cutter_radius(diam,type)]];
module _bc_sp_neck_wrapper(diam,type,wall,id,style,bead,anchor,spin,orient) {
    assert(num_defined([wall,id])==1,"\nMust define exactly one of wall and id.");
    e=_bc_sp_entry(diam,type);
    a=_bc_sp_width(e[4],_bc_sp_style(style),type);
    inner=is_def(id)?id:e[0]-2*_bc_sp_depth(e[4],_bc_sp_style(style),type)-2*wall;
    data=_bc_sp_neck_data(diam,type,style,bead,inner);
    r=_bc_resolve_neck([],data[0]);
    attachable(default(anchor,BOTTOM),default(spin,0),default(orient,UP),d=data[1],l=data[2]) {
        up(data[2]/2-_bc_get(r,"_height")) _bc_neck(r,BOTTOM,0,UP);
        children();
    }
}

// A trim belongs to the thread, not to the neck body or its named anchors.
module _bc_thread_trim(r) {
    trim=_bc_get(r,"thread_top_trim");
    if(is_undef(trim)) children();
    else intersection() {
        children();
        translate([-_bc_get(r,"_extent_d"),-_bc_get(r,"_extent_d"),-1])
            cube([2*_bc_get(r,"_extent_d"),2*_bc_get(r,"_extent_d"),_bc_get(r,"_height")-trim+1]);
    }
}
module _bc_thread_solid(r,internal=false) { _bc_taper_thread(r,internal); }

// Resolve a shared facet count and buried root backing together. The entire
// full-depth run can then use the body grid, even with a thin cap wall.
// Allow for the independently sampled circular ends as well.
function _bc_round_plan(r) =
    let(cap=_bc_get(r,"_kind")=="cap",root=_bc_get(r,"_thread_root_d")/2,
        inner=_bc_get(r,"_thread_wall_inner"),outer=_bc_get(r,"_thread_wall_outer"),
        wall=cap?outer-root:root-inner,
        margin=min(.005,wall/100),capacity=.4*wall,
        safe=cap?max((root+wall/2)/outer,root/(root+capacity-margin)):
                 max(1-wall/(4*root),(root-capacity+margin)/outer),
        n=quantup(max(segs(_bc_get(r,"_facets_d")/2),ceil(180/acos(_bc_clamp(safe,0,.99999999)))),2),
        c=cos(180/n),needed=cap?root*(1/c-1)+margin:root-min(root,outer)*c+margin,
        eps=min(capacity,max(.08,needed)))
    assert(wall>0 && eps>=needed-1e-9,"\nCannot fit circular thread backing within the wall.")
    [n,eps];

function _bc_thread_fn(r) = _bc_round_plan(r)[0];

// ISBT PCO nominal mating geometry. Local mould split, vent fillets and the
// PCO1810 initial 165-degree blend remain simplified (see identification notes).
function _bc_pco_dimensions(type) =
    let(old=type=="pco1810",e=old?24.51:24.20,t=old?27.43:27.40)
    [["pco",old?1810:1881],["base_h",5],
     ["inside_draft",old?0:atan(.0025)],["parting_height",1],
     ["lip_r",.58],["inner_lip_r",.30],
     ["starts",1],["full_angle",old?720:650],["lead_in_radius",5],
     ["upper_flank",20],["lower_flank",old?20:10],
     ["root_radius_upper",old?.64:.50],["root_radius_lower",old?.64:.50],
     ["tip_radius",undef],["tip_width",old?1.04:.80],
     ["tip_upper",old?.64:.40],["tip_lower",old?.64:.40],
     ["vents",[62,118,242,298]],["vent_width",1.82],
     ["thread_od",t],["root_d",e],["id",21.74],
     ["x_height",old?21:17],["support_d",33],["dus",26.19],
     ["upper_ring_d",24.94],["lower_ring_d",25.07],
     ["step_start",1.70-.55*sin(acos(1-(25.07-e)/2/.55))],["step_radii",[.20,.35]],
     ["pitch",old?3.18:2.70],["thread_start",1.70],
     ["A",old?27.97:28],["B",25.71],["B2",old?25.71:24.50],["J",old?11.75:9.0],["D",old?14.10:11.20],
     ["bead_style","simple"],["bead_angle",40],["bead_bottom_angle",0],
     ["bead_root_upper",old?.80:.50],["bead_tip_upper",old?1.60:.50],
     ["bead_tip_lower",old?.25:.20],["bead_root_lower",old?.25:.41],
     ["support_style","straight"],["support_gauge_height",old?19.0:15.39],
     ["support_gauge_d",29.15],["support_angle",old?16:15],
     ["support_root_upper",old?1.50:1.08],["support_tip_upper",old?.64:.30],
     ["support_tip_lower",old?.40:.30],["support_root_lower",1],
     ["source",old?"ISBT 1165362-2 (PCO1810)":"ISBT 3784253-21 (PCO1881)"],
     ["source_page",1]];
function _bc_pco_specs(type) = _bc_pet_specs(_bc_pco_dimensions(type));

function _bc_pco1810_bead(s) =
    let(e=_bc_d(s,"root_d")/2,a=_bc_d(s,"A")/2,b=_bc_d(s,"B")/2,D=_bc_d(s,"D"),
        radii=[.8,1.6],theta=acos(1-(a-e)/(radii[0]+radii[1])),
        z=D-.50-(radii[0]+radii[1])*sin(theta),
        top=_bc_step(e,a,z,radii),
        lower=_bc_round_path([[a,D-1],[a,D],[b,D],[b,D+2]],[0,.25,.40,0],true))
    concat(top,lower);

// Preserve the established PCO wrapper attachment frame and channel anchor.
module _bc_pco_neck_wrapper(type,wall,anchor,spin,orient) {
    s=_bc_pco_dimensions(type);
    r=_bc_resolve_neck([["wall",wall]],bottle_neck_spec(type));
    h=_bc_get(r,"_height");
    anchors=[named_anchor("support-ring",[0,0,_bc_d(s,"base_h")-h/2]),
             named_anchor("tamper-ring",[0,0,h/2-_bc_d(s,"D")]),
             named_anchor("thread-top",[0,0,_bc_get(r,"_thread_top")-h/2]),
             named_anchor("thread-bottom",[0,0,_bc_get(r,"_thread_bottom")-h/2])];
    attachable(default(anchor,"support-ring"),default(spin,0),default(orient,UP),
               d1=26.19,d2=type=="pco1810"?25.34:25.54,l=h,anchors=anchors) {
        _bc_neck(r,CENTER,0,UP);
        children();
    }
}

// PCO1881's B2 recess and support ledge share the dimensioned R1.08 arc.
function _bc_pco1881_support(s) =
    let(B1=25.71/2,B2=24.50/2,R=1.08,r=.50,
        C=[B2+R,13.94],cfX=B1-r,dy=sqrt((R+r)*(R+r)-(C.x-cfX)*(C.x-cfX)),
        F=[cfX,C.y-dy],angle=atan2(dy,C.x-cfX),
        recess=concat(_bc_curve_arc(F,r,0,angle),_bc_curve_arc(C,R,180+angle,105-180-angle)),
        ro=33/2,under=26.19/2,H=17,zo=15.39+(ro-29.15/2)*tan(15),
        tail=_bc_round_path([[recess[len(recess)-1].x,recess[len(recess)-1].y],
                    [ro,zo],[ro,H],[under,H],[under,H+2]], [0,.30,.30,1,0]))
    _bc_dedup(concat(recess,[for(i=[1:len(tail)-1])tail[i]]));

// ISBT PCF hot-fill necks. Dimensions are mm; pitch follows the stated TPI per start.
// Drawing revisions: 1127619/21/22/24-1 (1999-12-10), 1127625-1 (2000-01-17).
// K is the lower thread flank at a gauge radius 0.60 mm above E/2, at full start.
// Profile width is between the virtual flank intersections at E, before rounding.
function _bc_pcf_types() = ["pcf-33p-1","pcf-38p-1","pcf-38p-2","pcf-38p-4","pcf-43p-1"];
function _bc_pcf_dimensions(type) =
    assert(in_list(type,_bc_pcf_types()), "\nUnknown PCF threading.")
    let(wide=type=="pcf-43p-1", small=type=="pcf-33p-1", first=type=="pcf-38p-1",
        single=type=="pcf-38p-4", buttress=first || wide,
        T=small?31.88:wide?41.63:first?37.19:37.06,
        E=small?29.49:wide?39.24:first?34.80:34.67,
        F=small?29.39:wide?39.14:first?34.70:34.57,
        A=small?34.04:wide?43.41:first?38.02:39.17,
        B=small?32.72:wide?42.09:first?34.93:37.85,
        // C is manufacturer-dependent for 38P-1 and 43P-1. These are model choices.
        C=small?24.54:wide?34.00:first?30.00:29.72,
        upper=buttress?45:30, lower=10, width=first?2.13:wide?2.39:1.52,
        K=small?3.78:wide?4.83:first?3.40:3.96,
        D=first?11.15:12.39, flat=first?.75:.76,
        H=first?17.93:wide?18.50:single?16.81:16.82,
        count=single?1:2, tpi=single?6:buttress?3.5:4,
        lip=small?.83:first?.80:.85,
        rootwidth=width, depth=(T-E)/2,
        crestwidth=rootwidth-depth*(tan(upper)+tan(lower)))
    [["pcf",true],["pcf_type",type],["base_h",3.8],
     ["inside_draft",0],["parting_height",1.0],["lip_r",lip],["inner_lip_r",lip],
     ["starts",count],["full_angle",single?360:wide?144:180],["lead_in_radius",9.53],
     ["upper_flank",upper],["lower_flank",lower],
     ["root_radius_upper",buttress?.75:.64],["root_radius_lower",.25],
     ["tip_width",crestwidth],["tip_upper",buttress?.75:.64],["tip_lower",.25],
     ["tip_radius",undef],["vents",false],["vent_width",1.82],
     ["thread_od",T],["root_d",E],["id",C],["upper_ring_d",F],["lower_ring_d",E],
     ["pitch",INCH/tpi/count],["tpi_per_start",tpi],
     ["thread_start",K-rootwidth+.60*tan(lower)],
     ["thread_gauge_height",K],["thread_gauge_offset",.60],["thread_root_width",rootwidth],
     ["x_height",H],["support_d",0],["dus",B],
     ["A",A],["B",B],["D",D],["J",D-flat-(A-E)/2*tan(40)],
     ["bead_flat",flat],["bead_root_upper",.64],["bead_tip_upper",.64],
     ["bead_tip_lower",first?.40:.25],["bead_root_lower",first?.40:wide?.25:.30],
     ["source",str("ISBT ",small?"1127619-1":first?"1127621-1":type=="pcf-38p-2"?"1127622-1":single?"1127624-1":"1127625-1")],
     ["revision",wide?"001, 2000-01-17":"001, 1999-12-10"]];

function _bc_pcf_bead(s) =
    let(e=_bc_d(s,"root_d")/2,a=_bc_d(s,"A")/2,b=_bc_d(s,"B")/2,
        j=_bc_d(s,"J"),d=_bc_d(s,"D"),flat=_bc_d(s,"bead_flat"))
    _bc_round_path([[e,j-2],[e,j],[a,d-flat],[a,d],[b,d],[b,d+2]],
        [0,_bc_d(s,"bead_root_upper"),_bc_d(s,"bead_tip_upper"),
           _bc_d(s,"bead_tip_lower"),_bc_d(s,"bead_root_lower"),0],true);
function _bc_pcf_body(s,bead) =
    let(e=_bc_d(s,"root_d")/2,b=_bc_d(s,"B")/2,H=_bc_d(s,"x_height")+_bc_d(s,"base_h"),
        lip=_bc_standard_lip(s),last=bead[len(bead)-1])
    _bc_dedup(concat(lip,[bead[0],[min(e,b),last.y],[b,last.y],[b,H]]));
function _bc_pcf_specs(type) =
    let(pair=_bc_pet_specs(_bc_pcf_dimensions(type)),n=struct_val(pair,"neck"))
    struct_set(pair,"neck",struct_remove(n,["support_anchor_z","support_profile"]));


// Glass threading data. GPI dimensions below are in inches in drawings 4536 and
// 4614 (2001-06-21); multiply by INCH exactly once. GME21.00 RI (2025-06), p.4,
// is metric. Profile alternatives are container sections, not cap standards.
// GME sizes 80/83/90: T-E at both interval midpoints is 3.05, while the section
// gives 1.50 radial projection. Set E=T-3.00, within each E interval (0.05 above
// its midpoint). Smaller rows preserve both T/E midpoints and 1.20 projection.
function _bc_glass_sizes(family,series=undef) = family=="gme21" ?
    [43,48,53,58,60,66,70,80,83,90] : series==460 ? [70,86] : [70,86,96,132];
function _bc_glass_selector(t) =
    let(gp=_bc_prefix_string(t,"gp"),
        parts=_bc_split(t,"-"))
    assert(len(parts)==2,"\nUse gp70-460, gp70-460B, or gf316-70.")
    gp ? let(size=_bc_number(_bc_substr(parts[0],2,len(parts[0]))),
             last=parts[1][len(parts[1])-1],suffix=in_list(last,["a","b","c","d"]),
             series=_bc_number(_bc_substr(parts[1],0,len(parts[1])-(suffix?1:0))),
             form=suffix ? chr(ord(last)-32) : series==460 ? (size==70?"A":"D") : "")
         assert(in_list(series,[450,460]),"\nSupported GPI series are 450 and 460.")
         assert(in_list(size,_bc_glass_sizes("gp",series)),str("\nUnsupported GPI size. Accepted sizes: ",_bc_glass_sizes("gp",series)))
         assert(series==460 ? in_list(form,size==70?["A","B"]:["C","D"]) :
                (form=="" || (form=="B" && size!=132)),
                "\nUse A/B for 70-460, C/D for 86-460, or optional B for 70/86/96-450.")
         ["gp",size,series,form] :
         assert(in_list(parts[0],["gme21.00","gf316"]),"\nUnknown glass threading family.")
         let(size=_bc_number(parts[1]))
         assert(in_list(size,_bc_glass_sizes("gme21")),str("\nUnsupported GF316 size. Accepted sizes: ",_bc_glass_sizes("gme21")))
         ["gme21",size,undef,""];

function _bc_gp_dimensions(size,series,form) =
    let(row=series==460 ?
        (size==70 ? [["T",2.750],["E",2.625],["H",.650],["B",2.969]] :
                    [["T",3.400],["E",3.213],["H",.682],["B",3.594]]) :
        size==70 ? [["T",2.750],["E",2.625],["H",.648]] :
        size==86 ? [["T",3.400],["E",3.275],["H",.692]] :
        size==96 ? [["T",3.748],["E",3.623],["H",.698]] :
                   [["T",5.168],["E",5.010],["H",.779]],
        T=_bc_get(row,"T")*INCH,E=_bc_get(row,"E")*INCH,H=_bc_get(row,"H")*INCH,
        modified=series==450 && form=="B",
        circle=(series==460 && form=="A") || (series==450 && !modified && size!=132),
        angle=series==460?(form=="B"?23:form=="A"?0:15):(circle?0:24),
        R=(series==460?(form=="A"?.062:form=="B"?.046:form=="C"?.049:.058):modified?.030:.063)*INCH,
        root=(modified?.031:.047)*INCH,
        // Rounding maxima are selected at their limits for the thread roots.
        // Interior and bead continuation are model choices. GPI does not give ID.
        B=series==460?_bc_get(row,"B")*INCH:T+2,
        bead_angle=series==460?10:5,
        bead_top=H+(B-T)/2*tan(bead_angle),bead_bottom=bead_top+2)
    [["family","gp"],["size",size],["series",series],["form",form],
     ["source",series==460?"GPI 4614, 2001-06-21":"GPI 4536, 2001-06-21"],
     ["thread_od",T],["root_d",E],["upper_ring_d",E],["lower_ring_d",E],
     ["id",E-4],["pitch",INCH/4],["starts",1],["full_angle",360],
     ["thread_start",.098*INCH],["lead_in_radius",.750*INCH],
     ["shape",circle?"circle":modified?"flat":"nose"],
     ["upper_flank",angle],["lower_flank",angle],["tip_radius",R],
     ["root_radius_upper",root],["root_radius_lower",root],
     ["crest_flat",modified?.011*INCH:0],
     ["H",H],["bead_d",B],["bead_angle",bead_angle],
     ["bead_bottom",bead_bottom],["base_h",3],["total_h",bead_bottom+3],
     ["lip_r",.4],["inner_lip_r",.4],["cap_height",H-.25]];

function _bc_gme21_dimensions(size) =
    let(rows=[
        [43, [["T_max",41.95],["T_min",41.10],["E_max",39.55],["E_min",38.70],["N",36.60]]],
        [48, [["T_max",47.45],["T_min",46.60],["E_max",45.05],["E_min",44.20],["N",42.00]]],
        [53, [["T_max",52.45],["T_min",51.60],["E_max",50.05],["E_min",49.20],["N",47.00]]],
        [58, [["T_max",56.45],["T_min",55.60],["E_max",54.05],["E_min",53.20],["N",51.00]]],
        [60, [["T_max",59.45],["T_min",58.60],["E_max",57.05],["E_min",56.20],["N",54.00]]],
        [66, [["T_max",65.45],["T_min",64.60],["E_max",63.05],["E_min",62.20],["N",59.50]]],
        [70, [["T_max",69.45],["T_min",68.60],["E_max",67.05],["E_min",66.20],["N",64.30]]],
        [80, [["T_max",79.65],["T_min",78.65],["E_max",76.60],["E_min",75.60],["N",73.50]]],
        [83, [["T_max",83.00],["T_min",82.00],["E_max",79.95],["E_min",78.95],["N",77.00]]],
        [90, [["T_max",90.25],["T_min",89.25],["E_max",87.20],["E_min",86.20],["N",84.20]]]],
        row=struct_val(rows,size),large=size>=80,
        T=(_bc_get(row,"T_max")+_bc_get(row,"T_min"))/2,
        depth=large?1.50:1.20,E=T-2*depth,
        H=size==90?13.40:large?12.50:11.90,F=size==90?17:15.5,
        S=in_list(size,[80,83])?3.05:4.50,R=large?1.10:.85,
        root=large?.75:.65,W=large?3.05:2.40,
        // The dimensioned width, depth, 60-degree included angle and corner
        // radii imply a short crest land. Preserve all four dimensions.
        flat=W-2*depth*tan(30)-2*R*tan(30))
    assert(E>=_bc_get(row,"E_min") && E<=_bc_get(row,"E_max"),"\nGF316 root diameter must remain within the drawing limits.")
    [["family","gme21"],["size",size],["source","CETIE GME21.00 June 2025 Revision I, page 4"],
     ["T_min",_bc_get(row,"T_min")],["T_max",_bc_get(row,"T_max")],
     ["E_min",_bc_get(row,"E_min")],["E_max",_bc_get(row,"E_max")],
     ["thread_od",T],["root_d",E],["upper_ring_d",E],["lower_ring_d",E],
     ["id",E-5.6],["pitch",large?5.10:4.25],["starts",1],["full_angle",360],
     ["thread_start",S],["lead_in_radius",6.35],["shape","flat"],
     ["upper_flank",30],["lower_flank",30],["tip_radius",R],
     ["root_radius_upper",root],["root_radius_lower",root],["crest_flat",flat],
     ["H",H],["F",F],["N",_bc_get(row,"N")],["base_h",3],["total_h",F+3],
     ["lip_r",.8],["inner_lip_r",.8],["cap_height",F-.25]];

// Directly tangent circular nose/root arcs; no invented straight flank angle.
// The upper root tangent is the axial origin for an all-round section.
function _bc_glass_circle_section(d,R,r) =
    let(cx=d-R,h=sqrt(d*(2*(R+r)-d)),theta=atan2(h,r-cx),
        low=_bc_curve_arc([r,-h],r,180,-theta),
        nose=_bc_curve_arc([cx,0],R,-theta,2*theta),
        high=_bc_curve_arc([r,h],r,180+theta,-theta))
    [for(v=_bc_dedup(concat(low,nose,high))) [abs(v.x)<1e-10?0:v.x,v.y-h]];
function _bc_glass_profile(s) =
    let(d=(_bc_d(s,"thread_od")-_bc_d(s,"root_d"))/2,R=_bc_d(s,"tip_radius"),
        a=_bc_d(s,"upper_flank"),b=_bc_d(s,"lower_flank"),
        ru=_bc_d(s,"root_radius_upper"),rl=_bc_d(s,"root_radius_lower"),shape=_bc_d(s,"shape"),
        p=shape=="circle"?_bc_glass_circle_section(d,R,ru):shape=="nose"?
          _bc_standard_thread(d,a,b,ru,rl,tip_radius=R):
          _bc_standard_thread(d,a,b,ru,rl,
              tip_width=_bc_d(s,"crest_flat")+R*(tan((90-a)/2)+tan((90-b)/2)),
              tip_upper=R,tip_lower=R))
    [for(i=[0:len(p)-1]) [i==0 || i==len(p)-1?0:p[i].x,p[i].y]];

function _bc_glass_bead(s) =
    _bc_d(s,"family")=="gme21" ? [] :
    let(e=_bc_d(s,"root_d")/2,t=_bc_d(s,"thread_od")/2,b=_bc_d(s,"bead_d")/2,
        H=_bc_d(s,"H"),angle=_bc_d(s,"bead_angle"),bot=_bc_d(s,"bead_bottom"),
        start=H-(t-e)*tan(angle),outer=H+(b-t)*tan(angle))
    _bc_round_path([[e,start-2],[e,start],[b,outer],[b,bot],[e,bot],[e,bot+2]],
                   [0,.4,.4,.4,.8,0],true);
function _bc_glass_body(s) =
    let(e=_bc_d(s,"root_d")/2,H=_bc_d(s,"total_h"),R=_bc_d(s,"lip_r"),
        lip=_bc_curve_arc([e-R,R],R,-90,90),gme=_bc_d(s,"family")=="gme21",
        F=_bc_d(s,"F"),n=_bc_d(s,"N",2*e)/2,
        bottom=gme ? _bc_round_path([[e,F-2],[e,F],[n,F],[n,H]],[0,.5,.5,0]) : [[e,H]])
    _bc_dedup(concat(lip,bottom));
function _bc_glass_inside(s) =
    let(c=_bc_d(s,"id")/2,H=_bc_d(s,"total_h"),R=_bc_d(s,"inner_lip_r"))
    concat([[c,H],[c,R]],_bc_curve_arc([c+R,R],R,180,90));
function _bc_glass_dimensions(q) = q[0]=="gp" ? _bc_gp_dimensions(q[1],q[2],q[3]) : _bc_gme21_dimensions(q[1]);
function _bc_glass_specs(type) =
    let(q=_bc_glass_selector(type),s=_bc_glass_dimensions(q),P=_bc_d(s,"pitch"),
        e=_bc_d(s,"root_d")/2,t=_bc_d(s,"thread_od")/2,H=_bc_d(s,"total_h"),
        p=_bc_glass_profile(s),S=_bc_d(s,"thread_start"),A=360,
        R=_bc_d(s,"lead_in_radius"),end=_bc_end_angles(e,t,[R,R]),
        ngap=S-_bc_max(p,1)-P*end[0]/360,
        body=_bc_glass_body(s),inside=_bc_glass_inside(s),bead=_bc_glass_bead(s),
        cp=_bc_standard_cap_profile(s,p),cr=t+.10,ct=cr+_bc_min(cp,0),capR=3,
        cends=_bc_end_angles(cr,ct,[capR,capR],true),ch=_bc_d(s,"cap_height"),
        ca=min(A,360*(ch-S+_bc_min(cp,1)-.15)/P-cends[1]),
        cg=S-_bc_max(cp,1)-P*cends[0]/360,
        neck=[["id",_bc_d(s,"id")],["root_d",2*e],["thread_od",2*t],
            ["support_anchor_z",len(bead)?_bc_d(s,"base_h"):undef],
            ["body_profile",_bc_from_top(body,H)],
            ["inside_profile",_bc_reverse(_bc_from_top(inside,H))],
            ["support_profile",_bc_from_top(bead,H)],
            ["tamper",false],["vents",false],
            ["profile",bottle_thread_profile(p,P)],["pitch",P],["starts",1],["turns",1],
            ["thread_phase",-A],["thread_top_gap",ngap],["lead_in_radius",R]],
        cap=[["thread_od",2*cr],["thread_depth",cr-ct],["height",ch],
            ["profile",bottle_thread_profile(cp,P,internal=true)],
            ["pitch",P],["starts",1],["turns",ca/360],["thread_phase",0],
            ["thread_top_gap",cg],["lead_in_radius",capR],["clearance",0]])
    assert(ngap>=0 && cg>=0 && ca>30,"\nGlass threading does not fit the selected neck/cap envelope.")
    assert(_bc_d(s,"family")!="gme21" || S-_bc_min(p,1)+P+P*end[1]/360<=_bc_d(s,"H")+1e-7,
           "\nGF316 thread extends below its H reference.")
    [["neck",neck],["cap",cap]];

// These supported wrappers use GPI sections; obsolete SP L/M choices are rejected.
function _bc_mason_type(diam,series,style) =
    assert(in_list(series,[450,460]),"\nMason wrappers support GPI 450 and 460. Use bottle_cap() or bottle_neck() with an identified threading name for other jars.")
    assert(is_undef(style) || (is_string(style) && !in_list(_bc_lower(style),["l","m"])),
           "\nGPI glass threads use drawing profiles A/B/C/D, not SP forms L/M.")
    str("gp",diam,"-",series,is_undef(style)?"":style);


// Recipe builders keep input choices distinct from computed rendering values.
function _bc_named_spec(type,kind) =
    let(pair=_bc_specs(type),s=struct_val(pair,kind))
    kind=="cap" ? struct_set(s,["mate_id",struct_val(struct_val(pair,"neck"),"id"),"wall",2]) : s;
// A builder is stricter than the legacy dimensional constructor. Required geometric
// choices are checked before the shared resolver can supply its legacy dimensions.
// Only neutral feature settings are materialized; live dependencies stay absent.
function _bc_require(s,keys,message) =
    assert(len([for(k=keys) if(_bc_has(s,k)) 1])>0,str("\n",message)) s;
function _bc_spec_definition(kind,s) =
    let(neck=kind=="neck",
        a=_bc_require(s,["pitch"],"pitch is required."),
        b=_bc_require(a,["turns","turn_angle"],"turns or turn_angle is required."),
        c=_bc_require(b,["thread_top_gap","thread_helix_offset"],"thread_top_gap or thread_helix_offset is required."),
        d=_bc_require(_bc_require(c,["lead_in1","lead_in_radius1"],"A lower lead_in or lead_in_radius is required."),
            ["lead_in2","lead_in_radius2"],"An upper lead_in or lead_in_radius is required."),
        e=_bc_require(d,["profile","flank_angle"],"profile or flank_angle is required."),
        f=neck ? _bc_require(e,["height","body_profile"],"height or body_profile is required.") :
                 _bc_require(e,["height"],"height is required."),
        g=neck ? (_bc_has(f,"body_profile")?f:_bc_require(f,["neck_od"],"neck_od is required without body_profile.")) :
                 _bc_require(f,["wall"],"wall is required."),
        h=neck ? _bc_require(g,["wall","id","inside_profile"],"wall, id, or inside_profile is required.") :
                 _bc_require(g,["clearance"],"clearance is required."),
        i=neck && !(_bc_has(h,"thread_reference_d") && _bc_has(h,"profile")) ?
            _bc_require(h,["root_d"],"root_d is required without a profile and thread_reference_d.") : h,
        j=neck ? _bc_require(i,["thread_od","profile"],"thread_od or profile is required.") : i,
        k=neck && !_bc_has(j,"body_profile") && _bc_get(j,"support_d",0)>_bc_get(j,"neck_od") ?
            _bc_require(j,["support_h"],"support_h is required for a projecting support ring.") : j,
        vents=_bc_get(k,"vents",false),
        q=neck && is_list(vents) && len(vents)>0 ?
            _bc_require(k,["vent_width"],"vent_width is required when vents are requested.") : k,
        neutral=concat([["starts",1],["left_handed",false],["thread_phase",0],["lead_in_shape","recession"]],
            neck ? concat(_bc_has(q,"body_profile")?[]:
                        [["support_d",0],["support_r",0],["support_chamfer",0],["lip_r",0],["lip_chamfer",0]],
                        [["base",0],["tamper",false],["vents",false]]) :
                   [["texture","none"]]))
    _bc_merge(neutral,q,neck?_bc_neck_groups():_bc_cap_groups());
function _bc_build_spec(kind,type,args,spec) =
    assert(!_bc_has(_bc_list(spec),"round_supp"),
           "\nUse support_r=\"auto\" or support_r=[0,\"auto\"] in a neck specification.")
    let(keys=kind=="cap"?_bc_ckeys():_bc_nkeys(),groups=kind=="cap"?_bc_cap_groups():_bc_neck_groups(),
        base=is_undef(type)?[]:_bc_named_spec(type,kind),
        inherited=_bc_common(_bc_list(spec),base,keys,groups),
        result=_bc_spec_definition(kind,_bc_common(args,inherited,keys,groups)),
        // A named cap with unchanged threading gets a height diagnostic, not advice
        // to redefine its threads. A customized threading retains generic validation.
        fixed_thread=kind=="cap" && is_def(type) &&
            len([for(k=["pitch","starts","turns","turn_angle","thread_od","neck_od","thread_depth",
                        "profile","flank_angle","lead_in","lead_in_radius","thread_top_gap",
                        "thread_helix_offset","thread_reference_d"])
                if(_bc_get(result,k)!=_bc_get(base,k)) 1])==0,
        named_height=fixed_thread?_bc_get(base,"height"):undef,
        $slop=0,
        checked=kind=="cap"?_bc_resolve_cap([],result,named_height=named_height):_bc_resolve_neck([],result))
    assert(len(checked)>0,"\nThe bottle specification could not be resolved.") result;

// Shift a bottom-to-top path, extending it with a constant radius or slicing at the new bottom.
function _bc_rebase_path(p,delta,radius=undef) = delta==0 ? p : delta>0 ?
    let(r=default(radius,p[0].x))
    _bc_dedup(concat([[r,0],[r,delta]],[for(v=p) v+[0,delta]])) :
    let(cut=-delta,
        at=[for(v=p) if(abs(v.y-cut)<1e-9) v.x],
        r=len(at)?last(at):_bc_body_r(p,cut))
    assert(cut<p[len(p)-1].y,"\nThe base reduction must leave a positive neck height.")
    _bc_dedup(concat([[r,0]],[for(v=p) if(v.y>cut+1e-9) v+[0,delta]]));

// Clip a closed radial/axial feature against the new bottom plane.
function _bc_clip_feature(p,delta) = len(p)==0 ? [] :
    let(q=[for(v=p) v+[0,delta]])
    delta>=0 ? q : _bc_max(q,1)<=0 ? [] :
    let(clipped=_bc_dedup([for(i=[0:len(q)-1]) let(a=q[posmod(i-1,len(q))],b=q[i]) each
        concat((a.y<0)!=(b.y<0)?[[a.x+(b.x-a.x)*(-a.y)/(b.y-a.y),0]]:[], b.y>=0?[b]:[])]),
        clean=len(clipped)>1 && norm(clipped[0]-last(clipped))<1e-9 ?
            [for(i=[0:len(clipped)-2]) clipped[i]] : clipped)
    len(clean)<3 ? [] : clean;

// Adjust only the bottom of the resolved neck; dimensions measured from the mouth stay fixed.
// Keep the original faceting and vent dimensions so the unchanged upper features render identically.
function _bc_adjust_neck(r,delta) = delta==0 ? r :
    let(h=_bc_get(r,"_height")+delta,bot=_bc_get(r,"_thread_bottom")+delta)
    assert(h>0 && bot>=-1e-7,"\nbase would cut into the threading or remove the neck.")
    let(integral=_bc_get(r,"_integral_ring"),
        body=_bc_rebase_path(_bc_get(r,"_body"),delta,integral?_bc_get(r,"neck_od")/2:undef),
        inside=_bc_rebase_path(_bc_get(r,"_inside"),delta),
        support=_bc_clip_feature(_bc_get(r,"_support_poly"),delta),
        tamper=_bc_clip_feature(_bc_get(r,"_tamper"),delta),
        z=_bc_get(r,"_support"),
        remains=integral?_bc_get(r,"support_h")+delta>0:
            len(support)>=3 && max([for(v=support) v.x-_bc_body_r(body,v.y)])>1e-7,
        datum=is_def(z) && remains?max(0,z+delta):undef,
        extent=max(_bc_get(r,"thread_od"),2*_bc_max(body,0),len(support)?2*_bc_max(support,0):0,
                   len(tamper)?2*_bc_max(tamper,0):0))
    struct_set(struct_remove(r,"_support_profile"),["base",delta,"_height",h,"_body",body,"_inside",inside,
        "_support_poly",support,"_tamper",tamper,"_support",datum,
        "_thread_z",_bc_get(r,"_thread_z")+delta,
        "_thread_bottom",bot,"_thread_top",_bc_get(r,"_thread_top")+delta,
        "_bottom_od",2*body[0].x,"_bottom_id",2*inside[0].x,"_extent_d",extent]);
function _bc_adapter_end(neck,cap,index) =
    assert(num_defined([neck,cap])==1,str("\nSelect exactly one of neck",index," and cap",index,"."))
    let(isneck=is_def(neck),x=isneck?neck:cap,
        s=is_string(x)?(isneck?bottle_neck_spec(x):bottle_cap_spec(x)):x)
    isneck?_bc_resolve_neck([],s):_bc_resolve_cap([],s);
function _bc_adapter_hole(r,hole,index) =
    let(neck=_bc_get(r,"_kind")=="neck",d=default(hole,
        neck?_bc_get(r,"_bottom_id"):_bc_get(r,"mate_id")),limit=neck?_bc_get(r,"_bottom_id"):_bc_get(r,"id"))
    assert(_bc_positive(d),str("\nEnd ",index," needs a positive passage_d",index,
        neck?".":" or mate_id in its cap specification."))
    assert(d<=limit+1e-7,str("\npassage_d",index," must not exceed the end interior diameter (",limit,").")) d;
function _bc_adapter_base_id(r,hole) = _bc_get(r,"_kind")=="neck" ? _bc_get(r,"_bottom_id") :
    _bc_get(r,"top_wall")==0 ? _bc_get(r,"id") : hole;
function _bc_adapter_plan(r1,r2,taper,max_wall,hole1,hole2,lead) =
    assert(_bc_nonnegative(taper),"\ntransition must be nonnegative.")
    let(lead=_bc_pair(lead))
    assert(len(lead)==2 && _bc_nonnegative(lead[0]) && _bc_nonnegative(lead[1]),
           "\nextension must be a nonnegative length or a pair of nonnegative lengths.")
    assert(is_undef(max_wall) || _bc_positive(max_wall),"\nmax_wall must be positive.")
    let(L=taper+lead[0]+lead[1],
        h1=_bc_get(r1,"_height"),h2=_bc_get(r2,"_height"),H=h1+h2+L,
        d1=_bc_adapter_hole(r1,hole1,1),d2=_bc_adapter_hole(r2,hole2,2),
        od1=_bc_get(r1,"_bottom_od"),od2=_bc_get(r2,"_bottom_od"),
        out1=is_undef(max_wall)?od1/2:min(od1/2,d1/2+max_wall),
        out2=is_undef(max_wall)?od2/2:min(od2/2,d2/2+max_wall),
        material1=_bc_adapter_base_id(r1,d1),material2=_bc_adapter_base_id(r2,d2),
        cut1=_bc_get(r1,"_kind")=="cap"?_bc_get(r1,"top_wall"):0,
        cut2=_bc_get(r2,"_kind")=="cap"?_bc_get(r2,"top_wall"):0,
        section1=taper>0 || lead[0]>0, section2=taper>0 || lead[1]>0,
        // When one section has zero length, the other section meets that end directly.
        join_out1=section1?2*out1:2*out2, join_out2=section2?2*out2:2*out1,
        join_id1=section1?d1:d2, join_id2=section2?d2:d1,
        z1=-H/2+h1,z2=z1+L)
    assert(d1<od1 && d2<od2,"\nAdapter passages must leave material at both ends.")
    assert(L>0 || (abs(d1-material1)<1e-7 && abs(d2-material2)<1e-7),
           "\nA reduced passage in a neck or open cap sleeve needs positive connector length for its shoulder.")
    assert(L>0 || min(od1,od2)>max(material1,material2),
           "\nThe end rims do not overlap at zero connector length. Use a positive transition or extension.")
    assert(L==0 || (min(od1,join_out1)>max(material1,join_id1) &&
                   min(od2,join_out2)>max(material2,join_id2)),
           "\nThe connector must reach solid material at each end. Increase max_wall or omit it to match the end exteriors.")
    assert(taper>0 || !section1 || !section2 || min(2*out1,2*out2)>max(d1,d2),
           "\nThe connector cross sections do not overlap at the step. Use a positive transition or increase max_wall.")
    assert(L==0 || section1 || abs(d1-material1)<1e-7 || abs(d1-d2)<1e-7,
           "\nA reduced passage at end 1 needs a positive transition or bottom extension, or equal passage diameters.")
    assert(L==0 || section2 || abs(d2-material2)<1e-7 || abs(d1-d2)<1e-7,
           "\nA reduced passage at end 2 needs a positive transition or top extension, or equal passage diameters.")
    [["height",H],["z1",z1],["z2",z2],["length",L],["taper",taper],["lead",lead],
     ["hole1",d1],["hole2",d2],["out1",out1],["out2",out2],["cut1",cut1],["cut2",cut2]];
module _bc_adapter_part(r,orient) {
    if(_bc_get(r,"_kind")=="neck") _bc_neck(r,BOTTOM,0,orient);
    else _bc_cap(r,BOTTOM,0,orient);
}
module _bc_join_adapter(r1,r2,p,anchor,spin,orient) {
    H=_bc_get(p,"height");z1=_bc_get(p,"z1");z2=_bc_get(p,"z2");L=_bc_get(p,"length");
    a=_bc_get(p,"out1");b=_bc_get(p,"out2");d1=_bc_get(p,"hole1");d2=_bc_get(p,"hole2");
    cut1=_bc_get(p,"cut1");cut2=_bc_get(p,"cut2");lead=_bc_get(p,"lead");taper=_bc_get(p,"taper");
    zt1=z1+lead[0];zt2=taper==0?zt1:z2-lead[1];
    $fn=max(_bc_thread_fn(r1),_bc_thread_fn(r2));
    attachable(anchor,spin,orient,h=H,d=max(_bc_get(r1,"_extent_d"),_bc_get(r2,"_extent_d")),
        anchors=[named_anchor("end1",[0,0,-H/2],DOWN),named_anchor("end2",[0,0,H/2],UP),
                 named_anchor("connector1",[0,0,z1],DOWN),named_anchor("connector2",[0,0,z2],UP)]) {
        difference() {
            union() {
                up(z1) _bc_adapter_part(r1,DOWN);
                up(z2) _bc_adapter_part(r2,UP);
                if(L>0) rotate_extrude(convexity=10) polygon(_bc_dedup(
                    // A zero-length section has no solid of its own. Avoid a spurious flange at that end.
                    taper==0 && lead[0]==0 ? [[0,z1],[b,z1],[b,z2+.01],[0,z2+.01]] :
                    taper==0 && lead[1]==0 ? [[0,z1-.01],[a,z1-.01],[a,z2],[0,z2]] :
                    [[0,z1-.01],[a,z1-.01],[a,zt1],[b,zt2],[b,z2+.01],[0,z2+.01]]));
            }
            rotate_extrude(convexity=10) polygon(_bc_dedup([
                [0,z1-cut1-.02],[d1/2,z1-cut1-.02],[d1/2,zt1],
                [d2/2,zt2],[d2/2,z2+cut2+.02],[0,z2+cut2+.02]]));
        }
        children();
    }
}

// Frozen private dependencies of the retiring adapters. Keep their geometry and quirks.
module _bc_legacy_bottle_neck(
    wall,
    neck_d = 26.19,
    id = 21.74,
    thread_od = 27.4,
    height = 17,
    support_d = 33,
    pitch = 2.7,
    round_supp = false,
    anchor = "support-ring",
    spin = 0,
    orient = UP
) {
    inner_d = id;
    neck_d = neck_d;
    supp_d = max(neck_d, support_d);
    thread_pitch = pitch;
    flank_angle = 15;
   
    diamMagMult = neck_d / 26.19;
    heightMagMult = height / 17.00;

    assert(all_nonnegative([support_d]),"\nsupport_d must be a nonnegative number.");
    sup_r = 0.30 * (heightMagMult > 1 ? heightMagMult : 1);
    support_r = floor(((supp_d == neck_d) ? sup_r : min(sup_r, (supp_d - neck_d) / 2)) * 5000) / 10000;
    support_rad = (wall == undef || !round_supp) ? support_r :
        min(support_r, floor((supp_d - (inner_d + 2 * wall)) * 5000) / 10000);
        //Too small of a radius causes errors with the arc; this limits granularity to .0001mm
    support_width = max(heightMagMult,1) * sign(support_d);
    roundover = 0.58 * diamMagMult;
    lip_roundover_r = (roundover > (neck_d - inner_d) / 2) ? 0 : roundover;
    h = height + support_width;
    threadbase_d = neck_d - 0.8 * diamMagMult;

    $fn = segs(33 / 2);
    thread_h = (thread_od - threadbase_d) / 2;
    anchors = [
        named_anchor("support-ring", [0, 0, 0 - h / 2])
    ];
    attachable(anchor, spin, orient, d = neck_d, l = h, anchors = anchors) {
        down(h / 2) {
            rotate_extrude(convexity = 10) {
                polygon(turtle(
                    state = [inner_d / 2, 0], (supp_d != neck_d) ? [
                        "untilx", supp_d / 2 - ((round_supp) ? support_rad : 0),
                        "arcleft", ((round_supp) ? support_rad : 0), 90,
                        "untily", support_width - support_rad,
                        "arcleft", support_rad, 90,
                        "untilx", neck_d / 2,
                        "right", 90,
                        "untily", h - lip_roundover_r,
                        "arcleft", lip_roundover_r, 90,
                        "untilx", inner_d / 2
                    ] : [
                        "untilx", supp_d / 2 - ((round_supp) ? support_rad : 0),
                        "arcleft", ((round_supp) ? support_rad : 0), 90,
                        "untily", h - lip_roundover_r,
                        "arcleft", lip_roundover_r, 90,
                        "untilx", inner_d / 2
                    ]
                ));
            }
            up(h - pitch / 2 - lip_roundover_r) {
                difference() {
                    thread_helix(
                        d = threadbase_d - 0.1 * diamMagMult,
                        pitch = thread_pitch,
                        thread_depth = thread_h + 0.1 * diamMagMult,
                        flank_angle = flank_angle,
                        turns = (height - pitch - lip_roundover_r) * .6167 / pitch,
                        lead_in = -thread_h * 2,
                        anchor = TOP
                    );
                    zrot_copies(rots = [90, 270]) {
                        zrot_copies(rots = [-28, 28], r = threadbase_d / 2) {
                            prismoid(
                                [20 * heightMagMult, 1.82 * diamMagMult],
                                [20 * heightMagMult, 1.82 * diamMagMult * .6 + 2 * sin(29) * thread_h],
                                h = thread_h + 0.1 * diamMagMult,
                                anchor = BOT,
                                orient = RIGHT
                            );
                        }
                    }
                }
            }
        }
        children();
    }
}

module _bc_legacy_bottle_cap(
    wall = 2,
    texture = "none",
    height,
    thread_depth,
    thread_od,
    tolerance = 0.2,
    neck_od,
    flank_angle = 15,
    pitch = 2.7,
    anchor = BOTTOM,
    spin = 0,
    orient = UP
) {
    $fn = segs(33 / 2);
    dummy = assert(num_defined([thread_od,neck_od,thread_depth])==2, "\nMust define exactly two of thread_od, neck_od and thread_depth.")
            assert(is_def(thread_depth) || (all_positive([neck_od,thread_od]) && thread_od>neck_od), "\nthread_od must be larger than neck_od.")
            assert(is_undef(thread_depth) || all_positive([thread_depth,first_defined([neck_od,thread_od])]), "\nthread_depth, and neck_od/thread_od must be positive.");
    thread_depth = !is_undef(thread_depth) ? thread_depth : (thread_od - neck_od)/2;
    neck_od = !is_undef(neck_od) ? neck_od : thread_od-2*thread_depth;
    thread_od = !is_undef(thread_od) ? thread_od : neck_od+2*thread_depth;
    threadOuterDTol = thread_od + 2*tolerance;
    w = threadOuterDTol + 2 * wall;
    hh = height + wall;
    neckOuterDTol = neck_od + 2 * tolerance;

    diamMagMult = (w > 32.58) ? w / 32.58 : 1;
    heightMagMult = (height > 11.2) ? height / 11.2 : 1;

    anchors = [
        named_anchor("inside-top", [0, 0, -(hh / 2 - wall)])
    ];
    attachable(anchor, spin, orient, d = w, l = hh, anchors = anchors) {
        down(hh / 2) {
            difference() {
                _tex_cyl(w, hh, texture, BOTTOM, "generic_bottle_cap");
                up(wall) cyl(d = threadOuterDTol, h = hh, anchor = BOTTOM);
            }
            up(wall + pitch / 2) {
                thread_helix(d = neckOuterDTol+.02, pitch = pitch, thread_depth = thread_depth+.01, flank_angle = flank_angle,
                    turns = ((height - pitch) / pitch), lead_in = -thread_depth, internal = true, anchor = BOTTOM);
            }
        }
        children();
    }
}


// Section: Legacy Adapters
//   To improve flexibility and usability, these adapter modules have been replaced by {{bottle_adapter()}},
//   and will be removed in July 2027.  The legacy modules list the top first and the bottom second, so
//   when translating them the first adapter listed becomes end 2 for {{bottle_adapter()}} and the second listed
//   end becomes end 1.  
//   .
//   Legacy call | New bottom | New top
//   ----------- | -------------- | --------------
//   bottle_adapter_neck_to_cap | `cap1` from old cap arguments | `neck2` from old neck arguments
//   bottle_adapter_cap_to_cap | `cap1` from old end 2 | `cap2` from old end 1
//   bottle_adapter_neck_to_neck | `neck1` from old end 2 | `neck2` from old end 1
//   .
//   Legacy parameter | Migration
//   ---------------- | ---------
//   d | `transition = d - 2 * min(taper_lead_in, d/2)`.
//   `taper_lead_in` | `extension = min(taper_lead_in, d/2)` at each end.
//   `cap_h`, `cap_h1`, `cap_h2` | `height` in the corresponding bottle_cap_spec()
//   `cap_thread_depth`, `cap_thread_depth1`, `cap_thread_depth2` | `thread_depth` in that cap specification
//   `cap_neck_od`, `cap_neck_od1`, `cap_neck_od2` | `neck_od` in that cap specification
//   `cap_thread_pitch`, `cap_thread_pitch1`, `cap_thread_pitch2` | `pitch` in that cap specification
//   `cap_thread_taper` | `flank_angle` in the cap specification
//   `cap_wall` | `wall` and `top_wall` in the cap specification
//   `texture` | Apply to each cap specification
//   `tolerance` | `clearance` in each cap specification
//   `neck_d`, `neck_od1`, `neck_od2` | `neck_od` in the neck specification
//   `neck_id`, `neck_id1`, `neck_id2` (neck ends) | `id` in the neck specification
//   `neck_thread_od`, `thread_od1`, `thread_od2` | `thread_od` in the neck specification
//   `neck_h`, `height1`, `height2` | `height` in the neck specification
//   `neck_thread_pitch`, `thread_pitch1`, `pitch2` | `pitch` in the neck specification
//   `neck_support_od`, `support_od1`, `support_od2` | `support_d` in the neck specification
//   `cap_neck_id` (mixed adapter) | `passage_d1`
//   `wall` (neck-containing adapters) | Connector `max_wall`; check the support-ring outline separately
//   `wall` (cap-to-cap) | `wall` and `top_wall` in both cap specifications; choose connector `max_wall` separately
//   `neck_id` (cap-to-cap) | This argument was ignored. Set `passage_d1` and `passage_d2` explicitly.
//   .
//   Some of the old connector characteristics different somewhat from the new ones.  The converisons
//   should produce a comparable, but not necessariliy identical part.  
// Subsection: Migration Examples
//   These examples translate dimensions and preserve which end faces the top and bottom.  In the new
//   module, the geometry of the parts is entirely contained in the end specifications and
//   `passage_d1` and `passage_d2` control only the adapter passage.
//   .
//   **Neck to cap**
//   ```scad
//   // Previous call: bottle_adapter_neck_to_cap(d=8);
//   // Preserve the dimensional intent. The new generic threads and connector
//   // are not claimed to be an exact geometric copy of the retiring implementation.
//   c = bottle_cap_spec(wall=2,height=11.2,neck_od=25.5,thread_depth=1.6,
//       pitch=2.7,clearance=.2,mate_id=21.4,
//       flank_angle=15, turns=1, thread_top_gap=.5, lead_in=-1);
//   n = bottle_neck_spec(neck_od=24.8,id=21.4,thread_od=27.6,height=17,
//       support_d=31.5,pitch=2.7,
//       root_d=24.8, flank_angle=15, lead_in=-2, thread_top_gap=.5, turns=1, support_h=1, support_r=[0,"auto"]);
//   bottle_adapter(cap1=c,neck2=n,transition=8);
//   ```
//   .
//   **Cap to cap**
//   ```scad
//   // Previous call: bottle_adapter_cap_to_cap(d=8,cap_neck_od2=32);
//   // The old first cap was above the second, so reverse their end numbers.
//   a = bottle_cap_spec(wall=2,height=11.2,neck_od=25.5,thread_depth=1.6,
//       pitch=2.7,clearance=.2,
//       flank_angle=15, turns=1, thread_top_gap=.5, lead_in=-1);
//   b = bottle_cap_spec(spec=a,neck_od=32,thread_depth=1.6);
//   // The old neck_id argument was ignored; its computed passage was 23.9 mm.
//   bottle_adapter(cap1=b,cap2=a,transition=8,passage_d1=23.9,passage_d2=23.9);
//   ```
//   .
//   **Neck to neck**
//   ```scad
//   // Previous call: bottle_adapter_neck_to_neck(d=8,neck_od2=30,
//   //     neck_id2=26,thread_od2=32,support_od2=35);
//   a = bottle_neck_spec(neck_od=24.8,id=21.4,thread_od=27.6,height=17,
//       support_d=33,pitch=2.7,
//       root_d=24.8, flank_angle=15, lead_in=-2, thread_top_gap=.5, turns=1, support_h=1, support_r=[0,"auto"]);
//   b = bottle_neck_spec(neck_od=30,id=26,thread_od=32,height=17,
//       support_d=35,pitch=2.7,
//       root_d=30, flank_angle=15, lead_in=-2, thread_top_gap=.5, turns=1, support_h=1, support_r=[0,"auto"]);
//   bottle_adapter(neck1=b,neck2=a,transition=8);
//   ```

// Module: bottle_adapter_neck_to_cap()
// Synopsis: Creates a legacy bottle adapter.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_adapter_neck_to_cap(...) [ATTACHMENTS];
// Description:
//   Creates the original adapter geometry. This module is deprecated and will be removed in July 2027.
//   Use {{bottle_adapter()}}. See the BOSL2 wiki for migration help.
//   The Legacy Adapters tables above map end parameters and record preserved quirks.
// Arguments:
//   wall = Maximum radial connector thickness; omission matches the end exteriors. Also controls support rounding.
//   texture = Cap `texture`. Default: "none"
//   cap_wall = Cap side and top thickness. Default: 2
//   cap_h = Cap interior `height`. Default: 11.2
//   cap_thread_depth = Cap thread depth. Default: 1.6
//   tolerance = Cap radial clearance. Default: 0.2
//   cap_neck_od = Cap nominal thread-tip diameter. Default: 25.5
//   cap_neck_id = Passage through the cap top. Default: `neck_id`
//   cap_thread_taper = Cap flank angle. Default: 15
//   cap_thread_pitch = Cap `pitch`. Default: 2.7
//   neck_d = Neck body diameter. Default: 24.8
//   neck_id = Neck interior diameter. Default: 21.4
//   neck_thread_od = Nominal neck thread diameter. Default: 27.6
//   neck_h = Neck height above `support`. Default: 17
//   neck_thread_pitch = Neck `pitch`. Default: 2.7
//   neck_support_od = Support ring diameter; 0 requests none. Automatic enlargement can occur at d=0.
//   d = Back-plane separation. Default: 0
//   taper_lead_in = Straight connector portion at each end. Default: 0
//   anchor = Overall attachment `anchor`. Default: CENTER
//   spin = Overall Z rotation. Default: 0
//   orient = Neck direction. Default: UP
// Example:
//   bottle_adapter_neck_to_cap();
module bottle_adapter_neck_to_cap(
    wall,
    texture = "none",
    cap_wall = 2,
    cap_h = 11.2,
    cap_thread_depth = 1.6,
    tolerance = 0.2,
    cap_neck_od = 25.5,
    cap_neck_id,
    cap_thread_taper = 15,
    cap_thread_pitch = 2.7,
    neck_d = 24.8,
    neck_id = 21.4,
    neck_thread_od = 27.6,
    neck_h = 17,
    neck_thread_pitch = 2.7,
    neck_support_od,
    d = 0,
    taper_lead_in = 0, anchor=CENTER, spin=0, orient=UP
) {
    echo("WARNING: bottle_adapter_neck_to_cap() is deprecated and will be removed in July 2027. Use bottle_adapter(). See the BOSL2 wiki for migration help.");

    cap_od = cap_neck_od + 2*(cap_thread_depth - 0.8) + 2 * tolerance;
    neck_support_od = (neck_support_od == undef || (d == 0 && neck_support_od < cap_od)) ? cap_od+2*cap_wall
                    : neck_support_od;
    cap_neck_id = default(cap_neck_id,neck_id);
    wall = default(wall, neck_support_od + neck_d + cap_od + neck_id - 2*tolerance);

    $fn = segs(33 / 2);
    wallt1 = min(wall, (max(neck_support_od, neck_d) - neck_id) / 2);
    wallt2 = min(wall, (cap_od + 2 * cap_wall - cap_neck_id) / 2);

    top_h = neck_h + max(1,neck_h/17)*sign(neck_support_od);
    bot_h = cap_h + cap_wall;
    attachable(anchor=anchor,orient=orient,spin=spin, r=max([neck_id/2+wallt1, cap_neck_id/2+wallt2, neck_support_od/2]), h=top_h+bot_h+d) {
      zmove((bot_h-top_h)/2)
        difference(){
            union(){
                up(d / 2) {
                    _bc_legacy_bottle_neck(neck_d = neck_d,
                        id = neck_id,
                        thread_od = neck_thread_od,
                        height = neck_h,
                        support_d = neck_support_od,
                        pitch = neck_thread_pitch,
                        round_supp = ((wallt1 < (neck_support_od - neck_id) / 2) && (d > 0 || neck_support_od > (cap_thread_od + 2 * (cap_wall + tolerance)))),
                        wall = (d > 0) ? wallt1 : min(wallt1, ((cap_od + 2 * (cap_wall) - neck_id) / 2))
                    );
                }
                if (d != 0) {
                    rotate_extrude(){
                        polygon(points = [
                            [0, d / 2],
                            [neck_id / 2 + wallt1, d / 2],
                            [neck_id / 2 + wallt1, d / 2 - taper_lead_in],
                            [cap_neck_id / 2 + wallt2, taper_lead_in - d / 2],
                            [cap_neck_id / 2 + wallt2, -d / 2],
                            [0, -d / 2]
                        ]);
                    }
                }
                down(d / 2){
                    _bc_legacy_bottle_cap(wall = cap_wall,
                        texture = texture,
                        height = cap_h,
                        thread_depth = cap_thread_depth,
                        tolerance = tolerance,
                        neck_od = cap_neck_od,
                        flank_angle = cap_thread_taper,
                        orient = DOWN,
                        pitch = cap_thread_pitch
                    );
                }
            }
            rotate_extrude() {
                polygon(points = [
                    [0, d / 2 + 0.1],
                    [neck_id / 2, d / 2],
                    [neck_id / 2, d / 2 - taper_lead_in],
                    [cap_neck_id / 2, taper_lead_in - d / 2],
                    [cap_neck_id / 2, -d / 2 - cap_wall],
                    [0, -d / 2 - cap_wall - 0.1]
                ]);
            }
        }
      children();
    }
}

function bottle_adapter_neck_to_cap(
    wall, texture, cap_wall, cap_h, cap_thread_depth1,
    tolerance, cap_neck_od, cap_neck_id, cap_thread_taper,
    cap_thread_pitch, neck_d, neck_id, neck_thread_od,
    neck_h, neck_thread_pitch, neck_support_od, d, taper_lead_in
) = no_fuction("bottle_adapter_neck_to_cap");

// Module: bottle_adapter_cap_to_cap()
// Synopsis: Creates a legacy bottle adapter.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_adapter_cap_to_cap(...) [ATTACHMENTS];
// Description:
//   Creates the original adapter geometry. This module is deprecated and will be removed in July 2027.
//   Use {{bottle_adapter()}}. See the BOSL2 wiki for migration help.
//   The Legacy Adapters tables above map end parameters and record preserved quirks.
// Arguments:
//   wall = Shared cap side and top thickness and connector sizing. Default: 2
//   texture = Shared cap `texture`. Default: "none"
//   cap_h1 = Upper cap interior `height`. Default: 11.2
//   cap_thread_depth1 = Upper cap thread depth. Default: 1.6
//   tolerance = Shared cap radial clearance. Default: 0.2
//   cap_neck_od1 = Upper cap nominal thread-tip diameter. Default: 25.5
//   cap_thread_pitch1 = Upper cap `pitch`. Default: 2.7
//   cap_h2 = Lower cap interior `height`. Default: `cap_h1`
//   cap_thread_depth2 = Lower cap thread depth. Default: `cap_thread_depth1`
//   cap_neck_od2 = Lower cap nominal thread-tip diameter. Default: `cap_neck_od1`
//   cap_thread_pitch2 = Lower cap `pitch`. Default: `cap_thread_pitch1`
//   d = Back-plane separation. Default: 0
//   neck_id = Ignored. The passage is calculated from the two cap dimensions.
//   taper_lead_in = Straight connector portion at each end, clipped to d/2. Default: 0
//   anchor = Overall attachment `anchor`. Default: CENTER
//   spin = Overall Z rotation. Default: 0
//   orient = Upper cap opening direction. Default: UP
// Example:
//   bottle_adapter_cap_to_cap();
module bottle_adapter_cap_to_cap(
    wall = 2,
    texture = "none",
    cap_h1 = 11.2,
    cap_thread_depth1 = 1.6,
    tolerance = 0.2,
    cap_neck_od1 = 25.5,
    cap_thread_pitch1 = 2.7,
    cap_h2,
    cap_thread_depth2,
    cap_neck_od2,
    cap_thread_pitch2,
    d = 0,
    neck_id,
    taper_lead_in = 0, anchor=CENTER, spin,orient
) {
    echo("WARNING: bottle_adapter_cap_to_cap() is deprecated and will be removed in July 2027. Use bottle_adapter(). See the BOSL2 wiki for migration help.");

    cap_h2 = default(cap_h2,cap_h1);
    cap_thread_depth2 = default(cap_thread_depth2,cap_thread_depth1);
    cap_neck_od2 = default(cap_neck_od2,cap_neck_od1);
    cap_thread_pitch2 = default(cap_thread_pitch2,cap_thread_pitch1);
    taper_lead_in = (d >= taper_lead_in * 2) ? taper_lead_in : d / 2;

    neck_id = min(cap_neck_od1 - cap_thread_depth1, cap_neck_od2-cap_thread_depth2);

    top_h = cap_h1+wall;
    bot_h = cap_h2+wall;

    cap_od1 = cap_neck_od1 + 2*(cap_thread_depth1 - 0.8) + 2 * tolerance;   // WTF; Engineered for consistency with old code, but
    cap_od2 = cap_neck_od2 + 2*(cap_thread_depth2 - 0.8) + 2 * tolerance;   // WTF; Engineered for consistency with old code, but 

    $fn = segs(33 / 2);
    attachable(anchor=anchor,spin=spin,orient=orient, h=top_h+bot_h+d, d=max(cap_od1,cap_od2)+2*wall){
      zmove((bot_h-top_h)/2)
        difference(){
          union(){
              up(d / 2){
                  _bc_legacy_bottle_cap(
                      orient = UP,
                      wall = wall,
                      texture = texture,
                      height = cap_h1,
                      thread_depth = cap_thread_depth1,
                      tolerance = tolerance,
                      neck_od = cap_neck_od1,
                      pitch = cap_thread_pitch1
                  );
              }
              if (d != 0) {
                  rotate_extrude() {
                      polygon(points = [
                          [0, d / 2],
                          [cap_od1 / 2 + wall, d / 2],
                          [cap_od1 / 2 + wall, d / 2 - taper_lead_in],
                          [cap_od2 / 2 + wall, taper_lead_in - d / 2],
                          [cap_od2 / 2 + wall, -d / 2],
                          [0, -d / 2]
                      ]);
                  }
              }
              down(d / 2){
                  _bc_legacy_bottle_cap(
                      orient = DOWN,
                      wall = wall,
                      texture = texture,
                      height = cap_h2,
                      thread_depth = cap_thread_depth2,
                      tolerance = tolerance,
                      neck_od = cap_neck_od2,
                      pitch = cap_thread_pitch2
                  );
              }
          }
          rotate_extrude() {
                  polygon(points = [
                      [0, wall + d / 2 + 0.1],
                      [neck_id / 2, wall + d / 2],
                      [neck_id / 2, wall + d / 2 - taper_lead_in],
                      [neck_id / 2, taper_lead_in - d / 2 - wall],
                      [neck_id / 2, -d / 2 - wall],
                      [0, -d / 2 - wall - 0.1]
                  ]);
              }
      }
      children();
    }
}

function bottle_adapter_cap_to_cap(
    wall, texture, cap_h1, cap_thread_od1, tolerance,
    cap_neck_od1, cap_thread_pitch1, cap_h2, cap_thread_od2,
    cap_neck_od2, cap_thread_pitch2, d, neck_id1, neck_id2, taper_lead_in
) = no_function("bottle_adapter_cap_to_cap");

// Module: bottle_adapter_neck_to_neck()
// Synopsis: Creates a legacy bottle adapter.
// SynTags: Geom
// Topics: Bottles, Threading
// Usage:
//   bottle_adapter_neck_to_neck(...) [ATTACHMENTS];
// Description:
//   Creates the original adapter geometry. This module is deprecated and will be removed in July 2027.
//   Use {{bottle_adapter()}}. See the BOSL2 wiki for migration help.
//   The Legacy Adapters tables above map end parameters and record preserved quirks.
// Arguments:
//   d = Back-plane separation. Default: 0
//   neck_od1 = Upper neck body diameter. Default: 24.8
//   neck_id1 = Upper neck interior diameter. Default: 21.4
//   thread_od1 = Upper neck nominal thread diameter. Default: 27.6
//   height1 = Upper neck `height` above `support`. Default: 17
//   support_od1 = Upper support ring diameter. Default: 33
//   thread_pitch1 = Upper neck `pitch`. Default: 2.7
//   neck_od2 = Lower neck body diameter. Default: `neck_od1`
//   neck_id2 = Lower neck interior diameter. Default: `neck_id1`
//   thread_od2 = Lower neck nominal thread diameter. Default: `thread_od1`
//   height2 = Lower neck `height` above `support`. Default: `height1`
//   support_od2 = Lower support ring diameter. Default: `support_od1`
//   pitch2 = Lower neck `pitch`. Default: `thread_pitch1`
//   taper_lead_in = Straight connector portion at each end, clipped to d/2. Default: 0
//   wall = Maximum radial connector thickness; omission matches end exteriors.
//   anchor = Overall attachment `anchor`. Default: CENTER
//   spin = Overall Z rotation. Default: 0
//   orient = Upper neck direction. Default: UP
// Example:
//   bottle_adapter_neck_to_neck();
module bottle_adapter_neck_to_neck(
    d = 0,
    neck_od1 = 24.8,
    neck_id1 = 21.4,
    thread_od1 = 27.6,
    height1 = 17,
    support_od1 = 33,
    thread_pitch1 = 2.7,
    neck_od2, neck_id2,
    thread_od2, height2,
    support_od2,  pitch2,
    taper_lead_in = 0, wall, anchor=CENTER, spin, orient
) {
    echo("WARNING: bottle_adapter_neck_to_neck() is deprecated and will be removed in July 2027. Use bottle_adapter(). See the BOSL2 wiki for migration help.");

    neck_od2 = (neck_od2 == undef) ? neck_od1 : neck_od2;
    neck_id2 = (neck_id2 == undef) ? neck_id1 : neck_id2;
    thread_od2 = (thread_od2 == undef) ? thread_od1 : thread_od2;
    height2 = (height2 == undef) ? height1 : height2;
    support_od2 = (support_od2 == undef) ? support_od1 : support_od2;
    pitch2 = (pitch2 == undef) ? thread_pitch1 : pitch2;
    wall = (wall == undef) ? support_od1 + support_od2 + neck_id1 + neck_id2 : wall;

    supprtOD2 = (d == 0 && support_od2 != 0) ? max(neck_od1, support_od2) : support_od2;
    supprtOD1 = (d == 0 && support_od1 != 0) ? max(neck_od2, support_od1) : support_od1;

    $fn = segs(33 / 2);
    wallt1 = min(wall, (max(supprtOD1, neck_od1) - neck_id1) / 2);
    wallt2 = min(wall, (max(supprtOD2, neck_od2) - neck_id2) / 2);

    taper_lead_in = (d >= taper_lead_in * 2) ? taper_lead_in : d / 2;

    top_h = height1 + max(1,height1/17)*sign(support_od1);
    bot_h = height2 + max(1,height2/17)*sign(support_od2);
    
    attachable(anchor=anchor,orient=orient,spin=spin, h=top_h+bot_h+d, d=max(neck_od1,neck_od2)){
      zmove((bot_h-top_h)/2)
      difference(){
          union(){
              up(d / 2){
                  _bc_legacy_bottle_neck(orient = UP,
                      neck_d = neck_od1,
                      id = neck_id1,
                      thread_od = thread_od1,
                      height = height1,
                      support_d = supprtOD1,
                      pitch = thread_pitch1,
                      round_supp = ((wallt1 < (supprtOD1 - neck_id1) / 2) || (support_od1 > max(neck_od2, support_od2) && d == 0)),
                      wall = (d > 0) ? wallt1 : min(wallt1, ((max(neck_od2, support_od2)) - neck_id1) / 2)
                  );
              }
              if (d != 0) {
                  rotate_extrude() {
                      polygon(points = [
                          [0, d / 2],
                          [neck_id1 / 2 + wallt1, d / 2],
                          [neck_id1 / 2 + wallt1, d / 2 - taper_lead_in],
                          [neck_id2 / 2 + wallt2, taper_lead_in - d / 2],
                          [neck_id2 / 2 + wallt2, -d / 2],
                          [0, -d / 2]
                      ]);
                  }
              }
              down(d / 2){
                  _bc_legacy_bottle_neck(orient = DOWN,
                      neck_d = neck_od2,
                      id = neck_id2,
                      thread_od = thread_od2,
                      height = height2,
                      support_d = supprtOD2,
                      pitch = pitch2,
                      round_supp = ((wallt2 < (supprtOD2 - neck_id2) / 2) || (support_od2 > max(neck_od1, support_od1) && d == 0)),
                      wall = (d > 0) ? wallt2 : min(wallt2, ((max(neck_od1, support_od1)) - neck_id2) / 2)
                  );
              }
          }
          if (neck_id1 != undef || neck_id2 != undef) {
              neck_id1 = (neck_id1 == undef) ? neck_id2 : neck_id1;
              neck_id2 = (neck_id2 == undef) ? neck_id1 : neck_id2;

              rotate_extrude() {
                  polygon(points = [
                      [0, d / 2],
                      [neck_id1 / 2, d / 2],
                      [neck_id1 / 2, d / 2 - taper_lead_in],
                      [neck_id2 / 2, taper_lead_in - d / 2],
                      [neck_id2 / 2, -d / 2],
                      [0, -d / 2]
                  ]);
              }
          }
      }
      children();
    }
}

function bottle_adapter_neck_to_neck(
    d, neck_od1, neck_id1, thread_od1, height1,
    support_od1, thread_pitch1, neck_od2, neck_id2,
    thread_od2, height2, support_od2,
    pitch2, taper_lead_in, wall
) = no_fuction("bottle_adapter_neck_to_neck");


