// give chest to Shipwreck - put on floor
// store chest as local object on pc speaker
#include "_mod_include"

location pickLocation(object pc, object sw);

void main()
{
    object sw = GetLastSpeaker();
    object pc = GetPCSpeaker();
    object chestI = GetItemPossessedBy(pc, "pir_lostchest");
    if (GetIsObjectValid(chestI))
    {
        // dropped item -> placeable(conversation) -- same as pir_lostchest.handleDropped
        location loc = pickLocation(pc, sw);
        object chestP = CreateObject(OBJECT_TYPE_PLACEABLE, "pir_lostchestp", loc);
        SetName(chestP, GetName(chestI));
        PrintString("[pir_lostchest] created placeable: " + GetName(chestP));

        // list<resref> -> list<resref>
        SetLocalInt(chestP, "Opened", GetLocalInt(chestI, "Opened"));
        SetLocalString(chestP, "OpenedBy", GetLocalString(chestI, "OpenedBy"));
        int i = 0;
        int num = GetLocalInt(chestI, "NumItems");
        SetLocalInt(chestP, "NumItems", num);
        while (i < num)
        {
            i++;
            string var = "resref"+IntToString(i);
            string rr = GetLocalString(chestI, var);
            SetLocalString(chestP, var, rr);
        }
        PrintString("[pir_lostchest] destroy item: " + GetName(chestI));
        ForceDestroyObject(chestI, 0.0f);
        SetLocalObject(pc, "PIR_LOSTCHEST", chestP);
    }
}

location pickLocation(object pc, object sw)
{
    // location in between pc and sw
    vector p1 = GetPosition(pc);
    vector p2 = GetPosition(sw);
    float x = (p1.x + p2.x)/2.0;
    float y = (p1.y + p2.y)/2.0;
    float z = (p1.z + p2.z)/2.0;
    return Location(
        GetArea(pc),
        Vector(x, y, z),
        GetFacing(pc));
}
