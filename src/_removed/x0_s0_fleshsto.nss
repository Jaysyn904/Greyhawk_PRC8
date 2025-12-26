// HCR v3.2.0 - Had to recompile for change in DoPetrification to take effect.
//::///////////////////////////////////////////////
//:: Flesh to Stone
//:: FileName:  x0_s0_fleshsto
//:://////////////////////////////////////////////
/*
   The target freezes in place, standing helpless.
*/
//:://////////////////////////////////////////////
//:: Created By: Brent Knowles
//:: Created On: October 16, 2002
//:://////////////////////////////////////////////

#include "X0_I0_SPELLS"
#include "x2_inc_spellhook"

void main()
{

    // Spellcast hook code
    // Added 2003-06-20 by Georg
    // If you want to make changes to all spells,
    // check x2_inc_spellhook.nss to find out more.
    if ( !X2PreSpellCastCode() )
        // If code within the PreSpellCastHook (i.e. UMD) reports FALSE, do not run this spell.
        return;
    // End of spell cast hook


    object oCaster = OBJECT_SELF;
    object oTarget = GetSpellTargetObject();

    // Check spell resistance.
    if ( MyResistSpell(oCaster, oTarget) < 1 )
        // Petrified.
        DoPetrification(GetCasterLevel(oCaster), oCaster, oTarget, GetSpellId(), GetSpellSaveDC());
}
