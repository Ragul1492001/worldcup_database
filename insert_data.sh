#!/bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Clear existing data to start fresh
echo $($PSQL "TRUNCATE teams, games")

# Read games.csv, skipping the header line
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != "year" ]]
  then
    # --- HANDLE TEAMS TABLE ---

    # Loop through both winner and opponent columns to find unique names
    for TEAM in "$WINNER" "$OPPONENT"
    do
      # Get team_id
      TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$TEAM'")

      # If team not found in database
      if [[ -z $TEAM_ID ]]
      then
        # Insert new team
        INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM')")
        if [[ $INSERT_TEAM_RESULT == "INSERT 0 1" ]]
        then
          echo "Inserted into teams: $TEAM"
        fi
      fi
    done

    # --- HANDLE GAMES TABLE ---

    # Get the newly created (or existing) IDs for the games table
    WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER'")
    OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT'")

    # Insert game data
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)")
  fi
done