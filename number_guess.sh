#!/bin/bash
# Use Bash shell to execute this script

# Store the psql command with predefined options:

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Prompt the player to enter their username
echo "Enter your username:"
read USERNAME

# Query the database to retrieve user information:

USER_INFO=$($PSQL "SELECT user_id,games_played,best_game FROM users WHERE username='$USERNAME'")

# Check if the query returned no result (new user)
if [[ -z $USER_INFO ]]
then
  # Display welcome message for first-time user
  echo "Welcome, $USERNAME! It looks like this is your first time here."

  # Insert new user into the database
  INSERT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Split the returned database row using "|" as a delimiter
  # and assign values to variables
  IFS="|" read USER_ID GAMES BEST <<< "$USER_INFO"

  # Display returning user statistics
  echo "Welcome back, $USERNAME! You have played $GAMES games, and your best game took $BEST guesses."
fi

# Generate a random number between 1 and 1000 (inclusive)
SECRET=$(( RANDOM % 1000 + 1 ))

# Prompt the user to start guessing
echo "Guess the secret number between 1 and 1000:"

# Initialize guess counter
NUMBER_OF_GUESSES=0

# Infinite loop until the correct number is guessed
while true
do
  # Read user's guess
  read GUESS

  # Validate input to ensure it is a positive integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    # If input is invalid, prompt user again
    echo "That is not an integer, guess again:"
    continue
  fi

  # Increment the guess counter for every valid guess
  ((NUMBER_OF_GUESSES++))

  # Compare the guess with the secret number
  if [[ $GUESS -gt $SECRET ]]
  then
    # Guess is too high
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $SECRET ]]
  then
    # Guess is too low
    echo "It's higher than that, guess again:"
  else
    # Correct guess — exit loop
    break
  fi
done

# Display success message with total number of attempts
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET. Nice job!"

# If the user is new, initialize their game statistics
if [[ -z $USER_INFO ]]
then
  # Set games_played to 1 and best_game to current guess count
  UPDATE=$($PSQL "UPDATE users SET games_played=1, best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME'")
else
  # Update best_game only if it is empty or the current game is better
  if [[ -z $BEST || $NUMBER_OF_GUESSES -lt $BEST ]]
  then
    BEST=$NUMBER_OF_GUESSES
  fi

  # Increment total games played
  ((GAMES++))

  # Update the user's statistics in the database
  UPDATE=$($PSQL "UPDATE users SET games_played=$GAMES, best_game=$BEST WHERE username='$USERNAME'")
fi

# Testing Complete
