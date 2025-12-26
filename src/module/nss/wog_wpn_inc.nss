//::///////////////////////////////////////////////
//  wog_wpn_inc
//
//  Support functions for the spells that add item
//  properties to weapons.
//::///////////////////////////////////////////////

#include "prc_x2_itemprop"

// Boolean flags controlling which actions are performed?
// Not sure why these were defined. They are not used.
//
//const int ENHANCE_MELEE = TRUE;
//const int ENHANCE_PROJECTILE = TRUE;
//const int ENHANCE_THROWN = TRUE;
//const int ENHANCE_AMMO = TRUE;
//
//const int FLAME_MELEE = TRUE;
//const int FLAME_THROWN = TRUE;
//const int FLAME_AMMO = TRUE;

const int TRACK_IP = FALSE;  // Functionality not yet being used?

// Bit flags specifying various types of weapons.
const int WEAPON_TYPE_NONE       = 0x00;
const int WEAPON_TYPE_MELEE      = 0x01;
const int WEAPON_TYPE_THROWN     = 0x02;
const int WEAPON_TYPE_PROJECTILE = 0x04;
const int WEAPON_TYPE_AMMO       = 0x08;
// Composites:
const int WEAPON_TYPE_RANGER     = 0x07; // _MELEE | _THROWN | _PROJECTILE;
const int WEAPON_TYPE_DAMAGING   = 0x0b; // _MELEE | _THROWN | _AMMO;
const int WEAPON_TYPE_ALL        = 0xff;


//::///////////////////////////////////////////////


// get the current time in seconds
int GetTime()
{
    int ret = GetCalendarYear();
    ret = 12*ret + GetCalendarMonth();
    ret = 28*ret + GetCalendarDay();
    ret = 24*ret + GetTimeHour();
    ret =  2*ret + GetTimeMinute(); // Overflow possible if more minutes per hour are needed.
    ret = 60*ret + GetTimeSecond();
    return ret;
}

// Returns a string describing an item property.
string GetItemPropertyID(itemproperty ip)
{
    string ret = "ipt" + IntToString(GetItemPropertyType(ip))
               + "ipst" + IntToString(GetItemPropertySubType(ip))
               + "ipct" + IntToString(GetItemPropertyCostTable(ip))
               + "ipctv" + IntToString(GetItemPropertyCostTableValue(ip));
    return ret;
}

// Wrapper for IPSafeAddItemProperty that handles WoG special considerations.
// Note the change in parameter order from IPSafeAddItemProperty!
// Also: there is no parameter to ignore duration type; for safety, this is
//       hardcoded to nPolicy == X2_IP_ADDPROP_POLICY_KEEP_EXISTING.
void wog_AddTempItemProp(object oTarget, itemproperty ipAdd, float fDuration, int bIgnoreSubType = FALSE, int nPolicy = X2_IP_ADDPROP_POLICY_REPLACE_EXISTING);
void wog_AddTempItemProp(object oTarget, itemproperty ipAdd, float fDuration,
                         int bIgnoreSubType = FALSE,
                         int nPolicy = X2_IP_ADDPROP_POLICY_REPLACE_EXISTING)
{
    // Track the item property expiration on items that can change form and transfer
    // temporary properties from one form to the next.
    // This interferes with item stacking; not for use with ammo or thrown weapons.
    if ( TRACK_IP  &&  GetTag(oTarget) == "noc_lordly_might" )
    {
        // this is an experimental tracker for transferring temporary itemprops
        // on the rod of lordly might
        float fExpiry = IntToFloat(GetTime()) + fDuration;
        SetLocalFloat(oTarget, GetItemPropertyID(ipAdd), fExpiry);
    }

    // Ony ignore the duration type if keeping the existing property!
    // Always ignore it in that case as well? Don't have a counter-use case, so yes.
    int bIgnoreDurationType = (X2_IP_ADDPROP_POLICY_KEEP_EXISTING == nPolicy);
    IPSafeAddItemProperty(oTarget, ipAdd, fDuration, nPolicy, bIgnoreDurationType, bIgnoreSubType);
}

