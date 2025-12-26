/* User-defined event script to reset a secret item after a delay of
 * 20 seconds.
 */

#include "x0_i0_secret"

void main()
{
    if (GetUserDefinedEventNumber() == EVENT_SECRET_REVEALED) {
        DelayCommand(120.0, ResetSecretItem());
    }
}
