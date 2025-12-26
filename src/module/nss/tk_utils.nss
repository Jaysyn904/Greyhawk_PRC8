// This include file has some commonly-useful functions in it. -- Krit
// Latest revision: 11/25/11


// -----------------------------------------------------------------------------
// Some helper utilities, probably not used outside this file.


// Used to re-kill characters who were temporarily raised so they could jump.
// nHP is the number of hit points the character had (before the raise), needed
// since there is a difference between "dying" and "dead".
void TK_Rekill(object oTarget, int nHP);


// -----------------------------------------------------------------------------


// Clears the caller's action queue, then jumps it to oTarget. (Useful when the
// jump is to be delayed.)
//
// If bJumpAssociates is TRUE then associates will also be jumped. (Useful when
//     jumping within an area; not needed when jumping to a new area, unless
//     blocking autofollow.)
// If bAction is TRUE then the action queue is used. (Less reliable, but an option.)
// If bBlockAutoFollow is TRUE then any PCs who are following the caller will
//     stop following (so they should not follow the caller to oTarget).
//     (It is advisable to jump associates if blocking autofollow and jumping to
//     another area.)
void ClearAndJump(object oTarget, int bJumpAssociates=FALSE, int bAction=FALSE, int bBlockAutoFollow=FALSE);
void ClearAndJump(object oTarget, int bJumpAssociates=FALSE, int bAction=FALSE, int bBlockAutoFollow=FALSE)
{
    // Handle the auto-follow train.
    if ( bBlockAutoFollow )
    {
        object oSelf = OBJECT_SELF;

        // Cycle through all PCs.
        object oPC = GetFirstPC();
        while ( oPC != OBJECT_INVALID )
        {
            if ( GetCurrentAction(oPC) == ACTION_FOLLOW  &&
                 GetLocalObject(oPC, "AutoFollow_Target") == oSelf )
                // Stop following me!
                AssignCommand(oPC, ClearAllActions());

            // Update the loop.
            oPC = GetNextPC();
        }
    }


    // Have the caller clear and jump.
    ClearAllActions();
    if ( bAction )
        ActionJumpToObject(oTarget);
    else
        JumpToObject(oTarget);


    // Handle associates.
    if ( bJumpAssociates )
    {
        // Delay these a bit so that the master jumps first.
        DelayCommand(0.40, AssignCommand(GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION),
                                        ClearAndJump(oTarget, TRUE, bAction, bBlockAutoFollow)));
        DelayCommand(0.45, AssignCommand(GetAssociate(ASSOCIATE_TYPE_DOMINATED),
                                        ClearAndJump(oTarget, TRUE, bAction, bBlockAutoFollow)));
        DelayCommand(0.50, AssignCommand(GetAssociate(ASSOCIATE_TYPE_FAMILIAR),
                                        ClearAndJump(oTarget, TRUE, bAction, bBlockAutoFollow)));
        DelayCommand(0.55, AssignCommand(GetAssociate(ASSOCIATE_TYPE_SUMMONED),
                                        ClearAndJump(oTarget, TRUE, bAction, bBlockAutoFollow)));
        // Multiple henchman support.
        int nHench = 1;
        object oHench = GetHenchman(OBJECT_SELF, 1);
        while ( oHench != OBJECT_INVALID )
        {
            DelayCommand(0.60, AssignCommand(oHench, ClearAndJump(oTarget, TRUE, bAction, bBlockAutoFollow)));
            oHench = GetHenchman(OBJECT_SELF, ++nHench);
        }
    }
}


// Jumps the caller to oTarget, even if the caller is dead or otherwise
// uncommandable.
//
// Since this is intended more as a plot device than as a player's option,
// this (currently) has fewer options than ClearAndJump(). The envisioned use
// is when the party has to vacate an area (e.g. because it is about to implode),
// so no need to explicitly jump associates or worry about auto-follow or other
// details like that.
void AlwaysJump(object oTarget);
void AlwaysJump(object oTarget)
{
    // Allow the dead to jump.
    int nHP = GetCurrentHitPoints();
    if ( nHP <= -10 )
    {
        object oSelf = OBJECT_SELF;
        object oEffectMaker = GetArea(oSelf);
        if ( oEffectMaker == OBJECT_INVALID )
            oEffectMaker = GetModule();

        // Temporary raise.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectResurrection(), oSelf);
        AssignCommand(oEffectMaker, DelayCommand(1.0, TK_Rekill(oSelf, nHP)));
    }
    else if ( nHP <= 0 )
    {
        object oSelf = OBJECT_SELF;
        object oEffectMaker = GetArea(oSelf);
        if ( oEffectMaker == OBJECT_INVALID )
            oEffectMaker = GetModule();

        // Temporary heal.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(1-nHP), oSelf);
        AssignCommand(oEffectMaker, DelayCommand(1.0, TK_Rekill(oSelf, nHP)));
    }

    // Handle commandability.
    int bIsCommandable = GetCommandable();
    SetCommandable(TRUE);

    // Have the caller clear and jump.
    ClearAllActions();
    JumpToObject(oTarget);

    // Restore commandability (after the jump registers).
    if ( !bIsCommandable )
        SetCommandable(FALSE);
}


