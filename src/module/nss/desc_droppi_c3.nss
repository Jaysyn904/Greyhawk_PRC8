// return TRUE if the PC completed Droppi's quest and has key
const string KEY_TAG = "desc_droppiKey";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    object key = GetItemPossessedBy(pc, KEY_TAG);
    return GetIsObjectValid(key);
}
