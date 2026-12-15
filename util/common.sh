#!/bin/bash
############################################################
#Author           : Kyle Dawson
#Author email     : Kyle.Dawson@us.ibm.com
#Original Date    : 2025-10-13
############################################################
RED_TEXT=`tput setaf 1`
GREEN_TEXT=`tput setaf 2`
ORANGE_TEXT=`tput setaf 5`
BLUE_TEXT=`tput setaf 6`
YELLOW_TEXT=`tput setaf 3`
RESET_TEXT=`tput sgr0`

#Unicode Icons
## https://apps.timwhitlock.info/emoji/tables/unicode
ICON_CHECK_MARK=`echo -e "\xE2\x9C\x85" `
ICON_RED_X=`echo -e "\xE2\x9D\x8C" `
ICON_SUCCESS=`echo -e "\xE2\x9C\x94" `
ICON_FAIL=`echo -e "\xE2\x9D\x8C FAILED " `
ICON_WARNING=`echo -e "\xE2\x9D\x97 WARNING " `
ICON_WAITING=`echo -e "\xE2\x9C\x8B" `
ICON_VERY_BAD_FAIL=`echo -e "\xF0\x9F\x92\x80" `
ICON_WAITING_USER_INPUT=`echo -e "\xF0\x9F\x91\x89 Waiting for User Input:  " `
ICON_TIMER=`echo -e "\xE2\x8F\xB0" `
ICON_COFFEE=`echo -e "\xF0\x9F\x8D\xB5" `
ICON_INFO=`echo -e "${BLUE_TEXT}\xE2\x84\xB9 INFO ${RESET_TEXT}" `
ICON_OVERRIDE=`echo -e "${YELLOW_TEXT}\xE2\x84\xB9 OVERRIDE ${RESET_TEXT}" `
ICON_TIP=`echo -e "\xF0\x9F\x92\xA1 TIP " `
ICON_ROCKETSHIP=`echo -e "\xF0\x9F\x9A\x80" `
OS_NAME=`uname`
MUSTGATHER_DRY_RUN="false"
CURRENT_DATE_TIME=`date +"%Y-%m-%d"`
DEBUG="false"
LOG_DIR="/tmp/telko/logs"
TEMP_DIR="/tmp/telko/tmp"
mkdir -p ${LOG_DIR}
mkdir -p ${TEMP_DIR}


#OC Version Info
####################
OC_TMP_OUTPUT=$(oc version 2>/dev/null)
OC_CLIENT_VERSION=$(echo ${OC_TMP_OUTPUT}| grep "Client Version" | awk '{print $3}')
KUSTOMIZE_VERSION=$(echo ${OC_TMP_OUTPUT}| grep "Kustomize Version" | awk '{print $3}')
OC_SERVER_VERSION=$(echo ${OC_TMP_OUTPUT}| grep "Server Version" | awk '{print $3}')
KUBERNETES_VERSION=$(echo ${OC_TMP_OUTPUT}| grep "Kubernetes Version" | awk '{print $3}')

#Variables
####################
OPENSHIFT_SITE_DOWNLOAD=https://mirror.openshift.com


getTelkoNamespace()
{
    NAMESPACES=$( oc get projects -o custom-columns=NAME:.metadata.name -l "openshift.ibm/builtBy=telko" --no-headers)
    echo "Please select telko namespace from list by its number:"
    select NAMESPACE in ${NAMESPACES}
    do
    case ${NAMESPACE} in
        *)
            VALIDATE_NAMESPACE=$( oc get project ${NAMESPACE} --no-headers | grep -c  ${NAMESPACE} 2>/dev/null)
            if [[ !  -z "${VALIDATE_NAMESPACE}" ]]; then   
                if [ "${VALIDATE_NAMESPACE}" -eq 1 ]; then   
                    break
                fi
            fi
            echo "Only select number from list !!!"
            ;;
    esac
    done
}

printHeaderMessage()
{
 echo ""
  if [  "${#2}" -ge 1 ] ;then
      echo "${2}${1}"
  else
      echo "${BLUE_TEXT}${1}"
  fi
  echo "################################################################${RESET_TEXT}"
  sleep 1
  if [ ${DEBUG} = "true" ] ;then
        read -p "Press [Enter] key to resume ..."
  fi

}
function multiselect {
    #https://stackoverflow.com/questions/45382472/bash-select-multiple-answers-at-once
    # little helpers for terminal print control and key input
    ESC=$( printf "\033")
    cursor_blink_on()   { printf "$ESC[?25h"; }
    cursor_blink_off()  { printf "$ESC[?25l"; }
    cursor_to()         { printf "$ESC[$1;${2:-1}H"; }
    print_inactive()    { printf "$2   $1 "; }
    print_active()      { printf "$2  $ESC[7m $1 $ESC[27m"; }
    get_cursor_row()    { IFS=';' read -sdR -p $'\E[6n' ROW COL; echo ${ROW#*[}; }
    key_input()         {
      local key
      IFS= read -rsn1 key 2>/dev/null >&2
      if [[ $key = ""      ]]; then echo enter; fi;
      if [[ $key = $'\x20' ]]; then echo space; fi;
      if [[ $key = $'\x1b' ]]; then
        read -rsn2 key
        if [[ $key = [A ]]; then echo up;    fi;
        if [[ $key = [B ]]; then echo down;  fi;
      fi 
    }
    toggle_option()    {
      local arr_name=$1
      eval "local arr=(\"\${${arr_name}[@]}\")"
      local option=$2
      if [[ ${arr[option]} == true ]]; then
        arr[option]=
      else
        arr[option]=true
      fi
      eval $arr_name='("${arr[@]}")'
    }

    local retval=$1
    local options
    local defaults

    IFS=';' read -r -a options <<< "$2"
    if [[ -z $3 ]]; then
      defaults=()
    else
      IFS=';' read -r -a defaults <<< "$3"
    fi
    local selected=()

    for ((i=0; i<${#options[@]}; i++)); do
      selected+=("${defaults[i]}")
      printf "\n"
    done

    # determine current screen position for overwriting the options
    local lastrow=`get_cursor_row`
    local startrow=$(($lastrow - ${#options[@]}))

    # ensure cursor and input echoing back on upon a ctrl+c during read -s
    trap "cursor_blink_on; stty echo; printf '\n'; exit" 2
    cursor_blink_off

    local active=0
    while true; do
        # print options by overwriting the last lines
        local idx=0
        for option in "${options[@]}"; do
            local prefix="[ ]"
            if [[ ${selected[idx]} == true ]]; then
              prefix="[x]"
            fi

            cursor_to $(($startrow + $idx))
            if [ $idx -eq $active ]; then
                print_active "$option" "$prefix"
            else
                print_inactive "$option" "$prefix"
            fi
            ((idx++))
        done

        # user key control
        case `key_input` in
            space)  toggle_option selected $active;;
            enter)  break;;
            up)     ((active--));
                    if [ $active -lt 0 ]; then active=$((${#options[@]} - 1)); fi;;
            down)   ((active++));
                    if [ $active -ge ${#options[@]} ]; then active=0; fi;;
        esac
    done

    # cursor position back to normal
    cursor_to $lastrow
    printf "\n"
    cursor_blink_on

    eval $retval='("${selected[@]}")'
}