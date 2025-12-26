// _kmb_wog_inc.nss
//
// This sets up the maps for use with the Killer Map Books (see _kmb_inc.nss).
// This include should be in the OnModuleLoad event script (HC_On_Mod_Load.nss for
// WoG) and SetupKMBAreas() should be called from that script. With that call,
// The MapRegion local integer will be set for the areas listed below and does not
// have to be set for each area.
//
// In addition, the map name for each Map Region is set globally and can be used
// update the map book item descriptions when a new map is added to a PC's map book
// by calling UpdateMapbookDesc on the book object.

#include "_kmb_inc"

const string MAP_REGION_NAME_PREFIX = "KMB_MapRegionName";

// This is the function to change when new maps or map regions are made available
// or when area tags change
void SetupKMBAreas();

// Set up an individual area, including its local map region value, and its region name
// Example: To set up an area with tag GT_GHRoad to be part of
// map region 22 and call that group of maps "Hommlet and Nulb", call
//   SetupKMBArea(22, "GT_GHRoad", "Hommlet and Nulb");
void SetupKMBArea(int MapRegion, string sAreaTag, string sMapRegionName);

// Updates the description of a PC's map book item to reflect the maps he has written to it.
void UpdateMapbookDesc(object oMapBook);

// This is the function to change when new maps or map regions are made available
// or when area tags change
// Order doesn't techincally matter. But, it's probably easiest to keep everything
// straight if we cluster the areas by map region.
void SetupKMBAreas()
    {
    string MapRegionName;

    MapRegionName = "Greyhawk";
    SetupKMBArea(1, "GHOldCity", MapRegionName);    //Greyhawk - Old City South Section
    SetupKMBArea(1, "GreyhawkDocks", MapRegionName);    //Greyhawk - Docks
    SetupKMBArea(1, "GreyhawkGardenandHighQuarters", MapRegionName);    //Greyhawk - Garden and High Quarters
    SetupKMBArea(1, "GreyhawkOldCityNorth", MapRegionName); //Greyhawk - Old City North Section
    SetupKMBArea(1, "GreyhawkRiverQuarterClerksburg", MapRegionName);   //Greyhawk - River Quarter & Clerksburg
    SetupKMBArea(1, "wog_riverside", MapRegionName);    //Greyhawk - Riverside
    MapRegionName = "Borderkeep and Environs";
    SetupKMBArea(2, "bkf_south", MapRegionName);    //Wild Coast - Southern Borderkeep Forest
    SetupKMBArea(2, "Borderkeep", MapRegionName);   //Borderkeep - On the Edge of the Borderlands
    SetupKMBArea(2, "ForestENofBK", MapRegionName); //Wild Coast - Black Arrow Forest
    SetupKMBArea(2, "ForestEofBK", MapRegionName);  //Wild Coast - Borderkeep Forest
    MapRegionName = "Shield Lands";
    SetupKMBArea(3, "AlongtheRiverVeng", MapRegionName);    //Shield Lands - The Siege of Critwall
    SetupKMBArea(3, "ShieldLandsWest", MapRegionName);  //Shield Lands - Remains of the Western Reach
    SetupKMBArea(3, "sl_battledowns", MapRegionName);   //Shield Lands - The Plague Fields & Battledown
    SetupKMBArea(3, "sl_docamald", MapRegionName);  //Shield Lands - The Eastern Border & The Fallen Garrison of Docamald
    SetupKMBArea(3, "SL_eastvale", MapRegionName);  //Shield Lands - The Eastern Vale & the Ruins of Gensal Cathedral
    SetupKMBArea(3, "SL_LawsForge", MapRegionName); //Shield Lands - Law's Forge
    SetupKMBArea(3, "SL_NorthMarch", MapRegionName);    //Shield Lands - The Northern March and the Trail of Skulls
    MapRegionName = "Wild Coast - Kobold Lands";
    SetupKMBArea(10, "KoboldLands", MapRegionName); //Wild Coast - The Kobold Territory (The Remains of Safeton)
    SetupKMBArea(10, "web_koblands", MapRegionName);    //Kobold Lands
    MapRegionName = "Kreaglewood Forest";
    SetupKMBArea(11, "Forest2NofBK", MapRegionName);    //Kreaglewood Forest
    SetupKMBArea(11, "ForestNofBK", MapRegionName); //Kreaglewood Forest - Southern
    MapRegionName = "Welkwood and Suss Forests";
    SetupKMBArea(12, "ForestUM", MapRegionName);    //Welkwood -- Into the Ancient Forest
    SetupKMBArea(12, "UndermountainEntrance", MapRegionName);   //The Suss Forest -- Into the Whispering Woods
    MapRegionName = "Isle of Ruskis";
    SetupKMBArea(13, "IsleofRuskis", MapRegionName);    //Ruskis - The Isle of Ruskis
    MapRegionName = "Ruskis Caverns";
    SetupKMBArea(14, "RuskisCaverns", MapRegionName);   //Ruskis Caverns
    SetupKMBArea(14, "RuskisCaverns3rdlevel", MapRegionName);   //Ruskis Caverns
    SetupKMBArea(14, "RuskisCavernsLower", MapRegionName);  //Ruskis Caverns
    SetupKMBArea(14, "RuskisSideCavern", MapRegionName);    //Ruskis Side Cavern
    MapRegionName = "Cairn Hills";
    SetupKMBArea(15, "BanditLands", MapRegionName); //Cairn Hills - The Bandit Lands
    SetupKMBArea(15, "CairnHills", MapRegionName);  //Cairn Hills - The Upper Regions
    MapRegionName = "Critwall";
    SetupKMBArea(16, "Critwall", MapRegionName);    //Critwall - Last Free City of the Shield Lands
    SetupKMBArea(16, "CritwallDocks", MapRegionName);   //Critwall - Docks
    MapRegionName = "Wild Coast - Goblin Territories";
    SetupKMBArea(17, "GoblinLands", MapRegionName); //Wild Coast - Goblin Territories
    MapRegionName = "Wild Coast - Orcish Empire";
    SetupKMBArea(18, "OrcLands", MapRegionName);    //Wild Coast - Orcish Empire of the Pomarj
    MapRegionName = "Plains of Greyhawk";
    SetupKMBArea(19, "midpoint", MapRegionName);    //Plains of Greyhawk - The Crossroads Ford
    SetupKMBArea(19, "Plains1SofGH", MapRegionName);    //Plains of Greyhawk - Jewel of the Flanaess
    SetupKMBArea(19, "Plains2SofGH", MapRegionName);    //Plains of Greyhawk
    MapRegionName = "Hommlet and Nulb";
    SetupKMBArea(22, "EE_BrigAmbush", MapRegionName);   //Hommlet - A Treacherous Road South
    SetupKMBArea(22, "EE_Nulb", MapRegionName); //Nulb - The Village of Nulb
    SetupKMBArea(22, "GT_GHRoad", MapRegionName);   //Hommlet - The Old Greyhawk Road
    SetupKMBArea(22, "VoH_Hommlet", MapRegionName); //Hommlet - The Village of Hommlet
    SetupKMBArea(22, "voh_mthousexit", MapRegionName);  //Hommlet - The Old Road to Nulb
    SetupKMBArea(22, "VoH_VerboRoad", MapRegionName);   //Hommlet - The High Road to Nulb & Beyond
    }

