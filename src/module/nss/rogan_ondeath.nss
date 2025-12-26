
const string CORPSE_RESREF = "web_rogandeath";
const string ROGAN_TAG = "web_centaur";

void DestroyItems(object rogan);

void main()
{
    object rogan = OBJECT_SELF;
    PrintString("[rogan_ondeath] " + GetName(rogan) + " START");
    location loc = GetLocation(rogan);
    DestroyItems(rogan);
    DestroyObject(rogan);
    rogan = CreateObject(OBJECT_TYPE_PLACEABLE, CORPSE_RESREF, loc, FALSE, ROGAN_TAG);
    SetPlotFlag(rogan, TRUE);
    SetLocalInt(rogan, "ROGAN_DIED", TRUE);
    object actionObject = GetObjectByTag("web_centaurBattle");
    PrintString("[rogan_ondeath] storing " + GetName(rogan)+","+GetTag(rogan)
        + " on " + GetName(actionObject)+","+GetTag(actionObject));
    SetLocalObject(actionObject, "ROGAN", rogan);
    PrintString("[rogan_ondeath] DONE");
}

void DestroyItems(object rogan)
{
    object item = GetFirstItemInInventory(rogan);
    while ( GetIsObjectValid(item) )
    {
        DestroyObject(item);
        item = GetNextItemInInventory(rogan);
    }
    int i;
    for(i=0; i<14; i++)
    {
        item = GetItemInSlot(i);
        if ( GetIsObjectValid(item) )
            DestroyObject(item);
    }
}
