// desc_gnome_save: saves an alt-start-location for entering PC

// noc_alt_start: checks for AltStartLocation, ports the PC to it

// desc_gnome_clear: removes the AltStartLocation when the PC leaves
// via the door, portal scroll, or respawn

const string WP_TAG = "WP_desc_gnome_inn";

void main()
{
    object pc = GetEnteringObject();
    if ( !GetIsPC(pc) )
        return;

    object dmToken = GetItemPossessedBy(pc, "dmstartingtoken");
    if (!GetIsObjectValid(dmToken)) // some PCs may have lost it in GToI before bugs fixed
        dmToken = CreateItemOnObject("dmstartingtoken", pc);

    //if ( GetLocalInt(dmToken, "AltStartLocationUsed") )
    //{
    //    PrintString("[desc_gnome_save] AltStartLocationUsed is TRUE");
    //    return;
    //}

    PrintString("[desc_gnome_save] AltStartLocation=" + WP_TAG);
    SetLocalString(dmToken, "AltStartLocation", WP_TAG);
}

