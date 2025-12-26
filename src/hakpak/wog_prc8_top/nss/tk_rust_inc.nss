// There really is quite a delay between the attack animation and the attack results.


// Oddities to document:
// Dual-wielders are subject to lose either weapon when hitting a rustie. (Can't
// tell which weapon hit.)

//:://////////////////////////////////////////////////
//:: tk_rust_inc
/*
  Include script for rust monster routines.
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////
/*
 * This comment documents some customizations that can be done. It's not
 * necessary to get rust monsters behaving like rust monsters.
 * To get rust monsters rusting properly:
    1) Give them their new skin item.
    2) Set their combat AI script to tk_rust_ai.
    3) Don't use any scripts from other systems (e.g. zep_rust_*)
 * The latter involves setting the local string X2_SPECIAL_COMBAT_AI_SCRIPT on
 * the creature to the name of the AI script.
 * To additionally get rust-monster-like behavior outside combat:
    4) OnBlocked      should be handled by tk_rust_blocked
    5) OnConversation should be handled by tk_rust_convo
    6) OnDamaged      should be handled by tk_rust_damaged
    7) OnHeartbeat    should be handled by tk_rust_hb
    8) OnPerception   should be handled by tk_rust_percept
 * The other events can be handled by the corresponding standard scripts.
 *
 *
 * METAL CONTENT
 * -------------
 * Items get rated based on the amount of metal in them. The more metal in an
 * item, the more a rust monster wants to eat it. For most items this is
 * calculated based on item weight and either the base item or the "material"
 * item properties. Special items, however, can override this calculation
 * through local variables on the items. (In fact, the calculation gets cached
 * in one of these local variables, so changing an item's "material" properties
 * might not result in a change to the calculated value.) The local variables
 * are as follows.
 *
 * RUST_CONTENT -- This local float holds the weight (in pounds) of iron
 *                 equivalent to the rustable metal in the object. To indicate
 *                 an item with no metal, set this to a negative value.
 *
 * RUST_PERCENT -- This local integer holds the percentage of the item's weight
 *                 that can be rusted. This overrides the check for base item
 *                 and material properties, but is ignored if RUST_CONTENT is
 *                 set. To indicate 0%, setthis to a negative value.
 *
 * The standard calculation is item weight (in pounds) times a scaling factor
 * that ranges from 0.0 to 1.0. Items without "material" properties have their
 * scaling factor based on the base item (and in the case of armor, the base
 * armor class). Items with a material property have a scaling factor that is
 * the average of the scaling factors for each present material. Ferrous metals
 * have a scaling factor of 1.0, precious metals 0.8, and non-metals 0.0.
 * Since "material" properties do not exist on standard items, I made a somewhat
 * arbitrary decision in deciding that small shields will be assumed to be made
 * of wood, while large and tower shields are assumed metal.
 *
 * REMEMBER: Only flag an object as metal if the destruction of the metal in the
 *           object should destroy the object. A door with metal hinges could be
 *           considered metal, but one whose only metal is purley decorative
 *           should not be.
 *
 * In addition, two flags on the module can be used to exempt items from rust.
 * By default, all items with metal can be rusted, but this might be a tad
 * undesirable if such an item is important to the plot. A combination of local
 * variables on the module and on items can change this behavior.
 *
 * RUST_EXEMPT_PLOT -- If this local integer on the module is set (non-zero),
 *                     then plot items will never be rusted by rust monsters.
 *
 * RUST_EXEMPT_FLAG -- If this local string on the module is set, then it holds
 *                     the name of a local integer that if set on an item will
 *                     prevent rust monsters from rusting that item.
 *
 * The "exempt flag" may be a bit confusing at first, but its purpose is to give
 * module builders a flexible way to specify plot-important items. This flexibility
 * is so that the plot flag can be used to make an item unsellable without making
 * it immune to rusting, yet still being able to make certain items immune to
 * rusting through a local integer on the item. By allowing the module to specify
 * the name of the local integer (the contents of TK_RUST_EXEMPT_FLAG), a module
 * builder can potentially use the same local integer for immunity to rust as for
 * other scripts that need to identify plot-important items.
 *
 *
 * Creatures can be flagged as being made of metal by setting item properties or
 * local variables on the creature skin item. In addition, the standard and CEP
 * metallic golem appearances are automatically flagged as metal (unless overriden
 * by item properties or local variables).
 * Metal creatures struck by a rust monster take 3d12 damage per hit die of the
 * rust monster, plus the rusty's constitution modifier. I could not find the damage
 * specified anywhere, but for a 5-HD rust monster this is about 9 times the
 * 3d6 damage from the D&D spell _rusting grasp_, and the hit of a rust monster
 * consumes 9 times the volume consumed by the spell. The con modifier seems
 * appropriate since it is supposed to affect this attack (normally via the
 * saving throw DC).
 * Iron golem attacking rust monster lies somewhere between "foolish" and "stupid".
 *
 *
 * Placeables and doors can also be flagged as metallic by using the
 * RUST_CONTENT local variables. (No placeables or doors are assumed metallic
 * otherwise.) RUST_PERCENT won't work since these objects have no intrinsic
 * weight. To simulate a placeable or door that is only partially metal (or that
 * is non-ferrous metal), set the local float RUST_CONSUMPTION on the object
 * to indicate the pounds of metal stripped from the object per round per hit
 * die of the feeding rust monster. The default is 10.0.
 */


//#include "x0_i0_walkway"  // Included via nw_i0_generic.
#include "nw_i0_generic"


// -----------------------------------------------------------------------------
// CONSTANTS
// -----------------------------------------------------------------------------


// The default weight fractions.
const float RUST_FRAC_FERROUS    = 1.0; // Ferrous metals.
const float RUST_FRAC_ALCHEMICAL = 0.9; // Silver-coated ferrous metals (alchemical silver).
const float RUST_FRAC_PRECIOUS   = 0.8; // Mundane non-ferrous metals.
const float RUST_FRAC_MAGICAL    = 0.5; // Magical non-ferrous metals (adamantine and mithral).
// Other defaults.
const float RUST_METAL_DETECT_RANGE  = 30.0;// Distance in meters within which metal can be scented.
const float RUST_THREAT_DETECT_RANGE = 10.0;// Distance in meters within which creatures can be scented.
const float RUST_GOLEM_WEIGHT = 1000.0;     // The "standard" weight of most metal golems. (Iron golems weigh twice this.)
const float RUST_DOOR_CONSUME = 5.0;        // The standard amount of metal taken from a door per round per hit die of the rust monster.
const float RUST_ITEM_CONSUME = 0.5;        // The standard amount of metal taken from an item per flurry per hit die of the rust monster.
const float RUST_PILE_BIAS = 2.0;           // Effective metal content of rust piles is multiplied by this
                                            // (so that rusties have a bias towards eating a prepared meal).
// Local variable names.
const string LV_METAL_CONTENT = "RUST_CONTENT";     // Local float on an object specifying the weight of rustable metal. Overrides all else. Can be used on placeables and doors.
const string LV_METAL_PERCENT = "RUST_PERCENT";     // Local float on an item specifying the percent of the item's weight that can be rusted.
const string LV_METAL_CONSUME = "RUST_CONSUMPTION"; // Local float on a placeable or door indicating how much metal is eaten per round per hit die of the rust monster.
const string LV_EXEMPT_FLAG   = "RUST_EXEMPT_FLAG"; // Local string on the module containing the name of a local integer on items.
const string LV_PLOT_FLAG     = "RUST_EXEMPT_PLOT"; // Local integer on the module indicating that plot items cannot be rusted.
// Internally used.
const string LV_RUST_TRACKING = "TK_RUST_Pursuing";   // Local variable tracking who/what the monster is tracking/pursuing.
const string LV_RUST_LOCK     = "TK_RUST_PursuitLock";// Local variable that keeps a lock on a target for a few rounds.
const string LV_BEST_METAL    = "TK_RUST_BestMetal";  // Local float used for internal tracking.
const string LV_BEST_TARGET   = "TK_RUST_BestMeal";   // Local object used for internal tracking.
const string LV_RUST_DAMAGED  = "TK_RUST_DamageTrack";// Local integer tracking the danger we're in.

// The rust piles left behind by the rusting process.
const string RUST_PILE_RESREF = "tk_rust_pile";
const string RUST_PILE_TAG    = "TK_RUST_PILE";

// Useful constant
const int SPELL_ATTACK = 603;   // A spell that is fake-cast to get an attack animation.


// -----------------------------------------------------------------------------
// PROTOTYPES
// -----------------------------------------------------------------------------


// UTILITIES

// Returns TRUE if oItem is magical. Well, if oItem is worth more than its
// base item alone. Usually that implies being magical.
// Behavior is undefined if oItem is not an item. Don't try it.
int IsItemMagical(object oItem);
// Make the caller walk through their waypoints or go to their post.
// Differs from WalkWayPoints() in that the caller will walk their waypoints
// even if there is a visible enemy. (Rust monsters don't care about enemies,
// only metal.)
void RustWalkWayPoints(int bRun=FALSE, float fPause=1.0);
// Sets the weight of oItem to within 2.5 pounds of fWeight.
// Assumes the base item of oItem weighs fBaseWeight pounds (0.5 is for misc
// items), and cannot produce a lower weight than the base item weight.
void SetItemWeight(object oItem, float fWeight, float fBaseWeight=0.5);


