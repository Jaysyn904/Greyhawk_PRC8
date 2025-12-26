//:://////////////////////////////////////////////////
//:: tk_rust_ai
/*
  Special combat AI for rust monsters.
*/
//:://////////////////////////////////////////////////
//:: Created By: The Krit
//:: Created On: 11/15/2009
//:://////////////////////////////////////////////////


#include "x2_inc_switches"
//#include "x0_i0_enemy"
#include "tk_rust_inc"


// The local variable that prevents this script from firing too often.
const string LV_COMBAT_RUNNING = "SPECIAL_COMBAT_RUNNING";
// The local variable to better handle shapechage into iron golem form.
const string LV_MAX_HP = "TK_RUST_MAX_HP";

// Determines if the AI for oCreature is already running for this round.
// nCurTime is the current timestamp (current seconds plus one).
int IsAIRunning(object oCreature, int nCurTime);

// Performs the rusting touch attack.
void DoRusting(object oTarget, object oTargetItem);


// -----------------------------------------------------------------------------


void main()
{
    object oSelf = OBJECT_SELF;         // For run-time efficiency.
    int nCurTime = GetTimeSecond() + 1; // A 1-based mini-timestamp.
    // Get and clear this script's "parameter".
    object oTarget = GetCreatureOverrideAIScriptTarget(oSelf);
    ClearCreatureOverrideAIScriptTarget(oSelf);

    // Prevent stacking of actions.
    if ( IsAIRunning(oSelf, nCurTime) )
    {
        SetCreatureOverrideAIScriptFinished(oSelf);
        return;
    }

    // Acquire a target.
    if ( !GetIsObjectValid(oTarget) )
    {
        oTarget = GetAttemptedSpellTarget(); // Includes targets of rusting.
        if ( !GetIsObjectValid(oTarget) )
        {
            oTarget = GetAttackTarget(oSelf);
            if ( !GetIsObjectValid(oTarget) )
                oTarget = GetAttemptedAttackTarget();
        }
    }
    // If no target specified or found, then hunt.
    if ( !GetIsObjectValid(oTarget) )
    {
        SetCreatureOverrideAIScriptFinished(oSelf);
        HuntMetal();
        return;
    }

    // See if the target is wearing metal.
    object oTargetItem = GetWornMetalItem(oTarget);
    if ( oTargetItem == OBJECT_INVALID )
    {
        // Does the target at least possess metal?
        oTargetItem = GetPossessedMetalItem(oTarget);
        if ( oTargetItem == OBJECT_INVALID )
        {
            // Do we care about this intruder?
            float fDistance = GetDistanceToObject(oTarget);
            if ( fDistance < 0.0  ||  RUST_THREAT_DETECT_RANGE < fDistance  ||
                 !IsRustMonsterThreatened(oSelf) )
            {
                // No we don't.
                SetCreatureOverrideAIScriptFinished(oSelf);
                ClearAllActions(TRUE);
                HuntMetal();
                return;
            }
        }
        // Fall down to the default AI -- we'll search the corpse for metal later.
        return;
    }

    // We're handling this round.
    SetCreatureOverrideAIScriptFinished(oSelf);
    // Perform an animated touch attack.
    ClearAllActions();
    ActionCastFakeSpellAtObject(SPELL_ATTACK, oTarget);         // To get the attack animation.
    ActionDoCommand(SetLocalInt(oSelf, LV_COMBAT_RUNNING, 0));  // Clears the double-firing flag.
    ActionDoCommand(DoRusting(oTarget, oTargetItem));
    ActionDoCommand(ActionAttack(oTarget));                     // To fill in any gaps in the action.

    // Prevent double-firings before the attack is done.
    SetLocalInt(oSelf, LV_COMBAT_RUNNING, nCurTime);
}


// -----------------------------------------------


// Handles feedback for rusted items.
// sItem is expected to be the name of the item.
// The resulting message will be similar to sPart1 + "your " + sItem + sPart2.
void FeedbackItem(object oPossessor, string sPart1, string sItem, string sPart2)
{
    object oMaster = GetMaster(oPossessor);

    if ( oMaster == OBJECT_INVALID )
        // No master, so inform the possessor.
        FloatingTextStringOnCreature(sPart1 + "your " + sItem + sPart2, oPossessor, FALSE);
    else if ( GetTag(oPossessor) == "X2_S_FAERIE001" )
        // Special reporting for Shelgarn's pesky :) blade.
        FloatingTextStringOnCreature(sPart1 + GetName(oPossessor) + sPart2, oMaster, FALSE);
    else
        // NPCs don't need to be told, so inform the master.
        FloatingTextStringOnCreature(sPart1 + GetName(oPossessor) + "'s " +
                                     sItem + sPart2, oMaster, FALSE);
}


