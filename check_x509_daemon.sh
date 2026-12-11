#!/bin/bash
# Script name   : check_x509_daemon.sh
# Description   : Skript um zu pruefen, ob der Icinga-Dienst fuer X509 nur auf dem aktiven Knoten laeuft.
# Args          : -
# Author        : Torsten Bunde
# Email         : github@torstenbunde.de
# Date          : 20261211
# Version       : 1.0
# Usage         : bash check_x509_daemon.sh

# Icinga2 states
STATE_OK="0";
STATE_WARNING="1";
STATE_CRITICAL="2";
STATE_UNKNOWN="3";

# Variablendeklaration
VIP="x.x.x.x";		# virtuelle IP des aktiven Masters

if $(ip -o addr show | grep -qw "$VIP"); then
  # Aktiver Master: Dienst muss laufen
  if $(systemctl is-active --quiet icinga-x509); then
    echo "OK - icinga-x509 läuft auf dem aktiven Master";
    exit $STATE_OK;
  else
    echo "CRITICAL - icinga-x509 läuft NICHT auf dem aktiven Master";
    exit $STATE_CRITICAL;
  fi
else
  # Passiver Master: Dienst sollte nicht laufen (sonst doppelte Scans)
  if $(systemctl is-active --quiet icinga-x509); then
    echo "WARNING - icinga-x509 läuft auch auf dem passiven Knoten";
    exit $STATE_WARNING;
  fi
  echo "OK - passiver Knoten, icinga-x509 hier nicht erwartet";
  exit $STATE_OK;
fi

echo "UNKNOWN - Checkscript pruefen";
exit $STATE_UNKNOWN;

# End of file