// METAL CONTENT FUNCTIONS

// Returns the fraction of (assumed) creature weight that should be counted as
// ferrous metal, based upon oCreature's appearance.
// (This is so that iron golems, for example, will be heavily targeted by rust monsters.)
// Returns 0.0 for non-creatures as well as creatures not made of metal.
float AppearanceToMetalScale(object oCreature);
// If oItem is a suit of armor/clothes, returns the fraction of item weight
// that should be considered (ferrous) metal.
// This will probably return 0.0 if oItem is not armor, but I'm not going
// to check that since I'll only call this for armor.
// Uses a .2da lookup (specifically parts_chest.2da).
float ArmorToMetalScale(object oItem);
// If oItem is a crafting base material, basic crafting component, or small
// crafting component (base items 109, 110, or 112), returns the fraction of
// item weight that should be considered (ferrous) metal.
// This is based on the end of the item's tag, so might not work so well for
// custom items.
float CraftToMetalScale(object oItem);
// Returns the amount of (ferrous) metal of which oCreature is composed.
// Returns 0.0 for creatures not primarily made of metal.
float GetCreatureMetal(object oCreature);
// Returns 1.0 if oItem's base item is typically made of metal, and 0.0 otherwise.
// Potentially returns other positive values to indicate items partially made of
// metal, made of non-ferrous metal, or made of more metal than the weight indicates.
// Exceptions: armor is judged based on base AC rather than base item and
//             creature skins are judged based on creature appearance.
float GetMetalScaleByBaseItem(object oItem);
// If oItem has "material" item properties, returns the fraction of item weight
// that should be considered (ferrous) metal.
// Otherwise, returns -1.0.
float GetMetalScaleByItemProp(object oItem);
// Returns the wieght of (ferrous) metal items carried by oContainer in its
// inventory (excludes equipped items for creatures).
// Be aware that there is a risk of TMI for the more extreme PC packrats.
// Do not call this if oContainer does not have inventory!
float GetInventoryMetal(object oContainer);
// Returns the metal content of the item oItem.
// If bStandardize is TRUE, this is expressed in pounds of iron.
// If bStandardize is FALSE, this simply returns a positive value iff oItem is metalic.
// NOTE: Converting to pounds of iron could change a positive value (indicating
//       metal) to zero (indicating no wieght; e.g. shurikens).
// NOTE: Items excluded from rusting (plot items?) are considered non-metal here.
float GetItemMetalContent(object oItem, int bStandardize=TRUE);
// Returns the weight of rustable metal on oObject, where oObject can be any
// type of object (although only creatures, doors, items, and placeables can
// currently have metal on them).
// Bags (and only bags) will include the metal of their inventories.
float GetMetalOnObject(object oObject);
// Returns the weight of (ferrous) metal items equipped by oCreature.
float GetWornMetal(object oCreature);


// GENERAL FUNCTIONS

// Sets the effective rustable weight and description of a "rust pile".
// fWeight is the actual weight of the item, not the doubled weight that
// will be stored (hidden) on the item to attract rust monsters to it.
void ConfigureRustItem(object oRust, float fWeight);
// Handles the eating of rust piles. the parameter must be a rust pile item.
// fOldWeight is used as a control to make sure this quasi-pseudo-heartbeat
// does not double up on itself. (Should be omitted for most normal calls.)
void ConsumeRustPile(object oRusted, float fOldWeight=-1.0);
// Causes the caller (rust monster) to attack or eat oTarget as appropriate,
// given the type of object oTarget is.
// Assumes oTarget has or is metal.
void EatMetal(object oTarget);
// Causes the caller (rust monster) to attack oTarget, assuming oTarget is a
// placeable or door with some metal content.
void EatMetalDoor(object oTarget);
// Causes the caller (rust monster) to try to eat the metal possessions of
// oTarget. If oTarget is alive, this means combat. If oTarget is dead, this
// will rust one item per round until no metal items are left.
// Do not call this for non-creatures!
void EatMetalPossessions(object oCreature);
// Sums the weight of rustable items in oObject, where oObject can be any
// type of object (although only objects with inventories can have metal in
// them, and stores are currently excluded).
// This value is stored in a local variable on the caller, unless that
// variable already has a higher value. Weights are scaled by distance, and
// the distance is divided by fDivisor. (Don't set fDivisor to 0.0.)
// (Intended to be called on a delay to avoid a possible TMI.)
void FindBestMetalInObject(object oObject, float fDivisor=1.0);
// Returns a metal item in oCreature's inventory, possibly a bag containing metal items.
// Does not look for the heaviest metal as there could be a lot to go through.
// Do not call this if oCreature does not have inventory!
object GetPossessedMetalItem(object oCreature);
// The DC for a rust attack.
// For a standard rust monster, this will be 17.
int GetRustDC(object oRustMonster=OBJECT_SELF);
// Returns the heaviest metal item equipped by oCreature.
// Returns the creature itself if its skin is metal and bCheckSkin is TRUE.
object GetWornMetalItem(object oCreature, int bCheckSkin=TRUE);
// Looks around the caller for metal to eat, then sends the caller after the
// tastiest ore. If no metal is in range, then the caller will either walk
// waypoints or walk randomly.
// Set bRecheck to TRUE if the caller should look around even if it is currently
// after metal to eat (but not if currently eating or locked onto a target).
void HuntMetal(int bRecheck=FALSE);
// Returns TRUE if the rust monster oMonster feels threatened enough to
// fight someone who possesses no metal.
int IsRustMonsterThreatened(object oMonster=OBJECT_SELF);
// Destroys oItem in a puff of dust.
void RustItem(object oItem);


// -----------------------------------------------------------------------------
// UTILITIES
// -----------------------------------------------------------------------------


// Returns TRUE if oItem is magical. Well, if oItem is worth more than its
// base item alone. Usually that implies being magical.
// Behavior is undefined if oItem is not an item. Don't try it.
int IsItemMagical(object oItem)
{
    // We'll want to restore the identified state.
    int bIdentified = GetIdentified(oItem);

    // Get the identified cost.
    SetIdentified(oItem, TRUE);
    int nKnownCost = GetGoldPieceValue(oItem);

    // Get the unidentified cost.
    SetIdentified(oItem, FALSE);
    int nUnknownCost = GetGoldPieceValue(oItem);

    // Restore the identified state.
    SetIdentified(oItem, bIdentified);

    // We're defining magical to mean the cost increases when identified.
    return nKnownCost > nUnknownCost;
}


// Make the caller walk through their waypoints or go to their post.
// Differs from WalkWayPoints() in that the caller will walk their waypoints
// even if there is a visible enemy. (Rust monsters don't care about enemies,
// only metal.)
void RustWalkWayPoints(int bRun=FALSE, float fPause=1.0)
{
    object oSelf = OBJECT_SELF; // For performance.
    int nCurrentAction = GetCurrentAction(oSelf);

    // Don't interrupt the current circuit (or fighting or conversation).
    if ( nCurrentAction == ACTION_MOVETOPOINT  ||  nCurrentAction  == ACTION_WAIT  ||
         IsInConversation(oSelf)  ||  GetIsFighting(oSelf) )
        return;

    // Initialize if necessary.
    if ( !GetWalkCondition(NW_WALK_FLAG_INITIALIZED, oSelf) )
    {
        LookUpWalkWayPoints();
        SetWalkCondition(NW_WALK_FLAG_INITIALIZED, TRUE, oSelf);

        // Use appropriate skills, but only once.
        if ( GetSpawnInCondition(NW_FLAG_STEALTH) )
            SetActionMode(oSelf, ACTION_MODE_STEALTH, TRUE);

        if ( GetSpawnInCondition(NW_FLAG_SEARCH) )
            SetActionMode(oSelf, ACTION_MODE_DETECT, TRUE);
    }

    // Find the next waypoint in the circuit.
    object oWay = GetNextWalkWayPoint(oSelf);
    if ( GetIsObjectValid(oWay) )
    {
        // We have someplace to walk to.
        SetWalkCondition(NW_WALK_FLAG_CONSTANT, TRUE, oSelf);
        ClearActions(CLEAR_X0_I0_WALKWAY_WalkWayPoints);

        // Move to the next waypoint.
        ActionMoveToObject(oWay, bRun);
        if ( GetLocalInt(oWay, "X2_L_WAYPOINT_SETFACING") == 1 )
            ActionDoCommand(SetFacing(GetFacing(oWay)));
        // Recurse for the following waypoint.
        ActionWait(fPause);
        ActionDoCommand(WalkWayPoints(bRun, fPause));
    }

    // GZ: 2003-09-03
    // Since this wasn't implemented and we (BioWare) don't have time for this either, I
    // added this code to allow builders to react to NW_FLAG_SLEEPING_AT_NIGHT.
    if ( GetIsNight()  &&  GetSpawnInCondition(NW_FLAG_SLEEPING_AT_NIGHT) )
    {
        string sScript = GetLocalString(GetModule(), "X2_S_SLEEP_AT_NIGHT_SCRIPT");
        if ( sScript != "" )
            ExecuteScript(sScript, oSelf);
    }
}


