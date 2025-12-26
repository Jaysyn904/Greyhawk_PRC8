// ********************************************************************************
// mrl_weapongen
/*
    Merle's Random Weapon Generator
    version 1.2
    For complete information, see the readme.html file.

*/
// ********************************************************************************
// Created By:   Merle (merle.nwn@gmail.com)
// Updated by WoG for better efficiency (and some logical errors)
// Last updated: April, 2018 by The Krit
// ********************************************************************************

// ********************************************************************************
#include "prc_x2_itemprop"
#include "mrl_items"

const int MAXLOOPS = 50;  // After this number of loops, punt to another treasure system. (TMIs occur in the 80-90 range.)
const string ALTERNATE_SCRIPT = "nw_o2_classweap"; // Call this when MAXLOOPS is exceeded.

const int IGNORE_ALIGNMENT = TRUE; // Set to FALSE to make sure item properties match the PC's alignment.


// ********************************************************************************
// Convenience constants for more compact source code.

// (*_MODEL_* and *_COLOR_* have the same values)
const int WEAP_PART_TOP    = ITEM_APPR_WEAPON_MODEL_TOP;
const int WEAP_PART_MIDDLE = ITEM_APPR_WEAPON_MODEL_MIDDLE;
const int WEAP_PART_BOTTOM = ITEM_APPR_WEAPON_MODEL_BOTTOM;
const int WEAP_PART_SIMPLE = 0;

const int WEAPON_COLOR  = ITEM_APPR_TYPE_WEAPON_COLOR;
const int WEAPON_MODEL  = ITEM_APPR_TYPE_WEAPON_MODEL;
const int WEAPON_SIMPLE = ITEM_APPR_TYPE_SIMPLE_MODEL;

// ********************************************************************************

// Structure to allow multiple values to be returned by the functions that
// generate random item properties.
struct PROPERTY {
    itemproperty prop;
    string name;
    int alignment; // (Assume defaults to 0, which is ALIGNMENT_ANY.)
    int flag;      // Boolean flag indicating a special case. (Assume defaults to FALSE.)
};

// ********************************************************************************

// Choses a random integer in the indicated range (endpoints are included),
// skipping some values. Skipped values must be in increasing order.
// The first endpoint is used when USE_CEP is FALSE, and nothing is skipped.
// There is no check for inverted ranges nor to make sure skipped points are in the range.
// Negative numbers are reserved for flags.
int RandSkip(int iStart, int iEnd, int iEndCEP, int iSkip1, int iSkip2=-1, int iSkip3=-1, int iSkip4=-1, int iSkip5=-1);
// Choses a random integer in the indicated ranges (endpoints are included).
// HOWEVER, only the first range will be used if USE_CEP is FALSE.
// There is no check for overlaps nor for inverted ranges.
// Negative numbers are reserved for flags.
int Ranges(int iStart1, int iEnd1, int iStart2, int iEnd2, int iStart3=-1, int iEnd3=-1, int iStart4=-1, int iEnd4=-1);
// Returns a descriptive name for a damage type, with more intense names for greater damage.
string DamageName(int nDamageType, int nDamageBonus);
// Generates a given enhancement/attack/damage property as appropriate for the
// base item. This assumes that nBonus is in the 1 to 5 range.
struct PROPERTY make_simple_enhancement(int nBaseItem, int nBonus);
// Generates a given enhancement/attack/damage vs. alignment group property as
// appropriate for the base item. This assumes that nBonus is in the 1 to 5 range.
// nVersus must be ALIGNMENT_EVIL or ALIGNMENT_GOOD.
struct PROPERTY make_alignment_enhancement(int nBaseItem, int nBonus, int nVersus);
// Generates a given enhancement/attack/damage vs. racial group property as
// appropriate for the base item. This assumes that nBonus is in the 1 to 5 range.
// nVersus must be IP_CONST_RACIALTYPE_*. sVersus is included in the name.
struct PROPERTY make_racial_enhancement(int nBaseItem, int nBonus, int nVersus, string sVersus);
// Generates a random illumination property.
// Use nAlignment to restrict results (on the good-evil axis).
struct PROPERTY make_illumination(int nBaseItem, int nAlignment=ALIGNMENT_ALL);
// Generates a random miscellaneous property.
// This includes, but is not limited to, keen, poisonous, physical damage, and feats.
// The .flag field is set to TRUE if the property inflicts poison.
struct PROPERTY make_misc(int nBaseItem, int nTopLevel);
// Generates a random damage or spell property.
// Use nAlignment to restrict results (on the good-evil axis).
// The .flag field is set to TRUE if the property is a cast-spell type.
struct PROPERTY make_damage(int nBaseItem, int nTopLevel, int nBottomLevel, int nAlignment=ALIGNMENT_ALL);
// Generates a random enhancement property.
// Set bSkip to TRUE to skip creating a property (it's more convenient to check here).
// Set bHasPoison to TRUE if the weapon already will inflict poison.
// Use nAlignment to restrict results (on the good-evil axis).
struct PROPERTY make_enhancement(int nBaseItem, int bSkip, int bHasPoison, int nAlignment=ALIGNMENT_ALL);

// Adds an item property, but only if it does not make the item too rich.
// Returns FALSE if the property was not kept.
int AddItemPropCapped(object oItem, itemproperty ipAdd, int nLevelCheck, int nTopLevel);
// Adds alignment restrictions to oItem.
// Will restrict oItem to nPrimaryAlign.
// If the primary and compare alignments differ, also alow neutrals.
void LimitUse(object oItem, int nPrimaryAlign, int nCompareAlign);
// Create a weapon of the given type and try to give it properties so it ends up
// (ILR-wise) in the [nBottomLevel, nTopLevel] interval.
// Setting nAlignment (good-evil) will in some cases tailor the weapon to that alignment.
// lBackup is a location for creating a work container, if that is needed.
object CreateRandomWeaponProps(int nWeaponType, int nLevelCheck, int nTopLevel, int nBottomLevel, int nAlignment, location lBackup);
// Sets the name of oItem, building on the pieces provided by the random properties.
void SetGeneratedName(object oItem, int nWeaponType, string sPiece1, string sPiece2, string sPiece3, string sPiece4);

// Randomizes the appearance of oWeapon, destroying oWeapon and returning the
// modified weapon. Pass nWeaponType because it's convenient.
object RandomizeAppearance(object oWeapon, int nWeaponType);

// Determines the type of weapon (BASE_ITEM_*) to create.
int GetWeaponToUse(int nWeaponType, int nFeatCheck, object oPC);
// Checks to see if oPC has the proficency needed to wield nWeaponType (a
// BASE_ITEM_* constant).
int CanUse(object oPC, int nWeaponType);
// Given a BASE_ITEM_*, returns a ResRef that will create one.
string GetResRefForType(int nWeaponType);
// Given a BASE_ITEM_*, returns a name for that type of object.
string GetNameForType(int nWeaponType);
// Given a BASE_ITEM_* and a ITEM_APPR_WEAPON_MODEL_*, returns a model index.
int GetModelForTypePart(int nWeaponType, int nPart);

// ***********************************************************************************

void debug(string sText) {
    return; // Reduce overhead in production.
    if (GetLocalInt(GetModule(), "DebugMode") == 1) {
        SendMessageToPC(GetFirstPC(), "[DEBUG]: " + sText);
        WriteTimestampedLogEntry(sText);
    }
}

// Choses a random integer in the indicated range (endpoints are included),
// skipping some values. Skipped values must be in increasing order.
// The first endpoint is used when USE_CEP is FALSE, and nothing is skipped.
// There is no check for inverted ranges nor to make sure skipped points are in the range.
// Negative numbers are reserved for flags.
int RandSkip(int iStart, int iEnd, int iEndCEP, int iSkip1, int iSkip2=-1, int iSkip3=-1, int iSkip4=-1, int iSkip5=-1)
{
    // Easy case: if no CEP, just one range.
    if ( !USE_CEP )
        return Random(iEnd - iStart + 1) + iStart;

    // Count how many numbers to skip.
    int iSkipCount = 1 + (iSkip2 == -1 ? 0 : 1) + (iSkip3 == -1 ? 0 : 1)
                       + (iSkip4 == -1 ? 0 : 1) + (iSkip5 == -1 ? 0 : 1);

    int iChoice = Random(iEndCEP - iStart + 1 - iSkipCount) + iStart;

    if ( iChoice < iSkip1 )
        return iChoice;
    ++iChoice;

    if ( iChoice < iSkip2  ||  iSkip2 == -1 )
        return iChoice;
    ++iChoice;

    if ( iChoice < iSkip3  ||  iSkip3 == -1 )
        return iChoice;
    ++iChoice;

    if ( iChoice < iSkip4  ||  iSkip4 == -1 )
        return iChoice;
    ++iChoice;

    if ( iChoice < iSkip5  ||  iSkip5 == -1 )
        return iChoice;
    ++iChoice;

    return iChoice;
}

// Choses a random integer in the indicated ranges (endpoints are included).
// HOWEVER, only the first range will be used if USE_CEP is FALSE.
// There is no check for overlaps nor for inverted ranges.
// Negative numbers are reserved for flags.
int Ranges(int iStart1, int iEnd1, int iStart2, int iEnd2, int iStart3=-1, int iEnd3=-1, int iStart4=-1, int iEnd4=-1)
{
    // Easy case: if no CEP, just one range.
    if ( !USE_CEP )
        return Random(iEnd1 - iStart1 + 1) + iStart1;

    // Determine the number of possibilities.
    int iLength1 = iEnd1 - iStart1 + 1;
    int iLength2 = iEnd2 - iStart2 + 1;
    int iLength3 = (iEnd3 == -1) ? 0 : iEnd3 - iStart3 + 1;
    int iLength4 = (iEnd4 == -1) ? 0 : iEnd4 - iStart4 + 1;

    int iChoice = Random(iLength1 + iLength2 + iLength3 + iLength4);

    // Find the range for this choice.

    if ( iChoice < iLength1 )
        return iChoice + iStart1;
    iChoice -= iLength1;

    if ( iChoice < iLength2 )
        return iChoice + iStart2;
    iChoice -= iLength2;

    if ( iChoice < iLength3 )
        return iChoice + iStart3;
    iChoice -= iLength3;

    return iChoice + iStart4;
}

