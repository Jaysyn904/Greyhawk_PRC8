//::///////////////////////////////////////////////
//:: wog_O2_treasure.nss
//:://////////////////////////////////////////////
/*
  This file has the treasure tables used by the
  original (nw_o2_*) treasure system.
  The logic for deciding which table to use is
  still in nw_o2_coninclude.

  The key criterion for putting a function in this file is whether or not
  the function lists ResRefs. The treasure functions without ResRefs are
  probably part of the logic for deciding which table to use.
*/

#include "crp_inc_control"

// * ---------
// * CONSTANTS
// * ---------

// * tweaking constants

    // * SIX LEVEL RANGES
    const int RANGE_1_MIN = 0;
    const int RANGE_1_MAX = 5;
    const int RANGE_2_MIN = 6;
    const int RANGE_2_MAX = 8;

    const int RANGE_3_MIN = 9;
    const int RANGE_3_MAX = 10;

    const int RANGE_4_MIN = 11;
    const int RANGE_4_MAX = 13;

    const int RANGE_5_MIN = 14;
    const int RANGE_5_MAX = 16;

    const int RANGE_6_MIN = 17;
    const int RANGE_6_MAX = 100;

// * JUMP_LEVEL is used in a Specific item function
// * in the case where a generic item is called for within that function
// * it will create a generic item by adding JUMP_LEVEL to the character's
// * hit die for the purposes of the treasure evaluation.
// * May 2002: Lowered JUMP_LEVEL from 3 to 2
const int JUMP_LEVEL = 2;


//* Declarations
void CreateGenericExotic(object oTarget, object oAdventurer, int nModifier = 0);
void CreateGenericMonkWeapon(object oTarget, object oAdventurer, int nModifier = 0);
void CreateSpecificMonkWeapon(object oTarget, object oAdventurer, int nModifier = 0);
void CreateGenericDruidWeapon(object oTarget, object oAdventurer, int nModifier = 0);
void CreateSpecificDruidWeapon(object oTarget, object oAdventurer, int nModifier = 0);
void CreateGenericWizardWeapon(object oTarget, object oAdventurer, int nModifier = 0);
void CreateSpecificWizardWeapon(object oTarget, object oAdventurer, int nModifier = 0);


// *
// * IMPLEMENTATION
// *

// * Comment the speakstring in to debug treasure generation
void dbSpeak(string s)
{
//   SpeakString(s);
}

//* made this function to help with debugging
void dbCreateItemOnObject(string sItemTemplate, object oTarget = OBJECT_SELF, int nStackSize = 1)
{
/*
    if (sItemTemplate == "")
    {
        PrintString("blank item passed into dbCreateItemOnObject. Please report as bug to Brent.");
    }
    dbSpeak(sItemTemplate);
*/
    //sItemTemplate = GetStringLowerCase

    if (nStackSize == 1)
    {
        // * checks to see if this is a throwing item and if it is
        // * it creates more

        string sRoot = GetSubString(sItemTemplate, 0, 6);
        //dbSpeak("ROOT: " + sRoot);
        if (GetStringLowerCase(sRoot) == "nw_wth")
        {
            nStackSize = Random(30) + 1;
        }
    }
    object oItem = CreateItemOnObject(sItemTemplate, oTarget, nStackSize);
/*
    if (GetIsObjectValid(oItem) == FALSE && sItemTemplate != "NW_IT_GOLD001")
    {

        // * check to see if item is there in a stack, if not give warning
        if (GetIsObjectValid(GetItemPossessedBy(oTarget, GetStringUpperCase(sItemTemplate))) == FALSE &&
            GetIsObjectValid(GetItemPossessedBy(oTarget, GetStringLowerCase(sItemTemplate))) == FALSE)
        {
            PrintString("**DESIGN***");
            PrintString("******" + sItemTemplate + " is an invalid item template. Please report as bug to Brent.");
            PrintString("*******");
        }
    }
*/
}

// *
// * GET FUNCTIONS
// *

//::///////////////////////////////////////////////
//:: GetRange
//:: Copyright (c) 2002 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Returns true if nHD matches the correct
    level range for the indicated nCategory.
    (i.e., First to Fourth level characters
    are considered Range1)

    This is largely obsoleted by GetRangeCat, but
    it would take time to convert existing code.
*/
//:://////////////////////////////////////////////
//:: Created By:  Brent
//:: Created On:
//:://////////////////////////////////////////////
int GetRange(int nCategory, int nHD)
{
    int nMin = 0; int nMax = 0;
    switch (nCategory)
    {
        case 6: nMin = RANGE_6_MIN; nMax = RANGE_6_MAX; break;
        case 5: nMin = RANGE_5_MIN; nMax = RANGE_5_MAX; break;
        case 4: nMin = RANGE_4_MIN; nMax = RANGE_4_MAX; break;
        case 3: nMin = RANGE_3_MIN; nMax = RANGE_3_MAX; break;
        case 2: nMin = RANGE_2_MIN; nMax = RANGE_2_MAX; break;
        case 1: nMin = RANGE_1_MIN; nMax = RANGE_1_MAX; break;
    }

   //dbSpeak("nMin = " + IntToString(nMin));
   //dbSpeak("nMax = " + IntToString(nMax));
   //dbSpeak("GetRange.nHD = " + IntToString(nHD));
   if (nHD >= nMin && nHD <= nMax)
   {
    return TRUE;
   }

  return FALSE;

}

// Returns the category that matches the specified number of hit dice. That is,
// GetRange(GetRangeCat(x), x) is always TRUE (assuming consistent range defs).
//
// Category 1 includes the lowest levels. Higher categories include higher
// levels. This function will always return a positive integer, but makes
// no claims as to the highest category. (So if you handle categories 1-6, you
// should assume other values are also category 6--i.e. treat the default as 6.)
// (However, new categories cannot be added while GetRange is still used.)
int GetRangeCat(int nHD);
// Created: March 2018
// Created By: The Krit, for WoG
int GetRangeCat(int nHD)
{
    if ( nHD <= RANGE_1_MAX )
        return 1;

    if ( nHD <= RANGE_2_MAX )
        return 2;

    if ( nHD <= RANGE_3_MAX )
        return 3;

    if ( nHD <= RANGE_4_MAX )
        return 4;

    if ( nHD <= RANGE_5_MAX )
        return 5;

    if ( nHD <= RANGE_6_MAX )
        return 6;

    // BioWare defined a max for range 6. Even though it's an unreachable max,
    // might as well take this to its logical conclusion.
    return 7;
}


