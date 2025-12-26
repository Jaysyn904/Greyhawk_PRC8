/*
 * inc_colored_text.nss
 * 
 * Access to the color tokens provided by The Krit.
 */

string ColorArray = "	 !##$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]]^_`abcdefghijklmnopqrstuvwxyz{|}~€‚ƒ„…†‡ˆ‰Š‹Œ‘’“”•–—˜™š›œŸ ¡¢£¤¥¦§¨©ª«¬­®¯°±²³´µ¶·¸¹º»¼½¾¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏĞÑÒÓÔÕÖ×ØÙÚÛÜİŞßàáâãäåæçèéêëìíîïğñòóôõö÷øùúûüışş";

// Supplies a string that changes the text to the given RGB values.
// Valid parameter values are 0-255.
string ColorToken(int nRed, int nGreen, int nBlue);

// Supplies a string that ends an earlier color change.
string EndColorToken();

// Supplies a string that changes the text to blue.
// (The color of skill check messages.)
string BlueColorToken();

// Supplies a string that changes the text to gray.
// (The color of server messages.)
string GrayColorToken();

// Supplies a string that changes the text to light blue.
// (The color of saving throw messages.)
string LightBlueColorToken();

// Supplies a string that changes the text to orange.
// (The color of combat messages.)
string OrangeColorToken();

// Supplies a string that changes the text to purple.
// (The color of many game messages.)
string PurpleColorToken();

// Supplies a string that changes the text to yellow.
// (The color of messages sent from scripts.)
string YellowColorToken();

// Supplies a string that changes the text to the color often
// used for a PC's name. (Slightly lighter than light blue.)
string PCColorToken();

// Supplies a string that changes the text to the color often
// used for an NPC's name. (A different shade of purple.)
string NPCColorToken();

/* ------------------------------------ */

// Supplies a string that changes the text to the given RGB values.
// Valid parameter values are 0-255.
string ColorToken(int nRed, int nGreen, int nBlue)
{
    return "<c" + GetSubString(ColorArray, nRed, 1) +
            GetSubString(ColorArray, nGreen, 1) +
            GetSubString(ColorArray, nBlue, 1) + ">";
}

// Supplies a string that ends an earlier color change.
string EndColorToken()
{
 return "</c>";
}

// Supplies a string that changes the text to blue.
// (The color of skill check messages.)
string BlueColorToken()
{
    return "<c" + GetSubString(ColorArray, 0, 1) +
            GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}

// Supplies a string that changes the text to gray.
// (The color of server messages.)
string GrayColorToken()
{
    return "<c" + GetSubString(ColorArray, 176, 1) +
            GetSubString(ColorArray, 176, 1) +
            GetSubString(ColorArray, 176, 1) + ">";
}

// Supplies a string that changes the text to light blue.
// (The color of saving throw messages.)
string LightBlueColorToken()
{
    return "<c" + GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 204, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}

// Supplies a string that changes the text to orange.
// (The color of combat messages.)
string OrangeColorToken()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 102, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}

// Supplies a string that changes the text to purple.
// (The color of many game messages.)
string PurpleColorToken()
{
    return "<c" + GetSubString(ColorArray, 204, 1) +
            GetSubString(ColorArray, 119, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}

// Supplies a string that changes the text to yellow.
// (The color of messages sent from scripts.)
string YellowColorToken()
{
    return "<c" + GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 0, 1) + ">";
}

// Supplies a string that changes the text to the color often
// used for a PC's name. (Slightly lighter than light blue.)
string PCColorToken()
{
    return "<c" + GetSubString(ColorArray, 153, 1) +
            GetSubString(ColorArray, 255, 1) +
            GetSubString(ColorArray, 255, 1) + ">";
}

// Supplies a string that changes the text to the color often
// used for an NPC's name. (A different shade of purple.)
string NPCColorToken()
{
    return "<c" + GetSubString(ColorArray, 204, 1) +
            GetSubString(ColorArray, 153, 1) +
            GetSubString(ColorArray, 204, 1) + ">";
}

