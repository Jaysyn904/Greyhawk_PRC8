// Tag-based script for a granite maul.
// Possibly used in ToEE when destroying the Death Orb.
// Much of this code (other than the template it follows) was copied from ee_deathorb,
// specifically the second group of cases in the OnSpellCastAt handler.

const string LV_BOOM = "EE_ORB_DestructionSequence";


#include "x2_inc_switches"


void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // We are only interested in activation.
    if ( nEvent != X2_ITEM_EVENT_ACTIVATE )
        return;

    // Define the parameters.
    object oItem = GetItemActivated();
    object oTarget = GetItemActivatedTarget();
    location lTarget = GetItemActivatedTargetLocation();
    object oActivator = GetItemActivator();

    // -------------------------------------------------------------------------
    // The activation handler.

    // Check the target.
    if ( GetTag(oTarget) == "EE_DeathOrb" )
    {
        // Possibly part of an attempt to destroy the Death Orb.

        // Check that we are in the correct part of the sequence.
        if ( GetLocalInt(oTarget, LV_BOOM) == 1 )
        {
            // Update the sequence.
            SetLocalInt(oTarget, LV_BOOM, 2);

            // Some feedback.
            ApplyEffectToObject(DURATION_TYPE_INSTANT,
                                EffectVisualEffect(VFX_FNF_LOS_HOLY_10),
                                oActivator);
        }
    }
}