//:://////////////////////////////////////////////
// *
// * TREASURE GENERATION FUNCTIONS
// *
//:://////////////////////////////////////////////


    // *
    // * Non-Scaling Treasure
    // *
    void CreateBook(object oTarget)
    {
        int nBook1 = Random(31) + 1;
        string sRes = "NW_IT_BOOK01";

        if (nBook1 < 10)
        {
            sRes = "NW_IT_BOOK00" + IntToString(nBook1);
        }
        else
        {
            sRes = "NW_IT_BOOK0" + IntToString(nBook1);
        }
        //dbSpeak("Create book");
        dbCreateItemOnObject(sRes, oTarget);
    }

    void CreateAnimalPart(object oTarget)
    {

        string sRes = "";
        int nResult = Random(3) + 1;
        switch (nResult)
        {
            case 1: sRes = "NW_IT_MSMLMISC20"; break;
            case 2: sRes = "NW_IT_MMIDMISC05"; break;
            case 3: sRes = "NW_IT_MMIDMISC06"; break;
        }
        //dbSpeak("animal");
        dbCreateItemOnObject(sRes, oTarget);
    }

    void CreateJunk(object oTarget)
    {
        string sRes = "NW_IT_TORCH001";
        int NUM_ITEMS = 6;
        int nResult = Random(NUM_ITEMS) + 1;
        int nKit = 0;
        switch (nResult)
        {
            case 1: sRes = "NW_IT_MPOTION021"; break; //ale
            case 2: sRes = "NW_IT_MPOTION021"; break;   // ale
            case 3: sRes = "NW_IT_MPOTION023"; break; // wine
            case 4: sRes = "NW_IT_MPOTION021"; break; // ale
            case 5: sRes = "NW_IT_MPOTION022"; break; // spirits
            case 6: sRes = "NW_IT_TORCH001"; break; //torch
        }
        //dbSpeak("CreateJunk");
        dbCreateItemOnObject(sRes, oTarget);
    }
    // *
    // * Scaling Treasure
    // *

    // Split out from CreateGold, this handles the scaling by level of the PC.
    // This is further scaled by fMultiplier (normally set based upon high,
    // medium, or low treasure).
    void CreateGoldByHD(object oTarget, int nHD, float fMultiplier)
    {
        int nAmount = 0;

        if (GetRange(1, nHD))
            nAmount = d10();
        else if (GetRange(2, nHD))
            nAmount = d20();
        else if (GetRange(3, nHD))
            nAmount = d20(2);
        else if (GetRange(4, nHD))
            nAmount = d20(5);
        else if (GetRange(5, nHD))
            nAmount = d20(8);
        else if (GetRange(6, nHD))
            nAmount = d20(10);

        // * always at least 1gp is created
        nAmount = FloatToInt(nAmount * fMultiplier);
        if (nAmount <= 0)
        {
            nAmount = 1;
        }
        //dbSpeak("gold");
        dbCreateItemOnObject("NW_IT_GOLD001", oTarget, nAmount);
    }
    void CreateGem(object oTarget, object oAdventurer, int nTreasureType, int nModifier = 0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;

        //CRP CODE ADDITION
        if(CRP_USE_GEMS)
        {
            string sGem = "crpi_o_malachite";
            if (GetRange(1, nHD))
            {
                int nRandom = Random(6) + 1;
                switch (nRandom)
                {
                    case 1: sGem = "crpi_o_malachite";      break;
                    case 2: sGem = "crpi_o_obsidian";       break;
                    case 3: sGem = "crpi_o_quartz";         break;
                    case 4: sGem = "crpi_o_rhodochro";      break;
                    case 5: sGem = "crpi_o_tigereye";       break;
                    case 6: sGem = "crpi_o_turquoise";      break;
                }
            }
            else if (GetRange(2, nHD)) // 50 GP Avg; 100 gp Max
            {
                int nRandom = Random(15) + 1;
                switch (nRandom)
                {
                    case 1: sGem = "crpi_s_bloodston";      break;
                    case 2: sGem = "crpi_s_carnelian";      break;
                    case 3: sGem = "crpi_s_chalcedon";      break;
                    case 4: sGem = "crpi_s_chrysopra";      break;
                    case 5: sGem = "crpi_s_citrine";        break;
                    case 6: sGem = "crpi_s_jasper";         break;
                    case 7: sGem = "crpi_s_moonstone";      break;
                    case 8: sGem = "crpi_s_onyx";           break;
                    case 9: sGem = "crpi_s_rockcryst";      break;
                    case 10: sGem = "crpi_s_sardonyx";      break;
                    case 11: sGem = "crpi_s_starrose";      break;
                    case 12: sGem = "crpi_s_zircon";        break;
                    case 13: sGem = "crpi_f_alexandri";     break;
                    case 14: sGem = "crpi_f_amber";         break;
                    case 15: sGem = "crpi_o_malachite";     break;
                }
            }
            else if (GetRange(3, nHD))  // 100GP Avg; 500 gp max
            {
                int nRandom = Random(13) + 1;
                switch (nRandom)
                {
                    case 1: sGem = "crpi_s_bloodston";   break;
                    case 2: sGem = "crpi_s_jasper";      break;
                    case 3: sGem = "crpi_f_alexandri";      break;
                    case 4: sGem = "crpi_f_amber";      break;
                    case 5: sGem = "crpi_f_amethyst";      break;
                    case 6: sGem = "crpi_f_chrysober";      break;
                    case 7: sGem = "crpi_f_coral";      break;
                    case 8: sGem = "crpi_f_jade";      break;
                    case 9: sGem = "crpi_f_jet";      break;
                    case 10: sGem = "crpi_f_pearl";      break;
                    case 11: sGem = "crpi_f_tourmalin";      break;
                    case 12: sGem = "crpi_p_garnet";     break;
                    case 13: sGem = "crpi_p_topaz";      break;
                }

            }
            else if (GetRange(4, nHD))  // 100 gp - 500 gp Avg.
            {
                int nRandom = d12();
                switch (nRandom)
                {
                    case 1: sGem = "crpi_f_alexandri";      break;
                    case 2: sGem = "crpi_f_amethyst";      break;
                    case 3: sGem = "crpi_f_jade";      break;
                    case 4: sGem = "crpi_f_jet";      break;
                    case 5: sGem = "crpi_f_pearl";      break;
                    case 6: sGem = "crpi_f_tourmalin";      break;
                    case 7: sGem = "crpi_p_aquamarin";      break;
                    case 8: sGem = "crpi_p_blackperl";      break;
                    case 9: sGem = "crpi_p_garnet";      break;
                    case 10: sGem = "crpi_p_peridot";      break;
                    case 11: sGem = "crpi_p_spinel";      break;
                    case 12: sGem = "crpi_p_topaz";      break;
                }
            }
            else if (GetRange(5, nHD))  // 500 gp avg; 1000 gp max
            {
                int nRandom = d8();
                switch (nRandom)
                {
                    case 1: sGem = "crpi_p_aquamarin";      break;
                    case 2: sGem = "crpi_p_blackperl";      break;
                    case 3: sGem = "crpi_p_garnet";      break;
                    case 4: sGem = "crpi_p_peridot";      break;
                    case 5: sGem = "crpi_p_spinel";      break;
                    case 6: sGem = "crpi_p_topaz";      break;
                    case 7: sGem = "crpi_g_opal";      break;
                    case 8: sGem = "crpi_g_sapphire";      break;
                }
            }
            else if (GetRange(6, nHD))// * Anything higher than level 15 1000 gp avg; any
            {
                int nRandom = d10();
                switch (nRandom)
                {
                    case 1: sGem = "crpi_g_blackopal";      break;
                    case 2: sGem = "crpi_g_blacksaph";      break;
                    case 3: sGem = "crpi_g_emerald";      break;
                    case 4: sGem = "crpi_g_fireopal";      break;
                    case 5: sGem = "crpi_g_diamond";      break;
                    case 6: sGem = "crpi_g_ruby";      break;
                    case 7: sGem = "crpi_g_sapphire";      break;
                    case 8: sGem = "crpi_g_starruby";      break;
                    case 9: sGem = "crpi_g_starsapph";      break;
                    case 10: sGem = "crpi_g_diamond";      break;
                }
            }
            dbCreateItemOnObject(sGem, oTarget, 1);
        }
        else   //BIOWARE ORIGINAL CODE
        {
            string sGem = "nw_it_gem001";
            if (GetRange(1, nHD))
            {
                int nRandom = Random(9) + 1;
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem001";  break;
                    case 2: sGem = "nw_it_gem007";  break;
                    case 3: sGem = "nw_it_gem002";  break;
                    case 4: case 5: sGem = "nw_it_gem004"; break;
                    case 6: case 7: sGem = "nw_it_gem014"; break;
                    case 8: sGem = "nw_it_gem003";         break;
                    case 9: sGem = "nw_it_gem015";         break;
                }
            }
            else if (GetRange(2, nHD))               // 30 GP Avg; 150 gp Max
            {
                int nRandom = d12();
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem001";         break;
                    case 2: sGem = "nw_it_gem007";         break;
                    case 3: sGem = "nw_it_gem002";         break;
                    case 4: sGem = "nw_it_gem004";         break;
                    case 5: case 6: sGem = "nw_it_gem014";  break;
                    case 7: case 8: sGem = "nw_it_gem003";  break;
                    case 9: case 10: sGem = "nw_it_gem015"; break;
                    case 11: sGem = "nw_it_gem011";         break;
                    case 12: sGem = "nw_it_gem013";         break;
                }

            }
            else if (GetRange(3, nHD))  // 75GP Avg; 500 gp max
            {
                int nRandom = d2();
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem013";         break;
                    case 2: sGem = "nw_it_gem010";         break;
                }

            }
            else if (GetRange(4, nHD))  // 150 gp avg; 1000 gp max
            {
                int nRandom = d3();
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem013";  break;
                    case 2: sGem = "nw_it_gem010";    break;
                    case 3: sGem = "nw_it_gem008";           break;
                }
            }
            else if (GetRange(5, nHD))  // 300 gp avg; any
            {
                int nRandom = d6();
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem013";  break;
                    case 2: sGem = "nw_it_gem010";    break;
                    case 3: case 4: sGem = "nw_it_gem008";           break;
                    case 5: sGem = "nw_it_gem009";           break;
                    case 6: sGem = "nw_it_gem009";           break;
                }
            }
            else if (GetRange(6, nHD))// * Anything higher than level 15    500 gp avg; any
            {
                int nRandom = Random(8) + 1;
                switch (nRandom)
                {
                    case 1: sGem = "nw_it_gem013";  break;
                    case 2: sGem = "nw_it_gem010";    break;
                    case 3: case 4: sGem = "nw_it_gem008";           break;
                    case 5: sGem = "nw_it_gem009";           break;
                    case 6: sGem = "nw_it_gem009";           break;
                    case 7: sGem = "nw_it_gem006";           break;
                    case 8: sGem = "nw_it_gem012";           break;
                }
            }
          //dbSpeak("Create Gem");
          dbCreateItemOnObject(sGem, oTarget, 1);
      }
    }
    void CreateJewel(object oTarget, object oAdventurer, int nTreasureType, int nModifier = 0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;
        string sJewel = "";

        if (GetRange(1, nHD))        // 15 gp avg; 75 gp max
        {
          int nRandom = d2();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring021";   break;
            case 2: sJewel = "nw_it_mneck020";   break;
          }
        }
        else if (GetRange(2, nHD))   // 30 GP Avg; 150 gp Max
        {
          int nRandom = d6();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring021";            break;
            case 2: case 3: sJewel = "nw_it_mneck020";    break;
            case 4: sJewel = "nw_it_mring022";            break;
            case 5: case 6: sJewel = "nw_it_mneck023";            break;          }
        }
        else if (GetRange(3, nHD))  // 75GP Avg; 500 gp max
        {
          int nRandom = d6();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring021";           break;
            case 2: case 3: sJewel = "nw_it_mneck020";   break;
            case 4: case 5: sJewel = "nw_it_mring022";   break;
            case 6: sJewel = "nw_it_mneck021";           break;
          }
        }
        else if (GetRange(4, nHD))  // 150 gp avg; 1000 gp max
        {
          int nRandom = d6();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring021";            break;
            case 2: sJewel = "nw_it_mring022";            break;
            case 3: case 4: case 5: sJewel = "nw_it_mneck021";    break;
            case 6: sJewel = "nw_it_mring023";            break;
          }
        }
        else if (GetRange(5, nHD))  // 300 gp avg; any
        {
          int nRandom = d8();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring022";           break;
            case 2: case 3: sJewel = "nw_it_mneck021";   break;
            case 4: case 5: case 6: sJewel = "nw_it_mring023"; break;
            case 7: case 8: sJewel = "nw_it_mneck022";               break;
          }
        }
        else if (GetRange(6, nHD))
        {
          int nRandom = d6();
          switch (nRandom)
          {
            case 1: sJewel = "nw_it_mring022";              break;
            case 2: sJewel = "nw_it_mneck021";              break;
            case 3: case 4: sJewel = "nw_it_mring023";      break;
            case 5: case 6: sJewel = "nw_it_mneck022";      break;
          }
        }
      //dbSpeak("Create Jewel");
      dbCreateItemOnObject(sJewel, oTarget, 1);

    }
    // * returns the valid upper limit for any arcane spell scroll
    // Created: March 2018
    // Created By: The Krit, for WoG (performance optimization)
    int ArcaneScrollsByLevel(int nLevel)
    {
        switch (nLevel)
        {
            case 0: return  4;
            case 1: return 13;
            case 2: return 21;
            case 3: return 15;
            case 4: return 17;
            case 5: return 13;
            case 6: return 14;
            case 7: return  8;
            case 8: return  9;
            case 9: return 12;
        }
        // We need a default. Don't know why "5" -- it's from BioCode.
        return 5;
    }
    // * nModifier is to 'raise' the level of the oAdventurer
    // Modified: March 2018
    // Modified By: The Krit, for WoG (performance optimization)
    void CreateArcaneScroll(object oTarget, object oAdventurer, int nModifier = 0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;

        // Determine the spell level for the scroll.
        int nLevel = 0;
        switch (GetRangeCat(nHD))
        {
            case 1: nLevel = d2(); break; // L 1-2
            case 2: nLevel = d4(); break; // L 1-4
            case 3: nLevel = d6();        // L 2-6
                    if ( nLevel < 2 )
                        nLevel = 2;
                    break;
            case 4: nLevel = d8();        // L 3-8
                    if ( nLevel < 3 )
                        nLevel += 2;
                    break;

            case 5: nLevel = d8() + 1;    // L 4-9
                    if ( nLevel < 4 )
                        nLevel += 3;
            default: nLevel = d8() + 1;   // L 5-9
                    if ( nLevel < 5 )
                        nLevel += 4;
        }

        // Determine which scroll to produce.
        int nScroll = Random(ArcaneScrollsByLevel(nLevel)) + 1;
        string sScroll = (nScroll < 10 ? "0" : "") + IntToString(nScroll);

        string sRes = "NW_IT_SPARSCR" + IntToString(nLevel) + sScroll;
        dbCreateItemOnObject(sRes, oTarget, 1);
    }

    void CreateDivineScroll(object oTarget, object oAdventurer, int nModifier=0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;
        string sScroll = "";
        if (GetRange(1, nHD))
        {
            int nRandom = d4();
            switch (nRandom)
            {
                case 1: sScroll = "nw_it_spdvscr201"; break;
                case 2: sScroll = "nw_it_spdvscr202"; break;
                case 3: sScroll = "nw_it_spdvscr203"; break;
                case 4: sScroll = "nw_it_spdvscr204"; break;
            }
        }
        else if (GetRange(2, nHD))
        {
            int nRandom = d8();
            switch (nRandom)
            {
                case 1: sScroll = "nw_it_spdvscr201"; break;
                case 2: sScroll = "nw_it_spdvscr202";break;
                case 3: sScroll = "nw_it_spdvscr203"; break;
                case 4: sScroll = "nw_it_spdvscr204"; break;
                case 5: sScroll = "nw_it_spdvscr301"; break;
                case 6: sScroll = "nw_it_spdvscr302"; break;
                case 7: sScroll = "nw_it_spdvscr401"; break;
                case 8: sScroll = "nw_it_spdvscr402"; break;
            }

        }
        else if (GetRange(3, nHD))
        {
            int nRandom = Random(9) + 1;
            switch (nRandom)
            {
                case 1: sScroll = "nw_it_spdvscr201"; break;
                case 2: sScroll = "nw_it_spdvscr202"; break;
                case 3: sScroll = "nw_it_spdvscr203"; break;
                case 4: sScroll = "nw_it_spdvscr204"; break;
                case 5: sScroll = "nw_it_spdvscr301"; break;
                case 6: sScroll = "nw_it_spdvscr302"; break;
                case 7: sScroll = "nw_it_spdvscr401"; break;
                case 8: sScroll = "nw_it_spdvscr402"; break;
                case 9: sScroll = "nw_it_spdvscr501"; break;
            }

        }
        else
        {
            int nRandom = Random(7) + 1;
            switch (nRandom)
            {
                case 1: sScroll = "nw_it_spdvscr301"; break;
                case 2: sScroll = "nw_it_spdvscr302";  break;
                case 3: sScroll = "nw_it_spdvscr401"; break;
                case 4: sScroll = "nw_it_spdvscr402"; break;
                case 5: sScroll = "nw_it_spdvscr501"; break;
                case 6: sScroll = "nw_it_spdvscr701"; break;
                case 7: sScroll = "nw_it_spdvscr702";  break;
            }
        }
        //dbSpeak("Divine Scroll");
        dbCreateItemOnObject(sScroll, oTarget, 1);

    }
    void CreateAmmo(object oTarget, object oAdventurer, int nModifier=0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;
        string sAmmo = "";

        if (GetRange(1, nHD))           // * 200 gp max
        {
            int nRandom = d3();
            switch (nRandom)
            {
                case 1: sAmmo = "nw_wamar001";  break;
                case 2: sAmmo = "nw_wambo001";  break;
                case 3: sAmmo = "nw_wambu001";  break;
            }
          }
        else if (GetRange(2, nHD))       // * 800 gp max
        {
            int nRandom = d6();
            switch (nRandom)
            {
                case 1: sAmmo = "nw_wamar001";  break;
                case 2: sAmmo = "nw_wambo001";  break;
                case 3: sAmmo = "nw_wambu001";  break;
                case 4: sAmmo = "nw_wammar001"; break;
                case 5: sAmmo = "nw_wammbo001"; break;
                case 6: sAmmo = "nw_wammbo002"; break;
            }
        }
        else if (GetRange(3, nHD))    // *  - 2500 gp
        {
            int nRandom = d20();
            switch (nRandom)
            {
                case 1: sAmmo = "nw_wamar001";   break;
                case 2: sAmmo = "nw_wambo001";   break;
                case 3: sAmmo = "nw_wambu001";   break;
                case 4: sAmmo = "nw_wammar001";  break;
                case 5: sAmmo = "nw_wammbo001";  break;
                case 6: sAmmo = "nw_wammbo002";   break;
                case 7: sAmmo = "nw_wammbo003";  break;
                case 8: sAmmo = "nw_wammbu002";  break;
                case 9: sAmmo = "nw_wammar002";  break;
                case 10: sAmmo = "nw_wammar001"; break;
                case 11: sAmmo = "nw_wammar003"; break;
                case 12: sAmmo = "nw_wammar004"; break;
                case 13: sAmmo = "nw_wammar005"; break;
                case 14: sAmmo = "nw_wammar006"; break;
                case 15: sAmmo = "nw_wammbo004";  break;
                case 16: sAmmo = "nw_wammbo005"; break;
                case 17: sAmmo = "nw_wammbu004"; break;
                case 18: sAmmo = "nw_wammbu005"; break;
                case 19: sAmmo = "nw_wammbu006"; break;
                case 20: sAmmo = "nw_wammbu007"; break;
            }
        }
        else
        {
            int nRandom = d20();
            switch (nRandom)
            {
                case 1: sAmmo = "nw_wamar001";      break;
                case 2: sAmmo = "nw_wammbu001";     break;
                case 3: sAmmo = "nw_wammbu003";     break;
                case 4: sAmmo = "nw_wammar001";     break;
                case 5: sAmmo = "nw_wammbo001";      break;
                case 6: sAmmo = "nw_wammbo002";     break;
                case 7: sAmmo = "nw_wammbo003";     break;
                case 8: sAmmo = "nw_wammbu002";     break;
                case 9: sAmmo = "nw_wammar002";     break;
                case 10: sAmmo = "nw_wammar001";    break;
                case 11: sAmmo = "nw_wammar003";    break;
                case 12: sAmmo = "nw_wammar004";     break;
                case 13: sAmmo = "nw_wammar005";    break;
                case 14: sAmmo = "nw_wammar006";    break;
                case 15: sAmmo = "nw_wammbo004";    break;
                case 16: sAmmo = "nw_wammbo005";    break;
                case 17: sAmmo = "nw_wammbu004";    break;
                case 18: sAmmo = "nw_wammbu005";    break;
                case 19: sAmmo = "nw_wammbu006";    break;
                case 20: sAmmo = "nw_wammbu007";    break;
            }
        }
        //dbSpeak("ammo");
        dbCreateItemOnObject(sAmmo, oTarget, Random(30) + 1); // create up to 30 of the specified ammo type
    }

    void CreateTrapKit(object oTarget, object oAdventurer, int nModifier = 0)
    {
      int nHD = GetHitDice(oAdventurer) + nModifier;
      string sKit = "";
        if (GetRange(1, nHD))      // 200
        {
            int nRandom = d3();
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap001";    break;
                case 2: sKit = "nw_it_trap029";    break;
                case 3: sKit = "nw_it_trap033";    break;
            }
        }
        else if (GetRange(2, nHD))  // 800
        {
            int nRandom = d12();
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap001";    break;
                case 2: sKit = "nw_it_trap029";    break;
                case 3: sKit = "nw_it_trap033";    break;
                case 4: sKit = "nw_it_trap002";    break;
                case 5: sKit = "nw_it_trap030";    break;
                case 6: sKit = "nw_it_trap037";    break;
                case 7: sKit = "nw_it_trap034";   break;
                case 8: sKit = "nw_it_trap005";   break;
                case 9: sKit = "nw_it_trap038";   break;
                case 10: sKit = "nw_it_trap041";   break;
                case 11: sKit = "nw_it_trap003";    break;
                case 12: sKit = "nw_it_trap031";   break;
            }

        }
        else if (GetRange(3, nHD))   // 200 - 2500
        {
            int nRandom = Random(17) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap002";  break;
                case 2: sKit = "nw_it_trap030";  break;
                case 3: sKit = "nw_it_trap037";  break;
                case 4: sKit = "nw_it_trap034";   break;
                case 5: sKit = "nw_it_trap005";  break;
                case 6: sKit = "nw_it_trap038";   break;
                case 7: sKit = "nw_it_trap041";   break;
                case 8: sKit = "nw_it_trap003";   break;
                case 9: sKit = "nw_it_trap031";   break;
                case 10: sKit = "nw_it_trap035";   break;
                case 11: sKit = "nw_it_trap006";   break;
                case 12: sKit = "nw_it_trap042";   break;
                case 13: sKit = "nw_it_trap004";   break;
                case 14: sKit = "nw_it_trap032";   break;
                case 15: sKit = "nw_it_trap039";    break;
                case 16: sKit = "nw_it_trap009";   break;
                case 17: sKit = "nw_it_trap036";   break;
            }

       }
        else if (GetRange(4, nHD))  // 800 - 10000
        {
            int nRandom = Random(19) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap035";  break;
                case 2: sKit = "nw_it_trap006";  break;
                case 3: sKit = "nw_it_trap042";  break;
                case 4: sKit = "nw_it_trap004";   break;
                case 5: sKit = "nw_it_trap032";   break;
                case 6: sKit = "nw_it_trap039";   break;
                case 7: sKit = "nw_it_trap009";   break;
                case 8: sKit = "nw_it_trap036";   break;
                case 9: sKit = "nw_it_trap013";   break;
                case 10: sKit = "nw_it_trap040";  break;
                case 11: sKit = "nw_it_trap007";  break;
                case 12: sKit = "nw_it_trap043";  break;
                case 13: sKit = "nw_it_trap010";  break;
                case 14: sKit = "nw_it_trap017";  break;
                case 15: sKit = "nw_it_trap021"; break;
                case 16: sKit = "nw_it_trap014"; break;
                case 17: sKit = "nw_it_trap025"; break;
                case 18: sKit = "nw_it_trap008";  break;
                case 19: sKit = "nw_it_trap044";  break;
            }

        }
        else if (GetRange(5, nHD))  // 2000 -16500
        {
            int nRandom = Random(18) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap039";   break;
                case 2: sKit = "nw_it_trap009";   break;
                case 3: sKit = "nw_it_trap036";   break;
                case 4: sKit = "nw_it_trap013";   break;
                case 5: sKit = "nw_it_trap040";   break;
                case 6: sKit = "nw_it_trap007";   break;
                case 7: sKit = "nw_it_trap043";   break;
                case 8: sKit = "nw_it_trap010";  break;
                case 9: sKit = "nw_it_trap017";  break;
                case 10: sKit = "nw_it_trap021";  break;
                case 11: sKit = "nw_it_trap014";  break;
                case 12: sKit = "nw_it_trap025";  break;
                case 13: sKit = "nw_it_trap008";  break;
                case 14: sKit = "nw_it_trap044";  break;
                case 15: sKit = "nw_it_trap018";  break;
                case 16: sKit = "nw_it_trap011";  break;
                case 17: sKit = "nw_it_trap022";  break;
                case 18: sKit = "nw_it_trap026";  break;
            }

        }
        else if (GetRange(6, nHD))   // 2000 - ?
        {
            int nRandom = Random(27) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_trap039";  break;
                case 2: sKit = "nw_it_trap009";  break;
                case 3: sKit = "nw_it_trap036";  break;
                case 4: sKit = "nw_it_trap013";  break;
                case 5: sKit = "nw_it_trap040";  break;
                case 6: sKit = "nw_it_trap007";  break;
                case 7: sKit = "nw_it_trap043";  break;
                case 8: sKit = "nw_it_trap010"; break;
                case 9: sKit = "nw_it_trap017"; break;
                case 10: sKit = "nw_it_trap021"; break;
                case 11: sKit = "nw_it_trap014"; break;
                case 12: sKit = "nw_it_trap025"; break;
                case 13: sKit = "nw_it_trap008"; break;
                case 14: sKit = "nw_it_trap044"; break;
                case 15: sKit = "nw_it_trap018"; break;
                case 16: sKit = "nw_it_trap011"; break;
                case 17: sKit = "nw_it_trap022"; break;
                case 18: sKit = "nw_it_trap026"; break;
                case 19: sKit = "nw_it_trap015"; break;
                case 20: sKit = "nw_it_trap012"; break;
                case 21: sKit = "nw_it_trap019"; break;
                case 22: sKit = "nw_it_trap023"; break;
                case 23: sKit = "nw_it_trap016"; break;
                case 24: sKit = "nw_it_trap027"; break;
                case 25: sKit = "nw_it_trap020"; break;
                case 26: sKit = "nw_it_trap024"; break;
                case 27: sKit = "nw_it_trap028"; break;
             }

        }
        //dbSpeak("Create Trapkit");
        dbCreateItemOnObject(sKit, oTarget, 1);

    }
    void CreateHealingKit(object oTarget, object oAdventurer, int nModifier = 0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;
        string sKit = "";
        if (GetRange(1, nHD))      // 200
        {
            int nRandom = Random(1) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit001";  break;
            }
        }
        else if (GetRange(2, nHD))  // 800
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit001";  break;
                case 2: sKit = "nw_it_medkit002";  break;
            }

        }
        else if (GetRange(3, nHD))   // 200 - 2500
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit002"; break;
                case 2: sKit = "nw_it_medkit003";  break;
            }

       }
        else if (GetRange(4, nHD))  // 800 - 10000
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit003";break;
                case 2: sKit = "nw_it_medkit004"; break;
            }

        }
        else if (GetRange(5, nHD))  // 2000 -16500
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit003"; break;
                case 2: sKit = "nw_it_medkit004";break;
            }

        }
        else if (GetRange(6, nHD))   // 2000 - ?
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_medkit003"; break;
                case 2: sKit = "nw_it_medkit004";break;
             }

        }
        //dbSpeak("Create Healing Kit");
        dbCreateItemOnObject(sKit, oTarget, 1);

    }
    void CreateLockPick(object oTarget, object oAdventurer, int nModifier = 0)
    {
        int nHD = GetHitDice(oAdventurer) + nModifier;
        string sKit = "";
        if (GetRange(1, nHD))      // 200
        {
            int nRandom = d8();
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks001";   break;
                case 2: sKit = "nw_it_picks002";   break;
                case 3: sKit = "nw_it_picks001";   break;
                case 4: sKit = "nw_it_picks001";   break;
                case 5: sKit = "nw_it_picks001";   break;
                case 6: sKit = "nw_it_picks001";   break;
                case 7: sKit = "nw_it_picks001";   break;
                case 8: sKit = "nw_it_picks001";   break;
            }
        }
        else if (GetRange(2, nHD))  // 800
        {
            int nRandom = d6();
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks001";   break;
                case 2: sKit = "nw_it_picks002";    break;
                case 3: sKit = "nw_it_picks003";   break;
                case 4: sKit = "nw_it_picks002";    break;
                case 5: sKit = "nw_it_picks002";    break;
                case 6: sKit = "nw_it_picks002";    break;
            }

        }
        else if (GetRange(3, nHD))   // 200 - 2500
        {
            int nRandom = Random(2) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks003";  break;
                case 2: sKit = "nw_it_picks004";  break;
            }

       }
        else if (GetRange(4, nHD))  // 800 - 10000
        {
            int nRandom = Random(1) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks004";  break;
            }

        }
        else if (GetRange(5, nHD))  // 2000 -16500
        {
            int nRandom = Random(1) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks004"; break;
            }

        }
        else if (GetRange(6, nHD))   // 2000 - ?
        {
            int nRandom = Random(1) + 1;
            switch (nRandom)
            {
                case 1: sKit = "nw_it_picks004"; break;
             }

        }
       //dbSpeak("Create Lockpick");

        dbCreateItemOnObject(sKit, oTarget, 1);

    }

    void CreatePotion(object oTarget, object oAdventurer, int nModifier = 0)
    {
        string sPotion = "";
        int nHD = GetHitDice(oAdventurer) + nModifier;

        if (GetRange(1, nHD))
        {
            int nRandom = d10();
            switch (nRandom)
            {
                case 1: case 2: case 3: case 4: sPotion = "nw_it_mpotion001"; break;
                case 5: case 6: case 7: sPotion = "nw_it_mpotion020";  break;
                case 8: sPotion = "nw_it_mpotion002";  break;
                case 9: sPotion = "nw_it_mpotion009";  break;
                case 10: sPotion = "nw_it_mpotion005";  break;
            }

        }
        else if (GetRange(2, nHD))
        {
           int nRandom = Random(29) + 1;
            switch (nRandom)
            {
                case 1: case 2: case 3: sPotion = "nw_it_mpotion001"; break;
                case 4: case 5: case 6: case 7: case 8: sPotion = "nw_it_mpotion020";  break;
                case 9: case 10: case 11: case 12: sPotion = "nw_it_mpotion002";  break;
                case 13: case 14: sPotion = "nw_it_mpotion003";  break;
                case 15: sPotion = "nw_it_mpotion009";  break;
                case 16: sPotion = "nw_it_mpotion005";  break;
                case 17: sPotion = "nw_it_mpotion007";  break;
                case 18: sPotion = "nw_it_mpotion008";  break;
                case 19: sPotion = "nw_it_mpotion010";  break;
                case 20: sPotion = "nw_it_mpotion011";  break;
                case 21: sPotion = "nw_it_mpotion013";  break;
                case 22: sPotion = "nw_it_mpotion014";  break;
                case 23: sPotion = "nw_it_mpotion015";  break;
                case 24: sPotion = "nw_it_mpotion016";  break;
                case 25: sPotion = "nw_it_mpotion017";  break;
                case 26: sPotion = "nw_it_mpotion018";  break;
                case 27: sPotion = "nw_it_mpotion019";  break;
                case 28: sPotion = "nw_it_mpotion004";  break;
                case 29: sPotion = "nw_it_mpotion006";  break;
            }
        }
        else if (GetRange(3, nHD))
        {
           int nRandom = Random(29) + 1;
            switch (nRandom)
            {
                case 1: case 2: case 3: case 4: case 5: case 6: case 7: case 8:
                case 9: case 10: case 11: case 12:
                case 13: case 14: sPotion = "nw_it_mpotion003";  break;
                case 15: sPotion = "nw_it_mpotion009";  break;
                case 16: sPotion = "nw_it_mpotion005";  break;
                case 17: sPotion = "nw_it_mpotion007";  break;
                case 18: sPotion = "nw_it_mpotion008";  break;
                case 19: sPotion = "nw_it_mpotion010";  break;
                case 20: sPotion = "nw_it_mpotion011";  break;
                case 21: sPotion = "nw_it_mpotion013";  break;
                case 22: sPotion = "nw_it_mpotion014";  break;
                case 23: sPotion = "nw_it_mpotion015";  break;
                case 24: sPotion = "nw_it_mpotion016";  break;
                case 25: sPotion = "nw_it_mpotion017";  break;
                case 26: sPotion = "nw_it_mpotion018";  break;
                case 27: sPotion = "nw_it_mpotion019";  break;
                case 28: sPotion = "nw_it_mpotion004";  break;
                case 29: sPotion = "nw_it_mpotion006";  break;
            }
        }
        else if (GetRange(4, nHD))
        {
           int nRandom = Random(29) + 1;
            switch (nRandom)
            {
                case 1: case 2: case 3: case 4: case 5: case 6: case 7: case 8:
                case 9: case 10: case 11: case 12: sPotion = "nw_it_mpotion003"; break;
                case 13: case 14: sPotion = "nw_it_mpotion003";  break;
                case 15: sPotion = "nw_it_mpotion009";  break;
                case 16: sPotion = "nw_it_mpotion005";  break;
                case 17: sPotion = "nw_it_mpotion007";  break;
                case 18: sPotion = "nw_it_mpotion008";  break;
                case 19: sPotion = "nw_it_mpotion010";  break;
                case 20: sPotion = "nw_it_mpotion011";  break;
                case 21: sPotion = "nw_it_mpotion013";  break;
                case 22: sPotion = "nw_it_mpotion014";  break;
                case 23: sPotion = "nw_it_mpotion015";  break;
                case 24: sPotion = "nw_it_mpotion016";  break;
                case 25: sPotion = "nw_it_mpotion017";  break;
                case 26: sPotion = "nw_it_mpotion018";  break;
                case 27: sPotion = "nw_it_mpotion019";  break;
                case 28: sPotion = "nw_it_mpotion004";  break;
                case 29: sPotion = "nw_it_mpotion006";  break;
            }
        }
        else  // keep 5 and 6 the same
        {
           int nRandom = Random(29) + 1;
            switch (nRandom)
            {
                case 1: case 2: case 3: case 4: case 5: case 6: case 7: case 8:
                case 9: sPotion = "nw_it_mpotion003" ;
                case 10: case 11: case 12: case 13: case 14: sPotion = "nw_it_mpotion003";  break;
                case 15: sPotion = "nw_it_mpotion009";  break;
                case 16: sPotion = "nw_it_mpotion005";  break;
                case 17: sPotion = "nw_it_mpotion007";  break;
                case 18: sPotion = "nw_it_mpotion008";  break;
                case 19: sPotion = "nw_it_mpotion010";  break;
                case 20: sPotion = "nw_it_mpotion011";  break;
                case 21: sPotion = "nw_it_mpotion013";  break;
                case 22: sPotion = "nw_it_mpotion014";  break;
                case 23: sPotion = "nw_it_mpotion015";  break;
                case 24: sPotion = "nw_it_mpotion016";  break;
                case 25: sPotion = "nw_it_mpotion017";  break;
                case 26: sPotion = "nw_it_mpotion018";  break;
                case 27: sPotion = "nw_it_mpotion019";  break;
                case 28: sPotion = "nw_it_mpotion004";  break;
                case 29: sPotion = "nw_it_mpotion006";  break;
            }
        }
        //dbSpeak("Create Potion");
        dbCreateItemOnObject(sPotion, oTarget, 1);
    }
    //::///////////////////////////////////////////////
    //:: CreateTable2GenericItem
    //:: Copyright (c) 2002 Bioware Corp.
    //:://////////////////////////////////////////////
    /*
        Creates an item based upon the class of
        oAdventurer
    */
    //:://////////////////////////////////////////////
    //:: Created By:  Brent
    //:: Created On:
    //:://////////////////////////////////////////////
        void CreateGenericMiscItem(object oTarget, object oAdventurer, int nModifier=0)
        {
            int nHD = GetHitDice(oAdventurer) + nModifier;
            string sItem = "";
            if (GetRange(1, nHD))    // * 200
            {
                int nRandom = Random(9) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_it_mglove004"; break;
                 case 2: sItem = "nw_it_mglove004"; break;
                 case 3: sItem = "nw_it_mglove005"; break;
                 case 4: sItem = "nw_it_mglove006"; break;
                 case 5: sItem = "nw_it_mglove007"; break;
                 case 6: sItem = "nw_it_mglove008"; break;
                 case 7: sItem = "nw_it_mglove009"; break;
                 case 8: sItem = "nw_mcloth006"; break;
                 case 9: sItem = "nw_it_mglove012"; break;
                }
            }
            else if (GetRange(2, nHD))   // * 800
            {
                int nRandom = Random(25) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_mcloth006"; break;
                 case 2: sItem = "nw_it_mring009"; break;
                 case 3: sItem = "nw_it_mring009"; break;
                 case 4: sItem = "nw_it_mring010"; break;
                 case 5: sItem = "nw_it_mring011"; break;
                 case 6: sItem = "nw_it_mboots010"; break;
                 case 7: sItem = "nw_it_mneck024"; break;
                 case 8: sItem = "nw_mcloth007"; break;
                 case 9: sItem = "nw_it_mring024"; break;
                 case 10: sItem = "nw_it_mring012"; break;
                 case 11: sItem = "nw_mcloth008"; break;
                 case 12: sItem = "nw_it_mglove010"; break;
                 case 13: sItem = "nw_it_mglove011"; break;
                 case 14: sItem = "nw_it_mglove013"; break;
                 case 15: sItem = "nw_it_mglove014"; break;
                 case 16: sItem = "nw_it_mglove015"; break;
                 case 17: sItem = "nw_maarcl097"; break;
                 case 18: sItem = "nw_maarcl097"; break;
                 case 19: sItem = "nw_maarcl099"; break;
                 case 20: sItem = "nw_it_mneck032"; break;
                 case 21: sItem = "nw_mcloth010"; break;
                 case 22: sItem = "nw_it_mbracer002"; break;
                 case 23: sItem = "nw_it_mneck001"; break;
                 case 24: sItem = "nw_maarcl055"; break;
                 case 25: sItem = "nw_mcloth009"; break;
                }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                int nRandom = Random(44) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_it_mring009"; break;
                 case 2: sItem = "nw_it_mring009"; break;
                 case 3: sItem = "nw_it_mring010"; break;
                 case 4: sItem = "nw_it_mring011"; break;
                 case 5: sItem = "nw_it_mboots010"; break;
                 case 6: sItem = "nw_it_mneck024"; break;
                 case 7: sItem = "nw_mcloth007"; break;
                 case 8: sItem = "nw_it_mring024"; break;
                 case 9: sItem = "nw_it_mring012"; break;
                 case 10: sItem = "nw_mcloth008"; break;
                 case 11: sItem = "nw_it_mglove010"; break;
                 case 12: sItem = "nw_it_mglove011"; break;
                 case 13: sItem = "nw_it_mglove013"; break;
                 case 14: sItem = "nw_it_mglove014"; break;
                 case 15: sItem = "nw_it_mglove015"; break;
                 case 16: sItem = "nw_it_contain003"; break;
                 case 17: sItem = "nw_maarcl097"; break;
                 case 18: sItem = "nw_maarcl099"; break;
                 case 19: sItem = "nw_it_mneck032"; break;
                 case 20: sItem = "nw_mcloth010"; break;
                 case 21: sItem = "nw_it_mbracer002"; break;
                 case 22: sItem = "nw_it_mneck001"; break;
                 case 23: sItem = "nw_maarcl055"; break;
                 case 24: sItem = "nw_mcloth009"; break;
                 case 25: sItem = "nw_it_mring001"; break;
                 case 26: sItem = "nw_it_mboots001"; break;
                 case 27: sItem = "nw_it_mbracer001"; break;
                 case 28: sItem = "nw_it_mneck007"; break;
                 case 29: sItem = "nw_maarcl096"; break;
                 case 30: sItem = "nw_it_mglove003"; break;
                 case 31: sItem = "nw_it_contain004"; break;
                 case 32: sItem = "nw_it_mneck031"; break;
                 case 33: sItem = "nw_it_mring006"; break;
                 case 34: sItem = "nw_it_mneck006"; break;
                 case 35: sItem = "nw_it_mneck029"; break;
                 case 36: sItem = "nw_it_mring013"; break;
                 case 37: sItem = "nw_it_mboots011"; break;
                 case 38: sItem = "nw_it_mneck025"; break;
                 case 39: sItem = "nw_it_mbelt009"; break;
                 case 40: sItem = "nw_it_mbelt010"; break;
                 case 41: sItem = "nw_it_mbelt011"; break;
                 case 42: sItem = "nw_it_mring025"; break;
                 case 43: sItem = "nw_it_mring025"; break;
                 case 44: sItem = "nw_maarcl031"; break;

                }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                int nRandom = Random(48) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_it_mring001"; break;
                 case 2: sItem = "nw_it_mboots001"; break;
                 case 3: sItem = "nw_it_mbracer001"; break;
                 case 4: sItem = "nw_it_mneck007"; break;
                 case 5: sItem = "nw_maarcl096"; break;
                 case 6: sItem = "nw_it_mglove003"; break;
                 case 7: sItem = "nw_it_mneck031"; break;
                 case 8: sItem = "nw_it_mneck031"; break;
                 case 9: sItem = "nw_it_mring006"; break;
                 case 10: sItem = "nw_it_mneck006"; break;
                 case 11: sItem = "nw_it_mneck029"; break;
                 case 12: sItem = "nw_it_mring013"; break;
                 case 13: sItem = "nw_it_mboots011"; break;
                 case 14: sItem = "nw_it_mneck025"; break;
                 case 15: sItem = "nw_it_mbelt009"; break;
                 case 16: sItem = "nw_it_mbelt010"; break;
                 case 17: sItem = "nw_it_mbelt011"; break;
                 case 18: sItem = "nw_it_mring025"; break;
                 case 19: sItem = "nw_it_mring025"; break;
                 case 20: sItem = "nw_it_mbracer007"; break;
                 case 21: sItem = "nw_it_mbracer007"; break;
                 case 22: sItem = "nw_it_mneck012"; break;
                 case 23: sItem = "nw_maarcl088"; break;
                 case 24: sItem = "nw_it_mboots012"; break;
                 case 25: sItem = "nw_it_mneck026"; break;
                 case 26: sItem = "nw_it_mboots006"; break;
                 case 27: sItem = "nw_it_mbracer003"; break;
                 case 28: sItem = "nw_it_mneck008"; break;
                 case 29: sItem = "nw_it_mring008"; break;
                 case 30: sItem = "nw_maarcl056"; break;
                 case 31: sItem = "nw_maarcl092"; break;
                 case 32: sItem = "nw_it_mring014"; break;
                 case 33: sItem = "nw_it_mneck016"; break;
                 case 34: sItem = "nw_it_mboots013"; break;
                 case 35: sItem = "nw_it_mneck027"; break;
                 case 36: sItem = "nw_it_mbracer008"; break;
                 case 37: sItem = "nw_it_mneck013"; break;
                 case 38: sItem = "nw_maarcl089"; break;
                 case 39: sItem = "nw_it_mbelt012"; break;
                 case 40: sItem = "nw_it_mbelt013"; break;
                 case 41: sItem = "nw_it_mbelt014"; break;
                 case 42: sItem = "nw_it_mring027"; break;
                 case 43: sItem = "nw_it_mboots007"; break;
                 case 44: sItem = "nw_it_mbracer004"; break;
                 case 45: sItem = "nw_it_mneck009"; break;
                 case 46: sItem = "nw_it_mring018"; break;
                 case 47: sItem = "nw_maarcl093"; break;
                 case 48: sItem = "nw_it_mboots002"; break;

                }
            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                int nRandom = Random(42) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_it_mbracer007"; break;
                 case 2: sItem = "nw_it_mbracer007"; break;
                 case 3: sItem = "nw_it_mneck012"; break;
                 case 4: sItem = "nw_maarcl088"; break;
                 case 5: sItem = "nw_it_mboots012"; break;
                 case 6: sItem = "nw_it_mneck026"; break;
                 case 7: sItem = "nw_it_mboots006"; break;
                 case 8: sItem = "nw_it_mbracer003"; break;
                 case 9: sItem = "nw_it_mneck008"; break;
                 case 10: sItem = "nw_it_mring008"; break;
                 case 11: sItem = "nw_maarcl056"; break;
                 case 12: sItem = "nw_maarcl092"; break;
                 case 13: sItem = "nw_it_mring014"; break;
                 case 14: sItem = "nw_it_mneck016"; break;
                 case 15: sItem = "nw_it_mboots013"; break;
                 case 16: sItem = "nw_it_mneck027"; break;
                 case 17: sItem = "nw_it_mbracer008"; break;
                 case 18: sItem = "nw_it_mneck013"; break;
                 case 19: sItem = "nw_maarcl089"; break;
                 case 20: sItem = "nw_it_mbelt012"; break;
                 case 21: sItem = "nw_it_mbelt013"; break;
                 case 22: sItem = "nw_it_mbelt014"; break;
                 case 23: sItem = "nw_it_mring027"; break;
                 case 24: sItem = "nw_it_mboots007"; break;
                 case 25: sItem = "nw_it_mbracer004"; break;
                 case 26: sItem = "nw_it_mneck009"; break;
                 case 27: sItem = "nw_it_mring018"; break;
                 case 28: sItem = "nw_maarcl093"; break;
                 case 29: sItem = "nw_it_mboots002"; break;
                 case 30: sItem = "nw_it_mboots014"; break;
                 case 31: sItem = "nw_it_mneck028"; break;
                 case 32: sItem = "nw_it_mring015"; break;
                 case 33: sItem = "nw_it_mbracer009"; break;
                 case 34: sItem = "nw_it_mneck014"; break;
                 case 35: sItem = "nw_maarcl090"; break;
                 case 36: sItem = "nw_it_mring028"; break;
                 case 37: sItem = "nw_it_mneck017"; break;
                 case 38: sItem = "nw_it_mboots008"; break;
                 case 39: sItem = "nw_it_mbracer005"; break;
                 case 40: sItem = "nw_it_mneck010"; break;
                 case 41: sItem = "nw_it_mmidmisc02"; break;
                 case 42: sItem = "nw_it_mring019"; break;
                }
            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                int nRandom = Random(30) + 1;
                switch (nRandom)
                {
                 case 1: sItem = "nw_it_mring027"; break;
                 case 2: sItem = "nw_it_mboots007"; break;
                 case 3: sItem = "nw_it_mbracer004"; break;
                 case 4: sItem = "nw_it_mneck009"; break;
                 case 5: sItem = "nw_it_mring018"; break;
                 case 6: sItem = "nw_maarcl093"; break;
                 case 7: sItem = "nw_it_mboots002"; break;
                 case 8: sItem = "nw_it_mboots014"; break;
                 case 9: sItem = "nw_it_mneck028"; break;
                 case 10: sItem = "nw_it_mring015"; break;
                 case 11: sItem = "nw_it_mbracer009"; break;
                 case 12: sItem = "nw_it_mneck014"; break;
                 case 13: sItem = "nw_maarcl090"; break;
                 case 14: sItem = "nw_it_mring028"; break;
                 case 15: sItem = "nw_it_mneck017"; break;
                 case 16: sItem = "nw_it_mboots008"; break;
                 case 17: sItem = "nw_it_mbracer005"; break;
                 case 18: sItem = "nw_it_mneck010"; break;
                 case 19: sItem = "nw_it_mmidmisc02"; break;
                 case 20: sItem = "nw_maarcl094"; break;
                 case 21: sItem = "nw_it_mring019"; break;
                 case 22: sItem = "nw_it_mring016"; break;
                 case 23: sItem = "nw_it_mbracer010"; break;
                 case 24: sItem = "nw_it_mneck015"; break;
                 case 25: sItem = "nw_maarcl091"; break;
                 case 26: sItem = "nw_it_mboots009"; break;
                 case 27: sItem = "nw_it_mbracer006"; break;
                 case 28: sItem = "nw_it_mneck011"; break;
                 case 29: sItem = "nw_maarcl095"; break;
                 case 30: sItem = "nw_it_mneck018"; break;
                }
             }
             //dbSpeak("Create Misc");
             dbCreateItemOnObject(sItem, oTarget, 1);
         }

        void CreateGenericRodStaffWand(object oTarget, object oAdventurer, int nModifier = 0)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer) + nModifier;

            if (GetRange(1, nHD))    // * 200
            {
                int nRandom = Random(3) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wmgwn013"; break;
                    case 2: sItem = "nw_wmgwn006"; break;
                    case 3: sItem = "nw_it_gem002";  break;  // gem for variety
                }
            }
            else if (GetRange(2, nHD))   // * 800
            {
                int nRandom = Random(3) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wmgwn013"; break;
                    case 2: sItem = "nw_wmgwn006"; break;
                    case 3: sItem = "nw_it_gem002";  break;// gem for variety
                }
            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                int nRandom = Random(4) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wmgwn006"; break;
                    case 2: sItem = "nw_wmgwn004"; break;
                    case 3: sItem = "nw_wmgrd002"; break;
                    case 4: sItem = "nw_wmgwn012"; break;
                }
            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                int nRandom = Random(11) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wmgwn004"; break;
                    case 2: sItem = "nw_wmgwn002"; break;
                    case 3: sItem = "nw_wmgwn007"; break;
                    case 4: sItem = "nw_wmgwn003"; break;
                    case 5: sItem = "nw_wmgwn010"; break;
                    case 6: sItem = "nw_wmgwn011"; break;
                    case 7: sItem = "nw_wmgwn005"; break;
                    case 8: sItem = "nw_wmgwn008"; break;
                    case 9: sItem = "nw_wmgwn009"; break;
                    case 10: sItem = "nw_wmgrd002"; break;
                    case 11: sItem = "nw_wmgwn012"; break;
                }

            }
            else  // * 2500 - 16500
            {
                int nRandom = d8();
                switch (nRandom)
                {
                    case 1: sItem = "nw_wmgwn002"; break;
                    case 2: sItem = "nw_wmgwn007"; break;
                    case 3: sItem = "nw_wmgwn003"; break;
                    case 4: sItem = "nw_wmgwn010"; break;
                    case 5: sItem = "nw_wmgwn011"; break;
                    case 6: sItem = "nw_wmgwn005"; break;
                    case 7: sItem = "nw_wmgwn008"; break;
                    case 8: sItem = "nw_wmgwn009"; break;
                }

            }
          //dbSpeak("Generic Rod staff wand");
           dbCreateItemOnObject(sItem, oTarget, 1);
        }

        // The guts of CreateGenericMonkWeapon, minus the creature reference.
        void CreateGenericMonkWeaponByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthsh001"; break;
                       case 2: sItem = "nw_wblcl001"; break;
                       case 3: sItem = "nw_wdbqs001"; break;
                       case 4: sItem = "nw_wbwsl001"; break;
                       case 5: sItem = "nw_wswdg001"; break;
                       case 6: sItem = "nw_wspka001"; break;
                       case 7: sItem = "nw_wbwxh001"; break;
                       case 8: sItem = "nw_waxhn001"; break;
                       case 9: sItem = "nw_wbwxl001"; break;
                       case 10: sItem = "nw_wthmsh002"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(14) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthsh001"; break;
                       case 2: sItem = "nw_wblcl001"; break;
                       case 3: sItem = "nw_wdbqs001"; break;
                       case 4: sItem = "nw_wbwsl001"; break;
                       case 5: sItem = "nw_wswdg001"; break;
                       case 6: sItem = "nw_wspka001"; break;
                       case 7: sItem = "nw_wbwxh001"; break;
                       case 8: sItem = "nw_waxhn001"; break;
                       case 9: sItem = "nw_wbwxl001"; break;
                       case 10: sItem = "nw_wthmsh002"; break;
                       case 11: sItem = "nw_wbwmsl001"; break;
                       case 12: sItem = "nw_wbwmxh002"; break;
                       case 13: sItem = "nw_wthmsh008"; break;
                       case 14: sItem = "nw_wbwmxl002"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmsl001"; break;
                       case 2: sItem = "nw_wbwmxh002"; break;
                       case 3: sItem = "nw_wthmsh008"; break;
                       case 4: sItem = "nw_wbwmxl002"; break;
                       case 5: sItem = "nw_wthmsh009"; break;
                       case 6: sItem = "nw_wblmcl002"; break;
                       case 7: sItem = "nw_wdbmqs002"; break;
                       case 8: sItem = "nw_wswmdg002"; break;
                       case 9: sItem = "nw_wspmka002"; break;
                       case 10: sItem = "nw_waxmhn002"; break;
                       case 11: sItem = "nw_wbwmsl009"; break;
                       case 12: sItem = "nw_wbwmxh008"; break;
                       case 13: sItem = "nw_wbwmxl008"; break;
                   }


            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(17) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh009"; break;
                       case 2: sItem = "nw_wblmcl002"; break;
                       case 3: sItem = "nw_wdbmqs002"; break;
                       case 4: sItem = "nw_wswmdg002"; break;
                       case 5: sItem = "nw_wspmka002"; break;
                       case 6: sItem = "nw_waxmhn002"; break;
                       case 7: sItem = "nw_wbwmsl009"; break;
                       case 8: sItem = "nw_wbwmxh008"; break;
                       case 9: sItem = "nw_wbwmxl008"; break;
                       case 10: sItem = "nw_wbwmsl010"; break;
                       case 11: sItem = "nw_wbwmxh009"; break;
                       case 12: sItem = "nw_wbwmxl009"; break;
                       case 13: sItem = "nw_wblmcl010"; break;
                       case 14: sItem = "nw_wdbmqs008"; break;
                       case 15: sItem = "nw_wswmdg008"; break;
                       case 16: sItem = "nw_wspmka008"; break;
                       case 17: sItem = "nw_waxmhn010"; break;
                   }
            }
            else  // * 2500 - 16500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmsl010"; break;
                       case 2: sItem = "nw_wbwmxh009"; break;
                       case 3: sItem = "nw_wbwmxl009"; break;
                       case 4: sItem = "nw_wblmcl010"; break;
                       case 5: sItem = "nw_wdbmqs008"; break;
                       case 6: sItem = "nw_wswmdg008"; break;
                       case 7: sItem = "nw_wspmka008"; break;
                       case 8: sItem = "nw_waxmhn010"; break;
                       case 9: sItem = "nw_wblmcl011"; break;
                       case 10: sItem = "nw_wdbmqs009"; break;
                       case 11: sItem = "nw_wswmdg009"; break;
                       case 12: sItem = "nw_wspmka009"; break;
                       case 13: sItem = "nw_waxmhn011"; break;
                   }
            }
          //dbSpeak("Generic Monk Weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateGenericMonkWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateGenericMonkWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        // The guts of CreateSpecificMonkWeapon, minus the creature reference.
        void CreateSpecificMonkWeaponByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 800
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh003"; break;
                       case 2: sItem = "nw_wthmsh006"; break;
                       case 3: CreateGenericMonkWeaponByHD(oTarget, nHD + JUMP_LEVEL); return; break;
                  }

            }
            else if (GetRange(2, nHD))   // * 2500
            {
                  int nRandom = Random(8) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh003"; break;
                       case 2: sItem = "nw_wthmsh006"; break;
                       case 3: sItem = "nw_wthmsh004"; break;
                       case 4: sItem = "nw_wthmsh007"; break;
                       case 5: sItem = "NW_IT_MGLOVE016"; break;
                       case 6: sItem = "NW_IT_MGLOVE021"; break;
                       case 7: sItem = "NW_IT_MGLOVE026"; break;
                       case 8: CreateGenericMonkWeaponByHD(oTarget, nHD + JUMP_LEVEL); return; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(21) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh006"; break;
                       case 2: sItem = "nw_wthmsh004"; break;
                       case 3: sItem = "nw_wthmsh007"; break;
                       case 4: sItem = "nw_wbwmsl005"; break;
                       case 5: sItem = "nw_wbwmxh005"; break;
                       case 6: sItem = "nw_wspmka004"; break;
                       case 7: sItem = "nw_wbwmxl005"; break;
                       case 8: sItem = "nw_wspmka007"; break;
                       case 9: sItem = "nw_wswmdg006"; break;
                       case 10: sItem = "nw_wspmka005"; break;
                       case 11: sItem = "NW_IT_MGLOVE016"; break;
                       case 12: sItem = "NW_IT_MGLOVE021"; break;
                       case 13: sItem = "NW_IT_MGLOVE026"; break;

                       case 14: sItem = "NW_IT_MGLOVE017"; break;
                       case 15: sItem = "NW_IT_MGLOVE022"; break;
                       case 16: sItem = "NW_IT_MGLOVE027"; break;

                       case 17: sItem = "NW_IT_MGLOVE018"; break;
                       case 18: sItem = "NW_IT_MGLOVE023"; break;
                       case 19: sItem = "NW_IT_MGLOVE028"; break;

                       case 20: sItem = "NW_IT_MGLOVE029"; break;
                       case 21: sItem = "NW_IT_MGLOVE030"; break;


                   }

            }
            else if (GetRange(4, nHD))   // * 2500 -16500
            {
                  int nRandom = Random(22) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmsl005"; break;
                       case 2: sItem = "nw_wbwmxh005"; break;
                       case 3: sItem = "nw_wspmka004"; break;
                       case 4: sItem = "nw_wbwmxl005"; break;
                       case 5: sItem = "nw_wspmka007"; break;
                       case 6: sItem = "nw_wswmdg006"; break;
                       case 7: sItem = "nw_wspmka005"; break;
                       case 8: sItem = "nw_wblmcl004"; break;
                       case 9: sItem = "nw_wblmcl003"; break;
                       case 10: sItem = "nw_wbwmsl003"; break;
                       case 11: sItem = "nw_wbwmxh003"; break;
                       case 12: sItem = "nw_waxmhn004"; break;
                       case 13: sItem = "nw_wbwmxl003"; break;

                       case 14: sItem = "NW_IT_MGLOVE017"; break;
                       case 15: sItem = "NW_IT_MGLOVE022"; break;

                       case 16: sItem = "NW_IT_MGLOVE018"; break;
                       case 17: sItem = "NW_IT_MGLOVE023"; break;
                       case 18: sItem = "NW_IT_MGLOVE028"; break;

                       case 19: sItem = "NW_IT_MGLOVE029"; break;
                       case 20: sItem = "NW_IT_MGLOVE030"; break;

                       case 21: sItem = "NW_IT_MGLOVE019"; break;
                       case 22: sItem = "NW_IT_MGLOVE024"; break;


                   }

            }
            else  // * 16000 +
            {
                  int nRandom = Random(24) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmxl003"; break;
                       case 2: sItem = "nw_wspmka006"; break;
                       case 3: sItem = "nw_wbwmxl004"; break;
                       case 4: sItem = "nw_wspmka003"; break;
                       case 5: sItem = "nw_wbwmxl007"; break;
                       case 6: sItem = "nw_waxmhn003"; break;
                       case 7: sItem = "nw_wblmcl005"; break;
                       case 8: sItem = "nw_wswmdg004"; break;
                       case 9: sItem = "nw_wbwmsl007"; break;
                       case 10: sItem = "nw_wbwmxh004"; break;
                       case 11: sItem = "nw_waxmhn005"; break;
                       case 12: sItem = "nw_wbwmxh007"; break;
                       case 13: sItem = "nw_wswmdg003"; break;
                       case 14: sItem = "nw_wswmdg007"; break;
                       case 15: sItem = "nw_wbwmsl006"; break;
                       case 16: sItem = "nw_wbwmsl008"; break;
                       case 17: sItem = "nw_wblmcl006"; break;
                       case 18: sItem = "nw_wbwmsl004"; break;
                       case 19: sItem = "nw_waxmhn006"; break;
                       case 20: sItem = "nw_wbwmxh006"; break;
                       case 21: sItem = "nw_wswmdg005"; break;
                       case 22: sItem = "nw_wbwmxl006"; break;

                       case 23: sItem = "NW_IT_MGLOVE020"; break;
                       case 24: sItem = "NW_IT_MGLOVE025"; break;

                   }

            }
           //dbSpeak("Specific Monk Weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);

        }
        void CreateSpecificMonkWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateSpecificMonkWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        // The guts of CreateGenericDruidWeapon, minus the creature reference.
        void CreateGenericDruidWeaponByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(8) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthdt001"; break;
                       case 2: sItem = "nw_wblcl001"; break;
                       case 3: sItem = "nw_wdbqs001"; break;
                       case 4: sItem = "nw_wplss001"; break;
                       case 5: sItem = "nw_wswdg001"; break;
                       case 6: sItem = "nw_wspsc001"; break;
                       case 7: sItem = "nw_wswsc001"; break;
                       case 8: sItem = "nw_wthmdt002"; break;
                   }
            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(11) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthdt001"; break;
                       case 2: sItem = "nw_wblcl001"; break;
                       case 3: sItem = "nw_wdbqs001"; break;
                       case 4: sItem = "nw_wplss001"; break;
                       case 5: sItem = "nw_wswdg001"; break;
                       case 6: sItem = "nw_wspsc001"; break;
                       case 7: sItem = "nw_wswsc001"; break;
                       case 8: sItem = "nw_wthmdt002"; break;
                       case 9: sItem = "nw_wthmdt005"; break;
                       case 10: sItem = "nw_wbwmsl001"; break;
                       case 11: sItem = "nw_wthmdt008"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmdt005"; break;
                       case 2: sItem = "nw_wbwmsl001"; break;
                       case 3: sItem = "nw_wthmdt008"; break;
                       case 4: sItem = "nw_wthmdt009"; break;
                       case 5: sItem = "nw_wthmdt006"; break;
                       case 6: sItem = "nw_wblmcl002"; break;
                       case 7: sItem = "nw_wdbmqs002"; break;
                       case 8: sItem = "nw_wplmss002"; break;
                       case 9: sItem = "nw_wswmdg002"; break;
                       case 10: sItem = "nw_wspmsc002"; break;
                       case 11: sItem = "nw_wswmsc002"; break;
                       case 12: sItem = "nw_wthmdt003"; break;
                       case 13: sItem = "nw_wbwmsl009"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(19) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmdt009"; break;
                       case 2: sItem = "nw_wthmdt006"; break;
                       case 3: sItem = "nw_wblmcl002"; break;
                       case 4: sItem = "nw_wdbmqs002"; break;
                       case 5: sItem = "nw_wplmss002"; break;
                       case 6: sItem = "nw_wswmdg002"; break;
                       case 7: sItem = "nw_wspmsc002"; break;
                       case 8: sItem = "nw_wswmsc002"; break;
                       case 9: sItem = "nw_wthmdt003"; break;
                       case 10: sItem = "nw_wbwmsl009"; break;
                       case 11: sItem = "nw_wthmdt007"; break;
                       case 12: sItem = "nw_wthmdt004"; break;
                       case 13: sItem = "nw_wbwmsl010"; break;
                       case 14: sItem = "nw_wblmcl010"; break;
                       case 15: sItem = "nw_wdbmqs008"; break;
                       case 16: sItem = "nw_wplmss010"; break;
                       case 17: sItem = "nw_wswmdg008"; break;
                       case 18: sItem = "nw_wspmsc010"; break;
                       case 19: sItem = "nw_wswmsc010"; break;
                   }

            }
            else  // * 2500 - 16500
            {
                  int nRandom = Random(15) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmdt007"; break;
                       case 2: sItem = "nw_wthmdt004"; break;
                       case 3: sItem = "nw_wbwmsl010"; break;
                       case 4: sItem = "nw_wblmcl010"; break;
                       case 5: sItem = "nw_wdbmqs008"; break;
                       case 6: sItem = "nw_wplmss010"; break;
                       case 7: sItem = "nw_wswmdg008"; break;
                       case 8: sItem = "nw_wspmsc010"; break;
                       case 9: sItem = "nw_wswmsc010"; break;
                       case 10: sItem = "nw_wblmcl011"; break;
                       case 11: sItem = "nw_wdbmqs009"; break;
                       case 12: sItem = "nw_wplmss011"; break;
                       case 13: sItem = "nw_wswmdg009"; break;
                       case 14: sItem = "nw_wspmsc011"; break;
                       case 15: sItem = "nw_wswmsc011"; break;
                   }

            }
          //dbSpeak("Generic Druid weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);


        }
        void CreateGenericDruidWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateGenericDruidWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        // The guts of CreateSpecificDruidWeapon, minus the creature reference.
        void CreateSpecificDruidWeaponByHD(object oTarget, int nHD)
        {

            string sItem = "";

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericDruidWeaponByHD(oTarget, nHD + JUMP_LEVEL); return;

            }
            else if (GetRange(2, nHD))   // * 2500
            {
                CreateGenericDruidWeaponByHD(oTarget, nHD + JUMP_LEVEL); return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs005"; break;
                       case 2: sItem = "nw_wdbmqs006"; break;
                       case 3: sItem = "nw_wbwmsl005"; break;
                       case 4: sItem = "nw_wswmdg006"; break;
                       case 5: CreateGenericDruidWeaponByHD(oTarget, nHD + JUMP_LEVEL); return; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 -16500
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs005"; break;
                       case 2: sItem = "nw_wdbmqs006"; break;
                       case 3: sItem = "nw_wbwmsl005"; break;
                       case 4: sItem = "nw_wswmdg006"; break;
                       case 5: sItem = "nw_wblmcl004"; break;
                       case 6: sItem = "nw_wdbmqs004"; break;
                       case 7: sItem = "nw_wblmcl003"; break;
                       case 8: sItem = "nw_wbwmsl003"; break;
                       case 9: sItem = "nw_wswmsc004"; break;
                       case 10: sItem = "nw_wplmss005"; break;
                   }

            }
            else  // * 16000 +
            {
                  int nRandom = Random(18) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs003"; break;
                       case 2: sItem = "nw_wblmcl005"; break;
                       case 3: sItem = "nw_wplmss007"; break;
                       case 4: sItem = "nw_wswmdg004"; break;
                       case 5: sItem = "nw_wbwmsl007"; break;
                       case 6: sItem = "nw_wplmss006"; break;
                       case 7: sItem = "nw_wswmsc006"; break;
                       case 8: sItem = "nw_wswmdg003"; break;
                       case 9: sItem = "nw_wswmdg007"; break;
                       case 10: sItem = "nw_wswmsc007"; break;
                       case 11: sItem = "nw_wbwmsl006"; break;
                       case 12: sItem = "nw_wbwmsl008"; break;
                       case 13: sItem = "nw_wdbmqs007"; break;
                       case 14: sItem = "nw_wblmcl006"; break;
                       case 15: sItem = "nw_wbwmsl004"; break;
                       case 16: sItem = "nw_wswmsc005"; break;
                       case 17: sItem = "nw_wplmss004"; break;
                       case 18: sItem = "nw_wswmdg005"; break;
                   }

            }
          //dbSpeak("specific druid weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);

        }
        void CreateSpecificDruidWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateSpecificDruidWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        // The guts of CreateGenericWizardWeapon, minus the creature reference.
        void CreateGenericWizardWeaponByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblcl001"; break;
                       case 2: sItem = "nw_wdbqs001"; break;
                       case 3: sItem = "nw_wswdg001"; break;
                       case 4: sItem = "nw_wbwxh001"; break;
                       case 5: sItem = "nw_wbwxl001"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(6) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblcl001"; break;
                       case 2: sItem = "nw_wdbqs001"; break;
                       case 3: sItem = "nw_wswdg001"; break;
                       case 4: sItem = "nw_wbwxh001"; break;
                       case 5: sItem = "nw_wbwxl001"; break;
                       case 6: sItem = "nw_wbwmxl002"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(6) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmxl002"; break;
                       case 2: sItem = "nw_wblmcl002"; break;
                       case 3: sItem = "nw_wdbmqs002"; break;
                       case 4: sItem = "nw_wswmdg002"; break;
                       case 5: sItem = "nw_wbwmxh008"; break;
                       case 6: sItem = "nw_wbwmxl008"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmcl002"; break;
                       case 2: sItem = "nw_wdbmqs002"; break;
                       case 3: sItem = "nw_wswmdg002"; break;
                       case 4: sItem = "nw_wbwmxh008"; break;
                       case 5: sItem = "nw_wbwmxl008"; break;
                       case 6: sItem = "nw_wbwmxh009"; break;
                       case 7: sItem = "nw_wbwmxl009"; break;
                       case 8: sItem = "nw_wblmcl010"; break;
                       case 9: sItem = "nw_wdbmqs008"; break;
                       case 10: sItem = "nw_wswmdg008"; break;
                   }

            }
            else  // * 2500 - 16500
            {
                  int nRandom = Random(8) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmxh009"; break;
                       case 2: sItem = "nw_wbwmxl009"; break;
                       case 3: sItem = "nw_wblmcl010"; break;
                       case 4: sItem = "nw_wdbmqs008"; break;
                       case 5: sItem = "nw_wswmdg008"; break;
                       case 6: sItem = "nw_wblmcl011"; break;
                       case 7: sItem = "nw_wdbmqs009"; break;
                       case 8: sItem = "nw_wswmdg009"; break;
                   }

            }
          //dbSpeak("Generic Wizard or Sorcerer Weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);

        }
        void CreateGenericWizardWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateGenericWizardWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        // The guts of CreateSpecificWizardWeapon, minus the creature reference.
        void CreateSpecificWizardWeaponByHD(object oTarget, int nHD)
        {

            string sItem = "";

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericWizardWeaponByHD(oTarget, nHD + JUMP_LEVEL); return;
            }
            else if (GetRange(2, nHD))   // * 2500
            {
                CreateGenericWizardWeaponByHD(oTarget, nHD + JUMP_LEVEL); return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs005"; break;
                       case 2: sItem = "nw_wdbmqs006"; break;
                       case 3: sItem = "nw_wbwmxh005"; break;
                       case 4: sItem = "nw_wbwmxl005"; break;
                       case 5: sItem = "nw_wswmdg006"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 -16500
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs005"; break;
                       case 2: sItem = "nw_wdbmqs006"; break;
                       case 3: sItem = "nw_wbwmxh005"; break;
                       case 4: sItem = "nw_wbwmxl005"; break;
                       case 5: sItem = "nw_wswmdg006"; break;
                       case 6: sItem = "nw_wblmcl004"; break;
                       case 7: sItem = "nw_wdbmqs004"; break;
                       case 8: sItem = "nw_wblmcl003"; break;
                       case 9: sItem = "nw_wbwmxh003"; break;
                       case 10: sItem = "nw_wbwmxl003"; break;
                   }

            }
            else  // * 16000 +
            {
                  int nRandom = Random(15) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmxl003"; break;
                       case 2: sItem = "nw_wdbmqs003"; break;
                       case 3: sItem = "nw_wbwmxl004"; break;
                       case 4: sItem = "nw_wbwmxl007"; break;
                       case 5: sItem = "nw_wblmcl005"; break;
                       case 6: sItem = "nw_wswmdg004"; break;
                       case 7: sItem = "nw_wbwmxh004"; break;
                       case 8: sItem = "nw_wbwmxh007"; break;
                       case 9: sItem = "nw_wswmdg003"; break;
                       case 10: sItem = "nw_wswmdg007"; break;
                       case 11: sItem = "nw_wdbmqs007"; break;
                       case 12: sItem = "nw_wblmcl006"; break;
                       case 13: sItem = "nw_wbwmxh006"; break;
                       case 14: sItem = "nw_wswmdg005"; break;
                       case 15: sItem = "nw_wbwmxl006"; break;
                   }

            }
          //dbSpeak("Specific Wizard or Sorcerer Weapon");

           dbCreateItemOnObject(sItem, oTarget, 1);

        }
        void CreateSpecificWizardWeapon(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateSpecificWizardWeaponByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        void CreateGenericSimple(object oTarget, object oAdventurer, int nModifier = 0)
        {
           string sItem = "";
           int nHD = GetHitDice(oAdventurer) + nModifier;

            if (GetRange(1, nHD))    // * 200
            {
                int nRandom = d12();
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthdt001"; break;
                    case 2: sItem = "nw_wblcl001"; break;
                    case 3: sItem = "nw_wbwsl001"; break;
                    case 4: sItem = "nw_wplss001"; break;
                    case 5: sItem = "nw_wdbqs001"; break;
                    case 6: sItem = "nw_wswdg001"; break;
                    case 7: sItem = "nw_wblml001"; break;
                    case 8: sItem = "nw_wbwxh001"; break;
                    case 9: sItem = "nw_wspsc001"; break;
                    case 10: sItem = "nw_wblms001"; break;
                    case 11: sItem = "nw_wbwxl001"; break;
                    case 12: sItem = "nw_wthmdt002"; break;
                }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                int nRandom = Random(17) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthdt001"; break;
                    case 2: sItem = "nw_wblcl001"; break;
                    case 3: sItem = "nw_wbwsl001"; break;
                    case 4: sItem = "nw_wplss001"; break;
                    case 5: sItem = "nw_wdbqs001"; break;
                    case 6: sItem = "nw_wswdg001"; break;
                    case 7: sItem = "nw_wblml001"; break;
                    case 8: sItem = "nw_wbwxh001"; break;
                    case 9: sItem = "nw_wspsc001"; break;
                    case 10: sItem = "nw_wblms001"; break;
                    case 11: sItem = "nw_wbwxl001"; break;
                    case 12: sItem = "nw_wthmdt002"; break;
                    case 13: sItem = "nw_wthmdt005"; break;
                    case 14: sItem = "nw_wbwmsl001"; break;
                    case 15: sItem = "nw_wbwmxh002"; break;
                    case 16: sItem = "nw_wthmdt008"; break;
                    case 17: sItem = "nw_wbwmxl002"; break;
                }
            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                int nRandom = Random(19) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthmdt005"; break;
                    case 2: sItem = "nw_wbwmsl001"; break;
                    case 3: sItem = "nw_wbwmxh002"; break;
                    case 4: sItem = "nw_wthmdt008"; break;
                    case 5: sItem = "nw_wbwmxl002"; break;
                    case 6: sItem = "nw_wthmdt009"; break;
                    case 7: sItem = "nw_wthmdt006"; break;
                    case 8: sItem = "nw_wblmcl002"; break;
                    case 9: sItem = "nw_wplmss002"; break;
                    case 10: sItem = "nw_wdbmqs002"; break;
                    case 11: sItem = "nw_wswmdg002"; break;
                    case 12: sItem = "nw_wblmml002"; break;
                    case 13: sItem = "nw_wspmsc002"; break;
                    case 14: sItem = "nw_wblmms002"; break;
                    case 15: sItem = "nw_wthmdt003"; break;
                    case 16: sItem = "nw_wthmdt003"; break;
                    case 17: sItem = "nw_wbwmsl009"; break;
                    case 18: sItem = "nw_wbwmxh008"; break;
                    case 19: sItem = "nw_wbwmxl008"; break;
                }
            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                int nRandom = Random(27) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthmdt009"; break;
                    case 2: sItem = "nw_wthmdt006"; break;
                    case 3: sItem = "nw_wblmcl002"; break;
                    case 4: sItem = "nw_wplmss002"; break;
                    case 5: sItem = "nw_wdbmqs002"; break;
                    case 6: sItem = "nw_wswmdg002"; break;
                    case 7: sItem = "nw_wblmml002"; break;
                    case 8: sItem = "nw_wspmsc002"; break;
                    case 9: sItem = "nw_wblmms002"; break;
                    case 10: sItem = "nw_wthmdt003"; break;
                    case 11: sItem = "nw_wthmdt003"; break;
                    case 12: sItem = "nw_wbwmsl009"; break;
                    case 13: sItem = "nw_wbwmxh008"; break;
                    case 14: sItem = "nw_wbwmxl008"; break;
                    case 15: sItem = "nw_wthmdt007"; break;
                    case 16: sItem = "nw_wthmdt004"; break;
                    case 17: sItem = "nw_wbwmsl010"; break;
                    case 18: sItem = "nw_wbwmxh009"; break;
                    case 19: sItem = "nw_wbwmxl009"; break;
                    case 20: sItem = "nw_wbwmsl005"; break;
                    case 21: sItem = "nw_wblmcl010"; break;
                    case 22: sItem = "nw_wplmss010"; break;
                    case 23: sItem = "nw_wdbmqs008"; break;
                    case 24: sItem = "nw_wswmdg008"; break;
                    case 25: sItem = "nw_wblmml011"; break;
                    case 26: sItem = "nw_wspmsc010"; break;
                    case 27: sItem = "nw_wblmms010"; break;



                }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                int nRandom = Random(23) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthmdt007"; break;
                    case 2: sItem = "nw_wthmdt004"; break;
                    case 3: sItem = "nw_wbwmsl010"; break;
                    case 4: sItem = "nw_wbwmxh009"; break;
                    case 5: sItem = "nw_wbwmxl009"; break;
                    case 6: sItem = "nw_wbwmsl005"; break;
                    case 7: sItem = "nw_wblmcl010"; break;
                    case 8: sItem = "nw_wplmss010"; break;
                    case 9: sItem = "nw_wdbmqs008"; break;
                    case 10: sItem = "nw_wswmdg008"; break;
                    case 11: sItem = "nw_wblmml011"; break;
                    case 12: sItem = "nw_wspmsc010"; break;
                    case 13: sItem = "nw_wblmms010"; break;
                    case 14: sItem = "nw_wblmms010"; break;
                    case 15: sItem = "nw_wblmms010"; break;
                    case 16: sItem = "nw_wblmms010"; break;
                    case 17: sItem = "nw_wblmcl011"; break;
                    case 18: sItem = "nw_wplmss011"; break;
                    case 19: sItem = "nw_wdbmqs009"; break;
                    case 20: sItem = "nw_wswmdg009"; break;
                    case 21: sItem = "nw_wblmml012"; break;
                    case 22: sItem = "nw_wspmsc011"; break;
                    case 23: sItem = "nw_wblmms011"; break;



                }
            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                int nRandom = Random(7) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wblmcl011"; break;
                    case 2: sItem = "nw_wplmss011"; break;
                    case 3: sItem = "nw_wdbmqs009"; break;
                    case 4: sItem = "nw_wswmdg009"; break;
                    case 5: sItem = "nw_wblmml012"; break;
                    case 6: sItem = "nw_wspmsc011"; break;
                    case 7: sItem = "nw_wblmms011"; break;



                }
            }
            //dbSpeak("Create Generic SImple; Specific = " + IntToString(nModifier));
            dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateGenericMartial(object oTarget, object oAdventurer, int nModifier = 0)
        {
           string sItem = "";

            int nHD = GetHitDice(oAdventurer) +nModifier;

            if (GetRange(1, nHD))    // * 200
            {
                int nRandom = Random(17) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthax001"; break;
                    case 2: sItem = "nw_wblhl001"; break;
                    case 3: sItem = "nw_waxhn001"; break;
                    case 4: sItem = "nw_wblfl001"; break;
                    case 5: sItem = "nw_waxbt001"; break;
                    case 6: sItem = "nw_wplhb001"; break;
                    case 7: sItem = "nw_wswss001"; break;
                    case 8: sItem = "nw_wblhw001"; break;
                    case 9: sItem = "nw_wblfh001"; break;
                    case 10: sItem = "nw_wswls001"; break;
                    case 11: sItem = "nw_wswsc001"; break;
                    case 12: sItem = "nw_waxgr001"; break;
                    case 13: sItem = "nw_wswrp001"; break;
                    case 14: sItem = "nw_wbwsh001"; break;
                    case 15: sItem = "nw_wswbs001"; break;
                    case 16: sItem = "nw_wswgs001"; break;
                    case 17: sItem = "nw_wbwln001"; break;
                }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                int nRandom = Random(20) + 1;
                switch (nRandom)
                {
                    case 1: sItem = "nw_wthax001"; break;
                    case 2: sItem = "nw_wblhl001"; break;
                    case 3: sItem = "nw_waxhn001"; break;
                    case 4: sItem = "nw_wblfl001"; break;
                    case 5: sItem = "nw_waxbt001"; break;
                    case 6: sItem = "nw_wplhb001"; break;
                    case 7: sItem = "nw_wswss001"; break;
                    case 8: sItem = "nw_wblhw001"; break;
                    case 9: sItem = "nw_wblfh001"; break;
                    case 10: sItem = "nw_wswls001"; break;
                    case 11: sItem = "nw_wswsc001"; break;
                    case 12: sItem = "nw_waxgr001"; break;
                    case 13: sItem = "nw_wswrp001"; break;
                    case 14: sItem = "nw_wbwsh001"; break;
                    case 15: sItem = "nw_wswbs001"; break;
                    case 16: sItem = "nw_wswgs001"; break;
                    case 17: sItem = "nw_wbwln001"; break;
                    case 18: sItem = "nw_wthmax002"; break;
                    case 19: sItem = "nw_wbwmsh002"; break;
                    case 20: sItem = "nw_wbwmln002"; break;
                }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                int nRandom = Random(20) + 1;
                switch (nRandom)
                {
                         case 1: sItem = "nw_wthmax002"; break;
                         case 2: sItem = "nw_wbwmsh002"; break;
                         case 3: sItem = "nw_wbwmln002"; break;
                         case 4: sItem = "nw_wblmhl002"; break;
                         case 5: sItem = "nw_waxmhn002"; break;
                         case 6: sItem = "nw_wblmfl002"; break;
                         case 7: sItem = "nw_waxmbt002"; break;
                         case 8: sItem = "nw_wplmhb002"; break;
                         case 9: sItem = "nw_wblmhw002"; break;
                         case 10: sItem = "nw_wblmfh002"; break;
                         case 11: sItem = "nw_wswmls002"; break;
                         case 12: sItem = "nw_wswmsc002"; break;
                         case 13: sItem = "nw_waxmgr002"; break;
                         case 14: sItem = "nw_wswmrp002"; break;
                         case 15: sItem = "nw_wswmbs002"; break;
                         case 16: sItem = "nw_wswmgs002"; break;
                         case 17: sItem = "nw_wthmax008"; break;
                         case 18: sItem = "nw_wbwmsh008"; break;
                         case 19: sItem = "nw_wbwmln008"; break;
                         case 20: sItem = "nw_wswmss002"; break;

                 }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                int nRandom = Random(33) + 1;
                switch (nRandom)
                {
                     case 1: sItem = "nw_wblmhl002"; break;
                     case 2: sItem = "nw_waxmhn002"; break;
                     case 3: sItem = "nw_wblmfl002"; break;
                     case 4: sItem = "nw_waxmbt002"; break;
                     case 5: sItem = "nw_wplmhb002"; break;
                     case 6: sItem = "nw_wblmhw002"; break;
                     case 7: sItem = "nw_wblmfh002"; break;
                     case 8: sItem = "nw_wswmls002"; break;
                     case 9: sItem = "nw_wswmsc002"; break;
                     case 10: sItem = "nw_waxmgr002"; break;
                     case 11: sItem = "nw_wswmrp002"; break;
                     case 12: sItem = "nw_wswmbs002"; break;
                     case 13: sItem = "nw_wswmgs002"; break;
                     case 14: sItem = "nw_wthmax008"; break;
                     case 15: sItem = "nw_wbwmsh008"; break;
                     case 16: sItem = "nw_wbwmln008"; break;
                     case 17: sItem = "nw_wbwmsh009"; break;
                     case 18: sItem = "nw_wbwmln009"; break;
                     case 19: sItem = "nw_wblmhl010"; break;
                     case 20: sItem = "nw_waxmhn010"; break;
                     case 21: sItem = "nw_wblmfl010"; break;
                     case 22: sItem = "nw_waxmbt010"; break;
                     case 23: sItem = "nw_wplmhb010"; break;
                     case 24: sItem = "nw_wblmhw011"; break;
                     case 25: sItem = "nw_wblmfh010"; break;
                     case 26: sItem = "nw_wswmls010"; break;
                     case 27: sItem = "nw_waxmgr009"; break;
                     case 28: sItem = "nw_wswmbs009"; break;
                     case 29: sItem = "nw_wswmgs011"; break;
                     case 30: sItem = "nw_wswmrp010"; break;
                    case 31: sItem = "nw_wswmsc010"; break;
                    case 32: sItem = "nw_wswmss002"; break;
                    case 33: sItem = "nw_wswmss009"; break;
                 }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(20) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmsh009"; break;
                       case 2: sItem = "nw_wbwmln009"; break;
                       case 3: sItem = "nw_wblmhl010"; break;
                       case 4: sItem = "nw_waxmhn010"; break;
                       case 5: sItem = "nw_wblmfl010"; break;
                       case 6: sItem = "nw_waxmbt010"; break;
                       case 7: sItem = "nw_wplmhb010"; break;
                       case 8: sItem = "nw_wblmhw011"; break;
                       case 9: sItem = "nw_wblmfh010"; break;
                       case 10: sItem = "nw_wswmls010"; break;
                       case 11: sItem = "nw_waxmgr009"; break;
                       case 12: sItem = "nw_wswmbs009"; break;
                       case 13: sItem = "nw_wswmgs011"; break;
                       case 14: sItem = "nw_wthmax009"; break;
                        case 15: sItem = "nw_wswmrp010"; break;
                        case 16: sItem = "nw_wswmrp011"; break;
                        case 17: sItem = "nw_wswmsc010"; break;
                        case 18: sItem = "nw_wswmss009"; break;
                        case 19: sItem = "nw_wswmsc011"; break;
                        case 20: sItem = "nw_wswmss011"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(14) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmax009"; break;
                       case 2: sItem = "nw_waxmhn011"; break;
                       case 3: sItem = "nw_wblmfl011"; break;
                       case 4: sItem = "nw_waxmbt011"; break;
                       case 5: sItem = "nw_wplmhb011"; break;
                       case 6: sItem = "nw_wblmhw012"; break;
                       case 7: sItem = "nw_wblmfh011"; break;
                       case 8: sItem = "nw_wswmls012"; break;
                       case 9: sItem = "nw_waxmgr011"; break;
                       case 10: sItem = "nw_wswmbs010"; break;
                       case 11: sItem = "nw_wswmgs012"; break;
                        case 12: sItem = "nw_wswmrp011"; break;
                        case 13: sItem = "nw_wswmsc011"; break;
                        case 14: sItem = "nw_wswmss011"; break;
                   }

            }

            //dbSpeak("Create Generic Martial");
           dbCreateItemOnObject(sItem, oTarget, 1);
        }

        // The guts of CreateGenericExotic, minus the creature reference.
        void CreateGenericExoticByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthsh001"; break;
                       case 2: sItem = "nw_wspka001"; break;
                       case 3: sItem = "nw_wspku001"; break;
                       case 4: sItem = "nw_wplsc001"; break;
                       case 5: sItem = "nw_wdbax001"; break;
                       case 6: sItem = "nw_wdbma001"; break;
                       case 7: sItem = "nw_wswka001"; break;
                       case 8: sItem = "nw_wthmsh002"; break;
                       case 9: sItem = "nw_wdbsw001"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(17) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthsh001"; break;
                       case 2: sItem = "nw_wspka001"; break;
                       case 3: sItem = "nw_wspku001"; break;
                       case 4: sItem = "nw_wplsc001"; break;
                       case 5: sItem = "nw_wdbax001"; break;
                       case 6: sItem = "nw_wdbma001"; break;
                       case 7: sItem = "nw_wswka001"; break;
                       case 8: sItem = "nw_wthmsh002"; break;
                       case 9: sItem = "nw_wdbsw001"; break;
                       case 10: sItem = "nw_wthmsh005"; break;
                       case 11: sItem = "nw_wspmka002"; break;
                       case 12: sItem = "nw_wspmku002"; break;
                       case 13: sItem = "nw_wplmsc002"; break;
                       case 14: sItem = "nw_wdbmax002"; break;
                       case 15: sItem = "nw_wdbmma002"; break;
                       case 16: sItem = "nw_wswmka002"; break;
                       case 17: sItem = "nw_wdbmsw002"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbsw001"; break;
                       case 2: sItem = "nw_wthmsh005"; break;
                       case 3: sItem = "nw_wspmka002"; break;
                       case 4: sItem = "nw_wspmku002"; break;
                       case 5: sItem = "nw_wplmsc002"; break;
                       case 6: sItem = "nw_wdbmax002"; break;
                       case 7: sItem = "nw_wdbmma002"; break;
                       case 8: sItem = "nw_wswmka002"; break;
                       case 9: sItem = "nw_wdbmsw002"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(17) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh005"; break;
                       case 2: sItem = "nw_wspmka002"; break;
                       case 3: sItem = "nw_wspmku002"; break;
                       case 4: sItem = "nw_wplmsc002"; break;
                       case 5: sItem = "nw_wdbmax002"; break;
                       case 6: sItem = "nw_wdbmma002"; break;
                       case 7: sItem = "nw_wswmka002"; break;
                       case 8: sItem = "nw_wdbmsw002"; break;
                       case 9: sItem = "nw_wthmsh008"; break;
                       case 10: sItem = "nw_wspmka008"; break;
                       case 11: sItem = "nw_wspmku008"; break;
                       case 12: sItem = "nw_wplmsc010"; break;
                       case 13: sItem = "nw_wdbmax010"; break;
                       case 14: sItem = "nw_wdbmma010"; break;
                       case 15: sItem = "nw_wswmka010"; break;
                       case 16: sItem = "nw_wdbmsw010"; break;
                       case 17: sItem = "nw_wthmsh009"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wspmka008"; break;
                       case 2: sItem = "nw_wspmku008"; break;
                       case 3: sItem = "nw_wplmsc010"; break;
                       case 4: sItem = "nw_wdbmax010"; break;
                       case 5: sItem = "nw_wdbmma010"; break;
                       case 6: sItem = "nw_wswmka010"; break;
                       case 7: sItem = "nw_wdbmsw010"; break;
                       case 8: sItem = "nw_wthmsh009"; break;
                       case 9: sItem = "nw_wspmka009"; break;
                       case 10: sItem = "nw_wspmku009"; break;
                       case 11: sItem = "nw_wplmsc011"; break;
                       case 12: sItem = "nw_wdbmax011"; break;
                       case 13: sItem = "nw_wdbmma011"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
            int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmsw010"; break;
                       case 2: sItem = "nw_wthmsh009"; break;
                       case 3: sItem = "nw_wspmka009"; break;
                       case 4: sItem = "nw_wspmku009"; break;
                       case 5: sItem = "nw_wplmsc011"; break;
                       case 6: sItem = "nw_wdbmax011"; break;
                       case 7: sItem = "nw_wdbmma011"; break;
                       case 8: sItem = "nw_wswmka011"; break;
                       case 9: sItem = "nw_wdbmsw011"; break;
                   }

            }
                  //dbSpeak("Create generic exotic");

           dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateGenericExotic(object oTarget, object oAdventurer, int nModifier = 0)
        {
            CreateGenericExoticByHD(oTarget, GetHitDice(oAdventurer) + nModifier);
        }

        void CreateGenericLightArmor(object oTarget, object oAdventurer, int nModifier = 0)
        {
            string sItem = "";

            int nHD = GetHitDice(oAdventurer) + nModifier;

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_aarcl009"; break;
                       case 2: sItem = "nw_ashsw001"; break;
                       case 3: sItem = "nw_aarcl001"; break;
                       case 4: sItem = "nw_aarcl002"; break;
                       case 5: sItem = "nw_aarcl012"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_aarcl009"; break;
                       case 2: sItem = "nw_ashsw001"; break;
                       case 3: sItem = "nw_aarcl001"; break;
                       case 4: sItem = "nw_aarcl002"; break;
                       case 5: sItem = "nw_aarcl012"; break;
                       case 6: sItem = "nw_maarcl043"; break;
                       case 7: sItem = "nw_ashmsw002"; break;
                       case 8: sItem = "nw_maarcl044"; break;
                       case 9: sItem = "nw_maarcl045"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(8) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl043"; break;
                       case 2: sItem = "nw_ashmsw002"; break;
                       case 3: sItem = "nw_maarcl044"; break;
                       case 4: sItem = "nw_maarcl045"; break;
                       case 5: sItem = "nw_maarcl072"; break;
                       case 6: sItem = "nw_ashmsw008"; break;
                       case 7: sItem = "nw_maarcl071"; break;
                       case 8: sItem = "nw_maarcl075"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl072"; break;
                       case 2: sItem = "nw_ashmsw008"; break;
                       case 3: sItem = "nw_maarcl071"; break;
                       case 4: sItem = "nw_maarcl075"; break;
                       case 5: sItem = "nw_maarcl084"; break;
                       case 6: sItem = "nw_ashmsw009"; break;
                       case 7: sItem = "nw_maarcl083"; break;
                       case 8: sItem = "nw_maarcl087"; break;
                       case 9: sItem = "nw_maarcl079"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl084"; break;
                       case 2: sItem = "nw_ashmsw009"; break;
                       case 3: sItem = "nw_maarcl083"; break;
                       case 4: sItem = "nw_maarcl087"; break;
                       case 5: sItem = "nw_maarcl079"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl084"; break;
                       case 2: sItem = "nw_ashmsw009"; break;
                       case 3: sItem = "nw_maarcl083"; break;
                       case 4: sItem = "nw_maarcl087"; break;
                       case 5: sItem = "nw_maarcl079"; break;
                   }

            }
                  //dbSpeak("Create Generic light");

           dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateGenericMediumArmor(object oTarget, object oAdventurer, int nModifier = 0)
        {
            int nHD = GetHitDice(oAdventurer) + nModifier;
            string sItem = "";
            if (GetRange(1, nHD))    // * 200
            {
                 int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_arhe001"; break;
                       case 2: sItem = "nw_arhe002"; break;
                       case 3: sItem = "nw_arhe003"; break;
                       case 4: sItem = "nw_arhe004"; break;
                       case 5: sItem = "nw_arhe005"; break;
                       case 6: sItem = "nw_aarcl008"; break;
                       case 7: sItem = "nw_ashlw001"; break;
                       case 8: sItem = "nw_aarcl003"; break;
                       case 9: sItem = "nw_aarcl004"; break;
                       case 10: sItem = "nw_aarcl010"; break;
                   }
            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(17) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_arhe001"; break;
                       case 2: sItem = "nw_arhe002"; break;
                       case 3: sItem = "nw_arhe003"; break;
                       case 4: sItem = "nw_arhe004"; break;
                       case 5: sItem = "nw_arhe005"; break;
                       case 6: sItem = "nw_aarcl008"; break;
                       case 7: sItem = "nw_ashlw001"; break;
                       case 8: sItem = "nw_aarcl003"; break;
                       case 9: sItem = "nw_aarcl004"; break;
                       case 10: sItem = "nw_aarcl010"; break;
                       case 11: sItem = "nw_maarcl047"; break;
                       case 12: sItem = "nw_ashmlw002"; break;
                       case 13: sItem = "nw_maarcl046"; break;
                       case 14: sItem = "nw_maarcl048"; break;
                       case 15: sItem = "nw_maarcl035"; break;
                       case 16: sItem = "nw_maarcl049"; break;
                       case 17: sItem = "nw_maarcl050"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl047"; break;
                       case 2: sItem = "nw_ashmlw002"; break;
                       case 3: sItem = "nw_maarcl046"; break;
                       case 4: sItem = "nw_maarcl048"; break;
                       case 5: sItem = "nw_maarcl035"; break;
                       case 6: sItem = "nw_maarcl049"; break;
                       case 7: sItem = "nw_maarcl050"; break;
                       case 8: sItem = "nw_maarcl070"; break;
                       case 9: sItem = "nw_ashmlw008"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                   int nRandom = Random(14) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl035"; break;
                       case 2: sItem = "nw_maarcl049"; break;
                       case 3: sItem = "nw_maarcl050"; break;
                       case 4: sItem = "nw_maarcl070"; break;
                       case 5: sItem = "nw_ashmlw008"; break;
                       case 6: sItem = "nw_maarcl067"; break;
                       case 7: sItem = "nw_maarcl073"; break;
                       case 8: sItem = "nw_maarcl065"; break;
                       case 9: sItem = "nw_maarcl066"; break;
                       case 10: sItem = "nw_maarcl082"; break;
                       case 11: sItem = "nw_ashmlw009"; break;
                       case 12: sItem = "nw_maarcl085"; break;
                       case 13: sItem = "nw_maarcl077"; break;
                       case 14: sItem = "nw_maarcl078"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(11) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl070"; break;
                       case 2: sItem = "nw_ashmlw008"; break;
                       case 3: sItem = "nw_maarcl067"; break;
                       case 4: sItem = "nw_maarcl073"; break;
                       case 5: sItem = "nw_maarcl065"; break;
                       case 6: sItem = "nw_maarcl066"; break;
                       case 7: sItem = "nw_maarcl082"; break;
                       case 8: sItem = "nw_ashmlw009"; break;
                       case 9: sItem = "nw_maarcl085"; break;
                       case 10: sItem = "nw_maarcl077"; break;
                       case 11: sItem = "nw_maarcl078"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(11) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl070"; break;
                       case 2: sItem = "nw_ashmlw008"; break;
                       case 3: sItem = "nw_maarcl067"; break;
                       case 4: sItem = "nw_maarcl073"; break;
                       case 5: sItem = "nw_maarcl065"; break;
                       case 6: sItem = "nw_maarcl066"; break;
                       case 7: sItem = "nw_maarcl082"; break;
                       case 8: sItem = "nw_ashmlw009"; break;
                       case 9: sItem = "nw_maarcl085"; break;
                       case 10: sItem = "nw_maarcl077"; break;
                       case 11: sItem = "nw_maarcl078"; break;
                   }

            }
                  //dbSpeak("Create Generic medium");

           dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateGenericHeavyArmor(object oTarget, object oAdventurer, int nModifier = 0)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer) + nModifier;

            if (GetRange(1, nHD))    // * 200
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_ashto001"; break;
                       case 2: sItem = "nw_aarcl005"; break;
                       case 3: sItem = "nw_aarcl011"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 800
            {
                  int nRandom = Random(6) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_ashto001"; break;
                       case 2: sItem = "nw_aarcl005"; break;
                       case 3: sItem = "nw_aarcl011"; break;
                       case 4: sItem = "nw_aarcl006"; break;
                       case 5: sItem = "nw_ashmto002"; break;
                       case 6: sItem = "nw_maarcl051"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_aarcl005"; break;
                       case 2: sItem = "nw_aarcl011"; break;
                       case 3: sItem = "nw_aarcl006"; break;
                       case 4: sItem = "nw_ashmto002"; break;
                       case 5: sItem = "nw_maarcl051"; break;
                       case 6: sItem = "nw_maarcl052"; break;
                       case 7: sItem = "nw_aarcl007"; break;
                       case 8: sItem = "nw_maarcl053"; break;
                       case 9: sItem = "nw_ashmto008"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(15) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl051"; break;
                       case 2: sItem = "nw_maarcl052"; break;
                       case 3: sItem = "nw_aarcl007"; break;
                       case 4: sItem = "nw_maarcl053"; break;
                       case 5: sItem = "nw_ashmto008"; break;
                       case 6: sItem = "nw_maarcl064"; break;
                       case 7: sItem = "nw_maarcl074"; break;
                       case 8: sItem = "nw_maarcl069"; break;
                       case 9: sItem = "nw_maarcl068"; break;
                       case 10: sItem = "nw_ashmto003"; break;
                       case 11: sItem = "nw_ashmto009"; break;
                       case 12: sItem = "nw_maarcl076"; break;
                       case 13: sItem = "nw_maarcl086"; break;
                       case 14: sItem = "nw_maarcl081"; break;
                       case 15: sItem = "nw_maarcl080"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_ashmto008"; break;
                       case 2: sItem = "nw_maarcl064"; break;
                       case 3: sItem = "nw_maarcl074"; break;
                       case 4: sItem = "nw_maarcl069"; break;
                       case 5: sItem = "nw_maarcl068"; break;
                       case 6: sItem = "nw_ashmto009"; break;
                       case 7: sItem = "nw_maarcl076"; break;
                       case 8: sItem = "nw_maarcl086"; break;
                       case 9: sItem = "nw_maarcl081"; break;
                       case 10: sItem = "nw_maarcl080"; break;
                   }


            }
            else if (GetRange(6, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_ashmto009"; break;
                       case 2: sItem = "nw_maarcl076"; break;
                       case 3: sItem = "nw_maarcl086"; break;
                       case 4: sItem = "nw_maarcl081"; break;
                       case 5: sItem = "nw_maarcl080"; break;
                   }

            }
                 // dbSpeak("Create Generic heavy");

           dbCreateItemOnObject(sItem, oTarget, 1);
        }
        // *
        // * SPECIC TREASURE ITEMS (re: Named Items)
        // *
        void CreateSpecificMiscItem(object oTarget,object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericMiscItem(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: CreateGenericMiscItem(oTarget, oAdventurer, JUMP_LEVEL); return; break;
                       case 2: sItem = "nw_maarcl057"; break;
                       case 3: sItem = "nw_it_mbelt005"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl057"; break;
                       case 2: sItem = "nw_it_mbelt005"; break;
                       case 3: sItem = "nw_maarcl101"; break;
                       case 4: sItem = "nw_maarcl102"; break;
                       case 5: sItem = "nw_maarcl103"; break;
                       case 6: sItem = "nw_it_mglove001"; break;
                       case 7: sItem = "nw_maarcl100"; break;
                       case 8: sItem = "nw_it_mbracer011"; break;
                       case 9: sItem = "nw_it_mmidmisc04"; break;
                       case 10: sItem = "nw_it_mring003"; break;
                       case 11: sItem = "nw_it_mbelt006"; break;
                       case 12: sItem = "nw_it_mbelt002"; break;
                       case 13: sItem = "nw_it_mmidmisc03"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(19) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl101"; break;
                       case 2: sItem = "nw_maarcl101"; break;
                       case 3: sItem = "nw_maarcl102"; break;
                       case 4: sItem = "nw_maarcl103"; break;
                       case 5: sItem = "nw_it_mglove001"; break;
                       case 6: sItem = "nw_maarcl100"; break;
                       case 7: sItem = "nw_it_mbracer011"; break;
                       case 8: sItem = "nw_it_mmidmisc04"; break;
                       case 9: sItem = "nw_it_mring003"; break;
                       case 10: sItem = "nw_it_mbelt006"; break;
                       case 11: sItem = "nw_it_mbelt002"; break;
                       case 12: sItem = "nw_it_mmidmisc03"; break;
                       case 13: sItem = "nw_it_mring002"; break;
                       case 14: sItem = "nw_it_mbelt004"; break;
                       case 15: sItem = "nw_it_mring005"; break;
                       case 16: sItem = "nw_it_mboots005"; break;
                       case 17: sItem = "nw_it_mring007"; break;
                       case 18: sItem = "nw_it_mneck003"; break;
                       case 19: sItem = "nw_it_mbelt007"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(15) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_it_mbelt002"; break;
                       case 2: sItem = "nw_it_mbelt002"; break;
                       case 3: sItem = "nw_it_mmidmisc03"; break;
                       case 4: sItem = "nw_it_mring002"; break;
                       case 5: sItem = "nw_it_mbelt004"; break;
                       case 6: sItem = "nw_it_mring005"; break;
                       case 7: sItem = "nw_it_mboots005"; break;
                       case 8: sItem = "nw_it_mring007"; break;
                       case 9: sItem = "nw_it_mneck003"; break;
                       case 10: sItem = "nw_it_mbelt007"; break;
                       case 11: sItem = "nw_it_mboots004"; break;
                       case 12: sItem = "nw_it_mboots003"; break;
                       case 13: sItem = "nw_it_mneck005"; break;
                       case 14: sItem = "nw_it_mbelt008"; break;
                       case 15: sItem = "nw_it_mring020"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(19) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_it_mboots004"; break;
                       case 2: sItem = "nw_it_mboots004"; break;
                       case 3: sItem = "nw_it_mboots003"; break;
                       case 4: sItem = "nw_it_mneck005"; break;
                       case 5: sItem = "nw_it_mbelt008"; break;
                       case 6: sItem = "nw_it_mring020"; break;
                       case 7: sItem = "nw_it_mbelt001"; break;
                       case 8: sItem = "nw_it_mring017"; break;
                       case 9: sItem = "nw_mcloth001"; break;
                       case 10: sItem = "nw_it_mneck019"; break;
                       case 11: sItem = "nw_it_mneck002"; break;
                       case 12: sItem = "nw_it_mneck004"; break;
                       case 13: sItem = "nw_it_mmidmisc01"; break;
                       case 14: sItem = "nw_mcloth002"; break;
                       case 15: sItem = "nw_mcloth003"; break;
                       case 16: sItem = "nw_mcloth004"; break;
                       case 17: sItem = "nw_it_mbelt003"; break;
                       // * new items
                       case 18: sItem = "NW_IT_MBELT020"; break;
                       case 19: sItem = "NW_IT_MBELT021"; break;
                   }

            }
            dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateSpecificRodStaffWand(object oTarget, object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericRodStaffWand(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                CreateGenericRodStaffWand(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(4) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wmgst004"; break;
                       case 2: sItem = "nw_wmgst006"; break;
                       case 3: sItem = "nw_wmgmrd003"; break;
                       case 4: sItem = "nw_wmgst004"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(7) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wmgmrd003"; break;
                       case 2: sItem = "nw_wmgst006"; break;
                       case 3: sItem = "nw_wmgmrd003"; break;
                       case 4: sItem = "nw_wmgst004"; break;
                       case 5: sItem = "nw_wmgst005"; break;
                       case 6: sItem = "nw_wmgmrd004"; break;
                       case 7: sItem = "nw_wmgrd002"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(8) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmcl012"; break;
                       case 2: sItem = "nw_wmgmrd003"; break;
                       case 3: sItem = "nw_wmgst004"; break;
                       case 4: sItem = "nw_wmgst005"; break;
                       case 5: sItem = "nw_wblmcl012"; break;
                       case 6: sItem = "nw_wmgmrd004"; break;
                       case 7: sItem = "nw_wmgst002"; break;
                       case 8: sItem = "nw_wmgmrd005"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(6) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wmgmrd004"; break;
                       case 2: sItem = "nw_wmgst002"; break;
                       case 3: sItem = "nw_wmgmrd005"; break;
                       case 4: sItem = "nw_wmgmrd002"; break;
                       case 5: sItem = "nw_wmgst003"; break;
                       case 6: sItem = "nw_wblmcl012"; break;
                   }

            }
                dbCreateItemOnObject(sItem, oTarget, 1);
        }


        void CreateSpecificSimple(object oTarget, object oAdventurer)
        {
           string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericSimple(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                CreateGenericSimple(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs005"; break;
                       case 2: sItem = "nw_wdbmqs005"; break;
                       case 3: sItem = "nw_wdbmqs006"; break;
                       case 4: sItem = "nw_wbwmxh005"; break;
                       case 5: sItem = "nw_wbwmxl005"; break;
                       case 6: sItem = "nw_wswmdg006"; break;
                       case 7: sItem = "nw_wblmml006"; break;
                       case 8: sItem = "nw_wspmsc004"; break;
                       case 9: sItem = "nw_wblmms007"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(22) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmqs006"; break;
                       case 2: sItem = "nw_wdbmqs005"; break;
                       case 3: sItem = "nw_wdbmqs006"; break;
                       case 4: sItem = "nw_wbwmxh005"; break;
                       case 5: sItem = "nw_wbwmxl005"; break;
                       case 6: sItem = "nw_wswmdg006"; break;
                       case 7: sItem = "nw_wblmml006"; break;
                       case 8: sItem = "nw_wspmsc004"; break;
                       case 9: sItem = "nw_wblmms007"; break;
                       case 10: sItem = "nw_wblmms003"; break;
                       case 11: sItem = "nw_wblmcl004"; break;
                       case 12: sItem = "nw_wspmsc006"; break;
                       case 13: sItem = "nw_wspmsc006"; break;
                       case 14: sItem = "nw_wdbmqs004"; break;
                       case 15: sItem = "nw_wblmcl003"; break;
                       case 16: sItem = "nw_wbwmsl003"; break;
                       case 17: sItem = "nw_wbwmxh003"; break;
                       case 18: sItem = "nw_wspmsc003"; break;
                       case 19: sItem = "nw_wplmss005"; break;
                       case 20: sItem = "nw_wplmss005"; break;
                       case 21: sItem = "nw_wbwmxl003"; break;
                       case 22: sItem = "nw_wblmml004"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(27) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmms003"; break;
                       case 2: sItem = "nw_wblmms003"; break;
                       case 3: sItem = "nw_wblmcl004"; break;
                       case 4: sItem = "nw_wspmsc006"; break;
                       case 5: sItem = "nw_wspmsc006"; break;
                       case 6: sItem = "nw_wdbmqs004"; break;
                       case 7: sItem = "nw_wblmcl003"; break;
                       case 8: sItem = "nw_wbwmsl003"; break;
                       case 9: sItem = "nw_wbwmxh003"; break;
                       case 10: sItem = "nw_wspmsc003"; break;
                       case 11: sItem = "nw_wplmss005"; break;
                       case 12: sItem = "nw_wplmss005"; break;
                       case 13: sItem = "nw_wbwmxl003"; break;
                       case 14: sItem = "nw_wblmml004"; break;
                       case 15: sItem = "nw_wdbmqs003"; break;
                       case 16: sItem = "nw_wbwmxl004"; break;
                       case 17: sItem = "nw_wbwmxl007"; break;
                       case 18: sItem = "nw_wblmml005"; break;
                       case 19: sItem = "nw_wblmcl005"; break;
                       case 20: sItem = "nw_wplmss007"; break;
                       case 21: sItem = "nw_wswmdg004"; break;
                       case 22: sItem = "nw_wbwmsl007"; break;
                       case 23: sItem = "nw_wblmml007"; break;
                       case 24: sItem = "nw_wblmml007"; break;
                       case 25: sItem = "nw_wbwmxh004"; break;
                       case 26: sItem = "nw_wplmss006"; break;
                       case 27: sItem = "nw_wbwmxh007"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(31) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wbwmxl003"; break;
                       case 2: sItem = "nw_wbwmxl003"; break;
                       case 3: sItem = "nw_wblmml004"; break;
                       case 4: sItem = "nw_wdbmqs003"; break;
                       case 5: sItem = "nw_wbwmxl004"; break;
                       case 6: sItem = "nw_wbwmxl007"; break;
                       case 7: sItem = "nw_wblmml005"; break;
                       case 8: sItem = "nw_wblmcl005"; break;
                       case 9: sItem = "nw_wplmss007"; break;
                       case 10: sItem = "nw_wswmdg004"; break;
                       case 11: sItem = "nw_wbwmsl007"; break;
                       case 12: sItem = "nw_wblmml007"; break;
                       case 13: sItem = "nw_wblmml007"; break;
                       case 14: sItem = "nw_wbwmxh004"; break;
                       case 15: sItem = "nw_wplmss006"; break;
                       case 16: sItem = "nw_wbwmxh007"; break;
                       case 17: sItem = "nw_wblmms006"; break;
                       case 18: sItem = "nw_wswmdg003"; break;
                       case 19: sItem = "nw_wswmdg007"; break;
                       case 20: sItem = "nw_wblmms004"; break;
                       case 21: sItem = "nw_wbwmsl006"; break;
                       case 22: sItem = "nw_wbwmsl008"; break;
                       case 23: sItem = "nw_wblmml008"; break;
                       case 24: sItem = "nw_wdbmqs007"; break;
                       case 25: sItem = "nw_wblmcl006"; break;
                       case 26: sItem = "nw_wbwmsl004"; break;
                       case 27: sItem = "nw_wbwmxh006"; break;
                       case 28: sItem = "nw_wplmss004"; break;
                       case 29: sItem = "nw_wswmdg005"; break;
                       case 30: sItem = "nw_wbwmxl006"; break;
                       case 31: sItem = "nw_wspmsc005"; break;

                   }

            }
            dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateSpecificMartial(object oTarget, object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericMartial(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: CreateGenericMartial(oTarget, oAdventurer, JUMP_LEVEL); return; break;
                       case 2: sItem = "nw_wthmax005"; break;
                       case 3: sItem = "nw_wthmax007"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(14) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmax003"; break;
                       case 2: sItem = "nw_wthmax005"; break;
                       case 3: sItem = "nw_wthmax007"; break;
                       case 4: sItem = "nw_wthmax003"; break;
                       case 5: sItem = "nw_wthmax004"; break;
                       case 6: sItem = "nw_wthmax006"; break;
                       case 7: sItem = "nw_wswmrp004"; break;
                       case 8: sItem = "nw_wswmrp004"; break;
                       case 9: sItem = "nw_wblmfl004"; break;
                       case 10: sItem = "nw_wblmhl004"; break;
                       case 11: sItem = "nw_wbwmsh003"; break;
                       case 12: sItem = "nw_wblmhw006"; break;
                       case 13: sItem = "nw_wblmhw006"; break;
                       case 14: sItem = "nw_wbwmln004"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(28) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmfl005"; break;
                       case 2: sItem = "nw_wthmax007"; break;
                       case 3: sItem = "nw_wthmax003"; break;
                       case 4: sItem = "nw_wthmax004"; break;
                       case 5: sItem = "nw_wthmax006"; break;
                       case 6: sItem = "nw_wswmrp004"; break;
                       case 7: sItem = "nw_wswmrp004"; break;
                       case 8: sItem = "nw_wblmfl004"; break;
                       case 9: sItem = "nw_wblmhl004"; break;
                       case 10: sItem = "nw_wbwmsh003"; break;
                       case 11: sItem = "nw_wblmhw006"; break;
                       case 12: sItem = "nw_wblmhw006"; break;
                       case 13: sItem = "nw_wbwmln004"; break;
                       case 14: sItem = "nw_wblmfl005"; break;
                       case 15: sItem = "nw_wswmgs006"; break;
                       case 16: sItem = "nw_waxmgr003"; break;
                       case 17: sItem = "nw_wplmhb004"; break;
                       case 18: sItem = "nw_wblmhw005"; break;
                       case 19: sItem = "nw_wblmfh004"; break;
                       case 20: sItem = "nw_wblmfh008"; break;
                       case 21: sItem = "nw_wbwmsh006"; break;
                       case 22: sItem = "nw_wswmsc004"; break;
                       case 23: sItem = "nw_waxmgr006"; break;
                       case 24: sItem = "nw_wswmrp005"; break;
                       case 25: sItem = "nw_wswmls007"; break;
                       case 26: sItem = "nw_wswmgs004"; break;
                       case 27: sItem = "nw_waxmhn004"; break;
                       case 28: sItem = "nw_wswmbs005"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(42) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmhw006"; break;
                       case 2: sItem = "nw_wblmhw006"; break;
                       case 3: sItem = "nw_wblmhw006"; break;
                       case 4: sItem = "nw_wbwmln004"; break;
                       case 5: sItem = "nw_wblmfl005"; break;
                       case 6: sItem = "nw_wswmgs006"; break;
                       case 7: sItem = "nw_waxmgr003"; break;
                       case 8: sItem = "nw_wplmhb004"; break;
                       case 9: sItem = "nw_wblmhw005"; break;
                       case 10: sItem = "nw_wblmfh004"; break;
                       case 11: sItem = "nw_wblmfh008"; break;
                       case 12: sItem = "nw_wbwmsh006"; break;
                       case 13: sItem = "nw_wswmsc004"; break;
                       case 14: sItem = "nw_waxmgr006"; break;
                       case 15: sItem = "nw_wswmrp005"; break;
                       case 16: sItem = "nw_wswmls007"; break;
                       case 17: sItem = "nw_wswmgs004"; break;
                       case 18: sItem = "nw_waxmhn004"; break;
                       case 19: sItem = "nw_wswmbs005"; break;
                       case 20: sItem = "nw_wblmhl005"; break;
                       case 21: sItem = "nw_wblmhl011"; break;
                       case 22: sItem = "nw_wswmss005"; break;
                       case 23: sItem = "nw_wplmhb003"; break;
                       case 24: sItem = "nw_wbwmln007"; break;
                       case 25: sItem = "nw_wbwmln007"; break;
                       case 26: sItem = "nw_wbwmsh007"; break;
                       case 27: sItem = "nw_waxmbt006"; break;
                       case 28: sItem = "nw_wswmbs006"; break;
                       case 29: sItem = "nw_wblmfl007"; break;
                       case 30: sItem = "nw_waxmhn003"; break;
                       case 31: sItem = "nw_wblmhl006"; break;
                       case 32: sItem = "nw_wblmfl006"; break;
                       case 33: sItem = "nw_wswmls005"; break;
                       case 34: sItem = "nw_wswmss004"; break;
                       case 35: sItem = "nw_wbwmln006"; break;
                       case 36: sItem = "nw_wblmhw003"; break;
                       case 37: sItem = "nw_wblmfh006"; break;
                       case 38: sItem = "nw_wswmsc006"; break;
                       case 39: sItem = "nw_waxmhn005"; break;
                       case 40: sItem = "nw_wblmfh003"; break;
                       case 41: sItem = "nw_wswmls006"; break;
                       case 42: sItem = "nw_wswmrp007"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(55) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wblmhl005"; break;
                       case 2: sItem = "nw_wblmhl005"; break;
                       case 3: sItem = "nw_wblmhl011"; break;
                       case 4: sItem = "nw_wswmss005"; break;
                       case 5: sItem = "nw_wplmhb003"; break;
                       case 6: sItem = "nw_wbwmln007"; break;
                       case 7: sItem = "nw_wbwmln007"; break;
                       case 8: sItem = "nw_wbwmsh007"; break;
                       case 9: sItem = "nw_waxmbt006"; break;
                       case 10: sItem = "nw_wswmbs006"; break;
                       case 11: sItem = "nw_wblmfl007"; break;
                       case 12: sItem = "nw_waxmhn003"; break;
                       case 13: sItem = "nw_wblmhl006"; break;
                       case 14: sItem = "nw_wblmfl006"; break;
                       case 15: sItem = "nw_wswmls005"; break;
                       case 16: sItem = "nw_wswmss004"; break;
                       case 17: sItem = "nw_wbwmln006"; break;
                       case 18: sItem = "nw_wblmhw003"; break;
                       case 19: sItem = "nw_wblmfh006"; break;
                       case 20: sItem = "nw_wswmsc006"; break;
                       case 21: sItem = "nw_waxmhn005"; break;
                       case 22: sItem = "nw_wblmfh003"; break;
                       case 23: sItem = "nw_wswmls006"; break;
                       case 24: sItem = "nw_wswmrp007"; break;
                       case 25: sItem = "nw_wswmgs005"; break;
                       case 26: sItem = "nw_wswmgs005"; break;
                       case 27: sItem = "nw_waxmgr005"; break;
                       case 28: sItem = "nw_wplmhb007"; break;
                       case 29: sItem = "nw_wswmsc007"; break;
                       case 30: sItem = "nw_wswmrp006"; break;
                       case 31: sItem = "nw_wswmss006"; break;
                       case 32: sItem = "nw_wblmhl009"; break;
                       case 33: sItem = "nw_wswmbs007"; break;
                       case 34: sItem = "nw_wbwmln005"; break;
                       case 35: sItem = "nw_wblmfh005"; break;
                       case 36: sItem = "nw_wswmgs003"; break;
                       case 37: sItem = "nw_waxmbt003"; break;
                       case 38: sItem = "nw_wswmls004"; break;
                       case 39: sItem = "nw_wbwmsh005"; break;
                       case 40: sItem = "nw_wbwmsh005"; break;
                       case 41: sItem = "nw_waxmbt004"; break;
                       case 42: sItem = "nw_waxmbt004"; break;
                       case 43: sItem = "nw_wblmhl003"; break;
                       case 44: sItem = "nw_wblmhl003"; break;
                       case 45: sItem = "nw_wswmbs003"; break;
                       case 46: sItem = "nw_waxmbt005"; break;
                       case 47: sItem = "nw_waxmhn006"; break;
                       case 48: sItem = "nw_wswmss003"; break;
                       case 49: sItem = "nw_wswmsc005"; break;
                       case 50: sItem = "nw_wplmhb006"; break;
                       case 51: sItem = "nw_wbwmsh004"; break;
                       case 52: sItem = "nw_wswmbs004"; break;
                       case 53: sItem = "nw_wbwmln003"; break;
                       case 54: sItem = "nw_wblmhw004"; break;
                       case 55: sItem = "nw_waxmgr004"; break;
                   }

            }
            dbCreateItemOnObject(sItem, oTarget, 1);
        }
        // The guts of CreateSpecificExotic, minus the creature reference.
        void CreateSpecificExoticByHD(object oTarget, int nHD)
        {
            string sItem = "";

            if (GetRange(1, nHD))    // * 800
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: CreateGenericExoticByHD(oTarget, nHD + JUMP_LEVEL); return; break;
                       case 2: sItem = "nw_wthmsh003"; break;
                       case 3: sItem = "nw_wthmsh006"; break;
                   }

            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: CreateGenericExoticByHD(oTarget, nHD + JUMP_LEVEL); return; break;
                       case 2: sItem = "nw_wthmsh003"; break;
                       case 3: sItem = "nw_wthmsh006"; break;
                       case 4: sItem = "nw_wthmsh004"; break;
                       case 5: sItem = "nw_wthmsh007"; break;
                   }

            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(14) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wthmsh006"; break;
                       case 2: sItem = "nw_wthmsh006"; break;
                       case 3: sItem = "nw_wthmsh004"; break;
                       case 4: sItem = "nw_wthmsh007"; break;
                       case 5: sItem = "nw_wspmku006"; break;
                       case 6: sItem = "nw_wdbmma003"; break;
                       case 7: sItem = "nw_wswmka005"; break;
                       case 8: sItem = "nw_wspmka004"; break;
                       case 9: sItem = "nw_wspmka007"; break;
                       case 10: sItem = "nw_wdbmax006"; break;
                       case 11: sItem = "nw_wdbmsw006"; break;
                       case 12: sItem = "nw_wspmku005"; break;
                       case 13: sItem = "nw_wdbmsw007"; break;
                       case 14: sItem = "nw_wspmka005"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(16) + 1;
                  switch (nRandom)
                  {
                       case 1:sItem = "nw_wthmsh007"; break;
                       case 2: sItem = "nw_wthmsh007"; break;
                       case 3: sItem = "nw_wspmku006"; break;
                       case 4: sItem = "nw_wdbmma003"; break;
                       case 5: sItem = "nw_wswmka005"; break;
                       case 6: sItem = "nw_wspmka004"; break;
                       case 7: sItem = "nw_wspmka007"; break;
                       case 8: sItem = "nw_wdbmax006"; break;
                       case 9: sItem = "nw_wdbmsw006"; break;
                       case 10: sItem = "nw_wspmku005"; break;
                       case 11: sItem = "nw_wdbmsw007"; break;
                       case 12: sItem = "nw_wspmka005"; break;
                       case 13: sItem = "nw_wplmsc003"; break;
                       case 14: sItem = "nw_wdbmax005"; break;
                       case 15: sItem = "nw_wspmku004"; break;
                       case 16: sItem = "nw_wdbmma005"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(17) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wplmsc003"; break;
                       case 2: sItem = "nw_wspmka005"; break;
                       case 3: sItem = "nw_wplmsc003"; break;
                       case 4: sItem = "nw_wdbmax005"; break;
                       case 5: sItem = "nw_wspmku004"; break;
                       case 6: sItem = "nw_wdbmma005"; break;
                       case 7: sItem = "nw_wdbmma005"; break;
                       case 8: sItem = "nw_wdbmax004"; break;
                       case 9: sItem = "nw_wdbmma004"; break;
                       case 10: sItem = "nw_wswmka007"; break;
                       case 11: sItem = "nw_wdbmsw005"; break;
                       case 12: sItem = "nw_wspmka006"; break;
                       case 13: sItem = "nw_wspmka003"; break;
                       case 14: sItem = "nw_wdbmax007"; break;
                       case 15: sItem = "nw_wplmsc006"; break;
                       case 16: sItem = "nw_wspmku007"; break;
                       case 17: sItem = "nw_wdbmma006"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(21) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_wdbmma005"; break;
                       case 2: sItem = "nw_wdbmma005"; break;
                       case 3: sItem = "nw_wdbmma005"; break;
                       case 4: sItem = "nw_wdbmax004"; break;
                       case 5: sItem = "nw_wdbmma004"; break;
                       case 6: sItem = "nw_wswmka007"; break;
                       case 7: sItem = "nw_wdbmsw005"; break;
                       case 8: sItem = "nw_wspmka006"; break;
                       case 9: sItem = "nw_wspmka003"; break;
                       case 10: sItem = "nw_wdbmax007"; break;
                       case 11: sItem = "nw_wplmsc006"; break;
                       case 12: sItem = "nw_wspmku007"; break;
                       case 13: sItem = "nw_wdbmma006"; break;
                       case 14: sItem = "nw_wspmku003"; break;
                       case 15: sItem = "nw_wswmka006"; break;
                       case 16: sItem = "nw_wplmsc005"; break;
                       case 17: sItem = "nw_wplmsc005"; break;
                       case 18: sItem = "nw_wswmka004"; break;
                       case 19: sItem = "nw_wswmka004"; break;
                       case 20: sItem = "nw_wdbmsw004"; break;
                       case 21: sItem = "nw_wplmsc004"; break;
                   }

            }
                dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateSpecificExotic(object oTarget, object oAdventurer)
        {
            CreateSpecificExoticByHD(oTarget, GetHitDice(oAdventurer));
        }

        void CreateSpecificLightArmor(object oTarget, object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericLightArmor(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                  int nRandom = Random(3) + 1;
                  switch (nRandom)
                  {
                       case 1: CreateGenericLightArmor(oTarget, oAdventurer, JUMP_LEVEL); return; break;
                       case 2: sItem = "nw_ashmsw011"; break;
                       case 3: sItem = "nw_ashmsw010"; break;
                   }
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_ashmsw011"; break;
                       case 2: sItem = "nw_ashmsw011"; break;
                       case 3: sItem = "nw_ashmsw010"; break;
                       case 4: sItem = "nw_maarcl011"; break;
                       case 5: sItem = "nw_ashmsw006"; break;
                       case 6: sItem = "nw_maarcl017"; break;
                       case 7: sItem = "nw_ashmsw005"; break;
                       case 8: sItem = "nw_maarcl013"; break;
                       case 9: sItem = "nw_maarcl012"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl011"; break;
                       case 2: sItem = "nw_maarcl011"; break;
                       case 3: sItem = "nw_ashmsw006"; break;
                       case 4: sItem = "nw_maarcl017"; break;
                       case 5: sItem = "nw_ashmsw005"; break;
                       case 6: sItem = "nw_maarcl013"; break;
                       case 7: sItem = "nw_maarcl012"; break;
                       case 8: sItem = "nw_ashmsw004"; break;
                       case 9: sItem = "nw_maarcl006"; break;
                       case 10: sItem = "nw_maarcl032"; break;
                       case 11: sItem = "nw_maarcl003"; break;
                       case 12: sItem = "nw_maarcl002"; break;
                       case 13: sItem = "nw_maarcl007"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(11) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl012"; break;
                       case 2: sItem = "nw_maarcl012"; break;
                       case 3: sItem = "nw_ashmsw004"; break;
                       case 4: sItem = "nw_maarcl006"; break;
                       case 5: sItem = "nw_maarcl032"; break;
                       case 6: sItem = "nw_maarcl003"; break;
                       case 7: sItem = "nw_maarcl002"; break;
                       case 8: sItem = "nw_maarcl005"; break;
                       case 9: sItem = "nw_ashmsw003"; break;
                       case 10: sItem = "nw_maarcl001"; break;
                       case 11: sItem = "nw_maarcl034"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(11) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl005"; break;
                       case 2: sItem = "nw_maarcl005"; break;
                       case 3: sItem = "nw_ashmsw003"; break;
                       case 4: sItem = "nw_maarcl001"; break;
                       case 5: sItem = "nw_maarcl034"; break;
                       case 6: sItem = "nw_maarcl008"; break;
                       case 7: sItem = "nw_ashmsw007"; break;
                       case 8: sItem = "nw_maarcl033"; break;
                       case 9: sItem = "nw_mcloth005"; break;
                       case 10: sItem = "nw_maarcl009"; break;
                       case 11: sItem = "nw_maarcl004"; break;
                   }

            }
              dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateSpecificMediumArmor(object oTarget, object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericMediumArmor(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                CreateGenericMediumArmor(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(5) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_armhe008"; break;
                       case 2: sItem = "nw_armhe008"; break;
                       case 3: sItem = "nw_armhe007"; break;
                       case 4: sItem = "nw_armhe009"; break;
                       case 5: sItem = "nw_armhe010"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(9) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_armhe008"; break;
                       case 2: sItem = "nw_armhe008"; break;
                       case 3: sItem = "nw_armhe007"; break;
                       case 4: sItem = "nw_armhe009"; break;
                       case 5: sItem = "nw_armhe010"; break;
                       case 6: sItem = "nw_armhe006"; break;
                       case 7: sItem = "nw_ashmlw007"; break;
                       case 8: sItem = "nw_ashmlw005"; break;
                       case 9: sItem = "nw_maarcl016"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(12) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_armhe009"; break;
                       case 2: sItem = "nw_armhe009"; break;
                       case 3: sItem = "nw_armhe010"; break;
                       case 4: sItem = "nw_armhe006"; break;
                       case 5: sItem = "nw_ashmlw007"; break;
                       case 6: sItem = "nw_ashmlw005"; break;
                       case 7: sItem = "nw_maarcl016"; break;
                       case 8: sItem = "nw_maarcl036"; break;
                       case 9: sItem = "nw_ashmlw004"; break;
                       case 10: sItem = "nw_maarcl037"; break;
                       case 11: sItem = "nw_maarcl040"; break;
                       case 12: sItem = "nw_ashmlw006"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(12) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl016"; break;
                       case 2: sItem = "nw_maarcl016"; break;
                       case 3: sItem = "nw_maarcl036"; break;
                       case 4: sItem = "nw_ashmlw004"; break;
                       case 5: sItem = "nw_maarcl037"; break;
                       case 6: sItem = "nw_maarcl040"; break;
                       case 7: sItem = "nw_ashmlw006"; break;
                       case 8: sItem = "nw_ashmlw003"; break;
                       case 9: sItem = "nw_maarcl014"; break;
                       case 10: sItem = "nw_maarcl039"; break;
                       case 11: sItem = "nw_maarcl010"; break;
                       case 12: sItem = "nw_maarcl015"; break;
                   }

            }
                  dbCreateItemOnObject(sItem, oTarget, 1);
        }
        void CreateSpecificHeavyArmor(object oTarget, object oAdventurer)
        {
            string sItem = "";
            int nHD = GetHitDice(oAdventurer);

            if (GetRange(1, nHD))    // * 800
            {
                CreateGenericHeavyArmor(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(2, nHD))   // * 200 - 2500
            {
                CreateGenericHeavyArmor(oTarget, oAdventurer, JUMP_LEVEL);
                return;
            }
            else if (GetRange(3, nHD))   // * 800 - 10000
            {
                  int nRandom = Random(6) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl026"; break;
                       case 2: sItem = "nw_maarcl026"; break;
                       case 3: sItem = "nw_maarcl021"; break;
                       case 4: sItem = "nw_ashmto003"; break;
                       case 5: sItem = "nw_maarcl029"; break;
                       case 6: sItem = "nw_maarcl020"; break;
                   }

            }
            else if (GetRange(4, nHD))   // * 2500 - 16500
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl021"; break;
                       case 2: sItem = "nw_maarcl026"; break;
                       case 3: sItem = "nw_maarcl021"; break;
                       case 4: sItem = "nw_ashmto003"; break;
                       case 5: sItem = "nw_maarcl029"; break;
                       case 6: sItem = "nw_maarcl020"; break;
                       case 7: sItem = "nw_ashmto006"; break;
                       case 8: sItem = "nw_maarcl041"; break;
                       case 9: sItem = "nw_ashmto005"; break;
                       case 10: sItem = "nw_ashmto007"; break;
                       case 11: sItem = "nw_ashmto010"; break;
                       case 12: sItem = "nw_maarcl022"; break;
                       case 13: sItem = "nw_maarcl018"; break;
                   }

            }
            else if (GetRange(5, nHD))   // * 8000 - 25000
            {
                  int nRandom = Random(13) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl020"; break;
                       case 2: sItem = "nw_maarcl020"; break;
                       case 3: sItem = "nw_ashmto006"; break;
                       case 4: sItem = "nw_maarcl041"; break;
                       case 5: sItem = "nw_ashmto005"; break;
                       case 6: sItem = "nw_ashmto007"; break;
                       case 7: sItem = "nw_ashmto010"; break;
                       case 8: sItem = "nw_maarcl022"; break;
                       case 9: sItem = "nw_maarcl018"; break;
                       case 10: sItem = "nw_maarcl024"; break;
                       case 11: sItem = "nw_ashmto011"; break;
                       case 12: sItem = "nw_maarcl042"; break;
                       case 13: sItem = "nw_maarcl054"; break;
                   }

            }
            else if (GetRange(6, nHD))   // * 16000 and up
            {
                  int nRandom = Random(10) + 1;
                  switch (nRandom)
                  {
                       case 1: sItem = "nw_maarcl018"; break;
                       case 2: sItem = "nw_maarcl018"; break;
                       case 3: sItem = "nw_maarcl024"; break;
                       case 4: sItem = "nw_ashmto011"; break;
                       case 5: sItem = "nw_maarcl042"; break;
                       case 6: sItem = "nw_maarcl054"; break;
                       case 7: sItem = "nw_ashmto004"; break;
                       case 8: sItem = "nw_maarcl025"; break;
                       case 9: sItem = "nw_maarcl028"; break;
                       case 10: sItem = "nw_maarcl027"; break;
                   }

            }
                  dbCreateItemOnObject(sItem, oTarget, 1);

        }

