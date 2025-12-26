//::///////////////////////////////////////////////
//:: NW_O2_CONINCLUDE.nss
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
  This include file handles the random treasure
  distribution for treasure from creatures and containers

 [ ] Documented
*/
//:://////////////////////////////////////////////
//:: Created By:  Brent, Andrew
//:: Created On:  November - May
//:://////////////////////////////////////////////
// :: MODS
// April 23 2002: Removed animal parts. They were silly.
// May 6 2002: Added Undead to the EXCLUSION treasure list (they drop nothing now)
//  - redistributed treasure (to lessen amoun   t of armor and increase 'class specific treasure'
//  - Rangers with heavy armor prof. will be treated as Fighters else as Barbarians
//  - Gave wizards, druids and monk their own function
// MAY 29 2002: Removed the heal potion from treasure
//              Moved nymph cloak +4 to treasure bracket 6
//              Added Monk Enhancement items to random treasure
//:://////////////////////////////////////////////
//:: Modified by CRP.
//:: Modified for WoG (tweaks, plus removed the CRP parts that wasted resources).
//    * Added: GetRangeCat
//    * Fixed: CreateArcaneScroll (Replace TrimLevel with ArcaneScrollsByLevel)
//    * Split some functions so a creature is not needed to give the level.
//    * Moved treasure tables to wog_o2_treasure.
//:://////////////////////////////////////////////

#include "wog_O2_treasure"

// * ---------
// * CONSTANTS
// * ---------


// * tweaking constants

    // * NUMBER OF ITEMS APPEARING
    const int NUMBER_LOW_ONE   = 100; const int NUMBER_MED_ONE    = 60; const int NUMBER_HIGH_ONE   = 40;  const int NUMBER_BOSS_ONE = 100;
    const int NUMBER_LOW_TWO   = 0;   const int NUMBER_MED_TWO    = 30; const int NUMBER_HIGH_TWO   = 40;  const int NUMBER_BOSS_TWO = 0;
    const int NUMBER_LOW_THREE = 0;   const int NUMBER_MED_THREE  = 10; const int NUMBER_HIGH_THREE = 20;  const int NUMBER_BOSS_THREE = 0;

    const int NUMBER_BOOK_ONE = 75;
    const int NUMBER_BOOK_TWO = 20;
    const int NUMBER_BOOK_THREE = 5;

    // * AMOUNT OF GOLD BY VALUE
    const float LOW_MOD_GOLD = 0.5;   const float MEDIUM_MOD_GOLD = 1.0; const float HIGH_MOD_GOLD = 3.0;
    // * FREQUENCY OF ITEM TYPE APPEARING BY TREASURE TYPE
    const int LOW_PROB_BOOK    = 1;  const int MEDIUM_PROB_BOOK =   1;  const int HIGH_PROB_BOOK =1;
    const int LOW_PROB_ANIMAL  = 0;  const int MEDIUM_PROB_ANIMAL = 0;  const int HIGH_PROB_ANIMAL = 0;
    const int LOW_PROB_JUNK    = 2;  const int MEDIUM_PROB_JUNK =    1;  const int HIGH_PROB_JUNK = 1;
    const int LOW_PROB_GOLD = 43;    const int MEDIUM_PROB_GOLD =   38; const int HIGH_PROB_GOLD = 15;
    const int LOW_PROB_GEM  = 9;     const int MEDIUM_PROB_GEM =    15; const int HIGH_PROB_GEM = 15;
    const int LOW_PROB_JEWEL = 4;    const int MEDIUM_PROB_JEWEL =  6; const int HIGH_PROB_JEWEL = 15;
    const int LOW_PROB_ARCANE = 3;   const int MEDIUM_PROB_ARCANE = 3; const int HIGH_PROB_ARCANE = 3;
    const int LOW_PROB_DIVINE = 3;   const int MEDIUM_PROB_DIVINE = 3;  const int HIGH_PROB_DIVINE = 3;
    const int LOW_PROB_AMMO = 10;    const int MEDIUM_PROB_AMMO =   5;  const int HIGH_PROB_AMMO  =   3;
    const int LOW_PROB_KIT = 5;      const int MEDIUM_PROB_KIT =    5;  const int HIGH_PROB_KIT   =   5;
    const int LOW_PROB_POTION =17;   const int MEDIUM_PROB_POTION = 20; const int HIGH_PROB_POTION=   9;
    const int LOW_PROB_TABLE2 = 3;   const int MEDIUM_PROB_TABLE2 = 3; const int HIGH_PROB_TABLE2=   30;


// * readability constants

const int    TREASURE_LOW = 1;
const int    TREASURE_MEDIUM = 2;
const int    TREASURE_HIGH = 3;
const int    TREASURE_BOSS = 4;
const int    TREASURE_BOOK = 5;


//* Declarations
int nDetermineClassToUse(object oCharacter);


// *
// * IMPLEMENTATION
// *

// *
// * GET FUNCTIONS
// *

// * Returns the object that either last opened the caller or destroyed it.
// * Modified for WoG to better handle chests that reset after a while. -- TK
object GetLastOpener()
{
    // In a death script, we want the one who destroyed us.
    object oOpener = GetLastKiller();

    // If not a death script, we want the one who opened us.
    if ( oOpener == OBJECT_INVALID )
        oOpener = GetLastOpenedBy();

    return oOpener;
}

