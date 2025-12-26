// port to ruskis
const string WP_TAG = "RuskisDocks_WP";

// Jumps the caller to the supplied object.
void JumpMe(object oDestination)
{
    ClearAllActions();
    ActionJumpToObject(oDestination);
}

void main()
{
    object pc = GetPCSpeaker();
    object dest = GetObjectByTag(WP_TAG);

    FloatingTextStringOnCreature("Anchoring soul to the Temple of Sotillion...", pc);
    SetLocalInt(pc, "ResPointInt", 5);

    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), pc);
    DelayCommand(3.0, AssignCommand(pc, JumpMe(dest)));
}
