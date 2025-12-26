// simple script that generates a random melee weapon, with small
// chance for minor magical properties:
// light, keen or massive crit, +1 AB, or +1 enhancement

void addCritProp(object wpn, int blunt)
{
    itemproperty prop;
    if (blunt)
    {
        prop = ItemPropertyMassiveCritical(IP_CONST_DAMAGEBONUS_1d8);
        PrintString("[noc_skelfighter] weapon: " + GetName(wpn) + " got massive critical 1d8");
    }
    else
    {
        prop = ItemPropertyKeen();
        PrintString("[noc_skelfighter] weapon: " + GetName(wpn) + " got keen");
    }
    AddItemProperty(DURATION_TYPE_PERMANENT, prop, wpn);
}

void addEnhanceProp(object wpn)
{
    itemproperty prop;
    if (d4() == 1)  // 25%
    {
        prop = ItemPropertyEnhancementBonus(1);
        PrintString("[noc_skelfighter] weapon: " + GetName(wpn) + " got +1 enhancement");
    }
    else // 75%
    {
        prop = ItemPropertyAttackBonus(1);
        PrintString("[noc_skelfighter] weapon: " + GetName(wpn) + " got +1 attack bonus");
    }
    AddItemProperty(DURATION_TYPE_PERMANENT, prop, wpn);
}
void addLightProp(object wpn)
{
    itemproperty prop = ItemPropertyLight(IP_CONST_LIGHTBRIGHTNESS_NORMAL,IP_CONST_LIGHTCOLOR_GREEN);
    AddItemProperty(DURATION_TYPE_PERMANENT, prop, wpn);
    PrintString("[noc_skelfighter] weapon: " + GetName(wpn) + " got normal green light");
}

// create random weapon, some chance for minor magical props
object CreateMyRandomWeapon()
{
    int n = Random(20);
    string resref = "nw_waxbt001"; // battle axe
    int blunt = FALSE;
    switch(n)
    {
        case 0:
        case 1:
            resref = "nw_wblhw001"; blunt = TRUE; break; //warhammer
        case 2:
        case 3:
            resref = "nw_wswls001"; break; // longsword
        case 4:
        case 5:
            resref = "nw_wswsc001"; break; // scimitar
        case 6:
        case 7:
            resref = "nw_waxbt001"; break; // battle axe
        case 8:
        case 9:
            resref = "nw_wswrp001"; break; // rapier
        case 10:
        case 11:
            resref = "nw_wblml001"; blunt = TRUE; break; // mace
        case 12:
            resref = "nw_wswka001"; break; // katana
        case 13:
            resref = "nw_wswbs001"; break; // bastard sword
        case 14:
            resref = "zep_wpnbsw_001"; break; // celtic bastard sword
        case 15:
            resref = "nw_waxgr001"; break; // greataxe
        case 16:
            resref = "nw_wswgs001"; break; // greatsword
        case 17:
            resref = "zep_xblma_001"; blunt = TRUE; break; // maul (CEP)
        case 18:
            resref = "zep_falchion"; break; // falchion (CEP)
        case 19:
            resref = "crpi_shortspear"; break;
    }

    object ret = CreateItemOnObject(resref);
    if ( GetIsObjectValid(ret) )
        PrintString("[noc_skelfighter] weapon: " + GetName(ret) + "," + resref);
    else
        PrintString("[noc_skelfighter] failed to create weapon: " + resref);

    int rate = 3 + GetHitDice(OBJECT_SELF);

    // small chance for a minor enhancement
    if (d100() <= 20) // 20% chance for light ~ modest increase in value
        addLightProp(ret);
    if (d100() <= rate) // chance for keen or massive crit
        addCritProp(ret, blunt);
    if (d100() <= rate) // chance for +1 attack bonus, 1/4 are +1 enhancement
        addEnhanceProp(ret);
    return ret;
}


void main()
{
    ExecuteScript("nw_c2_default9", OBJECT_SELF);

    object wpn = CreateMyRandomWeapon();
    SetDroppableFlag(wpn, TRUE);
    AssignCommand(OBJECT_SELF, ActionEquipItem(wpn, INVENTORY_SLOT_RIGHTHAND));
}


