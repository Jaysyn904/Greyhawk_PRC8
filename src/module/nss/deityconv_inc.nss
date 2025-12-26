///////////////////////////////////////////////////////////////////////////////
// deityconv_inc.nss
//
// Created by: The Krit
// WoG Modification: 08/11
///////////////////////////////////////////////////////////////////////////////
//
// This file is used by the altar of worship conversation to list all deities
// available to a PC. The conversation and its associated scripts (all
// of whose names begin with "deityconv_") are based on the example for DDPP.
// It is also used to provide descriptions for the high priest conversations.
//
// (Assuming all goes well, there will be no need to modify this conversation
// nor its scripts when the pantheon changes.)
//
// (There might be more functions in here than WoG needs, but that will not
//  impact the performance of the compiled scripts.)
///////////////////////////////////////////////////////////////////////////////
//
// Call SetupDeityConversationTokens() in the middle of a conversation to
// define tokens used to talk about the deities.
//
// Call SetupDeityListTokens() in the middle of a conversation to define
// tokens used to list the deities a PC could reasonably follow.
//
///////////////////////////////////////////////////////////////////////////////
//
// Uses custom tokens #270 through 289.
// (Tokens 270-279 are for the conversations with high priests; 280-289 for the
//  Altar of Worship.)
//
//  CUSTOM270 is the deity's name.
//  CUSTOM271 is the deity's title.
//  CUSTOM272 is the deity's description.
//  CUSTOM273 is the deity's cleric's allowed domains.
//  CUSTOM274 is the deity's clerics' alignments.
//  CUSTOM275 was used for weapons.
//  CUSTOM276 is "his", "her", or the possessive of the deity's name, depending on gender.
//  CUSTOM277 is reserved for future use.
//  CUSTOM278 is reserved for future use.
//  CUSTOM279 is reserved for future use.
//
//  CUSTOM280 through CUSTOM287 hold deity names, with 288-289 held in reserve.
//  This range can be changed via the following lines:
const int TOKENLIST_START = 280;
const int TOKENLIST_LENGTH = 8;
//
///////////////////////////////////////////////////////////////////////////////


// Includes.
#include "deity_include"
#include "prc_class_const"


///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
// FUNCTION PROTOTYPES:
///////////////////////////////////////////////////////////////////////////////

// Defines tokens to allow conversations to refer to the deities.
void SetupDeityConversationTokens(int nDeity);

// Defines the list of deities that oPC can follow, and defines conversation
// tokens for the first six or seven.
//
// This will list "Lolth" for male non-clerics, even though they cannot be her
// clerics. Otherwise, for non-clerics, "can follow" means "meets all clerical
// requirements but domains". For clerics, it means "meets all clerical
// requirements".
void SetupDeityListTokens(object oPC);

// Defines conversation tokens for the next six or seven deities that the PC
// speaker can follow.
// Setting bReversed to TRUE changes "next" to "previous".
void ContinueDeityListTokens(object oPC, int bReversed=FALSE);

// Deletes the local variables used by the list of deities that oPC can follow.
void CleanupDeityList(object oPC);


///////////////////////////////////////////////////////////////////////////////
// UTILITY PROTOTYPES
///////////////////////////////////////////////////////////////////////////////


// Converts an alignment pair to a string description.
// Invalid input is treated as ALIGNMENT_NEUTRAL.
//
// Note: When I last checked, 0 was the definition of ALIGNMENT_ALL.
string AlignmentToString(int nLawChaos, int nGoodEvil);

// Converts a domain code to a string description.
// Invalid input results in "unknown".
string DomainToString(int nDomain);

// Converts a race code to a plural string description.
// Invalid input results in "unknown".
string RaceToString(int nRace);

// Converts a weapon code to a string description.
// Most descriptions begins with "the".
// Invalid input results in "an unknown weapon".
///string WeaponToString(int nWeapon);

// Converts an list of alignment codes to text, as in "lawful-good or true neutral".
string ListToStringAlign(string sList);

// Converts an list of domain codes to text, as in "animal and plant".
string ListToStringDomain(string sList);

// Converts an list of race codes to text, as in "dwarves or elves".
string ListToStringRace(string sList);



