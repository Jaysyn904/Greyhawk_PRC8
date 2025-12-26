#include "x2_inc_switches"

void main()
{
    // We are only handling activation.
    // In particular, we are *not* going to kill a PC for acquiring this potion.
    if ( GetUserDefinedItemEventNumber() != X2_ITEM_EVENT_ACTIVATE )
        return;

    object oActivator = GetItemActivator();
    object oTarget = GetItemActivatedTarget();

    // Visual flair.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_CHARM), oTarget);

    // See if we are currently submerged.
    if ( GetLocalInt(GetArea(oTarget), "UnderwaterArea") )
        // Flag the activator as being able to breathe water.
        SetLocalInt(oTarget, "WaterBreath", TRUE);

    else
    {
        // Big problem. Can no longer breathe air!
        if ( oTarget == oActivator )
            DelayCommand(1.5, FloatingTextStringOnCreature("You are not underwater!",
                                oTarget, FALSE));
        else
            DelayCommand(1.5, FloatingTextStringOnCreature(GetName(oTarget) +
                                " is not underwater!", oActivator, FALSE));
        DelayCommand(2.0,
            FloatingTextStringOnCreature("Suddenly, asphyxia sets in...", oTarget, TRUE));
        DelayCommand(4.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectVisualEffect(VFX_IMP_DEATH), oTarget));
        DelayCommand(6.0, ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                            SupernaturalEffect(EffectDeath()), oTarget));
    }
}