// ********************************************************************************

// Generates a random weapon for the PC
// - oTreasure:    the container to place the item in.
// - oPC:          the PC the item is being made for.
// - nFeatCheck:   checks to see if the PC needs to have the proper feats to use
//                 the weapon
//                 FEAT_CHECK_NO - doesn't check feats
//                 FEAT_CHECK_YES - checks for proper feats (default)
//                 FEAT_CHECK_STRONG - weights for items the PC has specialized
//                      feats for
// - nLevelCheck:  checks to see if the PC needs to have the proper level to match
//                 the level requirements of the weapon.
//                 LEVEL_CHECK_NO - doesn't check the PC's level
//                 LEVEL_CHECK_YES - checks the level as specified by nTopLevel
//                      and nBottomLevel (default)
//                 LEVEL_CHECK_STATIC - the item's level requirements will be
//                      between nBottomLevel and nTopLevel, and will not look at
//                      the PC's level.
// - nTopLevel:    the generated weapon will have a level requirement no greater
//                 then the PC's level plus this number.
// - nBottomLevel: the generated weapon will have a level requirement no less
//                 then the PC's level minus this number.
// - nWeaponType:  if you wish to create a specific weapon type, use BASE_ITEM_*
//                 here. If this BASE_ITEM_INVALID, then a random weapon type is
//                 selected. If this does not meat the nFeatCheck stipulation,
//                 then a random weapon is selected.
object CreateRandomWeapon(object oTreasure, object oPC = OBJECT_INVALID, int nFeatCheck = FEAT_CHECK_NO, int nLevelCheck = LEVEL_CHECK_YES, int nTopLevel = 1, int nBottomLevel = 4, int nWeaponType = BASE_ITEM_INVALID);
object CreateRandomWeapon(object oTreasure, object oPC, int nFeatCheck, int nLevelCheck, int nTopLevel, int nBottomLevel, int nWeaponType)
{
    // Convert a relative level check to a static one.
    if ( nLevelCheck == LEVEL_CHECK_YES ) {
        int nHD = GetHitDice(oPC);

        // If oPC is not a creature, remove level restrictions.
        if ( nHD == 0 )
            nLevelCheck = LEVEL_CHECK_NO;
        else {
            // Convert to static levels
            nTopLevel    = nHD + nTopLevel;
            nBottomLevel = nHD - nBottomLevel;
            // Cap the top level to 20, preserving the range.
            if ( nTopLevel > 20 ) {
                int nShift = nTopLevel - 20;
                nTopLevel -= nShift;
                nBottomLevel -= nShift;
            }
        }
    }
    // Sanity check
    if (nBottomLevel > nTopLevel)
        nBottomLevel = nTopLevel;

    // Generate a weapon.
    nWeaponType = GetWeaponToUse(nWeaponType, nFeatCheck, oPC);
    object oWeapon = CreateRandomWeaponProps(nWeaponType, nLevelCheck, nTopLevel, nBottomLevel,
                                             IGNORE_ALIGNMENT ? ALIGNMENT_ALL : GetAlignmentGoodEvil(oPC),
                                             GetLocation(oTreasure));
    if ( OBJECT_INVALID == oWeapon )
        return OBJECT_INVALID;

    // Alter appearance.
    oWeapon = RandomizeAppearance(oWeapon, nWeaponType);
    // Set a random stack size if supported.
    if ( IsThrownWeapon(nWeaponType)  ||  IsAmmo(nWeaponType) )
        SetItemStackSize(oWeapon, 10 + Random(10));
    // Copy Item to the treasure container
    object oReturn = CopyItem(oWeapon, oTreasure, TRUE);
    DestroyObject(oWeapon);
    // return the result
    return oReturn;
}


// ***********************************************************************************
// Returns a descriptive name for a damage type, with more intense names for greater damage.
string DamageName(int nDamageType, int nDamageBonus)
{
    switch ( nDamageType )
    {
        case IP_CONST_DAMAGETYPE_FIRE:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Heat";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Fire";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Combustion";

                default: // The die rolls
                    return "Conflagaration";
            }

        case IP_CONST_DAMAGETYPE_COLD:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Frost";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Ice";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Freezing";

                default: // The die rolls
                    return "Winter";
            }

        case IP_CONST_DAMAGETYPE_SONIC:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Noise";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Sound";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Fury";

                default: // The die rolls
                    return "Thunder";
            }

        case IP_CONST_DAMAGETYPE_ELECTRICAL:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Jolting";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Energy";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Electricity";

                default: // The die rolls
                    return "Lightning";
            }

        case IP_CONST_DAMAGETYPE_NEGATIVE:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Blasphemy";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Darkness";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Perversity";

                default: // The die rolls
                    return "Malevolence";
            }

        case IP_CONST_DAMAGETYPE_DIVINE:
            switch ( nDamageBonus )
            {
                case IP_CONST_DAMAGEBONUS_1:
                    return "Piety";

                case IP_CONST_DAMAGEBONUS_2:
                case IP_CONST_DAMAGEBONUS_3:
                case IP_CONST_DAMAGEBONUS_4:
                    return "Holiness";

                case IP_CONST_DAMAGEBONUS_5:
                case IP_CONST_DAMAGEBONUS_6:
                case IP_CONST_DAMAGEBONUS_7:
                case IP_CONST_DAMAGEBONUS_8:
                    return "Divinity";

                default: // The die rolls
                    return "Godliness";
            }
    }
    // Default that should never be seen.
    return "Uncertainty";
}

// ***********************************************************************************
// Generates a given enhancement/attack/damage property as appropriate for the
// base item. This assumes that nBonus is in the 1 to 5 range.
struct PROPERTY make_simple_enhancement(int nBaseItem, int nBonus)
{
    struct PROPERTY retval;

    // Ammo gets a non-stacking damage bonus.
    if ( nBaseItem == BASE_ITEM_BULLET )
        retval.prop = ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_BLUDGEONING, nBonus);
    else if ( IsAmmo(nBaseItem) )
        retval.prop = ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_PIERCING, nBonus);

    // Projectile launchers get an attack bonus.
    else if ( IsBowOrSling(nBaseItem) )
        retval.prop = ItemPropertyAttackBonus(nBonus);

    // Everything else (melee or thrown) gets enhancement.
    else
        retval.prop = ItemPropertyEnhancementBonus(nBonus);

    retval.name = " +" + IntToString(nBonus);
    return retval;
}

// ***********************************************************************************
// Generates a given enhancement/attack/damage vs. alignment group property as
// appropriate for the base item. This assumes that nBonus is in the 1 to 5 range.
// nVersus must be ALIGNMENT_EVIL or ALIGNMENT_GOOD.
struct PROPERTY make_alignment_enhancement(int nBaseItem, int nBonus, int nVersus)
{
    struct PROPERTY retval;

    // Different representations of alignments.
    int nAlignIP;
    string sVersus;
    if ( ALIGNMENT_GOOD == nVersus ) {
        nAlignIP = IP_CONST_ALIGNMENTGROUP_GOOD;
        sVersus = " versus Good";
        retval.alignment = ALIGNMENT_EVIL;
    }
    else {
        nAlignIP = IP_CONST_ALIGNMENTGROUP_EVIL;
        sVersus = " versus Evil";
        retval.alignment = ALIGNMENT_GOOD;
    }

    // Ammo gets a non-stacking damage bonus.
    if ( nBaseItem == BASE_ITEM_BULLET )
        retval.prop = ItemPropertyDamageBonusVsAlign(nAlignIP, IP_CONST_DAMAGETYPE_BLUDGEONING, nBonus);
    else if ( IsAmmo(nBaseItem) )
        retval.prop = ItemPropertyDamageBonusVsAlign(nAlignIP, IP_CONST_DAMAGETYPE_PIERCING, nBonus);

    // Projectile launchers get an attack bonus.
    else if ( IsBowOrSling(nBaseItem) )
        retval.prop = ItemPropertyAttackBonusVsAlign(nAlignIP, nBonus);

    // Everything else (melee or thrown) gets enhancement.
    else
        retval.prop = ItemPropertyEnhancementBonusVsAlign(nAlignIP, nBonus);

    retval.name = " +" + IntToString(nBonus) + sVersus;
    return retval;
}

// ***********************************************************************************
// Generates a given enhancement/attack/damage vs. racial group property as
// appropriate for the base item. This assumes that nBonus is in the 1 to 5 range.
// nVersus must be IP_CONST_RACIALTYPE_*. sVersus is included in the name.
struct PROPERTY make_racial_enhancement(int nBaseItem, int nBonus, int nVersus, string sVersus)
{
    struct PROPERTY retval;

    // Ammo gets a non-stacking damage bonus.
    if ( nBaseItem == BASE_ITEM_BULLET )
        retval.prop = ItemPropertyDamageBonusVsRace(nVersus, IP_CONST_DAMAGETYPE_BLUDGEONING, nBonus);
    else if ( IsAmmo(nBaseItem) )
        retval.prop = ItemPropertyDamageBonusVsRace(nVersus, IP_CONST_DAMAGETYPE_PIERCING, nBonus);

    // Projectile launchers get an attack bonus.
    else if ( IsBowOrSling(nBaseItem) )
        retval.prop = ItemPropertyAttackBonusVsRace(nVersus, nBonus);

    // Everything else (melee or thrown) gets enhancement.
    else
        retval.prop = ItemPropertyEnhancementBonusVsRace(nVersus, nBonus);

    retval.name = " +" + IntToString(nBonus) + " versus " + sVersus;
    return retval;
}

