// action taken when number riddle answer is correct
void main()
{
    // create a key with the right tag on the PC
    object pc = GetPCSpeaker();
    CreateItemOnObject("WPM_GolemKey", pc);
}
