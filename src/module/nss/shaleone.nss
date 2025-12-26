int StartingConditional()
{
object oPC=GetPCSpeaker();

string sShale=GetTag(OBJECT_SELF);

return (GetLocalInt(oPC, sShale)==0);
//only returns true when variable is 0
}
