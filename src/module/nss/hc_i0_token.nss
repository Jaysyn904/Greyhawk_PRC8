// Renamed to hc_i0_token for HCM
// Archaegeo 2002

//::///////////////////////////////////////////////
//:: String Tokenizer
//:: tokenizer_inc
//:: Copyright (c) 2001 Bioware Corp.
//:://////////////////////////////////////////////
/*

   www.versuchungdermacht.de (german language)

*/
//:://////////////////////////////////////////////
//:: Created By:   Knat
//:: Created On:   July 02
//:: Last Change:  16.9.02
//:://////////////////////////////////////////////

object oCache = GetModule();

// Add Token to a String
string AddTokenToString(string sToken, string sTargetString, string Delimiter = "|");
// Delete Token from a String
string DeleteTokenFromString(string sToken, string sTargetString, string sDelimiter = "|");
// Get specific Token from String
string GetTokenFromString(int nTokenNumber,string sTargetString, string sDelimiter = "|");
// Get number of Tokens from String
int GetTokenCount(string sTargetString,string sDelimiter = "|");
// Get Token position from String
int GetTokenPosition(string sToken, string sTargetString, string sDelimiter ="|");
// Checks if Token is present
int GetIsTokenInString(string sToken, string sTargetString, string sDelimiter ="|");


string AddTokenToString(string sToken, string sTargetString, string sDelimiter = "|")
{
  if(sTargetString != "")
    return sTargetString += sDelimiter + sToken;
  else
    return sToken;
}

string DeleteTokenFromString(string sToken, string sTargetString, string sDelimiter = "|")
{
  string s;
  int nTokenPos = FindSubString(sDelimiter+sTargetString+sDelimiter,sDelimiter+sToken+sDelimiter);
  if(nTokenPos >= 0) // Token Found
  {
    s = GetStringLeft(sTargetString, nTokenPos-1) + GetStringRight(sTargetString, GetStringLength(sTargetString) - (nTokenPos + GetStringLength(sToken)));
    if(GetStringLeft(s,1) == sDelimiter) s = GetStringRight(s,GetStringLength(s)-1); // cut additional Delimiter if first token got deleted
    return s;
  }
  else
    return sTargetString; // Token not found
}

void BuildCache(string sTargetString, string sDelimiter = "|")
{
  string s = sTargetString;
  if(s == "") return;

  int c = 0;
  int pos = 0;
  string sToken;

  while(pos != -1)
  {
    c++;
    pos = FindSubString(s,sDelimiter);
    if(pos == -1)
    {
      SetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString+s+"#", c);
      SetLocalString(oCache,"CACHE#"+sDelimiter+sTargetString+IntToString(c)+"#",s);
      SetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString,c);
      return; // no more delimiters ? return
    }
    sToken = GetStringLeft(s,pos);
    SetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString+sToken+"#", c);
    SetLocalString(oCache,"CACHE#"+sDelimiter+sTargetString+IntToString(c)+"#",sToken);
    s = GetStringRight(s,GetStringLength(s)-(pos+1)); // cut off leading token+delimiter
  }
}

string GetTokenFromString(int nTokenNumber,string sTargetString, string sDelimiter = "|")
{

  // Tokenstring not cached ?
  if(GetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString) == 0) BuildCache(sTargetString, sDelimiter);
  return GetLocalString(oCache,"CACHE#"+sDelimiter+sTargetString+IntToString(nTokenNumber)+"#");
}

int GetTokenCount(string sTargetString,string sDelimiter = "|")
{
  // Tokenstring not cached ?
  if(GetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString) == 0) BuildCache(sTargetString, sDelimiter);
  return GetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString);
}

int GetTokenPosition(string sToken, string sTargetString, string sDelimiter ="|")
{

  // Tokenstring not cached ?
  if(GetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString) == 0) BuildCache(sTargetString, sDelimiter);
  return GetLocalInt(oCache,"CACHE#"+sDelimiter+sTargetString+sToken+"#");
}

int GetIsTokenInString(string sToken, string sTargetString, string sDelimiter ="|")
{
  if(FindSubString(sDelimiter+sTargetString+sDelimiter,sDelimiter+sToken+sDelimiter) >=0)
    return TRUE;
  else
    return FALSE;
}


