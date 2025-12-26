int StartingConditional()
{
object oPC = GetPCSpeaker();
// Reject player if they don't have 'iRequiredGold' gold
int iRequiredGold = GetLocalInt(OBJECT_SELF,"RequiredGold");
int iGold = GetGold(oPC);
if(iGold < iRequiredGold)
    {
    return FALSE;
    }
return TRUE;
}
