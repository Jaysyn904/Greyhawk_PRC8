//:://///////////////////////////////////////////////////////////////////////
// Killer Map Books v1.0 Include Library script
//:://///////////////////////////////////////////////////////////////////////
// Must be saved under the name "_kmb_inc"
//
// Defines all the functions used by the Killer Map Books system.
//
// Requires that Axe Murderer's Flagset Library vault package v1.3 or later
// is installed in the module.
//:://///////////////////////////////////////////////////////////////////////

#include "_flagsets_inc"


const string MAP_PAGE_RESREF = "map_page";
const string MAP_PAGE_TAG    = "MapPage";
const string MAP_BOOK_RESREF = "map_book";
const string MAP_BOOK_TAG    = "MapBook";


//:://///////////////////////////////////////////////////////////////////////
// int GetMapRegion( object oAreaOrMapPage)
//    If the specified object is an area, the area's designated region number is returned.
//    If the specified object is a map page item, the region depicted on it is returned.
//    Otherwise it returns 0.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:  object oAreaOrMapPage - the area or map page object to look at.
//
// Returns: the region number of the area or map page as designated by the local variable
//          stored on it, or 0 if either the object is not an area or map page or if
//          there is no region designation variable found on the object. For map page
//          items, the return value will always be in the range 0-32. For areas the
//          return value covers the same range but can also be -1.
//:://///////////////////////////////////////////////////////////////////////
int GetMapRegion( object oAreaOrMapPage);
int GetMapRegion( object oAreaOrMapPage)
{ if( !GetIsObjectValid( oAreaOrMapPage)) return 0;

  int iRegion = GetLocalInt( oAreaOrMapPage, "MapRegion");
  if( (GetObjectType( oAreaOrMapPage) == OBJECT_TYPE_ITEM) && (GetTag( oAreaOrMapPage) == MAP_PAGE_TAG))
  { // Its a map page.
    iRegion = (((iRegion > 0) && (iRegion < 33)) ? iRegion : 0);
  }

  else if( GetArea( oAreaOrMapPage) == oAreaOrMapPage)
  { // Its an area.
    iRegion = (((iRegion > 0) && (iRegion < 33)) ? iRegion : ((iRegion < 0) ? -1 : 0));
  }

  else iRegion = 0; // Its an object that has no region designation variable.

  return iRegion;
}


//:://///////////////////////////////////////////////////////////////////////
// void SetMapRegion( object oAreaOrMapPage, int iRegion)
//    If the specified object is an area, the area's designated region number is changed.
//    If the specified object is a map page item, the region depicted on it is changed.
//    Otherwise nothing happens.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:  object oAreaOrMapPage - the area or map page object to set the region of.
//              int    iRegion        - the region number to set it to. Must be in the
//                                      range of 1 to 32 for map pages or -1 to 32 for
//                                      areas.
//
// Returns: None.
//:://///////////////////////////////////////////////////////////////////////
void SetMapRegion( object oAreaOrMapPage, int iRegion);
void SetMapRegion( object oAreaOrMapPage, int iRegion)
{ if( !GetIsObjectValid( oAreaOrMapPage)) return;

  if( (GetObjectType( oAreaOrMapPage) == OBJECT_TYPE_ITEM) && (GetTag( oAreaOrMapPage) == MAP_PAGE_TAG))
  { // Its a map page.
    if( (iRegion < 1) || (iRegion > 32)) return; // Specified region number out of range.
  }

  else if( GetArea( oAreaOrMapPage) == oAreaOrMapPage)
  { // Its an area.
    iRegion = ((iRegion < 0) ? -1 : iRegion);
    if( (iRegion < -1) || (iRegion > 32)) return; // Specified region number out of range.
  }

  else return; // its an object that uses no region designation variable.

  // Change the region.
  if( iRegion == 0) DeleteLocalInt( oAreaOrMapPage, "MapRegion");
  else              SetLocalInt( oAreaOrMapPage, "MapRegion", iRegion);
}


//:://///////////////////////////////////////////////////////////////////////
// int GetMapBookDepictsRegion( object oBook, int iRegion)
//    Determines if a map book contains a map page depicting the specified region.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:  object oBook   - the book to look thru
//              int    iRegion - the map region (page) to look for.
//
// Returns: TRUE if oBook contains a map page depicting the specified region.
//          Returns FALSE otherwise.
//:://///////////////////////////////////////////////////////////////////////
int GetMapBookDepictsRegion( object oBook, int iRegion);
int GetMapBookDepictsRegion( object oBook, int iRegion)
{ if( !GetIsObjectValid( oBook) || (GetObjectType( oBook) != OBJECT_TYPE_ITEM) || (GetTag( oBook) != MAP_BOOK_TAG) || (iRegion < 1) || (iRegion > 32)) return FALSE;

  return GetLocalFlag( oBook, "MapPages", 1 << (iRegion -1));
}


