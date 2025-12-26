// All visitors to the plane of water risk drowning in plain water.

// OnEnter script for watery areas.
// The Krit is to blame if this does not function properly.

// Setting the local integer "WaterBreath" on a creature will make it immune
// to drowning for as long as it remains in this area.
// Setting the local integer "WaterBreathRing" on a creature will make it
// immune to drowning for as long as that integer is set.


#include "tk_inc_water"
#include "tk_utils"


// -----------------------------------------------------------------------------


// Local variable names:
const string sHalfRoundLV = "HalfRoundsBeforeDrowning";


// Pseudo-heartbeat that implements the risk of drowning. Twice the number of
// rounds before drowning (as of the previous iteration) gets stored in the
// local integer "HalfRoundsBeforeDrowning" on oVictim. Negative numbers are
// used to track the time spent actually drowning.
// Must be run by the area.
void DrowningPHB(object oVictim);

// Causes oCreature to unequip the item equipped in slot nSlot if the item
// cannot be used underwater.
void UnderwaterUnequipment(object oCreature, int nSlot);


// -----------------------------------------------------------------------------


void main()
{
    object oEnterer = GetEnteringObject();

    // Abort if not a visitor.
    // All visitors are either PCs or associates of a PC.
    if ( !GetIsPC(oEnterer)  &&  !GetIsPC(GetMaster(oEnterer)) )
    {
        // Flag this creature as native in case someone dominates them.
        SetLocalInt(oEnterer, "UnderwaterNative", TRUE);
        return;
    }
    // Flagged creatures are not visitors.
    if ( GetLocalInt(oEnterer, "UnderwaterNative") )
        return;

    // Be sure this area is flagged as underwater.
    SetLocalInt(OBJECT_SELF, "UnderwaterArea", TRUE);

    // Moving about in water is tough.
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectAttackDecrease(4)),
                        oEnterer);
    ApplyEffectToObject(DURATION_TYPE_PERMANENT,
                        SupernaturalEffect(EffectMovementSpeedDecrease(67)),
                        oEnterer);

    // Unequip items that will not function underwater
    UnderwaterUnequipment(oEnterer, INVENTORY_SLOT_LEFTHAND);
    UnderwaterUnequipment(oEnterer, INVENTORY_SLOT_RIGHTHAND);

    // WoG standard area OnEnter script.
        ExecuteScript("_ss_area_enter", OBJECT_SELF);

    // The rest of this script implements drowning. Since NPCs normally do
    // not change race/appearance for no apprent reason, we can omit those
    // that do not breathe and save some computations.
    if ( !GetIsPC(oEnterer)  &&  !NeedsToBreathe(oEnterer) )
        return;


    // ****************  DROWNING  ****************


    // Determine how long it will take PC to drown.
    int nHalfRounds = GetLocalInt(oEnterer, sHalfRoundLV);
    if ( nHalfRounds == 0 )
    {
        // Calculate how long it will take PC to drown.
        nHalfRounds = 2*(d6() + 1);
        // Strength has an influence.
        int nAbility = GetAbilityScore(oEnterer, ABILITY_STRENGTH);
        if ( nAbility > 16 )
            nHalfRounds += nAbility - 16;
        else if ( nAbility < 5 )
            nHalfRounds -= 5 - nAbility;
        // Constitution has an influence.
        nAbility = GetAbilityScore(oEnterer, ABILITY_CONSTITUTION);
        if ( nAbility > 16 )
            nHalfRounds += nAbility - 16;
        else if ( nAbility < 5 )
            nHalfRounds -= 5 - nAbility;

        // Minimum of 1 half-round.
        if ( nHalfRounds < 1 )
            nHalfRounds = 1;
        // Save the number of half-rounds.
        SetLocalInt(oEnterer, sHalfRoundLV, nHalfRounds);

        // Give the player some feedback that drowning is probable.
        DelayCommand(2.0, FloatingTextStringOnCreature(
            "You are completely submerged in this watery realm. " +
            "If you cannot breathe, you will surely drown.",
            oEnterer, FALSE));
    }
    // Start the drowning pseudo-heartbeat.
    // Initial delays increased by 2 seconds to account for the "drop-in" time.
    if ( nHalfRounds == 1 )
        DelayCommand(5.0, DrowningPHB(oEnterer));
    else
        DelayCommand(8.0, DrowningPHB(oEnterer));
}


