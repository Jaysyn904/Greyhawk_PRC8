// -----------------------------------------------------------------------------
// ee_zugg_inc
//
// Routines for the final sequence of ToEE (after killing Zuggtmmoy).
// -----------------------------------------------------------------------------


#include "tk_utils"


// Flags to prevent double-firings.
const string LV_END_SEQUENCE = "EE_ENDING_DONE";
const string LV_TRANSFORM_DONE = "I_AM_TRANSFORMING";

// Communication for a user-defined event.
const int EVENT_DEATHORB_THREATENED = 2000;
const string LV_DEATHORB_STAGE  = "EE_Zuggtmoy_orb_threat";
const string LV_DEATHORB_CASTER = "EE_Zuggtmoy_orb_caster";

// The Fungi Queen
// (Might as well make it a constant so the compiler can catch a typo when it is used.)
const string TAG_ZUGGTMOY = "EE_Zuggtmoy";
// Her isolated rooms.
const string TAG_ZUGGTMOY_ROOMS = "EE_ZUGGTMOY_FINAL_REGION";
// The encoutner that spawns her.
const string TAG_ZUGGTMOY_ENCOUNTER = "Zuggtmoy";


// Initiates the final scene triggered by Zugg's death or the destruction of
// the Death Orb.
// oKiller is the PC responsible for triggering this.
void EscapeFromToEE(object oKiller, object oZuggtmoy);


// -----------------------------------------------------------------------------


// Waits for oPC to actually be in the given area before applying the given
// effect (re-killing oPC). The effect is assumed instantaneous.
void ApplyEffectAfterJump(effect eApply, object oJumper, object oTargetArea)
{
    if ( GetArea(oJumper) != oTargetArea )
        // Try again in a second.
        DelayCommand(1.0, ApplyEffectAfterJump(eApply, oJumper, oTargetArea));
    else
        ApplyEffectToObject(DURATION_TYPE_INSTANT, eApply, oJumper);
}


// Handles a single PC being jumped out of ToEE.
// Assign this to the PC being jumped.
void JumpToHommlet(object oTarget)
{
    object oSelf = OBJECT_SELF;

    // Prevent double-firings (which generally will happen).
    if ( GetLocalInt(oSelf, LV_END_SEQUENCE) )
        return;
    SetLocalInt(oSelf, LV_END_SEQUENCE, TRUE);
    DelayCommand(18.0, DeleteLocalInt(oSelf, LV_END_SEQUENCE));

    // Freeze in panic, then jump out.
    FloatingTextStringOnCreature("The temple is collapsing around you!", oSelf, FALSE);
    DelayCommand(4.0, FloatingTextStringOnCreature("You are about to be crushed!", oSelf, FALSE));
    ClearAllActions();                          // This Clear() represents the PCs being shocked by the initial collapse.
    DelayCommand(3.5, ClearAllActions());       // This Clear() keeps the PCs in "shock".
    DelayCommand(7.0, AlwaysJump(oTarget));     // The Clear() that ensures jumping is in this function call.

    // Shake the screen.
    effect eShake = EffectVisualEffect(VFX_FNF_SCREEN_SHAKE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, eShake, oSelf);
    DelayCommand(2.5, ApplyEffectToObject(DURATION_TYPE_INSTANT, eShake, oSelf));
    DelayCommand(5.0, ApplyEffectToObject(DURATION_TYPE_INSTANT, eShake, oSelf));
    // Sound effects -- it's a cave-in!
    AssignCommand(oSelf, PlaySound("as_an_rockfalg1"));
    AssignCommand(oSelf, DelayCommand(2.1 + Random(9)/20.0, PlaySound("as_an_rockfalg2")));
    AssignCommand(oSelf, DelayCommand(4.2 + Random(9)/20.0, PlaySound("as_an_rockfalg2")));
}


