void main()
{
    ExecuteScript("nw_c2_default9", OBJECT_SELF);
    int m = d2();
    string resref = "pir_jackmap"+IntToString(m);
    object map = CreateItemOnObject(resref);
    SetDroppableFlag(map, TRUE);
}