// Sets the weight of oItem to within 2.5 pounds of fWeight.
// Assumes the base item of oItem weighs fBaseWeight pounds (0.5 is for misc.
// items), and cannot produce a lower weight than the base item weight.
void SetItemWeight(object oItem, float fWeight, float fBaseWeight=0.5)
{
    // First, abort if the weight does not need to be adjusted.
    if ( fabs(IntToFloat(GetWeight(oItem))/10.0 - fWeight) <= 2.5 )
        return;

    // Clear old additional weight properties.
    itemproperty ipLoop = GetFirstItemProperty(oItem);
    while ( GetIsItemPropertyValid(ipLoop) )
    {
        if ( GetItemPropertyType(ipLoop) == ITEM_PROPERTY_WEIGHT_INCREASE )
            RemoveItemProperty(oItem, ipLoop);
        ipLoop = GetNextItemProperty(oItem);
    }

    // Offset the weight to get a rounding effect and
    // to account for the base item weight.
    fWeight += 2.5 - fBaseWeight;

    // Apply as many 100-pound properties as needed.
    while ( fWeight >= 100.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_100_LBS), oItem);
        fWeight -= 100.0;
    }
    // The remaining weight properties will only be needed at most once.
    if ( fWeight >= 50.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_50_LBS), oItem);
        fWeight -= 50.0;
    }
    if ( fWeight >= 30.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_30_LBS), oItem);
        fWeight -= 30.0;
    }
    if ( fWeight >= 15.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_15_LBS), oItem);
        fWeight -= 15.0;
    }
    if ( fWeight >= 10.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_10_LBS), oItem);
        fWeight -= 10.0;
    }
    if ( fWeight >= 5.0 )
    {
        AddItemProperty(DURATION_TYPE_PERMANENT,
            ItemPropertyWeightIncrease(IP_CONST_WEIGHTINCREASE_5_LBS), oItem);
        fWeight -= 5.0;
    }
}


// -----------------------------------------------------------------------------
// FUNCTIONS: metal content
// -----------------------------------------------------------------------------


// Returns the fraction of (assumed) creature weight that should be counted as
// ferrous metal, based upon oCreature's appearance.
// (This is so that iron golems, for example, will be heavily targeted by rust monsters.)
// Returns 0.0 for non-creatures as well as creatures not made of metal.
float AppearanceToMetalScale(object oCreature)
{
    // Check the appearance:
    int nAppearance = GetAppearanceType(oCreature);
    if ( nAppearance < 1000 )
        // Standard appearances
        switch ( nAppearance )
        {
            // Made of a lot of ferrous metal:
            case APPEARANCE_TYPE_GOLEM_IRON:
                    return 2.0 * RUST_FRAC_FERROUS;

            // Made of ferrous metal:
            case APPEARANCE_TYPE_MINOGON:
            case APPEARANCE_TYPE_SHIELD_GUARDIAN:
                    return RUST_FRAC_FERROUS;

            // Made of ferrous metal, but smaller:
            case APPEARANCE_TYPE_BAT_HORROR:
            case APPEARANCE_TYPE_HELMED_HORROR:
                    return RUST_FRAC_FERROUS / 2.0;

            // Made of non-ferrous metal:
            case APPEARANCE_TYPE_DWARF_GOLEM:   // Bronze and silver (HotU)
            case APPEARANCE_TYPE_DWARF_HALFORC: // Gold (HotU)
                    return RUST_FRAC_PRECIOUS;

            // Made of magical non-ferrous metal:
            case APPEARANCE_TYPE_GOLEM_ADAMANTIUM:
            case APPEARANCE_TYPE_GOLEM_MITHRAL:
                    return RUST_FRAC_MAGICAL;
        }
    else if ( nAppearance < 2000 )
        // CEP appearances, part 1
        switch ( nAppearance )
        {
            // Made of ferrous metal:
            case 1257:  // Minogon 2
            case 1755:  // Shield guardian: blue
            case 1756:  // Shield guardian: vuong
            case 1761:  // Shield guardian: fatal
            case 1762:  // Shield guardian: black
            case 1763:  // Shield guardian: clan
            case 1764:  // Shield guardian: mage
            case 1765:  // Shield guardian: knight
            case 1767:  // Shield guardian: bizarro
            case 1768:  // Shield guardian: rust
                    return RUST_FRAC_FERROUS;

            // Made of non-ferrous metal:
            case 1760:  // Shield guardian: gold
                    return RUST_FRAC_PRECIOUS;

            // Made of magical non-ferrous metal:
            case 1532:  // Golem: weathered (mithral base)
            case 1533:  // Golem: damaged 1 (mithral base)
            case 1534:  // Golem: damaged 2 (mithral base)
                    return RUST_FRAC_MAGICAL;
        }
    // Rest of the CEP appearances:
    else if ( nAppearance == 3026 ) // Inevitable: Marut
        return RUST_FRAC_FERROUS;

    // Not a metallic appearance. Check for a tail-based appearance.
    // I leave it up to the module builder to set a custom RUST_PERCENT
    // in order for the content to scale with creature size. Looks like
    // too much overhead to be worth trying that here.
    nAppearance = GetCreatureTailType(oCreature);
    if ( nAppearance <= 490 )
        // Standard tail appearances
        switch ( nAppearance )
        {
            // Made of a lot of ferrous metal:
            case  285:  // Golem, iron
                    return 2.0 * RUST_FRAC_FERROUS;

            // Made of ferrous metal:
            case  255:  // Helmed horror
            case  278:  // Battle horror
            case  305:  // Minogon
            case  422:  // Shield guardian
                    return RUST_FRAC_FERROUS;

            // Made of magical non-ferrous metal:
            case  283:  // Golem, adamantium
            case  286:  // Golem, mithral
                    return RUST_FRAC_MAGICAL;
        }
    else if ( nAppearance < 2000 )
        // CEP tail appearances, part 1
        { } // None. (These are broken out for efficiency.)
    else if ( nAppearance < 3000 )
        // CEP tail appearances, part 2
        switch ( nAppearance )
        {
            // Made of ferrous metal:
            case 2111:  // Inevitable: Marut
            case 2547:  // Minogon 2
            case 2633:  // Shield guardian: bizarro
            case 2634:  // Shield guardian: black
            case 2635:  // Shield guardian: blue
            case 2636:  // Shield guardian: clan
            case 2637:  // Shield guardian: fatal
            case 2639:  // Shield guardian: knight
            case 2640:  // Shield guardian: mage
            case 2642:  // Shield guardian: rust
            case 2643:  // Shield guardian: vuong
                    return RUST_FRAC_FERROUS;

            // Made of non-ferrous metal:
            case 2638:  // Shield guardian: gold
                    return RUST_FRAC_PRECIOUS;

            // Made of magical non-ferrous metal:
            case 2447:  // Golem: damaged 1 (mithral base)
            case 2448:  // Golem: damaged 2 (mithral base)
            case 2458:  // Golem: weathered (mithral base)
                    return RUST_FRAC_MAGICAL;
        }

    // Not recognized as a metallic creature.
    return 0.0;
}


// If oItem is a suit of armor/clothes, returns the fraction of item weight
// that should be considered (ferrous) metal.
// This will probably return 0.0 if oItem is not armor, but I'm not going
// to check that since I'll only call this for armor.
// Uses a .2da lookup (specifically parts_chest.2da).
float ArmorToMetalScale(object oItem)
{
    // AC is based on the torso.
    int nTorso = GetItemAppearance(oItem, ITEM_APPR_TYPE_ARMOR_MODEL, ITEM_APPR_ARMOR_MODEL_TORSO);
    string sAC = Get2DAString("parts_chest", "ACBONUS", nTorso);
    int nAC = StringToInt(GetStringLeft(sAC, 1));

    if ( nAC > 3 )
        // Medium and heavy armor are made of (ferrous) metal.
        return RUST_FRAC_FERROUS;

    // Studded leather has some metal, but hide armor does not, and we can't
    // distinguish the two. So assume all light armor and robes have no metal.
    return 0.0;
}


