// Include file for storing commonly-used functions
// Created By:    Mike Immordino
// Created Date:  12-08-03
// Modified Date: 12-18-03
//
// Included Functions (see each function for description):
//     createDoor();
//     beamMeUp(oPC,oDest);
//     checkSubString(sOrig,sSub);


// The below is needed to compile successfully;
// uncomment, compile, comment out, then save

//void main()  {}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// createDoor():  this function is used by the secret door script, and creates
//                a hidden wall door.  The type of door created (wooden, stone,
//                or metal) is determined by a string passed in the call.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
void createDoor(string sDoorType)
{
    int sLen = GetStringLength(GetName(OBJECT_SELF));
    // get the name of the trigger, minus the door type on the end
    string sDoor = GetStringLeft(GetName(OBJECT_SELF),sLen-2);

    object oSDoor1;
    object oSDoor2;
    location lDoor1 = GetLocation(GetObjectByTag(sDoor+"_loc1"));
    location lDoor2 = GetLocation(GetObjectByTag(sDoor+"_loc2"));

    // create a pair of secret doors - sDoorType defines appearance
    oSDoor1 = CreateObject(OBJECT_TYPE_PLACEABLE,sDoorType,lDoor1,TRUE);
    oSDoor2 = CreateObject(OBJECT_TYPE_PLACEABLE,sDoorType,lDoor2,TRUE);

    // set the destination variables on the door objects
    SetLocalString(oSDoor1,"Dest","WP_"+sDoor+"_dest");
    SetLocalString(oSDoor2,"Dest","WP_"+sDoor+"_dest2");

    // open the second door so when we appear, it will already be opened
    AssignCommand(oSDoor2,PlayAnimation(ANIMATION_PLACEABLE_OPEN));

    // make the doors invulnerable so nobody screws with them
    SetPlotFlag(oSDoor1,1);
    SetPlotFlag(oSDoor2,1);
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// beamMeUp(object oPC, location lDest):  this function is used to send
//        the PC object passed in the call and all his companions (familiars,
//        henchman, charmed, etc...) to a given object (waypoint), also
//        specified in the function call.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
void beamMeUp(object oPC, object oDest)
{
   // teleport the PC first
   AssignCommand(oPC,ActionJumpToObject(oDest,FALSE));

   // collect any henchmen, familiars, charmed lackeys, etc...
   object oAnimal = GetAssociate(ASSOCIATE_TYPE_ANIMALCOMPANION,oPC);
   object oDominated = GetAssociate(ASSOCIATE_TYPE_DOMINATED,oPC);
   object oFamiliar = GetAssociate(ASSOCIATE_TYPE_FAMILIAR,oPC);
   object oHenchman = GetAssociate(ASSOCIATE_TYPE_HENCHMAN,oPC);
   object oSummoned = GetAssociate(ASSOCIATE_TYPE_SUMMONED,oPC);

   // send them all on their merry way
   AssignCommand(oAnimal,ClearAllActions());
   AssignCommand(oAnimal,ActionJumpToObject(oDest,FALSE));
   AssignCommand(oDominated,ClearAllActions());
   AssignCommand(oDominated,ActionJumpToObject(oDest,FALSE));
   AssignCommand(oFamiliar,ClearAllActions());
   AssignCommand(oFamiliar,ActionJumpToObject(oDest,FALSE));
   AssignCommand(oHenchman,ClearAllActions());
   AssignCommand(oHenchman,ActionJumpToObject(oDest,FALSE));
   AssignCommand(oSummoned,ClearAllActions());
   AssignCommand(oSummoned,ActionJumpToObject(oDest,FALSE));
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// int checkSubString(string sOrig, string sSub):  this function is used to
//        search a string, character by character, and look for a pattern
//        passed in the call.  It returns a "1" if the pattern is found, or
//        a "0" if the pattern is not found.
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
int checkSubString(string sOrig, string sSub)
{
   int iFound = 0;   // why no Booleans, Bioware???
   int idx = 0;      // index for looping
   int iOrigLen = GetStringLength(sOrig);     // # of characters in the string
   int iSubLen = GetStringLength(sSub);    // # of characters in the substring
   string sSearchMe = GetStringUpperCase(sOrig);  // convert the string to uppercase
   string sSearchSub = GetStringUpperCase(sSub);  // convert the substring to uppercase

   for (idx=0; idx <= iOrigLen; idx++)
   {
     // check if the substring is found in the original string; use the loop index
     // to go through the original string, one character at a time
     if (GetSubString(sSearchMe,idx,iSubLen) == sSearchSub)
     {  iFound = 1;
        return iFound;  // if we find it, break out of the loop
     }
   }  // end For loop

   return iFound;
}

//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