//::///////////////////////////////////////////////
//:: GetNumberOfItems
//:: Copyright (c) 2002 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Returns the number of items to create.
*/
//:://////////////////////////////////////////////
//:: Created By:  Brent
//:: Created On:
//:://////////////////////////////////////////////
int GetNumberOfItems(int nTreasureType)
{
    int nItems = 0;
    int nRandom = 0;

    int nProbThreeItems = 0;
    int nProbTwoItems = 0;
    int nProbOneItems = 0;

    if (nTreasureType == TREASURE_LOW)
    {
     nProbThreeItems = NUMBER_LOW_THREE;
     nProbTwoItems = NUMBER_LOW_TWO;
     nProbOneItems = NUMBER_LOW_ONE;
    }
    else
    if (nTreasureType == TREASURE_MEDIUM)
    {
     nProbThreeItems = NUMBER_MED_THREE;
     nProbTwoItems = NUMBER_MED_TWO;
     nProbOneItems = NUMBER_MED_ONE;
    }
    else
    if (nTreasureType == TREASURE_HIGH)
    {
     nProbThreeItems = NUMBER_HIGH_THREE;
     nProbTwoItems = NUMBER_HIGH_TWO;
     nProbOneItems = NUMBER_HIGH_ONE;
    }
    else
    if (nTreasureType == TREASURE_BOSS)
    {
     nProbThreeItems = NUMBER_BOSS_THREE;
     nProbTwoItems = NUMBER_BOSS_TWO;
     nProbOneItems = NUMBER_BOSS_ONE;
    }
    else
    if (nTreasureType == TREASURE_BOOK)
    {
     nProbThreeItems = NUMBER_BOOK_THREE;
     nProbTwoItems = NUMBER_BOOK_TWO;
     nProbOneItems = NUMBER_BOOK_ONE;
    }


    nRandom = d100();
    if (nRandom <= nProbThreeItems)
    {
        nItems = 3;
    }
    else
    if (nRandom <= nProbTwoItems + nProbThreeItems)
    {
        nItems = 2;
    }
    else
    {
        nItems = 1;
    }

    // * May 13 2002: Cap number of items, in case of logic error
    if (nItems > 3)
    {
        nItems = 3;
    }

    return nItems;
}


