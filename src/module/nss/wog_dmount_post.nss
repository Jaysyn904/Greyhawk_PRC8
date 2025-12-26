// post-dismount script to remove mounted effects and
// restore effect of boots of traveling
// SetLocalString(horse, "X3_HORSE_POSTDISMOUNT_SCRIPT", "wog_dmount_post");

#include "wog_speed_inc"
#include "wog_horse_inc"

void main()
{
    object oRider = OBJECT_SELF;
    DebugMessage("[wog_dmount_post] rider = " + GetName(oRider));
    object oHorse = GetLocalObject(oRider, "oX3_TempHorse");

    // copied verbatim from HORSE_SupportTransferPreservedValues
    float fX3_MOUNT_MULTIPLE=GetLocalFloat(GetArea(oRider),"fX3_MOUNT_MULTIPLE");
    float fX3_DISMOUNT_MULTIPLE=GetLocalFloat(GetArea(oRider),"fX3_DISMOUNT_MULTIPLE");
    if (GetLocalFloat(oRider,"fX3_MOUNT_MULTIPLE")>fX3_MOUNT_MULTIPLE) fX3_MOUNT_MULTIPLE=GetLocalFloat(oRider,"fX3_MOUNT_MULTIPLE");
    if (fX3_MOUNT_MULTIPLE<=0.0) fX3_MOUNT_MULTIPLE=1.0;
    if (GetLocalFloat(oRider,"fX3_DISMOUNT_MULTIPLE")>0.0) fX3_DISMOUNT_MULTIPLE=GetLocalFloat(oRider,"fX3_DISMOUNT_MULTIPLE");
    if (fX3_DISMOUNT_MULTIPLE>0.0) fX3_MOUNT_MULTIPLE=fX3_DISMOUNT_MULTIPLE; // use dismount multiple instead of mount multiple

    RemoveMountedEffects(oRider);

    DelayCommand(0.5*fX3_MOUNT_MULTIPLE, SetSaddlebagEffect(oRider));

    SetHorseVars(oHorse);
    SetSkinInt(oRider, "bX3_IS_MOUNTED", FALSE);

    if ( GetIsBlackguardMount(oHorse) || GetIsPaladinMount(oHorse) )
    {
        DebugMessage("[wog_dmount_post] starting DelayedUnsummon for " + GetName(oHorse));
        SetLocalObject(oHorse, "MY_MASTER", oRider);
        SetLocalObject(oRider, "MY_SUMMONED_HORSE", oHorse);
        DelayCommand(DEFAULT_HORSE_UNSUMMON, DelayedUnsummon(oHorse));
    }

    // give horse whistle and restore stuff
    object whistle = InitWhistle(oRider);

    // check/restore name/appearance/owner saved in wog_mount_pre
    string hname = GetLocalString(whistle, "HORSE_NAME");
    if (hname != "")
        SetName(oHorse, hname);
    DeleteLocalString(whistle, "HORSE_NAME");

    int app = GetLocalInt(whistle, "HORSE_APPEARANCE");
    if (app != 0)
        SetHorseAppearance(oRider, oHorse, app);
    DeleteLocalInt(whistle, "HORSE_APPEARANCE");

    string ownerID = GetLocalString(whistle, "HORSE_OWNER");
    if (ownerID == "")
        ownerID = GetOwnerID(oRider);
    if (ownerID != "")
        SetLocalString(oHorse,"HORSE_OWNER", ownerID);
    DeleteLocalString(whistle, "HORSE_OWNER");

    // store for use by whistle.FindHorse
    SetLocalString(whistle, "MY_HORSE_TAG", GetTag(oHorse));

    if (GetLocalInt(GetModule(), "HORSE_ELC_HACK"))
        CopyVarsFromSkin(oRider, whistle);

    DelayCommand(1.0f, ApplyBootEffect(oRider, FALSE));
}
