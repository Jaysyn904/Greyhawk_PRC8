// post-mount script to remove effect of boots of traveling
// and apply mounted effects
// SetLocalString(horse, "X3_HORSE_POSTMOUNT_SCRIPT", "wog_mount_post");

//#include "x3_inc_horse"
#include "wog_speed_inc"


// apply mounted AC bonus from feat and ride skill
void ApplyMountedACBonus(object oRider);

// apply mounted speed bonus
void ApplyMountedSpeedBonus(object oRider, object oHorse);

// check weapon type and apply mounted ranged attack penalty if necessary
void CheckApplyMountedArcheryPenalty(object oRider);

// adjust rider phenotype for joust if suitable weapon equipped
void AdjustPhenotype(object oRider);

void main()
{
    object oRider = OBJECT_SELF;
    DebugMessage("[wog_mount_post] rider = " + GetName(oRider));
    object oHorse = GetLocalObject(oRider, "oX3_TempHorse");

    // remove boots of travel effect
    RemoveBootEffect(oRider, FALSE);

    object creator = GetEffectCreatorObject(WOG_HORSE_EFFECT);
    object creatorA = GetEffectCreatorObject(WOG_HORSE_ARCHERY_EFFECT);

    AssignCommand(creator,
        DelayCommand(1.0, ApplyMountedSpeedBonus(oRider,oHorse)));
    AssignCommand(creatorA,
        DelayCommand(1.1, CheckApplyMountedArcheryPenalty(oRider)));
    AssignCommand(creator,
        DelayCommand(1.2, HORSE_SupportApplyMountedSkillDecreases(oRider)));
    AssignCommand(creator,
        DelayCommand(1.3, ApplyMountedACBonus(oRider)));

    AssignCommand(creator,
        DelayCommand(1.4, AdjustPhenotype(oRider)));

    if ( !GetIsPC(oRider) )
        return;

    // custom saddlebag effect: temporary bag of holding so encumbrance
    // of stuff in bags -> 0
    AssignCommand(creator,
        DelayCommand(1.5, SetSaddlebagEffect(oRider)));

    // give horse whistle
    object whistle = InitWhistle(oRider);

    // this is used by FindHorse - delete when mounted and restore in dmount_post
    DeleteLocalString(whistle, "MY_HORSE_TAG");

    SetSkinInt(oRider, "bX3_IS_MOUNTED", TRUE);

    if (GetLocalInt(GetModule(), "HORSE_ELC_HACK"))
        CopyVarsFromSkin(oRider, whistle);

    //AssignCommand(creator, DelayCommand(3.0, listEffects(oRider)));
}

void AdjustPhenotype(object oRider)
{
    object wpn = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oRider);
    int bJoust = GetIsJoustWpn(wpn);
    HorseSetPhenotype(oRider, bJoust);
}

void CheckApplyMountedArcheryPenalty(object oRider)
{
    object item = GetItemInSlot(INVENTORY_SLOT_RIGHTHAND, oRider);
    if ( GetIsObjectValid(item) && GetWeaponRanged(item) )
        ApplyMountedArcheryPenalty(oRider);
}

void ApplyMountedACBonus(object oRider)
{
    object creator = OBJECT_SELF;
    if ( GetHasFeat(FEAT_MOUNTED_COMBAT, oRider) )
    {
        // remove existing bonus before applying (prevents relog stacking)
        effect e = GetFirstEffect(oRider);
        while( GetIsEffectValid(e) )
        {
            if (GetEffectType(e) == EFFECT_TYPE_AC_INCREASE
                && GetEffectSubType(e) == SUBTYPE_SUPERNATURAL
                && GetEffectDurationType(e) == DURATION_TYPE_PERMANENT
                && GetEffectCreator(e) == creator)
            {
                DebugMessage("[wog_mount_post] found/removing existing custom AC bonus from " + GetName(oRider));
                AssignCommand(creator, RemoveEffect(oRider, e));
            }
            e = GetNextEffect(oRider);
        }

        // add custom riding AC without a heartbeat script: do it exactly like
        // tumble but NOT stacking with tumble
        int tumble = GetSkillRank(SKILL_TUMBLE, oRider, TRUE);
        int tumbleAC = tumble/5;
        DebugMessage("[wog_mount_post] tumble ranks: " + IntToString(tumble) + " tumble AC: " + IntToString(tumbleAC));
        int ride = GetSkillRank(SKILL_RIDE, oRider, TRUE);
        int rideAC = ride/5;
        DebugMessage("[wog_mount_post] ride ranks: " + IntToString(ride) + " ride AC: " + IntToString(rideAC));
        int bonusAC = rideAC - tumbleAC;
        if (bonusAC > 0)
        {
            DebugMessage("[wog_mount_post] bonus AC: " + IntToString(bonusAC));
            effect ac = SupernaturalEffect( EffectACIncrease(bonusAC) );
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, ac, oRider);
        }
    }
}
void ApplyMountedSpeedBonus(object oRider, object oHorse)
{
    int speed = GetHorseSpeed(oRider, oHorse);
    if (speed > 0)
    {
        effect e = SupernaturalEffect(EffectMovementSpeedIncrease(speed));
        ApplyEffectToObject(DURATION_TYPE_PERMANENT,e,oRider);
    }
}

