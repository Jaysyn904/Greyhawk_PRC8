/*

    Henchman Inventory And Battle AI

*/

// Returns the maximum item value that OBJECT_SELF can identify, given our lore skill.
int HenchGetMaxGPToIdentify();
int HenchGetMaxGPToIdentify()
{
    int nMyLore = GetSkillRank(SKILL_LORE); // our lore skill
    string sMaxValue = nMyLore < 0 ? "-1" :
                       Get2DAString("SkillVsItemCost", "DeviceCostMax", nMyLore); // max value that the henchman can id

    // Handle overflow (November 2003)
    return sMaxValue == "" ? 120000000 : StringToInt(sMaxValue);
}


// Identifies oItem if its value is at most iMaxGPIdentify.
// Returns TRUE if the item is identified; FALSE if it remains unidentified.
int HenchIdentifyItem(object oItem, int iMaxGPIdentify)
{
    if ( GetIdentified(oItem) )
        return TRUE;

    // Get the item's real value.
    SetIdentified(oItem, TRUE);
    int nValue = GetGoldPieceValue(oItem) / GetNumStackedItems(oItem);
    if ( nValue <= iMaxGPIdentify )
        // The item remains identified.
        return TRUE;

    // The item returns to un-identified.
    SetIdentified(oItem, FALSE);
    return FALSE;
}

