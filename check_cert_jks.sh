#!/bin/bash
# Script name   : check_cert_jks.sh
# Description   : Skript um das Ablaufdatum eines Zertifikats im Java-Keystore zu monitoren.
# Args          : Keystore-Datei inkl. Pfad, Keystore-Passwort, Warning in Tagen, Critical in Tagen
# Author        : Torsten Bunde
# Email         : github@torstenbunde.de
# Date          : 20260702
# Version       : 1.0
# Usage         : bash check_cert_jks.sh '<KEYSTORE>' '<PASSWORD>' '<WARNING>' '<CRITIACL>'

# Variablendeklaration
KEYSTORE="$1";
PASSWORD="$2";
WARN_DAYS="$3";
CRIT_DAYS="$4";
DATE="/usr/bin/date";
KEYTOOL="/usr/bin/keytool";

# Ablaufdatum des ersten Zertifikats auslesen (vereinfachtes Beispiel)
EXPIRY_DATE=$($KEYTOOL -list -v -keystore "$KEYSTORE" -storepass "$PASSWORD" 2>/dev/null | grep "Valid from" | head -n 1 | sed -e 's/.*until: //')

if [ -z "$EXPIRY_DATE" ]; then
  echo "UNKNOWN - Zertifikat konnte nicht ausgelesen werden.";
  exit 3;
fi

# In Epochensekunden umrechnen
EXPIRY_EPOCH="$($DATE -d "$EXPIRY_DATE" +%s)";
NOW_EPOCH="$($DATE +%s)";
REMAINING_DAYS="$(( (EXPIRY_EPOCH - NOW_EPOCH) / 86400 ))";

if [ "$REMAINING_DAYS" -le "$CRIT_DAYS" ]; then
  echo "CRITICAL - Keystore Zertifikat läuft in $REMAINING_DAYS Tagen ab! (Ablaufdatum: $EXPIRY_DATE)";
  exit 2;
elif [ "$REMAINING_DAYS" -le "$WARN_DAYS" ]; then
  echo "WARNING - Keystore Zertifikat läuft in $REMAINING_DAYS Tagen ab. (Ablaufdatum: $EXPIRY_DATE)";
  exit 1;
else
  echo "OK - Keystore Zertifikat ist noch $REMAINING_DAYS Tage gültig.";
  exit 0;
fi

# End of file
