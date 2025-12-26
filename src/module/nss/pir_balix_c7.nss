// condition 7: back on the isle of ruskis and already paid
const string AREA_TAG = "IsleofRuskis";

int StartingConditional()
{
    object pc = GetPCSpeaker();
    int paid = GetLocalInt(pc, "BalixPaid");
    return (GetTag(GetArea(pc)) == AREA_TAG && paid);
}