// *
// * TREASURE GENERATION FUNCTIONS
// *
    void CreateGold(object oTarget, object oAdventurer, int nTreasureType, int nModifier = 0)
    {
        float nMod = 0.0;
        if (nTreasureType == TREASURE_LOW) nMod = LOW_MOD_GOLD;
        else if (nTreasureType == TREASURE_MEDIUM) nMod = MEDIUM_MOD_GOLD;
        else if (nTreasureType == TREASURE_HIGH) nMod = HIGH_MOD_GOLD;

        CreateGoldByHD(oTarget, GetHitDice(oAdventurer) + nModifier, nMod);
    }
    void CreateKit(object oTarget, object oAdventurer, int nModifier = 0)
    {
        // * April 23 2002: Major restructuring of this function
        // * to allow me to

        switch (Random(8) + 1)
        {
            case 1: CreateTrapKit(oTarget, oAdventurer, nModifier); break;
            case 2: case 3: case 4: case 5: CreateHealingKit(oTarget, oAdventurer, nModifier); break;
            case 6: case 7: case 8: CreateLockPick(oTarget, oAdventurer, nModifier); break;
        }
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

         // * this function just returns an item that is more appropriate
         // * for this class. Only wizards, sorcerers, clerics, monks, rogues and bards get this
        void CreateGenericClassItem(object oTarget, object oAdventurer, int nSpecific =0)
        {


            if (GetLevelByClass(CLASS_TYPE_DRUID, oAdventurer)>= 1)
            {
                if (nSpecific == 0)
                {
                    CreateGenericDruidWeapon(oTarget, oAdventurer);
                }
                else
                {
                    CreateSpecificDruidWeapon(oTarget, oAdventurer);
                }
            }
            else
            if (GetLevelByClass(CLASS_TYPE_WIZARD, oAdventurer)>= 1 || GetLevelByClass(CLASS_TYPE_SORCERER, oAdventurer) >= 1)
            {
                // * 30% chance of getting a magic scroll else get a weapon suited for a wizard
                if (Random(100) + 1 > 70)
                {
                    // * grab an arcane scroll as if the wizard had +4 levels
                    CreateArcaneScroll(oTarget, oAdventurer, 4);
                }
                else
                if (nSpecific == 0)
                {
                    CreateGenericWizardWeapon(oTarget, oAdventurer);
                }
                else
                {
                    CreateSpecificWizardWeapon(oTarget, oAdventurer);
                }


            }
            else
            if (GetLevelByClass(CLASS_TYPE_CLERIC, oAdventurer)>= 1)
            {
                // TK: The BioCode listed medkit ResRefs here. I replaced that
                //     with this call to get better scaling and better
                //     separation of treasure tables from decision logic.
                CreateHealingKit(oTarget, oAdventurer);
            }
            else
            if (GetLevelByClass(CLASS_TYPE_MONK, oAdventurer)>= 1)
            {
                //dbSpeak("in monk function");
                if (nSpecific == 0)
                {
                    CreateGenericMonkWeapon(oTarget, oAdventurer);
                }
                else
                {
                    CreateSpecificMonkWeapon(oTarget, oAdventurer);
                }
            }
            else
            if (GetLevelByClass(CLASS_TYPE_ROGUE, oAdventurer)>= 1)
            {
                // * give a misc item as if a couple levels higher
                CreateGenericMiscItem(oTarget, oAdventurer, 2);
            }
            else
            if (GetLevelByClass(CLASS_TYPE_BARD, oAdventurer)>= 1)
            {
                // * give a misc item as if a couple levels higher
                CreateGenericMiscItem(oTarget, oAdventurer, 2);
            }

        }
        // *
        // * SPECIC TREASURE ITEMS (re: Named Items)
        // *
        // * if nSpecific is = 1 then spawn in 'named' items at the higher levels
    void CreateTable2Item(object oTarget, object oAdventurer, int nSpecific=0)
    {
        //dbSpeak("In CreateTable2Item");
        string sItem = "";
        int nProbMisc = 0;
        int nProbClass = 0;
        int nProbRodStaffWand = 0;
        int nProbSimple = 0;
        int nProbMartial = 0;
        int nProbExotic = 0;
        int nProbLight = 0;
        int nProbMedium = 0;
        int nProbHeavy = 0;

        int nSpecialRanger = 0; // 2 Means to treat the ranger as a barbarian. A 1 is to treat it as a fighter


        // * May 2002: Changed using Preston's multiclass function
        // * it randomly chooses one of your classes
        int nClass =  nDetermineClassToUse(oAdventurer);


        // * SPECIAL RANGER BEHAVIOR
        // * If the ranger has the Heavy Armor proficiency, will treat the ranger
        if ( nClass == CLASS_TYPE_RANGER && GetHasFeat(FEAT_ARMOR_PROFICIENCY_HEAVY))
        {
            nSpecialRanger = 1;
        }
        else
        if (nClass == CLASS_TYPE_RANGER)
        {
            nSpecialRanger = 2;
        }



        //* SETUP probabilities based on Class
        if ( nClass == CLASS_TYPE_FIGHTER || nClass == CLASS_TYPE_PALADIN || nSpecialRanger == 1)
        {
            //dbSpeak("I am fighter or paladin or heavy ranger");
            nProbMisc = 20;
            nProbClass = 0;
            nProbRodStaffWand = 5;
            nProbSimple = 5;
            nProbMartial = 20;
            nProbExotic = 10;
            nProbLight = 5;
            nProbMedium = 15;
            nProbHeavy = 20;
        }
        else
        if (nClass == CLASS_TYPE_WIZARD || nClass == CLASS_TYPE_SORCERER)
        {
            //dbSpeak("I am wizard or sorcerer");
            nProbMisc = 40;
            nProbClass = 30;
            nProbRodStaffWand = 15;
            nProbSimple = 3;
            nProbMartial = 3;
            nProbExotic = 3;
            nProbLight = 2;
            nProbMedium = 2;
            nProbHeavy = 2;
        }
        else
        if (nClass == CLASS_TYPE_BARBARIAN || nSpecialRanger == 2)
        {
            //dbSpeak("I am barbarian or light ranger");

            nProbMisc = 20;
            nProbClass = 0;
            nProbRodStaffWand = 5;
            nProbSimple = 17;
            nProbMartial = 27;
            nProbExotic = 15;
            nProbLight = 8;
            nProbMedium = 5;
            nProbHeavy = 3;
        }
        else
        if (nClass == CLASS_TYPE_CLERIC)
        {
            //dbSpeak("I am cleric");

            nProbMisc = 20;
            nProbClass = 10;
            nProbRodStaffWand = 10;
            nProbSimple = 25;
            nProbMartial = 7;
            nProbExotic = 5;
            nProbLight = 5;
            nProbMedium = 8;
            nProbHeavy = 10;
        }
        else
        if (nClass == CLASS_TYPE_DRUID)
        {
            //dbSpeak("I am druid");

            nProbMisc = 20;
            nProbClass = 25;
            nProbRodStaffWand = 15;
            nProbSimple = 10;
            nProbMartial = 5;
            nProbExotic = 5;
            nProbLight = 10;
            nProbMedium = 5;
            nProbHeavy = 5;
        }
        else
        if (nClass == CLASS_TYPE_MONK)
        {
            //dbSpeak("I am monk");
            nProbMisc = 20;
            nProbClass = 50;
            nProbRodStaffWand = 2;
            nProbSimple = 7;
            nProbMartial = 2;
            nProbExotic = 7;
            nProbLight = 4;
            nProbMedium = 4;
            nProbHeavy = 4;
        }
        else
        if (nClass == CLASS_TYPE_ROGUE)
        {
            //dbSpeak("I am rogue");

            nProbMisc = 25;
            nProbClass = 10;
            nProbRodStaffWand = 10;
            nProbSimple = 25;
            nProbMartial = 5;
            nProbExotic = 5;
            nProbLight = 10;
            nProbMedium = 5;
            nProbHeavy = 5;
        }
        else
        if (nClass == CLASS_TYPE_BARD)
        {
            //dbSpeak("I am bard");

            nProbMisc = 25;
            nProbClass = 5;
            nProbRodStaffWand = 5;
            nProbSimple = 25;
            nProbMartial = 10;
            nProbExotic = 10;
            nProbLight = 10;
            nProbMedium = 5;
            nProbHeavy = 5;
        }
        //else
        //{
        //    dbSpeak("No Valid Class");
        //}
        //dbSpeak("Table2Item: After Class Distribution");
        //* Create Items based on Probabilities
        int nRandom = d100();
        if (nRandom <= nProbMisc)
        {
            if (nSpecific == 0) CreateGenericMiscItem(oTarget, oAdventurer);
            else CreateSpecificMiscItem(oTarget, oAdventurer);

        }
        else
        if (nRandom <= nProbMisc + nProbClass)
        {   // * no need for a seperate specific function here
            CreateGenericClassItem(oTarget, oAdventurer, nSpecific);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand)
        {
            if (nSpecific == 0) CreateGenericRodStaffWand(oTarget, oAdventurer);
            else CreateSpecificRodStaffWand(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple)
        {
            if (nSpecific == 0) CreateGenericSimple(oTarget, oAdventurer);
            else CreateSpecificSimple(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple + nProbMartial)
        {

             if (nSpecific == 0) CreateGenericMartial(oTarget, oAdventurer);
             else CreateSpecificMartial(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple + nProbMartial + nProbExotic)
        {
            if (nSpecific == 0) CreateGenericExotic(oTarget, oAdventurer);
            else CreateSpecificExotic(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple + nProbMartial + nProbExotic + nProbLight)
        {
            if (nSpecific == 0) CreateGenericLightArmor(oTarget, oAdventurer);
            else CreateSpecificLightArmor(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple + nProbMartial + nProbExotic + nProbLight + nProbMedium)
        {
            if (nSpecific == 0) CreateGenericMediumArmor(oTarget, oAdventurer);
            else CreateSpecificMediumArmor(oTarget, oAdventurer);
        }
        else
        if (nRandom <= nProbMisc + nProbClass + nProbRodStaffWand + nProbSimple + nProbMartial + nProbExotic + nProbLight + nProbMedium + nProbHeavy)
        {
            if (nSpecific == 0) CreateGenericHeavyArmor(oTarget, oAdventurer);
            else CreateSpecificHeavyArmor(oTarget, oAdventurer);
        }
        //else
        //{
        //    dbSpeak("Generic Generic or Specific; error: 3524");
        //}
    }

//::///////////////////////////////////////////////
//:: GenerateTreasure
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
   Generate Treasure
   NOTE: When used by NPCs, the treasure is scaled
   to how powerful the NPC is.

   If used by containers, it is scaled by how
   powerful the PC is.

   PARAMETERS
   oLastOpener = The creature that opened the container
   oCreateOn = The place to put the treasure. If this is
    invalid then the treasure is placed on oLastOpener


*/
//:://////////////////////////////////////////////
//:: Created By:  Andrew
//:: Created On:
//:://////////////////////////////////////////////
void GenerateTreasure(int nTreasureType, object oLastOpener, object oCreateOn)
{

    //dbSpeak("*********************NEW TREASURE*************************");

    // * abort treasure if no one opened the container
    if (GetIsObjectValid(oLastOpener) == FALSE)
    {
        //dbSpeak("Aborted.  No valid Last Opener");
        return;
    }

    // * if no valid create on object, then create on oLastOpener
    if (oCreateOn == OBJECT_INVALID)
    {
        oCreateOn = oLastOpener;
    }

    // * if an Animal then generate 100% animal treasure

    // not done yet
    // * VARIABLES
   int nProbBook =   0;
   int nProbAnimal = 0;
   int nProbJunk =   0;
   int nProbGold = 0;
   int nProbGem = 0;
   int nProbJewel = 0;
   int nProbArcane = 0;
   int nProbDivine = 0;
   int nProbAmmo = 0;
   int nProbKit = 0;
   int nProbPotion = 0;
   int nProbTable2 = 0;

   int nSpecific = 0;
   int i = 0;
   int nNumberItems = GetNumberOfItems(nTreasureType);

   // * Set Treasure Type Values
   if (nTreasureType == TREASURE_LOW)
   {
    nProbBook   = LOW_PROB_BOOK;
    nProbAnimal = LOW_PROB_ANIMAL;
    nProbJunk   = LOW_PROB_JUNK;
    nProbGold   = LOW_PROB_GOLD;
    nProbGem    = LOW_PROB_GEM;
    nProbJewel  = LOW_PROB_JEWEL;
    nProbArcane = LOW_PROB_ARCANE;
    nProbDivine  = LOW_PROB_DIVINE;
    nProbAmmo = LOW_PROB_AMMO ;
    nProbKit = LOW_PROB_KIT;
    nProbPotion = LOW_PROB_POTION;
    nProbTable2 = LOW_PROB_TABLE2;
   }
   else if (nTreasureType == TREASURE_MEDIUM)
   {
    nProbBook   = MEDIUM_PROB_BOOK;
    nProbAnimal = MEDIUM_PROB_ANIMAL;
    nProbJunk   = MEDIUM_PROB_JUNK;
    nProbGold   = MEDIUM_PROB_GOLD;
    nProbGem    = MEDIUM_PROB_GEM;
    nProbJewel  = MEDIUM_PROB_JEWEL;
    nProbArcane = MEDIUM_PROB_ARCANE;
    nProbDivine  = MEDIUM_PROB_DIVINE;
    nProbAmmo = MEDIUM_PROB_AMMO ;
    nProbKit = MEDIUM_PROB_KIT;
    nProbPotion = MEDIUM_PROB_POTION;
    nProbTable2 = MEDIUM_PROB_TABLE2;
   }
   else if (nTreasureType == TREASURE_HIGH)
   {
    nProbBook   = HIGH_PROB_BOOK;
    nProbAnimal = HIGH_PROB_ANIMAL;
    nProbJunk   = HIGH_PROB_JUNK;
    nProbGold   = HIGH_PROB_GOLD;
    nProbGem    = HIGH_PROB_GEM;
    nProbJewel  = HIGH_PROB_JEWEL;
    nProbArcane = HIGH_PROB_ARCANE;
    nProbDivine  = HIGH_PROB_DIVINE;
    nProbAmmo = HIGH_PROB_AMMO ;
    nProbKit = HIGH_PROB_KIT;
    nProbPotion = HIGH_PROB_POTION;
    nProbTable2 = HIGH_PROB_TABLE2;
   }
   else if (nTreasureType == TREASURE_BOSS)
   { //dbSpeak("boss");
    nProbTable2 = 100;
    nSpecific = 1;
   }
   else if (nTreasureType == TREASURE_BOOK)
   {
    nProbBook = 90;
    nProbArcane = 6;
    nProbDivine = 4;
   }

   //dbSpeak("Generate Treasure nSpecific = " + IntToString(nSpecific));

   for (i = 1; i <= nNumberItems; i++)
   {
     int nRandom = d100();
     if (nRandom <= nProbBook)
        CreateBook(oCreateOn);                                // * Book
     else if (nRandom <= nProbBook + nProbAnimal)
        CreateAnimalPart(oCreateOn);                          // * Animal
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk)
        CreateJunk(oCreateOn);                                // * Junk
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold)
        CreateGold(oCreateOn, oLastOpener, nTreasureType);    // * Gold
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem)
        CreateGem(oCreateOn, oLastOpener, nTreasureType);     // * Gem
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel)
        CreateJewel(oCreateOn, oLastOpener, nTreasureType);   // * Jewel
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane)
        CreateArcaneScroll(oCreateOn, oLastOpener);   // * Arcane Scroll
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane + nProbDivine)
        CreateDivineScroll(oCreateOn, oLastOpener);   // * Divine Scroll
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane + nProbDivine + nProbAmmo)
        CreateAmmo(oCreateOn, oLastOpener);   // * Ammo
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane + nProbDivine + nProbAmmo + nProbKit)
        CreateKit(oCreateOn, oLastOpener);   // * Healing, Trap, or Thief kit
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane + nProbDivine + nProbAmmo + nProbKit + nProbPotion)
        CreatePotion(oCreateOn, oLastOpener);   // * Potion
     else if (nRandom <= nProbBook + nProbAnimal + nProbJunk + nProbGold + nProbGem + nProbJewel + nProbArcane + nProbDivine + nProbAmmo + nProbKit + nProbPotion + nProbTable2)
     {
        CreateTable2Item(oCreateOn, oLastOpener, nSpecific);   // * Weapons, Armor, Misc - Class based
     }
     //else
     // dbSpeak("other stuff");



   }
}
void GenerateLowTreasure(object oLastOpener, object oCreateOn=OBJECT_INVALID)
{
 GenerateTreasure(TREASURE_LOW, oLastOpener, oCreateOn);
}
void GenerateMediumTreasure(object oLastOpener, object oCreateOn=OBJECT_INVALID)
{
 GenerateTreasure(TREASURE_MEDIUM, oLastOpener, oCreateOn);
}
void GenerateHighTreasure(object oLastOpener, object oCreateOn=OBJECT_INVALID)
{
 GenerateTreasure(TREASURE_HIGH, oLastOpener, oCreateOn);
}
void GenerateBossTreasure(object oLastOpener, object oCreateOn=OBJECT_INVALID)
{
 GenerateTreasure(TREASURE_BOSS, oLastOpener, oCreateOn);
}
void GenerateBookTreasure(object oLastOpener, object oCreateOn=OBJECT_INVALID)
{
 GenerateTreasure(TREASURE_BOOK, oLastOpener, oCreateOn);
}
//::///////////////////////////////////////////////
//:: GenerateNPCTreasure
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*
   Preferrably called from OnSpawn scripts.
   Use the random treasure functions to generate
   appropriate treasure for the creature to drop.
