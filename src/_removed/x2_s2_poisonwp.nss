//::///////////////////////////////////////////////
//:: Poison Weapon spellscript
//:: x2_s2_poisonwp
//:: Copyright (c) 2003 Bioware Corp.
//:://////////////////////////////////////////////
//:: WoG: Updated for CEP/C.R.A.P. poisons
//::      Notes: These poisons work only if the server
//::             uses a modified itemprops.2da.
//::             These poisons work well only if some
//::             setup has been done.
//:://////////////////////////////////////////////
/*
    Spell allows to add temporary poison properties
    to a melee weapon or stack of arrows

    The exact details of the poison are loaded from
    a 2da defined in prc_x2_itemprop X2_IP_POSIONWEAPON_2DA
    taken from the row that matches the last three letters
    of GetTag(GetSpellCastItem())
    ** CRAPoisons use only the last two letters, and they
       correspond to rows in poison.2da.

    Example: if an item is given the poison weapon property
             and its tag ending on 004, the 4th row of the
             2da will be used (1d2IntDmg DC14 18 seconds)

             Rows 0 to 99 are bioware reserved

    Non Assassins have a chance of poisoning themselves
    when handling an item with this spell

    Restrictions
    ... only weapons and ammo can be poisoned
    ... restricted to piercing / slashing  damage


    SETUP FOR CRAPOISONS:
    There must exist items in the server with the tags
    Z_POISON_PROP00 through Z_POISON_PROP44. Each of these
    items must have a single item property, and that property
    must be on monster hit: poison for the poison corresponding
    to the number at the end of the tag.
    (Sorry, a BioBug prevents me from getting around this setup.)
*/
//:://////////////////////////////////////////////
//:: Created By: Georg Zoeller
//:: Created On: 2003-05-11
//:: Updated On: 2018-03-29
//:://////////////////////////////////////////////
#include "prc_x2_itemprop"
#include "X2_inc_switches"

const string CRAPOISON_2DA = "poison";


// Performs a "skill check", with feedback similar to GetIsSkillSuccessful().
// oPC is the one performing the check, sSkill is displayed to the player as the
// name of the skill being used, nAbility indicates the modifier to use, nDC is
// the number to beat, and bEasy causes an easier roll (d20 becomes 10+d10).
int FakeSkillRoll(object oPC, string sSkill, int nAbility, int nDC, int bEasy);
// Performs a check to see if oPC successfully applies a poison.
// If bEasy is TRUE, use BioWare's 10 + d10. Otherwise, roll a d20.
int GetIsPoisonSuccessful(object oPC, int nApplyDC, int bEasy);
// Returns TRUE iff an item has an on-hit: poison or on-monster-hit: poison property.
int HasPoisonProperty(object oTarget);
// Creates an on-monster-hit poison item property.
// sPoison should be a two-digit number indicating which poison to use.
itemproperty ItemPropertyOnMonsterHitPoison(string sPoison);
// Returns TRUE if oTarget can be coated with poison.
// Otherwise, send a message to oPC and return FALSE.
int ValidPoisonTarget(object oTarget, object oPC);


