// GToI epilogue scene -- the Seer (OBJECT_SELF) attacks.


// Starts a cutscene for all creatures in the area oArea, with the cutscene
// lasting fDuration seconds.
void StartCutscene(object oArea, float fDuration);

// Sets the camera mode for all PCs in the area oArea.
// nMode must be a CAMERA_MODE_* constant.
void AreaCameraMode(object oArea, int nMode);

// Sets the camera facing for all PCs in the area oArea.
// fDirection is the number of degrees counterclockwise from east.
//   (0.0f=East, 90.0f=North, 180.0f=West, 270.0f=South)
// fDistance is the distance of the camera from the PC. Valid range: 1.0 to 25.0
// fPitch measures the vertical angle of the camera. Valid range: 1.0 to 89.0
// nTransitionType must be a CAMERA_TRANSITION_TYPE_* constant.
// A value of -1.0 for any numeric parameter will be ignored, so the current
// value for each PC will be retained.
void AreaCameraFacing(object oArea, float fDirection, float fDistance=-1.0, float fPitch=-1.0, int nTransition=CAMERA_TRANSITION_TYPE_SNAP);

// Applies eEffect to every PC and associates of a PC in the area oArea.
// Does not check for associates of associates.
// nDurationType is a DURATION_TYPE_* constant.
// fDuration is the duration of the effect in seconds (for temporary effects).
void AreaApplyEffect(int nDurationType, effect eEffect, object oArea, float fDuration=0.0);

// Causes the caller to exit its current area (then self-destruct) via a door
// when not in a conversation or combat.
void GracefulExit();


// -----------------------------------------------------------------------------


void main()
{
    // Cast members.
    object oPC = GetPCSpeaker();
    object oSeer = OBJECT_SELF;
    object oLord = GetObjectByTag("GT_DukeKarll_End");
    object oGuard1 = GetObjectByTag("LDEnd1");
    object oGuard2 = GetObjectByTag("LDEnd2");
    object oScribe = GetObjectByTag("GT_Scribe_End");
    object oConstable = GetObjectByTag("GT_SirVeldan_End");
    object oConstableDouble = GetObjectByTag("GT_SirVeldan");

    // Some props.
    object oArea = GetArea(oPC);
    object oSpellTarget = GetObjectByTag("WP_TargetGuards");
    effect eHold = EffectCutsceneImmobilize();
    effect eHoldVFX = EffectVisualEffect(VFX_DUR_PARALYZE_HOLD);
    effect eDeathVFX = EffectVisualEffect(VFX_IMP_DEATH_L);
    effect eDeath = EffectDeath();


    // Cutscene mode.
    StartCutscene(oArea, 18.0);

    // Prepare the camera.
    AreaCameraMode(oArea, CAMERA_MODE_TOP_DOWN);
    AreaCameraFacing(oArea, 350.0, 20.0, 55.0, CAMERA_TRANSITION_TYPE_CRAWL);


    // First spell -- mass hold person.
    DelayCommand(1.0, ActionCastFakeSpellAtObject(SPELL_CIRCLE_OF_DOOM, oPC));
    // Hold the lord and PCs & associates
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHold, oLord));
    DelayCommand(3.5, AreaApplyEffect(DURATION_TYPE_PERMANENT, eHold, oArea));
    // Matching visual effects.
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHoldVFX, oLord));
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHoldVFX, oGuard1));
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHoldVFX, oGuard2));
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHoldVFX, oConstable));
    DelayCommand(3.5, ApplyEffectToObject(DURATION_TYPE_PERMANENT, eHoldVFX, oScribe));
    DelayCommand(3.5, AreaApplyEffect(DURATION_TYPE_PERMANENT, eHoldVFX, oArea));

    // Second spell -- mass death.
    DelayCommand(7.0, ActionCastFakeSpellAtObject(SPELL_POWER_WORD_KILL, oSpellTarget));
    // Kill the extras.
    DelayCommand(12.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, oGuard1));
    DelayCommand(12.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, oGuard2));
    DelayCommand(12.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, oConstable));
    DelayCommand(12.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeath, oScribe));
    // Sync with the "mirror area" -- The constable is the only named NPC to die here.
    DelayCommand(12.0, AssignCommand(oConstableDouble, GracefulExit()));
    // Matching visual effects.
    DelayCommand(10.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeathVFX, oGuard1));
    DelayCommand(10.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeathVFX, oGuard2));
    DelayCommand(10.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeathVFX, oConstable));
    DelayCommand(10.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eDeathVFX, oScribe));

    // The duke gets his say in.
    DelayCommand(13.0, AssignCommand(oLord, SpeakString("Traitor!")));

    // Continue with the conversation.
    DelayCommand(18.5, ActionStartConversation(oPC, "finalsequence"));
}


