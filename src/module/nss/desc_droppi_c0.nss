// return TRUE if the PC has never talked to Droppi before
const string KEY_TAG = "desc_droppiKey";
int StartingConditional()
{
    object pc = GetPCSpeaker();
    if ( GetLocalInt(pc, "DROPPI_QUEST") )
        return FALSE;
    if ( GetLocalInt(pc, "RUDE_TO_DROPPI") )
        return FALSE;

    object key = GetItemPossessedBy(pc, KEY_TAG);
    if ( GetIsObjectValid(key) )
        return FALSE;

    return TRUE;
}
