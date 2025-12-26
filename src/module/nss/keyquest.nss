void main()
{

object oPC = GetPCSpeaker();

int nInt=GetLocalInt(oPC, "NW_JOURNAL_ENTRYjt_keys");

if (nInt < 1)
 {
 PlaySound("gui_journaladd");
 //AddJournalQuestEntry("jt_keys", 1, oPC, TRUE, FALSE);
 }
else return;
}

