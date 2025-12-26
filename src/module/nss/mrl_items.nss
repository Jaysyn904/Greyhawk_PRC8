// ********************************************************************************
// mrl_items
/*
    Include file for functions relating to recognizing weapon types and
    features for Merle's Random Weapon Generator.
*/
// ********************************************************************************
// Created By:   Merle (merle.nwn@gmail.com)
// Updated by WoG for better efficiency (and some logical errors)
// Last updated: April, 2018
// ********************************************************************************

#include "zep_inc_main"
#include "prc_misc_const"

const int LEVEL_CHECK_NO = 0;
const int LEVEL_CHECK_YES = 1;
const int LEVEL_CHECK_STATIC = 2;
const int FEAT_CHECK_NO = 0;
const int FEAT_CHECK_YES = 1;
const int FEAT_CHECK_STRONG = 2;

const int USE_CEP = TRUE; // Set to TRUE to make use of CEP weapons and appearances.
const int BASE_ITEM_TINY_SPEAR = 210;

// ********************************************************************

// Given a BASE_ITEM_*, return if it is a bludgeoning (or piercing-bludgeoning) weapon.
int IsBludgeon(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a piercing (not piercing-slashing) weapon.
int IsPiercing(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a large (two-handed) weapon.
int IsLargeWeapon(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a ranged weapon.
int IsRangedWeapon(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a missile launcher.
int IsBowOrSling(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a thrown weapon.
int IsThrownWeapon(int nBaseItem);
// Given a BASE_ITEM_*, return if it is ammo.
int IsAmmo(int nBaseItem);
// Given a BASE_ITEM_*, return if it is a weapon with a simple (one part) model.
int HasSimpleModel(int nBaseItem);
// Given a BASE_ITEM_*, return if the PC is highly skilled with it... that is,
// they have focus or improved critical for the weapon.
int IsHighlyProficient(object oPC, int nWeaponType);
// Return level value of item
int GetItemLevel(object oItem);
// Chooses a supported weapon type (BASE_ITEM_*) at random.
// If bWithFeats is true, the choice is limited to those types with weapon-specific feats.
int RandomWeaponType(int bWithFeatsbWithFeats=FALSE);

// ********************************************************************


// Given a BASE_ITEM_*, return if it is a bludgeoning (or piercing-bludgeoning) weapon.
int IsBludgeon(int nBaseItem)
{
    switch ( nBaseItem)
    {
        case BASE_ITEM_BULLET:
        case BASE_ITEM_CLUB:
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_HEAVYFLAIL:
        case BASE_ITEM_LIGHTFLAIL:
        case BASE_ITEM_LIGHTHAMMER:
        case BASE_ITEM_LIGHTMACE:
        case BASE_ITEM_MORNINGSTAR:
        case BASE_ITEM_QUARTERSTAFF:
        case BASE_ITEM_SLING:
        case BASE_ITEM_WARHAMMER:

        case BASE_ITEM_HEAVY_MACE:
        case BASE_ITEM_LIGHTMACE2:
        case BASE_ITEM_MAUL:
        case BASE_ITEM_NUNCHAKU:
        case BASE_ITEM_SAI:
        case BASE_ITEM_SAP:
            return TRUE;
    }
    return FALSE;
}

// Given a BASE_ITEM_*, return if it is a piercing (not piercing-slashing) weapon.
int IsPiercing(int nBaseItem)
{
    switch ( nBaseItem)
    {
        case BASE_ITEM_ARROW:
        case BASE_ITEM_BOLT:
        case BASE_ITEM_DAGGER:
        case BASE_ITEM_DART:
        case BASE_ITEM_HEAVYCROSSBOW:
        case BASE_ITEM_LIGHTCROSSBOW:
        case BASE_ITEM_LONGBOW:
        case BASE_ITEM_RAPIER:
        case BASE_ITEM_SHORTBOW:
        case BASE_ITEM_SHORTSWORD:
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_SHORTSPEAR:
        case BASE_ITEM_TRIDENT:

        case BASE_ITEM_DAGGERASSASSIN:
        case BASE_ITEM_GOAD:
        case BASE_ITEM_HEAVY_PICK:
        case BASE_ITEM_KATAR:
        case BASE_ITEM_LIGHT_PICK:
        case BASE_ITEM_TINY_SPEAR:
        case BASE_ITEM_TRIDENT_1H:
            return TRUE;
    }
    return FALSE;
}

// Given a BASE_ITEM_*, return if it is a large (two-handed) weapon.
int IsLargeWeapon(int nBaseItem)
{
    switch ( nBaseItem)
    {
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_DOUBLEAXE:
        case BASE_ITEM_GREATAXE:
        case BASE_ITEM_GREATSWORD:
        case BASE_ITEM_HALBERD:
        case BASE_ITEM_HEAVYFLAIL:
        case BASE_ITEM_LONGBOW:
        case BASE_ITEM_QUARTERSTAFF:
        case BASE_ITEM_SCYTHE:
        case BASE_ITEM_SHORTSPEAR:
        case BASE_ITEM_TRIDENT:
        case BASE_ITEM_TWOBLADEDSWORD:

        case BASE_ITEM_DOUBLE_SCIMITAR:
        case BASE_ITEM_FALCHION1:
        case BASE_ITEM_FALCHION2:
        case BASE_ITEM_MAUL:
        case BASE_ITEM_MERCURIALGREATSWORD:
            return TRUE;
    }

    // Other weapons are medium or smaller.
    return FALSE;
}

// Given a BASE_ITEM_*, return if it is a ranged weapon.
int IsRangedWeapon(int nBaseItem)
{
    return IsThrownWeapon(nBaseItem)  ||  IsBowOrSling(nBaseItem);
}

// Given a BASE_ITEM_*, return if it is a missile launcher.
int IsBowOrSling(int nBaseItem)
{
    return nBaseItem == BASE_ITEM_HEAVYCROSSBOW  ||
           nBaseItem == BASE_ITEM_LIGHTCROSSBOW  ||
           nBaseItem == BASE_ITEM_LONGBOW        ||
           nBaseItem == BASE_ITEM_SHORTBOW       ||
           nBaseItem == BASE_ITEM_SLING;
}

// Given a BASE_ITEM_*, return if it is a thrown weapon.
int IsThrownWeapon(int nBaseItem)
{
    return nBaseItem == BASE_ITEM_DART      ||
           nBaseItem == BASE_ITEM_SHURIKEN  ||
           nBaseItem == BASE_ITEM_THROWINGAXE;
}

// Given a BASE_ITEM_*, return if it is ammo.
int IsAmmo(int nBaseItem)
{
    return nBaseItem == BASE_ITEM_ARROW  ||
           nBaseItem == BASE_ITEM_BOLT   ||
           nBaseItem == BASE_ITEM_BULLET;
}

// Given a BASE_ITEM_*, return if it is a weapon with a simple (one part) model.
int HasSimpleModel(int nBaseItem)
{
    return nBaseItem == BASE_ITEM_BULLET    ||
           nBaseItem == BASE_ITEM_DART      ||
           nBaseItem == BASE_ITEM_SHURIKEN  ||
           nBaseItem == BASE_ITEM_SLING;
}

// ********************************************************************
// Given a BASE_ITEM_*, return if the PC is highly skilled with it... that is,
// they have focus or improved critical for the weapon.
int IsHighlyProficient(object oPC, int nWeaponType)
{
    switch ( nWeaponType )
    {
        case BASE_ITEM_BASTARDSWORD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_BASTARD_SWORD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_BASTARD_SWORD, oPC);

        case BASE_ITEM_BATTLEAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_BATTLE_AXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_BATTLE_AXE, oPC);

        case BASE_ITEM_CLUB:
            return GetHasFeat(FEAT_WEAPON_FOCUS_CLUB, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_CLUB, oPC);

        case BASE_ITEM_DAGGER:
            return GetHasFeat(FEAT_WEAPON_FOCUS_DAGGER, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_DAGGER, oPC);

        case BASE_ITEM_DART:
            return GetHasFeat(FEAT_WEAPON_FOCUS_DART, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_DART, oPC);

        case BASE_ITEM_DIREMACE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_DIRE_MACE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_DIRE_MACE, oPC);

        case BASE_ITEM_DOUBLEAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_DOUBLE_AXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_DOUBLE_AXE, oPC);

        case BASE_ITEM_DWARVENWARAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_DWAXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_DWAXE, oPC);

        case BASE_ITEM_GREATSWORD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_GREAT_SWORD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_GREAT_SWORD, oPC);

        case BASE_ITEM_GREATAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_GREAT_AXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_GREAT_AXE, oPC);

        case BASE_ITEM_HALBERD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_HALBERD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_HALBERD, oPC);

        case BASE_ITEM_HANDAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_HAND_AXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_HAND_AXE, oPC);

        case BASE_ITEM_HEAVYCROSSBOW:
            return GetHasFeat(FEAT_WEAPON_FOCUS_HEAVY_CROSSBOW, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_HEAVY_CROSSBOW, oPC);

        case BASE_ITEM_HEAVYFLAIL:
            return GetHasFeat(FEAT_WEAPON_FOCUS_HEAVY_FLAIL, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_HEAVY_FLAIL, oPC);

        case BASE_ITEM_KAMA:
            return GetHasFeat(FEAT_WEAPON_FOCUS_KAMA, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_KAMA, oPC);

        case BASE_ITEM_KATANA:
            return GetHasFeat(FEAT_WEAPON_FOCUS_KATANA, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_KATANA, oPC);

        case BASE_ITEM_KUKRI:
            return GetHasFeat(FEAT_WEAPON_FOCUS_KUKRI, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_KUKRI, oPC);

        case BASE_ITEM_LIGHTCROSSBOW:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_CROSSBOW, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_CROSSBOW, oPC);

        case BASE_ITEM_LIGHTFLAIL:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_FLAIL, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_FLAIL, oPC);

        case BASE_ITEM_LIGHTHAMMER:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_HAMMER, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_HAMMER, oPC);

        case BASE_ITEM_LONGBOW:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LONGBOW, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LONGBOW, oPC);

        case BASE_ITEM_LONGSWORD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LONG_SWORD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LONG_SWORD, oPC);

        case BASE_ITEM_LIGHTMACE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_MACE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_MACE, oPC);

        case BASE_ITEM_MORNINGSTAR:
            return GetHasFeat(FEAT_WEAPON_FOCUS_MORNING_STAR, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_MORNING_STAR, oPC);

        case BASE_ITEM_QUARTERSTAFF:
            return GetHasFeat(FEAT_WEAPON_FOCUS_STAFF, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_STAFF, oPC);

        case BASE_ITEM_RAPIER:
            return GetHasFeat(FEAT_WEAPON_FOCUS_RAPIER, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_RAPIER, oPC);

        case BASE_ITEM_SCIMITAR:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SCIMITAR, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SCIMITAR, oPC);

        case BASE_ITEM_SCYTHE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SCYTHE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SCYTHE, oPC);

        case BASE_ITEM_SHORTBOW:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SHORTBOW, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SHORTBOW, oPC);

        case BASE_ITEM_SHORTSWORD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SHORT_SWORD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SHORT_SWORD, oPC);

        case BASE_ITEM_SHURIKEN:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SHURIKEN, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SHURIKEN, oPC);

        case BASE_ITEM_SICKLE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SICKLE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SICKLE, oPC);

        case BASE_ITEM_SLING:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SLING, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SLING, oPC);

        case BASE_ITEM_SHORTSPEAR:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SPEAR, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SPEAR, oPC);

        case BASE_ITEM_THROWINGAXE:
            return GetHasFeat(FEAT_WEAPON_FOCUS_THROWING_AXE, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_THROWING_AXE, oPC);

        case BASE_ITEM_TRIDENT:
            return GetHasFeat(FEAT_WEAPON_FOCUS_TRIDENT, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_TRIDENT, oPC);

        case BASE_ITEM_TWOBLADEDSWORD:
            return GetHasFeat(FEAT_WEAPON_FOCUS_TWO_BLADED_SWORD, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_TWO_BLADED_SWORD, oPC);

        case BASE_ITEM_WARHAMMER:
            return GetHasFeat(FEAT_WEAPON_FOCUS_WAR_HAMMER, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_WAR_HAMMER, oPC);

        case BASE_ITEM_WHIP:
            return GetHasFeat(FEAT_WEAPON_FOCUS_WHIP, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_WHIP, oPC);

        // Give ammo a shot -- check for a feat for a weapon that uses the ammo.

        case BASE_ITEM_ARROW:
            return GetHasFeat(FEAT_WEAPON_FOCUS_LONGBOW, oPC)       ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LONGBOW, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_FOCUS_SHORTBOW, oPC)      ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SHORTBOW, oPC);

        case BASE_ITEM_BOLT:
            return GetHasFeat(FEAT_WEAPON_FOCUS_HEAVY_CROSSBOW, oPC)       ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_HEAVY_CROSSBOW, oPC)  ||
                   GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_CROSSBOW, oPC)       ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_CROSSBOW, oPC);

        case BASE_ITEM_BULLET:
            return GetHasFeat(FEAT_WEAPON_FOCUS_SLING, oPC)  ||
                   GetHasFeat(FEAT_IMPROVED_CRITICAL_SLING, oPC);
    }
    // Not a weapon with associated feats.
    return FALSE;
}


