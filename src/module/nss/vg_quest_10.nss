int StartingConditional()
{
object oPC = GetPCSpeaker();
string szPlotID = GetLocalString(OBJECT_SELF,"Quest");
int iQuestStatus = GetLocalInt(oPC,"NW_JOURNAL_ENTRY"+szPlotID);
if (iQuestStatus == 10)
    {
    return TRUE;
    }
else return FALSE;
}
