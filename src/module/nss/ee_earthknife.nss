// Tag-based script for the bronze knife in the ToEE Earthie room.


#include "x2_inc_switches"
#include "nw_i0_spells"
#include "ee_earth_inc"
#include "tk_utils"
#include "colors_inc"


// Local variable names.
const string LV_ATTEMPTS = "EE_EARTH_AttemptsToKnife";
const string LV_BLOOD    = "EE_EARTH_BloodType";
const string LV_VALID    = "EE_EARTH_ChainedToPillar";


// Delayed command to implement the major consequences of using the knife, after
// the initial results have been done.
void DoBleed(object oTarget);
// Assigned command to implement the actual use of the knife, once the target has
// been validated.
void DoCut(object oTarget);
// Shifts oSubject's alignment towards evil.
// nShift is the amount of shift for a good character; half this for neutral; quartered for evil.
// fPartyShare is the fraction of nShift that is propagated to oSubject's party members.
// fDifferentArea is the fration of fPartyShare that is used if the party member is in a
//  different area (so probably unaware of what is going on).
//
// Shifts of less than 1.0 will be ignored. (In particular, setting fPartyShare to 0.0 will
//  prevent propagation ot the party.)
void GradedEvilShift(object oSubject, int nShift, float fPartyShare=0.20, float fDifferentArea=0.0);
// Shifts oSubject's alignment towards chaos. "I"ndividual function -- no party members affected.
// nShift is the amount of shift for a lawful character; half this for neutral; quartered for chaotic.
//
//  (Party propagation is skipped for simplicity and because I don't need it here.)
void GradedChaosShiftI(object oSubject, int nShift);


// Quick utility:

// Returns TRUE if oFaction's faction consists on only one creature (presumably oFaction).
int IsFactionSolo(object oFaction);
int IsFactionSolo(object oFaction)
{
    // Search NPCs.
    object oMember = GetFirstFactionMember(oFaction, FALSE);    // This might skip PCs; not sure.
    if ( oMember != oFaction  ||  OBJECT_INVALID != GetNextFactionMember(oFaction, FALSE) )
        // Found another member of the faction.
        return FALSE;

    // Search PCs.
    oMember = GetFirstFactionMember(oFaction, TRUE);
    if ( oMember != oFaction  ||  OBJECT_INVALID != GetNextFactionMember(oFaction, TRUE) )
        // Found another member of the faction.
        return FALSE;

    // No one else in the faction.
    return TRUE;
}


// Quick command grouper:


// oCompanion submits its letter of resignation then leaves.
void CompanionQuits(object oCompanion, object oMaster);
void CompanionQuits(object oCompanion, object oMaster)
{
    // Only proceed if the companion is still alive.
    if ( GetIsDead(oCompanion) )
        return;

    // oCompanion quits.
    FloatingTextStringOnCreature(
        GetName(oCompanion) + " seems to have objections to the current working arrangement.", oMaster, FALSE);
    // oCompanion leaves.
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_UNSUMMON), oCompanion);
    DestroyObject(oCompanion, 1.0);
}


// -----------------------------------------------------------------------------
// Main function
// -----------------------------------------------------------------------------