// ***********************************************************************************
// Generates a random illumination property.
// Use nAlignment to restrict results (on the good-evil axis).
struct PROPERTY make_illumination(int nBaseItem, int nAlignment=ALIGNMENT_ALL)
{
    struct PROPERTY retval;

    // No light for ammo.
    if ( IsAmmo(nBaseItem) )
        return retval;

    // Determines which property, if any, to generate.
    int nSelection = Random(40);
    // Selections 1-6 are the ones that are alignment-restricted.
    if ( 1 <= nSelection  && nSelection <= 6 ) {
        // If alignment matters, map 1..6 to 1..2 if good, 3..4 if evil, 5..6 if neutral.
        // We don't need to preserve order, only the distribution.
        switch ( nAlignment ) {
            case ALIGNMENT_GOOD:    nSelection = 1 + nSelection%2; break;
            case ALIGNMENT_EVIL:    nSelection = 3 + nSelection%2; break;
            case ALIGNMENT_NEUTRAL: nSelection = 5 + nSelection%2; break;
        }
    }

    // One chance for dim light
    if ( 0 == nSelection ) {
        retval.prop = ItemPropertyLight(IP_CONST_LIGHTBRIGHTNESS_DIM, IP_CONST_LIGHTCOLOR_WHITE);
        retval.name = "Polished ";
        return retval;
    }

    // Even-odd determines low light vs. normal light.
    int nBrightness = (nSelection % 2) ? IP_CONST_LIGHTBRIGHTNESS_LOW :
                                         IP_CONST_LIGHTBRIGHTNESS_NORMAL;

    // Each light colors spans the brightness choices.
    // (Since we skipped 0, we need to subtract 1 to make the math work right.)
    switch ( (nSelection-1) / 2 )
    {
        case 0: // Selections 1-2; good only.
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_WHITE);
            retval.name = "Bright ";
            retval.alignment = ALIGNMENT_GOOD;
            break;

        case 1: // Selections 3-4; evil only.
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_RED);
            retval.name = "Ruddy ";
            retval.alignment = ALIGNMENT_EVIL;
            break;

        case 2: // Selections 5-6; neutral only.
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_PURPLE);
            retval.name = "Lustrous ";
            retval.alignment = ALIGNMENT_NEUTRAL;
            break;

        case 3: // Selections 7-8
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_BLUE);
            retval.name = "Brilliant ";
            break;

        case 4: // Selections 9-10
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_ORANGE);
            retval.name = "Sanguine ";
            break;

        case 5: // Selections 11-12
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_YELLOW);
            retval.name = "Luminous ";
            break;

        case 6: // Selections 13-14
            retval.prop = ItemPropertyLight(nBrightness, IP_CONST_LIGHTCOLOR_GREEN);
            retval.name = "Vivid ";
            break;

        // No default. For selections 15+, there is no light property.
    }
    return retval;
}

// ***********************************************************************************
// Generates a random miscellaneous property.
// This includes, but is not limited to, keen, poisonous, physical damage, and feats.
// The .flag field is set to TRUE if the property inflicts poison.
struct PROPERTY make_misc(int nBaseItem, int nTopLevel)
{
    struct PROPERTY retval;

    // Determines which property, if any, to generate.
    int nSelection = Random(34);

    // Range 0-4: keen, attack bonus, mighty, and stacking damage bonus
    if ( 4 >= nSelection ) {
        // Thrown weapons get a (physical, not base type) damage bonus (+1 through +5).
        if ( IsThrownWeapon(nBaseItem) ) {
            // To be correct, there should be a call to IPGetDamageBonusConstantFromNumber()
            // for the damage parameter. However, we've been getting TMI's and the constants
            // for +1 through +5 are 1 through 5.
            retval.prop = ItemPropertyDamageBonus(IP_CONST_DAMAGETYPE_BLUDGEONING, nSelection + 1);
            retval.name = "Hefty ";
        }
        // Non-thrown ranged weapons get a mighty bonus (+1 through +5).
        else if ( IsBowOrSling(nBaseItem) ) {
            retval.prop = ItemPropertyMaxRangeStrengthMod(nSelection + 1);
            retval.name = "Mighty ";
        }
        else if ( !IsAmmo(nBaseItem) ) {
            switch ( nSelection ) {
                case 0:
                case 1:
                    retval.prop = ItemPropertyKeen();
                    retval.name = "Keen ";
                    break;
                case 2:
                    retval.prop = ItemPropertyAttackBonus(1);
                    retval.name = "Nimble ";
                    break;
                case 3:
                    retval.prop = ItemPropertyAttackBonus(2);
                    retval.name = "Quick ";
                    break;
                case 4:
                    retval.prop = ItemPropertyAttackBonus(3);
                    retval.name = "Fleet ";
                    break;
            }
        }
    }

    // Range 5-7: bonus feats
    else if ( 7 >= nSelection ) {
        if ( IsRangedWeapon(nBaseItem) ) {
            retval.prop = ItemPropertyBonusFeat(IP_CONST_FEAT_POINTBLANK);
            retval.name = "Accurate ";
        }
        else if ( !IsAmmo(nBaseItem) ) {
            switch ( nSelection % 3 ) // Using modulo so we don't assume the precise selection range.
            {
                case 0:
                    retval.prop = ItemPropertyBonusFeat(IP_CONST_FEAT_POWERATTACK);
                    retval.name = "Powerful ";
                    break;
                case 1:
                    retval.prop = ItemPropertyBonusFeat(IsLargeWeapon(nBaseItem) ?
                                                            IP_CONST_FEAT_MOBILITY :
                                                            IP_CONST_FEAT_AMBIDEXTROUS);
                    retval.name = "Balanced ";
                    break;
                case 2:
                    retval.prop = ItemPropertyBonusFeat(IP_CONST_FEAT_KNOCKDOWN);
                    retval.name = "Dexterous ";
                    break;
            }
        }
    }

    // Range 8-13: poison
    else if ( 13 >= nSelection ) {
        // Launchers cannot be poisonous.
        if ( !IsBowOrSling(nBaseItem) ) {
            int nSaveDC, nAbility;
            switch ( nSelection % 6 ) // Using modulo so we don't assume the precise selection range.
            {
                case 0: nAbility = IP_CONST_POISON_1D2_DEXDAMAGE; break;
                case 1: nAbility = IP_CONST_POISON_1D2_CONDAMAGE; break;
                case 2: nAbility = IP_CONST_POISON_1D2_STRDAMAGE; break;
                case 3: nAbility = IP_CONST_POISON_1D2_INTDAMAGE; break;
                case 4: nAbility = IP_CONST_POISON_1D2_WISDAMAGE; break;
                case 5: nAbility = IP_CONST_POISON_1D2_CHADAMAGE; break;
            }
            // Random poison strength.
            switch ( Random(5) )
            {
                case 0: nSaveDC = IP_CONST_ONHIT_SAVEDC_14; retval.name = "Harmful ";   break;
                case 1: nSaveDC = IP_CONST_ONHIT_SAVEDC_16; retval.name = "Nocuous ";   break;
                case 2: nSaveDC = IP_CONST_ONHIT_SAVEDC_18; retval.name = "Toxic ";     break;
                case 3: nSaveDC = IP_CONST_ONHIT_SAVEDC_20; retval.name = "Poisonous "; break;
                case 4: nSaveDC = IP_CONST_ONHIT_SAVEDC_22; retval.name = "Venomous ";  break;
            }
            retval.prop = ItemPropertyOnHitProps(IP_CONST_ONHIT_ITEMPOISON, nSaveDC, nAbility);
            retval.flag = TRUE;
        }
    }

    // Range 14-16: extra damage type and non-stacking damage bonus
    else if ( 16 >= nSelection ) {
        if ( IsBowOrSling(nBaseItem) ) {
            retval.prop = ItemPropertyExtraRangeDamageType(IP_CONST_DAMAGETYPE_SLASHING);
            retval.name = "Cutting ";
        }
        else if ( IsThrownWeapon(nBaseItem) ) {
            retval.prop = ItemPropertyExtraRangeDamageType(IP_CONST_DAMAGETYPE_BLUDGEONING);
            retval.name = "Penetrating ";
        }
        else {
            int nBonus = 2 - (Random(3) % 2); // 1 or 2, but more likely to be 2.
            int nType;
            if ( IsBludgeon(nBaseItem) ) { // (and piercing-bludgeoning)
                nType = IP_CONST_DAMAGETYPE_BLUDGEONING;
                retval.name = (nBonus > 1) ? "Weighted " : "Hefty ";
            }
            else if ( IsPiercing(nBaseItem) ) {
                nType = IP_CONST_DAMAGETYPE_PIERCING;
                retval.name = (nBonus > 1) ? "Barbed " : "Razor ";
            }
            else { // Slashing (and piercing-slashing)
                nType = IP_CONST_DAMAGETYPE_SLASHING;
                retval.name = (nBonus > 1) ? "Serrated " : "Jagged ";
            }
            retval.prop = ItemPropertyDamageBonus(nType, nBonus);
        }
    }

    // Range 17: on-hit cast spell
    else if ( 17 == nSelection ) {
        // Launchers do not support on-hit.
        if ( !IsBowOrSling(nBaseItem) ) {
            // The second parameter should be an IP_CONST_ONHIT_SAVEDC_* constant.
            // Since these range from 0 to 6 (DCs 14 to 26), we can use Random()
            // and reduce the instruction count (help avoid TMI).
            retval.prop = ItemPropertyOnHitProps(IP_CONST_ONHIT_CASTSPELL_ENTANGLE, Random(5) + 1);
            retval.name = "Entangling ";
        }
    }

    // Range 18: skill boost
    else if ( 18 == nSelection ) {
        // Parry is useful only in melee.
        if ( !IsAmmo(nBaseItem)  &&  !IsRangedWeapon(nBaseItem) ) {
            int nBonus = Random(5) + (nTopLevel/3); // When top level is 20, bonus is 6-10.
            if ( nBonus > 0 ) {
                retval.prop = ItemPropertySkillBonus(SKILL_PARRY, nBonus);
                retval.name = "Agile ";
            }
        }
    }

