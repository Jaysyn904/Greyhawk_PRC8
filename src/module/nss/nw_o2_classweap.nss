//::///////////////////////////////////////////////
//:: Weapon Spawn Script for Martial Classes
//:: Copyright (c) 2001 Bioware Corp.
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
//:://////////////////////////////////////////////
//:: Modified for World of Greyhawk: March 2018
//     * Party-aware
//     * Add dwarven waraxe, trident, whip
//     * If multiple weapon-specific feats, choose randomly (instead of first found)
//     * If no weapon-specific feats, factor in exotic proficiency
//     * Minor (yet extensive) code simplification
//:://////////////////////////////////////////////

#include "NW_O2_CONINCLUDE"


void main()
{
    object oContainer = OBJECT_SELF;

    object oLastOpener = GetLastOpener();
    if ( !GetIsObjectValid(oLastOpener) )
        return; // abort treasure if no one opened the container

    // Spawn treasure only once.
    if ( GetLocalInt(oContainer, "NW_L_OPENONCE") )
        return;
    SetLocalInt(oContainer, "NW_L_OPENONCE", TRUE);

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
        CreateSpecificWizardWeaponByHD(oContainer, iLevel);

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

