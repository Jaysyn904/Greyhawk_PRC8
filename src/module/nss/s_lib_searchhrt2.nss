// Starts a search by the PC speaker of the NPC bookshelf for interesting books.
// Npte, this is for all areas other than Greyhawk Library
#include "prc_class_const"
// Locals:
// "GH_LIB_FoundBook_" + ## on PC, indicates which books have been found so far.
// "GH_LIB_SearchObject" on PC, links to bookshelf
// "CompletedTime_" + String(PC) on bookshelf, rounds of searching completed.
// "RequiredTime_" + String(PC) on bookshelf, rounds of searching required.
// "SearchActive_" + String(PC) on bookshelf, indicates if a search is in progress.


// Makes oResearcher conduct another round of searching for a book.
// nReqTime is the number of rounds that must be spent searching to get a result.
// nAlreadyDid is the number of rounds spent searching as of this round.
void DoSearch(object oResearcher, int nReqTime, int nAlreadyDid);

// Gradually undoes oResearcher's progress searching for a book.
void DoUnsearch(object oResearcher);


void main()
{
    object oBookshelf = OBJECT_SELF;
    object oResearcher = GetPCSpeaker();
    string sResearcher = ObjectToString(oResearcher);

    // Prevent double-searches.
    if ( GetLocalInt(oBookshelf, "SearchActive_" + sResearcher) )
        return;

    // Flag this search as being in progress.
    SetLocalInt(oBookshelf, "SearchActive_" + sResearcher, TRUE);
    SetLocalObject(oResearcher, "GH_LIB_SearchObject", oBookshelf);

    // Determine the search time.
    int nReqTime = GetLocalInt(oBookshelf, "RequiredTime_" + sResearcher);
    if ( nReqTime == 0 )
    {
        // No previous search time recorded. Determine a random time.
        nReqTime = d4(2);
        SetLocalInt(oBookshelf, "RequiredTime_" + sResearcher, nReqTime);
    }

    // Determine the rounds already searched.
    int nAlreadyDid = GetLocalInt(oBookshelf, "CompletedTime_" + sResearcher);

    // Initiate the search.
    DoSearch(oResearcher, nReqTime, nAlreadyDid);
}


