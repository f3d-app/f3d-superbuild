#!/bin/bash
set -uo pipefail

# Get Python major.minor version
python_version=$(python --version)
python_version=${python_version#* }
python_version=${python_version%.*}
echo "Python version: $python_version"

# Recover system information
machine=$(uname -s)

# Try thrice in general
# Ten time with macOS and python 3.12
max_retry=3
if [[ $python_version == '3.12' && $machine == 'Darwin' ]]
then
  max_retry=10
fi

# Run pytest command multiple times if needed to pass
echo "Trying pytest a maximum of $max_retry times"
counter=0
while [[ $counter -lt $max_retry ]]
do
  # Run pytest and recover result
  pytest -s "$1/python/testing"
  result=$?
  echo $result

  # Retry if fail
  if [[ $result != 0 ]]
  then
   ((counter++))
   echo "Try $counter failed! Tries remaining: $((max_retry - counter))"
   continue
  else
    echo "Not retrying"
    exit $result
  fi
done

# max_retry reached, exit in failure
exit 1