// Returns the WEAPON_TYPE_* constant that corresponds to oItem.
// (Based on IPGetIsMeleeWeapon)
int GetWeaponType(object oItem)
{
    int nItemType = GetBaseItemType(oItem);
    if ( nItemType < 200 )
        // BioWare base item
        switch ( nItemType )
        {
            case BASE_ITEM_BASTARDSWORD:
            case BASE_ITEM_BATTLEAXE:
            case BASE_ITEM_CLUB:
            case BASE_ITEM_DAGGER:
            case BASE_ITEM_DIREMACE:
            case BASE_ITEM_DOUBLEAXE:
            case BASE_ITEM_DWARVENWARAXE:
            case BASE_ITEM_GREATAXE:
            case BASE_ITEM_GREATSWORD:
            case BASE_ITEM_HALBERD:
            case BASE_ITEM_HANDAXE:
            case BASE_ITEM_HEAVYFLAIL:
            case BASE_ITEM_KAMA:
            case BASE_ITEM_KATANA:
            case BASE_ITEM_KUKRI:
            case BASE_ITEM_LIGHTFLAIL:
            case BASE_ITEM_LIGHTHAMMER:
            case BASE_ITEM_LIGHTMACE:
            case BASE_ITEM_LONGSWORD:
            case BASE_ITEM_MAGICSTAFF:
            case BASE_ITEM_MORNINGSTAR:
            case BASE_ITEM_QUARTERSTAFF:
            case BASE_ITEM_RAPIER:
            case BASE_ITEM_SCIMITAR:
            case BASE_ITEM_SCYTHE:
            case BASE_ITEM_SHORTSPEAR:
            case BASE_ITEM_SHORTSWORD:
            case BASE_ITEM_SICKLE:
            case BASE_ITEM_TRIDENT:
            case BASE_ITEM_TWOBLADEDSWORD:
            case BASE_ITEM_WARHAMMER:
            case BASE_ITEM_WHIP:
                    return WEAPON_TYPE_MELEE;

            case BASE_ITEM_DART:
            case BASE_ITEM_SHURIKEN:
            case BASE_ITEM_THROWINGAXE:
                return WEAPON_TYPE_THROWN;

            case BASE_ITEM_LONGBOW:
            case BASE_ITEM_SHORTBOW:
            case BASE_ITEM_SLING:
            case BASE_ITEM_HEAVYCROSSBOW:
            case BASE_ITEM_LIGHTCROSSBOW:
                return WEAPON_TYPE_PROJECTILE;

            case BASE_ITEM_ARROW:
            case BASE_ITEM_BOLT:
            case BASE_ITEM_BULLET:
                return WEAPON_TYPE_AMMO;
        }
    else
        // Custom (CEP) base item
        switch ( nItemType )
        {
            case 210: // CEP short spear
            case 300: // CEP trident
            case 301: // heavy pick
            case 302: // light pick
            case 303: // sai
            case 304: // nunchaku
            case 305: // falchion
            case 308: // sap
            case 309: // assassin dagger
            case 310: // katar
            case 312: // mace2
            case 313: // kukri2
            case 314: // fashion accessory
            case 316: // falchion2
            case 317: // heavy mace
            case 318: // maul
            case 319: // mercurial longsword
            case 320: // mercurial greatsword
            case 321: // double scimitar
            case 322: // goad
            case 323: // wind-fire wheel
            case 324: // maug double sword
            case 330: // longsword2
                    return WEAPON_TYPE_MELEE;
        }

    // Default: not a weapon.
    return WEAPON_TYPE_NONE;
}

// Converts a projectile weapon to its ammo.
// Returns the supplied object if it is not a weapon that uses ammo.
object GetAmmunition(object oLauncher);
object GetAmmunition(object oLauncher)
{
    switch ( GetBaseItemType(oLauncher) )
    {
        case BASE_ITEM_LONGBOW:
        case BASE_ITEM_SHORTBOW:
            return GetItemInSlot(INVENTORY_SLOT_ARROWS, GetItemPossessor(oLauncher));

        case BASE_ITEM_SLING:
            return GetItemInSlot(INVENTORY_SLOT_BULLETS, GetItemPossessor(oLauncher));

        case BASE_ITEM_HEAVYCROSSBOW:
        case BASE_ITEM_LIGHTCROSSBOW:
            return GetItemInSlot(INVENTORY_SLOT_BOLTS, GetItemPossessor(oLauncher));
    }
    return oLauncher;
}

// Returns the targeted object if it is an acceptable weapon.
// Otherwise returns a melee weapon equipped by the target.
// (A more generic version of IPGetTargetedOrEquippedMeleeWeapon)
object GetTargetedOrEquippedWeapon(int iGoalType = WEAPON_TYPE_ALL);
object GetTargetedOrEquippedWeapon(int iGoalType = WEAPON_TYPE_ALL)
{
    object oTarget = PRCGetSpellTargetObject();
    int iObjectType = GetObjectType(oTarget);
    // Should we look to ammo for projectile weapons?
    int bToAmmo = (WEAPON_TYPE_AMMO       & iGoalType) &&
                 !(WEAPON_TYPE_PROJECTILE & iGoalType);

