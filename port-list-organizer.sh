#! /bin/bash
# Name: port-list-organizer.sh
# Description: Organizes the port list with ranges and has the option of taking inputs to add more ports
#
# Author: Created by Darrin Scheive on 06092026
#
# Example usage: bash ./port-list-organizer.sh "10001 1201 1203-1209 1801 20001-20022" "1501 1502 1505 20100 20101 20105"

### Declare an empty list/array
config_port_list=()
ranges=()
original_port_string=$1     # The original List of ports separated by spaces
add_list=$2                 # The ports to add separated by spaces, commas, or both

### Range Expansion Code ###
# Function to expand range
expand_config_ports() {
  # Loop through each space-separated token
  for token in $original_port_string; do
      # Check if the token contains a range '..', and extract start/end
      if [[ "$token" =~ ^([0-9]+)\-([0-9]+)$ ]]; then
          start="${BASH_REMATCH[1]}"
          end="${BASH_REMATCH[2]}"
        
          # Generate the numbers in the range and append them to the list
          for ((i=start; i<=end; i++)); do
              config_port_list+=("$i")
          done
      else
          # Otherwise, just append the single number directly
          config_port_list+=("$token")
      fi
  done
}

### Add to Array ###
# Function to parse arguments and add to array
add_to_array() {
    combined_port_array=("${config_port_list[@]}")
    # Replace commas with spaces, then parse into a temporary array
    local input_str="${1//,/ }"
    local temp_arr=($input_str)

    # Process individual elements and ranges
    for item in "${temp_arr[@]}"; do
        if [[ "$item" =~ ^[0-9]+-[0-9]+$ ]]; then
            # Extract start and end of the range
            local start="${item%-*}"
            local end="${item#*-}"
            # Loop through the range and append to the array
            for (( i=start; i<=end; i++ )); do
                combined_port_array+=("$i")
            done
        else
            # Append single number
            combined_port_array+=("$item")
        fi
    done
}

### Range Creating Function ###
create_range() {
  # Elements initialization
  start="${sorted_combined_array[0]}"
  prev="${sorted_combined_array[0]}"

  # Loop through array starting from the second element
  for i in "${sorted_combined_array[@]:1}"; do
      if (( i == prev + 1 )); then
          # Continuous sequence detected
          prev=$i
      else
          # Sequence broken; commit the completed range
          if (( start == prev )); then
              combined_port_ranges+=("$start")
          else
              combined_port_ranges+=("$start-$prev")
          fi
          # Reset trackers for the next range
          start=$i
          prev=$i
      fi
  done

  # Commit the final remaining range
  if (( start == prev )); then
      combined_port_ranges+=("$start")
  else
      combined_port_ranges+=("$start-$prev")
          fi
}

### Run Functions
expand_config_ports
add_to_array "$add_list"
# Sort Array
mapfile -t sorted_combined_array < <(printf "%s\n" "${combined_port_array[@]}" | sort -n)
create_range

#### Verify Outputs
echo "Original Port List: $original_port_string"
echo "Ports to Add: $add_list"
#echo "Total items: ${#config_port_list[@]}"
#echo "All items expanded: ${config_port_list[@]}"
# View the final added array elements
#echo "Combined Port Array elements: ${combined_port_array[@]}"
#echo "Sorted Combined Port Array: ${sorted_combined_array[@]}"
echo "Final Combined Sorted Ranges calculated: ${combined_port_ranges[*]}"