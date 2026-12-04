#!/bin/sh

# Terminal graphics reference script

# There are many ANSI code reference pages online that say things like "red is
# color number 31", but this one actually displays colors in your terminal
# exactly as they would appear.

# TODO include some helpful unicode block/arrow/shape characters in addition to just colors

BOLD='\e[1m'
CLEAR='\e[0m'

# ('echo -e' in place of is not portable)

# \e  \x1b  \033  \u001b are some common ways to indicate an escape sequence, try them until one works

# echo -e "\e[0;1;34m \\e can be used"
# echo -e "\x1b[0;1;34m as can \\x1b"

printf "$CLEAR\n"

printf "Think of ANSI escape codes like functions, but the name is at the end and semicolons are used instead of commas:\n"
printf $BOLD'\\e[0;1;34m'$CLEAR' is like a function '$BOLD'm(0, 1, 34)'$CLEAR"\n"
# printf "\e[0;1;34m"'That sequence looks like this'$CLEAR
printf "\n"

printf "Remember that your terminal might not support all of these (or even if it does, you might have them disabled in your terminal settings)\n"
printf '\\e[0m disable all styles'"\n"
printf "\e[1m"'\\e[1m Bold'"$CLEAR\n"
printf "\e[2m"'\\e[2m Faint'"$CLEAR\n"
printf "\e[3m"'\\e[3m Italic'"$CLEAR\n"
printf "\e[4m"'\\e[4m Underline'"$CLEAR\n"
printf "\e[5m"'\\e[5m Blinking'"$CLEAR\n"
printf "\e[7m"'\\e[7m Reverse'"$CLEAR\n"
printf "\e[8m"'\\e[8m Hidden'"$CLEAR\n"
printf "\e[9m"'\\e[9m Strikethrough'"$CLEAR\n"
printf "\n"

printf "30-37 represent basic colors:\n"
printf "\e[30m"'30 '$CLEAR
printf "\e[31m"'31 '$CLEAR
printf "\e[32m"'32 '$CLEAR
printf "\e[33m"'33 '$CLEAR
printf "\e[34m"'34 '$CLEAR
printf "\e[35m"'35 '$CLEAR
printf "\e[36m"'36 '$CLEAR
printf "\e[37m"'37 '$CLEAR
printf "\e[39m"'39/default'$CLEAR
printf "\n"

printf "40-47 are also basic colors but for the background:\n"
printf "\e[40m"'40 '$CLEAR
printf "\e[41m"'41 '$CLEAR
printf "\e[42m"'42 '$CLEAR
printf "\e[43m"'43 '$CLEAR
printf "\e[44m"'44 '$CLEAR
printf "\e[45m"'45 '$CLEAR
printf "\e[46m"'46 '$CLEAR
printf "\e[47m"'47 '$CLEAR
printf "\e[49m"'49/Default'$CLEAR
printf "\n"

printf 'Combined \e[1;35;44m\\e[1;35;44m bold, 35 front, 44 back'"$CLEAR\n"
printf "\n"

printf "(on some terminals, the 'bolded' version of a color actually means brighter)\n"
printf "\n"

printf "The 'watch' command doesn't handle all colors correctly, even with '-c'\n"
printf "\n"

printf "Also note that most effects and colors can be individually disabled, but I find it easy enough to just clear all effects and re-set the ones I want\n"
printf "\n"

printf "8-bit colors use 38;5 (foreground) or 48;5 (background):"
printf "\e[38;5;0m" # (set foreground to black for readability)
i=0
for i in $(seq 0 255); do
    if [ $(( i % 32 )) -eq 0 ]; then
        printf "\n"
    fi
    printf "\e[48;5;${i}m"x
    printf "$CLEAR"
    i=$(( $i + 1 ))
done
printf "\n"
