// This is the area-specific spellhook for the room of the Soul Gem.
// It prevents the raising of those killed by the sould gem's special attack
// until the Soul Gem is captured.

#include "x2_inc_switches"
#include "prc_inc_spells"

// Blocks the raise/rez attempt on oTarget.
void ResurrectionOverride(object oTarget);


void main()
{
    object oTarget = PRCGetSpellTargetObject();

    // Special results happen based on the spell.
    switch ( PRCGetSpellId() )
    {
        // The dead-curing spells:
        case SPELL_RAISE_DEAD:
        case SPELL_RESURRECTION:
                // Check for the target having been killed by Soul Gem attack.
                if ( GetLocalInt(oTarget, "SoulGem_Victim") )
                {
                    // Check for the Soul Gem having been recovered.
                    if ( GetLocalInt(GetArea(oTarget), "SoulGem_Captured") )
                        // Clear the victim flag.
                        DeleteLocalInt(oTarget, "SoulGem_Victim");
                    else
                        // Block the raise/rez.
                        ResurrectionOverride(oTarget);
                }
                break;
    }
}


// Blocks the raise/rez attempt on oTarget.
void ResurrectionOverride(object oTarget)
{
    // Stop the spell.
    SetModuleOverrideSpellScriptFinished();

    // Inform the caster.
    FloatingTextStringOnCreature("The soul of " + GetName(oTarget) +
        " does not respond to your call!", OBJECT_SELF, FALSE);
}

