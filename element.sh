#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# If there are no arguments ./element.sh [ ]
if [[ $# -eq 0 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

INPUT=$1

# If it's a number, verify that atomic_number exists
if [[ $INPUT =~ ^[0-9]+$ ]]; then
  EXISTS=$($PSQL "SELECT 1 FROM elements WHERE atomic_number=$INPUT;")
  if [[ -z "$EXISTS" ]]; then
    echo "I could not find that element in the database."
    exit 0
  fi
  ATOMIC_NUMBER=$INPUT
else
  # Try to resolve by symbol or name (case-insensitive would be ILIKE)
  ATOMIC_NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$INPUT' OR name='$INPUT';")
  if [[ -z "$ATOMIC_NUMBER" ]]; then
    echo "I could not find that element in the database."
    exit 0
  fi
fi

# Now get each piece of data separately (rudimentary way)
NAME=$($PSQL "SELECT name FROM elements WHERE atomic_number=$ATOMIC_NUMBER;")
SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE atomic_number=$ATOMIC_NUMBER;")
TYPE=$($PSQL "SELECT type FROM types JOIN properties USING(type_id) WHERE atomic_number=$ATOMIC_NUMBER;")
MASS=$($PSQL "SELECT atomic_mass FROM properties WHERE atomic_number=$ATOMIC_NUMBER;")
MELT=$($PSQL "SELECT melting_point_celsius FROM properties WHERE atomic_number=$ATOMIC_NUMBER;")
BOIL=$($PSQL "SELECT boiling_point_celsius FROM properties WHERE atomic_number=$ATOMIC_NUMBER;")

# Finally, print the message
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