//:://////////////////////////////////////////////
//:: Item creation that used to be in nw_o2_classweap
//:://////////////////////////////////////////////

void CreateBastardSword(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmbs002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmbs002"; break;
                case 1: sItem = "nw_wswmbs009"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmbs009"; break;
                case 1: sItem = "nw_wswmbs005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmbs005"; break;
                case 1: sItem = "nw_wswmbs006"; break;
                case 2: sItem = "nw_wswmbs010"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_wswmbs006"; break;
                case 1: sItem = "nw_wswmbs010"; break;
                case 2: sItem = "nw_wswmbs003"; break;
                case 3: sItem = "nw_wswmbs004"; break;
                case 4: sItem = "nw_wswmbs007"; break;
            }
    }

    if ( sItem != "" )
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateBattleAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_waxmbt002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmbt002"; break;
                case 1: sItem = "nw_waxmbt010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmbt010"; break;
                case 1: sItem = "nw_waxmbt011"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmbt011"; break;
                case 1: sItem = "nw_waxmbt006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_waxmbt011"; break;
                case 1: sItem = "nw_waxmbt006"; break;
                case 2: sItem = "nw_waxmbt003"; break;
                case 3: sItem = "nw_waxmbt004"; break;
                case 4: sItem = "nw_waxmbt005"; break;
            }
    }

    if ( sItem != "" )
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateClub(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmcl002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmcl002"; break;
                case 1: sItem = "nw_wblmcl010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmcl010"; break;
                case 1: sItem = "nw_wblmcl004"; break;
                case 2: sItem = "nw_wblmcl003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wblmcl004"; break;
                case 1: sItem = "nw_wblmcl003"; break;
                case 2: sItem = "nw_wblmcl011"; break;
                case 3: sItem = "nw_wblmcl005"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmcl011"; break;
                case 1: sItem = "nw_wblmcl005"; break;
                case 2: sItem = "nw_wblmcl006"; break;
            }
    }

    if ( sItem != "" )
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateDagger(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmdg002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmdg002"; break;
                case 1: sItem = "nw_wswmdg008"; break;
                case 2: sItem = "nw_wswmdg006"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmdg008"; break;
                case 1: sItem = "nw_wswmdg006"; break;
                case 2: sItem = "nw_wswmdg009"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmdg009"; break;
                case 1: sItem = "nw_wswmdg004"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_wswmdg009"; break;
                case 1: sItem = "nw_wswmdg004"; break;
                case 2: sItem = "nw_wswmdg003"; break;
                case 3: sItem = "nw_wswmdg007"; break;
                case 4: sItem = "nw_wswmdg005"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateDart(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmdt002"; break;
                case 1: sItem = "nw_wthmdt002"; break;
                case 2: sItem = "nw_wthmdt008"; break;
            }
            break;

        case 2:     // * 200 - 2500
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmdt008"; break;
                case 1: sItem = "nw_wthmdt009"; break;
                case 2: sItem = "nw_wthmdt003"; break;
            }
            break;

        default:
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmdt009"; break;
                case 1: sItem = "nw_wthmdt003"; break;
                case 2: sItem = "nw_wthmdt007"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, Random(40) + 1);
}

