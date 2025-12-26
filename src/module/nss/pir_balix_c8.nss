// condition 8: back on the isle of ruskis and living party member
// is at ship battle
const string AREA_TAG = "IsleofRuskis";
const string SHIP_TAG = "pir_seabattle";

int StartingConditional()
{
    object pc = GetPCSpeaker();
    string areaTag = GetTag(GetArea(pc));

    if (areaTag == AREA_TAG)
    {
        object pm = GetFirstFactionMember(pc);
        while ( GetIsObjectValid(pm) && pm != pc // another party member
                && GetTag(GetArea(pm)) == SHIP_TAG // at ship battle
                && !GetIsDead(pm) ) // is alive
        {
            return TRUE; // allow option to rejoin
        }
        pm = GetNextFactionMember(pc);
    }
    return FALSE;
}
