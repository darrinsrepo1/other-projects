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

### Check Duplicates ###
check_duplicates() {
  # Store the output in a new array called duplicate_array
  readarray -t duplicate_array < <(printf "%s\n" "${combined_port_array[@]}" | sort -n | uniq -d)
  if (( ${#duplicate_array[@]} > 0 )); then
   echo "DUPLICATES FOUND!!! Review duplicates below."
   # Print ports line by line, sort numerically, and extract unique values
   combined_unique_array=( $(printf "%s\n" "${combined_port_array[@]}" | sort -nu) )
  fi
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
expand_config_ports        # Converts ranges into individual port numbers
add_to_array "$add_list"   # Adds the new port list to the original list
check_duplicates           # Identify dupicates and add them to their own array
mapfile -t sorted_combined_array < <(printf "%s\n" "${combined_unique_array[@]}" | sort -n)    # Sort array
create_range               # Collapse the final port list down to make it more readable

#### Verify Outputs
echo "====================================="
echo "Original Port List: $original_port_string"
echo "====================================="
echo "Ports to Add: $add_list"
echo "====================================="
echo "Duplicate Ports: ${duplicate_array[*]}"
echo "====================================="
echo "Final Port List: ${combined_port_ranges[*]}"

#echo "Total items: ${#config_port_list[@]}"                     # For Troubleshooting
#echo "All items expanded: ${config_port_list[@]}"               # For Troubleshooting
# View the final added array elements                            # For Troubleshooting
#echo "Combined Port Array elements: ${combined_port_array[@]}"  # For Troubleshooting
#echo "Sorted Combined Port Array: ${sorted_combined_array[@]}"  # For Troubleshooting