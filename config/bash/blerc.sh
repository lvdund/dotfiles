# ble.sh settings, made to behave and look like fish.

# Quieter output
bleopt prompt_eol_mark='⏎'
bleopt exec_errexit_mark=

# Up/Down search history for the typed text.
# Right arrow or End accepts the grey autosuggestion (ble.sh default).
# hide-status removes the "(nsearch#1: ...)" line under the prompt.
# point=end puts the cursor at the end of the recalled line.
ble-bind -m emacs -f up 'history-substring-search-backward hide-status:point=end'
ble-bind -m emacs -f down 'history-substring-search-forward hide-status:point=end'

# Autosuggestion
ble-face auto_complete='fg=242'

# Syntax colors
ble-face syntax_default='none'
ble-face command_builtin='fg=blue'
ble-face command_alias='fg=blue'
ble-face command_function='fg=blue'
ble-face command_file='fg=blue'
ble-face command_keyword='fg=blue'
ble-face command_directory='fg=teal,underline'
ble-face syntax_quoted='fg=yellow'
ble-face syntax_quotation='fg=yellow,bold'
ble-face syntax_error='fg=red'
ble-face syntax_comment='fg=242'
ble-face argument_option='fg=teal'
ble-face argument_error='fg=red'

# Existing paths are underlined
ble-face filename_directory='fg=teal,underline'
ble-face filename_link='fg=teal,underline'
ble-face filename_executable='fg=green,underline'
ble-face filename_other='underline'

# Completion menu selection
ble-face menu_complete_selected='reverse'