// Updates the description of a PC's map book item to reflect the maps he has written to it.
void UpdateMapbookDesc(object oMapBook)
    {
    string sOrigDesc = GetDescription(oMapBook, TRUE, TRUE);
    string sNewDesc;
    string sMapRegionName;
    object oModule = GetModule();
    object oArea;
    int iRegion;
    sNewDesc = sOrigDesc + "\n\n<cþ>Current Maps:";
    for (iRegion=0; iRegion<=32; iRegion++)
        {
        if ( GetMapBookDepictsRegion(oMapBook, iRegion) )
            {
            sMapRegionName = GetLocalString(oModule,MAP_REGION_NAME_PREFIX+IntToString(iRegion));
            if ( sMapRegionName == "" ) // Name was not set somehow, use area name
                sMapRegionName = "Map region name not set for map region "+IntToString(iRegion)+". Report to DM. (_kmb_wog_inc)";
            sNewDesc = sNewDesc + "\n  " + sMapRegionName;
            }
        }
    sNewDesc = sNewDesc + "</c>";
    SetDescription(oMapBook, sNewDesc, TRUE);
    }

// Set up an individual area, including its local map region value, and its region name
// Example: To set up an area with tag GT_GHRoad to be part of
// map region 22 and call that group of maps "Hommlet and Nulb", call
//   SetupKMBArea(22, "GT_GHRoad", "Hommlet and Nulb");
void SetupKMBArea(int MapRegion, string sAreaTag, string sMapRegionName)
    {
    object oModule = GetModule();
    object oArea = GetArea(GetObjectByTag(sAreaTag));
    if ( ! GetIsObjectValid(oArea) )    {
        PrintString("_kmb_wog_inc: Unable to find area corresponding to tag "+sAreaTag);
        return;
        }
    SetLocalInt(oArea, "MapRegion", MapRegion);
    SetLocalString(oModule,MAP_REGION_NAME_PREFIX+IntToString(MapRegion), sMapRegionName);
    }