// -----------------------------------------------------------------------------

// Temporarily bypasses permanent item properties of the given type and subtype
// from items equipped by oCreature. To take advantage of this bypass, commands
// must be executed immeditely after this script finishes (i.e. an assigned
// command or a command delayed for 0.0 seconds).
//
// nType must be an ITEM_PROPERTY_* constant.
// nSubType must be an IP_CONST_* constant corresponding to nType.
//
// Bypassing damage immunity is bugged, so don't do it.
void BypassItemProperties(object oCreature, int nType, int nSubType);
void BypassItemProperties(object oCreature, int nType, int nSubType)
{
    object oItem;
    itemproperty ipBypass;

    // Loop through oCreature's inventory slots.
    int nSlot = NUM_INVENTORY_SLOTS;
    while ( nSlot-- > 0 )
    {
        // Get the item in this slot.
        oItem = GetItemInSlot(nSlot, oCreature);
        if ( oItem != OBJECT_INVALID )
        {
            // Loop through oItem's item properties.
            ipBypass = GetFirstItemProperty(oItem);
            while ( GetIsItemPropertyValid(ipBypass) )
            {
                // See if ipBypass is what we want to bypass.
                if ( GetItemPropertyType(ipBypass) == nType        &&
                     GetItemPropertySubType(ipBypass) == nSubType  &&
                     GetItemPropertyDurationType(ipBypass) == DURATION_TYPE_PERMANENT )
                {
                    // Remove ipBypass for a split second.
                    RemoveItemProperty(oItem, ipBypass);
                    DelayCommand(0.1, AddItemProperty(DURATION_TYPE_PERMANENT, ipBypass, oItem));
                }
                // Next item property.
                ipBypass = GetNextItemProperty(oItem);
            }//while (ipBypass)
        }//if (oItem)
    }//while (nSlot)
}


// Applies eEffect to oTarget for the given duration.
// If eEffect is death, disease, fear, knockdown, level drain, ability drain,
// paralysis, poison, or a mind-affector, then any permanent item-based
// immunities to eEffect will be bypassed.
// In other words, the effect will always affect the target, unless the target
// has a pre-existing effect (or feat or temporary item property) that blocks it.
void AlwaysAffect(int nDurationType, effect eEffect, object oTarget, float fDuration=0.0);
void AlwaysAffect(int nDurationType, effect eEffect, object oTarget, float fDuration=0.0)
{
    // Determine what sorts of item properties to bypass.
    switch ( GetEffectType(eEffect) )
    {
        // Mind-affecting effects.
        case EFFECT_TYPE_FRIGHTENED:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_FEAR);
                // Continue to also bypass mind-spell immunity.
        case EFFECT_TYPE_CHARMED:
        case EFFECT_TYPE_CONFUSED:
        case EFFECT_TYPE_DAZED:
        case EFFECT_TYPE_DOMINATED:
        case EFFECT_TYPE_SLEEP:
        case EFFECT_TYPE_STUNNED:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_MINDSPELLS);
                break;

        // Drain.
        case EFFECT_TYPE_ABILITY_DECREASE:
        case EFFECT_TYPE_NEGATIVELEVEL:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_LEVEL_ABIL_DRAIN);
                break;

        // Other effects.
        case EFFECT_TYPE_DISEASE:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_DISEASE);
                break;
        case EFFECT_TYPE_PARALYZE:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_PARALYSIS);
                break;
        case EFFECT_TYPE_POISON:
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_POISON);
                break;
        case EFFECT_TYPE_INVALIDEFFECT:
                // Death, knockdown, or something else not individually detectable.
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_KNOCKDOWN);
                BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_MISCELLANEOUS, IP_CONST_IMMUNITYMISC_DEATH_MAGIC);
                break;
    }

    // Apply the effect.
    AssignCommand(OBJECT_SELF, ApplyEffectToObject(nDurationType, eEffect, oTarget, fDuration));
}


