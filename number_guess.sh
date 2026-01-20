#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read username

user_info=$($PSQL "SELECT user_id,games_played,best_game FROM users WHERE username='$username'")
if [[ -z $user_info ]]
then
  echo "Welcome, $username! It looks like this is your first time here."
  insert_user=$($PSQL "INSERT INTO users(username) VALUES('$username')")
else
  IFS="|" read user_id games_played best_game <<< "$user_info"
  echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
fi

secret_number=$(( RANDOM % 1000 + 1 ))
echo "Guess the secret number between 1 and 1000:"
guess_count=0
while true
do
  read guess
  if [[ ! $guess =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi
  ((guess_count++))
  if [[ $guess -gt $secret_number ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $guess -lt $secret_number ]]
  then
    echo "It's higher than that, guess again:"
  else
    break
  fi
done
echo "You guessed it in $guess_count tries. The secret number was $secret_number. Nice job!"
if [[ -z $user_info ]]
then
  update_stats=$($PSQL "UPDATE users SET games_played=1, best_game=$guess_count WHERE username='$username'")
else
  if [[ -z $best_game || $guess_count -lt $best_game ]]
  then
    best_game=$guess_count
  fi
  ((games_played++))
  update_stats=$($PSQL "UPDATE users SET games_played=$games_played, best_game=$best_game WHERE username='$username'")
fi

# Testing Complete