//:://///////////////////////////////////////////////////////////////////////
// void AddRegionToMapBook( int iRegion, object oBook)
//     Adds a map page depicting the specified region to a map book.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    int    iRegion - the map region to add to the book
//                object oObject - the book to add the map page in.
//
// Returns: None.
//:://///////////////////////////////////////////////////////////////////////
void AddRegionToMapBook( int iRegion, object oBook);
void AddRegionToMapBook( int iRegion, object oBook)
{ if( !GetIsObjectValid( oBook) || (GetObjectType( oBook) != OBJECT_TYPE_ITEM) || (GetTag( oBook) != MAP_BOOK_TAG) || (iRegion < 1) || (iRegion > 32)) return;

  SetLocalFlag( oBook, "MapPages", 1 << (iRegion -1));
}


//:://///////////////////////////////////////////////////////////////////////
// void RemoveRegionFromMapBook( int iRegion, object oBook)
//     Removes the map page depicting the specified region from a map book.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    int    iRegion - the map region to remove from the book
//                object oBook   - the book to remove the map page from.
//
// Returns: None, the map page is destroyed.
//:://///////////////////////////////////////////////////////////////////////
void RemoveRegionFromMapBook( int iRegion, object oBook);
void RemoveRegionFromMapBook( int iRegion, object oBook)
{ if( !GetIsObjectValid( oBook) || (GetObjectType( oBook) != OBJECT_TYPE_ITEM) || (GetTag( oBook) != MAP_BOOK_TAG) || (iRegion < 1) || (iRegion > 32) || !GetMapBookDepictsRegion( oBook, iRegion)) return;

  ClearLocalFlag( oBook, "MapPages", 1 << (iRegion -1));
}


//:://///////////////////////////////////////////////////////////////////////
// int GetPlayerHasMap( object oPC, int iRegion)
//    Determines if a PC is carrying a map page or a book containing a map page
//    that depicts the specified region of the game world.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:  object oPC     - the PC to check for maps.
//              int    iRegion - the map region (page) to look for.
//
// Returns: TRUE if oPC is carrying a map page for the specified region either
//          separately or in a map book. Returns FALSE otherwise.
//:://///////////////////////////////////////////////////////////////////////
int GetPlayerHasMap( object oPC, int iRegion);
int GetPlayerHasMap( object oPC, int iRegion)
{ if( !GetIsPC( oPC) || (iRegion < 1) || (iRegion > 32)) return FALSE;

  object oInv = GetFirstItemInInventory( oPC);
  while( GetIsObjectValid( oInv))
  { if( (GetTag( oInv) == MAP_PAGE_TAG) && (GetMapRegion( oInv) == iRegion)) return TRUE;

    if( (GetTag( oInv) == MAP_BOOK_TAG) && GetMapBookDepictsRegion( oInv, iRegion)) return TRUE;

    oInv = GetNextItemInInventory( oPC);
  }
  return FALSE;
}


//:://///////////////////////////////////////////////////////////////////////
// object CreateMapPageAtLocation( int iRegion, location lCreateAt, string sCustomResref = "")
//     Creates a map page item for the specified region and puts it on the ground
//     at the specified location. If the location is invalid, no map page is created.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    int      iRegion       - the map region to create a map for.
//                location lCreateAt     - the location where the map page will appear.
//                string   sCustomResref - the blueprint resref of the map page item to
//                                         create. If not specified, the default map page
//                                         blueprint (resref "map_page") will be used.
//                                         Default value is "".
//
// Returns: The map page created or OBJECT_INVALID if the map could not be created.
//:://///////////////////////////////////////////////////////////////////////
object CreateMapPageAtLocation( int iRegion, location lCreateAt, string sCustomResref = "");
object CreateMapPageAtLocation( int iRegion, location lCreateAt, string sCustomResref = "")
{ if( (iRegion < 1) || (iRegion > 32) || !GetIsObjectValid( GetAreaFromLocation( lCreateAt))) return OBJECT_INVALID;

  string sResref  = ((sCustomResref == "") ? MAP_PAGE_RESREF : sCustomResref);
  object oMapPage = CreateObject( OBJECT_TYPE_ITEM, sResref, lCreateAt, FALSE, MAP_PAGE_TAG);
  if( GetIsObjectValid( oMapPage)) SetMapRegion( oMapPage, iRegion);
  return oMapPage;
}