// If oItem is a crafting base material, basic crafting component, or small
// crafting component (base items 109, 110, or 112), returns the fraction of
// item weight that should be considered (ferrous) metal.
// This is based on the end of the item's tag, so might not work so well for
// custom items.
float CraftToMetalScale(object oItem)
{
    // Tag suffixes of various lengths.
    string sTag7 = GetStringRight(GetTag(oItem), 7);
    string sTag6 = GetStringRight(sTag7, 6);
    string sTag5 = GetStringRight(sTag6, 5);

    // Check the suffix for known codes.
    if ( sTag5 == "_helm"  ||  sTag6 == "_ahead"  ||  sTag7 == "_blades"  ||
         sTag5 == "_iron"  ||  sTag6 == "_cchst"  ||  sTag7 == "_lblade"  ||
         sTag5 == "_mhlt"  ||  sTag6 == "_chain"  ||  sTag7 == "_spikes"  ||
         sTag5 == "_morb"  ||  sTag6 == "_hhead"  ||  sTag7 == "_stors2"  ||
                               sTag6 == "_iband"  ||
                               sTag6 == "_rings"  ||
                               sTag6 == "_sshld"  ||
                               sTag6 == "_steel" )
        // Iron and steel components.
        return RUST_FRAC_FERROUS;

    if ( sTag5 == "_adam"  ||  sTag5 == "_mith" )
        // Adamantine and mithral components.
        return RUST_FRAC_MAGICAL;

    // Everything else is non-metal.
    return 0.0;
}


// Returns the amount of (ferrous) metal of which oCreature is composed.
// Returns 0.0 for creatures not primarily made of metal.
//
// Keep this synched with GetWornMetal() -- I'm saving a function call there
// since this function is short and the inline version there might make that
// function's flow make more sense.
float GetCreatureMetal(object oCreature)
{
    object oSkin = GetItemInSlot(INVENTORY_SLOT_CARMOUR, oCreature);

    // The skin item overrides the appearance default.
    if ( oSkin != OBJECT_INVALID )
        return GetItemMetalContent(oSkin);
    else
        return AppearanceToMetalScale(oCreature) * RUST_GOLEM_WEIGHT;
}


// Returns 1.0 if oItem's base item is typically made of metal, and 0.0 otherwise.
// Potentially returns other positive values to indicate items partially made of
// metal, made of non-ferrous metal, or made of more metal than the weight indicates.
// Exceptions: armor is judged based on base AC rather than base item and
//             creature skins are judged based on creature appearance.
float GetMetalScaleByBaseItem(object oItem)
{
    int nBaseItem = GetBaseItemType(oItem);

    // A simple base item lookup.
    // Since this is potentially called often, I'll optimize ranges instead of
    // explicitly listing each metallic base item. I was going to allow return
    // values between 0.0 and 1.0 for partially metal items, but that's going
    // to have a bigger impact on performance than on results. :(
    // I'm limiting identification of precious metals for the same reason. :(
    // For the comments, non-metal items are listed in [brackets].

    // Divide this into chunks for a bit of a performance gain.
    switch ( nBaseItem / 100 )
    {
        case 0:
            if ( nBaseItem <= 7 )   // Short sword, long sword, battle axe, bastard sword,
                return 1.0;         // light flail, warhammer, heavy crossbow, light crossbow
            if ( nBaseItem == 8 )   // [Longbow]
                return 0.0;
            if ( nBaseItem <= 10 )  // Mace, halberd
                return 1.0;
            if ( nBaseItem == 11 )  // [Shortbow]
                return 0.0;
            if ( nBaseItem <= 13 )  // Two-bladed sword, greatsword
                return 1.0;
            if ( nBaseItem <= 15 )  // [Small shield, torch]
                return 0.0;
            if ( nBaseItem == 16 )  // Armor
                return ArmorToMetalScale(oItem);
            if ( nBaseItem <= 22 )  // Helmet, greataxe, amulet, arrow (tips),
                return 1.0;         // belt (buckle), dagger
            if ( nBaseItem <= 24 )  // [Deleted, misc. small]
                return 0.0;
            if ( nBaseItem == 25 )  // Bolt
                return 1.0;
            if ( nBaseItem <= 30 )  // [Boots, bullet, club, misc medium, deleted]
                return 0.0;
            if ( nBaseItem <= 33 )  // Dart, dire mace, double axe
                return 1.0;
            if ( nBaseItem == 34 )  // [Misc large]
                return 0.0;
            if ( nBaseItem == 35 )  // Heavy flail
                return 1.0;
            if ( nBaseItem == 36 )  // [Gloves]
                return 0.0;
            if ( nBaseItem <= 38 )  // Light hammer, handaxe
                return 1.0;
            if ( nBaseItem == 39 )  // [Healer's kit]
                return 0.0;
            if ( nBaseItem <= 42 )  // Kama, katana, kukri
                return 1.0;
            if ( nBaseItem <= 46 )  // [Deleted, magic rod, magic staff, magic wand]
                return 0.0;
            if ( nBaseItem == 47 )  // Morningstar
                return 1.0;
            if ( nBaseItem <= 50 )  // [deleted, potion, quarterstaff]
                return 0.0;
            if ( nBaseItem <= 60 )  // Rapier, ring, scimitar, deleted, scythe, large shield,
                return 1.0;         // tower shield, spear, shuriken, sickle
            if ( nBaseItem == 61 )  // [sling]
                return 0.0;
            if ( nBaseItem <= 63 )  // Thieves' tools, throwing axe
                return 1.0;
            if ( nBaseItem == 64 )  // [Trap kit]
                return 0.0;
            if ( nBaseItem == 65 )  // Key
                return 1.0;
            if ( nBaseItem <= 72 )  // [Large box, deleted x2, creature weapon x4]
                return 0.0;
            if ( nBaseItem == 73 )  // Creature skin
                return AppearanceToMetalScale(GetItemPossessor(oItem));
            if ( nBaseItem <= 75 )  // [Book, spellscroll]
                return 0.0;
            if ( nBaseItem == 76 )  // Gold (weighted 80% for being a precious, not ferrous, metal)
                return RUST_FRAC_PRECIOUS;
            if ( nBaseItem == 77 )  // [Gem]
                return 0.0;
            if ( nBaseItem == 78 )  // Bracer
                return 1.0;
            if ( nBaseItem <= 91 )  // [Misc thin, cloak, grenade, encampment, padding x9]
                return 0.0;
            if ( nBaseItem <= 93 )  // Lance, trumpet
                return 1.0;
            if ( nBaseItem == 94 )  // [Moon-on-a-stick]
                return 0.0;
            if ( nBaseItem == 95 )  // Trident
                return 1.0;
            else                    // [Blank x4]
                return 0.0;
        case 1:
            if ( nBaseItem <= 107 ) // [Blank, empty potion, blank scroll, blank wand,
                return 0.0;         //  crafted potion, crafted scroll, crafted wand, blank]
            if ( nBaseItem == 108 ) // Dwarven waraxe
                return 1.0;
            if ( nBaseItem <= 110 ) // Crafting component base, crafting component small
                return CraftToMetalScale(oItem);
            if ( nBaseItem == 111 ) // [Whip]
                return 0.0;
            if ( nBaseItem == 112 ) // Crafting base
                return CraftToMetalScale(oItem);
            else                    // [BioWare reserved to 199]
                return 0.0;

        // Begin CEP base items:
        case 2:
            if ( nBaseItem <= 202 ) // [Wood, widget, beer mug]
                return 0.0;
            if ( nBaseItem == 203 ) // Coins (weighted 80% for being a precious, not ferrous, metal)
                return RUST_FRAC_PRECIOUS;
            if ( nBaseItem <= 209 ) // [thin box, herb small, herb thin, small stack,
                return 0.0;         //  pelt large, pelt thin]
            if ( nBaseItem == 210 ) // Tiny spear
                return 1.0;
            else                    // [misc small 3, misc medium 3, user-reserved x11,
                return 0.0;         //  dye, user-reserved to 299]

        case 3:
            if ( nBaseItem <= 305 ) // Trident 1-handed, heavy pick, light pick,
                return 1.0;         // sai, nunchaku, falchion
            if ( nBaseItem <= 308 ) // [small box, misc medium 2, sap]
                return 0.0;
            if ( nBaseItem <= 310 ) // Assassin dagger, katar
                return 1.0;
            if ( nBaseItem == 311 ) // [misc small 2]
                return 0.0;
            if ( nBaseItem <= 313 ) // Mace 2, kukri 2
                return 1.0;
            if ( nBaseItem <= 315 ) // [fashion accessory, CEP reserved]
                return 0.0;
            if ( nBaseItem <= 323 ) // Falchion 2, heavy mace, maul, mercurial longsword,
                return 1.0;         // mercurial greatsword, double scimitar, goad, wind-fire wheel
            if ( nBaseItem <= 329 ) // [Maug double sword, flowers, CEP reserved,
                return 0.0;         //  crystal flowers, CEP reserved x2]
            if ( nBaseItem == 330 ) // Longsword 2
                return 1.0;
            if ( nBaseItem <= 344 ) // [CEP reserved x 10, small shield 2, CEP reserved x3]
                return 0.0;
            if ( nBaseItem <= 346 ) // Large shield 2, tower shield 2
                return 1.0;
            if ( nBaseItem <= 349 ) // [CEP reserved x2, CEP cloak]
                return 0.0;
            if ( nBaseItem <= 362 ) // Ring 2, amulet 2, buckler, ring (armor, natural, shield),
                return 1.0;         // amulet (armor, deflect, shield), belt (armor, natural, shield),
                                    // bracer (shield)
            if ( nBaseItem <= 367 ) // [Cloak (armor, dodge, natural, shield),
                return 0.0;         //  torch (shield)]
            if ( nBaseItem <= 373 ) // Ring 2 (armor, natural, shield),
                return 1.0;         // amulet 2 (armor, deflect, shield)
            if ( nBaseItem == 374 ) // [Runestone]
                return 0.0;
            if ( nBaseItem <= 377 ) // Helmet (armor), gloves spiked, gloves bladed
                return 1.0;
            else                    // [CEP reserved x2, misc small 4, misc medium 4,
                return 0.0;         //  misc thin 2-4, misc large 2-4, stack small 2-4,
                                    //  stack medium 1-4, stack thin 1-4, stack large 1]
        case 4:
            if ( nBaseItem <= 402 ) // [Stack large 2-4]
                return 0.0;
            if ( nBaseItem <= 410 ) // Ring 3, ring 3 (armor, natural, shield),
                return 1.0;         // amulet 3, amulet 3 (armor, deflection, shield)
            else
                return 0.0;         // [Gem 2-3, CEP reserved to end (499)]
    }

    // Default: no metal.
    return 0.0;
}


