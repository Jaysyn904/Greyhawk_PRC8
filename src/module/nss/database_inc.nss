// Database System Include Script.
//::////////////////////////////////////
// _database_inc
//::////////////////////////////////////
#include "aps_include"

// Database System Constants
//::////////////////////////////////////
const int DATABASE_TYPE_NONE    = 0;
const int DATABASE_TYPE_BIOWARE = 1;
const int DATABASE_TYPE_SQL     = 2;
const int DATABASE_TYPE_DEFAULT = DATABASE_TYPE_BIOWARE;

// Internal Function Definitions.
//::////////////////////////////////////

// Initializes the database system and sets it to use the specified database type.
// This function should not be called directly. The SetDatabaseType function should be used instead.
int InitDB( int iDatabaseType)
{ if( GetLocalInt( GetModule(), "DATABASETYPE") == iDatabaseType) return TRUE;
  switch( iDatabaseType)
  { case DATABASE_TYPE_BIOWARE:
      SetLocalInt( GetModule(), "DATABASETYPE", DATABASE_TYPE_BIOWARE);
      return TRUE;
    case DATABASE_TYPE_SQL:
      SQLInit();
      if( SQLTableExists( "TableList"))
      { SetLocalInt( GetModule(), "DATABASETYPE", DATABASE_TYPE_SQL);
        return TRUE;
      }
      break;
  }
  DeleteLocalInt( GetModule(), "DATABASETYPE");
  return (iDatabaseType == DATABASE_TYPE_NONE);
}

// Global Data Definitions
//::////////////////////////////////////

// Initializes the database system if necessary and sets the database type in use variable.
int DATABASE_TYPE = (((GetLocalInt( GetModule(), "DATABASETYPE") == DATABASE_TYPE_NONE) && (DATABASE_TYPE_DEFAULT != DATABASE_TYPE_NONE))? (InitDB( DATABASE_TYPE_DEFAULT) ? DATABASE_TYPE_DEFAULT : DATABASE_TYPE_NONE) : GetLocalInt( GetModule(), "DATABASETYPE"));

// Public Function Definitions.
//::////////////////////////////////////

//::////////////////////////////////////
// int SetDatabaseType( int iDatabaseType)
//         Reinitializes the database system to use a different database type.
//::////////////////////////////////////
// Parameters: int iDatabaseType - the database type to employ for database operations.
//                                 Valid values are:
//                                   DATABASE_TYPE_NONE    - do not use a database, ignore all database requests.
//                                   DATABASE_TYPE_BIOWARE - employ the Bioware campaign database system.
//                                   DATABASE_TYPE_SQL     - employ the NWNX2 ODBC SQL database system.
//                                   DATABASE_TYPE_DEFAULT - employ the default database system defined for this module.
//
// Returns: TRUE if the database system was successfully initialized or FALSE otherwise. If
//          the system could not be initialized the system will be set to use no database
//          and will ignore all database requests even if it was using one when the function
//          was called.
//::////////////////////////////////////
int SetDatabaseType( int iDatabaseType);
int SetDatabaseType( int iDatabaseType)
{ DATABASE_TYPE = (InitDB( iDatabaseType) ? iDatabaseType : DATABASE_TYPE_NONE);
  return (DATABASE_TYPE == iDatabaseType);
}

//::////////////////////////////////////
// int GetDatabaseType()
//         Returns the database type currently in use by the database system.
//::////////////////////////////////////
// Parameters: None.
//
// Returns: The type of database currently in use by the database system. The value will be
//          equal to one of the following possible values:
//            DATABASE_TYPE_NONE    - no database currently in use. All database requests currently being ignored.
//            DATABASE_TYPE_BIOWARE - the Bioware campaign database system is currently being employed.
//            DATABASE_TYPE_SQL     - the NWNX2 ODBC SQL database system is currently being employed.
//          The value can also be tested against the constant DATABASE_TYPE_DEFAULT to determine
//          if the database type currently employed is the default database system defined for
//          this module.
//::////////////////////////////////////
int GetDatabaseType();
int GetDatabaseType()
{ return DATABASE_TYPE;
}

