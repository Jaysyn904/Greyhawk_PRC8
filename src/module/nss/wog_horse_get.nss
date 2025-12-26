
#include "x3_inc_horse"

void main()
{
    object pc = GetPCSpeaker();

    string name = GetSkinString(pc, "STABLED_NAME");
    string resref = GetSkinString(pc, "STABLED_RESREF");
    if (name == "" || resref == "")
    {
        SendMessageToPC(pc, "Sorry, could not find your horse.");
        SetLocalInt(pc, "STABLED", FALSE);
        SetLocalString(pc, "STABLED_NAME", "");
        SetLocalString(pc, "STABLED_RESREF", "");
        return;
    }

    DeleteSkinInt(pc, "STABLED");
    DeleteSkinString(pc, "STABLED_NAME");
    DeleteSkinString(pc, "STABLED_RESREF");

    // TODO
    //CreateHorse(pc, resref, name);
}