// If oItem has "material" item properties, returns the fraction of item weight
// that should be considered (ferrous) metal.
// Otherwise, returns -1.0.
float GetMetalScaleByItemProp(object oItem)
{
    float fMaterialCount = 0.0;
    float fMetalSum = 0.0;
    int nMetalCode;

    // Loop through the item properties.
    itemproperty ipLoop = GetFirstItemProperty(oItem);
    while ( GetIsItemPropertyValid(ipLoop) )
    {
        // Check for a "material" property.
        if ( GetItemPropertyType(ipLoop) == ITEM_PROPERTY_MATERIAL )
        {
            // Count this.
            fMaterialCount += 1.0;
            // The type of material is encoded in the cost value.
            nMetalCode = GetItemPropertyCostTableValue(ipLoop);
            // All codes above 15 are non-metal; code 0 is "unknown".
            if ( 0 < nMetalCode  &&  nMetalCode <= 15 )
                switch ( nMetalCode )
                {
                    // Ferrous metals.
                    case  5:    // Cold iron
                    case  7:    // Darksteel
                    case  9:    // Iron
                    case 15:    // Steel
                        fMetalSum += RUST_FRAC_FERROUS;
                        break;

                    // Coated ferrous metal.
                    case 14:    // Alchemical silver
                        fMetalSum += RUST_FRAC_ALCHEMICAL;
                        break;

                    // Non-ferrous metals.
                    case  2:    // Brass
                    case  3:    // Bronze
                    case  6:    // Copper
                    case  8:    // Gold
                    case 10:    // Lead
                    case 12:    // Platinum
                    case 13:    // Silver
                        fMetalSum += RUST_FRAC_PRECIOUS;
                        break;

                    // Magical non-ferrous metals.
                    case  1:    // Adamantine
                    case 11:    // Mithral
                        fMetalSum += RUST_FRAC_MAGICAL;
                        break;

                    // Code 4 is "carbon", so not listed above.
                }
        }//if (type is "material")

        // Update the loop.
        ipLoop = GetNextItemProperty(oItem);
    }//while

    if ( fMaterialCount == 0.0 )
        // No "material" properties found.
        return -1.0;
    else
        return fMetalSum / fMaterialCount;
}


// Returns the wieght of (ferrous) metal items carried by oContainer in its
// inventory (excludes equipped items for creatures).
// Be aware that there is a risk of TMI for the more extreme PC packrats.
// Do not call this if oContainer does not have inventory!
float GetInventoryMetal(object oContainer)
{
    float fMetal = 0.0;

    // Cycle through main inventory.
    object oItem = GetFirstItemInInventory(oContainer);
    while ( oItem != OBJECT_INVALID )
    {
        // Add the metal weight of this item.
        fMetal += GetItemMetalContent(oItem);
        // Update the loop.
        oItem = GetNextItemInInventory(oContainer);
    }

    // Done.
    return fMetal;
}


// Returns the metal content of the item oItem.
// If bStandardize is TRUE, this is expressed in pounds of iron.
// If bStandardize is FALSE, this simply returns a positive value iff oItem is metalic.
// NOTE: Converting to pounds of iron could change a positive value (indicating
//       metal) to zero (indicating no wieght; e.g. shurikens).
// NOTE: Items excluded from rusting (plot items?) are considered non-metal here.
float GetItemMetalContent(object oItem, int bStandardize=TRUE)
{
    object oModule = GetModule();
    // Declared later, when needed:
    // string sImmuneVar -- the name of the local variable on oItem indicating immunity to rusting.
    // float fMetal -- the weight of metal in the item, in pounds.
    // float fWeight -- the weight of the item, in pounds.
    // float fScale -- the fraction of the item's weight that is metal.

    // Check the item for being plot (and plot items being immune to rusting).
    if ( GetPlotFlag(oItem)  &&  GetLocalInt(oModule, LV_PLOT_FLAG) )
        return 0.0;
    // Exclude the black blade of disaster as that is a planar rift that only looks like a sword.
    if ( GetTag(oItem) == "x2_it_wpblkblade" )
        return 0.0;

    // Check the item for being immune to rusting.
    string sImmuneVar = GetLocalString(oModule, LV_EXEMPT_FLAG);
    if ( sImmuneVar != ""  &&  GetLocalInt(oItem, sImmuneVar) )
        return 0.0;

    // Now check the override local variable.
    float fMetal = GetLocalFloat(oItem, LV_METAL_CONTENT);
    if ( fMetal > 0.0 )
        return fMetal;
    if ( fMetal < 0.0 )
        return 0.0;

    // Get the item's weight.
    float fWeight = IntToFloat(GetWeight(oItem)) / 10.0; // Converting tenths of pounds to pounds.
    // Special override for creature skins.
    if ( GetBaseItemType(oItem) == BASE_ITEM_CREATUREITEM )
        fWeight = RUST_GOLEM_WEIGHT;

    // Next check the percent local variable.
    // This would be a local float containing a fraction, but for a wider audience,
    // I'll make it a local integer containing a percentage.
    float fScale = IntToFloat(GetLocalInt(oItem, LV_METAL_PERCENT)) / 100.0;
    if ( fScale > 0.0 )
        return bStandardize ? fScale * fWeight : fScale;
    if ( fScale < 0.0 )
        return 0.0;

    // No local variables to help us out, so we need to do the full calculation.
    fScale = GetMetalScaleByItemProp(oItem);
    if ( fScale < 0.0 )
        fScale = GetMetalScaleByBaseItem(oItem);

    // Cache this result.
    if ( fScale == 0.0 )
        SetLocalFloat(oItem, LV_METAL_CONTENT, -1.0); // Flagged as not metal.
    else if ( fWeight > 0.0 )
        SetLocalFloat(oItem, LV_METAL_CONTENT, fScale * fWeight);
    else
        SetLocalInt(oItem, LV_METAL_PERCENT, FloatToInt(fScale * 100.0));

    // Return.
    return bStandardize ? fScale * fWeight : fScale;
}


// Returns the weight of rustable metal on oObject, where oObject can be any
// type of object (although only creatures, doors, items, and placeables can
// currently have metal on them).
// Bags (and only bags) will include the metal of their inventories.
float GetMetalOnObject(object oObject)
{
    // What function to call depends on the object type.
    switch ( GetObjectType(oObject) )
    {
        case OBJECT_TYPE_DOOR:
        case OBJECT_TYPE_PLACEABLE:
                // Metal content of these objects comes only from a local variable on them.
                return GetLocalFloat(oObject, LV_METAL_CONTENT);

        case OBJECT_TYPE_CREATURE:
                return GetWornMetal(oObject);

        case OBJECT_TYPE_ITEM:
                if ( !GetHasInventory(oObject) )
                    return GetItemMetalContent(oObject);
                else
                {
                    // Bags count their inventory here, up to what exists on the
                    // prime material plane (i.e. bags of holding don't count
                    // the full weight of what's inside).
                    float fMetal = GetInventoryMetal(oObject);
                    // Instead of checking item properties, we'll just cap the
                    // metal content at the actual weight. Hacky, but close
                    // enough for present purposes.
                    float fWeight = IntToFloat(GetWeight(oObject)) / 10.0;
                    if ( fMetal > fWeight )
                        fMetal = fWeight;
                    // Add the metal of the bag itself, and return.
                    return fMetal + GetItemMetalContent(oObject);
                }
    }

    // Nothing else has metal.
    return 0.0;
}


// Returns the weight of (ferrous) metal items equipped by oCreature.
float GetWornMetal(object oCreature)
{
    float fMetal = 0.0;

    // The creature skin only counts if oCreature is alive.
    if ( !GetIsDead(oCreature) )
    {
        // Keep synched with GetCreatureMetal(). Trying to save a function call here.
        object oSkin = GetItemInSlot(INVENTORY_SLOT_CARMOUR, oCreature);
        if ( oSkin != OBJECT_INVALID )
            fMetal += GetItemMetalContent(oSkin);
        else
            fMetal += AppearanceToMetalScale(oCreature) * RUST_GOLEM_WEIGHT;
    }

    // Cycle through remaining equipped inventory.
    int nSlot = INVENTORY_SLOT_CARMOUR;
    while ( nSlot-- > 0 )
        // Add the metal weight in this slot.
        fMetal += GetItemMetalContent(GetItemInSlot(nSlot, oCreature));

    // Done.
    return fMetal;
}


