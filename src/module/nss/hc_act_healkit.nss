//  ----------------------------------------------------------------------------
//  hc_act_healkit
//  ----------------------------------------------------------------------------
/*
    Hardcore Heal Kits & Heal Ability

    OnActivate event script for HCR heal kits and heal ability
    Each use can stabilize a dying PC or cure a disease or cure poison,
    but only one of these can be attempted.
*/
//  ----------------------------------------------------------------------------
/*
    The Krit messed with this a little to make it more player-friendly.

    HCR 3.02
    - rewritten for HCR 3.02

    Credits:
    - Archaegeo
*/
//  ----------------------------------------------------------------------------
#include "hc_inc"
#include "hc_inc_timecheck"
#include "hc_text_bleed"
#include "hc_text_activate"


//  ----------------------------------------------------------------------------
//  CONSTANTS
//  ----------------------------------------------------------------------------

// DC to stop healing
const int HC_HEAL_DC = 15;

// name of the attribute holding the time of the player's last recovery check
const string HC_VAR_BLEED_RECOVERY_CHECK    = "LastRecCheck";

// The amount of time (in seconds) it takes to administer aid.
const float HC_AID_TIME = 3.0;

// An invalid animation constant used to flag that no animation has been set yet.
const int ANIMATION_INVALID = -1;


//  ----------------------------------------------------------------------------
//  PROTOTYPES
//  ----------------------------------------------------------------------------

// Simulates another use of oItem. (For calling after a delay of some sort.)
void Retry(object oItem, object oOther);

// The actual implementation of this item's power, after we check that use is allowed.
void DoHealing(object oItem, object oOther, int nCharges);


//  ----------------------------------------------------------------------------
//  MAIN
//  ----------------------------------------------------------------------------

void main()
{
    object oUser = OBJECT_SELF;
    object oItem = GetLocalObject(oUser, "ITEM");
    object oOther = GetLocalObject(oUser, "OTHER");
    int nCharges = GetItemCharges(oItem);

    DeleteLocalObject(oUser, "ITEM");
    DeleteLocalObject(oUser, "OTHER");

    // Check that the user is close enough to the target.
    if (GetDistanceToObject(oOther) > FeetToMeters(6.0))
    {
        // Move closer and try again.
        ClearAllActions();
        ActionMoveToObject(oOther, TRUE);
        ActionDoCommand(Retry(oItem, oOther));
        // If use is limited by charges, restore the charge for now (in case
        // the user cancels the actions).
        if ( nCharges > 0 )
            SetItemCharges(oItem, nCharges + 1);
        return;
    }

    // Go on to the next function.
    DoHealing(oItem, oOther, nCharges);
}


//  ----------------------------------------------------------------------------
//  HELPER FUNCTIONS
//  ----------------------------------------------------------------------------


// Simulates another use of oItem. (For calling after a delay of some sort.)
void Retry(object oItem, object oOther)
{
    int nCharges = GetItemCharges(oItem);

    if ( nCharges > 0 )
        // Use up a charge (since we added it back earlier).
        SetItemCharges(oItem, nCharges - 1);

    // Proceed to the healing, assuming the distance check is passed now.
    // I had this recurse to main() before, but that seems to be problematic
    // with panthers, maybe other animal companions.
    DoHealing(oItem, oOther, nCharges);
}


// The actual implementation of this item's power, after we check that use is allowed.
void DoHealing(object oItem, object oOther, int nCharges)
{
    object oUser = OBJECT_SELF;

    int nHealSkill = GetSkillRank(SKILL_HEAL, oUser);
    // Heal ability gets no modifier; heal kit gets +2.
    int nModifier = (GetResRef(oItem) == "healability") ? 0 : 2;
    // For feedback to the user.
    // (Set to other values once we discover what we are trying to heal.)
    int nAnimation = ANIMATION_INVALID;
    string sUserMessage = "Script hc_act_healkit is bugged. Please inform a DM.";
    // And then the DMs get to yell at me. I better make sure this message never
    // actually gets sent. ;) -- The Krit


    // -------------------------------------------------------------------------
    // Part 1: if target is bleeding, attempt to stop the bleeding.
    // -------------------------------------------------------------------------

    int nState = GPS(oOther);
    if ( nState == PWS_PLAYER_STATE_DYING || nState == PWS_PLAYER_STATE_STABLE )
    {
        // skill check
        if(d20(1) + nHealSkill + nModifier > HC_HEAL_DC)
        {
            // passed: target enters recovery
            // (Not delayed to be nice in case the target would otherwise bleed
            // to death while the treatment is applied.)
            HC_SetPersistantAttribute(oOther, HC_VAR_BLEED_RECOVERY_CHECK, SecondsSinceBegin());
            SendMessageToPC(oOther, HC_TEXT_BLEED_NOW_RECOVERING);
            SPS(oOther, PWS_PLAYER_STATE_RECOVERING);
            // Feedback message:
            sUserMessage = STOPBLEEDING;
        }
        else
            // failed: inform user
            sUserMessage = NOSTOPBLEED;

        // Set the animation. (The target is presumably lying on the ground.)
        nAnimation = ANIMATION_LOOPING_GET_LOW;
    }

    // -------------------------------------------------------------------------
    // Part 2: if the target is poisoned or diseased, attempt to cure them.
    // -------------------------------------------------------------------------

    // Look for poison or disease effects on the target.
    // (And only one treatment allowed per use of this item.)
    effect eBad = GetFirstEffect(oOther);
    while ( GetIsEffectValid(eBad)  &&  nAnimation == ANIMATION_INVALID )
    {
        int nBad = GetEffectType(eBad);
        if ( nBad == EFFECT_TYPE_POISON  ||  nBad == EFFECT_TYPE_DISEASE )
        {
            // Generate random DC from 12-26 because the type of poison/disease
            // cannot be readily determined.
            int nCureDC = d8(2) + 10;

            // Make a skill check. (Could be reported to the player, but
            // they might get confused by the variable DC.)
            if ( d20() + nHealSkill + nModifier >= nCureDC )
            {
                // Passed: apply VFX and remove poison/disease
                DelayCommand(HC_AID_TIME/2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
                        EffectVisualEffect(VFX_IMP_REMOVE_CONDITION), oOther));
                DelayCommand(HC_AID_TIME, RemoveEffect(oOther, eBad));
                // Feedback:
                sUserMessage = TREATMENTSUCCESS;
            }
            else
                // Failed: inform user
                sUserMessage = TREATMENTFAIL;

            // Set the animation. (The target is probably standing.)
            nAnimation = ANIMATION_LOOPING_GET_MID;
        }

        // Update the loop.
        eBad = GetNextEffect(oOther);
    }

    // -------------------------------------------------------------------------
    // Part 3: Feedback or nothing to heal/cure
    // -------------------------------------------------------------------------

    if ( nAnimation == ANIMATION_INVALID )
    {
        // Nothing to heal or cure
        SendMessageToPCByStrRef(oUser, 10688);  // "Target is not diseased or poisoned."
        // Add back a charge (if charges are being used).
        if ( nCharges > 0 )
            SetItemCharges(oItem, nCharges + 1);
    }
    else
    {
        // Make the user work on the target.
        ClearAllActions();
        SetFacingPoint(GetPosition(oOther));
        ActionPlayAnimation(nAnimation, 1.0, HC_AID_TIME);
        // Send the feedback when the animation is complete.
        DelayCommand(HC_AID_TIME, SendMessageToPC(oUser, sUserMessage));
    }
}