    // If an item, see if the weapon type matches.
    if ( OBJECT_TYPE_ITEM == iObjectType )
        return (GetWeaponType(oTarget) & iGoalType) ? oTarget : OBJECT_INVALID;

    // The only other case we can handle is targeting a creature.
    if ( OBJECT_TYPE_CREATURE != iObjectType )
        return OBJECT_INVALID;

    // If targeting a creature, transfer the targeting to the equipped weapon.
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oTarget);
    if ( bToAmmo )
        oWeapon = GetAmmunition(oWeapon);
    if ( OBJECT_INVALID != oWeapon )
        if ( GetWeaponType(oWeapon) & iGoalType )
            return oWeapon;

    // Not sure if this will ever find something, but better safe than missing a case...
    oWeapon = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oTarget);
    if ( bToAmmo )
        oWeapon = GetAmmunition(oWeapon);
    if ( OBJECT_INVALID != oWeapon )
        if ( GetWeaponType(oWeapon) & iGoalType )
            return oWeapon;

    // Try the ammunition slots?
    if ( WEAPON_TYPE_AMMO & iGoalType )
    {
        oWeapon = GetItemInSlot(INVENTORY_SLOT_ARROWS, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
        oWeapon = GetItemInSlot(INVENTORY_SLOT_BULLETS, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
        oWeapon = GetItemInSlot(INVENTORY_SLOT_BOLTS, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
    }

    // Finally, check the creature weapons.
    // These are assumed to be melee weapons.
    if ( WEAPON_TYPE_MELEE & iGoalType )
    {
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_R, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_L, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_B, oTarget);
        if ( OBJECT_INVALID != oWeapon )
            return oWeapon;
    }

    // Did not find anything.
    return OBJECT_INVALID;
}

// Converts ammunition to an IP_CONST_DAMAGETYPE_* constant.
// If oAmmo is not ammunition, the return value is not to be relied upon.
int GetIPDamageTypeForAmmo(object oAmmo)
{
    return (GetBaseItemType(oAmmo) == BASE_ITEM_BULLET) ? IP_CONST_DAMAGETYPE_BLUDGEONING :
                                                          IP_CONST_DAMAGETYPE_PIERCING;
}

// convert fixed bonus to IP_CONST_DAMAGEBONUS_*
int GetDamageBonus(int nBonus)
{
    switch(nBonus)
    {
        case 1: return IP_CONST_DAMAGEBONUS_1;
        case 2: return IP_CONST_DAMAGEBONUS_2;
        case 3: return IP_CONST_DAMAGEBONUS_3;
        case 4: return IP_CONST_DAMAGEBONUS_4;
        case 5: return IP_CONST_DAMAGEBONUS_5;
    }
    return IP_CONST_DAMAGEBONUS_1;
}

// The damage bonus (item property) to add to the given ammunition.
// (This is a wrapper function to improve readability.)
itemproperty AmmoDamageBonus(object oAmmo, int nBonus)
{
    return ItemPropertyDamageBonus(GetIPDamageTypeForAmmo(oAmmo),
                                   GetDamageBonus(nBonus));
}

// add enhancement to melee and thrown, attack bonus and mighty to ranged, damage bonus to ammo
void  AddEnhancementEffectToWeapon(object oMyWeapon, float fDuration, int nBonus=1)
{
    switch ( GetWeaponType(oMyWeapon) )
    {
        case WEAPON_TYPE_PROJECTILE:    // projectile-firing weapons get AB and mighty
            wog_AddTempItemProp(oMyWeapon, ItemPropertyAttackBonus(nBonus), fDuration);
            wog_AddTempItemProp(oMyWeapon, ItemPropertyMaxRangeStrengthMod(nBonus), fDuration);
            break;

        case WEAPON_TYPE_AMMO:          // ammo gets damage bonus
            wog_AddTempItemProp(oMyWeapon, AmmoDamageBonus(oMyWeapon, nBonus), fDuration);
            break;

        case WEAPON_TYPE_MELEE:         // melee and thrown weapons get enhancement
        case WEAPON_TYPE_THROWN:
            wog_AddTempItemProp(oMyWeapon, ItemPropertyEnhancementBonus(nBonus), fDuration);
            break;
    }
}