// -----------------------------------------------------------------------------
// FUNCTIONS: general
// -----------------------------------------------------------------------------


// Sets the effective rustable weight and description of a "rust pile".
// fWeight is the actual weight of the item, not the doubled weight that
// will be stored (hidden) on the item to attract rust monsters to it.
void ConfigureRustItem(object oRust, float fWeight)
{
    // Make this count double to better encourage rust monsters to stop for a meal.
    SetLocalFloat(oRust, LV_METAL_CONTENT, RUST_PILE_BIAS*fWeight);

    // Allow players to see what the weight is.
    if ( fWeight < 2.0 )
        SetDescription(oRust, "A few scraps of rusted metal.");
    else
        SetDescription(oRust, "About " + IntToString(FloatToInt(fWeight)) + " pounds of rusted metal.");

    // We'll back up the weight with item properties, but this is a coarser
    // measure than I'd like (hence the description update).
    SetItemWeight(oRust, fWeight);
}


// Handles the eating of rust piles. the parameter must be a rust pile item.
// fOldWeight is used as a control to make sure this quasi-pseudo-heartbeat
// does not double up on itself. (Should be omitted for most normal calls.)
void ConsumeRustPile(object oRusted, float fOldWeight=-1.0)
{
    float fCurWeight = GetLocalFloat(oRusted, LV_METAL_CONTENT)/RUST_PILE_BIAS; // Unbiased.
    float fConsume = IntToFloat(GetHitDice(OBJECT_SELF)) * RUST_ITEM_CONSUME;   // The weight consumed per iteration.
    float fDistance = GetDistanceToObject(oRusted);

    // Check for double recursion.
    if ( fOldWeight != -1.0  &&  fOldWeight != fCurWeight )
        return;

    // Sanity checks (including avoiding division by zero)
    if ( fConsume < 0.125 ) // Should not happen, but better safe than sorry.
        fConsume = 0.125;
    if ( fCurWeight <= 0.0 )// Implies a bad configuration; default to one full iteration.
        fCurWeight = fConsume;

    // Verify the item has not been picked up.
    if ( GetItemPossessor(oRusted) != OBJECT_INVALID )
    {
        // That wasn't nice!
        SetLocalObject(OBJECT_SELF, LV_RUST_TRACKING, GetItemPossessor(oRusted));
        SetLocalInt(OBJECT_SELF, LV_RUST_LOCK, 9);
        HuntMetal(FALSE);
        return;
    }
    if ( fDistance < 0.0 )
    {
        // Okay, that was weird. No possessor and invalid distance.
        // Item is gone perhaps?
        HuntMetal(TRUE);
        return;
    }

    // Update the item if this is not the first call.
    if ( fOldWeight != -1.0 )
    {
        // Strip one iteration's worth of consumption from the item.
        fCurWeight -= fConsume;
        if ( fCurWeight >= 0.0625 )
            ConfigureRustItem(oRusted, fCurWeight);
        else
        {
            // Item is kaput.
            DestroyObject(oRusted);
            SetLocalObject(OBJECT_SELF, LV_RUST_TRACKING, OBJECT_INVALID);
            // Resume normal rust monster-esque activities.
            // Assigned so that oRusted has a chance to really be destroyed first.
            AssignCommand(OBJECT_SELF, HuntMetal());
            return;
        }
    }

    // Verify relative locations.
    // NOTE: Because of imprecision in movement, there is a range of acceptable
    //       distances, not a single goal distance.
    if ( fDistance > 1.0 )
        // We got pushed too far out of position.
        ActionMoveToObject(oRusted, TRUE, 0.75);
    else if ( fDistance < 0.625 )
        // We got pushed too far into position.
        ActionMoveAwayFromObject(oRusted, TRUE, 0.75);
    // And the correct facing, please.
    ActionDoCommand(SetFacingPoint(GetPosition(oRusted)));

    // Schedule the next iteration (typically after one flurry, or 2 seconds).
    if ( fConsume <= fCurWeight )
        ActionWait(2.0);
    else
        ActionWait(2.0 * fCurWeight / fConsume);
    ActionDoCommand(ConsumeRustPile(oRusted, fCurWeight));
    // Actions are used so that this can be interrupted if attacked, etc.
}


// Causes the caller (rust monster) to attack or eat oTarget as appropriate,
// given the type of object oTarget is.
// Assumes oTarget has or is metal.
void EatMetal(object oTarget)
{
    // What to do depends on the type of object.
    switch ( GetObjectType(oTarget) )
    {
        case OBJECT_TYPE_CREATURE:
                // Consume metal possessions.
                EatMetalPossessions(oTarget);
                break;

        case OBJECT_TYPE_ITEM:
                if ( GetTag(oTarget) != RUST_PILE_TAG )
                {
                    // Rust it. No way to avoid destruction.
                    ActionCastFakeSpellAtObject(SPELL_ATTACK, oTarget); // To get the attack animation.
                    ActionDoCommand(RustItem(oTarget));
                    ActionDoCommand(HuntMetal());
                }
                else
                {
                    // Already rusted. Consume it.
                    if ( GetDistanceToObject(oTarget) > 1.0 )
                        ActionMoveToObject(oTarget, TRUE, 0.75);
                    ActionDoCommand(ConsumeRustPile(oTarget));
                }
                break;

        default:// Placeable or door, presumably. Eat it.
                EatMetalDoor(oTarget);
    }

    return;
}


// Causes the caller (rust monster) to attack oTarget, assuming oTarget is a
// placeable or door with some metal content.
void EatMetalDoor(object oTarget)
{
    // Quick abort.
    if ( !GetIsObjectValid(oTarget) )
    {
        HuntMetal();
        return;
    }

    // Data collection.
    location lTarget = GetLocation(oTarget);
    int nMaxHP = GetMaxHitPoints(oTarget);
    int nCurHP = GetCurrentHitPoints(oTarget);
    float fMetal = GetLocalFloat(oTarget, LV_METAL_CONTENT);
    float fConsume = GetLocalFloat(oTarget, LV_METAL_CONSUME);
    if ( fConsume == 0.0 )
        fConsume = RUST_DOOR_CONSUME;
    // Consumption is per hit die.
    fConsume *= IntToFloat(GetHitDice(OBJECT_SELF));

    // Safety checks.
    if ( fMetal <= 0.0  ||  fConsume <= 0.0  ||  nMaxHP <= 0  || nCurHP <= 0 )
    {
        HuntMetal();
        return;
    }

    // Calculate the damage corresponding to the metal eaten.
    int nDamage = FloatToInt(fConsume*IntToFloat(nMaxHP)/fMetal + 0.5); // Rounded off, not truncated.
    if ( nDamage < 1 )
        nDamage = 1;
    else if ( nDamage > nCurHP )
    {
        // Recalcaulate so we don't eat more than there is.
        nDamage = nCurHP;
        fConsume = IntToFloat(nDamage) * fMetal / IntToFloat(nMaxHP);
    }

    // Animate and consume.
    ActionCastFakeSpellAtObject(SPELL_ATTACK, oTarget); // To get the attack animation.
    ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage), oTarget));
    ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_STARBURST_GREEN), oTarget));
    ActionDoCommand(ConfigureRustItem(CreateObject(OBJECT_TYPE_ITEM, RUST_PILE_RESREF, lTarget), fConsume));
    // Recurse.
    ActionDoCommand(EatMetalDoor(oTarget));
}


// Causes the caller (rust monster) to try to eat the metal possessions of
// oTarget. If oTarget is alive, this means combat. If oTarget is dead, this
// will rust one item per round until no metal items are left.
// Do not call this for non-creatures!
void EatMetalPossessions(object oCreature)
{
    object oSelf = OBJECT_SELF;

    // Safety check.
    if ( GetArea(oCreature) != GetArea(oSelf) )
    {
        HuntMetal(TRUE);
        return;
    }
    // Blocked check.
    if ( !LineOfSightObject(oSelf, oCreature) )
    {
        // We don't need to see the creature, but we can't strike through objects.
        ActionMoveToObject(oCreature, TRUE, 0.0);
        ActionDoCommand(EatMetalPossessions(oCreature));
        return;
    }

    if ( !GetIsDead(oCreature) )
    {
        // We've got a live one here. Trigger the combat AI.
        DetermineCombatRound(oCreature);
        return;
    }

    // Look for an item to eat on this corpse.
    object oItem = GetWornMetalItem(oCreature, FALSE);
    if ( oItem == OBJECT_INVALID )
        oItem = GetPossessedMetalItem(oCreature);

    if ( oItem == OBJECT_INVALID )
    {
        // Nothing interesting on this corpse.
        if ( GetLocalObject(OBJECT_SELF, LV_RUST_TRACKING) == oCreature )
            SetLocalObject(OBJECT_SELF, LV_RUST_TRACKING, OBJECT_INVALID);
        HuntMetal(TRUE);
    }
    else
    {
        // Rust oItem. No way to avoid this -- the possessor is dead!
        ActionCastFakeSpellAtObject(SPELL_ATTACK, oCreature);   // To get the attack animation.
        ActionDoCommand(RustItem(oItem));
        // Proceed to the next item.
        ActionDoCommand(EatMetalPossessions(oCreature));
    }
}