// ********************************************************************

int GetItemLevel(object oItem)
{
    // If the item can be stacked, stack it to the max before getting the value.
    int nStackSize = GetItemStackSize(oItem);
    switch ( GetBaseItemType(oItem) )
    {
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_DART:
        case BASE_ITEM_THROWINGAXE:
            SetItemStackSize(oItem, 50);
            break;
        case BASE_ITEM_POTIONS:
            SetItemStackSize(oItem, 10);
            break;
        case BASE_ITEM_ARROW:
        case BASE_ITEM_BOLT:
        case BASE_ITEM_BULLET:
            SetItemStackSize(oItem, 99);
            break;
        default:
            SetItemStackSize(oItem, 1);
    }
    int nItemCost = GetGoldPieceValue(oItem);
    SetItemStackSize(oItem, nStackSize);

    // Get the item's max level; this comes from the standard itemvlaue.2da.
    if (nItemCost < 1000)    return  1;
    if (nItemCost < 1500)    return  2;
    if (nItemCost < 2500)    return  3;
    if (nItemCost < 3500)    return  4;
    if (nItemCost < 5000)    return  5;
    if (nItemCost < 6500)    return  6;
    if (nItemCost < 9000)    return  7;
    if (nItemCost < 12000)   return  8;
    if (nItemCost < 15000)   return  9;
    if (nItemCost < 19500)   return 10;
    if (nItemCost < 25000)   return 11;
    if (nItemCost < 30000)   return 12;
    if (nItemCost < 35000)   return 13;
    if (nItemCost < 40000)   return 14;
    if (nItemCost < 50000)   return 15;
    if (nItemCost < 65000)   return 16;
    if (nItemCost < 75000)   return 17;
    if (nItemCost < 90000)   return 18;
    if (nItemCost < 110000)  return 19;
    if (nItemCost < 130000)  return 20;
    if (nItemCost < 250000)  return 21;
    if (nItemCost < 500000)  return 22;
    if (nItemCost < 750000)  return 23;
    if (nItemCost < 1000000) return 24;
    if (nItemCost < 1200000) return 25;
    if (nItemCost < 1400000) return 26;
    if (nItemCost < 1600000) return 27;
    if (nItemCost < 1800000) return 28;
    if (nItemCost < 2000000) return 29;
    if (nItemCost < 2200000) return 30;
    if (nItemCost < 2400000) return 31;
    if (nItemCost < 2600000) return 32;
    if (nItemCost < 2800000) return 33;
    if (nItemCost < 3000000) return 34;
    if (nItemCost < 3200000) return 35;
    if (nItemCost < 3400000) return 36;
    if (nItemCost < 3600000) return 37;
    if (nItemCost < 3800000) return 38;
    if (nItemCost < 4000000) return 39;
    if (nItemCost < 4200000) return 40;
    if (nItemCost < 4400000) return 41;
    if (nItemCost < 4600000) return 42;
    if (nItemCost < 4800000) return 43;
    if (nItemCost < 5000000) return 44;
    if (nItemCost < 5200000) return 45;
    if (nItemCost < 5400000) return 46;
    if (nItemCost < 5600000) return 47;
    if (nItemCost < 5800000) return 48;
    if (nItemCost < 6000000) return 49;
    if (nItemCost < 6200000) return 50;
    if (nItemCost < 6400000) return 51;
    if (nItemCost < 6600000) return 52;
    if (nItemCost < 6800000) return 53;
    if (nItemCost < 7000000) return 54;
    if (nItemCost < 7200000) return 55;
    if (nItemCost < 7400000) return 56;
    if (nItemCost < 7600000) return 57;
    if (nItemCost < 7800000) return 58;
    if (nItemCost < 8000000) return 59;
                             return 60;
}