    // For selections 19+, there is no miscellaneous property.

    return retval;
}

// ***********************************************************************************
// Generates a random damage or spell property.
// Use nAlignment to restrict results (on the good-evil axis).
// The .flag field is set to TRUE if the property is a cast-spell type.
struct PROPERTY make_damage(int nBaseItem, int nTopLevel, int nBottomLevel, int nAlignment=ALIGNMENT_ALL)
{
    struct PROPERTY retval;

    // Choose an alignment to use for alignment restrictions.
    int nUseAlign = (ALIGNMENT_EVIL == nAlignment) ? ALIGNMENT_EVIL :
                    (ALIGNMENT_GOOD == nAlignment) ? ALIGNMENT_GOOD :
                    Random(2)                      ? ALIGNMENT_EVIL : ALIGNMENT_GOOD;


    // Determines which property, if any, to generate.
    int nSelection = Random(140);

    // Range 0-44: damage bonus (5 types, 9 amounts each)
    if ( 44 >= nSelection ) {
        if ( !IsBowOrSling(nBaseItem) ) {
            int nDamageBonus, nDamageType;
            if ( 15 < nTopLevel )
                switch ( nSelection%9 )
                {
                    case 0: nDamageBonus = IP_CONST_DAMAGEBONUS_1;   break;
                    case 1: nDamageBonus = IP_CONST_DAMAGEBONUS_2;   break;
                    case 2: nDamageBonus = IP_CONST_DAMAGEBONUS_3;   break;
                    case 3: nDamageBonus = IP_CONST_DAMAGEBONUS_4;   break;
                    case 4: nDamageBonus = IP_CONST_DAMAGEBONUS_5;   break;
                    case 5: nDamageBonus = IP_CONST_DAMAGEBONUS_6;   break;
                    case 6: nDamageBonus = IP_CONST_DAMAGEBONUS_1d4; break;
                    case 7: nDamageBonus = IP_CONST_DAMAGEBONUS_1d6; break;
                    case 8: nDamageBonus = IP_CONST_DAMAGEBONUS_1d8; break;
                }
            else
                switch ( nSelection%9 )
                {
                    case 0: nDamageBonus = IP_CONST_DAMAGEBONUS_3;   break;
                    case 1: nDamageBonus = IP_CONST_DAMAGEBONUS_4;   break;
                    case 2: nDamageBonus = IP_CONST_DAMAGEBONUS_5;   break;
                    case 3: nDamageBonus = IP_CONST_DAMAGEBONUS_6;   break;
                    case 4: nDamageBonus = IP_CONST_DAMAGEBONUS_7;   break;
                    case 5: nDamageBonus = IP_CONST_DAMAGEBONUS_8;   break;
                    case 6: nDamageBonus = IP_CONST_DAMAGEBONUS_2d4; break;
                    case 7: nDamageBonus = IP_CONST_DAMAGEBONUS_2d6; break;
                    case 8: nDamageBonus = IP_CONST_DAMAGEBONUS_2d8; break;
                }
            switch ( nSelection/9 )
            {
                case 0: nDamageType = IP_CONST_DAMAGETYPE_FIRE;       break;
                case 1: nDamageType = IP_CONST_DAMAGETYPE_COLD;       break;
                case 2: nDamageType = IP_CONST_DAMAGETYPE_SONIC;      break;
                case 3: nDamageType = IP_CONST_DAMAGETYPE_ELECTRICAL; break;
                default:
                    // Alignment-based damage.
                    nDamageType = (ALIGNMENT_EVIL == nUseAlign) ? IP_CONST_DAMAGETYPE_NEGATIVE :
                                                                  IP_CONST_DAMAGETYPE_DIVINE;
                    retval.alignment = nUseAlign;
            }
            retval.prop = ItemPropertyDamageBonus(nDamageType, nDamageBonus);
            retval.name = " of " + DamageName(nDamageType, nDamageBonus);
        }
    }

    // Range 45-52: on-hit properties (4 results, 2 duration/percent combos each)
    else if ( 52 >= nSelection ) {
        if ( !IsBowOrSling(nBaseItem) ) {
            // Normalize the selection to the 0-7 range.
            int nNormal = nSelection % 8;
            // Choose the condition to inflict
            int nCondition;
            switch ( nNormal / 2 ) {
                case 0: nCondition = IP_CONST_ONHIT_BLINDNESS; retval.name = " of Blinding";  break;
                case 1: nCondition = IP_CONST_ONHIT_CONFUSION; retval.name = " of Confusion"; break;
                case 2: nCondition = IP_CONST_ONHIT_SILENCE;   retval.name = " of Silence";   break;
                case 3: nCondition = IP_CONST_ONHIT_WOUNDING;  retval.name = " of Wounding";  break;
            }
            // Choose the duration.
            int nDuration = (nNormal % 2) ? IP_CONST_ONHIT_DURATION_25_PERCENT_3_ROUNDS :
                                            IP_CONST_ONHIT_DURATION_50_PERCENT_2_ROUNDS;
            // The save DC depends on the top level allowed.
            int nSaveDC = (nTopLevel > 20) ? IP_CONST_ONHIT_SAVEDC_26 :
                          (nTopLevel > 15) ? IP_CONST_ONHIT_SAVEDC_22 :
                          (nTopLevel > 10) ? IP_CONST_ONHIT_SAVEDC_18 :
                                             IP_CONST_ONHIT_SAVEDC_14;

            retval.prop = ItemPropertyOnHitProps(nCondition, nSaveDC, nDuration);
        }
    }

    // Range 53-60: on-hit cast spell (8 possibilities).
    else if ( 60 >= nSelection ) {
        if ( !IsBowOrSling(nBaseItem) ) {
            int nSpell, nLevel;
            switch ( nSelection % 8 ) // Using modulo to avoid assuming the exact selection numbers.
            {
                case 0:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_ENTANGLE;
                    nLevel = Random(5) + nTopLevel/3;
                    retval.name = " of Entanglement";
                    break;
                case 1:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_ENTANGLE;
                    nLevel = Random(5) + nTopLevel/3 + 10;
                    retval.name = " of Entanglement";
                    break;
                case 2:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_LESSER_DISPEL;
                    nLevel = 5;
                    retval.name = " of Minor Dispelling";
                    break;
                case 3:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_DISPEL_MAGIC;
                    nLevel = 10;
                    retval.name = " of Dispelling";
                    break;
                case 4:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_SCARE;
                    nLevel = Random(5) + 1;
                    retval.name = " of Fear";
                    break;
                case 5:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_SCARE;
                    nLevel = Random(5) + 6;
                    retval.name = " of Fear";
                    break;
                case 6:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_SLOW;
                    nLevel = Random(5) + 1;
                    retval.name = " of Sloth";
                    break;
                case 7:
                    nSpell = IP_CONST_ONHIT_CASTSPELL_SLOW;
                    nLevel = Random(5) + 6;
                    retval.name = " of Sloth";
                    break;
            }
            retval.prop = ItemPropertyOnHitCastSpell(nSpell, nLevel);
        }
    }

    // Range 61-69: cast spell
    else if ( 69 >= nSelection ) {
        if ( !IsAmmo(nBaseItem)  &&  !IsThrownWeapon(nBaseItem) ) {
            int nNumUses = (nBottomLevel < 16) ?
                                (Random(2) ? IP_CONST_CASTSPELL_NUMUSES_1_USE_PER_DAY :
                                             IP_CONST_CASTSPELL_NUMUSES_2_USES_PER_DAY) :
                                (Random(2) ? IP_CONST_CASTSPELL_NUMUSES_2_USES_PER_DAY :
                                             IP_CONST_CASTSPELL_NUMUSES_3_USES_PER_DAY);
            int nSpell;
            switch ( nSelection % 9 ) // Using modulo to avoid assuming the exact selection numbers.
            {
                case 0:
                    nSpell = (nBottomLevel < 10) ? IP_CONST_CASTSPELL_BURNING_HANDS_2 :
                                                   IP_CONST_CASTSPELL_BURNING_HANDS_5;
                    retval.name = " of Burning Hands";
                    break;
                case 1:
                    nSpell = IP_CONST_CASTSPELL_DOOM_5;
                    retval.name = " of Doom";
                    break;
                case 2:
                    nSpell = (nTopLevel < 5) ? IP_CONST_CASTSPELL_MAGIC_MISSILE_3 :
                             Random(2)       ? IP_CONST_CASTSPELL_MAGIC_MISSILE_5 :
                                               IP_CONST_CASTSPELL_MAGIC_MISSILE_9;
                    retval.name = " of Magic Missiles";
                    break;
                case 3:
                    nSpell = Random(2) ? IP_CONST_CASTSPELL_SUMMON_CREATURE_I_2 :
                                         IP_CONST_CASTSPELL_SUMMON_CREATURE_I_5;
                    retval.name = " of Lesser Summoning";
                    break;
                case 4:
                    nSpell = IP_CONST_CASTSPELL_SUMMON_CREATURE_III_5;
                    retval.name = " of Summoning";
                    break;
                case 5:
                    nSpell = Random(2) ? IP_CONST_CASTSPELL_SUMMON_CREATURE_IV_7 :
                                         IP_CONST_CASTSPELL_SUMMON_CREATURE_V_9;
                    retval.name = " of Greater Summoning";
                    break;
                case 6:
                    nSpell = IP_CONST_CASTSPELL_WAR_CRY_7;
                    retval.name = " of War Cry";
                    break;
                case 7:
                    // No bless for evil characters.
                    if ( ALIGNMENT_EVIL == nUseAlign ) {
                        nSpell = IP_CONST_CASTSPELL_BESTOW_CURSE_5;
                        retval.name = " of Cursing";
                        retval.alignment = ALIGNMENT_EVIL;
                    }
                    else {
                        nSpell = IP_CONST_CASTSPELL_BLESS_2;
                        retval.name = " of Blessing";
                        retval.alignment = ALIGNMENT_GOOD;
                    }
                    break;
                case 8:
                    // No holy shield for evil characters.
                    if ( ALIGNMENT_EVIL == nUseAlign ) {
                        nSpell = (nBottomLevel < 10) ?
                                    (Random(2) ? IP_CONST_CASTSPELL_NEGATIVE_ENERGY_RAY_3 :
                                                 IP_CONST_CASTSPELL_NEGATIVE_ENERGY_RAY_5) :
                                    (Random(2) ? IP_CONST_CASTSPELL_NEGATIVE_ENERGY_RAY_7 :
                                                 IP_CONST_CASTSPELL_NEGATIVE_ENERGY_RAY_9);
                        retval.name = " of Negative Energy";
                        retval.alignment = ALIGNMENT_EVIL;
                    }
                    else {
                        nSpell = (nBottomLevel < 10) ? IP_CONST_CASTSPELL_SHIELD_OF_FAITH_5 :
                                                       IP_CONST_CASTSPELL_WORD_OF_FAITH_13;
                        retval.name = " of Faith";
                        retval.alignment = ALIGNMENT_GOOD;
                    }
                    break;
            }
            retval.prop = ItemPropertyCastSpell(nSpell, nNumUses);
            retval.flag = TRUE;
        }
    }