void CreateDireMace(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wdbmma002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmma002"; break;
                case 1: sItem = "nw_wdbmma003"; break;
                case 2: sItem = "nw_wdbmma010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmma003"; break;
                case 1: sItem = "nw_wdbmma010"; break;
                case 2: sItem = "nw_wdbmma005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmma005"; break;
                case 1: sItem = "nw_wdbmma011"; break;
                case 2: sItem = "nw_wdbmma004"; break;
                case 3: sItem = "nw_wdbmma006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmma005"; break;
                case 1: sItem = "nw_wdbmma011"; break;
                case 2: sItem = "nw_wdbmma004"; break;
                case 3: sItem = "nw_wdbmma006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateDoubleAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wdbmax002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmax002"; break;
                case 1: sItem = "nw_wdbmax010"; break;
                case 2: sItem = "nw_wdbmax006"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmax010"; break;
                case 1: sItem = "nw_wdbmax006"; break;
                case 2: sItem = "nw_wdbmax005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmax005"; break;
                case 1: sItem = "nw_wdbmax011"; break;
                case 2: sItem = "nw_wdbmax004"; break;
                case 3: sItem = "nw_wdbmax007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmax011"; break;
                case 1: sItem = "nw_wdbmax004"; break;
                case 2: sItem = "nw_wdbmax007"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateDwarfAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "x2_wmdwraxe002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "x2_wmdwraxe002"; break;
                case 1: sItem = "x2_wmdwraxe003"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "x2_wmdwraxe003"; break;
                case 1: sItem = "x2_wmdwraxe004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(1))
            {
                case 0: sItem = "x2_wmdwraxe004"; break;
                // Seems like there should be something interesting to put here.
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "x2_wmdwraxe004"; break;
                case 1: sItem = "x2_wmdwraxe004"; break;
                case 2: sItem = "x2_wmdwraxe005"; break; // Less likely result
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateGreatAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_waxmgr002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmgr002"; break;
                case 1: sItem = "nw_waxmgr009"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_waxmgr002"; break;
                case 1: sItem = "nw_waxmgr009"; break;
                case 2: sItem = "nw_waxmgr003"; break;
                case 3: sItem = "nw_waxmgr006"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_waxmgr003"; break;
                case 1: sItem = "nw_waxmgr006"; break;
                case 2: sItem = "nw_waxmgr011"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_waxmgr011"; break;
                case 1: sItem = "nw_waxmgr005"; break;
                case 2: sItem = "nw_waxmgr004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateGreatSword(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmgs002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmgs002"; break;
                case 1: sItem = "nw_wswmgs011"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmgs011"; break;
                case 1: sItem = "nw_wswmgs006"; break;
                case 2: sItem = "nw_wswmgs004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmgs006"; break;
                case 1: sItem = "nw_wswmgs004"; break;
                case 2: sItem = "nw_wswmgs012"; break;
                case 3: sItem = "nw_wswmgs005"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmgs012"; break;
                case 1: sItem = "nw_wswmgs005"; break;
                case 2: sItem = "nw_wswmgs003"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateHalberd(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wplmhb002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wplmhb002"; break;
                case 1: sItem = "nw_wplmhb010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wplmhb010"; break;
                case 1: sItem = "nw_wplmhb004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wplmhb004"; break;
                case 1: sItem = "nw_wplmhb011"; break;
                case 2: sItem = "nw_wplmhb003"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wplmhb011"; break;
                case 1: sItem = "nw_wplmhb003"; break;
                case 2: sItem = "nw_wplmhb007"; break;
                case 3: sItem = "nw_wplmhb006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateHandAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_waxmhn002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmhn002"; break;
                case 1: sItem = "nw_waxmhn010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_waxmhn010"; break;
                case 1: sItem = "nw_waxmhn004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_waxmhn004"; break;
                case 1: sItem = "nw_waxmhn011"; break;
                case 2: sItem = "nw_waxmhn003"; break;
                case 3: sItem = "nw_waxmhn005"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_waxmhn011"; break;
                case 1: sItem = "nw_waxmhn003"; break;
                case 2: sItem = "nw_waxmhn005"; break;
                case 3: sItem = "nw_waxmhn006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateHeavyCrossbow(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            sItem = "nw_wbwmxh002";
            break;

        case 2:     // * 200 - 2500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmxh002"; break;
                case 1: sItem = "nw_wbwmxh008"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wbwmxh002"; break;
                case 1: sItem = "nw_wbwmxh008"; break;
                case 2: sItem = "nw_wbwmxh009"; break;
                case 3: sItem = "nw_wbwmxh005"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmxh009"; break;
                case 1: sItem = "nw_wbwmxh005"; break;
                case 2: sItem = "nw_wbwmxh003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmxh003"; break;
                case 1: sItem = "nw_wbwmxh004"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmxh004"; break;
                case 1: sItem = "nw_wbwmxh007"; break;
                case 2: sItem = "nw_wbwmxh006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateHeavyFlail(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmfh002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmfh002"; break;
                case 1: sItem = "nw_wblmfh007"; break;
                case 2: sItem = "nw_wblmfh010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(5))
            {
                case 0: sItem = "nw_wblmfh002"; break;
                case 1: sItem = "nw_wblmfh007"; break;
                case 2: sItem = "nw_wblmfh010"; break;
                case 3: sItem = "nw_wblmfh004"; break;
                case 4: sItem = "nw_wblmfh008"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(5))
            {
                case 0: sItem = "nw_wblmfh004"; break;
                case 1: sItem = "nw_wblmfh008"; break;
                case 2: sItem = "nw_wblmfh011"; break;
                case 3: sItem = "nw_wblmfh006"; break;
                case 4: sItem = "nw_wblmfh003"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wblmfh011"; break;
                case 1: sItem = "nw_wblmfh006"; break;
                case 2: sItem = "nw_wblmfh003"; break;
                case 3: sItem = "nw_wblmfh005"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateKama(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wspmka002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(5))
            {
                case 0: sItem = "nw_wspmka002"; break;
                case 1: sItem = "nw_wspmka004"; break;
                case 2: sItem = "nw_wspmka007"; break;
                case 3: sItem = "nw_wspmka008"; break;
                case 4: sItem = "nw_wspmka005"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_wspmka004"; break;
                case 1: sItem = "nw_wspmka007"; break;
                case 2: sItem = "nw_wspmka008"; break;
                case 3: sItem = "nw_wspmka005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wspmka005"; break;
                case 1: sItem = "nw_wspmka009"; break;
                case 3: sItem = "nw_wspmka006"; break;
                case 4: sItem = "nw_wspmka003"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wspmka009"; break;
                case 1: sItem = "nw_wspmka006"; break;
                case 2: sItem = "nw_wspmka003"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateKatana(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmka002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmka002"; break;
                case 1: sItem = "nw_wswmka005"; break;
                case 2: sItem = "nw_wswmka010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmka005"; break;
                case 1: sItem = "nw_wswmka010"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmka011"; break;
                case 1: sItem = "nw_wswmka007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmka011"; break;
                case 1: sItem = "nw_wswmka007"; break;
                case 2: sItem = "nw_wswmka006"; break;
                case 3: sItem = "nw_wswmka004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateKukri(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wspmku002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wspmku002"; break;
                case 1: sItem = "nw_wspmku006"; break;
                case 2: sItem = "nw_wspmku008"; break;
                case 3: sItem = "nw_wspmku005"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_wspmku006"; break;
                case 1: sItem = "nw_wspmku008"; break;
                case 2: sItem = "nw_wspmku005"; break;
                case 3: sItem = "nw_wspmku004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wspmku004"; break;
                case 1: sItem = "nw_wspmku009"; break;
                case 2: sItem = "nw_wspmku007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(2))
            {
                case 0: sItem = "nw_wspmku009"; break;
                case 1: sItem = "nw_wspmku007"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLightCrossbow(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwxl001"; break;
                case 1: sItem = "nw_wbwmxl002"; break;
            }
            break;

        case 2:     // * 200 - 2500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmxl002"; break;
                case 1: sItem = "nw_wbwmxl008"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmxl008"; break;
                case 1: sItem = "nw_wbwmxl009"; break;
                case 2: sItem = "nw_wbwmxl005"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmxl009"; break;
                case 1: sItem = "nw_wbwmxl005"; break;
                case 2: sItem = "nw_wbwmxl003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmxl003"; break;
                case 1: sItem = "nw_wbwmxl004"; break;
                case 2: sItem = "nw_wbwmxl007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wbwmxl003"; break;
                case 1: sItem = "nw_wbwmxl004"; break;
                case 2: sItem = "nw_wbwmxl007"; break;
                case 3: sItem = "nw_wbwmxl006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLightFlail(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmfl002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmfl002"; break;
                case 1: sItem = "nw_wblmfl010"; break;
                case 2: sItem = "nw_wblmfl004"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmfl010"; break;
                case 1: sItem = "nw_wblmfl004"; break;
                case 2: sItem = "nw_wblmfl005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wblmfl005"; break;
                case 1: sItem = "nw_wblmfl011"; break;
                case 2: sItem = "nw_wblmfl007"; break;
                case 3: sItem = "nw_wblmfl006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmfl011"; break;
                case 1: sItem = "nw_wblmfl007"; break;
                case 2: sItem = "nw_wblmfl006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLightHammer(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmhl002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmhl002"; break;
                case 1: sItem = "nw_wblmhl010"; break;
                case 2: sItem = "nw_wblmhl004"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmhl010"; break;
                case 1: sItem = "nw_wblmhl004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmhl005"; break;
                case 1: sItem = "nw_wblmhl011"; break;
                case 2: sItem = "nw_wblmhl006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_wblmhl005"; break;
                case 1: sItem = "nw_wblmhl011"; break;
                case 2: sItem = "nw_wblmhl006"; break;
                case 3: sItem = "nw_wblmhl009"; break;
                case 4: sItem = "nw_wblmhl003"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLightMace(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmml002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmml002"; break;
                case 1: sItem = "nw_wblmml011"; break;
                case 2: sItem = "nw_wblmml006"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmml011"; break;
                case 1: sItem = "nw_wblmml006"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wblmml012"; break;
                case 1: sItem = "nw_wblmml004"; break;
                case 2: sItem = "nw_wblmml005"; break;
                case 3: sItem = "nw_wblmml007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_wblmml012"; break;
                case 1: sItem = "nw_wblmml004"; break;
                case 2: sItem = "nw_wblmml005"; break;
                case 3: sItem = "nw_wblmml007"; break;
                case 4: sItem = "nw_wblmml008"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLongSword(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmls002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmls002"; break;
                case 1: sItem = "nw_wswmls010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmls010"; break;
                case 1: sItem = "nw_wswmls007"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmls007"; break;
                case 1: sItem = "nw_wswmls012"; break;
                case 2: sItem = "nw_wswmls005"; break;
                case 3: sItem = "nw_wswmls006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(5))
            {
                case 0: sItem = "nw_wswmls012"; break;
                case 1: sItem = "nw_wswmls005"; break;
                case 2: sItem = "nw_wswmls006"; break;
                case 3: sItem = "nw_wswmls004"; break;
                case 4: sItem = "ZEP_XSWFA_002"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateLongbow(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            sItem = "nw_wbwmln002";
            break;

        case 2:     // * 200 - 2500
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmln002"; break;
                case 1: sItem = "nw_wbwmln002"; break;
                case 2: sItem = "nw_wbwmln008"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wbwmln002"; break;
                case 1: sItem = "nw_wbwmln008"; break;
                case 2: sItem = "nw_wbwmln009"; break;
                case 3: sItem = "nw_wbwmln004"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmln009"; break;
                case 1: sItem = "nw_wbwmln004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmln004"; break;
                case 1: sItem = "nw_wbwmln007"; break;
                case 2: sItem = "nw_wbwmln006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmln007"; break;
                case 1: sItem = "nw_wbwmln006"; break;
                case 2: sItem = "nw_wbwmln005"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateMorningstar(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmms002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmms002"; break;
                case 1: sItem = "nw_wblmms010"; break;
                case 2: sItem = "nw_wblmms007"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmms007"; break;
                case 1: sItem = "nw_wblmms003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmms003"; break;
                case 1: sItem = "nw_wblmms011"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmms011"; break;
                case 1: sItem = "nw_wblmms006"; break;
                case 2: sItem = "nw_wblmms004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateRapier(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmrp002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmrp002"; break;
                case 1: sItem = "nw_wswmrp004"; break;
                case 2: sItem = "nw_wswmrp010"; break;
                case 3: sItem = "nw_wswmrp003"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmrp004"; break;
                case 1: sItem = "nw_wswmrp010"; break;
                case 2: sItem = "nw_wswmrp003"; break;
                case 3: sItem = "nw_wswmrp005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wswmrp003"; break;
                case 1: sItem = "nw_wswmrp005"; break;
                case 2: sItem = "nw_wswmrp011"; break;
                case 3: sItem = "nw_wswmrp007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmrp011"; break;
                case 1: sItem = "nw_wswmrp007"; break;
                case 2: sItem = "nw_wswmrp006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateScimitar(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmsc002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmsc002"; break;
                case 1: sItem = "nw_wswmsc010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmsc010"; break;
                case 1: sItem = "nw_wswmsc004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmsc004"; break;
                case 1: sItem = "nw_wswmsc011"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmsc011"; break;
                case 1: sItem = "nw_wswmsc007"; break;
                case 2: sItem = "gt_speedscimitar"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateScythe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wplmsc002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wplmsc002"; break;
                case 1: sItem = "nw_wplmsc010"; break;
                case 2: sItem = "nw_wplmsc003"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wplmsc010"; break;
                case 1: sItem = "nw_wplmsc003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wplmsc003"; break;
                case 1: sItem = "nw_wplmsc011"; break;
                case 2: sItem = "nw_wplmsc006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wplmsc011"; break;
                case 1: sItem = "nw_wplmsc006"; break;
                case 2: sItem = "nw_wplmsc005"; break;
                case 3: sItem = "nw_wplmsc004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateShortsword(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wswmss002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmss002"; break;
                case 1: sItem = "nw_wswmss009"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wswmss009"; break;
                case 1: sItem = "nw_wswmss011"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wswmss011"; break;
                case 1: sItem = "nw_wswmss005"; break;
                case 2: sItem = "nw_wswmss004"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(6))
            {
                case 0: sItem = "nw_wswmss011"; break;
                case 1: sItem = "nw_wswmss005"; break;
                case 2: sItem = "nw_wswmss004"; break;
                case 3: sItem = "nw_wswmss006"; break;
                case 4: sItem = "sl_arcslicer"; break;
                case 5: sItem = "gt_quickblade"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateShortbow(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            sItem = "nw_wbwmsh002";
            break;

        case 2:     // * 200 - 2500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsh002"; break;
                case 1: sItem = "nw_wbwmsh008"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmsh008"; break;
                case 1: sItem = "nw_wbwmsh009"; break;
                case 2: sItem = "nw_wbwmsh003"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmsh009"; break;
                case 1: sItem = "nw_wbwmsh003"; break;
                case 2: sItem = "nw_wbwmsh006"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsh006"; break;
                case 1: sItem = "nw_wbwmsh007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmsh007"; break;
                case 1: sItem = "nw_wbwmsh005"; break;
                case 2: sItem = "nw_wbwmsh004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateShuriken(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            switch(Random(5))
            {
                case 0: sItem = "nw_wthmsh002"; break;
                case 1: sItem = "nw_wthmsh002"; break;
                case 2: sItem = "nw_wthmsh003"; break;
                case 3: sItem = "nw_wthmsh008"; break;
                case 4: sItem = "nw_wthmsh006"; break;
            }
            break;

        case 2:     // * 200 - 2500
            switch (Random(5))
            {
                case 0: sItem = "nw_wthmsh002"; break;
                case 1: sItem = "nw_wthmsh003"; break;
                case 2: sItem = "nw_wthmsh008"; break;
                case 3: sItem = "nw_wthmsh006"; break;
                case 4: sItem = "nw_wthmsh009"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmsh006"; break;
                case 1: sItem = "nw_wthmsh009"; break;
                case 2: sItem = "nw_wthmsh005"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmsh009"; break;
                case 1: sItem = "nw_wthmsh005"; break;
                case 2: sItem = "nw_wthmsh004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmsh005"; break;
                case 1: sItem = "nw_wthmsh004"; break;
                case 2: sItem = "nw_wthmsh007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wthmsh005"; break;
                case 1: sItem = "nw_wthmsh004"; break;
                case 2: sItem = "nw_wthmsh007"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, Random(40) + 1);
}

void CreateSickle(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wspmsc002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wspmsc002"; break;
                case 1: sItem = "nw_wspmsc010"; break;
                case 2: sItem = "nw_wspmsc004"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(5))
            {
                case 0: sItem = "nw_wspmsc010"; break;
                case 1: sItem = "nw_wspmsc004"; break;
                case 2: sItem = "nw_wspmsc005"; break;
                case 3: sItem = "nw_wspmsc006"; break;
                case 4: sItem = "nw_wspmsc003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wspmsc005"; break;
                case 1: sItem = "nw_wspmsc006"; break;
                case 2: sItem = "nw_wspmsc003"; break;
                case 3: sItem = "nw_wspmsc011"; break;
            }
            break;

        default:    // * 16000 and up
            sItem = "nw_wspmsc011";
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateSling(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            sItem = "nw_wbwmsl001";
            break;

        case 2:     // * 200 - 2500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsl001"; break;
                case 1: sItem = "nw_wbwmsl009"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsl009"; break;
                case 1: sItem = "nw_wbwmsl010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsl010"; break;
                case 1: sItem = "nw_wbwmsl003"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wbwmsl003"; break;
                case 1: sItem = "nw_wbwmsl007"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wbwmsl007"; break;
                case 1: sItem = "nw_wbwmsl006"; break;
                case 2: sItem = "nw_wbwmsl008"; break;
                case 3: sItem = "nw_wbwmsl004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateSpear(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wplmss002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wplmss002"; break;
                case 1: sItem = "nw_wbwmsl005"; break;
                case 2: sItem = "nw_wplmss010"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wbwmsl005"; break;
                case 1: sItem = "nw_wplmss010"; break;
                case 2: sItem = "nw_wplmss005"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wplmss005"; break;
                case 1: sItem = "nw_wplmss011"; break;
                case 2: sItem = "nw_wplmss007"; break;
                case 3: sItem = "nw_wplmss006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "nw_wplmss011"; break;
                case 1: sItem = "nw_wplmss007"; break;
                case 2: sItem = "nw_wplmss006"; break;
                case 3: sItem = "nw_wplmss004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateStaff(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wdbmqs002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmqs002"; break;
                case 1: sItem = "nw_wdbmqs005"; break;
                case 2: sItem = "nw_wdbmqs006"; break;
                case 3: sItem = "nw_wdbmqs008"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmqs005"; break;
                case 1: sItem = "nw_wdbmqs006"; break;
                case 2: sItem = "nw_wdbmqs008"; break;
                case 3: sItem = "nw_wdbmqs004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmqs004"; break;
                case 1: sItem = "nw_wdbmqs009"; break;
                case 2: sItem = "nw_wdbmqs003"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmqs009"; break;
                case 1: sItem = "nw_wdbmqs003"; break;
                case 2: sItem = "nw_wdbmqs007"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateThrowingAxe(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
            sItem = "nw_wthmax002";
            break;

        case 2:     // * 200 - 2500
            switch (Random(4))
            {
                case 0: sItem = "nw_wthmax002"; break;
                case 1: sItem = "nw_wthmax008"; break;
                case 2: sItem = "nw_wthmax005"; break;
                case 3: sItem = "nw_wthmax007"; break;
            }
            break;

        case 3:     // * 800 - 10000
            switch (Random(5))
            {
                case 0: sItem = "nw_wthmax008"; break;
                case 1: sItem = "nw_wthmax005"; break;
                case 2: sItem = "nw_wthmax007"; break;
                case 3: sItem = "nw_wthmax003"; break;
                case 4: sItem = "nw_wthmax004"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(4))
            {
                case 0: sItem = "nw_wthmax007"; break;
                case 1: sItem = "nw_wthmax003"; break;
                case 2: sItem = "nw_wthmax004"; break;
                case 3: sItem = "nw_wthmax009"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wthmax003"; break;
                case 1: sItem = "nw_wthmax004"; break;
                case 2: sItem = "nw_wthmax009"; break;
                case 3: sItem = "nw_wthmax006"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(2))
            {
                case 0: sItem = "nw_wthmax009"; break;
                case 1: sItem = "nw_wthmax006"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, Random(40) + 1);
}

void CreateTrident(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wpltr002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wpltr002"; break;
                case 1: sItem = "nw_wpltr003"; break;
                case 2: sItem = "zep_trident2"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wpltr003"; break;
                case 1: sItem = "nw_wpltr004"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wpltr004"; break;
                case 1: sItem = "zep_trident3"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wpltr004"; break;
                case 1: sItem = "zep_trident3"; break;
                case 2: sItem = "nw_wpltr010"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateTwoBladedSword(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wdbmsw002";
            break;

        case 3:     // * 800 - 10000
            switch (Random(4))
            {
                case 0: sItem = "nw_wdbmsw002"; break;
                case 1: sItem = "nw_wdbmsw010"; break;
                case 2: sItem = "nw_wdbmsw006"; break;
                case 3: sItem = "nw_wdbmsw007"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmsw010"; break;
                case 1: sItem = "nw_wdbmsw006"; break;
                case 2: sItem = "nw_wdbmsw007"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "nw_wdbmsw011"; break;
                case 1: sItem = "nw_wdbmsw005"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wdbmsw011"; break;
                case 1: sItem = "nw_wdbmsw005"; break;
                case 2: sItem = "nw_wdbmsw004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateWarhammer(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "nw_wblmhw002";
            break;


        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmhw002"; break;
                case 1: sItem = "nw_wblmhw011"; break;
                case 2: sItem = "nw_wblmhw006"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "nw_wblmhw011"; break;
                case 1: sItem = "nw_wblmhw006"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(4))
            {
                case 0: sItem = "nw_wblmhw006"; break;
                case 1: sItem = "nw_wblmhw005"; break;
                case 2: sItem = "nw_wblmhw012"; break;
                case 3: sItem = "nw_wblmhw003"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(3))
            {
                case 0: sItem = "nw_wblmhw012"; break;
                case 1: sItem = "nw_wblmhw003"; break;
                case 2: sItem = "nw_wblmhw004"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}

void CreateWhip(object oTarget, int nHD)
{
    string sItem = "";

    switch (GetRangeCat(nHD))
    {
        case 1:     // * 800
        case 2:     // * 200 - 2500
            sItem = "x2_it_wpmwhip1";
            break;

        case 3:     // * 800 - 10000
            switch (Random(3))
            {
                case 0: sItem = "x2_it_wpmwhip1"; break;
                case 1: sItem = "x2_it_wpmwhip2"; break;
                case 2: sItem = "ee_tanglewhip"; break;
            }
            break;

        case 4:     // * 2500 - 16500
            switch (Random(2))
            {
                case 0: sItem = "x2_it_wpmwhip2"; break;
                case 1: sItem = "x2_it_wpmwhip3"; break;
            }
            break;

        case 5:     // * 8000 - 25000
            switch (Random(2))
            {
                case 0: sItem = "x2_it_wpmwhip3"; break;
                case 1: sItem = "x2_it_wpmwhip_h"; break;
            }
            break;

        default:    // * 16000 and up
            switch (Random(4))
            {
                case 0: sItem = "x2_it_wpmwhip3"; break;
                case 1: sItem = "x2_it_wpmwhip_h"; break;
                case 2: sItem = "x2_it_crewpwhip"; break;
                case 3: sItem = "ironwhip"; break;
            }
    }

    if (sItem != "")
        dbCreateItemOnObject(sItem, oTarget, 1);
}


//:://////////////////////////////////////////////