// Sums the weight of rustable items in oObject, where oObject can be any
// type of object (although only objects with inventories can have metal in
// them, and stores are currently excluded).
// This value is stored in a local variable on the caller, unless that
// variable already has a higher value. Weights are scaled by distance, and
// the distance is divided by fDivisor. (Don't set fDivisor to 0.0.)
// (Intended to be called on a delay to avoid a possible TMI.)
void FindBestMetalInObject(object oObject, float fDivisor=1.0)
{
    // No inventory means nothing inside.
    if ( !GetHasInventory(oObject) )
        return;

    // Stores are excluded.
    if ( GetObjectType(oObject) == OBJECT_TYPE_STORE )
        return;

    // Now we can call the inventory scanner.
    float fMetal = GetInventoryMetal(oObject);
    // And scale by distance.
    float fDistance = GetDistanceToObject(oObject)/fDivisor;
    if ( fDistance < 0.0 )
        fMetal /= -0.5;
    else
        fMetal /= 0.5 + fDistance;
    // Record this, if this is a better target than previously found.
    if ( fMetal > GetLocalFloat(OBJECT_SELF, LV_BEST_METAL) )
    {
        SetLocalFloat(OBJECT_SELF, LV_BEST_METAL, fMetal);
        SetLocalObject(OBJECT_SELF, LV_BEST_TARGET, oObject);
    }
}


// Returns a metal item in oCreature's inventory, possibly a bag containing metal items.
// Does not look for the heaviest metal as there could be a lot to go through.
// Do not call this if oCreature does not have inventory!
object GetPossessedMetalItem(object oCreature)
{
    // Cycle through main inventory.
    object oItem = GetFirstItemInInventory(oCreature);
    while ( oItem != OBJECT_INVALID )
    {
        // Is it metal?
        if ( GetItemMetalContent(oItem, FALSE) > 0.0 )
            return oItem;
        // Maybe it contains metal?
        if ( GetHasInventory(oItem) )
            if ( GetInventoryMetal(oItem) > 0.0 )
                return oItem;
        // Update the loop.
        oItem = GetNextItemInInventory(oCreature);
    }

    // Nothing found.
    return OBJECT_INVALID;
}


// The DC for a rust attack. Defined centrally since it is used in multiple
// places (when a rustie is hit and when a rustie hits).
// For a standard rust monster, this will be 17.
int GetRustDC(object oRustMonster=OBJECT_SELF)
{
    // Formula is from the 3.5 d20 SRD.
    return 14 + GetHitDice(oRustMonster)/2 +
           GetAbilityModifier(ABILITY_CONSTITUTION, oRustMonster);
}


// Returns the heaviest metal item equipped by oCreature.
// Returns the creature itself if its skin is metal and bCheckSkin is TRUE.
object GetWornMetalItem(object oCreature, int bCheckSkin=TRUE)
{
    float fMetal, fBest = 0.0;
    object oItem, oBest = OBJECT_INVALID;

    if ( bCheckSkin )
    {
        // Check the creature skin for metal.
        fMetal = GetCreatureMetal(oCreature);
        if ( fMetal > 0.0 )
        {
            return oCreature;
            // Since golem weight far exceeds item weight, we won't bother checking
            // the remaining equipped items. However, if such checking becomes
            // desirable at some point, comment out the above "return", letting
            // execution fall down to:
            fBest = fMetal;  oBest = oCreature;
        }
    }

    // Cycle through remaining equipped inventory.
    int nSlot = INVENTORY_SLOT_CARMOUR;
    while ( nSlot-- > 0 )
    {
        oItem = GetItemInSlot(nSlot, oCreature);
        fMetal = GetItemMetalContent(oItem);
        // Track this if it is the most metallic yet.
        if ( fMetal > fBest )
        {
            fBest = fMetal;  oBest = oItem;
        }
    }

    if ( fBest == 0.0 )
    {
        // Account for weightless metallic items.
        nSlot = INVENTORY_SLOT_CARMOUR;
        while ( nSlot-- > 0 )
        {
            oItem = GetItemInSlot(nSlot, oCreature);
            // Return this if it is metallic.
            if ( GetItemMetalContent(oItem, FALSE) > 0.0 )
                return oItem;
        }
    }

    // Done.
    return oBest;
}


// The end of HuntMetal(), in a separate function to support the looking for
// metal items in placeables and creatures (which is done via assigned commands).
// This part basically decides what to do (the first part decided who would be
// the focus of what we do).
void HuntMetal2(object oQuarry, object oCurQuarry, int bRecheck, int bCheckLocals)
{
    object oSelf = OBJECT_SELF; // For performance.
    object oBest = bCheckLocals ? GetLocalObject(oSelf, LV_BEST_TARGET) : OBJECT_INVALID;
    int nAction = GetCurrentAction(oSelf);


    if ( oBest != OBJECT_INVALID )
        // Make oBest our quarry.
        oQuarry = oBest;

    // Update the local variables.
    if ( oQuarry != oCurQuarry )
    {
        SetLocalObject(oSelf, LV_RUST_TRACKING, oQuarry);
        SetLocalInt(oSelf, LV_RUST_LOCK, 1);    // To prevent chronic indecisiveness.
    }

    // Decide what to do.
    if ( !GetIsObjectValid(oQuarry) )
    {
        // No quarry, so wander around if not doing something just as good already.
        if ( nAction != ACTION_FOLLOW  &&  nAction != ACTION_MOVETOPOINT  &&
             nAction != ACTION_REST    &&  nAction != ACTION_SIT          &&
             nAction != ACTION_WAIT    &&
             GetAILevel(oSelf) > AI_LEVEL_VERY_LOW )
        {
            if ( GetWalkCondition(NW_WALK_FLAG_CONSTANT, oSelf) )
                // Walk way points.
                RustWalkWayPoints();
            else if ( nAction != ACTION_RANDOMWALK )
            {
                // Walk randomly.
                ClearAllActions();
                ActionRandomWalk();
            }
        }
        // Clear the local variable if needed.
        if ( oCurQuarry != OBJECT_INVALID )
            SetLocalObject(oSelf, LV_RUST_TRACKING, OBJECT_INVALID);
    }
    // else: valid quarry
    else if ( GetDistanceToObject(oQuarry) > RUST_METAL_DETECT_RANGE )
    {
        // If it looks like we are not already tracking, or if we randomly feel
        // like it (in case something goes wrong)...
        if ( oQuarry != oCurQuarry  ||  nAction != ACTION_MOVETOPOINT  ||
             !GetActionMode(oSelf, ACTION_MODE_DETECT)  ||  Random(10) == 0 )
        {
            // ... track our quarry.
            ClearAllActions();
            SetActionMode(oSelf, ACTION_MODE_DETECT, TRUE);
            ActionMoveToObject(oQuarry, FALSE, 0.9 * RUST_METAL_DETECT_RANGE);
            // At this point we switch to vigorous pursuit.
            ActionDoCommand(SetActionMode(oSelf, ACTION_MODE_DETECT, FALSE));
            ActionPlayAnimation(ANIMATION_FIREFORGET_HEAD_TURN_RIGHT);
            ActionPlayAnimation(ANIMATION_FIREFORGET_HEAD_TURN_LEFT);
            ActionDoCommand(HuntMetal());
        }
    }
    else // quarry is within pursuit range
    {
        // If it looks like we are not already in pursuit, or if we were told
        // to recheck (since something might have gone wrong).
        if ( oQuarry != oCurQuarry  ||  nAction != ACTION_MOVETOPOINT  ||  bRecheck )
        {
            // Move in for the "kill".
            ClearAllActions();
            SetActionMode(oSelf, ACTION_MODE_DETECT, FALSE);
            if ( oQuarry != oCurQuarry  &&  Random(3) )     // Possible ambience.
                ActionPlayAnimation(ANIMATION_LOOPING_CONJURE2, 1.0, 2.0);
            ActionMoveToObject(oQuarry, TRUE, 2.0);
            ActionDoCommand(EatMetal(oQuarry));
        }
    }
}


