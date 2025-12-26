//::///////////////////////////////////////////////
//:: Weapon Spawn Script for Martial Classes
//   This script exists to change (compared to nw_o2_classweap) the weapon
//   spawned for a wizard without weapon focus feats.
//:://////////////////////////////////////////////
/*
    Spawns in a magical SPECIFIC weapon suited for that class.
    Will spawn in either a generic or specific, depending on the
    value.

    NOTE: Only works on containers
*/
//:://////////////////////////////////////////////
//:: Created By:   Andrew, Brent
//:: Created On:   February 2002
//:://////////////////////////////////////////////

#include "NW_O2_CONINCLUDE"

// This is the changed wizard weapon table.
void CreateWizardWeapon2(object oTarget, int nHD)
{
    string sItem = "";

    switch ( GetRangeCat(nHD) )
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "X0_WMGMRD007";
            break;

        case 3:     // * 800 - 10000
            switch (Random(6))
            {
                case 0: sItem = "X0_WMGMRD007"; break;
                case 1: sItem = "NW_WMGWN002"; break;
                case 2: sItem = "NW_WMGMRD003"; break;
                case 3: sItem = "NW_WMGWN003"; break;
                case 4: sItem = "NW_WMGWN011"; break;
                case 5: sItem = "nw_wmgmrd006"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(6))
            {
                case 0: sItem = "X0_WMGMRD007"; break;
                case 1: sItem = "NW_WMGWN002"; break;
                case 2: sItem = "NW_WMGMRD003"; break;
                case 3: sItem = "NW_WMGWN003"; break;
                case 4: sItem = "NW_WMGWN011"; break;
                case 5: sItem = "nw_wmgmrd006"; break;
            }

        case 5:     // * 8000 - 25000
            switch (Random(8))
            {
                case 0: sItem = "NW_WMGMRD004"; break;
                case 1: sItem = "NW_WMGMRD005"; break;
                case 2: sItem = "NW_WMGST002"; break;
                case 3: sItem = "NW_WDBMQS009"; break;
                case 4: sItem = "wandofpolymorph"; break;
                case 5: sItem = "wandofnegation"; break;
                case 6: sItem = "NW_WBWMXL007"; break;
                case 7: sItem = "wandoffrost"; break;
            }

        default:
            switch (Random(2))
            {
                case 0: sItem = "NW_WBWMXL004"; break;
                case 1: sItem = "X2_IT_WMGRD001"; break;
            }

    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void main()
{
    object oContainer = OBJECT_SELF;

    object oLastOpener = GetLastOpener();
    if ( !GetIsObjectValid(oLastOpener) )
        return; // abort treasure if no one opened the container

    // Spawn treasure only once.
    if ( GetLocalInt(OBJECT_SELF, "NW_L_OPENONCE") )
        return;
    SetLocalInt(OBJECT_SELF, "NW_L_OPENONCE", TRUE);

    ShoutDisturbed();

    // Choose the weapon type to create.
    string sCode = ChoosePreferenceForParty(oLastOpener);
    string sItem = GetSubString(sCode, 0, 3);
    string sLevel = GetSubString(sCode, 3, 2);
    int iLevel = StringToInt(sLevel);
    if ( iLevel < 1 )
        iLevel = 1;

    // Generate treasure.
    if ( sItem == "DRU" )
        CreateSpecificDruidWeaponByHD(oContainer, iLevel);

    else if ( sItem == "MNK" )
        CreateSpecificMonkWeaponByHD(oContainer, iLevel);

    else if ( sItem == "WIZ" )
        CreateWizardWeapon2(oContainer, iLevel);

    else if ( sItem == "EXT" )
        CreateSpecificExoticByHD(oContainer, iLevel);

    else {
        // Use the specific base item.
        switch ( StringToInt(sItem) )
        {
            case BASE_ITEM_BASTARDSWORD:    CreateBastardSword(oContainer, iLevel); break;
            case BASE_ITEM_BATTLEAXE:       CreateBattleAxe(oContainer, iLevel);    break;
            case BASE_ITEM_CLUB:            CreateClub(oContainer, iLevel);         break;
            case BASE_ITEM_DAGGER:          CreateDagger(oContainer, iLevel);       break;
            case BASE_ITEM_DART:            CreateDart(oContainer, iLevel);         break;
            case BASE_ITEM_DIREMACE:        CreateDireMace(oContainer, iLevel);     break;
            case BASE_ITEM_DOUBLEAXE:       CreateDoubleAxe(oContainer, iLevel);    break;
            case BASE_ITEM_DWARVENWARAXE:   CreateDwarfAxe(oContainer, iLevel);     break;
            case BASE_ITEM_GREATAXE:        CreateGreatAxe(oContainer, iLevel);     break;
            case BASE_ITEM_GREATSWORD:      CreateGreatSword(oContainer, iLevel);   break;
            case BASE_ITEM_HALBERD:         CreateHalberd(oContainer, iLevel);      break;
            case BASE_ITEM_HANDAXE:         CreateHandAxe(oContainer, iLevel);      break;
            case BASE_ITEM_HEAVYCROSSBOW:   CreateHeavyCrossbow(oContainer, iLevel);break;
            case BASE_ITEM_HEAVYFLAIL:      CreateHeavyFlail(oContainer, iLevel);   break;
            case BASE_ITEM_KAMA:            CreateKama(oContainer, iLevel);         break;
            case BASE_ITEM_KATANA:          CreateKatana(oContainer, iLevel);       break;
            case BASE_ITEM_KUKRI:           CreateKukri(oContainer, iLevel);        break;
            case BASE_ITEM_LIGHTCROSSBOW:   CreateLightCrossbow(oContainer, iLevel);break;
            case BASE_ITEM_LIGHTFLAIL:      CreateLightFlail(oContainer, iLevel);   break;
            case BASE_ITEM_LIGHTHAMMER:     CreateLightHammer(oContainer, iLevel);  break;
            case BASE_ITEM_LONGBOW:         CreateLongbow(oContainer, iLevel);      break;
            case BASE_ITEM_LONGSWORD:       CreateLongSword(oContainer, iLevel);    break;
            case BASE_ITEM_LIGHTMACE:       CreateLightMace(oContainer, iLevel);    break;
            case BASE_ITEM_MORNINGSTAR:     CreateMorningstar(oContainer, iLevel);  break;
            case BASE_ITEM_QUARTERSTAFF:    CreateStaff(oContainer, iLevel);        break;
            case BASE_ITEM_RAPIER:          CreateRapier(oContainer, iLevel);       break;
            case BASE_ITEM_SCIMITAR:        CreateScimitar(oContainer, iLevel);     break;
            case BASE_ITEM_SCYTHE:          CreateScythe(oContainer, iLevel);       break;
            case BASE_ITEM_SHORTBOW:        CreateShortbow(oContainer, iLevel);     break;
            case BASE_ITEM_SHORTSWORD:      CreateShortsword(oContainer, iLevel);   break;
            case BASE_ITEM_SHURIKEN:        CreateShuriken(oContainer, iLevel);     break;
            case BASE_ITEM_SICKLE:          CreateSickle(oContainer, iLevel);       break;
            case BASE_ITEM_SLING:           CreateSling(oContainer, iLevel);        break;
            case BASE_ITEM_SHORTSPEAR:      CreateSpear(oContainer, iLevel);        break;
            case BASE_ITEM_THROWINGAXE:     CreateThrowingAxe(oContainer, iLevel);  break;
            case BASE_ITEM_TRIDENT:         CreateTrident(oContainer, iLevel);      break;
            case BASE_ITEM_TWOBLADEDSWORD:  CreateTwoBladedSword(oContainer,iLevel);break;
            case BASE_ITEM_WARHAMMER:       CreateWarhammer(oContainer, iLevel);    break;
            case BASE_ITEM_WHIP:            CreateWhip(oContainer, iLevel);         break;
            default:                        CreateDagger(oContainer, iLevel);
        }
    }
}

