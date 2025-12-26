//::///////////////////////////////////////////////
//:: tk_listener_c9
//::
//:: OnSpawn event handler for a dedicated listener.
//:://////////////////////////////////////////////
/*
    Configures a creature that will perform listening
    tasks for a placeable, etc.
*/
//:://////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: May 21, 2007
//:://////////////////////////////////////////////


void main()
{
    // Make this creature not exist to PC's.
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectVisualEffect(VFX_DUR_FREEZE_ANIMATION), OBJECT_SELF);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectCutsceneGhost(), OBJECT_SELF);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectVisualEffect(VFX_DUR_CUTSCENE_INVISIBILITY), OBJECT_SELF);

    // Set this creature to hear everything.
    SetListenPattern(OBJECT_SELF, "**", 1024);

    // And because this creature is supposed to be actively listening...
    SetActionMode(OBJECT_SELF, ACTION_MODE_DETECT, TRUE);
}