//:://///////////////////////////////////////////////////////////////////////
// object CreateMapPageOnObject( int iRegion, object oObject = OBJECT_SELF, string sCustomResref = "")
//     Creates a map page item for the specified region and puts it in oObject's
//     inventory. If oObject is an object type that has no inventory, the map is
//     created on the ground at the location of oObject. If oObject is an area or
//     the module object, no map page is created.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    int    iRegion       - the map region to create a map for.
//                object oObject       - the object to create the map page on.
//                                       Default value is OBJECT_SELF.
//                string sCustomResref - the blueprint resref of the map page item to
//                                       create. If not specified, the default map page
//                                       blueprint (resref "map_page") will be used.
//                                       Default value is "".
//
// Returns: The map page created or OBJECT_INVALID if the map could not be created.
//:://///////////////////////////////////////////////////////////////////////
object CreateMapPageOnObject( int iRegion, object oObject = OBJECT_SELF, string sCustomResref = "");
object CreateMapPageOnObject( int iRegion, object oObject = OBJECT_SELF, string sCustomResref = "")
{ if( (iRegion < 1) || (iRegion > 32) || !GetIsObjectValid( oObject) || (oObject == GetModule()) || (GetArea( oObject) == oObject)) return OBJECT_INVALID;

  string sResref  = ((sCustomResref == "") ? MAP_PAGE_RESREF : sCustomResref);
  object oMapPage = OBJECT_INVALID;
  if( GetHasInventory( oObject)) oMapPage = CreateItemOnObject( sResref, oObject, 1);
  else return CreateMapPageAtLocation( iRegion, GetLocation( oObject), sCustomResref);

  if( GetIsObjectValid( oMapPage)) SetMapRegion( oMapPage, iRegion);
  return oMapPage;
}


//:://///////////////////////////////////////////////////////////////////////
// object CreateMapBookAtLocation( location lCreateAt, string sCustomResref = "")
//     Creates an empty map book item and puts it on the ground at the specified
//     location. If the location is invalid, no map book is created.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    location lCreateAt - the location where the map book will appear.
//                string   sCustomResref - the blueprint resref of the book item to
//                                         create. If not specified, the default map book
//                                         blueprint (resref "map_book") will be used.
//                                         Default value is "".
//
// Returns: The map book created or OBJECT_INVALID if the book could not be created.
//:://///////////////////////////////////////////////////////////////////////
object CreateMapBookAtLocation( location lCreateAt, string sCustomResref = "");
object CreateMapBookAtLocation( location lCreateAt, string sCustomResref = "")
{ if( !GetIsObjectValid( GetAreaFromLocation( lCreateAt))) return OBJECT_INVALID;

  string sResref = ((sCustomResref == "") ? MAP_BOOK_RESREF : sCustomResref);
  return CreateObject( OBJECT_TYPE_ITEM, sResref, lCreateAt, FALSE, MAP_BOOK_TAG);
}


//:://///////////////////////////////////////////////////////////////////////
// object CreateMapBookOnObject( object oObject = OBJECT_SELF, string sCustomResref = "")
//     Creates an empty map book item and puts it in oObject's inventory. If oObject
//     is an object type that has no inventory, the book is created on the ground at
//     the location of oObject. If oObject is an area or the module object, no map
//     book is created.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    object oObject       - the object to create the map page on.
//                                       Default value is OBJECT_SELF.
//                string sCustomResref - the blueprint resref of the book item to
//                                       create. If not specified, the default map book
//                                       blueprint (resref "map_book") will be used.
//                                       Default value is "".
//
// Returns: The map book created or OBJECT_INVALID if the book could not be created.
//:://///////////////////////////////////////////////////////////////////////
object CreateMapBookOnObject( object oObject = OBJECT_SELF, string sCustomResref = "");
object CreateMapBookOnObject( object oObject = OBJECT_SELF, string sCustomResref = "")
{ if( !GetIsObjectValid( oObject) || (oObject == GetModule()) || (GetArea( oObject) == oObject)) return OBJECT_INVALID;

  string sResref = ((sCustomResref == "") ? MAP_BOOK_RESREF : sCustomResref);
  return (GetHasInventory( oObject) ? CreateItemOnObject( sResref, oObject, 1)
                                    : CreateMapBookAtLocation( GetLocation( oObject), sCustomResref));
}


