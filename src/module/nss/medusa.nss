// Transforms the caller into a medusa.

#include "hench_i0_ai"

void main()
{
    object oSelf = OBJECT_SELF;
    effect eShape = EffectPolymorph(POLYMORPH_TYPE_MEDUSA);
    effect eVis = EffectVisualEffect(VFX_FNF_SUMMON_UNDEAD);

    // Only transform once.
    if ( GetLocalInt(oSelf, "MEDUSAMORPH") )
        return;
    SetLocalInt(oSelf, "MEDUSAMORPH", TRUE);

    // Change into a medusa
    SetName(oSelf, "Medusa");
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eShape, oSelf);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, eVis, GetLocation(oSelf));

    // Make sure we're not flagged as unhurtable.
    SetPlotFlag(oSelf, FALSE);

    // Turn into an enemy.
    DelayCommand(0.5, ChangeToStandardFaction(oSelf, STANDARD_FACTION_HOSTILE));
    DelayCommand(1.0, DetermineCombatRound());
}