    // No damage/spell property for 70+.

    return retval;
}

// ***********************************************************************************
// Generates a random enhancement property.
// Set bSkip to TRUE to skip creating a property (it's more convenient to check here).
// Set bHasPoison to TRUE if the weapon already will inflict poison.
// Use nAlignment to restrict results (on the good-evil axis).
struct PROPERTY make_enhancement(int nBaseItem, int bSkip, int bHasPoison, int nAlignment=ALIGNMENT_ALL)
{
    // Quick abort (no enhancement if the weapon casts spells).
    if ( bSkip ) {
        struct PROPERTY retval;
        return retval;
    }

    // Determines which property, if any, to generate.
    int nSelection = Random(102);

    // Regular enhancement/attack/damage bonus, +1 to +5.
    if ( 6 >= nSelection ) {
        // Original code had bonuses up to +7, which for damage meant +1 to +5 and
        // +d4 and +d6. So making the name match the property would take extra effort.
        // To keep things simple and in line w/ WoG treasure level, force +1 to +5.
        return make_simple_enhancement(nBaseItem, nSelection%5 + 1);
    }

    // Possible vs. good enhancement/attack/damage bonus, +1 to +5.
    else if ( 11 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        int nBonus = nSelection%5 + 1;

        // Good is not encouraged to fight itself.
        if ( nAlignment = ALIGNMENT_GOOD )
            return make_simple_enhancement(nBaseItem, nBonus);
        else
            return make_alignment_enhancement(nBaseItem, nBonus, ALIGNMENT_GOOD);
    }

    // Possible vs. evil enhancement/attack/damage bonus, +1 to +5.
    else if ( 16 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        int nBonus = nSelection%5 + 1;

        // Evil is not encouraged to fight itself.
        if ( nAlignment = ALIGNMENT_EVIL )
            return make_simple_enhancement(nBaseItem, nBonus);
        else
            return make_alignment_enhancement(nBaseItem, nBonus, ALIGNMENT_EVIL);
    }

    // Vs. undead enhancement/attack/damage bonus, +1 to +5.
    else if ( 21 >= nSelection ) {
        if ( !bHasPoison ) // Since undead are not poisonable.
            // Get a +1 to +5 bonus without assuming specific selection numbers.
            return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_UNDEAD, "Undead");
    }

    // Vs. elemental enhancement/attack/damage bonus, +1 to +5.
    else if ( 26 >= nSelection ) {
        if ( !bHasPoison ) // Since constructs are not poisonable.
            // Get a +1 to +5 bonus without assuming specific selection numbers.
            return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_ELEMENTAL, "Elementals");
    }

    // Vs. construct enhancement/attack/damage bonus, +1 to +5.
    else if ( 31 >= nSelection ) {
        if ( !bHasPoison ) // Since elementals are not poisonable.
            // Get a +1 to +5 bonus without assuming specific selection numbers.
            return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_CONSTRUCT, "Constructs");
    }

    // Vs. dragon enhancement/attack/damage bonus, +1 to +5.
    else if ( 36 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_DRAGON, "Dragons");
    }

    // Vs. outsider enhancement/attack/damage bonus, +1 to +5.
    else if ( 41 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_OUTSIDER, "Outsiders");
    }

    // Vs. shapechanger enhancement/attack/damage bonus, +1 to +5.
    else if ( 46 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_SHAPECHANGER, "Shapechangers");
    }

    // Vs. giant enhancement/attack/damage bonus, +1 to +5.
    else if ( 51 >= nSelection ) {
        // Get a +1 to +5 bonus without assuming specific selection numbers.
        return make_racial_enhancement(nBaseItem, nSelection%5 + 1, IP_CONST_RACIALTYPE_GIANT, "Giants");
    }

    // No enhancement for 52+.

    struct PROPERTY retval;
    return retval;
}

// ***********************************************************************************
// Adds an item property, but only if it does not make the item too rich.
// Returns FALSE if the property was not kept.
int AddItemPropCapped(object oItem, itemproperty ipAdd, int nLevelCheck, int nTopLevel)
{
    // Use safe add in case duplicate props were generated.
    // While this could mess up undoing the add, it seems rare enough to not
    // worry about. (A workaround should be possible, if needed.)
    IPSafeAddItemProperty(oItem, ipAdd);

    // Verify the cap.
    if ( nLevelCheck != LEVEL_CHECK_NO )
        if ( GetItemLevel(oItem) > nTopLevel ) {
            RemoveItemProperty(oItem, ipAdd);
            return FALSE;
        }
    return TRUE;
}

// ***********************************************************************************
// Adds alignment restrictions to oItem.
// Will restrict oItem to nPrimaryAlign.
// If the primary and compare alignments differ, also alow neutrals.
void LimitUse(object oItem, int nPrimaryAlign, int nCompareAlign)
{
    AddItemProperty(DURATION_TYPE_PERMANENT,
                    ItemPropertyLimitUseByAlign(nPrimaryAlign),
                    oItem);
    // Allow use by neutrals, too?
    if ( nCompareAlign != nPrimaryAlign )
        AddItemProperty(DURATION_TYPE_PERMANENT,
                        ItemPropertyLimitUseByAlign(ALIGNMENT_NEUTRAL),
                        oItem);
}

// ***********************************************************************************
// Create a weapon of the given type and try to give it properties so it ends up
// (ILR-wise) in the [nBottomLevel, nTopLevel] interval.
// Setting nAlignment (good-evil) will in some cases tailor the weapon to that alignment.
// lBackup is a location for creating a work container, if that is needed.
object CreateRandomWeaponProps(int nWeaponType, int nLevelCheck, int nTopLevel, int nBottomLevel, int nAlignment, location lBackup)
{
    string sResRef = GetResRefForType(nWeaponType);
    // Sanity check
    if ( "" == sResRef ) {
        ExecuteScript(ALTERNATE_SCRIPT, OBJECT_SELF);
        return OBJECT_INVALID;
    }

    // Get the chest in which to design items.
    object oTempChest = GetObjectByTag("mrl_dummychest");
    if (!GetIsObjectValid(oTempChest)) {
        //debug("Could not find dummy chest with tag <mrl_dummychest>. Attempting to create one.");
        // The chest does not exist in the module. We create it, then destroy it when we're done.
        oTempChest = CreateObject(OBJECT_TYPE_PLACEABLE, "mrl_dummychest", lBackup);
        DestroyObject(oTempChest); // Note: not actually destroyed until this script finishes.
    }

    // Each iteration tries to make a suitable weapon.
    //debug("CreateRandomWeaponProps: About to start main loop");
    int nCount = 0;
    while ( ++nCount <= MAXLOOPS ) {
        int nUseAlign = nAlignment;

        // Generate some random properties.
        struct PROPERTY prop1 = make_illumination(nWeaponType, nUseAlign);
        if ( ALIGNMENT_ALL == nUseAlign )
            nUseAlign = prop1.alignment;

        struct PROPERTY prop2 = make_misc(nWeaponType, nTopLevel);

        struct PROPERTY prop3 = make_damage(nWeaponType, nTopLevel, nBottomLevel, nUseAlign);
        if ( ALIGNMENT_ALL == nUseAlign )
            nUseAlign = prop3.alignment;

        struct PROPERTY prop4 = make_enhancement(nWeaponType, prop3.flag, prop1.flag, nUseAlign);
        if ( ALIGNMENT_ALL == nUseAlign )
            nUseAlign = prop4.alignment;

        // Create the item in the temp chest (for later designing).
        object oItem = CreateItemOnObject(sResRef, oTempChest, 1, "mrl_random");
        IPRemoveAllItemProperties(oItem, DURATION_TYPE_PERMANENT); // Just to be sure
        if ( BASE_ITEM_WHIP == nWeaponType )
            AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyBonusFeat(IP_CONST_FEAT_DISARM_WHIP), oItem);

        if ( !AddItemPropCapped(oItem, prop1.prop, nLevelCheck, nTopLevel) )
            prop1.name = "";
        if ( !AddItemPropCapped(oItem, prop2.prop, nLevelCheck, nTopLevel) )
            prop2.name = "";
        if ( !AddItemPropCapped(oItem, prop3.prop, nLevelCheck, nTopLevel) )
            prop3.name = "";
        if ( !AddItemPropCapped(oItem, prop4.prop, nLevelCheck, nTopLevel) )
            prop4.name = "";

        // Add alignment restrictions?
        if ( !IGNORE_ALIGNMENT ) {
            if ( prop1.alignment != ALIGNMENT_ALL )
                // If restricted by light, do not add neutrals as a second allowed alignment.
                LimitUse(oItem, prop1.alignment, prop1.alignment);

            else if ( prop3.alignment != ALIGNMENT_ALL )
                LimitUse(oItem, prop3.alignment, nAlignment);

            else if ( prop4.alignment != ALIGNMENT_ALL )
                LimitUse(oItem, prop4.alignment, nAlignment);
        }

