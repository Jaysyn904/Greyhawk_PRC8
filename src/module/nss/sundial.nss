void main()
{
int nHour = GetTimeHour();
int nMonth = GetCalendarMonth();
int nDay = GetCalendarDay();
int nYear = GetCalendarYear();
string sMonth;

    switch (nMonth) {
      case 1:
           sMonth = "Fireseek";
           break;
      case 2:
           sMonth = "Readying";
           break;
      case 3:
           sMonth = "Coldeven";
           break;
      case 4:
           sMonth = "Planting";
           break;
      case 5:
           sMonth = "Flocktime";
           break;
      case 6:
           sMonth = "Wealsun";
           break;
      case 7:
           sMonth = "Reaping";
           break;
      case 8:
           sMonth = "Goodmonth";
           break;
      case 9:
           sMonth = "Harvester";
           break;
      case 10:
           sMonth = "Patchwall";
           break;
      case 11:
           sMonth = "Ready'reat";
           break;
      case 12:
           sMonth = "Sunsebb";
           break;
      default:
           break;
    }

    SpeakString("The date is: " + sMonth + " " + (IntToString(nDay)) +
                ", " + (IntToString(nYear)) + " CY.");
}
