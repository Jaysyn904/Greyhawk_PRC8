#include "noc_loot_inc"
#include "prc_x2_itemprop"

const int MAX_PC_LEVEL = 19;
const string TOKEN_TAG = "dmstartingtoken";

// Returns true if oItem is not a BioWare base item.
int GetIsCEPItem(object oItem)
{
    return 200 <= GetBaseItemType(oItem);
}

// Returns the class that comprises at least half of oPC's levels,
// or CLASS_TYPE_INVALID if there is no such class.
// (Ties go to the earlier class.)
int GetMainClass(object oPC);
int GetMainClass(object oPC)
{
    int nLevel = GetHitDice(oPC);
    if ( GetLevelByPosition(1, oPC) >= nLevel/2 )
        return GetClassByPosition(1, oPC);
    if ( GetLevelByPosition(2, oPC) >= nLevel/2 )
        return GetClassByPosition(2, oPC);
    if ( GetLevelByPosition(3, oPC) >= nLevel/2 )
        return GetClassByPosition(3, oPC);

    return CLASS_TYPE_INVALID;
}

// Returns a string to use as the name of this type of item.
string GetBaseItemName(object oItem);
string GetBaseItemName(object oItem)
{
    int nType = GetBaseItemType(oItem);
    int nStrRef = StringToInt(Get2DAString("baseitems", "Name", nType));
    return nStrRef > 0 ? GetStringByStrRef(nStrRef) : GetName(oItem);
}

// Returns the IP_CONST_DAMAGEBONUS_* that goes with the oItem.
// Set bLower to TRUE to get a lower-than-normal bonus for most items.
int GetDamageBonus(object oItem, int bLower);
int GetDamageBonus(object oItem, int bLower)
{
    switch( GetBaseItemType(oItem) )
    {
        // small weapons
        case BASE_ITEM_DAGGER:
        case BASE_ITEM_KUKRI:
        case BASE_ITEM_LIGHTHAMMER:
        case BASE_ITEM_WHIP:
            return IP_CONST_DAMAGEBONUS_1d4; // Don't go lower than d4.

        // smaller medium weapons
        case BASE_ITEM_CLUB:
        case BASE_ITEM_HANDAXE:
        case BASE_ITEM_KAMA:
        case BASE_ITEM_LIGHTMACE:
        case BASE_ITEM_QUARTERSTAFF:
        case BASE_ITEM_RAPIER:
        case BASE_ITEM_SCIMITAR:
        case BASE_ITEM_SHORTSWORD:
        case BASE_ITEM_SICKLE:
            return bLower ? IP_CONST_DAMAGEBONUS_1d4 : IP_CONST_DAMAGEBONUS_1d6;

        // one-handed weapons
        case BASE_ITEM_LIGHTFLAIL:
        case BASE_ITEM_BATTLEAXE:
        case BASE_ITEM_LONGSWORD:
        case BASE_ITEM_MORNINGSTAR:
        case BASE_ITEM_WARHAMMER:
            return bLower ? IP_CONST_DAMAGEBONUS_1d4 : IP_CONST_DAMAGEBONUS_1d6;

        // dual-wield weapons, exotic
        case BASE_ITEM_DIREMACE:
        case BASE_ITEM_DOUBLEAXE:
        case BASE_ITEM_TWOBLADEDSWORD:
            return bLower ? IP_CONST_DAMAGEBONUS_1d6 : IP_CONST_DAMAGEBONUS_1d8;

        // big one-handed exotic weapons
        case BASE_ITEM_BASTARDSWORD:
        case BASE_ITEM_DWARVENWARAXE:
        case BASE_ITEM_KATANA:
            return bLower ? IP_CONST_DAMAGEBONUS_1d6 : IP_CONST_DAMAGEBONUS_1d8;

        // two-handed weapons
        case BASE_ITEM_HALBERD:
        case BASE_ITEM_HEAVYFLAIL:
        case BASE_ITEM_GREATAXE:
        case BASE_ITEM_GREATSWORD:
        case BASE_ITEM_SHORTSPEAR:
        case BASE_ITEM_SCYTHE:
        case BASE_ITEM_TRIDENT:
            return bLower ? IP_CONST_DAMAGEBONUS_1d8 : IP_CONST_DAMAGEBONUS_1d10;
    }

    // CEP weapons
    return IP_CONST_DAMAGEBONUS_1d8; // Does not get lowered
}

