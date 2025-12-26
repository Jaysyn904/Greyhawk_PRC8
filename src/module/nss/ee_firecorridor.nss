//DM Wise
//7-18-10
//Script to Deal with those PCs who enter the Corridor of Fire.
void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    FloatingTextStringOnCreature("Strange red lights that dance in this hallway seem to be the source of the hot temperatures here.", oPC, FALSE);
    FloatingTextStringOnCreature("The farther you go, the hotter it gets!", oPC, FALSE);

    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(5, DAMAGE_TYPE_FIRE), oPC);
    ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_GAS_EXPLOSION_FIRE), GetLocation(oPC));
}