// Handles the quick end-scene for ToEE victory.
// To be run by the area being jumped to (the temple).
void RunToEEEpilogue(object oPC)
{
    // Delay until the PC is actually in the area.
    if ( GetArea(oPC) != OBJECT_SELF )
    {
        DelayCommand(1.25, RunToEEEpilogue(oPC));
        return;
    }

    // The actors
    object oCalmert = GetNearestObjectByTag("GH_VelunaCleric", oPC);
    object oTerjan  = GetNearestObjectByTag("GT_Bigby", oPC);
    // The hero(s)
    string sPC = GetName(oPC);
    // Is this a party?
    GetFirstFactionMember(oPC);
    if ( GetNextFactionMember(oPC) != OBJECT_INVALID )
        sPC += " and company";

    // A short acknowledgement of the PCs:

    // The lines spoken.
    DelayCommand( 8.0, AssignCommand(oTerjan,  SpeakString("Relax, Arch Cleric. It is only " + sPC + ". I got them.  But not a moment too soon!")));
    DelayCommand(15.0, AssignCommand(oCalmert, SpeakString("Sorry, " + GetName(oTerjan) + ", this stuff still makes me jumpy.")));
    DelayCommand(21.0, AssignCommand(oCalmert, SpeakString("Terjon, send word to Hommlet and Verbobonc.  The threat is over.")));

    // The animations to go with the lines.
    float fCalmertFacing = GetFacing(oCalmert);
    AssignCommand(oCalmert, ClearAllActions());
    AssignCommand(oCalmert, SetFacingPoint(GetPosition(oPC)));
    AssignCommand(oCalmert, PlayAnimation(ANIMATION_LOOPING_CONJURE2, 0.9, 13.0));

    DelayCommand( 7.0, AssignCommand(oTerjan, SetFacingPoint(GetPosition(oCalmert))));

    DelayCommand(14.0, AssignCommand(oCalmert, SetFacingPoint(GetPosition(oTerjan))));
    DelayCommand(14.5, AssignCommand(oCalmert, PlayAnimation(ANIMATION_FIREFORGET_BOW)));

    DelayCommand(18.0, AssignCommand(oCalmert, SetFacing(fCalmertFacing)));
    DelayCommand(20.0, AssignCommand(oCalmert, PlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD)));

    // If/when more dialog is written, uncomment the following lines to have
    // Terjan start a conversation with the PC after the above exchange.
    DelayCommand(24.5, AssignCommand(oCalmert, ClearAllActions(TRUE)));
    DelayCommand(25.0, AssignCommand(oCalmert, ActionStartConversation(oPC)));
    // Presumably, something needs to be set to signify a conversation other than
    // the standard one. Probably something like the following line (commented out for now).
    SetLocalObject(oTerjan, "QUEST_FINISHER", oPC);
}


// -----------------------------------------------------------------------------


// Initiates the final scene triggered by Zugg's death or the destruction of
// the Death Orb.
// oKiller is the PC responsible for triggering this.
void EscapeFromToEE(object oKiller, object oZuggtmoy)
{
    object oArea       = GetArea(oKiller);
    object oZuggsRooms = GetObjectByTag(TAG_ZUGGTMOY_ROOMS);

    // The target of the jump. Slightly offset from the standard respawn point,
    // just for some fun variety.
    object oTarget = GetWaypointByTag("ToEE_HeroReturn_WP");
    //oTarget = GetNearestObjectByTag("NWN2Altar3", oTarget);
    // In case someone retags the altar without realizing this script uses it:
    if ( oTarget == OBJECT_INVALID )
        oTarget = GetWaypointByTag("ToEE_HeroReturn_WP");


    // --------------------
    // Loop though all PCs, seeing who should jump.
    // (All PCs so no one gets stuck in Zugg's rooms.)
    object oPC = GetFirstPC();
    while ( oPC != OBJECT_INVALID )
    {
        // This is where we decide who gets teleported. The criteria are:
        //  1) oKiller
        //  2) in oKiller's party and within 40 meters (long range) of oKiller or oZuggtmoy (don't split the party)
        //  3) in an elemental node (and is in oKiller's party) because those lead to Zugg's unescapable rooms
        //  4) in Zugg's unescapable rooms (regardless of party status)
        // (Implemented as an if-else-if instead of a single "if" for readability.)
        // (Implemented in a different order to simplify oddball cases.)
        if ( oPC == oKiller)
            AssignCommand(oPC, JumpToHommlet(oTarget));
        else if ( GetIsInSubArea(oPC, oZuggsRooms) )
            AssignCommand(oPC, JumpToHommlet(oTarget));
        else if ( GetFactionEqual(oPC, oKiller) )
        {
            string sAreaTag = GetTag(GetArea(oPC));
            float fKDistance = GetDistanceBetween(oPC, oKiller);
            float fZDistance = GetDistanceBetween(oPC, oZuggtmoy);

            if ( 0.0 < fKDistance  &&  fKDistance <= 40.0 )
                AssignCommand(oPC, JumpToHommlet(oTarget));
            else if ( 0.0 < fZDistance  &&  fZDistance <= 40.0 )
                AssignCommand(oPC, JumpToHommlet(oTarget));
            // The elemental nodes:
            // (These are only checked for party members because another party
            // might just be collecting elemental stones today.)
            else if ( sAreaTag == "EE_AirNode"    ||
                      sAreaTag == "EE_EarthNode"  ||
                      sAreaTag == "EE_FireNode"   ||
                      sAreaTag == "EE_WaterNode" )
                AssignCommand(oPC, JumpToHommlet(oTarget));
        }

        // Update the loop.
        oPC = GetNextPC();
    }

    // --------------------
    // Start an epilogue
    AssignCommand(GetArea(oTarget), RunToEEEpilogue(oKiller));
}
