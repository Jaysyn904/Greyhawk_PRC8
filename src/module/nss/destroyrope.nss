// Collapses the Inverness pile of rubble, destroys the saftey rope, and swings
// the PC speaker to safety.

void main()
{
    object oPC = GetPCSpeaker();

    // Destroy the rope.
    DestroyObject(GetLocalObject(OBJECT_SELF, "SafetyRope_" + ObjectToString(oPC)));

    // Swing the PC to safety.
    AssignCommand(oPC, ClearAllActions());
    AssignCommand(oPC, JumpToObject(GetWaypointByTag("WP_PitReturn")));
    // Not exactly a smooth landing...
    DelayCommand(0.5, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectKnockdown(), oPC, 3.0));

    // Collapse the rubble.
    ExecuteScript("gt_rubblecollaps", OBJECT_SELF);
    // Disable the trigger that would have received a falling PC.
    DestroyObject(GetObjectByTag("TriggerPit"));
}

