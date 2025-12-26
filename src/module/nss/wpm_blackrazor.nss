//OnHit script for Blackrazor:
// The on-hit effect is to drain constitution from the target
// and gives the lost hit points (eg 1 hp per HD of target)
// to the wielder. Further, there is a 1% chance per hit that
// the wielder's alignment will shift 1 point toward evil.

#include "x2_inc_switches"
#include "_mod_include"
#include "prc_inc_spells"

const int DRAIN_FREQ   = 33;   // chance to try drain
const int CON_DRAIN    = 2;    // points of con per drain
const int DRAIN_DUR    = 5;    // duration of drain in rounds
const int DRAIN_DC     = 20;   // fortitude save DC

const int ALIGN_SHIFT_FREQ = 1; // % chance on hit that the wielder's alignment shifts

void OnHitEvent(object pc, object target, object wpn);
void OnEquipEvent(object pc, object item);
void OnUnequipEvent(object pc, object item);
void OnActivateEvent(object pc, object item);

void main()
{
    object pc;
    object target;
    object blackrazor;
    switch(GetUserDefinedItemEventNumber())
    {
        case X2_ITEM_EVENT_ONHITCAST:
            pc = OBJECT_SELF;
            target = PRCGetSpellTargetObject();
            blackrazor = PRCGetSpellCastItem();
            OnHitEvent(pc, target, blackrazor);
            break;
        case X2_ITEM_EVENT_EQUIP:
            pc = GetPCItemLastEquippedBy();
            blackrazor = GetPCItemLastEquipped();
            OnEquipEvent(pc, blackrazor);
            break;
        case X2_ITEM_EVENT_UNEQUIP:
            pc = GetPCItemLastUnequippedBy();
            blackrazor = GetPCItemLastUnequipped();
            OnUnequipEvent(pc, blackrazor);
            break;
        case X2_ITEM_EVENT_ACTIVATE:
            pc = GetItemActivator();
            blackrazor = GetItemActivated();
            OnActivateEvent(pc, blackrazor);
            break;
        default:
            // no-op
            break;
    }
    // this is the default but might as well be specific
    SetExecutedScriptReturnValue(X2_EXECUTE_SCRIPT_END);
}

// chec/apply Drain effect and return TRUE
int Drain(object blackrazor, object target)
{
    if (d100() > DRAIN_FREQ)
        return FALSE;

    // no effect if target is not a creature
    if ( GetObjectType(target) != OBJECT_TYPE_CREATURE )
        return FALSE;
	
    // no effect vs undead and constructs
	if ((MyPRCGetRacialType(target) == RACIAL_TYPE_CONSTRUCT ) ||
		(MyPRCGetRacialType(target) == RACIAL_TYPE_UNDEAD ));
		return FALSE;		

    if ( GetLevelByClass(CLASS_TYPE_UNDEAD, target) > 0 )
        return FALSE;
    if ( GetLevelByClass(CLASS_TYPE_CONSTRUCT, target) > 0 )
        return FALSE;

    // check immunity
    if ( GetIsImmune(target, IMMUNITY_TYPE_ABILITY_DECREASE) )
        return FALSE;

    // saving throw
    if ( FortitudeSave(target, DRAIN_DC) )
        return FALSE;

    // drain Con
    effect te = ExtraordinaryEffect(EffectAbilityDecrease(ABILITY_CONSTITUTION, CON_DRAIN));
    effect ve = EffectVisualEffect(VFX_IMP_REDUCE_ABILITY_SCORE);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, ve, target);
    AssignCommand(blackrazor, ApplyEffectToObject(DURATION_TYPE_TEMPORARY, te, target, RoundsToSeconds(DRAIN_DUR)));
    return TRUE;
}

