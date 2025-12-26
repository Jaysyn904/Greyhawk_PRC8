//::///////////////////////////////////////////////
//:: tk_detector_inc
//:://////////////////////////////////////////////
/*
    This file defines functions that can be used
    to create a detector -- an area of effect that
    will respond to approaching enemies.

    These detectors are by default one-shot things
    that self-destruct upon detecting an enemy.

    NOTE: "Enemies" would be with respect to whatever
    object is calling the function.
*/
//:://////////////////////////////////////////////
//:: Created by: The Krit
//:: Created on: October 24, 2007
//:://////////////////////////////////////////////



//------------------------------------------------------------------------------
// CONSTANTS
//------------------------------------------------------------------------------


// The local variable that will be used to help find the area of effect.
// This should be set to true on all custom areas of effect that are created.
const string TK_AOE_INITIALIZE_FLAG = "CustomAOE_Initialized";

// Local variables on the detector:
const string TK_DETECTOR_EVENTNUM = "TK_DETECTOR_EventNum";     // Local integer set to indicate the user-defined event numbered to trigger.
const string TK_DETECTOR_EXECUTER = "TK_DETECTOR_Executer";     // Local object containing the object to run a script or receive an event.
const string TK_DETECTOR_ONESHOT  = "TK_DETECTOR_OneShot";      // Local integer set to indicate if the detector is one-shot.
const string TK_DETECTOR_SCRIPT   = "TK_DETECTOR_Script";       // Local string containing the name of the script to be run upon intrusion.

// Local object set on the executer to indicate who entered the detector.
const string TK_DETECTOR_INTRUDER = "TK_DETECTOR_Intruder";


//------------------------------------------------------------------------------
// PROTOTYPES
//------------------------------------------------------------------------------


// Creates and returns an area of effect that will serve to detect any nearby intruders.
//
// lTarget is where the effect will be centered.
// sEnterScript is the name of the script that will be executed when an intruder
//      enters the detector.
// oExecuter is the object that will execute the script. If OBJECT_INVALID, then
//      the detector itself will execute the script.
// if bOverrideScript is set to TRUE, the detector will execute sEnterScript
//      whenever any creature enters it. oExecuter will be ignored, and the
//      detector will not automatically self-destruct.
// nDesiredRadius will be used to select the size of the detector. The size used
//      will be the largest available that is not larger than nDesiredRadius (or
//      the smallest available if none are not larger).
//      Currently, the three available sizes are 2.5, 5, and 10 m radii.
// bOneShot controls whether or not the detector self-destructs. If set to FALSE,
//      the detector will not self-destruct with the standard enter script.
object TK_CreateDetector(location lTarget, string sEnterScript, object oExecuter=OBJECT_INVALID, int bOverrideScript=FALSE, int nDesiredRadius=5, int bOneShot=TRUE);

// Creates and returns an area of effect that will serve to detect any nearby intruders.
//
// oTarget is the creature around which the area will be centered.
// nEvent is the user-defined event number that will be sent to when an intruder
//      is detected.
// nDesiredRadius will be used to select the size of the detector. The size used
//      will be the largest available that is not larger than nDesiredRadius (or
//      the smallest available if none are not larger).
//      Currently, the three available sizes are 2.5, 5, and 10 m radii.
// bOneShot controls whether or not the detector self-destructs. If set to FALSE,
//      the detector will not self-destruct.
// oEvent is the object that will receive the user-defined event. If this is
//      OBJECT_INVALID, then oTarget will receive the event.
object TK_CreateDetectorOnObject(object oTarget, int nEvent, int nDesiredRadius=5, int bOneShot=TRUE, object oEvent=OBJECT_INVALID);


//------------------------------------------------------------------------------
// PRIVATE DECLARATIONS
//------------------------------------------------------------------------------

// Used by RadiusToEffect() to return two values.
struct TagAndId
{
    int ID;
    string Tag;
};

// Returns the ID and tag of the "best-fit" area of effect.
// "Best-fit" means largest available that is not larger than nRadius.
// (Or smallest available if none are not larger.)
// Currently, the three available sizes are 2.5, 5, and 10 m radii.
struct TagAndId RadiusToEffect(int nRadius)
{
    struct TagAndId EffectDesc;

    // Choose the largest effect that is not larger than nRadius.
    if ( nRadius >= 10 )
    {
        EffectDesc.ID = AOE_MOB_INVISIBILITY_PURGE;
        EffectDesc.Tag = "VFX_MOB_INVISIBILITY_PURGE";
    }
    else if ( nRadius >= 5 )
    {
        EffectDesc.ID = AOE_PER_CUSTOM_AOE;
        EffectDesc.Tag = "VFX_CUSTOM";
    }
    else // Smallest possible. (2.5m radius)
    {
        EffectDesc.ID = AOE_PER_GLYPH_OF_WARDING;
        EffectDesc.Tag = "VFX_PER_GLYPH";
    }

    // Done.
    return EffectDesc;
}



//------------------------------------------------------------------------------
// PUBLIC FUNCTIONS
//------------------------------------------------------------------------------


