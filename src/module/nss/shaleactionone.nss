void main()
{
object oPC=GetPCSpeaker();

string sShale=GetTag(OBJECT_SELF);

SetLocalInt(oPC, sShale, 1);
}

