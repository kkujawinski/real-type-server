#!/usr/bin/osascript
-- macOS Keyboard Typing Service using AppleScript
-- This version uses System Events for keystroke simulation

on run argv
    if (count of argv) = 0 then
        display dialog "Usage: osascript macos-typer.applescript \"text to type\" [delay_ms]" buttons {"OK"} default button 1
        return
    end if
    
    set textToType to item 1 of argv
    
    -- Default delay of 50ms between characters
    set charDelay to 0.05
    if (count of argv) > 1 then
        set charDelay to (item 2 of argv as number) / 1000.0
    end if
    
    -- Small delay to allow window focus
    delay 0.2
    
    -- Type each character
    tell application "System Events"
        repeat with i from 1 to length of textToType
            set currentChar to character i of textToType
            keystroke currentChar
            if charDelay > 0 then
                delay charDelay
            end if
        end repeat
    end tell
    
    return "Typed " & (length of textToType) & " characters"
end run