// Pseudo-heartbeat that implements the risk of drowning. Twice the number of
// rounds before drowning (as of the previous iteration) gets stored in the
// local integer "HalfRoundsBeforeDrowning" on oVictim. Negative numbers are
// used to track the time spent actually drowning.
// Must be run by the area.
//
// NOTE: Not all messages are sent to oVictim's master (if one exists). This
//       is intentional, as many messages would be redundant (as the master
//       should be facing the same problem).
void DrowningPHB(object oVictim)
{
    // NOTE: Changes to this function might imply changes to CanBreatheWater()
    //       in tk_inc_water, which consolidates some conditions that are by
    //       necessity split in this function.

    // Abort if no longer submerged.
    if ( GetArea(oVictim) != OBJECT_SELF )
        return;

    // Abort if a potion of water breathing was consumed.
    if ( GetLocalInt(oVictim, "WaterBreath") )
        return;

    // Reset the drowning counter (if negative) and recurse if oVictim does
    // not *currently* need to breathe (due to being dead -- not just dying --
    // wearing a special item, or possibly a polymorph).
    if ( GetCurrentHitPoints(oVictim) <= -10      ||
         GetLocalInt(oVictim, "WaterBreathRing")  ||  !NeedsToBreathe(oVictim) )
    {
        if ( GetLocalInt(oVictim, sHalfRoundLV) < 1 )
            SetLocalInt(oVictim, sHalfRoundLV, 1);
        DelayCommand(6.0, DrowningPHB(oVictim));
        return;
    }

    // Determine the time left before drowning.
    int nHalfRounds = GetLocalInt(oVictim, sHalfRoundLV);

    if ( nHalfRounds > 2 )
    {
        // Slipping closer to trouble...
        FloatingTextStringOnCreature("If you cannot breathe, you will surely drown...", oVictim, FALSE);
        // Knock a round (two half-rounds) off the counter and recurse.
        SetLocalInt(oVictim, sHalfRoundLV, nHalfRounds - 2);
        if ( nHalfRounds > 3 )
            DelayCommand(6.0, DrowningPHB(oVictim));
        else
            DelayCommand(3.0, DrowningPHB(oVictim)); // Only 1 half-round left.
        return;
    }

    else if ( nHalfRounds > -1 )
    {
        // Uh-oh. Started drowning!
        if ( GetIsPC(oVictim) )
            FloatingTextStringOnCreature("Your lungs fill with water. You are now drowning!", oVictim, FALSE);
        else
            FloatingTextStringOnCreature(GetName(oVictim) + " is drowning!", GetMaster(oVictim), FALSE);
        AlwaysDamage(oVictim, GetHitDice(oVictim));
        AssignCommand(oVictim, PlayAnimation(ANIMATION_FIREFORGET_SPASM));
        // Mark this as the first round of drowning and recurse.
        SetLocalInt(oVictim, sHalfRoundLV, -1);
        DelayCommand(6.0, DrowningPHB(oVictim));
        return;
    }
    else
    // To restore death after three rounds, uncomment the lines commented out by
    // three slashes (one immediately below and a group of lines further down).
    ///if ( nHalfRounds > -3 )
    {
        // Drowning!
        if ( GetIsPC(oVictim) )
            FloatingTextStringOnCreature("Your lungs fill with water!", oVictim, FALSE);
        else
            FloatingTextStringOnCreature(GetName(oVictim) + " is drowning!", GetMaster(oVictim), FALSE);
        AlwaysDamage(oVictim, (1 << -nHalfRounds) * GetHitDice(oVictim)); // Double previous damage.
        AssignCommand(oVictim, PlayAnimation(ANIMATION_FIREFORGET_SPASM));
        // Update the drowning counter and recurse.
        SetLocalInt(oVictim, sHalfRoundLV, nHalfRounds - 1);
        DelayCommand(6.0, DrowningPHB(oVictim));
        return;
    }

    // Older version that forced death after 3 rounds of drowning.
    ///else
    ///{
    ///    // Drowned!
    ///    if ( GetIsPC(oVictim) )
    ///        FloatingTextStringOnCreature("Your lungs fill with water as you slip from consciousness...", oVictim, FALSE);
    ///    else
    ///        FloatingTextStringOnCreature(GetName(oVictim) + " has drowned.", GetMaster(oVictim), FALSE);
    ///    AssignCommand(oVictim, PlayAnimation(ANIMATION_FIREFORGET_SPASM));
    ///    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectVisualEffect(VFX_IMP_DEATH), oVictim);
    ///    DelayCommand(2.0, ApplyEffectToObject(DURATION_TYPE_INSTANT,
    ///                                          SupernaturalEffect(EffectDeath()),
    ///                                          oVictim));
    ///    // Recurse in case of a raise/resurrection.
    ///    DelayCommand(6.0, DrowningPHB(oVictim));
    ///    return;
    ///}
}


// Causes oCreature to unequip the item equipped in slot nSlot if the item
// cannot be used underwater.
void UnderwaterUnequipment(object oCreature, int nSlot)
{
    object oItem = GetItemInSlot(nSlot, oCreature);

    // Torches are not allowed.
    if ( GetTag(oItem) == "NW_IT_TORCH001" )
    {
        FloatingTextStringOnCreature("Your torch sputters and dies!", oCreature, FALSE);
        DestroyObject(oItem, 0.5);
        return;
    }

    // Everything else other than ranged weapons are allowed.
    if ( !GetWeaponRanged(oItem) )
        return;

    // Any weapon that is magical (i.e. has an item property) is allowed.
    if ( GetIsItemPropertyValid(GetFirstItemProperty(oItem)) )
        return;

    // This item is not allowed.

    // Determine the feedback message.
    string sWeaponDesc = "ranged weapons";
    switch ( GetBaseItemType(oItem) )
    {
        // Missile weapons:
        case BASE_ITEM_HEAVYCROSSBOW:
        case BASE_ITEM_LIGHTCROSSBOW:
        case BASE_ITEM_LONGBOW:
        case BASE_ITEM_SHORTBOW:
        case BASE_ITEM_SLING:
                sWeaponDesc = "missile weapons";
                break;

        // Thrown weapons:
        case BASE_ITEM_DART:
        case BASE_ITEM_SHURIKEN:
        case BASE_ITEM_THROWINGAXE:
                sWeaponDesc = "throwing weapons";
                break;
    }
    FloatingTextStringOnCreature("Non-magical " + sWeaponDesc +
        " will not function underwater!", oCreature, FALSE);

    if ( GetIsPC(oCreature) )
        // Unequip the item.
        AssignCommand(oCreature, ActionUnequipItem(oItem));
    else
        // NPCs do not get re-equip events, so make sure the item is not re-equipped.
        DestroyObject(oItem);
}

