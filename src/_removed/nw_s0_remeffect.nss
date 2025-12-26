//::///////////////////////////////////////////////
//:: Remove Effects
//:: NW_SO_RemEffect
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Takes the place of
        Remove Disease
        Neutralize Poison
        Remove Paralysis
        Remove Curse
        Remove Blindness / Deafness
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: Jan 8, 2002
//:://////////////////////////////////////////////

//#include "NW_I0_SPELLS"
#include "X0_I0_SPELLS"
#include "x2_inc_spellhook"


// Allows equipped CURSED items to be unequipped.
// This is special handling for a custom flag supported by WoG's version of stopswap.
void DecurseItems(object oTarget);


void main()
{

/*
  Spellcast Hook Code
  Added 2003-06-20 by Georg
  If you want to make changes to all spells,
  check x2_inc_spellhook.nss to find out more

*/

    if (!X2PreSpellCastCode())
    {
    // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell
        return;
    }

// End of Spell Cast Hook


    //Declare major variables
    int nSpellID = GetSpellId();
    object oTarget = GetSpellTargetObject();
    int nEffect1;
    int nEffect2;
    int nEffect3;
    int bAreaOfEffect = FALSE;

    effect eVis = EffectVisualEffect(VFX_IMP_REMOVE_CONDITION);
    //Check for which removal spell is being cast.
    if(nSpellID == SPELL_REMOVE_BLINDNESS_AND_DEAFNESS)
    {
        nEffect1 = EFFECT_TYPE_BLINDNESS;
        nEffect2 = EFFECT_TYPE_DEAF;
        bAreaOfEffect = TRUE;
    }
    else if(nSpellID == SPELL_REMOVE_CURSE)
    {
        nEffect1 = EFFECT_TYPE_CURSE;
    }
    else if(nSpellID == SPELL_REMOVE_DISEASE || nSpellID == SPELLABILITY_REMOVE_DISEASE)
    {
        nEffect1 = EFFECT_TYPE_DISEASE;
        nEffect2 = EFFECT_TYPE_ABILITY_DECREASE;
    }
    else if(nSpellID == SPELL_NEUTRALIZE_POISON)
    {
        nEffect1 = EFFECT_TYPE_POISON;
        nEffect2 = EFFECT_TYPE_DISEASE;
        nEffect3 = EFFECT_TYPE_ABILITY_DECREASE;
    }


    // * March 2003. Remove blindness and deafness should be an area of effect spell
    if (bAreaOfEffect == TRUE)
    {
        effect eImpact = EffectVisualEffect(VFX_FNF_LOS_HOLY_30);
        effect eLink;

        spellsGenericAreaOfEffect(OBJECT_SELF, GetSpellTargetLocation(), SHAPE_SPHERE, RADIUS_SIZE_MEDIUM,
            SPELL_REMOVE_BLINDNESS_AND_DEAFNESS, eImpact, eLink, eVis,
            DURATION_TYPE_INSTANT, 0.0,
            SPELL_TARGET_ALLALLIES, FALSE, TRUE, nEffect1, nEffect2);
        return;
    }
    //Fire cast spell at event for the specified target
    SignalEvent(oTarget, EventSpellCastAt(OBJECT_SELF, nSpellID, FALSE));
    //Remove effects
    RemoveSpecificEffect(nEffect1, oTarget);
    if(nEffect2 != 0)
    {
        RemoveSpecificEffect(nEffect2, oTarget);
    }
    if(nEffect3 != 0)
    {
        RemoveSpecificEffect(nEffect3, oTarget);
    }
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVis, oTarget);


    // Support for CURSED items that cannot be unequipped (WoG & stopswap feature).
    if ( nSpellID == SPELL_REMOVE_CURSE )
        DecurseItems(oTarget);
}


// Unequips oItem if it is flagged as unable to be unequipped and nLevel meets
// or exceeds the required level for breaking this curse.
// Returns nLevel minus the required level if oItem was unequipped.
// Otherwise, returns nLevel.
int DecurseItem(object oItem, object oPossessor, int nLevel);
int DecurseItem(object oItem, object oPossessor, int nLevel)
{
    int nRequired = GetLocalInt(oItem, "CURSED");

    // See if this item gets unequipped.
    // To be unequipped, the CURSED flag needs to be positive (negative indicates
    // a curse that is not beaten by the remove curse spell), and nLevel must be
    // at least the value of this flag.
    if ( nRequired > 0  &&  nLevel >= nRequired )
    {
        // Unequip.
        SetLocalInt(oItem, "CURSED", 0);
        AssignCommand(oPossessor, ActionUnequipItem(oItem));
        // Restore the flag. (The item is unequipped, but the curse is not broken.)
        DelayCommand(2.0, SetLocalInt(oItem, "CURSED", nRequired));
    }
    else
        // Nothing going on with this item.
        nRequired = 0;

    // Done.
    return nLevel - nRequired;
}


// Allows equipped CURSED items to be unequipped.
// This is special handling for a custom flag supported by WoG's version of stopswap.
void DecurseItems(object oTarget)
{
    int nSlot;
    int nLevel = GetCasterLevel(OBJECT_SELF);

    // Support casting on items as well as creatures.
    switch ( GetObjectType(oTarget) )
    {
        case OBJECT_TYPE_ITEM:
                // Try to unequip the target item.
                DecurseItem(oTarget, GetItemPossessor(oTarget), nLevel);
                break;

        case OBJECT_TYPE_CREATURE:
                // Loop through the target's inventory slots.
                nSlot = NUM_INVENTORY_SLOTS - 4; // The number of non-creature inventory slots.
                while ( nSlot-- > 0  &&  nLevel > 0 )
                    // Try to unequip the item in this slot.
                    nLevel = DecurseItem(GetItemInSlot(nSlot, oTarget), oTarget, nLevel);
                break;
    }
}