// Makes oResearcher conduct another round of searching for a book.
// nReqTime is the number of rounds that must be spent searching to get a result.
// nAlreadyDid is the number of rounds spent searching as of this round.
void DoSearch(object oResearcher, int nReqTime, int nAlreadyDid)
{
    object oBookshelf = OBJECT_SELF;


    // Make sure oResearcher is still searching here.
    if ( GetLocalObject(oResearcher, "GH_LIB_SearchObject") != oBookshelf )
    {
        // oResearcher moved on (or logged out). Have his progress slowly fade.
        SetLocalInt(oBookshelf, "SearchActive_" + ObjectToString(oResearcher), FALSE);
        SetLocalInt(oBookshelf, "CompletedTime_" + ObjectToString(oResearcher), nAlreadyDid);
        DoUnsearch(oResearcher);
        return;
    }

    // Make sure oResearcher is still close enough to search.
    if ( GetDistanceBetween(oResearcher, oBookshelf) > 4.0 )
    {
        SendMessageToPC(oResearcher, "You are too far from the " +
            GetStringLowerCase(GetName(oBookshelf)) + " to read the titles.  " +
            "Try staying closer if you want to search for a book.");
        // Have the progress slowly fade.
        SetLocalInt(oBookshelf, "SearchActive_" + ObjectToString(oResearcher), FALSE);
        SetLocalInt(oBookshelf, "CompletedTime_" + ObjectToString(oResearcher), nAlreadyDid);
        DoUnsearch(oResearcher);
        return;
    }

    // Check for needing more time.
    if ( nAlreadyDid < nReqTime )
    {
        SendMessageToPC(oResearcher, "You search the scattered tomes and texts...");
        if ( nAlreadyDid + 1 < nReqTime )
            SendMessageToPC(oResearcher, "This will take " + IntToString(nReqTime - nAlreadyDid) + " rounds to complete.");
        else
            SendMessageToPC(oResearcher, "This will take 1 round to complete.");

        // Provide (random) appropriate animations.
        switch ( d8() )
        {
            case 1: AssignCommand(oResearcher, SetFacingPoint(GetPosition(oBookshelf)));
                    AssignCommand(oResearcher, PlayAnimation(ANIMATION_LOOPING_LOOK_FAR, 1.0, 2.0));
                    break;

            case 2: AssignCommand(oResearcher, SetFacingPoint(GetPosition(oBookshelf)));
                    AssignCommand(oResearcher, PlayAnimation(ANIMATION_LOOPING_GET_MID, 1.0, 3.0));
                    break;

            case 3: AssignCommand(oResearcher, PlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD));
                    break;

            case 4: AssignCommand(oResearcher, PlayAnimation(ANIMATION_FIREFORGET_PAUSE_BORED));
                    break;

            case 5: AssignCommand(oResearcher, SetFacing(IntToFloat(Random(360))));
                    AssignCommand(oResearcher, PlayAnimation(ANIMATION_LOOPING_PAUSE_TIRED, 1.0, 3.0));
                    AssignCommand(oResearcher, DelayCommand(3.0, SetFacingPoint(GetPosition(oBookshelf))));
                    break;

            default: AssignCommand(oResearcher, SetFacing(IntToFloat(Random(360))));
                     AssignCommand(oResearcher, PlayAnimation(ANIMATION_FIREFORGET_READ));
        }

        // Schedule another round of searching.
        DelayCommand(6.0, DoSearch(oResearcher, nReqTime, nAlreadyDid + 1));
        return;
    }


    // ****  The results of the search  ****


    // A little something for the low-level scholars . . .
    int nScholarBonus = 0;
    if ( GetXP(oResearcher) <= 1000  &&
         0 < (GetLevelByClass(CLASS_TYPE_WIZARD, oResearcher) +
				GetLevelByClass(CLASS_TYPE_ARCHIVIST, oResearcher) +
				GetLevelByClass(CLASS_TYPE_WARLOCK, oResearcher) +
				GetLevelByClass(CLASS_TYPE_DREAD_NECROMANCER, oResearcher) +
				GetLevelByClass(CLASS_TYPE_SHADOWCASTER, oResearcher) +
				GetLevelByClass(CLASS_TYPE_WARMAGE, oResearcher) +
				GetLevelByClass(CLASS_TYPE_BARD, oResearcher) ))
        // Minor XP gain to be awarded later.
        nScholarBonus = 20;

    // See if the PC can find a book to check out.
    if ( GetIsSkillSuccessful(oResearcher, SKILL_SEARCH, 22) )
    {
        // Determine the book found.
        int nBook = d20();
        string sResRef = "";
        string sSpecial = GetLocalString(oBookshelf, "SpecialBooks");
        string sLocal = GetLocalString(oBookshelf, "LocalBooks");
        int nReward = 10;

        // Make sure this book has not been found already this session.
        if ( !GetLocalInt(oResearcher, "GH_LIB_FoundBook_" + IntToString(nBook)) )
            // Get the book's ResRef and associated XP.
            switch ( nBook )
            {
                // Mundanish books.
                case  1: sResRef = sLocal + "x1_it_sparscr604"; nReward =  25; break;
                case  2: sResRef = sLocal + ", nw_it_sparscr705"; nReward =  25; break;
                case  3: sResRef = sLocal + "x2_it_sparscr602"; nReward =  25; break;
                case  4: sResRef = sLocal + ", x2_it_sparscr303"; nReward =  25; break;
                case  5: sResRef = sLocal + "x2_it_spdvscr605"; nReward =  18; break;
                case  6: sResRef = sLocal + "nw_it_sparscr402"; nReward = 60; break;
                case  7: sResRef = sLocal + "nw_it_spdvscr302"; nReward = 55; break;
                case  8: sResRef = sLocal + "nw_it_spdvscr401"; nReward = 45; break;

                // Special books.
                case 11: sResRef = sSpecial + "mvi_sc_shelter"; nReward = 250; break;
                case 12: sResRef = sSpecial + "sy_it_spdvscr901"; nReward = 250; break;
                case 13: sResRef = sSpecial + "specialscroll01"; nReward = 150; break;
                // Default: no book found, despite a successful search.
            }

        // Feedback and book creation.
        if ( sResRef != "" )
        {
            // Book found!
            if ( nScholarBonus > 0 )
                SendMessageToPC(oResearcher, "You gain general knowledge by " +
                    "reading over the texts, and you found an interesting book!");
            else
                SendMessageToPC(oResearcher, "You found an interesting scroll!");
            // Give the book to the player.
            CreateItemOnObject(sResRef, oResearcher);
            SetLocalInt(oResearcher, "GH_LIB_FoundBook_" + IntToString(nBook), TRUE);
        }
        else if ( nScholarBonus > 0 )
            // The PC did not have much luck in finding a specially useful text.
            SendMessageToPC(oResearcher, "You look through several books and " +
                "gain general knowledge.  Perhaps further research will " +
                "yield new information.");
        else
            // The PC did not have much luck in finding a useful text.
            SendMessageToPC(oResearcher, "You look through several books.  " +
                "Most appear to contain mundane information that you already knew about.  " +
                "Perhaps further research will yield new information.");

        // XP reward.
        GiveXPToCreature(oResearcher, nReward + nScholarBonus);
    }//if (search successful)

    else if ( nScholarBonus > 0 )
    {
        // Failed check, but did learn something.
        SendMessageToPC(oResearcher, "No book grabs your attention well enough " +
            "to take with you, but you do gain general knowledge " +
            "by reading over the texts.");
        GiveXPToCreature(oResearcher, nScholarBonus);
    }
    else
        // Too bad...
        SendMessageToPC(oResearcher, "Nothing here is grabbing your attention " +
            "to warrant further investigation.");


    // Clean up the local variables.
    string sResearcher = ObjectToString(oResearcher);
    DeleteLocalObject(oResearcher, "GH_LIB_SearchObject");
    DeleteLocalInt(oBookshelf, "CompletedTime_" + sResearcher);
    DeleteLocalInt(oBookshelf, "RequiredTime_" + sResearcher);
    DeleteLocalInt(oBookshelf, "SearchActive_" + sResearcher);
}


// Gradually undoes oResearcher's progress searching for a book.
void DoUnsearch(object oResearcher)
{
    object oBookshelf = OBJECT_SELF;
    string sResearcher = ObjectToString(oResearcher);

    // Abort if the search was resumed.
    if ( GetLocalInt(oBookshelf, "SearchActive_" + sResearcher) )
        return;

    // Decrease the progress made so far.
    int nAlreadyDid = GetLocalInt(oBookshelf, "CompletedTime_" + sResearcher) - 1;

    if ( nAlreadyDid > 0 )
    {
        // Record progress not yet lost and repeat.
        SetLocalInt(oBookshelf, "CompletedTime_" + sResearcher, nAlreadyDid);
        DelayCommand(60.0, DoUnsearch(oResearcher));
    }
    else
        // Clean up the local. Might not be needed anymore.
        DeleteLocalInt(oBookshelf, "CompletedTime_" + sResearcher);
}