void main()
{
    object oPC     = OBJECT_SELF;
    object oTarget = GetSpellTargetObject();
    string sTag    = GetTag(GetSpellCastItem());
    int bCRAPoison = ("z_" == GetStringLeft(sTag, 2));

    // Valid?
    if ( !ValidPoisonTarget(oTarget, oPC) )
        return;

    // Determine the poison being used.
    itemproperty ipPoison;  // Added to the target if successful
    effect  ePoison;        // Applied to the PC upon failure
    int nDuration;          // In seconds
    int nApplyDC;

    if ( bCRAPoison ) {
        // A specific poison will be used.
        string sPoison = GetStringRight(sTag, 2);
        int nPoison = StringToInt(sPoison);

        ipPoison  = ItemPropertyOnMonsterHitPoison(sPoison);
        ePoison   = EffectPoison(nPoison);
        nDuration = 45 + 5*GetLevelByClass(CLASS_TYPE_ASSASSIN, oPC); // Simplified CRAPoison duration that does not depend on weapon type.
        nApplyDC  = StringToInt(Get2DAString(CRAPOISON_2DA, "Handle_DC", nPoison));
    }
    else {
        // BioWare standard: generic ability damage
        int nRow = StringToInt(GetStringRight(sTag, 3));
        if ( nRow == 0 ) {
            FloatingTextStrRefOnCreature(83360, oPC);       //"Nothing happens
            WriteTimestampedLogEntry ("Error: Item with tag " + sTag + " has the PoisonWeapon spellscript attached but tag does not contain 3 letter receipe code at the end!");
            return;
        }

        int nPoisonType = StringToInt(Get2DAString(X2_IP_POISONWEAPON_2DA, "PoisonType", nRow));
        int nSaveDC     = StringToInt(Get2DAString(X2_IP_POISONWEAPON_2DA, "SaveDC", nRow));

        ipPoison  = ItemPropertyOnHitProps(IP_CONST_ONHIT_ITEMPOISON, nSaveDC, nPoisonType);
        //ePoison = There is no effect to apply upon failure.
        nDuration = StringToInt(Get2DAString(X2_IP_POISONWEAPON_2DA, "Duration", nRow));
        nApplyDC  = StringToInt(Get2DAString(X2_IP_POISONWEAPON_2DA, "ApplyCheckDC", nRow));
    }

    // Possibility of failure.
    if ( !GetIsPoisonSuccessful(oPC, nApplyDC, !bCRAPoison) ) {
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, ePoison, oPC); // Does nothing if ePoison was not assigned an effect.
        return;
    }

    // Make sure the duration is temporary.
    float fDuration = (nDuration < 1) ? 18.0 : IntToFloat(nDuration); // 18 is Bio-default.
    // Apply the poison
    IPSafeAddItemProperty(oTarget, ipPoison, fDuration, X2_IP_ADDPROP_POLICY_KEEP_EXISTING, TRUE, TRUE);
    if ( HasPoisonProperty(oTarget) ) {
        // Success!
        effect eVis = EffectVisualEffect(VFX_IMP_PULSE_NATURE);
        itemproperty ipVis = ItemPropertyVisualEffect(ITEM_VISUAL_ACID);
        IPSafeAddItemProperty(oTarget, ipVis, fDuration, X2_IP_ADDPROP_POLICY_KEEP_EXISTING, TRUE, FALSE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, GetItemPossessor(oTarget));

        FloatingTextStrRefOnCreature(83361, oPC);       //"Weapon is coated with poison"
   }
   else
        FloatingTextStrRefOnCreature(83360, oPC);       //"Nothing happens
}


// Performs a "skill check", with feedback similar to GetIsSkillSuccessful().
// oPC is the one performing the check, sSkill is displayed to the player as the
// name of the skill being used, nAbility indicates the modifier to use, nDC is
// the number to beat, and bEasy causes an easier roll (d20 becomes 10+d10).
int FakeSkillRoll(object oPC, string sSkill, int nAbility, int nDC, int bEasy)
{
    int nRoll = bEasy ? (10 + d10()) : d20();
    int nModifier = GetAbilityModifier(nAbility, oPC);
    int nCheck = nRoll + nModifier;
    int bSuccess = nCheck >= nDC;
    string sSuccess =
        GetStringByStrRef((20 + nModifier < nDC) ? 8101 : bSuccess ? 5352 : 5353,
                          GetGender(oPC));

    string sMessage =
        GetNamePCColor(oPC) + ColorTokenSkillCheck() + " : " +
            sSkill + " : *" + sSuccess + "* : (" + IntToString(nRoll) + " + " +
            IntToString(nModifier) + " = " + IntToString(nCheck) + " vs. DC: " +
            IntToString(nDC) + ")" +
        ColorTokenEnd();
    SendMessageToPC(oPC, sMessage);

    return bSuccess;
}