*/
//:://////////////////////////////////////////////
//:: Created By: Brent
//:: Created On: January 2002
//:://////////////////////////////////////////////

void GenerateNPCTreasure(int nTreasureValue=1, object oTreasureGetter=OBJECT_SELF, object oKiller=OBJECT_SELF)
{
    //DestroyObject(OBJECT_SELF);
    // * if I am an animal ,then give me animal stuff instead
    if (GetObjectType(oTreasureGetter) == OBJECT_TYPE_CREATURE)
    {
        if (
            (GetRacialType(oTreasureGetter) == RACIAL_TYPE_UNDEAD) ||
            (GetRacialType(oTreasureGetter) == RACIAL_TYPE_ANIMAL) ||
            (GetRacialType(oTreasureGetter) == RACIAL_TYPE_BEAST) ||
            (GetRacialType(oTreasureGetter) == RACIAL_TYPE_MAGICAL_BEAST) ||
            (GetRacialType(oTreasureGetter) == RACIAL_TYPE_VERMIN)
           )
        {
            //CreateAnimalPart(oTreasureGetter);
            // April 23 2002: Removed animal parts. They are silly.
            return;
        }
    }

    if (nTreasureValue == 1)
    {
        // April 2002: 30% chance of not getting any treasure now
        // if a creature
        if (Random(100)+1 >= 75)
            GenerateTreasure(TREASURE_LOW, oTreasureGetter, oKiller);
    }
    else
    if (nTreasureValue == 2)
    {
        GenerateTreasure(TREASURE_MEDIUM, oTreasureGetter, oKiller);
    }
    else
    if (nTreasureValue == 3)
    {
        GenerateTreasure(TREASURE_HIGH, oTreasureGetter, oKiller);
    }
    else
    if (nTreasureValue == 4)
    {
        GenerateBossTreasure(oKiller, oTreasureGetter);
    }

}