//::////////////////////////////////////
// void SetDBInt( string sCampaign, string sVarname, int iValue, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the variable name to use when storing the integer.
//             int    iValue    - the value to be stored.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void SetDBInt( string sCampaign, string sVarname, int iValue, object oObject = OBJECT_INVALID);
void SetDBInt( string sCampaign, string sVarname, int iValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: SetCampaignInt( sCampaign, GetStringLeft( sVarname, 32), iValue, oObject);
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentInt( oObject, sVarname, iValue, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBFlag( string sCampaign, string sVarname, int iFlag, int bOn = TRUE, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the variable name to use when storing the integer.
//             int    iFlag     - the value to be stored.
//             int    bOn         - the value to set the flag to, TRUE = set, FALSE = clear.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void SetDBFlag( string sCampaign, string sVarname, int iFlag, int bOn = TRUE, object oObject = OBJECT_INVALID);
void SetDBFlag( string sCampaign, string sVarname, int iFlag, int bOn = TRUE, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  SetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", SetFlag( iSet, iFlag, bOn), oObject);
                                }
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentFlag( oObject, sVarname, iFlag, bOn, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void ClearDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the flagset variable name to use when storing the flag.
//             int    iFlag     - the flag(s) to be cleared.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void ClearDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID);
void ClearDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  SetDBFlag( sCampaign, sVarname, iFlag, FALSE, oObject);
}

//::////////////////////////////////////
// void SetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, int bOn = TRUE, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the variable name to use when storing the integer.
//             int    iFlag     - the value to be stored.
//             int    iGroup    - the group to set or clear the flags in.
//             int    bOn       - the value to set the flag to, TRUE = set, FALSE = clear.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void SetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, int bOn = TRUE, object oObject = OBJECT_INVALID);
void SetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, int bOn = TRUE, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  SetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", SetGroupFlag( iSet, iFlag, iGroup, bOn), oObject);
                                }
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentGroupFlag( oObject, sVarname, iFlag, iGroup, bOn, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void ClearDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the variable name to use when storing the integer.
//             int    iFlag     - the value to be stored.
//             int    iGroup    - the group to set or clear the flags in.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void ClearDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID);
void ClearDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  SetDBGroupFlag( sCampaign, sVarname, iFlag, iGroup, FALSE, oObject);
}

//::////////////////////////////////////
// void SetDBGroupFlagValue( string sCampaign, string sVarname, int iValue, int iGroup, object oObject = OBJECT_INVALID)
//         Stores an integer variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the integer into.
//             string sVarname  - the variable name to use when storing the integer.
//             int    iValue    - the value to set.
//             int    iGroup    - the group to set or clear the flags in.
//             object oObject   - the object to associate with the stored integer.
//
// Returns: None.
//::////////////////////////////////////
void SetDBGroupFlagValue( string sCampaign, string sVarname, int iValue, int iGroup, object oObject = OBJECT_INVALID);
void SetDBGroupFlagValue( string sCampaign, string sVarname, int iValue, int iGroup, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  SetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", SetGroupFlagValue( iSet, iValue, iGroup), oObject);
                                }
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentGroupFlagValue( oObject, sVarname, iValue, iGroup, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBFloat( string sCampaign, string sVarname, float fValue, object oObject = OBJECT_INVALID)
//         Stores a floating point variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the floating point number into.
//             string sVarname  - the variable name to use when storing the floating point number.
//             float  fValue    - the value to be stored.
//             object oObject   - the object to associate with the stored floating point number.
//
// Returns: None.
//::////////////////////////////////////
void SetDBFloat( string sCampaign, string sVarname, float fValue, object oObject = OBJECT_INVALID);
void SetDBFloat( string sCampaign, string sVarname, float fValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: SetCampaignFloat( sCampaign, GetStringLeft( sVarname, 32), fValue, oObject);
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentFloat( oObject, sVarname, fValue, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBString( string sCampaign, string sVarname, string sValue, object oObject = OBJECT_INVALID)
//         Stores a string variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the string into.
//             string sVarname  - the variable name to use when storing the string.
//             string sValue    - the string to be stored.
//             object oObject   - the object to associate with the stored string.
//
// Returns: None.
//::////////////////////////////////////
void SetDBString( string sCampaign, string sVarname, string sValue, object oObject = OBJECT_INVALID);
void SetDBString( string sCampaign, string sVarname, string sValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: SetCampaignString( sCampaign, GetStringLeft( sVarname, 32), sValue, oObject);
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentString( oObject, sVarname, sValue, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBLocation( string sCampaign, string sVarname, location lValue, object oObject = OBJECT_INVALID)
//         Stores a location variable in the database
//::////////////////////////////////////
// Parameters: string   sCampaign - the database table to store the location into.
//             string   sVarname  - the variable name to use when storing the location.
//             location lValue    - the location to be stored.
//             object   oObject   - the object to associate with the stored location.
//
// Returns: None.
//::////////////////////////////////////
void SetDBLocation( string sCampaign, string sVarname, location lValue, object oObject = OBJECT_INVALID);
void SetDBLocation( string sCampaign, string sVarname, location lValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "") || !GetIsObjectValid( GetAreaFromLocation( lValue))) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: SetCampaignString( sCampaign, "A" +GetStringLeft( sVarname, 31), GetTag( GetAreaFromLocation( lValue)), oObject);
                                SetCampaignVector( sCampaign, "V" +GetStringLeft( sVarname, 31), GetPositionFromLocation( lValue), oObject);
                                SetCampaignFloat(  sCampaign, "F" +GetStringLeft( sVarname, 31), GetFacingFromLocation( lValue), oObject);
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentLocation( oObject, sVarname, lValue, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBVector( string sCampaign, string sVarname, vector vValue, object oObject = OBJECT_INVALID)
//         Stores a vector variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the vector into.
//             string sVarname  - the variable name to use when storing the vector.
//             vector vValue    - the vector to be stored.
//             object oObject   - the object to associate with the stored vector.
//
// Returns: None.
//::////////////////////////////////////
void SetDBVector( string sCampaign, string sVarname, vector vValue, object oObject = OBJECT_INVALID);
void SetDBVector( string sCampaign, string sVarname, vector vValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: SetCampaignVector( sCampaign, GetStringLeft( sVarname, 32), vValue, oObject);
                                break;
    case DATABASE_TYPE_SQL:     SetPersistentVector( oObject, sVarname, vValue, 0, sCampaign);
                                break;
  }
}

//::////////////////////////////////////
// void SetDBObject( string sCampaign, string sVarname, object oValue, object oObject = OBJECT_INVALID)
//         Stores an object variable in the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to store the object into.
//             string sVarname  - the variable name to use when storing the object.
//             object oValue    - the object to be stored.
//             object oObject   - the object to associate with the stored object.
//
// Returns: None.
//::////////////////////////////////////
void SetDBObject( string sCampaign, string sVarname, object oValue, object oObject = OBJECT_INVALID);
void SetDBObject( string sCampaign, string sVarname, object oValue, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "") || !GetIsObjectValid( oValue)) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: StoreCampaignObject( sCampaign, GetStringLeft( sVarname, 32), oValue, oObject);
                                break;
    case DATABASE_TYPE_SQL:     StoreCampaignObject( sCampaign, GetStringLeft( sVarname, 32), oValue, oObject);
                                break;
  }
}

//::////////////////////////////////////
// int GetDBInt( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
//         Retrieves an integer variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the integer from.
//             string sVarname  - the variable name of the integer to be retried.
//             object oObject   - the object associated with the retrieved integer.
//
// Returns: The value of the integer variable from the database or 0 if no such variable exists in the database.
//::////////////////////////////////////
int GetDBInt( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
int GetDBInt( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return 0;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: return GetCampaignInt( sCampaign, GetStringLeft( sVarname, 32), oObject);
    case DATABASE_TYPE_SQL:     return GetPersistentInt( oObject, sVarname, sCampaign);
  }
  return 0;
}

//::////////////////////////////////////
// int GetDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
//         Retrieves a flag variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the flag from.
//             string sVarname  - the variable name of the flagset to retrive the flag from.
//             int    iFlag     - the flag(s) to be retrieved.
//             object oObject   - the object associated with the retrieved integer.
//
// Returns: The value of the integer variable from the database or 0 if no such variable exists in the database.
//::////////////////////////////////////
int GetDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID);
int GetDBFlag( string sCampaign, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return 0;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  return GetFlag( iSet, iFlag);
                                }
    case DATABASE_TYPE_SQL:     return GetPersistentFlag( oObject, sVarname, iFlag, sCampaign);
  }
  return 0;
}

