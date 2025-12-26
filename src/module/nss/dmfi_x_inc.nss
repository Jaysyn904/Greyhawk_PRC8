// Functions copied from dmfi_x_emote because they are also needed in dmfi_execute
// nad used in dmfi_voice_exe. (I also cleaned some of them up.) --TK

#include "prc_inc_racial"

//Smoking Function by Jason Robinson
// Was very wasteful and redundant. Cleaned up -- TK
location GetLocationAboveAndInFrontOf(object oPC, float fDistance, float fHeight)
{
    object oArea = GetArea(oPC);
    vector vPosition = GetPosition(oPC);
    float fOrientation = GetFacing(oPC);

    vPosition.x += fDistance * cos(fOrientation);
    vPosition.y += fDistance * sin(fOrientation);
    vPosition.z += fHeight;

    return Location(oArea, vPosition, fOrientation);
}

//Smoking Function by Jason Robinson
// (But now run by the smoker, instead of the smoker being a parameter -- TK)
void SmokePipe()
{
    object oSelf = OBJECT_SELF;

    // Set height based on race and gender
    float fHeight = 1.7;
    float fDistance = 0.1;
    if ( GetGender(oSelf) == GENDER_MALE )
    {
        switch ( MyPRCGetRacialType(oSelf) )
        {
            case RACIAL_TYPE_HUMAN:
            case RACIAL_TYPE_HALFELF:   fHeight = 1.7;  fDistance = 0.12; break;
            case RACIAL_TYPE_ELF:       fHeight = 1.55; fDistance = 0.08; break;
            case RACIAL_TYPE_GNOME:
            case RACIAL_TYPE_HALFLING:  fHeight = 1.15; fDistance = 0.12; break;
            case RACIAL_TYPE_DWARF:     fHeight = 1.2;  fDistance = 0.12; break;
            case RACIAL_TYPE_HALFORC:   fHeight = 1.9;  fDistance = 0.2;  break;
        }
    }
    else
    {
        // FEMALES
        switch ( MyPRCGetRacialType(oSelf) )
        {
            case RACIAL_TYPE_HUMAN:
            case RACIAL_TYPE_HALFELF:   fHeight = 1.6;  fDistance = 0.12;  break;
            case RACIAL_TYPE_ELF:       fHeight = 1.45; fDistance = 0.12;  break;
            case RACIAL_TYPE_GNOME:
            case RACIAL_TYPE_HALFLING:  fHeight = 1.1;  fDistance = 0.075; break;
            case RACIAL_TYPE_DWARF:     fHeight = 1.2;  fDistance = 0.1;   break;
            case RACIAL_TYPE_HALFORC:   fHeight = 1.8;  fDistance = 0.13;  break;
        }
    }

    // emotes
    switch (d3())
    {
        case 1: ActionSpeakString("*puffs on a pipe*"); break;
        case 2: ActionSpeakString("*inhales from a pipe*"); break;
        case 3: ActionSpeakString("*pulls a mouthful of smoke from a pipe*"); break;
    }

    // glow red
    ActionDoCommand(ApplyEffectToObject(DURATION_TYPE_TEMPORARY, EffectVisualEffect(VFX_DUR_LIGHT_RED_5), oSelf, 0.15));
    // wait a moment
    ActionWait(3.0);
    // puff of smoke above and in front of head
    ActionDoCommand(ApplyEffectAtLocation(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_FNF_SMOKE_PUFF),
                    GetLocationAboveAndInFrontOf(oSelf, fDistance, fHeight)));
    // if female, turn head to left
    if ( GetGender(oSelf) == GENDER_FEMALE  &&  GetRacialType(oSelf) != RACIAL_TYPE_DWARF )
        ActionPlayAnimation(ANIMATION_FIREFORGET_HEAD_TURN_LEFT, 1.0, 5.0);
}

// Assign this to the dancer.
void EmoteDance()
{
    object oRightHand = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND);
    object oLeftHand =  GetItemInSlot(INVENTORY_SLOT_LEFTHAND);

    ActionUnequipItem(oLeftHand);
    ActionUnequipItem(oRightHand);

    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY2, 1.0);

    ActionDoCommand(PlayVoiceChat(VOICE_CHAT_LAUGH));

    ActionPlayAnimation(ANIMATION_LOOPING_TALK_LAUGHING, 2.0, 2.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1, 1.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY3, 2.0);
    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 3.0, 1.0);
    ActionPlayAnimation(ANIMATION_LOOPING_TALK_FORCEFUL, 1.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY2, 1.0);

    ActionDoCommand(PlayVoiceChat(VOICE_CHAT_LAUGH));

    ActionPlayAnimation(ANIMATION_LOOPING_TALK_LAUGHING, 2.0, 2.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1, 1.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY3, 2.0);

    ActionDoCommand(PlayVoiceChat(VOICE_CHAT_LAUGH));

    ActionPlayAnimation(ANIMATION_LOOPING_GET_MID, 3.0, 1.0);
    ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY2, 1.0);

    ActionDoCommand(ActionEquipItem(oRightHand, INVENTORY_SLOT_RIGHTHAND));
    ActionDoCommand(ActionEquipItem(oLeftHand, INVENTORY_SLOT_LEFTHAND));
}


// Like GetNearestObjectByTag(), but adds a check that the object has no sitting
// creature.
object GetNearestNoSitterObjectByTag(string sTag, object oTarget=OBJECT_SELF);
object GetNearestNoSitterObjectByTag(string sTag, object oTarget=OBJECT_SELF)
{
    int nth = 1;
    object oChair = GetNearestObjectByTag(sTag, oTarget, 1);
    while ( oChair != OBJECT_INVALID  &&  GetSittingCreature(oChair) != OBJECT_INVALID )
        oChair = GetNearestObjectByTag(sTag, oTarget, ++nth);

    return oChair;
}


// Assign this to the one who is to sit.
void SitInNearestChair()
{
    // Get the closest chair.
    object oSit = GetNearestNoSitterObjectByTag("Chair");
    float fDistance = GetDistanceToObject(oSit);

    // Is a couch closer?
    object oOtherSit = GetNearestNoSitterObjectByTag("Couch");
    float fOtherDistance = GetDistanceToObject(oOtherSit);
    if ( oSit == OBJECT_INVALID  ||
         (fOtherDistance >= 0.0  &&  fOtherDistance < fDistance) )
    {
        oSit = oOtherSit;
        fDistance = fOtherDistance;
    }

    // Is a bench pew closer?
    oOtherSit = GetNearestNoSitterObjectByTag("BenchPew");
    fOtherDistance = GetDistanceToObject(oOtherSit);
    if ( oSit == OBJECT_INVALID  ||
         (fOtherDistance >= 0.0  &&  fOtherDistance < fDistance) )
    {
        oSit = oOtherSit;
        fDistance = fOtherDistance;
    }

    if ( oSit != OBJECT_INVALID  &&  fDistance < 12.0 )
    {
        ActionMoveToObject(oSit, FALSE, 2.0); // Presumably this will be fixed in a patch so that characters will not run to the chair.

        // Added to resolve clipping issues when seated.
        ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_LEFTHAND));
        ActionUnequipItem(GetItemInSlot(INVENTORY_SLOT_RIGHTHAND));

        ActionSit(oSit);
    }
    else
        SendMessageToPC(OBJECT_SELF, "There are no empty chairs nearby.");
}

