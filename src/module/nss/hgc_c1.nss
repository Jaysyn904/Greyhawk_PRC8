// TRUE: pc never started quest series and HD >= 9

// QuestState values:
// HGC_STARTED   = 1
// HGC_COMPLETED = 2
// FGJ_STARTED   = 3
// FGJ_COMPLETED = 4
// FGK_STARTED   = 5
// FGK_COMPLETED = 6

// this runs first in the conversation so it also has to fix
// up original HGC vars to fit track state more carefully.

void retcon(object token);

int StartingConditional()
{
    object pc = GetPCSpeaker();
    object token = GetItemPossessedBy(pc, "hgc_quest");
    if (GetIsObjectValid(token))
    {
        retcon(token);
        return FALSE; // already has/had quest
    }
    // does not have quest series: check HD for starting HGC
    int hd = GetHitDice(pc);
    if (hd >= 9)
        return TRUE;
    return FALSE;
}

// fix up quest vars to handle complete Giant series
void retcon(object token)
{
    if (GetLocalInt(token, "QuestState") > 0)
        return; // up to date already

    if ( GetLocalInt(token, "COMPLETED") )
    {
        DeleteLocalInt(token, "COMPLETED"); // old HGC
        SetLocalInt(token, "QuestState", 2);
        return;
    }
}
