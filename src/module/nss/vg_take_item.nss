void main()
{
object oPC = GetPCSpeaker();
string szPlotID = GetLocalString(OBJECT_SELF,"Quest"); // Quest Identifier
int iItemNum = GetLocalInt(OBJECT_SELF,"ItemNum");  // Number of quest item to check for
string sItemNum = IntToString(iItemNum);  // Convert int to string
string sItem = szPlotID+"Item"+sItemNum; // Tag of Quest Item to take
object oItem = GetItemPossessedBy(oPC,sItem);
ActionTakeItem(oItem,oPC);
}