///////////////////////////////////////////////////////////////////////////////
///////////////////////////////////////////////////////////////////////////////
// FUNCTION DEFINITIONS:
///////////////////////////////////////////////////////////////////////////////



///////////////////////////////////////////////////////////////////////////////
// SetupDeityConversationTokens()
//
// Defines tokens to allow conversations to refer to the deities.
void SetupDeityConversationTokens(int nDeity)
{
    object oModule = GetModule();

    // Token 270 is the deity's name.
    SetCustomToken(270, GetDeityName(nDeity));

    // Token 271 is the deity's title.
    SetCustomToken(271, GetDeityTitle(nDeity));

    // Token 272 is the deity's description.
    SetCustomToken(272, GetDeityDescription(nDeity));

    //  Token 273 is the deity's cleric's allowed domains.
    SetCustomToken(273, ListToStringDomain(
        GetLocalString(oModule, CLERIC_DOMAIN + IntToHexString(nDeity))));

    // Token 274 is the allowed alignments for followers & clerics.
    SetCustomToken(274, ListToStringAlign(
        GetLocalString(oModule, CLERIC_ALIGNMENT + IntToHexString(nDeity))));

    //  Token 275 is no longer used.

    //  Token 276 is "his" or "her", depending on the deity's gender.
    switch ( GetDeityGender(nDeity) )
    {
        case GENDER_MALE:   SetCustomToken(276, "his"); break;
        case GENDER_FEMALE: SetCustomToken(276, "her"); break;
        default:            SetCustomToken(276, "its");
    }

    //  Tokens 277-279 are reserved for future use.

    // How a list of races could be added.
    //SetCustomToken(278, ListToStringRace(
    //    GetLocalString(GetModule(), CLERIC_RACE + IntToHexString(nDeity))));
}


///////////////////////////////////////////////////////////////////////////////
// SetupDeityListTokens()
//
// Defines the list of deities that oPC can follow, and defines conversation
// tokens for the first six or seven.
//
// This will list "Lolth" for male non-clerics, even though they cannot be her
// clerics. Otherwise, for non-clerics, "can follow" means "meets all clerical
// requirements but domains". For clerics, it means "meets all clerical
// requirements".
void SetupDeityListTokens(object oPC)
{
    object oSelf = OBJECT_SELF;
    int nTotalDeities = GetDeityCount();    // Size of pantheon.
    int nDeity = 0;             // The current deity being checked.
    int nListedDeities = 0;     // The number of deities to list.
    int bAccept = FALSE;        // To simplify the coding of acceptance conditions.
    int bIsCleric = ((GetLevelByClass(CLASS_TYPE_CLERIC, oPC) > 0) || (GetLevelByClass(CLASS_TYPE_FAVOURED_SOUL, oPC) > 0));
    int bIsFemale = GetGender(oPC) == GENDER_FEMALE;
    string sPCCode = ObjectToString(oPC);

    // Loop through the pantheon.
    while ( nDeity < nTotalDeities )
    {
        // Check nDeity's acceptance of oPC's alignment and race.
        bAccept = CheckClericAlignment(oPC, nDeity)  &&  CheckClericRace(oPC, nDeity);

        // If oPC is a cleric, perform additional checks.
        if ( bAccept  &&  bIsCleric )
            bAccept = CheckClericDomains(oPC, nDeity)  &&
                      // Special gender check for Lolth.
                      ( bIsFemale  ||  GetDeityName(nDeity) != "Lolth" );

        // Is oPC accepted?
        if ( bAccept )
        {
            // Record this deity in the list.
            SetLocalInt(oSelf, sPCCode + "_DeityList_" + IntToString(nListedDeities),
                        nDeity);
            // Record this deity's name in a token, if more are left.
            if ( nListedDeities < TOKENLIST_LENGTH )
                SetCustomToken(TOKENLIST_START + nListedDeities, GetDeityName(nDeity));
            // Increment the count.
            nListedDeities++;
        }

        // Next deity.
        nDeity++;
    }

    // Record the beginning of the list for this batch of tokens.
    SetLocalInt(oSelf, sPCCode + "_DeityList_Begin", 0);
    // Record the length of the list.
    SetLocalInt(oSelf, sPCCode + "_DeityList_Count", nListedDeities);
    // Record the number of tokens with data.
    if ( nListedDeities <= TOKENLIST_LENGTH )
        SetLocalInt(oSelf, sPCCode + "_DeityList_LastToken", nListedDeities);
    else
        // Subtract one to make room for the "More" option.
        SetLocalInt(oSelf, sPCCode + "_DeityList_LastToken", TOKENLIST_LENGTH - 1);

    // Empty any remaining tokens (just in case they show up somewhere).
    while ( nListedDeities < TOKENLIST_LENGTH )
        SetCustomToken(TOKENLIST_START + nListedDeities++, "");
}


