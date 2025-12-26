#include "wog_horse_inc"

int StartingConditional()
{
    object pc = GetPCSpeaker();
    object whistle = InitWhistle(pc);
    string resref = GetLocalString(whistle, "SAVED_RESREF");
    string name = GetLocalString(whistle, "SAVED_NAME");
    int app = GetLocalInt(whistle, "SAVED_APPEARANCE");

    int saveAble = GetIsObjectValid(GetLocalObject(pc, "WOG_HORSE_TMP"));

    int restoreAble = (resref == "" || name == "" || app == 0);

    return (saveAble || restoreAble);
}