        // Verify the weapon falls within the allowed level restrictions,
        // unless nLevelCheck is LEVEL_CHECK_NO. If the check fails, try again.
        if ( nLevelCheck != LEVEL_CHECK_NO ) {
            int nItemLevel = GetItemLevel(oItem);
            if ( nItemLevel < nBottomLevel  ||  nItemLevel > nTopLevel ) {
                //debug("level " + IntToString(GetItemLevel(oItem)) + " inappropriate for level range " + IntToString(nBottomLevel) + " to " + IntToString(nTopLevel) + ".");
                // The level of the item is inappropriate for the PC
                DestroyObject(oItem);
                oItem = OBJECT_INVALID;
            }
        }

        // If we succeeded, set the name and return.
        if ( GetIsObjectValid(oItem) ) {
            SetGeneratedName(oItem, nWeaponType, prop1.name, prop2.name, prop3.name, prop4.name);
            return oItem;
        }
        //debug("  CreateRandomWeaponProps: at end of loop, nCount = "+IntToString(nCount));
    }

    // Punt to another system (nw_o2_classweap).
    //debug("  *** CreateRandomWeaponProps: Too many iterations ("+IntToString(nCount)+"). Calling "+ALTERNATE_SCRIPT+" instead.");
    ExecuteScript(ALTERNATE_SCRIPT, OBJECT_SELF);
    return OBJECT_INVALID;
}

// ***********************************************************************************
// Sets the name of oItem, building on the pieces provided by the random properties.
void SetGeneratedName(object oItem, int nWeaponType, string sPiece1, string sPiece2, string sPiece3, string sPiece4)
{
    string sName = sPiece1 + sPiece2 + GetNameForType(nWeaponType) + sPiece3 + sPiece4;
    SetName(oItem, sName);
}

// Creates a modified copy of an item, similar to CopyItemAndModify, but the original
// is destroyed after a successful copy. (Variables are always copied.)
// As shorthands, use WEAPON_* for nType, and WEAP_PART_* for nIndex. Otherwise, the
// parameters match those of CopyItemAndModify.
object ModifyItem(object oItem, int nType, int nIndex, int nNewValue)
{
    object oNewItem = CopyItemAndModify(oItem, nType, nIndex, nNewValue, TRUE);
    if ( GetIsObjectValid(oNewItem) ) {
        DestroyObject(oItem);
        return oNewItem;
    }
    // Something went wrong; keep the old item.
    return oItem;
}

// ***********************************************************************************
// Randomizes the appearance of oWeapon, destroying oWeapon and returning the
// modified weapon. Pass nWeaponType because it's convenient.
object RandomizeAppearance(object oWeapon, int nWeaponType)
{
    // Simple models have but a single thing that can be set.
    if ( HasSimpleModel(nWeaponType) ) {
        int nModel = GetModelForTypePart(nWeaponType, WEAP_PART_SIMPLE);
        return ModifyItem(oWeapon, WEAPON_SIMPLE, WEAP_PART_SIMPLE, nModel);
    }

    // Most weapons have three parts, each with a choice of model and color.
    int nTopModel = GetModelForTypePart(nWeaponType, WEAP_PART_TOP);
    int nMidModel = GetModelForTypePart(nWeaponType, WEAP_PART_MIDDLE);
    int nBotModel = GetModelForTypePart(nWeaponType, WEAP_PART_BOTTOM);
    int nTopColor = Random(4) + 1;
    int nMidColor = Random(4) + 1;
    int nBotColor = Random(4) + 1;
    // Whip is a special case, with only one color.
    if ( BASE_ITEM_WHIP == nWeaponType ) {
        nTopColor = 1;
        nMidColor = 1;
        nBotColor = 1;
    }

    oWeapon = ModifyItem(oWeapon, WEAPON_MODEL, WEAP_PART_TOP,    nTopModel);
    oWeapon = ModifyItem(oWeapon, WEAPON_MODEL, WEAP_PART_MIDDLE, nMidModel);
    oWeapon = ModifyItem(oWeapon, WEAPON_MODEL, WEAP_PART_BOTTOM, nBotModel);
    oWeapon = ModifyItem(oWeapon, WEAPON_COLOR, WEAP_PART_TOP,    nTopColor);
    oWeapon = ModifyItem(oWeapon, WEAPON_COLOR, WEAP_PART_MIDDLE, nMidColor);
    oWeapon = ModifyItem(oWeapon, WEAPON_COLOR, WEAP_PART_BOTTOM, nBotColor);

    return oWeapon;
}

// ***********************************************************************************
// Determines the type of weapon (BASE_ITEM_*) to create.
int GetWeaponToUse(int nWeaponType, int nFeatCheck, object oPC)
{
    int nLoopCount;

    // Sanity check.
    if ( !GetIsObjectValid(oPC) )
        nFeatCheck = FEAT_CHECK_NO;

    if ( nFeatCheck == FEAT_CHECK_STRONG ) {
        // Prefer -- but don't limit ourselves to -- a weapon type that the PC
        // is highly proficient in. We select a random weapon type four times.
        // We stop at the first selected weapon the PC is highly proficient in. We want
        // to increase the chances of the PC getting a weapon they may find more useful,
        // not give them that same weapon every single time. If we don't get one, we
        // create the weapon as usual.
        nLoopCount = 0;
        while ( ++nLoopCount <= 4 ) {
            if ( IsHighlyProficient(oPC, nWeaponType) )
                return nWeaponType;

            // Next random type.
            nWeaponType = RandomWeaponType(TRUE);
        }
        // Code simplification: don't bother checking the last type for highly proficient.
    }

    // Skip proficiency check?
    if ( nFeatCheck == FEAT_CHECK_NO )
        return nWeaponType != BASE_ITEM_INVALID ? nWeaponType : RandomWeaponType();

    // Enforce the proficiency check, selecting random weapon types as needed.
    //debug("CreateRandomWeapon: About to start while () {proficent weapon type?}");
    nLoopCount = 0; // Prevent unusual, but possible, run-away loops.
    while ( ++nLoopCount < 100 ) {
        if ( CanUse(oPC, nWeaponType) )
            return nWeaponType;
        nWeaponType = RandomWeaponType();
    }

    // We are having trouble finding a weapon the PC is proficient in. So default to a
    // dagger. Everyone loves daggers, right?
    return BASE_ITEM_DAGGER;
}

// ***********************************************************************************
// Checks to see if oPC has the proficency needed to wield nWeaponType (a
// BASE_ITEM_* constant).
int CanUse(object oPC, int nWeaponType)
{
    switch ( nWeaponType )
    {
        // Simple and druid:
        case BASE_ITEM_SHORTSPEAR:
            if ( GetCreatureSize(oPC) <= CREATURE_SIZE_MEDIUM )
                return FALSE;
        case BASE_ITEM_SICKLE:
        case BASE_ITEM_TINY_SPEAR:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_SIMPLE, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_DRUID, oPC);

        // Simple, druid, monk, rogue, and wizard:
        case BASE_ITEM_QUARTERSTAFF:
            if ( GetCreatureSize(oPC) <= CREATURE_SIZE_MEDIUM )
                return FALSE;
        case BASE_ITEM_CLUB:
        case BASE_ITEM_DAGGER:
        case BASE_ITEM_KATAR:
        case BASE_ITEM_DAGGERASSASSIN:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_SIMPLE, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_DRUID, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_MONK, oPC)   ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_WIZARD, oPC);

        // Simple, druid, and rogue:
        case BASE_ITEM_DART:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_SIMPLE, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_DRUID, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC);

        // Simple, monk, rogue, and wizard:
        case BASE_ITEM_HEAVYCROSSBOW:
        case BASE_ITEM_LIGHTCROSSBOW:
        case BASE_ITEM_SLING:
        case BASE_ITEM_BOLT:
        case BASE_ITEM_BULLET:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_SIMPLE, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_MONK, oPC)   ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_WIZARD, oPC);

        // Simple and rogue:
        case BASE_ITEM_LIGHTMACE:
        case BASE_ITEM_MORNINGSTAR:
        case BASE_ITEM_HEAVY_MACE:
        case BASE_ITEM_LIGHTMACE2:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_SIMPLE, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC);

        // Martial and elf:
        case BASE_ITEM_LONGBOW:
            if ( GetCreatureSize(oPC) <= CREATURE_SIZE_MEDIUM )
                return FALSE;
        case BASE_ITEM_LONGSWORD:
        case 330: // CEP longsword2
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ELF, oPC);

        // Martial, elf, and rogue:
        case BASE_ITEM_RAPIER:
        case BASE_ITEM_SHORTBOW:
        case BASE_ITEM_ARROW:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ELF, oPC)     ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC);

        // Martial and druid:
        case BASE_ITEM_SCIMITAR:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_DRUID, oPC);

        // Martial, monk, and rogue:
        case BASE_ITEM_HANDAXE:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_MONK, oPC)    ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC);

        // Martial and rogue:
        case BASE_ITEM_SHORTSWORD:
        case BASE_ITEM_SAP:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_ROGUE, oPC);

        // Martial:
        case BASE_ITEM_GREATAXE:
        case BASE_ITEM_GREATSWORD:
        case BASE_ITEM_HALBERD:
        case BASE_ITEM_HEAVYFLAIL:
        case BASE_ITEM_TRIDENT:
        case BASE_ITEM_FALCHION1:
        case BASE_ITEM_FALCHION2:
        case BASE_ITEM_MAUL:
            if ( GetCreatureSize(oPC) <= CREATURE_SIZE_MEDIUM )
                return FALSE;
        case BASE_ITEM_BATTLEAXE:
        case BASE_ITEM_LIGHTFLAIL:
        case BASE_ITEM_LIGHTHAMMER:
        case BASE_ITEM_THROWINGAXE:
        case BASE_ITEM_WARHAMMER:
        case BASE_ITEM_GOAD:
        case BASE_ITEM_HEAVY_PICK:
        case BASE_ITEM_LIGHT_PICK:
        case BASE_ITEM_TRIDENT_1H:
        case 324: // CEP maug doublesword
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_MARTIAL, oPC);

        // Exotic and monk:
        case BASE_ITEM_KAMA:
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_NUNCHAKU:
        case BASE_ITEM_SAI:
        case BASE_ITEM_WINDFIREWHEEL:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_EXOTIC, oPC) ||
                   GetHasFeat(FEAT_WEAPON_PROFICIENCY_MONK, oPC);

        // Exotic:
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_DOUBLEAXE:
        case BASE_ITEM_SCYTHE:
        case BASE_ITEM_TWOBLADEDSWORD:
        case BASE_ITEM_DOUBLE_SCIMITAR:
        case BASE_ITEM_MERCURIALGREATSWORD:
            if ( GetCreatureSize(oPC) <= CREATURE_SIZE_MEDIUM )
                return FALSE;
        case BASE_ITEM_BASTARDSWORD:
        case BASE_ITEM_KATANA:
        case BASE_ITEM_KUKRI:
        case BASE_ITEM_WHIP:
        case BASE_ITEM_DWARVENWARAXE:
        case BASE_ITEM_MERCURIALLONGSWORD:
        case BASE_ITEM_KUKRI2:
            return GetHasFeat(FEAT_WEAPON_PROFICIENCY_EXOTIC, oPC);
    }

    // Not a weapon? Cannot be proficient in it.
    return FALSE;
}