///////////////////////////////////////////////////////////////////////////////
// ContinueDeityListTokens()
//
// Defines conversation tokens for the next six or seven deities that the PC
// speaker can follow.
// Setting bReversed to TRUE changes "next" to "previous".
//
void ContinueDeityListTokens(object oPC, int bReversed=FALSE)
{
    object oSelf = OBJECT_SELF;
    string sPCCode = ObjectToString(oPC);

    // Calculate the start entry. This is the only point at which bReversed matters.
    int nStartEntry = GetLocalInt(oSelf, sPCCode + "_DeityList_Begin");
    if ( !bReversed )
        nStartEntry += GetLocalInt(oSelf, sPCCode + "_DeityList_LastToken");
    else
    {
        nStartEntry -= TOKENLIST_LENGTH - 1; // Subtract 1 to make room for the "More" option.
        // Don't start negative.
        if ( nStartEntry < 0 )
            nStartEntry = 0;
    }

    int nStopToken = GetLocalInt(oSelf, sPCCode + "_DeityList_Count") - nStartEntry;
    int nCurrentToken = 0;

    // Cap the stop token.
    if ( nStopToken > TOKENLIST_LENGTH )
        nStopToken = TOKENLIST_LENGTH - 1;
        // Subtract 1 to make room for the "More" option.

    // Loop through the list.
    while ( nCurrentToken < nStopToken )
    {
        // Record the next deity's name in a token.
        SetCustomToken(TOKENLIST_START + nCurrentToken, GetDeityName(
            GetLocalInt(oSelf, sPCCode + "_DeityList_" + IntToString(nStartEntry + nCurrentToken)) ));

        // Next token.
        nCurrentToken++;
    }

    // Record the beginning of the list for this batch of tokens.
    SetLocalInt(oSelf, sPCCode + "_DeityList_Begin", nStartEntry);
    // Record the number of tokens with data.
    SetLocalInt(oSelf, sPCCode + "_DeityList_LastToken", nStopToken);

    // Empty any remaining tokens (just in case they show up somewhere).
    while ( nCurrentToken < TOKENLIST_LENGTH )
        SetCustomToken(TOKENLIST_START + nCurrentToken++, "");
}


///////////////////////////////////////////////////////////////////////////////
// CleanupDeityList()
//
// Deletes the local variables used by the list of deities that oPC can follow.
//
void CleanupDeityList(object oPC)
{
    object oSelf = OBJECT_SELF;
    string sPCCode = ObjectToString(oPC);

    // Clear the list of deities.
    int nListEntry = GetLocalInt(oSelf, sPCCode + "_DeityList_Count");
    while ( nListEntry-- > 0 )
        DeleteLocalInt(oSelf, sPCCode + "_DeityList_" + IntToString(nListEntry));

    // Clear the "header info".
    DeleteLocalInt(oSelf, sPCCode + "_DeityList_Begin");
    DeleteLocalInt(oSelf, sPCCode + "_DeityList_Count");
    DeleteLocalInt(oSelf, sPCCode + "_DeityList_LastToken");
}


///////////////////////////////////////////////////////////////////////////////
// UTILITIES
///////////////////////////////////////////////////////////////////////////////