//::////////////////////////////////////
// int GetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
//         Retrieves a flag variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the flag from.
//             string sVarname  - the variable name of the flagset to retrive the flag from.
//             int    iFlag     - the flag(s) to be retrieved.
//             int    iGroup    - the group to get the flags from.
//             object oObject   - the object associated with the retrieved integer.
//
// Returns: The value of the integer variable from the database or 0 if no such variable exists in the database.
//::////////////////////////////////////
int GetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID);
int GetDBGroupFlag( string sCampaign, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return 0;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  return GetGroupFlag( iSet, iFlag, iGroup);
                                }
    case DATABASE_TYPE_SQL:     return GetPersistentGroupFlag( oObject, sVarname, iFlag, iGroup, sCampaign);
  }
  return 0;
}

//::////////////////////////////////////
// int GetDBGroupFlagValue( string sCampaign, string sVarname, int iGroup, object oObject = OBJECT_INVALID)
//         Retrieves a flag variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the flag from.
//             string sVarname  - the variable name of the flagset to retrive the flag from.
//             int    iGroup    - the group to get the value from.
//             object oObject   - the object associated with the retrieved integer.
//
// Returns: The value of the integer variable from the database or 0 if no such variable exists in the database.
//::////////////////////////////////////
int GetDBGroupFlagValue( string sCampaign, string sVarname, int iGroup, object oObject = OBJECT_INVALID);
int GetDBGroupFlagValue( string sCampaign, string sVarname, int iGroup, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return 0;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { int iSet = GetCampaignInt( sCampaign, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                  return GetGroupFlagValue( iSet, iGroup);
                                }
    case DATABASE_TYPE_SQL:     return GetPersistentGroupFlagValue( oObject, sVarname, iGroup, sCampaign);
  }
  return 0;
}