// ***********************************************************************************
// ITEM DEFINITIONS
// To add new base items to what can be created, add entries to the functions that
// follow these instructions (ResRef, name, and model). Probably also add it
// to RandomWeaponType so it can be picked at random.
// ***********************************************************************************


// ***********************************************************************************
// Given a BASE_ITEM_*, returns a ResRef that will create one.
string GetResRefForType(int nWeaponType)
{
    switch ( nWeaponType )
    {
        case BASE_ITEM_BASTARDSWORD:   return "nw_wswbs001";
        case BASE_ITEM_BATTLEAXE:      return "nw_waxbt001";
        case BASE_ITEM_CLUB:           return "nw_wblcl001";
        case BASE_ITEM_DAGGER:         return "nw_wswdg001";
        case BASE_ITEM_DART:           return "nw_wthdt001";
        case BASE_ITEM_DIREMACE:       return "nw_wdbma001";
        case BASE_ITEM_DOUBLEAXE:      return "nw_wdbax001";
        case BASE_ITEM_DWARVENWARAXE:  return "x2_wdwraxe001";
        case BASE_ITEM_GREATSWORD:     return "nw_wswgs001";
        case BASE_ITEM_GREATAXE:       return "nw_waxgr001";
        case BASE_ITEM_HALBERD:        return "nw_wplhb001";
        case BASE_ITEM_HANDAXE:        return "nw_waxhn001";
        case BASE_ITEM_HEAVYCROSSBOW:  return "nw_wbwxh001";
        case BASE_ITEM_HEAVYFLAIL:     return "nw_wblfh001";
        case BASE_ITEM_KAMA:           return "nw_wspka001";
        case BASE_ITEM_KATANA:         return "nw_wswka001";
        case BASE_ITEM_KUKRI:          return "nw_wspku001";
        case BASE_ITEM_LIGHTCROSSBOW:  return "nw_wbwxl001";
        case BASE_ITEM_LIGHTFLAIL:     return "nw_wblfl001";
        case BASE_ITEM_LIGHTHAMMER:    return "nw_wblhl001";
        case BASE_ITEM_LONGBOW:        return "nw_wbwln001";
        case BASE_ITEM_LONGSWORD:      return "nw_wswls001";
        case BASE_ITEM_LIGHTMACE:      return "nw_wblml001";
        case BASE_ITEM_MORNINGSTAR:    return "nw_wblms001";
        case BASE_ITEM_QUARTERSTAFF:   return "nw_wdbqs001";
        case BASE_ITEM_RAPIER:         return "nw_wswrp001";
        case BASE_ITEM_SCIMITAR:       return "nw_wswsc001";
        case BASE_ITEM_SCYTHE:         return "nw_wplsc001";
        case BASE_ITEM_SHORTBOW:       return "nw_wbwsh001";
        case BASE_ITEM_SHORTSWORD:     return "nw_wswss001";
        case BASE_ITEM_SHURIKEN:       return "nw_wthsh001";
        case BASE_ITEM_SICKLE:         return "nw_wspsc001";
        case BASE_ITEM_SLING:          return "nw_wbwsl001";
        case BASE_ITEM_SHORTSPEAR:     return "nw_wplss001";
        case BASE_ITEM_THROWINGAXE:    return "nw_wthax001";
        case BASE_ITEM_TRIDENT:        return "nw_wpltr001";
        case BASE_ITEM_TWOBLADEDSWORD: return "nw_wdbsw001";
        case BASE_ITEM_WARHAMMER:      return "nw_wblhw001";
        case BASE_ITEM_WHIP:           return "x2_it_wpwhip";

        case BASE_ITEM_ARROW:          return "nw_wamar001";
        case BASE_ITEM_BOLT:           return "nw_wambo001";
        case BASE_ITEM_BULLET:         return "nw_wambu001";

        // CEP weapons
        case BASE_ITEM_DOUBLE_SCIMITAR:      return "ZEP_XDBSC_001";
        case BASE_ITEM_FALCHION1:           return "ZEP_FALCHION";
        case BASE_ITEM_GOAD:                return "ZEP_GOAD";
        case BASE_ITEM_HEAVY_MACE:           return "ZEP_XBLMH_001";
        case BASE_ITEM_HEAVY_PICK:           return "ZEP_HEAVYPICK";
        case BASE_ITEM_KATAR:               return "ZEP_KATAR";
        case BASE_ITEM_LIGHT_PICK:           return "ZEP_LIGHTPICK";
        case BASE_ITEM_MAUL:                return "zep_xblma_001";
        case BASE_ITEM_MERCURIALGREATSWORD: return "ZEP_XSWGS_001";
        case BASE_ITEM_MERCURIALLONGSWORD:  return "ZEP_XSWML_001";
        case BASE_ITEM_NUNCHAKU:            return "ZEP_NUNCHAKU";
        case BASE_ITEM_SAI:                 return "ZEP_SAI";
        case BASE_ITEM_SAP:                 return "ZEP_SAP";
        case BASE_ITEM_TINY_SPEAR:          return "crpi_shortspear";
        case BASE_ITEM_WINDFIREWHEEL:       return "ZEP_WINDFIRE";
    }
    // Unknown type.
    return "";
}

// ***********************************************************************************
// Given a BASE_ITEM_*, returns a name for that type of object.
string GetNameForType(int nWeaponType)
{
    // Some items have alternative names that pop up 1/4 of the time.

    switch ( nWeaponType )
    {
        case BASE_ITEM_BASTARDSWORD:   return Random(4) ? "Bastard Sword" : "Cleaver";
        case BASE_ITEM_BATTLEAXE:      return Random(4) ? "Battleaxe" : "War Hatchet";
        case BASE_ITEM_CLUB:           return Random(4) ? "Club" : !Random(4) ? "Cudgel" :
                                                                   !Random(3) ? "Shillelagh" :
                                                                   !Random(2) ? "Truncheon" :
                                                                                "Bastinado";
        case BASE_ITEM_DAGGER:         return Random(4) ? "Dagger" : !Random(3) ? "Knife" :
                                                                     !Random(2) ? "Stiletto" :
                                                                                  "Skiver";
        case BASE_ITEM_DART:           return "Dart";
        case BASE_ITEM_DIREMACE:       return "Dire Mace";
        case BASE_ITEM_DOUBLEAXE:      return "Double Axe";
        case BASE_ITEM_DWARVENWARAXE:  return Random(4) ? "Dwarven War Axe" : "Dwarf Hatchet";
        case BASE_ITEM_GREATSWORD:     return Random(4) ? "Great Sword" : "Claymore";
        case BASE_ITEM_GREATAXE:       return "Greataxe";
        case BASE_ITEM_HALBERD:        return "Halberd";
        case BASE_ITEM_HANDAXE:        return Random(4) ? "Handaxe" : "Hatchet";
        case BASE_ITEM_HEAVYCROSSBOW:  return "Heavy Crossbow";
        case BASE_ITEM_HEAVYFLAIL:     return "Heavy Flail";
        case BASE_ITEM_KAMA:           return "Kama";
        case BASE_ITEM_KATANA:         return "Katana";
        case BASE_ITEM_KUKRI:          return "Kukri";
        case BASE_ITEM_LIGHTCROSSBOW:  return "Light Crossbow";
        case BASE_ITEM_LIGHTFLAIL:     return "Light Flail";
        case BASE_ITEM_LIGHTHAMMER:    return Random(4) ? "Light Hammer" : "Gavel";
        case BASE_ITEM_LONGBOW:        return "Longbow";
        case BASE_ITEM_LONGSWORD:      return Random(4) ? "Longsword" : !Random(3) ? "Blade" :
                                                                        !Random(2) ? "Sabre" :
                                                                                     "Cutlass";
        case BASE_ITEM_LIGHTMACE:      return Random(4) ? "Mace" : !Random(4) ? "Cudgel" :
                                                                   !Random(3) ? "Shillelagh" :
                                                                   !Random(2) ? "Truncheon" :
                                                                                "Bastinado";
        case BASE_ITEM_MORNINGSTAR:    return Random(4) ? "Morningstar" : !Random(4) ? "Cudgel" :
                                                                          !Random(3) ? "Shillelagh" :
                                                                          !Random(2) ? "Truncheon" :
                                                                                       "Bastinado";
        case BASE_ITEM_QUARTERSTAFF:   return Random(4) ? "Quarterstaff" : !Random(2) ? "Staff" :
                                                                                        "Pole";
        case BASE_ITEM_RAPIER:         return "Rapier";
        case BASE_ITEM_SCIMITAR:       return "Scimitar";
        case BASE_ITEM_SCYTHE:         return "Scythe";
        case BASE_ITEM_SHORTBOW:       return "Shortbow";
        case BASE_ITEM_SHORTSWORD:     return Random(4) ? "Shortsword" : "Gladius";
        case BASE_ITEM_SHURIKEN:       return Random(4) ? "Shuriken" : "Throwing Star";
        case BASE_ITEM_SICKLE:         return "Sickle";
        case BASE_ITEM_SLING:          return "Sling";
        case BASE_ITEM_SHORTSPEAR:     return "Spear";
        case BASE_ITEM_THROWINGAXE:    return "Throwing Axe";
        case BASE_ITEM_TRIDENT:        return Random(4) ? "Trident" : "Fork";
        case BASE_ITEM_TWOBLADEDSWORD: return "Two-Bladed Sword";
        case BASE_ITEM_WARHAMMER:      return Random(4) ? "Warhammer" : "Mallet";
        case BASE_ITEM_WHIP:           return Random(4) ? "Whip" : "Scourge";

        case BASE_ITEM_ARROW:          return "Arrow";
        case BASE_ITEM_BOLT:           return "Bolt";
        case BASE_ITEM_BULLET:         return "Bullet";

        // CEP weapons
        case BASE_ITEM_DOUBLE_SCIMITAR:      return "Double Scimitar";
        case BASE_ITEM_FALCHION1:           return "Falchion";
        case BASE_ITEM_GOAD:                return "Goad";
        case BASE_ITEM_HEAVY_MACE:           return "Heavy Mace";
        case BASE_ITEM_HEAVY_PICK:           return "Heavy Pick";
        case BASE_ITEM_KATAR:               return "Katar";
        case BASE_ITEM_LIGHT_PICK:           return "Light Pick";
        case BASE_ITEM_MAUL:                return "Maul";
        case BASE_ITEM_MERCURIALGREATSWORD: return "Mercurial Greatsword";
        case BASE_ITEM_MERCURIALLONGSWORD:  return "Mercurial Longsword";
        case BASE_ITEM_NUNCHAKU:            return "Nunchaku";
        case BASE_ITEM_SAI:                 return "Sai";
        case BASE_ITEM_SAP:                 return "Sap";
        case BASE_ITEM_TINY_SPEAR:          return Random(4) ? "Short Spear" : "Stick";
        case BASE_ITEM_WINDFIREWHEEL:       return "Wind Fire Wheel";
    }
    // Unknown type.
    return "Thing";
}


