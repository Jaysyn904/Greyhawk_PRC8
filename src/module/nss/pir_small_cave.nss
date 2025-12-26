// extra OnEnter init for the final small cave
 #include "X0_I0_PARTYWIDE"
void main()
{
    object pc = GetEnteringObject();
    if (!GetIsPC(pc))
        return;

    object map = GetItemPossessedByParty(pc, "pir_jackmap");
    if ( GetIsObjectValid(map) )
    {

    }
    else
    {
        // various ways to cheat, like drop from party
    }
}