//:://///////////////////////////////////////////////////////////////////////
// void AddMapPageToMapBook( object oPage, object oBook)
//     Adds a the specified map page to the specified map book. If the book already
//     contains a copy of the specified page, nothing happens. Otherwise the page is
//     destroyed and scribed into the book.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    object oPage - the map page to put in the book
//                object oBook - the book to put the map page in.
//
// Returns: None. The page is destroyed, but only if successfully added to the book.
//:://///////////////////////////////////////////////////////////////////////
void AddMapPageToMapBook( object oPage, object oBook);
void AddMapPageToMapBook( object oPage, object oBook)
{ if( !GetIsObjectValid( oPage) || !GetIsObjectValid( oBook) || (GetObjectType( oPage) != OBJECT_TYPE_ITEM) || (GetObjectType( oBook) != OBJECT_TYPE_ITEM) || (GetTag( oPage) != MAP_PAGE_TAG) || (GetTag( oBook) != MAP_BOOK_TAG)) return;

  int iRegion = GetMapRegion( oPage);
  if( GetMapBookDepictsRegion( oBook, iRegion)) return;

  AddRegionToMapBook( iRegion, oBook);
  if( GetMapBookDepictsRegion( oBook, iRegion)) DestroyObject( oPage);
}


//:://///////////////////////////////////////////////////////////////////////
// object RemoveMapPageFromMapBook( int iRegion, object oBook, string sCustomResref = "")
//     Tears the page from the specified map book that depicts the specified region of
//     the game world and returns it as a map page item. If the book does not contain
//     a page depicting the specified region, it returns OBJECT_INVALID.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    int    iRegion       - the map region to remove from the book
//                object oBook         - the book to put the map page in.
//                string sCustomResref - the blueprint resref of the map page item to
//                                       create. If not specified, the default map page
//                                       blueprint (resref "map_page") will be used.
//                                       Default value is "".
//
// Returns: The map page taken from the book if it was found there. OBJECT_INVALID
//          otherwise. The page is created in the inventory of the object that is the
//          current possessor of the book. If no object currently possesses the book
//          the page is created on the ground at the location of the book.
//:://///////////////////////////////////////////////////////////////////////
object RemoveMapPageFromMapBook( int iRegion, object oBook, string sCustomResref = "");
object RemoveMapPageFromMapBook( int iRegion, object oBook, string sCustomResref = "")
{ if( (iRegion < 1) || (iRegion > 32) || !GetIsObjectValid( oBook) || (GetObjectType( oBook) != OBJECT_TYPE_ITEM) || (GetTag( oBook) != MAP_BOOK_TAG)) return OBJECT_INVALID;

  if( !GetMapBookDepictsRegion( oBook, iRegion)) return OBJECT_INVALID;

  object oPage = (GetIsObjectValid( GetItemPossessor( oBook)) ? CreateMapPageOnObject( iRegion, GetItemPossessor( oBook), sCustomResref)
                                                              : CreateMapPageAtLocation( iRegion, GetLocation( oBook), sCustomResref));
  if( GetIsObjectValid( oPage)) RemoveRegionFromMapBook( iRegion, oBook);
  return oPage;
}


//:://///////////////////////////////////////////////////////////////////////
// void MergeMapBooks( object oTargetBook, object oSourceBook, int bMove = FALSE)
//     Adds all map pages from the source map book into the target map book. The pages
//     can be copied or moved. When copied the source book will not change. When moved
//     the pages in the source book that are not already in the target book will be
//     removed from the source book when they are put into the target book.
//:://///////////////////////////////////////////////////////////////////////
// Parameters:    object oTargetBook - the book to put the map pages in.
//                object oSourceBook - the book to take the map pages from.
//                int    bMove       - if TRUE (move) pages found in the source book
//                                     that are not found in the target book are removed
//                                     from the source book then added to the target book.
//                                     if FALSE (copy) pages found in the source book
//                                     that are not found in the target book are copied
//                                     and scribed into the target book.
//                                     Default value = FALSE (copy)
//
// Returns: None.
//:://///////////////////////////////////////////////////////////////////////
void MergeMapBooks( object oTargetBook, object oSourceBook, int bMove = FALSE);
void MergeMapBooks( object oTargetBook, object oSourceBook, int bMove = FALSE)
{ if( !GetIsObjectValid( oTargetBook) || (GetObjectType( oTargetBook) != OBJECT_TYPE_ITEM) || (GetTag( oTargetBook) != MAP_BOOK_TAG) ||
      !GetIsObjectValid( oSourceBook) || (GetObjectType( oSourceBook) != OBJECT_TYPE_ITEM) || (GetTag( oSourceBook) != MAP_BOOK_TAG) ||
      (oTargetBook == oSourceBook)) return;

  int iRegion = 33;
  while( --iRegion > 0)
    if( GetMapBookDepictsRegion( oSourceBook, iRegion) && !GetMapBookDepictsRegion( oTargetBook, iRegion))
    { AddRegionToMapBook( iRegion, oTargetBook);
      if( bMove) RemoveRegionFromMapBook( iRegion, oSourceBook);
    }
}
//void main(){}
