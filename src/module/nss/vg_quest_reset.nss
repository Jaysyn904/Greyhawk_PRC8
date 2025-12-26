#include "pqj_inc"
void main()
{
object oMod = GetModule();
object oPC = GetPCSpeaker();
string szPlotID = GetLocalString(OBJECT_SELF,"Quest");
RemovePersistentJournalQuestEntry(szPlotID,oPC,TRUE,FALSE);
SetLocalInt(oMod,"NW_JOURNAL_ENTRY"+szPlotID,0);
}