// *
// * Theft Prevention
// *

//::///////////////////////////////////////////////
//:: ShoutDisturbed
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*

*/
//:://////////////////////////////////////////////
//:: Created By:
//:: Created On:
//:://////////////////////////////////////////////

// * Container shouts if disturbed
void ShoutDisturbed()
{
    if (GetIsDead(OBJECT_SELF) == TRUE)
    {
            object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, GetLocation(OBJECT_SELF), TRUE, OBJECT_TYPE_CREATURE);
        //Cycle through the targets within the spell shape until an invalid object is captured.
        while (GetIsObjectValid(oTarget))
        {
           if (GetFactionEqual(oTarget, OBJECT_SELF) == TRUE)
           {
               // * Make anyone who is a member of my faction hostile if I am violated
           object oAttacker = GetLastAttacker();
           SetIsTemporaryEnemy(oAttacker,oTarget);
           AssignCommand(oTarget, ActionAttack(oAttacker));
           }
           oTarget = GetNextObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, GetLocation(OBJECT_SELF), TRUE, OBJECT_TYPE_CREATURE);
        }
    }
    else if (GetIsOpen(OBJECT_SELF) == TRUE)
    {
            object oTarget = GetFirstObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, GetLocation(OBJECT_SELF), TRUE, OBJECT_TYPE_CREATURE);
        //Cycle through the targets within the spell shape until an invalid object is captured.
        while (GetIsObjectValid(oTarget))
        {
           if (GetFactionEqual(oTarget, OBJECT_SELF) == TRUE)
           {
               // * Make anyone who is a member of my faction hostile if I am violated
           object oAttacker = GetLastOpener();
           SetIsTemporaryEnemy(oAttacker,oTarget);
           AssignCommand(oTarget, ActionAttack(oAttacker));

           }
           oTarget = GetNextObjectInShape(SHAPE_SPHERE, RADIUS_SIZE_LARGE, GetLocation(OBJECT_SELF), TRUE, OBJECT_TYPE_CREATURE);
        }
    }
}


