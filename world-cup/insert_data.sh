#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
TEAM_VALUES=""
GAME_VALUES=""

while IFS="," read -r YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Ignora o cabeçalho do CSV
  if [[ "$YEAR" == "year" || -z "$YEAR" ]]; then
    continue
  fi

  # Remove eventual caractere de retorno de carro
  OPPONENT_GOALS=${OPPONENT_GOALS//$'\r'/}

  # Acumula os nomes dos times
  TEAM_VALUES+="('$WINNER'),('$OPPONENT'),"

  # Acumula as partidas usando subconsultas para obter os IDs
  GAME_VALUES+="($YEAR, '$ROUND',
    (SELECT team_id FROM teams WHERE name = '$WINNER'),
    (SELECT team_id FROM teams WHERE name = '$OPPONENT'),
    $WINNER_GOALS, $OPPONENT_GOALS),"

done < games.csv

# Remove a última vírgula
TEAM_VALUES="${TEAM_VALUES%,}"
GAME_VALUES="${GAME_VALUES%,}"

# Insere todos os times de uma vez, evitando duplicatas
$PSQL "INSERT INTO teams(name) VALUES $TEAM_VALUES ON CONFLICT(name) DO NOTHING"

# Insere todas as partidas de uma vez
$PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES $GAME_VALUES"