// alignment shift that does not have a side-effect on other
// party members, plus work-around for the large jump when PC
// changes categories
void PersonalAlignmentShift(object pc, int shift)
{
    // find another PC in the party
    object partyMember = GetFirstFactionMember(pc, TRUE);
    while ( GetIsObjectValid(partyMember) && partyMember == pc)
        partyMember = GetNextFactionMember(pc, TRUE);

    // AdjujstAlignment also shifts party members, so we will drop out
    // of party, shift, and rejoin
    if ( GetIsObjectValid(partyMember) ) // pc is in a party
    {
        if (dbg) PrintString("[wpm_blackrazor] dropping " + GetName(pc)
            + " from party briefly");
        RemoveFromParty(pc);
    }

    // alignment 1 point toward evil; good-evil score will jump when crossing
    // the boundaries: bioware implementation and ugly to compensate
    AdjustAlignment(pc, ALIGNMENT_EVIL, 1);

    if ( GetIsObjectValid(partyMember) )
    {
        if (dbg) PrintString("[wpm_blackrazor] adding " + GetName(pc)
            + " back into party with " + GetName(partyMember));
        AddToParty(pc, partyMember);
    }
}

void OnHitEvent(object pc, object target, object wpn)
{
    if (dbg) PrintString("[wpm_blackrazor] OnHitEvent: " + GetName(pc) + " hit " + GetName(target) + " with " + GetName(wpn));
    // try to apply drain effect
    if ( Drain(wpn, target) )
    {
        // cure wielder 1 hp per AdjustAlignmentHD of target (~points drained)
        if ( GetMaxHitPoints(pc) - GetCurrentHitPoints(pc) > 0)
        {
            effect pe = EffectHeal(GetHitDice(target));
            effect ve = EffectVisualEffect(VFX_IMP_HEALING_L);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, ve, pc);
            ApplyEffectToObject(DURATION_TYPE_INSTANT, pe, pc);
        }
        //else
        // TODO: EffectTemporaryHitpoints??
    }
    // 1% chance of alignment shift toward evil per hit (approximates usage)
    int roll = d100();
    if (dbg) PrintString("[wpm_blackrazor] OnHitEvent: alignment shift roll = "
        + IntToString(roll));
    if (roll <= ALIGN_SHIFT_FREQ)
        //PersonalAlignmentShift(pc, 1);
        AdjustAlignment(pc, ALIGNMENT_EVIL, 1, FALSE);
}

void OnEquipEvent(object pc, object blackrazor)
{

}

void OnUnequipEvent(object pc, object blackrazor)
{
    int denied = FALSE;
    int t = GetAbsoluteHour();
    // weapon appearance crafting causes the weapon to be destroyed and created,
    // so we would lose the var if stored on blackrazor - use pc instead.
    int dt = t - GetLocalInt(pc, "BlackrazorSticky");
    if (dbg) PrintString("[wpm_blackrazor] OnUnequipEvent: dt = " + IntToString(dt));
    if (dt <= 8)
        denied = TRUE;
    else
    {
        int gev = GetGoodEvilValue(pc);
        int denyChance = 50 - gev; // 0-50% chance for aligment 50 (neutral) to 0 (evil)
        int roll = d100();
        if (dbg) PrintString("[wpm_blackrazor] OnUnequipEvent: gev="+IntToString(gev)
            + " denyChance=" + IntToString(denyChance)
            + ", roll=" + IntToString(roll));
        if (roll <= denyChance)
            denied = TRUE;
    }
    if (denied)
    {
        // set/renew sticky timestamp
        SetLocalInt(pc, "BlackrazorSticky", t);
        AssignCommand(pc, ActionEquipItem(blackrazor, INVENTORY_SLOT_RIGHTHAND));
        FloatingTextStringOnCreature(
            GetName(blackrazor) + " does not want to be put away right now",
            pc, FALSE);

    }
    else
        DeleteLocalInt(pc, "BlackrazorSticky");

}

void OnActivateEvent(object pc, object wpn)
{
    AssignCommand(pc, ClearAllActions());
    AssignCommand(pc, ActionStartConversation(pc, "wpm_blackrazor", TRUE));
}
