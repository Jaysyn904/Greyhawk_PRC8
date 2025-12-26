// OnEnter script for those entering the elemental levels of Inverness.

void main()
{
    object oEnterer = GetEnteringObject();

    // Only fire for PCs going through the time portal.
    if ( !GetLocalInt(oEnterer, "GToI_TimePortal_Active") )
        return;
    // Clear the portal flag.
    DeleteLocalInt(oEnterer, "GToI_TimePortal_Active");

    // Visual flair.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_HEALING_X), oEnterer);

    // End cutscene mode. (It was started in "gtportal".)
    DelayCommand(3.0, SetCutsceneMode(oEnterer, FALSE));

}

