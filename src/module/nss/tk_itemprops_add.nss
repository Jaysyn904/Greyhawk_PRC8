//::///////////////////////////////////////////////
//:: tk_itemprops_add
//:://////////////////////////////////////////////
/*
    Performs the "add item property" functionality
    of the tk_itemprops conversation.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: August 27, 2008
//:://////////////////////////////////////////////

#include "tk_tbc_include"

// Converts codes to IP_CONST_DAMAGE* constants.
int DamType(int nSubCode, int nMidCode);
int DamBonus(int nAmount);
// Converts codes into SKILL_* constants and bonus levels.
int SkillType(int nSubCode, int nMidCode);
int SkillBonus(int nLowCode, int nMinCode);
// Removes an (or all) item properties.
// If nPropNum is 0, all item properties are removed. Otherwise,
// nPropNum is the 1-based indexed indicating which item property
// to remove.
void RemoveProperty(object oItem, int nPropNum);


void main()
{
    // Initializations.
    object oTarget = GetLocalObject(OBJECT_SELF, TBC_TARGET);
    int nCode = GetLocalInt(OBJECT_SELF, TBC_SELECTION);
    itemproperty ipAddMe;

    // Normalize the code.
    // (All codes must have the same number of digits.)
    if ( nCode > 0 )
        while ( nCode < 10000 )
            nCode *= 10;
    // Break out the sub codes.
    int nTopCode =  nCode / 10000;
    int nSubCode = (nCode / 1000) % 10;
    int nMidCode = (nCode / 100) % 10;
    int nLowCode = (nCode / 10) % 10;
    int nMinCode =  nCode % 10;

    // Decode the code.
    switch ( nTopCode )
    {
        case 1: // Ability bonus
            // The sub code has the ability constant. Do not change!
            ipAddMe = ItemPropertyAbilityBonus(nSubCode, nMidCode + 1);
            break;

        case 2: // Armor bonus
            ipAddMe = ItemPropertyACBonus(nSubCode + 1);
            break;

        case 3: // Attack bonus
            ipAddMe = ItemPropertyAttackBonus(nSubCode + 1);
            break;

        case 4: // Damage bonus
            ipAddMe = ItemPropertyDamageBonus(DamType(nSubCode, nMidCode),
                                              DamBonus(nLowCode + 1));
            break;

        case 5: // Enhancement bonus
            ipAddMe = ItemPropertyEnhancementBonus(nSubCode + 1);
            break;

        case 6: // Mighty
            ipAddMe = ItemPropertyMaxRangeStrengthMod(nSubCode + 1);
            break;

        case 7: // Save bonus
            if ( nSubCode == 0 )
                // Universal bonus.
                ipAddMe = ItemPropertyBonusSavingThrowVsX(0, nMidCode + 1); // 0 is IP_CONST_SAVEVS_UNIVERSAL.
            else
                // The sub code has the saving throw constant. Do not change!
                ipAddMe = ItemPropertyBonusSavingThrow(nSubCode, nMidCode + 1);
            break;

        case 8: // Skill bonus
            ipAddMe = ItemPropertySkillBonus(SkillType(nSubCode, nMidCode),
                                             SkillBonus(nLowCode, nMinCode));
            break;

        case 9: // Remove properties
            RemoveProperty(oTarget, nSubCode);
            return; // Do not continue in this function.
    }

    // Add the specified item property.
    AddItemProperty(DURATION_TYPE_PERMANENT, ipAddMe, oTarget);
}


//------------------------------------------------------------------------------


// Converts codes to IP_CONST_DAMAGETYPE_* constants.
int DamType(int nSubCode, int nMidCode)
{
    switch ( nSubCode )
    {
        case 1: // Elemental types.
            switch ( nMidCode )
            {
                case 1: return IP_CONST_DAMAGETYPE_ACID;
                case 2: return IP_CONST_DAMAGETYPE_COLD;
                case 3: return IP_CONST_DAMAGETYPE_ELECTRICAL;
                case 4: return IP_CONST_DAMAGETYPE_FIRE;
                case 5: return IP_CONST_DAMAGETYPE_SONIC;
            }
            break;

        case 2: // Energy types.
            switch ( nMidCode )
            {
                case 1: return IP_CONST_DAMAGETYPE_DIVINE;
                case 2: return IP_CONST_DAMAGETYPE_MAGICAL;
                case 3: return IP_CONST_DAMAGETYPE_NEGATIVE;
                case 4: return IP_CONST_DAMAGETYPE_POSITIVE;
                case 5: return IP_CONST_DAMAGETYPE_SONIC;
            }
            break;

        case 3: // Physical types.
            switch ( nMidCode )
            {
                case 1: return IP_CONST_DAMAGETYPE_BLUDGEONING;
                case 2: return IP_CONST_DAMAGETYPE_PIERCING;
                case 3: return IP_CONST_DAMAGETYPE_SLASHING;
            }
    }
    // Need a default return value. Should never be used, though.
    return IP_CONST_DAMAGETYPE_SLASHING;
}


// Converts codes to IP_CONST_DAMAGEBONUS_* constants.
// Only amounts from 1 to 10 are handled, since that's all I need.
int DamBonus(int nAmount)
{
    switch ( nAmount )
    {
        case  1: return IP_CONST_DAMAGEBONUS_1;
        case  2: return IP_CONST_DAMAGEBONUS_2;
        case  3: return IP_CONST_DAMAGEBONUS_3;
        case  4: return IP_CONST_DAMAGEBONUS_4;
        case  5: return IP_CONST_DAMAGEBONUS_5;
        case  6: return IP_CONST_DAMAGEBONUS_6;
        case  7: return IP_CONST_DAMAGEBONUS_7;
        case  8: return IP_CONST_DAMAGEBONUS_8;
        case  9: return IP_CONST_DAMAGEBONUS_9;
        case 10: return IP_CONST_DAMAGEBONUS_10;
    }
    // Need a default return value. Should never be used, though.
    return IP_CONST_DAMAGEBONUS_1;
}

// Converts codes into SKILL_* constants.
int SkillType(int nSubCode, int nMidCode)
{
    switch( nSubCode )
    {
        case 1: // Appraise through discipline.
            switch ( nMidCode )
            {
                case 1: return SKILL_ANIMAL_EMPATHY;
                case 2: return SKILL_APPRAISE;
                case 3: return SKILL_BLUFF;
                case 4: return SKILL_CONCENTRATION;
                case 5: return SKILL_CRAFT_ARMOR;
                case 6: return SKILL_CRAFT_TRAP;
                case 7: return SKILL_CRAFT_WEAPON;
                case 8: return SKILL_DISABLE_TRAP;
                case 9: return SKILL_DISCIPLINE;
            }
            break;
        case 2: // Heal through open lock.
            switch ( nMidCode )
            {
                case 1: return SKILL_HEAL;
                case 2: return SKILL_HIDE;
                case 3: return SKILL_INTIMIDATE;
                case 4: return SKILL_LISTEN;
                case 5: return SKILL_LORE;
                case 6: return SKILL_MOVE_SILENTLY;
                case 7: return SKILL_OPEN_LOCK;
            }
            break;
        case 3: // Parry through spot.
            switch ( nMidCode )
            {
                case 1: return SKILL_PARRY;
                case 2: return SKILL_PERFORM;
                case 3: return SKILL_PERSUADE;
                case 4: return SKILL_PICK_POCKET;
                case 5: return SKILL_RIDE;
                case 6: return SKILL_SEARCH;
                case 7: return SKILL_SET_TRAP;
                case 8: return SKILL_SPELLCRAFT;
                case 9: return SKILL_SPOT;
            }
            break;
        case 4: // Taunt through use magic device.
            switch ( nMidCode )
            {
                case 1: return SKILL_TAUNT;
                case 2: return SKILL_TUMBLE;
                case 3: return SKILL_USE_MAGIC_DEVICE;
            }
    }
    // Need a default return value. Should never be used, though.
    return SKILL_APPRAISE;
}

// Converts codes into skill bonus levels.
int SkillBonus(int nLowCode, int nMinCode)
{
    // Common bonuses.
    switch ( nLowCode )
    {
        case 5: return 5;
        case 6: return 10;
        case 7: return 15;
        case 8: return 20;
    }

    // Comprehensive bonuses (1 to 50; low codes 0 to 4).
    return 10*nLowCode + nMinCode + 1;
}


// Removes an (or all) item properties.
// If nPropNum is 0, all item properties are removed. Otherwise,
// nPropNum is the 1-based indexed indicating which item property
// to remove.
//
void RemoveProperty(object oItem, int nPropNum)
{
    if ( nPropNum == 0 )    // Remove all properties.
    {
        // Cycle through the item properties.
        itemproperty ipRemove = GetFirstItemProperty(oItem);
        while ( GetIsItemPropertyValid(ipRemove) )
        {
            // Remove each property.
            RemoveItemProperty(oItem, ipRemove);
            ipRemove = GetNextItemProperty(oItem);
        }
    }
    else // Remove the indicated property (1-based index).
    {
        // Cycle through the item properties.
        itemproperty ipRemove = GetFirstItemProperty(oItem);
        while ( GetIsItemPropertyValid(ipRemove)  &&  nPropNum > 0 )
        {
            // Count down.
            // When the decremented count is 0 (i.e. 1 when the current
            // loop iteration started), this is the property to remove.
            if ( --nPropNum == 0 )
                RemoveItemProperty(oItem, ipRemove);
            ipRemove = GetNextItemProperty(oItem);
        }
    }
}

