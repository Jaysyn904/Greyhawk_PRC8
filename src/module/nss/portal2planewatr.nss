// Actions taken script that sends the speaker to the plane of water via anti-grav.


// Clears the caller's action queue then jumps to oTarget.
void ClearAndJump(object oTarget);


void main()
{
    object oPC = GetPCSpeaker();
    object oSound = GetNearestObjectByTag("AntiGrav");
    object oTarget = GetWaypointByTag("WP_WaterPC");

    // Fly up, up, and away.
    ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectDisappear(), oPC, 5.0f);
    DelayCommand(0.5, SoundObjectPlay(oSound));

    // Jump to water plane.
   DelayCommand(2.0, AssignCommand(oPC, ClearAndJump(oTarget)));
}

// Clears the caller's action queue then jumps to oTarget.
void ClearAndJump(object oTarget)
{
    ClearAllActions();
    JumpToObject(oTarget);
}