// Inflicts nAmount points of (magical) damage on oTarget, bypassing all
// permanent item-based damage resistance and vulnerability (but not immunity
// because that is bugged).
// In other words, this will (almost) always inflict the indicated damage assuming
// no custom scripting is protecting someone from magical damage with effects
// or temporary item properties.
void AlwaysDamage(object oTarget, int nAmount);
void AlwaysDamage(object oTarget, int nAmount)
{
    // Bypass resistance, immunity, and vulnerability.
    BypassItemProperties(oTarget, ITEM_PROPERTY_DAMAGE_RESISTANCE,    IP_CONST_DAMAGETYPE_MAGICAL);
    BypassItemProperties(oTarget, ITEM_PROPERTY_DAMAGE_VULNERABILITY, IP_CONST_DAMAGETYPE_MAGICAL);
    // Can't bypass immunity reliably. :(
    //BypassItemProperties(oTarget, ITEM_PROPERTY_IMMUNITY_DAMAGE_TYPE, IP_CONST_DAMAGETYPE_MAGICAL);

    // Apply the damage.
    AssignCommand(OBJECT_SELF, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                                   EffectDamage(nAmount), oTarget));
}


// -----------------------------------------------------------------------------

// Returns the direction from oFrom to oTarget.
// The direction will be in the standard range 0.0 to 360.0.
// (0.0 == East, 90.0 == North, 180.0 == West, 270.0 == South)
//
// Returns 0.0 if oFrom and oTarget are not in the same area.
//
float GetDirectionTo(object oTarget, object oFrom=OBJECT_SELF)
{
    // Make sure it makes sense to compare the positions.
    if ( GetArea(oTarget) != GetArea(oFrom)  ||  GetArea(oTarget) == OBJECT_INVALID )
        return 0.0;

    // Convert the vector from oFrom to oTarget into an angle.
    return VectorToAngle(GetPosition(oTarget) - GetPosition(oFrom));
}


// Returns the direction from oFrom to oTarget, relative to oFrom's facing.
// The direction will be in the range -180.0 to 180.0.
// (Negative numbers are to the right of oFrom, 0.0 is straight ahead, and
// postive numbers are to the left of oFrom.)
//
// Returns 0.0 if oFrom and oTarget are not in the same area.
//
float GetRelativeDirectionTo(object oTarget, object oFrom=OBJECT_SELF)
{
    // Make sure it makes sense to compare the positions.
    if ( GetArea(oTarget) != GetArea(oFrom)  ||  GetArea(oTarget) == OBJECT_INVALID )
        return 0.0;

    // Get the vector from oFrom to oTarget.
    vector vRelativePosition = GetPosition(oTarget) - GetPosition(oFrom);

    // Convert this vector to an angle, rotated to oFrom's facing.
    float fDirection = VectorToAngle(vRelativePosition) - GetFacing(oFrom);
    // Normalize the angle to the range -180 to 180.
    if ( fDirection < -180.0 )
        fDirection += 360.0;
    else if ( fDirection > 180.0 )
        fDirection -= 360.0;

    // Done.
    return fDirection;
}


// -----------------------------------------------------------------------------
// Helper utility implementations.


// Used to re-kill characters who were temporarily raised so they could jump.
// nHP is the number of hit points the character had (before the raise), needed
// since there is a difference between "dying" and "dead".
void TK_Rekill(object oTarget, int nHP)
{
    if ( GetArea(oTarget) == OBJECT_INVALID )
        // Wait for the target to finish the area transition.
        DelayCommand(1.0, TK_Rekill(oTarget, nHP));

    else if ( nHP <= -10 )
        // The dead remain dead.
        ApplyEffectToObject(DURATION_TYPE_INSTANT, SupernaturalEffect(EffectDeath(FALSE, FALSE)), oTarget);

    else
        // Restore the previous hit points. (Assume hit points are at 1; if that has
        // changed, then some sort of healing or damage has occurred, and that should
        // not be undone.)
        AlwaysDamage(oTarget, 1-nHP);
}

