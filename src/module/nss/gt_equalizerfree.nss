// gt_equalizerfree.nss
// create the equalizer sword on the speaking PC

void VoidCreateItemOnObject(string ResRef, object oRecipient)
{
    object oItem = CreateItemOnObject(ResRef, oRecipient);
//    SendMessageToPC(oRecipient,"VoidCreateItemOnObject: Just attempted to create gt_equalizer on "+GetName(oRecipient));
//    SendMessageToPC(oRecipient,"VoidCreateItemOnObject: result of GetIsObjectValid(oItem) is "+IntToString(GetIsObjectValid(oItem)));
}

void main()
{
    object oTarget;
    effect eVFX;

    // Get the PC who is in this conversation.
    object oPC = GetPCSpeaker();
    if (GetIsObjectValid(oPC))
        {
        //PrintString("gt_equalizerfree (main): GetPCSpeaker() returned valid object "+GetName(oPC));
        }
    else
        {
        PrintString("gt_equalizerfree (main): GetPCSpeaker() returned invalid object");
        }

    // Destroy objects (not fully effective until this script ends).

    eVFX = EffectVisualEffect(VFX_COM_SPARKS_PARRY);
    oTarget = GetObjectByTag("GT_SwordEqualizer");
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oTarget);
    DestroyObject(oTarget, 3.0);

    // To avoid needing another resource in the palette, don't destroy stone
    // Otherwise, create the stone using a WP, as is done with the sword.
//    eVFX = EffectVisualEffect(136);
//    oTarget = GetObjectByTag("GT_SwordStone");
//    ApplyEffectToObject(DURATION_TYPE_INSTANT, eVFX, oTarget);
//    DestroyObject(oTarget, 3.0);

    // Give "gt_equalizer" to the PC.
    DelayCommand(3.1, VoidCreateItemOnObject("gt_equalizer", oPC));
//    DelayCommand(3.2, SendMessageToPC(oPC,"Just attempted to create gt_equalizer on "+GetName(oPC)));
}