///////////////////////////////////////////////////////////////////////////////
// AlignmentToString()
//
// Converts an alignment pair to a string description.
//
// Invalid input is treated as ALIGNMENT_NEUTRAL.
//
// Note: When I last checked, 0 was the definition of ALIGNMENT_ALL.
string AlignmentToString(int nLawChaos, int nGoodEvil)
{
    string sAlignment = "";

    // Start with the law/chaos descriptor.
    switch ( nLawChaos )
    {
        case ALIGNMENT_LAWFUL:  sAlignment = "lawful-";  break;
        case ALIGNMENT_CHAOTIC: sAlignment = "chaotic-"; break;
        default:                sAlignment = "neutral-";
    }

    // Add the good/evil descriptor.
    switch ( nGoodEvil )
    {
        case ALIGNMENT_GOOD: sAlignment += "good";  break;
        case ALIGNMENT_EVIL: sAlignment += "evil"; break;
        default:             sAlignment += "neutral";
    }

    // Change "neutral-neutral" to "true neutral".
    if ( sAlignment == "neutral-neutral" )
        sAlignment = "true neutral";

    // Done.
    return sAlignment;
}


///////////////////////////////////////////////////////////////////////////////
// DomainToString()
//
// Converts a domain code to a string description.
//
// Invalid input results in "unknown".
string DomainToString(int nDomain)
{
    switch ( nDomain )
    {
        case DOMAIN_AIR:         return "air";
        case DOMAIN_ANIMAL:      return "animal";
        case DOMAIN_CHAOS:       return "chaos";
        case DOMAIN_DEATH:       return "death";
        case DOMAIN_DESTRUCTION: return "destruction";
        case DOMAIN_EARTH:       return "earth";
        case DOMAIN_EVIL:        return "evil";
        case DOMAIN_FIRE:        return "fire";
        case DOMAIN_GOOD:        return "good";
        case DOMAIN_HEALING:     return "healing";
        case DOMAIN_KNOWLEDGE:   return "knowledge";
        case DOMAIN_LAW:         return "law";
        case DOMAIN_LUCK:        return "luck";
        case DOMAIN_MAGIC:       return "magic";
        case DOMAIN_PLANT:       return "plant";
        case DOMAIN_PROTECTION:  return "protection";
        case DOMAIN_STRENGTH:    return "strength";
        case DOMAIN_SUN:         return "sun";
        case DOMAIN_TRAVEL:      return "travel";
        case DOMAIN_TRICKERY:    return "trickery";
        case DOMAIN_WAR:         return "war";
        case DOMAIN_WATER:       return "water";
    }

    // Default.
    return "unknown";
}


///////////////////////////////////////////////////////////////////////////////
// RaceToString()
//
// Converts a race code to a plural string description.
//
// Invalid input results in "unknown".
string RaceToString(int nRace)
{
    switch ( nRace )
    {
        case RACIAL_TYPE_ABERRATION:         return "aberrations";
        case RACIAL_TYPE_ANIMAL:             return "animals";
        case RACIAL_TYPE_BEAST:              return "beasts";
        case RACIAL_TYPE_CONSTRUCT:          return "constructs";
        case RACIAL_TYPE_DRAGON:             return "dragons";
        case RACIAL_TYPE_DWARF:              return "dwarves";
        case RACIAL_TYPE_ELEMENTAL:          return "elementals";
        case RACIAL_TYPE_ELF:                return "elves";
        case RACIAL_TYPE_FEY:                return "fey";
        case RACIAL_TYPE_GIANT:              return "giants";
        case RACIAL_TYPE_GNOME:              return "gnomes";
        case RACIAL_TYPE_HALFELF:            return "half-elves";
        case RACIAL_TYPE_HALFLING:           return "halflings";
        case RACIAL_TYPE_HALFORC:            return "half-orcs";
        case RACIAL_TYPE_HUMAN:              return "humans";
        case RACIAL_TYPE_HUMANOID_GOBLINOID: return "goblinoids";
        case RACIAL_TYPE_HUMANOID_MONSTROUS: return "monstrous humanoids";
        case RACIAL_TYPE_HUMANOID_ORC:       return "orcs";
        case RACIAL_TYPE_HUMANOID_REPTILIAN: return "reptilian humanoids";
        case RACIAL_TYPE_MAGICAL_BEAST:      return "magical beasts";
        case RACIAL_TYPE_OOZE:               return "oozes";
        case RACIAL_TYPE_OUTSIDER:           return "outsiders";
        case RACIAL_TYPE_SHAPECHANGER:       return "shapechangers";
        case RACIAL_TYPE_UNDEAD:             return "undead";
        case RACIAL_TYPE_VERMIN:             return "vermin";
    }

    // Default.
    return "unknown";
}