// ***********************************************************************************
// Given a BASE_ITEM_* and a WEAP_PART_*, returns a model index.
int GetModelForTypePart(int nWeaponType, int nPart)
{
    // Avoid missing models and (CEP) models that work only when all parts use
    // the same model index.

    switch ( nWeaponType )
    {
        case BASE_ITEM_BASTARDSWORD:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 6, 11, 11, 14, 18, 21, 22);
                    case WEAP_PART_MIDDLE: return Ranges(1, 6, 11, 23, 25, 25);
                    case WEAP_PART_BOTTOM: return Ranges(1, 6, 11, 11, 17, 20, 25, 25);
                }
                break;

        case BASE_ITEM_BATTLEAXE:    // battleaxe and dwarven waraxe share models
        case BASE_ITEM_DWARVENWARAXE:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return RandSkip(1, 8, 25, 14, 18, 22, 24);
                    case WEAP_PART_MIDDLE: return RandSkip(1, 6, 18,  7,  8, 13, 14, 17);
                    case WEAP_PART_BOTTOM: return RandSkip(1, 6, 16,  7,  8);
                }
                break;

        case BASE_ITEM_CLUB:               return Random(7) + 1;
        case BASE_ITEM_DAGGER:             return Random(6) + 1;
        case BASE_ITEM_DART:               return (Random(4)+1) * 10 + Random(3) + 1; // simple model
        case BASE_ITEM_DIREMACE:           return Random(4) + 1;

        case BASE_ITEM_DOUBLEAXE:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 3, 11, 11, 13, 14);
                    case WEAP_PART_MIDDLE: return Ranges(1, 3, 11, 12);
                    case WEAP_PART_BOTTOM: return Ranges(1, 3, 11, 18);
                }
                break;

        case BASE_ITEM_GREATSWORD:          // greatsword and mercurial version share models
        case BASE_ITEM_MERCURIALGREATSWORD:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 4, 8, 15);
                    case WEAP_PART_MIDDLE: return Ranges(1, 4, 8, 18);
                    case WEAP_PART_BOTTOM: return Ranges(1, 4, 8, 15);
                }
                break;

        case BASE_ITEM_GREATAXE:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 4, 11, 17, 19, 19, 21, 21);
                    case WEAP_PART_MIDDLE: return Ranges(1, 4, 11, 13);
                    case WEAP_PART_BOTTOM: return Ranges(1, 4, 11, 18);
                }
                break;

        case BASE_ITEM_HALBERD:            return Random(4) + 1;
        case BASE_ITEM_HANDAXE:            return Random(4) + 1;
        case BASE_ITEM_HEAVYCROSSBOW:      return Random(4) + 1;
        case BASE_ITEM_HEAVYFLAIL:         return Random(4) + 1;
        case BASE_ITEM_KAMA:               return 1;
        case BASE_ITEM_KATANA:             return Ranges(1, 4, 11, 12, 24, 25);
        case BASE_ITEM_KUKRI:              return 1;
        case BASE_ITEM_LIGHTCROSSBOW:      return Random(4) + 1;
        case BASE_ITEM_LIGHTFLAIL:         return Random(4) + 1;
        case BASE_ITEM_LIGHTHAMMER:        return Random(4) + 1;
        case BASE_ITEM_LONGBOW:            return Random(8) + 1;

        case BASE_ITEM_LONGSWORD:          // longsword and mercurial version share models
        case BASE_ITEM_MERCURIALLONGSWORD:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 8, 9, 14, 17, 20);
                    case WEAP_PART_MIDDLE: return Ranges(1, 8, 9, 20, 22, 25);
                    case WEAP_PART_BOTTOM: return Ranges(1, 8, 9, 11, 17, 25);
                }
                break;

        case BASE_ITEM_LIGHTMACE:          return Random(4) + 1;
        case BASE_ITEM_MORNINGSTAR:        return Random(4) + 1;
        case BASE_ITEM_QUARTERSTAFF:       return Random(4) + 1;

        case BASE_ITEM_RAPIER:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 4, 11, 12);
                    case WEAP_PART_MIDDLE: return Ranges(1, 4, 11, 24);
                    case WEAP_PART_BOTTOM: return Ranges(1, 4, 11, 16);
                }
                break;

        case BASE_ITEM_SCIMITAR:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 5, 11, 18);
                    case WEAP_PART_MIDDLE: return Ranges(1, 5, 11, 15);
                    case WEAP_PART_BOTTOM: return Ranges(1, 5, 11, 13);
                }
                break;

        case BASE_ITEM_SCYTHE:             return Random(3) + 1;
        case BASE_ITEM_SHORTBOW:           return Random(6) + 1;
        case BASE_ITEM_SHORTSWORD:         return Random(6) + 1;
        case BASE_ITEM_SHURIKEN:           return (Random(4)+1) * 10 + Random(3) + 1; // simple model
        case BASE_ITEM_SICKLE:             return 1;
        case BASE_ITEM_SLING:              return (Random(4)+1) * 10 + Random(4) + 1; // simple model

        case BASE_ITEM_SHORTSPEAR:         // Standard and CEP spears share models
        case BASE_ITEM_TINY_SPEAR:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return Ranges(1, 4, 8, 10);
                    case WEAP_PART_MIDDLE: return Ranges(1, 4, 6,  6);
                    case WEAP_PART_BOTTOM: return Ranges(1, 4, 6, 10);
                }
                break;

        case BASE_ITEM_THROWINGAXE:        return Random(4) + 1;
        case BASE_ITEM_TRIDENT:            return Ranges(1, 4, 7, 9);
        case BASE_ITEM_TWOBLADEDSWORD:     return Random(3) + 1;
        case BASE_ITEM_WARHAMMER:          return Random(6) + 1;

        case BASE_ITEM_WHIP:
                switch ( nPart )
                {
                    case WEAP_PART_TOP:    return 1; // CEP's part 9 leaves a gap in the icon.
                    case WEAP_PART_MIDDLE: return Ranges(1, 1, 21, 25);
                    case WEAP_PART_BOTTOM: return Ranges(1, 1, 9, 9);
                }
                break;

        case BASE_ITEM_ARROW:              return Random(3) + 1;
        case BASE_ITEM_BOLT:               return Random(3) + 1;
        case BASE_ITEM_BULLET:             return (Random(4)+1) * 10 + Random(3) + 1; // simple model

        // CEP weapons (minus ones that use standard appearances)
        case BASE_ITEM_DOUBLE_SCIMITAR:     return Random(3) + 1;
        case BASE_ITEM_FALCHION1:          return Random(5) + 1;
        case BASE_ITEM_GOAD:               return 1;
        case BASE_ITEM_HEAVY_MACE:          return Random(5) + 1;
        case BASE_ITEM_HEAVY_PICK:          return Random(4) + 1;
        case BASE_ITEM_KATAR:              return Random(4) + 1;
        case BASE_ITEM_LIGHT_PICK:          return Random(5) + 1;
        case BASE_ITEM_MAUL:               return Random(5) + 1;
        case BASE_ITEM_NUNCHAKU:           return Random(3) + 1;
        case BASE_ITEM_SAI:                return Random(2) + 1;
        case BASE_ITEM_SAP:                return 1;
        case BASE_ITEM_WINDFIREWHEEL:      return 1;
    }
    // Unknown type (or part).
    return 1;
}

