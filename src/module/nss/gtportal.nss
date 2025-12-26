// The Inverness time portal to the elemental levels.


// Clears the caller's action queue then jumps to oTarget.
void ClearAndJump(object oTarget);


void main()
{
    object oPC = GetPCSpeaker();
    object oArea = GetArea(oPC);
    object oTarget = GetWaypointByTag("WP_AetherPC");

    // Visual flair
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_TIME_STOP), oPC);
    DelayCommand(6.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                            EffectVisualEffect(VFX_IMP_HEALING_X), oPC));

    // Cutscene mode for this transition. (Cutscene ends in "enterghosttower".)
    SetCutsceneMode(oPC, TRUE);
    SetCameraMode(oPC, CAMERA_MODE_TOP_DOWN);

    // Cutscene mode transition.
    SetLocalInt(oPC, "GToI_TimePortal_Active", TRUE);
    DelayCommand(7.0, AssignCommand(oPC, ClearAndJump(oTarget)));
}


// Clears the caller's action queue then jumps to oTarget.
void ClearAndJump(object oTarget)
{
    ClearAllActions();
    JumpToObject(oTarget);
}