void main()
{
    int nEvent = GetUserDefinedItemEventNumber();

    // Spells might continue to their spell scripts. All other events are
    // completely handled by this script.
    if ( nEvent != X2_ITEM_EVENT_SPELLCAST_AT )
        SetExecutedScriptReturnValue();

    // We are only interested in activation.
    if ( nEvent != X2_ITEM_EVENT_ACTIVATE )
        return;

    // Define the parameters.
    object oItem = GetItemActivated();
    object oTarget = GetItemActivatedTarget();
    location lTarget = GetItemActivatedTargetLocation();
    object oActivator = GetItemActivator();

    // -------------------------------------------------------------------------
    // Remember:
    // OBJECT_SELF will refer to the module.
    // The item activated is oItem, the activator is oActivator, the target
    // object is oTarget, and the taget location is lTarget.
    // If oTarget is not OBJECT_INVALID, then lTarget is oTarget's location.
    // If oTarget is OBJECT_INVALID, then the player clicked on the ground.

    // We require a creature target.
    if ( GetObjectType(oTarget) != OBJECT_TYPE_CREATURE )
    {
        FloatingTextStrRefOnCreature(83384, oActivator, FALSE); // "* Failure - Invalid Target *"
        return;
    }

    // -------------------------------------------------------------------------
    // DMs get special functionality.
    if ( GetIsDM(oActivator) )
    {
        // When used by a DM, the target is "bound" to the manacles on the pillar.
        // I'll leave it up to the DM to position the target appropriately, and
        // just immobilize the target and mark it as a valid target.

        // Well, more precisely, this will toggle the bound state.
        if ( GetLocalInt(oTarget, LV_VALID) )
        {
            // Free the target.
            RemoveSpecificEffect(EFFECT_TYPE_CUTSCENE_PARALYZE, oTarget);
            DeleteLocalInt(oTarget, LV_VALID);
            FloatingTextStringOnCreature("You have been freed from the manacles.", oTarget, FALSE);
            FloatingTextStringOnCreature(ColorTokenGreen() + GetName(oTarget) +
                "has been freed from the manacles." + ColorTokenEnd(), oActivator, FALSE);
        }
        else
        {
            // Bind the target. Cannot be freed excpet by DM intervention (via this script).
            FloatingTextStringOnCreature("You have been chained to the pillar.", oTarget, FALSE);
            SetLocalInt(oTarget, LV_VALID, TRUE);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, SupernaturalEffect(EffectCutsceneParalyze()), oTarget);
            FloatingTextStringOnCreature(ColorTokenRed() + GetName(oTarget) +
                "has been chained to the pillar." + ColorTokenEnd(), oActivator, FALSE);
        }
    }

    // -------------------------------------------------------------------------
    else // Normal player
    {
        // Prevent misuse.
        // Used outside ToEE areas OR
        // an increasing chance if used by a level 13+ character OR
        // a 50% chance if the earthies are already bypassed.
        if ( "EE_" != GetStringUpperCase(GetStringLeft(GetTag(GetArea(oActivator)), 3))  ||
             12 + d8() <= GetHitDice(oActivator)                                         || // 12.5% chance for a level 13 PC; 100% for a level 20.
             ( Random(2) == 0  &&  !GetEarthSentriesWary(oActivator) ) )
        {
            // Destroy the knife.
            FloatingTextStringOnCreature("The " + GetName(oItem) + " snaps in two from overuse.", oActivator, FALSE);
            AssignCommand(oActivator, PlaySound("as_na_twigsnap2"));
            DestroyObject(oItem);
        }

        // Being chained to the pillar makes one an easy target.
        else if ( GetLocalInt(oTarget, LV_VALID) )
        {
            AssignCommand(oActivator, DoCut(oTarget));
            GradedEvilShift(oActivator, 5, 0.60);
        }

        // Oneself is an easy target.
        else if ( oTarget == oActivator )
        {
            // I thought about a "test of will" here, but did not know what would
            // be appropriate. I'll just leave it to the roleplayers.
            AssignCommand(oActivator, DoCut(oTarget));
            // Non-characteristic for evil, if there is another option.
            if ( GetAlignmentGoodEvil(oActivator) == ALIGNMENT_EVIL  &&
                 !IsFactionSolo(oActivator) )
                AdjustAlignment(oActivator, ALIGNMENT_GOOD, 3, FALSE);
        }

        // PCs might be willing targets.
        else if ( GetIsPC(oTarget) )
        {
            // PCs are assumed to be willing targets if in the same party.
            // This is not a perfect assumption, but it might be the best possible
            // given the inability for the game to follow the plots/chat of players.
            FloatingTextStringOnCreature(GetName(oActivator) + " comes after you with a knife.", oTarget, FALSE);
            if ( GetFactionEqual(oTarget, oActivator) )
            {
                // Inform unwilling targets about how they should react.
                FloatingTextStringOnCreature("You will be assumed complicit while you are in the same party.", oTarget, FALSE);
                AssignCommand(oActivator, DoCut(oTarget));
            }
            else
            {
                // Automatic evasion.
                DelayCommand(1.0, FloatingTextStringOnCreature("You dodge it.", oTarget, FALSE));
                FloatingTextStringOnCreature(GetName(oTarget) + " dodges your attempt.", oActivator, FALSE);
            }
            // Now that's just cruel.
            GradedEvilShift(oActivator, 2);
        }

        // -----------------------------------------------------------------
        // Non-associate NPCs are never willing.
        else if ( GetMaster(oTarget) == OBJECT_INVALID )
        {
            // To prevent unforseen complications, the target will ignore this.
            // (The most likely target at this point is an earth elemental.)
            FloatingTextStringOnCreature(GetName(oTarget) + " resists your attempt.", oActivator, FALSE);
            // No alignment shift. Tough to read motivation here. Could be turning
            // on either perceived friend or perceived foe.
        }

        // Associates are never willing, but could be compelled.
        else
        {
            object oMaster = GetMaster(oTarget);

            // For the sake of fairness, you can only succeed against your own associates.
            if ( oMaster != oActivator )
                switch ( GetAssociateType(oTarget) )
                {
                    case ASSOCIATE_TYPE_FAMILIAR:
                            // Feedback.
                            FloatingTextStringOnCreature(
                                ColorToken(143, 127, 255) + GetName(oTarget) + ": " + ColorTokenEnd() +
                                ColorTokenTell() + "[Telepathy] " +
                                (GetGender(oMaster) == GENDER_FEMALE ? "Mistress! " : "Master! ") +
                                GetName(oActivator) + " is trying to kill meeeee!" + ColorTokenEnd(), oMaster, FALSE);
                            FloatingTextStringOnCreature(GetName(oTarget) + " avoids your attempt.", oActivator, FALSE);
                            // Target flees to safety.
                            AssignCommand(oTarget, ActionMoveAwayFromObject(oActivator, TRUE, 10.0));
                            AssignCommand(oTarget, ActionMoveToObject(oMaster, TRUE, 1.0));
                            break;

                    case ASSOCIATE_TYPE_ANIMALCOMPANION:
                            // Feedback.
                            FloatingTextStringOnCreature("You sense that your animal companion is troubled.", oMaster, FALSE);
                            FloatingTextStringOnCreature(GetName(oTarget) + " avoids your attempt.", oActivator, FALSE);
                            // Target flees to safety.
                            AssignCommand(oTarget, ActionMoveAwayFromObject(oActivator, TRUE, 10.0));
                            AssignCommand(oTarget, ActionMoveToObject(oMaster, TRUE, 1.0));
                            break;

                    // All others (dominated, henchman, summoned) react like non-associates.
                    default:
                            FloatingTextStringOnCreature(GetName(oTarget) + " resists your attempt.", oActivator, FALSE);
                }

            // ---------------------------------------------------------
            else // Your own associate
            {
                // Track the number of attempts.
                int nAttempts = GetLocalInt(oTarget, LV_ATTEMPTS);
                SetLocalInt(oTarget, LV_ATTEMPTS, nAttempts+1);

                switch ( GetAssociateType(oTarget) )
                {
                    case ASSOCIATE_TYPE_FAMILIAR:
                            if ( nAttempts == 0 )
                            {
                                // First attempt: the familiar resists.
                                FloatingTextStringOnCreature(
                                    ColorToken(143, 127, 255) + GetName(oTarget) + ": " + ColorTokenEnd() +
                                    ColorTokenTell() + "[Telepathy] " +
                                    (GetGender(oMaster) == GENDER_FEMALE ? "Mistress! " : "Master! ") +
                                    "What are you doing?!?" + ColorTokenEnd(), oMaster, FALSE);
                                AssignCommand(oTarget, ActionMoveAwayFromObject(oActivator, TRUE, 10.0));
                                // Masters are not supposed to abuse their subjects.
                                GradedChaosShiftI(oActivator, 2);
                            }
                            else
                            {
                                // Subsequent attempts: the familiar acquiesces.
                                FloatingTextStringOnCreature("You coerce obedience from your familiar.", oMaster, FALSE);
                                DelayCommand(1.0, AssignCommand(oActivator, DoCut(oTarget)));
                                // That was bad...
                                if ( nAttempts == 1 )
                                    GradedEvilShift(oActivator, 3);
                            }
                            break;

                    case ASSOCIATE_TYPE_ANIMALCOMPANION:
                            if ( nAttempts == 0 )
                            {
                                // First attempt: the companion resists.
                                FloatingTextStringOnCreature("Your companion shies away.", oMaster, FALSE);
                                AssignCommand(oTarget, ActionMoveAwayFromObject(oActivator, FALSE, 5.0));
                                // Masters are not supposed to abuse their subjects.
                                GradedChaosShiftI(oActivator, 2);
                            }
                            else
                            {
                                // Second attempt: the companion acquiesces, but...
                                FloatingTextStringOnCreature("You coax your companion to allow you to proceed.", oMaster, FALSE);
                                DelayCommand(1.0, AssignCommand(oActivator, DoCut(oTarget)));
                                GradedEvilShift(oActivator, 3);
                                // ...the companion will not stick around for this treatment.
                                DelayCommand(5.0, CompanionQuits(oTarget, oMaster));
                            }
                            break;

                    case ASSOCIATE_TYPE_DOMINATED:
                            AssignCommand(oActivator, DoCut(oTarget));
                            // That was cruel.
                            GradedEvilShift(oActivator, 5);
                            break;

                    // All others (henchman, summoned) are appalled at this attempt.
                    default:
                            AssignCommand(oTarget, ActionMoveAwayFromObject(oActivator, TRUE, 10.0));
                            FloatingTextStringOnCreature(GetName(oTarget) + " avoids your attempt.", oActivator, FALSE);
                            // Masters are not supposed to abuse their subjects.
                            GradedChaosShiftI(oActivator, 1);
                }//switch
            }//else (own associate)
        }//else (associate)
    }//else (not a DM)
}//main()


