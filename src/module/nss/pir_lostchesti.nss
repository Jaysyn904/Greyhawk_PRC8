// OnClose event for the chest with inventory, will revert the chest to a
// usable chest IFF it does not contain any items aside from the two
// original items
// inventory -> usable mode
#include "_mod_include"
void handleClosed(object chestI, location loc);

void main()
{
    object chestI = OBJECT_SELF;
    PrintString("[pir_lostchesti] closed: " + GetName(chestI));
    handleClosed(chestI, GetLocation(chestI));
}

void handleClosed(object chestI, location loc)
{
    // check for standard or custom items
    int doConvert = TRUE;
    object moonAmulet;
    object moonBow;
    object item = GetFirstItemInInventory(chestI);
    while ( GetIsObjectValid(item) )
    {
        if (GetTag(item) == "pir_am_moon")
        {
            PrintString("[pir_lostchesti] found: pir_am_moon");
            moonAmulet = item;
        }
        else if (GetTag(item) == "pir_moonbow")
        {
            PrintString("[pir_lostchesti] found: pir_moonbow");
            moonBow = item;
        }
        else
            doConvert = FALSE;
        item = GetNextItemInInventory(chestI);
    }

    if (doConvert)
    {
        // placeable(inventory) -> placable(conversation)
        object chestP = CreateObject(OBJECT_TYPE_PLACEABLE, "pir_lostchestp", loc);
        SetName(chestP, GetName(chestI));
        // opened state
        SetLocalInt(chestP, "Opened", TRUE);
        SetLocalString(chestP, "OpenedBy", GetLocalString(chestI, "OpenedBy"));
        // standard content state
        if (GetIsObjectValid(moonAmulet))
        {
            PrintString("[pir_lostchesti] MoonAmulet=TRUE");
            SetLocalInt(chestP, "MoonAmulet", TRUE);
            ForceDestroyObject(moonAmulet, 0.0f);
        }
        else
        {
            PrintString("[pir_lostchesti] MoonAmulet=FALSE");
            SetLocalInt(chestP, "MoonAmulet", FALSE);
        }
        if (GetIsObjectValid(moonBow))
        {
            PrintString("[pir_lostchesti] MoonBow=TRUE");
            SetLocalInt(chestP, "MoonBow", TRUE);
            ForceDestroyObject(moonBow, 0.0f);
        }
        else
        {
            PrintString("[pir_lostchesti] MoonBow=FALSE");
            SetLocalInt(chestP, "MoonBow", FALSE);
        }
        PrintString("[pir_lostchesti] destroy: " + GetName(chestI));
        ForceDestroyObject(chestI, 0.0f);
    }
    else
    {
        FloatingTextStringOnCreature("Chest cannot be picked up with additional items.",
            GetNearestCreature(CREATURE_TYPE_PLAYER_CHAR, PLAYER_CHAR_IS_PC, chestI) );
    }
}

