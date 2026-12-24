#!/usr/bin/env bash
# setting the locale, some users have issues with different locales, this forces the correct one
export LC_ALL=en_US.UTF-8

current_dir="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
source "$current_dir/utils.sh"


battery_percent()
{
  echo $(pmset -g batt | grep -Eo '[0-9]?[0-9]?[0-9]%')
}

battery_status()
{
  status=$(pmset -g batt | sed -n 2p | cut -d ';' -f 2 | tr -d " ")

  tmp_bat_perc=$(battery_percent)
  bat_perc="${tmp_bat_perc%\%}"

  case $status in
    discharging|Discharging)
      # discharging, no AC
      local battery_labels=(
        "󰂎"
        "󰁺"
        "󰁻"
        "󰁼"
        "󰁽"
        "󰁾"
        "󰁿"
        "󰂀"
        "󰂁"
        "󰂂"
        "󰁹"
      )
      echo "${battery_labels[$((bat_perc/10))]:-󰂃}"
      ;;
    high|charged|Full)
      echo "󰁹"
      ;;
    charging|Charging)
      # charging from AC
      local battery_labels=(
        "󰢟"
        "󰢜"
        "󰂆"
        "󰂇"
        "󰂈"
        "󰢝"
        "󰂉"
        "󰢞"
        "󰂊"
        "󰂋"
        "󰂅"
      )
      echo "${battery_labels[$((bat_perc/10))]:-󰂃}"
      ;;
    ACattached)
      # drawing from AC but not charging
      echo ''
      ;;
    finishingcharge)
      echo '󰂅'
      ;;
    *)
      # something wrong...
      echo ''
      ;;
  esac
}

main()
{
  bat_label="♥"
  bat_stat=$(battery_status)
  bat_perc=$(battery_percent)

  echo "$bat_stat $bat_perc"
}

#run main driver program
main