// Looks around the caller for metal to eat, then sends the caller after the
// tastiest ore. If no metal is in range, then the caller will either walk
// waypoints or walk randomly.
// Set bRecheck to TRUE if the caller should look around even if it is currently
// after metal to eat (but not if currently eating or locked onto a target).
void HuntMetal(int bRecheck=FALSE)
{
    object oSelf = OBJECT_SELF; // For performance.
    location lHere = GetLocation(oSelf);
    object oCurQuarry = GetLocalObject(oSelf, LV_RUST_TRACKING);
    object oQuarry = oCurQuarry;


    // Quick abort to avoid disrupting combat.
    if ( GetIsInCombat(oSelf)  &&  IsRustMonsterThreatened(oSelf) )
        return;

    // Do not interrupt feeding.
    if ( GetTag(oCurQuarry) == RUST_PILE_TAG  &&  GetDistanceToObject(oCurQuarry) <= 1.0 )
    {
        // Safety check -- we are eating, right?
        float fCurWeight = GetLocalFloat(oCurQuarry, LV_METAL_CONTENT) / RUST_PILE_BIAS;
        DelayCommand(3.0, ConsumeRustPile(oCurQuarry, fCurWeight));
        return;
    }

    // Update the lock.
    int nLock = GetLocalInt(oSelf, LV_RUST_LOCK);
    if ( bRecheck  &&  nLock > 0 )
    {
        SetLocalInt(oSelf, LV_RUST_LOCK, --nLock);
        bRecheck =  nLock == 0;
    }

    // See if we need to look around.
    if ( bRecheck  || !GetIsObjectValid(oQuarry) )
    {
        if ( GetAILevel(oSelf) == AI_LEVEL_VERY_LOW )
        {
            // Don't hog computing resources if all PCs have left. Just clean up.
            if ( GetTag(oQuarry) != RUST_PILE_TAG )
            {
                // Look for a rust pile in range.
                oQuarry = GetNearestObjectByTag(RUST_PILE_TAG, oSelf);
                if ( GetArea(oQuarry) != GetArea(oSelf)  ||
                     GetDistanceToObject(oQuarry) > RUST_METAL_DETECT_RANGE )
                    // Don't chase anything.
                    oQuarry = OBJECT_INVALID;
            }
        }
        else
        {
            // Initialize our check for the tastiest morsel.
            float  fMetal;
            float  fOldDistance = GetDistanceToObject(oQuarry) / 1.5;  // Distance is reduced because a bird in the hand...
            object oBestMetal = fOldDistance < 0.0 ? OBJECT_INVALID : oQuarry;
            float  fBestMetal = fOldDistance < 0.0 ? 0.0 :
                                    GetMetalOnObject(oQuarry) / (0.5 + fOldDistance);

            // Cycle through nearby objects, looking for metal on them.
            object oNearby = GetFirstObjectInShape(SHAPE_SPHERE, RUST_METAL_DETECT_RANGE, lHere, FALSE,
                                                   OBJECT_TYPE_CREATURE | OBJECT_TYPE_ITEM | OBJECT_TYPE_PLACEABLE | OBJECT_TYPE_DOOR);
            while ( oNearby != OBJECT_INVALID )
            {
                // Determine metal content of oNearby, scaled by distance.
                fMetal = GetMetalOnObject(oNearby) / (0.5 + GetDistanceToObject(oNearby));
                // What is tastier?
                if ( fMetal > fBestMetal )
                {
                    fBestMetal = fMetal;
                    oBestMetal = oNearby;
                }
                // Update the loop.
                oNearby = GetNextObjectInShape(SHAPE_SPHERE, RUST_METAL_DETECT_RANGE, lHere, FALSE,
                                               OBJECT_TYPE_CREATURE | OBJECT_TYPE_ITEM | OBJECT_TYPE_PLACEABLE | OBJECT_TYPE_DOOR);
            }

            // Checking for metal *in* objects is a long process, so only bother if
            // we do not yet have something to chase.
            if ( oBestMetal == OBJECT_INVALID  ||  fBestMetal == 0.0 )
            {
                // Initialize tracking variables.
                SetLocalFloat(oSelf, LV_BEST_METAL, 0.0);
                SetLocalObject(oSelf, LV_BEST_TARGET, OBJECT_INVALID);
                AssignCommand(oSelf, FindBestMetalInObject(oQuarry, 1.5));

                // Cycle through nearby objects, looking for metal in them.
                object oNearby = GetFirstObjectInShape(SHAPE_SPHERE, RUST_METAL_DETECT_RANGE, lHere, FALSE,
                                                       OBJECT_TYPE_CREATURE | OBJECT_TYPE_PLACEABLE);
                while ( oNearby != OBJECT_INVALID )
                {
                    // To avoid potential TMIs, this loop is done via assigned commands.
                    AssignCommand(oSelf, FindBestMetalInObject(oNearby));
                    // Update the loop.
                    oNearby = GetNextObjectInShape(SHAPE_SPHERE, RUST_METAL_DETECT_RANGE, lHere, FALSE,
                                                   OBJECT_TYPE_CREATURE | OBJECT_TYPE_PLACEABLE);
                }
                // Finish up after the assigned commands complete.
                AssignCommand(oSelf, HuntMetal2(oQuarry, oCurQuarry, bRecheck, TRUE));
                return;
            }

            if ( oBestMetal != oQuarry )
                // Make oBestMetal our quarry.
                oQuarry = oBestMetal;
        }//else (normal AI)
    }//if ( recheck )

    // Finish up.
    HuntMetal2(oQuarry, oCurQuarry, bRecheck, FALSE);
}


// Returns TRUE if the rust monster oMonster feels threatened enough to
// fight someone who possesses no metal.
int IsRustMonsterThreatened(object oMonster=OBJECT_SELF)
{
    // We are threatened if we took damage recently.
    if ( GetLocalInt(oMonster, LV_RUST_DAMAGED) > 0 )
        return TRUE;

    // We are threatened if we have a debilitating condition.
    effect eCondition = GetFirstEffect(oMonster);
    while ( GetIsEffectValid(eCondition) )
    {
        // See if this condition is one of the negatives we care about.
        int nType = GetEffectType(eCondition);
        if ( nType == EFFECT_TYPE_ABILITY_DECREASE          ||
             nType == EFFECT_TYPE_AC_DECREASE               ||
             nType == EFFECT_TYPE_CURSE                     ||
             nType == EFFECT_TYPE_DAMAGE_IMMUNITY_DECREASE  ||
             nType == EFFECT_TYPE_DISEASE                   ||
             nType == EFFECT_TYPE_ENTANGLE                  ||
             nType == EFFECT_TYPE_MOVEMENT_SPEED_DECREASE   ||
             nType == EFFECT_TYPE_NEGATIVELEVEL             ||
             nType == EFFECT_TYPE_POISON                    ||
             nType == EFFECT_TYPE_SKILL_DECREASE            ||
             nType == EFFECT_TYPE_SLOW  )
            // We feel threatened (and we don't care by whom).
            return TRUE;

        // Update the loop.
        eCondition = GetNextEffect(oMonster);
    }

    // Everything seems to be well enough.
    return FALSE;
}


// Destroys oItem in a puff of dust.
void RustItem(object oItem)
{
    effect eRustVFX = EffectVisualEffect(VFX_IMP_DUST_EXPLOSION);
    object oPossessor = GetItemPossessor(oItem);
    location lItem = GetLocation( (oPossessor == OBJECT_INVALID) ? oItem : oPossessor);
    object oRusted = OBJECT_INVALID;
    object oSelf = OBJECT_SELF;
    float fWeight = 0.0;

    // Safety check (since this is sometimes called on a delay).
    if ( GetAreaFromLocation(lItem) != GetArea(oSelf) )
        return;

    // Destruction & visual effect.
    DestroyObject(oItem, 0.1);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eRustVFX, lItem);
    // Special handling for Shelgarn's pesky :) blade.
    if ( GetTag(oPossessor) == "X2_S_FAERIE001" )
    {
        DestroyObject(oPossessor, 0.2);
        oPossessor = OBJECT_INVALID;
    }

    // Determine how much scrap metal will be left behind.
    if ( !GetHasInventory(oItem) )
    {
        fWeight = GetItemMetalContent(oItem);
        // Really should not be calling this for rust pile items, but just in case...
        if ( GetTag(oItem) == RUST_PILE_TAG )
            fWeight /= RUST_PILE_BIAS;
    }
    else if ( oPossessor == OBJECT_INVALID )
    {
        // Bags on the ground treat their entire contents as one item.
        // May be an oversimplification, but it can keep the rustie focused
        // on this metal, which is good if this was a distraction.
        fWeight = GetInventoryMetal(oItem) + GetItemMetalContent(oItem);
        // Contents will be destroyed when the bag is.
    }
    else
    {
        // Possessed bags will be shredded, leaving contents intact.
        fWeight = GetItemMetalContent(oItem);
        // Copy items to the possessor's inventory.
        object oContents = GetFirstItemInInventory(oItem);
        while ( oContents != OBJECT_INVALID )
        {
            CopyItem(oContents, oPossessor, TRUE);
            oContents = GetNextItemInInventory(oItem);
        }
    }

    // Need some substance to leave behind a rust pile.
    if ( fWeight > 0.5 )
    {
        oRusted = CreateObject(OBJECT_TYPE_ITEM, RUST_PILE_RESREF, lItem);
        ConfigureRustItem(oRusted, fWeight);
    }
    // Update our quarry if needed.
    if ( GetLocalObject(oSelf, LV_RUST_TRACKING) == oItem )
        SetLocalObject(oSelf, LV_RUST_TRACKING,
                       (oRusted != OBJECT_INVALID) ? oRusted : oPossessor);
}

