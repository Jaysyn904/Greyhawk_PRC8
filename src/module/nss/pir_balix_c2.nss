// condition 2: on the isle of ruskis and have quest starter
const string AREA_TAG = "IsleofRuskis";
const string TOKEN_TAG = "pir_sw_token";

int StartingConditional()
{
    object pc = GetPCSpeaker();
    int hasToken = GetIsObjectValid(GetItemPossessedBy(pc, TOKEN_TAG));
    return (GetTag(GetArea(pc)) == AREA_TAG && hasToken);
}
