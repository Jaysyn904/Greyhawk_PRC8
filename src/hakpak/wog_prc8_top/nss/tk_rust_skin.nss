//:://////////////////////////////////////////////////
//:: tk_rust_skin
/*
  Tag-based script for the rust monster's skin item.
  Metal weapons are rusted on-hit, and metallic
  creatures are damaged when hitting with fists or a
  creature weapon (excluding fists and slams if gloves
  are worn).

  This script relies upon having a CEP-aware version
  of x2_inc_itemprop (to detect dual-wielders).
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////


#include "x2_inc_switches"
#include "prc_x2_itemprop"
#include "tk_rust_inc"


// Handles feedback for metallic weapon strikes.
// sMessage will be prepended with "Your " + sWeapon or something similar.
void FeedbackWeapon(object oAttacker, string sWeapon, string sMessage);
// Handles feedback for metallic creature strikes.
void FeedbackCreature(object oAttacker);


void main()
{
    // This event was processed.
    SetExecutedScriptReturnValue();
    // We're only handling on-hit.
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ONHITCAST )
        return;


    object oAttacker = GetSpellTargetObject();
    object oWeapon = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oAttacker);
    float fAttackerMetal = 0.0;  // Set only if the attack was made with bare "hands".

    // Ignore ranged hits.
    if ( GetWeaponRanged(oWeapon) )
        return;

    if ( oWeapon != OBJECT_INVALID )
    {
        // Check for a dual-wielder.
        object oOffWeapon = GetItemInSlot(INVENTORY_SLOT_LEFTHAND, oAttacker);
        if ( IPGetIsMeleeWeapon(oOffWeapon) )
            // Can't tell which weapon caused the hit, so assume a 60-40 split.
            if ( Random(100) < 40 )
                // Assume the off-hand weapon hit instead of the main hand.
                oWeapon = oOffWeapon;
    }
    else // oWeapon == OBJECT_INVALID
    {
        // Creature metal matters, but delay the calculation for probable efficiency.
        // (Thinking that this is most likely a monk wearing gloves at this point.)
        int bCreatureMatters = TRUE;

        // Was a creature weapon used?
        object oClaw = GetItemInSlot(INVENTORY_SLOT_CWEAPON_L, oAttacker);
        object oBite = GetItemInSlot(INVENTORY_SLOT_CWEAPON_B, oAttacker);
        // Randomly choose among possibilities, since we can't tell which one was used.
        // (Equal probabilities for the two claw slots; 1/3 chance for the bite if it exists.)
        oWeapon = GetItemInSlot(INVENTORY_SLOT_CWEAPON_R, oAttacker);
        if ( oClaw != OBJECT_INVALID  &&
             ( oWeapon == OBJECT_INVALID  ||  Random(2) == 0 ) )
            oWeapon = oClaw;
        if ( oBite != OBJECT_INVALID  &&
             ( oWeapon == OBJECT_INVALID  ||  Random(3) == 0 ) )
            oWeapon = oBite;

        if ( oWeapon == OBJECT_INVALID  ||  GetBaseItemType(oWeapon) == BASE_ITEM_CBLUDGWEAPON )
        {
            // Were gloves covering the "hands"?
            object oGloves = GetItemInSlot(INVENTORY_SLOT_ARMS, oAttacker);
            // This is a shared slot. We want gloves, not bracers.
            int nType = GetBaseItemType(oGloves);
            if ( nType == BASE_ITEM_GLOVES  ||
                 nType == 376  ||  nType == 377 )   // Spiked and bladed gloves (CEP).
            {
                // "Hands" covered.
                oWeapon = oGloves;
                bCreatureMatters = FALSE;
            }
        }
        // Now calculate the creature metal if it still matters.
        if ( bCreatureMatters )
            fAttackerMetal = GetCreatureMetal(oAttacker);
    }

    // Rust weapons that are metal.
    if ( GetItemMetalContent(oWeapon, FALSE) > 0.0 )
    {
        // SRD says no saving throw here, but I'll comment out the code for it
        // (instead of deleting it) since some people might want it.
        //// Allow a saving throw.
        //if ( ReflexSave(oAttacker, GetRustDC(OBJECT_SELF)) )
        //    // Weapon survived. Inform the player.
        //    FeedbackWeapon(oAttacker, GetName(oWeapon),
        //            GetStringByStrRef(16818301, GetGender(oAttacker))); // " resists the rust effects."
        //else
        {
            // Weapon is toast. Inform the player.
            FeedbackWeapon(oAttacker, GetName(oWeapon),
                    GetStringByStrRef(16818302, GetGender(oAttacker))); // " damages the monster, but is destroyed in the process!"
            // Destroy the weapon.
            RustItem(oWeapon);
            // Auxilliary damage if the weapon was a creature weapon.
            // (This represents the pain of losing the weapon, not rusting damage.)
            if ( fAttackerMetal > 0.0 )
                ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(d6(2)), oAttacker);
        }
    }
    else if ( fAttackerMetal > 0.0 )
    {
        // A metal creature attacked with fists or a creature weapon that was not
        // individually flagged as metal.
        FeedbackCreature(oAttacker);

        // This is (typically) less damage than inflicted by the antennae.
        // SRD did not specify what happens in this case, but it makes sense to me.
        int nDamage = d12(2) + GetAbilityModifier(ABILITY_CONSTITUTION, OBJECT_SELF);
        // The ratio of damage done to max hit points gives the fraction
        // of the creature's metallic content that gets dropped as scrap.
        float fScrapWeight = fAttackerMetal * IntToFloat(nDamage)
                             / IntToFloat(GetMaxHitPoints(oAttacker));
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage), oAttacker);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_STARBURST_RED), oAttacker);
        // Some scrap metal falls off.
        ConfigureRustItem(CreateObject(OBJECT_TYPE_ITEM, RUST_PILE_RESREF, GetLocation(oAttacker)),
                          fScrapWeight);
    }
    // else no metal involved, so nothing to do.
}


// Handles feedback for metallic weapon strikes.
// sMessage will be prepended with "Your " + sWeapon or something similar.
void FeedbackWeapon(object oAttacker, string sWeapon, string sMessage)
{
    object oMaster = GetMaster(oAttacker);

    if ( oMaster == OBJECT_INVALID )
        // No master, so inform the attacker.
        FloatingTextStringOnCreature(
                GetStringByStrRef(16818300, GetGender(oAttacker)) +     // "Your "
                sWeapon + sMessage, oAttacker, FALSE);
    else if ( GetTag(oAttacker) == "X2_S_FAERIE001" )
        // Special reporting for Shelgarn's pesky :) blade.
        FloatingTextStringOnCreature(GetName(oAttacker) + " " +
                sMessage, oMaster, FALSE);
    else
        // NPCs don't need to be told, so inform the master.
        FloatingTextStringOnCreature(GetName(oAttacker) + "'s " +
                sWeapon + sMessage, oMaster, FALSE);
}


// Handles feedback for metallic creature strikes.
void FeedbackCreature(object oAttacker)
{
    object oMaster = GetMaster(oAttacker);

    if ( oMaster == OBJECT_INVALID )
        // No master, so inform the attacker.
        FloatingTextStringOnCreature(
            "You damage the monster,\nbut your metal body is rusted in the process!",
            oAttacker, FALSE);
    else
        // NPCs don't care, so inform the master.
        FloatingTextStringOnCreature(GetName(oAttacker) +
            " damages the monster,\nbut its metal body is rusted in the process!",
            oMaster, FALSE);
}