///////////////////////////////////////////////////////////////////////////////
// WeaponToString()
//
// Converts a weapon code to a string description.
// Most descriptions begins with "the".
//
// Invalid input results in "an unknown weapon".
/*
string WeaponToString(int nWeapon)
{
    switch ( nWeapon )
    {
        case WEAPON_BASTARDSWORD:   return "the bastard sword";
        case WEAPON_BATTLEAXE:      return "the battleaxe";
        case WEAPON_CLUB:           return "the club";
        case WEAPON_DAGGER:         return "the dagger";
        case WEAPON_DART:           return "darts";
        case WEAPON_DIREMACE:       return "the dire mace";
        case WEAPON_DOUBLEAXE:      return "the double axe";
        case WEAPON_DWARVENWARAXE:  return "the dwarven waraxe";
        case WEAPON_GREATAXE:       return "the greataxe";
        case WEAPON_GREATSWORD:     return "the greatsword";
        case WEAPON_HALBERD:        return "the halberd";
        case WEAPON_HANDAXE:        return "the handaxe";
        case WEAPON_HEAVYCROSSBOW:  return "the heavy crossbow";
        case WEAPON_HEAVYFLAIL:     return "the heavy flail";
        case WEAPON_KAMA:           return "the kama";
        case WEAPON_KATANA:         return "the katana";
        case WEAPON_KUKRI:          return "the kukri";
        case WEAPON_LIGHTCROSSBOW:  return "the light crossbow";
        case WEAPON_LIGHTFLAIL:     return "the light flail";
        case WEAPON_LIGHTHAMMER:    return "the light hammer";
        case WEAPON_MACE:           return "the mace";
        case WEAPON_LONGBOW:        return "the longbow";
        case WEAPON_LONGSWORD:      return "the longsword";
        case WEAPON_MAGICSTAFF:     return "the magic staff";
        case WEAPON_MORNINGSTAR:    return "the morningstar";
        case WEAPON_QUARTERSTAFF:   return "the quarterstaff";
        case WEAPON_RAPIER:         return "the rapier";
        case WEAPON_SCIMITAR:       return "the scimitar";
        case WEAPON_SCYTHE:         return "the scythe";
        case WEAPON_SHORTBOW:       return "the shortbow";
        case WEAPON_SPEAR:          return "the spear";
        case WEAPON_SHORTSWORD:     return "the short sword";
        case WEAPON_SHURIKEN:       return "shurikens";
        case WEAPON_SICKLE:         return "the sickle";
        case WEAPON_SLING:          return "the sling";
        case WEAPON_THROWINGAXE:    return "throwing axes";
        case WEAPON_TRIDENT:        return "the trident";
        case WEAPON_TWOBLADEDSWORD: return "the two-bladed sword";
        case WEAPON_UNARMEDSTRIKE:  return "unarmed fighting";
        case WEAPON_WARHAMMER:      return "the warhammer";
        case WEAPON_WHIP:           return "the whip";

        // CEP Weapons
        case WEAPON_DOUBLESCIMITAR: return "the double scimitar";
        case WEAPON_FALCHION:       return "the falchion";
        case WEAPON_GOAD:           return "the goad";
        case WEAPON_HEAVYMACE:      return "the heavy mace";
        case WEAPON_HEAVYPICK:      return "the heavy pick";
        case WEAPON_KATAR:          return "the katar";
        case WEAPON_LIGHTPICK:      return "the light pick";
        case WEAPON_MAUL:           return "the maul";
        case WEAPON_NUNCHAKU:       return "the nunchaku";
        case WEAPON_SAI:            return "the sai";
        case WEAPON_SAP:            return "the sap";
        case WEAPON_WINDFIREWHEEL:  return "the wind-fire wheel";
    }

    // Default.
    return "an unknown weapon";
}
*/