// -----------------------------------------------------------------------------


// Starts a cutscene for all creatures in the area oArea, with the cutscene
// lasting fDuration seconds.
void StartCutscene(object oArea, float fDuration)
{
    // Loop through all creatures in the area.
    object oActor = GetFirstObjectInArea(oArea);
    while ( oActor != OBJECT_INVALID )
    {
        // Only target creatures who are not already in a cutscene.
        if ( GetObjectType(oActor) == OBJECT_TYPE_CREATURE  &&  !GetCutsceneMode(oActor) )
        {
            // In and out of cutscene mode.
            SetCutsceneMode(oActor);
            AssignCommand(oArea, DelayCommand(fDuration, SetCutsceneMode(oActor, FALSE)));
        }

        // Update the loop.
        oActor = GetNextObjectInArea(oArea);
    }
}


// Sets the camera mode for all PCs in the area.
// nMode must be a CAMERA_MODE_* constant.
void AreaCameraMode(object oArea, int nMode)
{
    // Loop through all PCs.
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        // Set the camera mode if in the right area.
        if ( GetArea(oPC) == oArea  )
            SetCameraMode(oPC, nMode);

        // Update the loop.
        oPC = GetNextPC();
    }
}

// Sets the camera facing for all PCs in the area.
// fDirection is the number of degrees counterclockwise from east.
//   (0.0f=East, 90.0f=North, 180.0f=West, 270.0f=South)
// fDistance is the distance of the camera from the PC. Valid range: 1.0 to 25.0
// fPitch measures the vertical angle of the camera. Valid range: 1.0 to 89.0
// nTransitionType must be a CAMERA_TRANSITION_TYPE_* constant.
// A value of -1.0 for any numeric parameter will be ignored, so the current
// value for each PC will be retained.
void AreaCameraFacing(object oArea, float fDirection, float fDistance=-1.0, float fPitch=-1.0, int nTransition=CAMERA_TRANSITION_TYPE_SNAP)
{
    // Loop through all PCs.
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        // Set the camera facing if in the right area.
        if ( GetArea(oPC) == oArea  )
            AssignCommand(oPC, SetCameraFacing(fDirection, fDistance, fPitch, nTransition));

        // Update the loop.
        oPC = GetNextPC();
    }
}


// Applies eEffect to every PC and associates of a PC in the area oArea.
// Does not check for associates of associates.
// nDurationType is a DURATION_TYPE_* constant.
// fDuration is the duration of the effect in seconds (for temporary effects).
void AreaApplyEffect(int nDurationType, effect eEffect, object oArea, float fDuration=0.0)
{
    // Loop through all PCs.
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        // Area check.
        if ( GetArea(oPC) == oArea  )
        {
            ApplyEffectToObject(nDurationType, eEffect, oPC, fDuration);

            // Check associates.
            int nAssociateType = 0;
            while ( nAssociateType++ < 5 ) // Five associate types, numbered 1 through 5.
                ApplyEffectToObject(nDurationType, eEffect,
                                    GetAssociate(nAssociateType, oPC), fDuration);
            // Handle multiple henchmen.
            int nHench = 2;
            object oHench = GetHenchman(oPC, nHench);
            while ( oHench != OBJECT_INVALID )
            {
                ApplyEffectToObject(nDurationType, eEffect, oHench, fDuration);
                oHench = GetHenchman(oPC, ++nHench);
            }
        }

        // Update the loop.
        oPC = GetNextPC();
    }
}


// Causes the caller to exit its current area (then self-destruct) via a door
// when not in a conversation or combat.
void GracefulExit()
{
    object oSelf = OBJECT_SELF;

    // Check for being busy.
    if ( IsInConversation(oSelf)  ||  GetIsInCombat(oSelf) )
    {
        DelayCommand(2.0, GracefulExit());
        return;
    }

    // Find an exit.
    object oDoor = GetNearestObject(OBJECT_TYPE_DOOR, oSelf);

    // Excuse ourselves.
    ClearAllActions();
    SpeakString("Excuse me please.");

    // Get out of here.
    ActionMoveToObject(oDoor);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 2.0);
    ActionDoCommand(DestroyObject(oSelf, 1.0));

    // As a backup, in case we get stuck.
    DestroyObject(oSelf, 60.0);
}

