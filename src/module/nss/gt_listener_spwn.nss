//::///////////////////////////////////////////////
//:: gt_listener_spwn
//::
//:: OnSpawn event handler for the orb's listener.
//:://////////////////////////////////////////////
/*
    Configures a creature that will perform listening
    tasks for a placeable, etc.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:://////////////////////////////////////////////


// Links the caller to the trigger GT_ORB_ZONE.
void FindZone();


void main()
{
    object oSelf = OBJECT_SELF;

    // Make this creature not exist to PC's.
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(
        EffectVisualEffect(VFX_DUR_FREEZE_ANIMATION)), oSelf);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(
        EffectCutsceneGhost()), oSelf);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(
        EffectVisualEffect(VFX_DUR_CUTSCENE_INVISIBILITY)), oSelf);

    // Set this creature to listen for the command words.
    SetListenPattern(oSelf, "**(ALRASTIL|IXAM|MYRG|PENTUKO)**", 1025);
    SetListening(oSelf, TRUE);

    // And because this creature is supposed to be actively listening...
    SetActionMode(oSelf, ACTION_MODE_DETECT, TRUE);

    // Find the listening zone so it does not need to be refound every time
    // someone speaks.
    FindZone();
}


// Links the caller to the trigger GT_ORB_ZONE.
void FindZone()
{
    object oZone = GetObjectByTag("GT_ORB_ZONE");

    // Safety check since there is no guarantee what order things will occur
    // on module load. Maybe this script fires before the trigger is instantiated.
    if ( oZone == OBJECT_INVALID )
        DelayCommand(60.0, FindZone());
    else
        SetLocalObject(OBJECT_SELF, "ListeningZone", oZone);
}

