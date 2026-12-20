#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

TARGET_NUM=$(( $RANDOM % 1000 + 1 ))
# echo $TARGET_NUM

echo "Enter your username:"
read USERNAME

FIND_USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")

GUESSING_GAME() {

  # now compre the number with TO_GUESS in a loop, also count the guesses
  # error check: if NUMBER is anything besides int throw this
  # That is not an integer, guess again:

  echo "Guess the secret number between 1 and 1000:"
  read NUMBER
  COUNTER=1
  
  while true
  do 
    if [[ $NUMBER =~ ^[0-9]+$ ]]
    then 
      if [[ $NUMBER -eq $TARGET_NUM ]]
      then
        # correct
        echo "You guessed it in $COUNTER tries. The secret number was $TARGET_NUM. Nice job!"

        

        break

      elif [[ $NUMBER -gt $TARGET_NUM ]]
      then
        # lower
        echo "It's lower than that, guess again:"
        read NUMBER
        ((COUNTER++))

      else
        # higher
        echo "It's higher than that, guess again:"
        read NUMBER
        ((COUNTER++))
      fi

    else
      echo "That is not an integer, guess again:"
      read NUMBER
    fi
  done
}


if [[ $FIND_USER_ID ]]
then 
  # user found
  # find total games and minimum guesses
  # put Welcome back, <username>! You have played <games_played> games, and your best game took <best_game> guesses.

  TOTAL_GAMES=$($PSQL "SELECT COUNT(*) FROM users AS u FULL JOIN games_record AS gr ON u.user_id = gr.user_id WHERE username='$USERNAME';")
  MINIMUM_GUESSES=$($PSQL "SELECT MIN(tries) FROM users AS u FULL JOIN games_record AS gr ON u.user_id = gr.user_id WHERE username='$USERNAME';")
  # echo $TOTAL_GAMES $MINIMUM_GUESSES

  echo "Welcome back, $USERNAME! You have played $TOTAL_GAMES games, and your best game took $MINIMUM_GUESSES guesses."
  
  GUESSING_GAME

  FIND_USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")

  GAME_DATA_REG=$($PSQL "INSERT INTO games_record(user_id,tries) VALUES ($FIND_USER_ID, $COUNTER);")

else
  # did not find the user
  # put the user in the db
  # Welcome, <username>! It looks like this is your first time here.

  REGISTER_USER=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME');")
  echo " Welcome, $USERNAME! It looks like this is your first time here."

  GUESSING_GAME

  FIND_USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME';")

  GAME_DATA_REG=$($PSQL "INSERT INTO games_record(user_id,tries) VALUES ($FIND_USER_ID, $COUNTER);")

fi