// Performs the rusting touch attack.
void DoRusting(object oTarget, object oTargetItem)
{
    object oSelf = OBJECT_SELF;     // For run-time efficiency.
    float fRusted = 0.0;

    // Inform the target that it is under attack, without specifying an exact spell.
    SetIsTemporaryEnemy(oTarget, oSelf, TRUE, 60.0);
    SignalEvent(oTarget, EventSpellCastAt(oSelf, SPELL_ALL_SPELLS, TRUE));

    // Perform a touch attack.
    if ( TouchAttackMelee(oTarget)  &&  GetIsObjectValid(oTargetItem) )
    {
        if ( oTargetItem == oTarget )
        {
            // Creature is metallic. Yum!
            int nDamage = d12(3*GetHitDice(oSelf)) + GetAbilityModifier(ABILITY_CONSTITUTION, oSelf);
            int nCurHP = GetCurrentHitPoints(oTarget);
            // Some extra bookkeeping to better track the max hit points plus
            // temp hit points from polymorphing.
            object oSkin = GetItemInSlot(INVENTORY_SLOT_CARMOUR, oTarget);
            int nMaxHP = (oSkin == OBJECT_INVALID) ? GetMaxHitPoints(oTarget) : // No skin implies no polymorph.
                         GetLocalInt(oSkin, LV_MAX_HP);
            if ( nMaxHP == 0 )
            {
                // Use the larger of max and current hit points.
                // (Temp hit points could make current larger than max.)
                nMaxHP = GetMaxHitPoints(oTarget);
                if ( nCurHP > nMaxHP )
                    nMaxHP = nCurHP;
                // Remember this value.
                SetLocalInt(oSkin, LV_MAX_HP, nMaxHP);
                // Kind of bad if constitution can change, but damage to the
                // temp hit points is more likely (in fact, it's assured).
            }
            // The ratio of damage done to max hit points gives the fraction
            // of the creature's metallic content that gets dropped as scrap.
            float fScrapWeight = nDamage <= nCurHP ?
                    GetCreatureMetal(oTarget) * IntToFloat(nDamage) / IntToFloat(nMaxHP) :
                    GetCreatureMetal(oTarget) * IntToFloat(nCurHP) / IntToFloat(nMaxHP);

            FeedbackItem(oTarget, "The " + GetName(oSelf) + "'s antennae strike ",
                         "metal skin", "!");
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectDamage(nDamage), oTarget);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_STARBURST_GREEN), oTarget);
            // Some scrap metal falls off.
            ConfigureRustItem(CreateObject(OBJECT_TYPE_ITEM, RUST_PILE_RESREF, GetLocation(oTarget)),
                              fScrapWeight);
        }
        // The following "else if" relies on NWScript short-circuiting an "or"
        // when the first term is true. (The player should not see a reflex
        // save for non-magical items.)
        else if ( !IsItemMagical(oTargetItem)  ||  !ReflexSave(oTarget, GetRustDC(oSelf)) )
        {
            // Item is toast. Inform the player.
            FeedbackItem(oTarget, "The " + GetName(oSelf) + "'s antennae strike ",
                         GetName(oTargetItem), ",\ndestroying it!");
            // Destroy the item.
            fRusted = GetItemMetalContent(oTargetItem);
            RustItem(oTargetItem);
        }
        else
            // Item survived. Inform the player.
            FeedbackItem(oTarget, "The " + GetName(oSelf) + "'s antennae strike ",
                         GetName(oTargetItem), ",\nbut the item resists the rust effects.");
    }//if ( touch attack )

    if ( fRusted > 0.0  &&  fRusted >  GetWornMetal(oTarget)-fRusted) // This may look redundant, but it's for efficiency.
    {
        // There's a chance we'll stop to eat.
        ClearAllActions(TRUE);
        HuntMetal(TRUE);
    }
}


// Determines if the AI for oCreature is already running for this round.
// nCurTime is the current timestamp (current seconds plus one).
int IsAIRunning(object oCreature, int nCurTime)
{
    // Retrieve the stored timestamp.
    int nFlagTime = GetLocalInt(oCreature, LV_COMBAT_RUNNING);

    // If the flag is not set, then the AI is not running.
    if ( nFlagTime == 0 )
        return FALSE;

    // Adjust for wrap-around.
    if ( nCurTime < nFlagTime )
        nFlagTime -= 60;

    // The flag only counts if it is younger than one round (six seconds) old.
    return nCurTime < nFlagTime + 6;
}
