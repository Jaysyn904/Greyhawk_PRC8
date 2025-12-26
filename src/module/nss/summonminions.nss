// GToI epilogue scene -- the Seer summons minions. Everyone needs minions. When do I get some? :)
// OBJECT_SELF is either the duke or the Seer, depending on how the final cut is edited.


// Creates a minion from sResRef at lSpawn, then sends the minion to oCaster.
// Takes 3 seconds to get all the commands issued.
void CreateMinion(string sResRef, location lSpawn, object oCaster);


void main()
{
    object oPC = GetPCSpeaker();
    object oSeer = GetObjectByTag("GT_Seer_End");
    location lSummon1 = GetLocation(GetNearestObjectByTag("WP_Minion1"));
    location lSummon2 = GetLocation(GetNearestObjectByTag("WP_Minion2"));

    ActionPauseConversation();

    // The Seer casts his spell.
    DelayCommand(1.0, AssignCommand(oSeer, ActionCastFakeSpellAtObject(SPELL_WEIRD, oSeer)));
    DelayCommand(2.00, ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_DUR_ANTI_LIGHT_10), lSummon1, 7.0));
    DelayCommand(2.25, ApplyEffectAtLocation(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_DUR_ANTI_LIGHT_10), lSummon2, 7.0));

    // The spell has results.
    DelayCommand(4.00, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMON_EPIC_UNDEAD), lSummon1));
    DelayCommand(4.25, ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SUMMON_EPIC_UNDEAD), lSummon2));
    DelayCommand(6.00, CreateMinion("gt_raryminion",  lSummon1, oSeer));
    DelayCommand(6.25, CreateMinion("gt_raryminion2", lSummon2, oSeer));
    // The minions get orders after 9.0 and 9.25 seconds.

    DelayCommand(10.0, ActionResumeConversation());
}


// Creates a minion from sResRef at lSpawn, then sends the minion to oCaster.
// Takes 3 seconds to get all the commands issued.
void CreateMinion(string sResRef, location lSpawn, object oCaster)
{
    object oMinion = CreateObject(OBJECT_TYPE_CREATURE, sResRef, lSpawn);
    ChangeFaction(oMinion, oCaster); // Just in case.
    DelayCommand(3.0, AssignCommand(oMinion, ActionMoveToObject(oCaster)));
}