void AddRandomDamageBonus(object item, object pc)
{
    // damage type
    int nRoll = d20();
    // paladin: avoid negative, reduce acidic, increase divine
    if ( GetMainClass(pc) == CLASS_TYPE_PALADIN )
        nRoll -= 6; // ~33% chance for divine dmg type

    string sAdjective = "Flaming";
    int nType = IP_CONST_DAMAGETYPE_FIRE;

    if ( nRoll <= 1 ) {
        sAdjective = "Divine";
        nType = IP_CONST_DAMAGETYPE_DIVINE;
    }
    else if ( nRoll <= 3 ) {
        sAdjective = "Thundering";
        nType = IP_CONST_DAMAGETYPE_SONIC;
    }
    else if ( nRoll <= 7 ) {
        sAdjective = "Icy";
        nType = IP_CONST_DAMAGETYPE_COLD;
    }
    else if ( nRoll <= 11 ) {
        sAdjective = "Flaming";
        nType = IP_CONST_DAMAGETYPE_FIRE;
    }
    else if ( nRoll <= 14 ) {
        sAdjective = "Shocking";
        nType = IP_CONST_DAMAGETYPE_ELECTRICAL;
    }
    else if ( nRoll <= 17 ) {
        sAdjective = "Acidic";
        nType = IP_CONST_DAMAGETYPE_ACID;
    }
    else {
        sAdjective = "Draining";
        nType = IP_CONST_DAMAGETYPE_NEGATIVE;
    }

    // Lower the damage amount for divine damage (the best damage type).
    int nAmount = GetDamageBonus(item, IP_CONST_DAMAGETYPE_DIVINE == nType);

    // Configure the item.
    AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyDamageBonus(nType, nAmount), item);
    SetName(item, sAdjective + " " + GetBaseItemName(item));

    // Some damage types lack an intrinsic visual.
    if ( IP_CONST_DAMAGETYPE_DIVINE == nType )
        AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyVisualEffect(ITEM_VISUAL_HOLY), item);
    else if ( IP_CONST_DAMAGETYPE_NEGATIVE == nType )
        AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyVisualEffect(ITEM_VISUAL_EVIL), item);
}

void AddRandomEnhancement(object item, object pc)
{
    int nBonus = 2;
    int nRoll = d10();
    // fighter,ranger,barbarian: no +1, increase chance of +3
    int mainClass = GetMainClass(pc);
    if (mainClass == CLASS_TYPE_FIGHTER
        || mainClass == CLASS_TYPE_BARBARIAN
        || mainClass == CLASS_TYPE_RANGER)
    {
        nRoll += 3; // 40% chance for +3
    }

    if ( nRoll <= 2 )
        nBonus = GetIsCEPItem(item) ? 3 : 1;
    else if ( nRoll >= 10 )
        nBonus = 3;

    AddItemProperty(DURATION_TYPE_PERMANENT, ItemPropertyEnhancementBonus(nBonus), item);
}

// Checks if the user and item are valid.
// Returns the empty string if everything is OK.
// Returns a message to show the user otherwise.
string CheckUse(object oUser, object oTarget);
string CheckUse(object oUser, object oTarget)
{
    // Require local variable storage.
    object oToken = GetItemPossessedBy(oUser, TOKEN_TAG);
    if ( OBJECT_INVALID == oToken )
        return "The forge appears to be disabled.";

    // Allow a PC to use the forge only once (ever)
    if ( GetLocalInt(oToken, "HGC_FORGE_USER") )
        return "You have already used the forge.";

    // Not for high levels.
    if ( GetHitDice(oUser) > MAX_PC_LEVEL )
        return "You are much too powerful to be here.";

    // Melee only.
    if ( !IPGetIsMeleeWeapon(oTarget) )
        return "The forge can enhance only melee weapons.";

    // Everything checks out.
    // This PC may never use forge again.
    SetLocalInt(oToken, "HGC_FORGE_USER", TRUE);
    return "";
}

void main()
{
    object oForge = OBJECT_SELF;
    object oUser = GetLastClosedBy();
    object oTarget  = GetFirstItemInInventory(oForge);

    // Need at least one item.
    if ( OBJECT_INVALID == oTarget )
        return;
    // Need at most one item.
    if ( OBJECT_INVALID != GetNextItemInInventory(oForge) )
        return;

    // check if the forge was used recently (default 72 hours game time)
    if ( GetLooted(oForge) ) {
        FloatingTextStringOnCreature("The power of the forge has been depleted", oUser, FALSE);
        return;
    }

    // Validate
    string sMsg = CheckUse(oUser, oTarget);
    if ( "" != sMsg ) {
        FloatingTextStringOnCreature(sMsg, oUser, FALSE);
        return;
    }

    // visual effects for 2 rounds
    SetLocalInt(oForge, "ACTIVE", TRUE);  // The _open script checks this.
    location loc = GetLocation(oForge);
    effect eff1 = EffectVisualEffect(VFX_DUR_ELEMENTAL_SHIELD);
    effect eff2 = EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_FIRE);
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, eff1, oForge, 12.0f);
    DelayCommand(3.0f, ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eff2, loc, 6.0f));
    DelayCommand(9.0f, ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, eff2, loc, 6.0f));
    DelayCommand(12.0f, DeleteLocalInt(oForge, "ACTIVE"));

    // remove ALL existing properties
    itemproperty ip = GetFirstItemProperty(oTarget);
    while (GetIsItemPropertyValid(ip))
    {
        RemoveItemProperty(oTarget, ip);
        ip = GetNextItemProperty(oTarget);
    }
    // random new properties
    AddRandomEnhancement(oTarget, oUser);
    AddRandomDamageBonus(oTarget, oUser);

    if ( Random(100) < 50 ) // 50% chance to be depleted after each use
    {
        FloatingTextStringOnCreature("The power of the forge has been depleted.", oUser, TRUE);
        SetLooted(oForge);
    }
    else
        // another party member may use the forge
        FloatingTextStringOnCreature("It looks like the forge may be activated again...", oUser, TRUE);
}

