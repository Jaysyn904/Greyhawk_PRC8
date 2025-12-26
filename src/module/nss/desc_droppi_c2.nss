// returns TRUE if the PC has the mushroom
const string SHROOM_TAG = "desc_mushrooms";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object shroom = GetItemPossessedBy(pc, SHROOM_TAG);
    return GetIsObjectValid(shroom);
}