//::///////////////////////////////////////////////
//:: Determine Class to Use
//:: Copyright (c) 2002 Bioware Corp.
//:://////////////////////////////////////////////
/*
    Determines which of a NPC's three classes to
    use in the random treasure system
*/
//:://////////////////////////////////////////////
//:: Created By: Preston Watamaniuk
//:: Created On: April 4, 2002
//:://////////////////////////////////////////////
//:: Simplifications: The Krit (for WoG)
//   (I also changed the probability skewing that occurs when oCharacter has
//   a non-base class.)
//:://////////////////////////////////////////////

int nDetermineClassToUse(object oCharacter)
{
    int nClass1 = GetClassByPosition(1, oCharacter);
    int nClass2 = GetClassByPosition(2, oCharacter);
    int nClass3 = GetClassByPosition(3, oCharacter);

    // correct for unrecognized classes - assumes the first class will be a non-prestige player class
    if ( nClass2 > CLASS_TYPE_WIZARD ) nClass2 = CLASS_TYPE_INVALID;
    if ( nClass3 > CLASS_TYPE_WIZARD ) nClass3 = CLASS_TYPE_INVALID;

    // Get levels
    int nLevel1 = GetLevelByPosition(1, oCharacter);
    int nLevel2 = (CLASS_TYPE_INVALID == nClass2) ? 0 : GetLevelByPosition(2, oCharacter);
    int nLevel3 = (CLASS_TYPE_INVALID == nClass3) ? 0 : GetLevelByPosition(3, oCharacter);

    // Safety check.
    if ( nLevel1 < 1 )
        nLevel1 = 1;

    // Choose one of the three classes.
    int nUseClass = Random(nLevel1 + nLevel2 + nLevel3); // Note: 0-based
    if ( nUseClass < nLevel1 )                           // Note: strict inequality
        return nClass1;
    if ( nUseClass < nLevel1 + nLevel2 )
        return nClass2;
    return nClass3;
}


//:://////////////////////////////////////////////
//:: Treasure logic that used to be in nw_o2_classweap
//:://////////////////////////////////////////////


// Given a number, converts to a string padded to the specified length.
// If the number is too big for the length, it will be truncated, so be careful!
// Currently, we support at most two spaces being added. (It's trivial to up
// this limit, should the need arise.)
string PaddedInt(int iNumber, int iLength);
string PaddedInt(int iNumber, int iLength)
{
    return GetStringRight("  " + IntToString(iNumber), iLength);
}

