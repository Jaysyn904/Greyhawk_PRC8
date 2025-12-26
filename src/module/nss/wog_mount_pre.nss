// pre-mount script to track horse props
// SetLocalString(horse, "X3_HORSE_PREMOUNT_SCRIPT", "wog_mount_pre");
#include "wog_speed_inc"
#include "wog_horse_inc"

void main()
{
    object pc = OBJECT_SELF;
    DebugMessage("[wog_mount_pre] rider = " + GetName(pc));

    object horse = GetLocalObject(pc,"oX3_TempHorse");
    object whistle = InitWhistle(pc);

    // TODO: check ownership for BG and Pally horses
    DeleteLocalInt(horse, "X3_HORSE_NOMOUNT");
    if ( GetIsBlackguardMount(horse) )
    {
        object owner = GetLocalObject(horse, "MY_MASTER");
        if (owner != pc)
        {
            SendMessageToPC(pc, "This infernal steed will only bear its rightful master.");
            SendMessageToPC(owner, GetName(pc) + " just tried to mount " + GetName(horse));
            SetLocalInt(horse, "X3_HORSE_NOMOUNT", TRUE);
            return;
        }
    }
    if ( GetIsPaladinMount(horse) )
    {
        object owner = GetLocalObject(horse, "MY_MASTER");
        if ( owner != pc )
        {
            SendMessageToPC(pc, "This noble steed will only bear its rightful master.");
            SendMessageToPC(owner, GetName(pc) + " just tried to mount " + GetName(horse));
            SetLocalInt(horse, "X3_HORSE_NOMOUNT", TRUE);
            return;
        }
    }

    // check/set owner in case this is a free-ranging horse
    //object owner = HorseGetOwner(horse);
    string ownerID = GetLocalString(horse, "HORSE_OWNER");
    if ( ownerID == "" ) // not owned (yet)
    {
        string mounterID = GetOwnerID(pc);
        PrintString("[wog_mount_pre] unowned horse, setting HORSE_OWNER = " + mounterID);
        //HorseSetOwner(horse, pc, TRUE);
        SetLocalString(horse, "HORSE_OWNER", mounterID);
    }

    // save name/portrait/appearance/owner for use in wog_dmount_post
    SetLocalInt(whistle, "HORSE_APPEARANCE", GetAppearanceType(horse));
    SetLocalString(whistle, "HORSE_NAME", GetName(horse));
    SetLocalString(whistle, "HORSE_OWNER", GetLocalString(horse, "HORSE_OWNER"));
}
