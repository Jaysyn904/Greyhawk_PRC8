// GToI epilogue scene -- the Seer exits.
// OBJECT_SELF is either the duke or the Seer, depending on how the final cut is edited.


// -----------------------------------------------------------------------------

// The actual end scene wherein the Seer escapes. Written so that it can be
// run by anyone or anything (except the Seer and the two minions since they
// get destroyed half-way through).
void DoScene(object oPC);

// Removes the long-term visual effects created in "seerattacks".
// Also removes effects from oTarget's associates.
void RemoveEffectsByCaster(object oTarget, object oCaster, float fDelay);

// Fades all PCs in the area to black.
// Blackout starts after fStart seconds and ends after fEnd seconds.
void AreaBlackout(object oArea, float fSpeed, float fStart, float fEnd);


// -----------------------------------------------------------------------------


void main()
{
    object oSpeaker = GetPCSpeaker();

    // Since OBJECT_SELF might be not be around for the end of this scene (if
    // it is decided to have the Seer run the conversation), the bulk of this
    // script needs to be transferred to a more permanent object.
    AssignCommand(GetArea(oSpeaker), DoScene(oSpeaker));
}


// The actual end scene wherein the Seer escapes. Written so that it can be
// run by anyone or anything (except the Seer and the two minions since they
// get destroyed half-way through).
void DoScene(object oSpeaker)
{
    object oArea = GetArea(oSpeaker);

    object oLord = GetObjectByTag("GT_DukeKarll_End");
    object oSeer = GetObjectByTag("GT_Seer_End");
    object oMinion1 = GetObjectByTag("GT_RaryMinion");
    object oMinion2 = GetObjectByTag("GT_RaryMinion2");

    // Seer exits with a fake spell.
    AssignCommand(oSeer, ActionCastFakeSpellAtObject(SPELL_EVARDS_BLACK_TENTACLES, oSeer));
    DelayCommand(3.0, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_IMPLOSION), GetLocation(oSeer)));
    DestroyObject(oMinion1, 5.0);
    DestroyObject(oMinion2, 5.0);
    DestroyObject(oSeer, 5.0);

    // Clean up the visual effects.
    float fDelay = 6.0;
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        if ( GetArea(oPC) == oArea )
            // Unsynchronize the removal of effects.
            fDelay += 0.2;
        // Not in the 'if' statement, just in case someone manages to leave the area.
        RemoveEffectsByCaster(oPC, oSeer, fDelay);
        // Update the loop.
        oPC = GetNextPC();
    }
    // Don't forget the duke.
    RemoveEffectsByCaster(oLord, oSeer, fDelay + 0.3);

    // Blackout
    AreaBlackout(oArea, FADE_SPEED_SLOWEST, 7.5, 11.5);
    //DelayCommand(11.0, EndGame("c2end"));
}


// -----------------------------------------------------------------------------


// Removes the long-term visual effects created in "seerattacks".
// Also removes effects from oTarget's associates.
void RemoveEffectsByCaster(object oTarget, object oCaster, float fDelay)
{
    // Pre-emptive abort.
    if ( oTarget == OBJECT_INVALID )
        return;

    // Loop through the effects.
    effect eSearch = GetFirstEffect(oTarget);
    while ( GetIsEffectValid(eSearch) )
    {
        // Remove all effects by the Seer (oCaster).
        if ( GetEffectCreator(eSearch) == oCaster )
            DelayCommand(fDelay, RemoveEffect(oTarget, eSearch));
        eSearch = GetNextEffect(oTarget);
    }

    // Handle associates
    int nAssociateType = 0;
    while ( nAssociateType++ < 5 ) // Five associate types, numbered 1 through 5.
        RemoveEffectsByCaster(GetAssociate(nAssociateType, oTarget), oCaster, fDelay);
    // Handle multiple henchmen.
    int nHench = 2;
    object oHench = GetHenchman(oTarget, nHench);
    while ( oHench != OBJECT_INVALID )
    {
        RemoveEffectsByCaster(oHench, oCaster, fDelay);
        oHench = GetHenchman(oTarget, ++nHench);
    }
}


// Fades all PCs in the area to black.
// Blackout starts after fStart seconds and ends after fEnd seconds.
void AreaBlackout(object oArea, float fSpeed, float fStart, float fEnd)
{
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        if ( GetArea(oPC) == oArea ) // Comment this line out for a stand-alone module?
        {
            DelayCommand(fStart, FadeToBlack(oPC, fSpeed));
            DelayCommand(fEnd, StopFade(oPC));
        }
        oPC = GetNextPC();
    }
}