// Returns a string indicating a single character's weapon-focus-based feats.
// The string consists of 5-character pieces. The first 3 characters are a
// BASE_ITEM_* constant converted to a string, and the last 2 characters are
// a level converted to a string.
string GetCharFocusPref(object oAdventurer)
{
    int nHD = GetHitDice(oAdventurer);
    int nWM = GetLevelByClass(CLASS_TYPE_WEAPON_MASTER, oAdventurer);
    string sFocus = "";
    string sChoice = "";
    string sArchery = ""; // Arcane archer focus

    // Pretty dreary here. Just check each weapon focus feat to see it the
    // character has it. If so, also check for specialization and choice.
    if ( GetHasFeat(FEAT_WEAPON_FOCUS_BASTARD_SWORD, oAdventurer) ) {
        string sPiece = PaddedInt(BASE_ITEM_BASTARDSWORD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_BASTARD_SWORD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_BASTARDSWORD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_BATTLE_AXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_BATTLEAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_BATTLE_AXE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_BATTLEAXE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_CLUB, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_CLUB, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_CLUB, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_CLUB, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_DAGGER, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_DAGGER, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_DAGGER, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_DAGGER, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_DART, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_DART, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_DART, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_DIRE_MACE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_DIREMACE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_DIRE_MACE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_DIREMACE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_DOUBLE_AXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_DOUBLEAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_DOUBLE_AXE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_DOUBLEAXE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_DWAXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_DWARVENWARAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_DWAXE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_DWAXE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_GREAT_AXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_GREATAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_GREAT_AXE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_GREATAXE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_GREAT_SWORD, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_GREATSWORD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_GREAT_SWORD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_GREATSWORD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_HALBERD, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_HALBERD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_HALBERD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_HALBERD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_HAND_AXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_HANDAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_HAND_AXE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_HANDAXE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_HEAVY_CROSSBOW, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_HEAVYCROSSBOW, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_HEAVY_CROSSBOW, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_HEAVY_FLAIL, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_HEAVYFLAIL, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_HEAVY_FLAIL, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_HEAVYFLAIL, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_KAMA, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_KAMA, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_KAMA, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_KAMA, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_KATANA, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_KATANA, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_KATANA, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_KATANA, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_KUKRI, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_KUKRI, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_KUKRI, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_KUKRI, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_CROSSBOW, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LIGHTCROSSBOW, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LIGHT_CROSSBOW, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_FLAIL, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LIGHTFLAIL, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LIGHT_FLAIL, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_LIGHTFLAIL, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_HAMMER, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LIGHTHAMMER, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LIGHT_HAMMER, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_LIGHTHAMMER, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LONGBOW, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LONGBOW, 3) + PaddedInt(nHD, 2);
        sArchery += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LONGBOW, oAdventurer) )
            sArchery += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LONG_SWORD, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LONGSWORD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LONG_SWORD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_LONGSWORD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_LIGHT_MACE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_LIGHTMACE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_LIGHT_MACE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_LIGHTMACE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_MORNING_STAR, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_MORNINGSTAR, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_MORNING_STAR, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_MORNINGSTAR, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_STAFF, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_QUARTERSTAFF, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_STAFF, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_QUARTERSTAFF, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_RAPIER, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_RAPIER, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_RAPIER, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_RAPIER, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SCIMITAR, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SCIMITAR, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SCIMITAR, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_SCIMITAR, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SCYTHE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SCYTHE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SCYTHE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_SCYTHE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SHORTBOW, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SHORTBOW, 3) + PaddedInt(nHD, 2);
        sArchery += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SHORTBOW, oAdventurer) )
            sArchery += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SHORT_SWORD, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SHORTSWORD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SHORT_SWORD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_SHORTSWORD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SHURIKEN, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SHURIKEN, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SHURIKEN, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SICKLE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SICKLE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SICKLE, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_SICKLE, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SLING, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SLING, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SLING, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_SPEAR, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_SHORTSPEAR, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_SPEAR, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_SHORTSPEAR, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_THROWING_AXE, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_THROWINGAXE, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_THROWING_AXE, oAdventurer) )
            sFocus += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_TRIDENT, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_TRIDENT, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_TRIDENT, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_TRIDENT, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_TWO_BLADED_SWORD, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_TWOBLADEDSWORD, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_TWO_BLADED_SWORD, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_TWOBLADEDSWORD, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_WAR_HAMMER, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_WARHAMMER, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_WAR_HAMMER, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_WARHAMMER, oAdventurer) )
                sChoice += sPiece;
    }

    if (GetHasFeat(FEAT_WEAPON_FOCUS_WHIP, oAdventurer)) {
        string sPiece = PaddedInt(BASE_ITEM_WHIP, 3) + PaddedInt(nHD, 2);
        sFocus += sPiece;

        if ( GetHasFeat(FEAT_WEAPON_SPECIALIZATION_WHIP, oAdventurer) )
            sFocus += sPiece;

        if ( nWM > 0 )
            if ( GetHasFeat(FEAT_WEAPON_OF_CHOICE_WHIP, oAdventurer) )
                sChoice += sPiece;
    }

    // Archery counts for focus (AA levels will be factored in later).
    sFocus += sArchery;
    // Checking for the epic feats is tedious with little payoff. Instead,
    // just assume the character will take the epic versions by, say, level 24.
    if ( nHD > 23 )
        sFocus += sFocus;
    // Weapon masters can get repeat-counted at levels 5 (superior focus) and
    // 13 (epic superior focus).
    if ( nWM > 12 )
        sChoice += sChoice + sChoice;
    else if ( nWM > 4 )
        sChoice += sChoice;
    // Arcane archers should get some parity with weapon masters.
    // Slightly different cut-offs because AAs get feats at those levels).
    if ( "" != sArchery ) {
        int nAA = GetLevelByClass(CLASS_TYPE_ARCANE_ARCHER, oAdventurer);
        if ( nAA > 13 )
            sChoice += sArchery + sArchery;
        else if ( nAA > 5 )
            sChoice += sArchery;
    }

    return sFocus + sChoice;
}

// Returns a string indicating a single character's weapon-critical-based feats.
// The string consists of 5-character pieces. The first 3 characters are a
// BASE_ITEM_* constant converted to a string, and the last 2 characters are
// a level converted to a string.
string GetCharCriticalPref(object oAdventurer)
{
    int nHD = GetHitDice(oAdventurer);
    string sCrits = "";

    // Pretty dreary here. Just check each improved critical feat to see it the
    // character has it.
    if ( GetHasFeat(FEAT_IMPROVED_CRITICAL_BASTARD_SWORD, oAdventurer) ) {
        sCrits += PaddedInt(BASE_ITEM_BASTARDSWORD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_BATTLE_AXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_BATTLEAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_CLUB, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_CLUB, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_DAGGER, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_DAGGER, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_DART, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_DART, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_DIRE_MACE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_DIREMACE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_DOUBLE_AXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_DOUBLEAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_DWAXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_DWARVENWARAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_GREAT_AXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_GREATAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_GREAT_SWORD, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_GREATSWORD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_HALBERD, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_HALBERD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_HAND_AXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_HANDAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_HEAVY_CROSSBOW, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_HEAVYCROSSBOW, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_HEAVY_FLAIL, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_HEAVYFLAIL, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_KAMA, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_KAMA, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_KATANA, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_KATANA, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_KUKRI, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_KUKRI, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_CROSSBOW, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LIGHTCROSSBOW, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_FLAIL, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LIGHTFLAIL, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_HAMMER, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LIGHTHAMMER, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LONGBOW, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LONGBOW, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LONG_SWORD, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LONGSWORD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_LIGHT_MACE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_LIGHTMACE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_MORNING_STAR, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_MORNINGSTAR, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_STAFF, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_QUARTERSTAFF, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_RAPIER, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_RAPIER, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SCIMITAR, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SCIMITAR, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SCYTHE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SCYTHE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SHORTBOW, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SHORTBOW, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SHORT_SWORD, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SHORTSWORD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SHURIKEN, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SHURIKEN, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SICKLE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SICKLE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SLING, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SLING, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_SPEAR, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_SHORTSPEAR, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_THROWING_AXE, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_THROWINGAXE, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_TRIDENT, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_TRIDENT, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_TWO_BLADED_SWORD, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_TWOBLADEDSWORD, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_WAR_HAMMER, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_WARHAMMER, 3) + PaddedInt(nHD, 2);
    }

    if (GetHasFeat(FEAT_IMPROVED_CRITICAL_WHIP, oAdventurer)) {
        sCrits += PaddedInt(BASE_ITEM_WHIP, 3) + PaddedInt(nHD, 2);
    }

    // Checking for the epic feats is tedious with little payoff. Instead,
    // just assume the character will take the epic versions by a reasonable
    // level if they meet the strength requirement.
    int iBaseStrength = GetAbilityScore(oAdventurer, ABILITY_STRENGTH, TRUE);
    if ( iBaseStrength > 24  &&  nHD > 29 ) // Devastating crit (and overwhelming)
        sCrits += sCrits + sCrits;
    else if ( iBaseStrength > 22  &&  nHD > 26 ) // Overwhelming crit
        sCrits += sCrits;

    return sCrits;
}