//------------------------------------------------------------------------------
// TK_CreateDetector()
//
// Creates and returns an area of effect that will serve to detect any nearby intruders.
//
// lTarget is where the effect will be centered.
// sEnterScript is the name of the script that will be executed when an intruder
//      enters the detector.
// oExecuter is the object that will execute the script. If OBJECT_INVALID, then
//      the detector itself will execute the script.
// if bOverrideScript is set to TRUE, the detector will execute sEnterScript
//      whenever any creature enters it. oExecuter will be ignored, and the
//      detector will not automatically self-destruct.
// nDesiredRadius will be used to select the size of the detector. The size used
//      will be the largest available that is not larger than nDesiredRadius (or
//      the smallest available if none are not larger).
//      Currently, the three available sizes are 2.5, 5, and 10 m radii.
// bOneShot controls whether or not the detector self-destructs. If set to FALSE,
//      the detector will not self-destruct with the standard enter script.
//
object TK_CreateDetector(location lTarget, string sEnterScript, object oExecuter=OBJECT_INVALID, int bOverrideScript=FALSE, int nDesiredRadius=5, int bOneShot=TRUE)
{
    // Determine the invisible area of effect to use.
    struct TagAndId EffectDesc = RadiusToEffect(nDesiredRadius);

    // Create an invisible area of effect to detect intruders.
    effect eDetector = SupernaturalEffect(EffectAreaOfEffect(EffectDesc.ID,
                            bOverrideScript ? sEnterScript : "tk_detector_ent"));
    ApplyEffectAtLocation(DURATION_TYPE_PERMANENT, eDetector, lTarget);

    // Look for the area of effect object we just created.
    object oDetector = GetFirstObjectInShape(SHAPE_CUBE, 0.0, lTarget, FALSE,
                                             OBJECT_TYPE_AREA_OF_EFFECT);
    while( GetIsObjectValid(oDetector) )
    {
        // Match creator, tag, and not initialized yet.
        if( GetAreaOfEffectCreator(oDetector) == OBJECT_SELF  &&
            GetTag(oDetector) == EffectDesc.Tag  &&
            !GetLocalInt(oDetector, TK_AOE_INITIALIZE_FLAG) )
        {
            // Flag this detector as initialized.
            SetLocalInt(oDetector, TK_AOE_INITIALIZE_FLAG, TRUE);
            // Set the local variables used by the OnEnter script.
            SetLocalInt(oDetector, TK_DETECTOR_ONESHOT, bOneShot);
            SetLocalString(oDetector, TK_DETECTOR_SCRIPT, sEnterScript);
            SetLocalObject(oDetector, TK_DETECTOR_EXECUTER,
                           oExecuter != OBJECT_INVALID ? oExecuter : oDetector);

            // Return this object.
            return oDetector;
        }

        // Get the next candidate AOE object.
        oDetector = GetNextObjectInShape(SHAPE_CUBE, 0.0, lTarget, FALSE,
                                         OBJECT_TYPE_AREA_OF_EFFECT);
    }

    // This should never happen, but there still needs to be a default return value.
    return OBJECT_INVALID;
}


//------------------------------------------------------------------------------
// TK_CreateDetectorOnObject()
//
// Creates and returns an area of effect that will serve to detect any nearby intruders.
//
// oTarget is the creature around which the area will be centered.
// nEvent is the user-defined event number that will be sent to when an intruder
//      is detected.
// nDesiredRadius will be used to select the size of the detector. The size used
//      will be the largest available that is not larger than nDesiredRadius (or
//      the smallest available if none are not larger).
//      Currently, the three available sizes are 2.5, 5, and 10 m radii.
// bOneShot controls whether or not the detector self-destructs. If set to FALSE,
//      the detector will not self-destruct.
// oEvent is the object that will receive the user-defined event. If this is
//      OBJECT_INVALID, then oTarget will receive the event.
//
object TK_CreateDetectorOnObject(object oTarget, int nEvent, int nDesiredRadius=5, int bOneShot=TRUE, object oEvent=OBJECT_INVALID)
{
    // Determine the invisible area of effect to use.
    struct TagAndId EffectDesc = RadiusToEffect(nDesiredRadius);

    // Create an invisible area of effect to detect intruders.
    effect eDetector = SupernaturalEffect(EffectAreaOfEffect(EffectDesc.ID, "tk_detector_ent2"));
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, eDetector, oTarget);

    // Look for the area of effect object we just created.
    location lTarget = GetLocation(oTarget);
    object oDetector = GetFirstObjectInShape(SHAPE_CUBE, 0.0, lTarget, FALSE,
                                             OBJECT_TYPE_AREA_OF_EFFECT);
    while( GetIsObjectValid(oDetector) )
    {
        // Match creator, tag, and not initialized yet.
        if( GetAreaOfEffectCreator(oDetector) == OBJECT_SELF  &&
            GetTag(oDetector) == EffectDesc.Tag  &&
            !GetLocalInt(oDetector, TK_AOE_INITIALIZE_FLAG) )
        {
            // Flag this detector as initialized.
            SetLocalInt(oDetector, TK_AOE_INITIALIZE_FLAG, TRUE);
            // Set the local variables used by the OnEnter script.
            SetLocalInt(oDetector, TK_DETECTOR_ONESHOT, bOneShot);
            SetLocalInt(oDetector, TK_DETECTOR_EVENTNUM, nEvent);
            SetLocalObject(oDetector, TK_DETECTOR_EXECUTER,
                           oEvent != OBJECT_INVALID ? oEvent : oTarget);

            // Return this object.
            return oDetector;
        }

        // Get the next candidate AOE object.
        oDetector = GetNextObjectInShape(SHAPE_CUBE, 0.0, lTarget, FALSE,
                                         OBJECT_TYPE_AREA_OF_EFFECT);
    }

    // This should never happen, but there still needs to be a default return value.
    return OBJECT_INVALID;
}