//::////////////////////////////////////
// float GetDBFloat( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
//         Retrieves a floating point variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the floating point number from.
//             string sVarname  - the variable name of the floating point number to be retried.
//             object oObject   - the object associated with the retrieved floating point number.
//
// Returns: The value of the floating point variable from the database or 0.0f if no such variable exists in the database.
//::////////////////////////////////////
float GetDBFloat( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
float GetDBFloat( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return 0.0f;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: return GetCampaignFloat( sCampaign, GetStringLeft( sVarname, 32), oObject);
    case DATABASE_TYPE_SQL:     return GetPersistentFloat( oObject, sVarname, sCampaign);
  }
  return 0.0f;
}

//::////////////////////////////////////
// string GetDBString( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
//         Retrieves a string variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the string from.
//             string sVarname  - the variable name of the string to be retried.
//             object oObject   - the object associated with the retrieved string.
//
// Returns: The value of the string variable from the database or "" if no such variable exists in the database.
//::////////////////////////////////////
string GetDBString( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
string GetDBString( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return "";
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: return GetCampaignString( sCampaign, GetStringLeft( sVarname, 32), oObject);
    case DATABASE_TYPE_SQL:     return GetPersistentString( oObject, sVarname, sCampaign);
  }
  return "";
}

//::////////////////////////////////////
// location GetDBLocation( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
//         Retrieves a location variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the location from.
//             string sVarname  - the variable name of the location to be retried.
//             object oObject   - the object associated with the retrieved lcoation.
//
// Returns: The value of the location variable from the database or and invalid location if no such variable exists in the database.
//::////////////////////////////////////
location GetDBLocation( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
location GetDBLocation( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return GetLocation( OBJECT_INVALID);
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: { object oArea   = GetObjectByTag( GetCampaignString( sCampaign, "A" +GetStringLeft( sVarname, 31), oObject));
                                  vector vPos    = GetCampaignVector( sCampaign, "V" +GetStringLeft( sVarname, 31), oObject);
                                  float  fFacing = GetCampaignFloat(  sCampaign, "F" +GetStringLeft( sVarname, 31), oObject);
                                  return Location( oArea, vPos, fFacing);
                                }
                                break;
    case DATABASE_TYPE_SQL:     return GetPersistentLocation( oObject, sVarname, sCampaign);
  }
  return GetLocation( OBJECT_INVALID);
}

//::////////////////////////////////////
// vector GetDBVector( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
//         Retrieves a vector variable from the database
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to retrieve the vector from.
//             string sVarname  - the variable name of the vector to be retried.
//             object oObject   - the object associated with the retrieved vector.
//
// Returns: The value of the vector variable from the database or (0.0f, 0.0f, 0.0f) if no such variable exists in the database.
//::////////////////////////////////////
vector GetDBVector( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
vector GetDBVector( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return Vector( 0.0f, 0.0f, 0.0f);
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: return GetCampaignVector( sCampaign, GetStringLeft( sVarname, 32), oObject);
    case DATABASE_TYPE_SQL:     return GetPersistentVector( oObject, sVarname, sCampaign);
  }
  return Vector( 0.0f, 0.0f, 0.0f);
}