// -----------------------------------------------------------------------------
// Major sub-functions
// -----------------------------------------------------------------------------


// Adjusts oEwer to make it full of fluid and tossable.
// sBlood identifies the type of blood.
void FillEwer(object oEwer, string sBlood);
void FillEwer(object oEwer, string sBlood)
{
    // Record the blood code.
    SetLocalString(oEwer, LV_BLOOD, sBlood);

    // Expand the blood code to a word + space.
         if ( sBlood == "R" ) sBlood = "red ";
    else if ( sBlood == "G" ) sBlood = "green ";
    else if ( sBlood == "Y" ) sBlood = "yellow ";
    else                      sBlood = "";

    // Update name and description.
    SetName(oEwer, "Filled ewer");
    SetDescription(oEwer, "This is an ewer filled with a " + sBlood + "fluid.");

    // Create a unique power.
    AddItemProperty(DURATION_TYPE_PERMANENT,
        ItemPropertyCastSpell(IP_CONST_CASTSPELL_UNIQUE_POWER,
                              IP_CONST_CASTSPELL_NUMUSES_UNLIMITED_USE), oEwer);
}


// Delayed command to implement the major consequences of using the knife, after
// the initial results have been done.
void DoBleed(object oTarget)
{
    // Need to check the parameter since this is on a delay.
    if ( !GetIsObjectValid(oTarget) )
        return;
    if ( GetIsDead(oTarget) )
    {
        // Dead targets are of no use.
        SendMessageToPC(OBJECT_SELF, GetName(oTarget) + " is overcome by the procedure.");
        return;
    }


    object oWounder = OBJECT_SELF;
    object oEwer = GetItemPossessedBy(oWounder, "EE_EarthEwer");
    // Blood types:
    // "R" == desired;
    // "G" == bugs/aberrations, yuck; "Y" == decayed, ick;
    // "W" == bone/undead, ugh;       "N" == none
    // There is some inconsistency, but going for red blood seems good enough.
    string sBlood = GetStringUpperCase(Get2DAString("appearance", "BLOODCOLR", GetAppearanceType(oTarget)));


    // First line of feedback.
    if ( sBlood == "R" )
    {
        FloatingTextStringOnCreature("Ruby red blood pours from " + GetName(oTarget) + ".", oWounder, TRUE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_RED), oTarget);
    }
    else if ( sBlood == "G" )
    {
        FloatingTextStringOnCreature("Gross green hemolymph pours from " + GetName(oTarget) + ".", oWounder, TRUE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_GREEN), oTarget);
    }
    else if ( sBlood == "Y" )
    {
        FloatingTextStringOnCreature("Fetid yellow bile pours from " + GetName(oTarget) + ".", oWounder, TRUE);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_LRG_YELLOW), oTarget);
    }
    else
    {
        // No bleeding possible.
        FloatingTextStringOnCreature("Something seems to have gone not as planned.", oWounder, FALSE);
        return;
    }


    // Calculate the bleeding damage.
    int nDamage = 2 * GetHitDice(oTarget);
    if ( OBJECT_INVALID != GetMaster(oTarget) )
        // Associates have an alternative minimum damage -- attribute it to a
        // poor state of mind because their master just turned on them? Meh, my
        // thinking is that this is supposed to cost the PCs something, so they
        // should not be able to defray the entire cost to a single "expendable".
        if ( 2*nDamage < GetMaxHitPoints(oTarget) )
            nDamage = (GetMaxHitPoints(oTarget)+1) / 2; // Rounded up.
    // Apply the bleeding damage. (It is OK for the procedure if this kills the target.)
    AlwaysDamage(oTarget, nDamage);

    // Try to collect the blood.
    if ( oEwer != OBJECT_INVALID  &&  GetLocalString(oEwer, LV_BLOOD) == ""  &&
         GetCurrentHitPoints(oWounder) + d10() > 0 )  // Allowing a chance to catch the blood from oneself as one falls from blood loss.
        FillEwer(oEwer, sBlood);
    else
    {
        // Feedback as the blood falls to the ground.
        if ( sBlood == "R"  &&  GetTag(GetArea(oTarget)) == EARTH_AREA_TAG )
            // Special hint about red blood and earthies.
            DelayCommand(1.0, FloatingTextStringOnCreature("It flows to the ground where it is sucked up by the dry earth.", oWounder, TRUE));
        else
            // Generic feedback. No, I am not creating a placeable to back the descriptive text.
            DelayCommand(1.0, FloatingTextStringOnCreature("It flows to the ground, forming a large puddle.", oWounder, TRUE));
    }
}


