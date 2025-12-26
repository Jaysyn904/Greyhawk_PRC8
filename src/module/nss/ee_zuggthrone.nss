// This is for those non-evil PCs who attempt to enter the forbidden light
// around Zuggtmoy's throne in the Greater Temple.  Energy Drain, Knockdown,
// and lightning bolt all at once.  Happens each time it is tried.  Only evil PCs
// may approach the throne.


// Returns the location oMover would be at if it moved fDistance away from oFrom
// in a striaght line.
location AwayFromLocation(object oMover, object oFrom, float fDistance);


void main()
{
    object oPC = GetEnteringObject();
    object oThrone = GetNearestObjectByTag("EE_ZuggThrone");

    // Only fire for PCs who are non-evil.
    if ( !GetIsPC(oPC)  ||  GetAlignmentGoodEvil(oPC) == ALIGNMENT_EVIL )
        return;

    // PC loses a level (no save) with a visual that should work.
    effect eDrain = SupernaturalEffect(EffectNegativeLevel(1));
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eDrain, oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_NEGATIVE_ENERGY), oPC);

    //PC is knocked backward 5 feet. I believe this is right, though Floating text
    //should probably go somewhere else.
    // Make that 2.5 meters. I think it will work better. --TK
    FloatingTextStringOnCreature("This suddenly seems like a bad idea!", oPC, FALSE);
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, JumpToLocation(AwayFromLocation(oPC, oThrone, 2.5)));

    // PC is knocked down after the jump.
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectKnockdown(), oPC, 12.0));

    //PC takes a heavy duty bolt up the ass-- no frills, ToEE indicates 3-30 with
    //no save.  I took the path of least resistance--I guess I should take credit
    //for that pun.
    AssignCommand(oThrone,
        ActionCastSpellAtObject(SPELL_LIGHTNING_BOLT, oPC, METAMAGIC_ANY, TRUE, 12));
}


// Returns the location oMover would be at if it moved fDistance away from oFrom
// in a striaght line.
location AwayFromLocation(object oMover, object oFrom, float fDistance)
{
    object oArea = GetArea(oMover);
    vector vMover = GetPosition(oMover);
    vector vFrom  = GetPosition(oFrom);

    // Sanity check: (assume oMover is valid and in an area, since that is the entering object)
    if ( GetArea(oFrom) != oArea )
        return GetLocation(oFrom);

    // Create a vector pointing from oFrom to oMover with a length of fDistance.
    vector vOffset;
    if ( vMover == vFrom )
        vOffset = Vector(fDistance, 0.0); // Arbitrary direction.
    else
        vOffset = fDistance*VectorNormalize(vMover - vFrom);

    return Location(GetArea(oMover),
                    vMover + vOffset,
                    VectorToAngle(vOffset));
}
