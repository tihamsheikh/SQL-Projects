PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"



if [[ $1 ]]
then
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    CONDITION="e.atomic_number = $1"
  else
    CONDITION="e.symbol = '$1' OR e.name = '$1'"
  fi
  FIND_ELEMENT=$($PSQL "SELECT * FROM properties AS p FULL JOIN elements AS e ON p.atomic_number = e.atomic_number WHERE $CONDITION;")

  if [[ $FIND_ELEMENT ]]
  then 
    # do something
    echo $FIND_ELEMENT | while IFS="|" read -r ATOMIC_NUMBER ATOMIC_MASS MELTING_POINT BOILING_POINT TYPE_ID _ SYMBOL NAME
    do
      TYPE=$($PSQL "SELECT type FROM TYPES WHERE type_id = $TYPE_ID;")
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
    done
  else
    echo "I could not find that element in the database."
  fi
else
  echo "Please provide an element as an argument."

fi