// Performs a check to see if oPC successfully applies a poison.
// If bEasy is TRUE, use BioWare's 10 + d10. Otherwise, roll a d20.
int GetIsPoisonSuccessful(object oPC, int nApplyDC, int bEasy)
{
    // According to BioWare: Force attacks of opportunity.
    // (To me, looks more like force flat-footed.)
    AssignCommand(oPC, ClearAllActions(TRUE));

    // Feat allows using poison without a check.
    if ( GetHasFeat(FEAT_USE_POISON, oPC) ) {
        FloatingTextStrRefOnCreature(83369, oPC);   // "Auto success "
        return TRUE;
    }

    // Poison restricted to assassins and blackguards only?
    if ( GetModuleSwitchValue(MODULE_SWITCH_RESTRICT_USE_POISON_TO_FEAT) ) {
        FloatingTextStrRefOnCreature(84420, oPC);   //"Failed"
        return FALSE;
    }

    // Without the handle poison feat, do an ability check.
    // (Feedback is now provided via the skill check.)
    if ( !FakeSkillRoll(oPC, GetStringByStrRef(83371), ABILITY_DEXTERITY, nApplyDC, bEasy) ) { // "Use Poison"
        //FloatingTextStrRefOnCreature(83368, oPC);   //"Failed"
        return FALSE;
    }

    //FloatingTextStrRefOnCreature(83370, oPC);       //"Success"
    return TRUE;
}


// Returns TRUE iff an item has an on-hit: poison or on-monster-hit: poison property.
int HasPoisonProperty(object oTarget)
{
    // Loop over item properties.
    itemproperty ipTest = GetFirstItemProperty(oTarget);
    while ( GetIsItemPropertyValid(ipTest) ) {
        int nType = GetItemPropertyType(ipTest);
        // Check for on-hit item poison.
        if ( ITEM_PROPERTY_ON_HIT_PROPERTIES == nType ) {
            if ( IP_CONST_ONHIT_ITEMPOISON == GetItemPropertySubType(ipTest) )
                return TRUE;
        }
        // Check for on-monster-hit poison.
        if ( ITEM_PROPERTY_ON_MONSTER_HIT == nType ) {
            if ( IP_CONST_ONMONSTERHIT_POISON == GetItemPropertySubType(ipTest) )
                return TRUE;
        }

        // Update the loop.
        ipTest = GetNextItemProperty(oTarget);
    }
    return FALSE;
}

// Creates an on-monster-hit poison item property.
// sPoison should be a two-digit number indicating which poison to use.
itemproperty ItemPropertyOnMonsterHitPoison(string sPoison)
{
    // This function exists because ItemPropertyOnMonsterHitProperties is bugged
    // in that it always uses Large Scorpion Venom, ignoring the poison
    // specified via parameters. As a workaround, the desired property can be
    // pulled from a reference item, provided the module contains one for the
    // poison in question.
    object oReference = GetObjectByTag("Z_POISON_PROP" + sPoison);
    if ( OBJECT_INVALID != oReference )
        return GetFirstItemProperty(oReference);

    // No reference object, so fall back on the bugged behavior.
    // (Still specify the poison to use, in case the bug gets fixed.)
    return ItemPropertyOnMonsterHitProperties(IP_CONST_ONMONSTERHIT_POISON,
                                              StringToInt(sPoison));
}

// Returns TRUE if oTarget can be coated with poison.
// Otherwise, send a message to oPC and return FALSE.
int ValidPoisonTarget(object oTarget, object oPC)
{
    // Must be an item.
    if ( GetObjectType(oTarget) != OBJECT_TYPE_ITEM ) {
        FloatingTextStrRefOnCreature(83359, oPC);         //"Invalid target "
        return FALSE;
    }

    // Must be a weapon
    int nType = GetBaseItemType(oTarget);
    if ( !IPGetIsMeleeWeapon(oTarget)  &&
         !IPGetIsProjectile(oTarget)   &&
         nType != BASE_ITEM_SHURIKEN   &&
         nType != BASE_ITEM_DART       &&
         nType != BASE_ITEM_THROWINGAXE )
    {
        FloatingTextStrRefOnCreature(83359, oPC);       // "Invalid target "
        return FALSE;
    }

    // Cannot do bludgeoning damage.
    if ( IPGetIsBludgeoningWeapon(oTarget)  ||
         nType == BASE_ITEM_BULLET )
    {
        FloatingTextStrRefOnCreature(83367, oPC);       // "Weapon does not do slashing or piercing damage "
        return FALSE;
    }

    // Cannot be already poisoned.
    if ( HasPoisonProperty(oTarget) ) {
        FloatingTextStrRefOnCreature(83407, oPC);       // weapon already poisoned
        return FALSE;
    }

    // Looks OK.
    return TRUE;
}
