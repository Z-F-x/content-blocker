-- Content Blocker GUI. Install with ./install.sh (copies files out of ~/Documents, which macOS blocks for admin-run apps).
-- ponytail: native AppleScript dialogs, no Xcode.
set here to POSIX path of (path to application support from user domain) & "ContentBlocker"
set cats to do shell script "sed -n 's/^# categories: //p' /etc/hosts"

if cats is "" then
	set statusText to "OFF"
	set preselect to {"porn"} -- off now: suggest porn as default pick
else if cats is "none" then
	set statusText to "ON: your list + malware/adware"
	set preselect to {}
else
	set statusText to "ON: your list + malware/adware + " & cats
	set AppleScript's text item delimiters to "-"
	set preselect to text items of cats
end if

set choice to button returned of (display dialog "Status: " & statusText & return & return & "Edited your list? Click Change… → Apply to load it." buttons {"Cancel", "Edit My List", "Change…"} default button 3 with title "Content Blocker")

if choice is "Edit My List" then
	do shell script "open -e " & quoted form of (here & "/blocklist.txt")
	return
end if

set picked to choose from list {"OFF", "porn", "gambling", "fakenews", "social"} with title "Content Blocker" with prompt "Malware/adware/spam + your list are always on." & return & "Add categories (⌘-click for several), or pick OFF:" default items preselect OK button name "Apply" with multiple selections allowed and empty selection allowed
if picked is false then return

if picked contains "OFF" then
	set args to "off"
else
	set AppleScript's text item delimiters to " "
	set args to picked as text
end if
set out to do shell script quoted form of (here & "/block.sh") & " " & args with administrator privileges
display dialog out buttons {"OK"} default button 1 with title "Content Blocker"
