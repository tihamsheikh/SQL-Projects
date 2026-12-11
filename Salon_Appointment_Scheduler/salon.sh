#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU() {

  # echo -e "\nWelcome to My Salon, how can I help you?\n"
    
  RETRIVE_SERVICES=$($PSQL "SELECT * FROM services;")
  echo "$RETRIVE_SERVICES" | while IFS="|" read SERVICE_ID CUSTOMER_NAME
  do 
    echo -e "$SERVICE_ID) $CUSTOMER_NAME"
  done
  
  read SERVICE_ID_SELECTED

  SEARCH_SERVICE_ID=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  
  if [[ -z $SEARCH_SERVICE_ID ]]
  then
    echo -e "\nI could not find that service. What would you like today?"
    MAIN_MENU
  else
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
    if [[ -z $CUSTOMER_ID ]]
    then 
      # register phone and ask name
      # echo "Not found"
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      # put the name and phone in db then ask time
      INSERT_CUSTOMER_DATA=$($PSQL "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME','$CUSTOMER_PHONE') ")
      APPOINT_DATA

    
    else
      # if found phone, retrive name
      # ask at what time the service would he like
      # respond with confirmation
      # echo "found"
      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
      APPOINT_DATA


    fi
    # appointment registerd
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SEARCH_SERVICE_ID")
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi

}

APPOINT_DATA() {
  # REPLACE WITH FUNC

  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SEARCH_SERVICE_ID")
  echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME
  
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
  
  INSERT_APPOINTMENT_DATA=$($PSQL "INSERT INTO 
  appointments(customer_id, service_id, time) VALUES
  ($CUSTOMER_ID, $SEARCH_SERVICE_ID, '$SERVICE_TIME')")
  # echo $INSERT_APPOINTMENT_DATA
        
}


MAIN_MENU