//::////////////////////////////////////
// object GetDBObject( string sCampaign, string sVarname, location lCreateAt, object oOwner = OBJECT_INVALID, object oObject = OBJECT_INVALID)
//         Retrieves an object variable from the database
//::////////////////////////////////////
// Parameters: string   sCampaign - the database table to retrieve the object from.
//             string   sVarname  - the variable name of the object to be retried.
//             location lCreateAt - the location to create the object at.
//             object   oOwner    - specifies the object whose inventory the retrieved object
//                                  will be created on if possible. (Default: OBJECT_INVALID)
//             object   oObject   - the object associated with the retrieved object.
//
// Returns: The value of the object variable from the database or OBJECT_INVALID if no such variable exists in the database.
//::////////////////////////////////////
object GetDBObject( string sCampaign, string sVarname, location lCreateAt, object oOwner = OBJECT_INVALID, object oObject = OBJECT_INVALID);
object GetDBObject( string sCampaign, string sVarname, location lCreateAt, object oOwner = OBJECT_INVALID, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return OBJECT_INVALID;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_BIOWARE: return RetrieveCampaignObject( sCampaign, GetStringLeft( sVarname, 32), lCreateAt, oOwner, oObject);
    case DATABASE_TYPE_SQL:     return RetrieveCampaignObject( sCampaign, GetStringLeft( sVarname, 32), lCreateAt, oOwner, oObject);
  }
  return OBJECT_INVALID;
}

//::////////////////////////////////////
// void DeleteDBVariable( string sCampaign, string sVariable, object oObject = OBJECT_INVALID)
//         Removes a variable from the database.
//::////////////////////////////////////
// Parameters: string sCampaign - the database table to remove the variable from.
//             string sVarname  - the variable name to be removed.
//             object oObject   - the object associated with the variable.
//
// Returns: None.
//::////////////////////////////////////
void DeleteDBVariable( string sCampaign, string sVarname, object oObject = OBJECT_INVALID);
void DeleteDBVariable( string sCampaign, string sVarname, object oObject = OBJECT_INVALID)
{ if( (sCampaign == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_SQL:     DeletePersistentVariable( oObject, sVarname, sCampaign);
    case DATABASE_TYPE_BIOWARE: DeleteCampaignVariable( sCampaign, GetStringLeft( sVarname, 32), oObject);
                                break;
  }
}

//::////////////////////////////////////
// void DeleteDBFlag( string sTable, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
//         Removes a variable from the database.
//::////////////////////////////////////
// Parameters: string sTable   - the database table to remove the variable from.
//             string sVarname - the variable name to be removed.
//             int    iFlag    - the flag(s) to be deleted.
//             object oObject  - the object associated with the variable.
//
// Returns: None.
//::////////////////////////////////////
void DeleteDBFlag( string sTable, string sVarname, int iFlag, object oObject = OBJECT_INVALID);
void DeleteDBFlag( string sTable, string sVarname, int iFlag, object oObject = OBJECT_INVALID)
{ if( (sTable == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_SQL:     DeletePersistentFlag( oObject, sVarname, iFlag, sTable);
                                break;
    case DATABASE_TYPE_BIOWARE: { ClearDBFlag( sTable, sVarname, iFlag, oObject);
                                  if( !GetPersistentInt( oObject, GetStringLeft( sVarname, 26) +"_FLAGS", sTable)) DeleteCampaignVariable( sTable, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                }
                                break;
  }
}

//::////////////////////////////////////
// void DeleteDBGroupFlag( string sTable, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
//         Removes a variable from the database.
//::////////////////////////////////////
// Parameters: string sTable   - the database table to remove the variable from.
//             string sVarname - the variable name to be removed.
//             int    iFlag    - the flag(s) to be deleted.
//             object oObject  - the object associated with the variable.
//
// Returns: None.
//::////////////////////////////////////
void DeleteDBGroupFlag( string sTable, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID);
void DeleteDBGroupFlag( string sTable, string sVarname, int iFlag, int iGroup, object oObject = OBJECT_INVALID)
{ if( (sTable == "") || (sVarname == "")) return;
  switch( DATABASE_TYPE)
  { case DATABASE_TYPE_SQL:     DeletePersistentGroupFlag( oObject, sVarname, iFlag, iGroup, sTable);
                                break;
    case DATABASE_TYPE_BIOWARE: { ClearDBGroupFlag( sTable, sVarname, iFlag, iGroup, oObject);
                                  if( !GetPersistentInt( oObject, GetStringLeft( sVarname, 26) +"_FLAGS", sTable)) DeleteCampaignVariable( sTable, GetStringLeft( sVarname, 26) +"_FLAGS", oObject);
                                }
                                break;
  }
}

