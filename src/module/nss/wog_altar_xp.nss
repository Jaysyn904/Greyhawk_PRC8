// Put this script OnDeath.
// This script could be used anytime a PC/Party destroys an unholy/evil edifice

#include "x0_i0_partywide"


// Converts objects to void. Useful for delaying functions that return an object.
void ObjectToVoid(object oObject);
void ObjectToVoid(object oObject)
{ }


void main()
{
    effect eDamage;
    effect eVFX;
    object oSelf = OBJECT_SELF;

    // Get the creature who triggered this event.
    object oPC = GetLastKiller();

    // We are really interested in the ultimate master of the killer.
    while ( GetMaster(oPC) != OBJECT_INVALID )
        oPC = GetMaster(oPC);

    // Apply a visual effect.
    eVFX = EffectVisualEffect(VFX_FNF_WAIL_O_BANSHEES);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oSelf);

    // Cause damage.
    eDamage = EffectDamage(d10(5), DAMAGE_TYPE_MAGICAL);
    eVFX = EffectVisualEffect(VFX_IMP_NIGHTMARE_HEAD_HIT);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eDamage, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX   , oPC);

    // Give 1000 experience (to party) to us.
    DelayCommand(2.0, GiveXPToAll(oSelf, 1000));

    // Have text appear over the PC's head.
    FloatingTextStringOnCreature("A great evil has been cleansed from Oerth!", oPC);

    // Only fire once per PC.
    if ( GetLocalInt(OBJECT_SELF, "DO_ONCE__" + ObjectToString(oPC)) )
        return;
    SetLocalInt(OBJECT_SELF, "DO_ONCE__" + ObjectToString(oPC), TRUE);

    // The PC (only) has become more Good.
    AdjustAlignment(oPC, ALIGNMENT_GOOD, 10, FALSE);
}