///////////////////////////////////////////////////////////////////////////////
// ListToStringAlign()
//
// Converts an list of alignment codes to text, as in "lawful-good or true neutral".
string ListToStringAlign(string sList)
{
    string sText = "";      // The text to be returned.
    string sCurrent = "";   // Holds the text for a single entry as we go through the list.

    // Check for no list entries.
    if ( sList == "" )
        // No list means no text.
        return "";

    // Convert the first list entry.
    sText = AlignmentToString( StringToInt(GetStringLeft(sList, 10)),
                               StringToInt(GetSubString(sList, 10, 10)) );

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 20);

    // Check for no second list entry.
    if ( sList == "" )
        // Return what we have.
        return sText;

    // Convert the second list entry.
    sCurrent = AlignmentToString( StringToInt(GetStringLeft(sList, 10)),
                                  StringToInt(GetSubString(sList, 10, 10)) );

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 20);

    // Check for more list entries.
    if ( sList != "" )
        // This list needs commas.
        sText += ",";

    // Loop through remaining list entries.
    while ( sList != "" )
    {
        // Append the most recent entry to sText.
        sText += " " + sCurrent + ",";

        // Convert the next list entry.
        sCurrent = AlignmentToString( StringToInt(GetStringLeft(sList, 10)),
                                      StringToInt(GetSubString(sList, 10, 10)) );

        // Advance to the next list entry.
        sList = GetStringRight(sList, GetStringLength(sList) - 20);
    }

    // Add the conjunction and return.
    return sText + " or " + sCurrent;
}


///////////////////////////////////////////////////////////////////////////////
// ListToStringDomain()
//
// Converts an list of domain codes to text, as in "animal and plant".
string ListToStringDomain(string sList)
{
    string sText = "";      // The text to be returned.
    string sCurrent = "";   // Holds the text for a single entry as we go through the list.

    // Check for no list entries.
    if ( sList == "" )
        // No list means no text.
        return "";

    // Convert the first list entry.
    sText = DomainToString( StringToInt(GetStringLeft(sList, 10)) );

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 10);

    // Check for no second list entry.
    if ( sList == "" )
        // Return what we have.
        return sText;

    // Convert the second list entry.
    sCurrent = DomainToString( StringToInt(GetStringLeft(sList, 10)) );
    // Check for a doubled domain. (Often done when a deity only has one NWN domain.)
    if ( sCurrent == sText )
        sCurrent = "any single other domain";

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 10);

    // Check for more list entries.
    if ( sList != "" )
        // This list needs commas.
        sText += ",";

    // Loop through remaining list entries.
    while ( sList != "" )
    {
        // Append the most recent entry to sText.
        sText += " " + sCurrent + ",";

        // Convert the next list entry.
        sCurrent = DomainToString( StringToInt(GetStringLeft(sList, 10)) );

        // Advance to the next list entry.
        sList = GetStringRight(sList, GetStringLength(sList) - 10);
    }

    // Add the conjunction and return.
    return sText + " and " + sCurrent;
}


///////////////////////////////////////////////////////////////////////////////
// ListToStringRace()
//
// Converts an list of race codes to text, as in "dwarves or elves".
string ListToStringRace(string sList)
{
    string sText = "";      // The text to be returned.
    string sCurrent = "";   // Holds the text for a single entry as we go through the list.

    // Check for no list entries.
    if ( sList == "" )
        // No list means no text.
        return "";

    // Convert the first list entry.
    sText = RaceToString( StringToInt(GetStringLeft(sList, 10)) );

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 10);

    // Check for no second list entry.
    if ( sList == "" )
        // Return what we have.
        return sText;

    // Convert the second list entry.
    sCurrent = RaceToString( StringToInt(GetStringLeft(sList, 10)) );

    // Advance to the next list entry.
    sList = GetStringRight(sList, GetStringLength(sList) - 10);

    // Check for more list entries.
    if ( sList != "" )
        // This list needs commas.
        sText += ",";

    // Loop through remaining list entries.
    while ( sList != "" )
    {
        // Append the most recent entry to sText.
        sText += " " + sCurrent + ",";

        // Convert the next list entry.
        sCurrent = RaceToString( StringToInt(GetStringLeft(sList, 10)) );

        // Advance to the next list entry.
        sList = GetStringRight(sList, GetStringLength(sList) - 10);
    }

    // Add the conjunction and return.
    return sText + " or " + sCurrent;
}

//: void main (){}
