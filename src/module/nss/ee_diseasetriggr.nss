//This is an OnEnter Trigger for musty mummy chambers in which PCs incur
//a 1 in 6 chance of contracting Soldier Shakes.  If no disease is contracted,
//floating text still indicates that the air is nasty.
void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs.
    if ( !GetIsPC(oPC) )
        return;

    // Only fire once per PC.
    if ( GetLocalInt(oPC, GetTag(OBJECT_SELF)) )
        return;
    SetLocalInt(oPC, GetTag(OBJECT_SELF), TRUE);

    if ( d6() == 1 )
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectDisease(DISEASE_SOLDIER_SHAKES), oPC);

    // Floating text (with or without the disease).
    FloatingTextStringOnCreature("The air in here is fetid and foul.", oPC, FALSE);
}