// Returns the weapon that we should assume a character wants based upon class.
// This is a three-character string. Aside from the special return values "DRU",
// "MNK", and "WIZ", this string will contain a BASE_ITEM_* constant.
string GetCharClassWeapon(object oAdventurer)
{
    switch ( nDetermineClassToUse(oAdventurer) )
    {
        case CLASS_TYPE_BARBARIAN:  return PaddedInt(BASE_ITEM_GREATAXE, 3);
        case CLASS_TYPE_BARD:       return PaddedInt(BASE_ITEM_SHORTSWORD, 3);
        case CLASS_TYPE_CLERIC:     return PaddedInt(BASE_ITEM_LIGHTMACE, 3);
        case CLASS_TYPE_DRUID:      return "DRU";
        case CLASS_TYPE_FIGHTER:    return PaddedInt(BASE_ITEM_LONGSWORD, 3);
        case CLASS_TYPE_MONK:       return "MNK";
        case CLASS_TYPE_PALADIN:    return PaddedInt(BASE_ITEM_LONGSWORD, 3);
        case CLASS_TYPE_RANGER:     return PaddedInt(BASE_ITEM_LONGSWORD, 3);
        case CLASS_TYPE_ROGUE:      return PaddedInt(BASE_ITEM_SHORTSWORD, 3);
        case CLASS_TYPE_SORCERER:   return PaddedInt(BASE_ITEM_DAGGER, 3);
        case CLASS_TYPE_WIZARD:     return "WIZ";
    }

    // Should not get here, but everyone can use a dagger.
    return PaddedInt(BASE_ITEM_DAGGER, 3);
}

// Returns a string indicating a single character's class-based weapon preference.
// The string consists of 5-characters. The first 3 characters are either a
// special code (DRU, MNK, WIZ, or EXT) or a BASE_ITEM_* constant converted to
// a string, and the last 2 characters are a level converted to a string.
string GetCharClassWeaponPref(object oAdventurer)
{
    // Let exotic proficiency override class considerations.
    if ( GetHasFeat(FEAT_WEAPON_PROFICIENCY_EXOTIC, oAdventurer) )
        return "EXT" + PaddedInt(GetHitDice(oAdventurer), 2);

    return GetCharClassWeapon(oAdventurer) + PaddedInt(GetHitDice(oAdventurer), 2);
}

// Returns a string indicating a single character's preferred weapons.
// The string consists of 5-character pieces. The first 3 characters either
// a special code (DRU, MNK, WIZ, or EXT) or a BASE_ITEM_* constant converted
// to a string, and the last 2 characters are a level converted to a string.
string GetCharPreference(object oAdventurer)
{
    string sRetVal = GetCharFocusPref(oAdventurer) +
                     GetCharCriticalPref(oAdventurer);

    if ( "" == sRetVal ) {
        // No feats, so choose a weapon based on class.
        sRetVal = GetCharClassWeaponPref(oAdventurer);
    }
    else if ( GetStringLength(sRetVal) == 5 ) {
        // Give people with a single weapon feat an edge over those getting
        // a weapon via class.
        sRetVal += sRetVal;
    }

    return sRetVal;
}


// Returns a string indicating the party's preferred weapons.
// The string consists of 5-character pieces. The first 3 characters are either
// a special code (DRU, MNK, WIZ, or EXT) or a BASE_ITEM_* constant converted
// to a string, and the last 2 characters are a level converted to a string.
string GetPartyPreference(object oAdventurer)
{
    string sRetVal = "";
    object oArea = GetArea(oAdventurer);

    // Loop through the PCs in the party.
    object oParty = GetFirstFactionMember(oAdventurer);
    while ( OBJECT_INVALID != oParty ) {
        // Only PCs' in the same area count.
        if ( GetArea(oParty) == oArea )
            sRetVal += GetCharPreference(oParty);

        // Update the loop.
        oParty = GetNextFactionMember(oAdventurer);
    }

    return sRetVal;
}

// Returns a string containig a particular preferred weapon for one party member.
// The string consists of 5 characters. The first 3 characters are either a
// special code (DRU, MNK, WIZ, or EXT) or a BASE_ITEM_* constant converted to
// a string, and the last 2 characters are a level converted to a string.
string ChoosePreferenceForParty(object oAdventurer)
{
    // Collect the party preferences, then choose one of them.
    string sPrefs = GetPartyPreference(oAdventurer);
    int iNumChoices = GetStringLength(sPrefs) / 5;
    int iSelect = Random(iNumChoices);

    return GetSubString(sPrefs, 5 * iSelect, 5);
}


//:://////////////////////////////////////////////