// Assigned command to implement the actual use of the knife, once the target has
// been validated.
void DoCut(object oTarget)
{
    FloatingTextStringOnCreature("You meticulously and horribly slice " + GetName(oTarget) + ".", OBJECT_SELF, FALSE);

    // Apply initial damage and see if any goes through.
    int nPreHP = GetCurrentHitPoints(oTarget);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(4, DAMAGE_TYPE_SLASHING), oTarget);
    int nPostHP = GetCurrentHitPoints(oTarget);

    if ( nPreHP == nPostHP )
        SendMessageToPC(OBJECT_SELF, GetName(oTarget) + " resists the procedure.");
    else
    {
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_COM_BLOOD_CRT_RED), oTarget);

        if ( nPostHP < 1 )
            // The subject needed to survive the initial wound in order to bleed for us.
            SendMessageToPC(OBJECT_SELF, GetName(oTarget) + " is overcome by the procedure.");
        else
            // Success! Proceed with the bleeding after a slight delay.
            DelayCommand(1.0, DoBleed(oTarget));
    }
}

// -----------------------------------------------------------------------------
// Alignment fun functions
// -----------------------------------------------------------------------------


// Shifts oSubject's alignment towards evil.
// nShift is the amount of shift for a good character; half this for neutral; quartered for evil.
// fPartyShare is the fraction of nShift that is propagated to oSubject's party members.
// fDifferentArea is the fration of fPartyShare that is used if the party member is in a
//  different area (so probably unaware of what is going on).
//
// Shifts of less than 1.0 will be ignored. (In particular, setting fPartyShare to 0.0 will
//  prevent propagation ot the party.)
// NOTE: This is not optimized for non-propagation, but then again alignment shifts
//       should not be so common as to make this an issue.
void GradedEvilShift(object oSubject, int nShift, float fPartyShare=0.20, float fDifferentArea=0.0)
{
    float fShift = IntToFloat(nShift);
    float fPCShift;                     // The calculated shift for each PC.
    string sPartyMessage = GetName(oSubject) + "'s actions have shifted your alignment toward evil.";


    // Loop through the affected PCs.
    object oPC = GetFirstFactionMember(oSubject);
    while ( oPC != OBJECT_INVALID )
    {
        // Scale the shift based on alignment.
        switch ( GetAlignmentGoodEvil(oPC) )
        {
            case ALIGNMENT_GOOD:    fPCShift = fShift;        break;
            case ALIGNMENT_NEUTRAL: fPCShift = fShift / 2.0;  break;
            case ALIGNMENT_EVIL:    fPCShift = fShift / 4.0;  break;
            // Just in case:
            default: fPCShift = 0.0;
        }
        // Scale the shift for party members.
        if ( oPC != oSubject )
            fPCShift *= fPartyShare *
                        (GetArea(oPC) == GetArea(oSubject) ? 1.0 : fDifferentArea);
        // Adjust the alignment.
        if ( fPCShift >= 1.0 )
        {
            if ( oPC != oSubject )
                SendMessageToPC(oPC, sPartyMessage);
            AdjustAlignment(oPC, ALIGNMENT_EVIL, FloatToInt(fPCShift), FALSE);
        }

        // Update the loop.
        oPC = GetNextFactionMember(oSubject);
    }
}


// Shifts oSubject's alignment towards chaos. "I"ndividual function -- no party members affected.
// nShift is the amount of shift for a lawful character; half this for neutral; quartered for chaotic.
//
//  (Party propagation is skipped for simplicity and because I don't need it here.)
void GradedChaosShiftI(object oSubject, int nShift)
{
    // Scale the shift based on alignment.
    switch ( GetAlignmentLawChaos(oSubject) )
    {
        case ALIGNMENT_NEUTRAL: nShift /= 2;  break;
        case ALIGNMENT_CHAOTIC: nShift /= 4;  break;
    }

    // Adjust the alignment.
    if ( nShift >= 1 )
        AdjustAlignment(oSubject, ALIGNMENT_CHAOTIC, nShift, FALSE);
}

