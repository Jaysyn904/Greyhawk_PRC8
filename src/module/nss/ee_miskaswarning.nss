void main()
{
    object oPC = GetEnteringObject();

    // Only fire for PCs with the specified item.
    if ( !GetIsPC(oPC) )
        return;
    if ( GetItemPossessedBy(oPC, "magicrodvii") == OBJECT_INVALID )
        return;

    // Visual effects.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SCREEN_SHAKE), oPC);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_WEIRD), oPC);
    DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SCREEN_BUMP), oPC));
    DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DESTRUCTION), oPC));

    // Miska's response.
    object oMiska = GetObjectByTag("LordMiska");
    AssignCommand(oMiska, SpeakString("You dare enter my stronghold and steal my treasure!", TALKVOLUME_SHOUT));
    AssignCommand(oMiska, DelayCommand(3.0, SpeakString("You fool!  You have opened the door!  Now is the hour that I bring slaughter to the fields of Oerth!", TALKVOLUME_SHOUT)));
}