// ********************************************************************
// Chooses a supported weapon type (BASE_ITEM_*) at random.
// If bWithFeats is true, the choice is limited to those types with weapon-specific feats.
int RandomWeaponType(int bWithFeats=FALSE)
{
    switch ( Random(bWithFeats ? 39 : !USE_CEP ? 42 : 57) )
    {
        case  0: return BASE_ITEM_BASTARDSWORD;
        case  1: return BASE_ITEM_BATTLEAXE;
        case  2: return BASE_ITEM_CLUB;
        case  3: return BASE_ITEM_DAGGER;
        case  4: return BASE_ITEM_DART;
        case  5: return BASE_ITEM_DIREMACE;
        case  6: return BASE_ITEM_DOUBLEAXE;
        case  7: return BASE_ITEM_DWARVENWARAXE;
        case  8: return BASE_ITEM_GREATSWORD;
        case  9: return BASE_ITEM_GREATAXE;
        case 10: return BASE_ITEM_HALBERD;
        case 11: return BASE_ITEM_HANDAXE;
        case 12: return BASE_ITEM_HEAVYCROSSBOW;
        case 13: return BASE_ITEM_HEAVYFLAIL;
        case 14: return BASE_ITEM_KAMA;
        case 15: return BASE_ITEM_KATANA;
        case 16: return BASE_ITEM_KUKRI;
        case 17: return BASE_ITEM_LIGHTCROSSBOW;
        case 18: return BASE_ITEM_LIGHTFLAIL;
        case 19: return BASE_ITEM_LIGHTHAMMER;
        case 20: return BASE_ITEM_LONGBOW;
        case 21: return BASE_ITEM_LONGSWORD;
        case 22: return BASE_ITEM_LIGHTMACE;
        case 23: return BASE_ITEM_MORNINGSTAR;
        case 24: return BASE_ITEM_QUARTERSTAFF;
        case 25: return BASE_ITEM_RAPIER;
        case 26: return BASE_ITEM_SCIMITAR;
        case 27: return BASE_ITEM_SCYTHE;
        case 28: return BASE_ITEM_SHORTBOW;
        case 29: return BASE_ITEM_SHORTSWORD;
        case 30: return BASE_ITEM_SHURIKEN;
        case 31: return BASE_ITEM_SICKLE;
        case 32: return BASE_ITEM_SLING;
        case 33: return BASE_ITEM_SHORTSPEAR;
        case 34: return BASE_ITEM_THROWINGAXE;
        case 35: return BASE_ITEM_TRIDENT;
        case 36: return BASE_ITEM_TWOBLADEDSWORD;
        case 37: return BASE_ITEM_WARHAMMER;
        case 38: return BASE_ITEM_WHIP;

        // Ammo
        case 39: return BASE_ITEM_ARROW;
        case 40: return BASE_ITEM_BOLT;
        case 41: return BASE_ITEM_BULLET;

        // CEP weapons
        case 42: return BASE_ITEM_DOUBLE_SCIMITAR;
        case 43: return BASE_ITEM_FALCHION1;
        case 44: return BASE_ITEM_GOAD;
        case 45: return BASE_ITEM_HEAVY_MACE;
        case 46: return BASE_ITEM_HEAVY_PICK;
        case 47: return BASE_ITEM_KATAR;
        case 48: return BASE_ITEM_LIGHT_PICK;
        case 49: return BASE_ITEM_MAUL;
        case 50: return BASE_ITEM_MERCURIALGREATSWORD;
        case 51: return BASE_ITEM_MERCURIALLONGSWORD;
        case 52: return BASE_ITEM_NUNCHAKU;
        case 53: return BASE_ITEM_SAI;
        case 54: return BASE_ITEM_SAP;
        case 55: return BASE_ITEM_TINY_SPEAR;
        case 56: return BASE_ITEM_WINDFIREWHEEL;
        // Not yet used:
        // BASE_ITEM_TRIDENT_1H
        // BASE_ITEM_DAGGERASSASSIN [zep_assassindagg]
        // BASE_ITEM_LIGHTMACE2
        // BASE_ITEM_KUKRI2 [zep_lokkukri]
        // BASE_ITEM_FALCHION2 [zep_xswfa_001]
        // 324 (maug double sword)
        // 330 (longsword2)
    }

    // Should not happen, but we still need a default.
    return BASE_ITEM_CLUB;
}

