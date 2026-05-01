on run argv
  set actionName to item 1 of argv
  if actionName is "lists" then return my listNames()
  if actionName is "items" then return my listItems(item 2 of argv)
  if actionName is "create" then return my createItem(item 2 of argv, item 3 of argv, item 4 of argv, item 5 of argv)
  if actionName is "update" then return my updateItem(item 2 of argv, item 3 of argv, item 4 of argv, item 5 of argv, item 6 of argv)
  if actionName is "complete" then return my setCompleted(item 2 of argv, item 3 of argv)
  if actionName is "delete" then return my deleteItem(item 2 of argv)
  error "Unknown action: " & actionName
end run
on listNames()
  tell application "Reminders"
    return my joinLines(name of every list)
  end tell
end listNames
on listItems(listName)
  set rows to {}
  tell application "Reminders"
    if listName is "" then
      repeat with aList in lists
        set rows to rows & my encodedRowsForList(aList, name of aList)
      end repeat
    else
      set rows to my encodedRowsForList(list listName, listName)
    end if
  end tell
  return my joinLines(rows)
end listItems
on createItem(listName, titleText, notesText, dueText)
  tell application "Reminders"
    set targetList to list listName
    set newReminder to make new reminder at end of reminders of targetList with properties {name:titleText}
    if notesText is not "" then set body of newReminder to notesText
    my applyDueDate(newReminder, dueText)
    return my encodeReminder(newReminder, listName)
  end tell
end createItem
on updateItem(reminderId, titleText, notesText, dueText, completedText)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    if titleText is not "__KEEP__" then set name of reminderRecord to titleText
    if notesText is not "__KEEP__" then set body of reminderRecord to notesText
    if dueText is not "__KEEP__" then my applyDueDate(reminderRecord, dueText)
    if completedText is "true" then set completed of reminderRecord to true
    if completedText is "false" then set completed of reminderRecord to false
    return my encodeReminder(reminderRecord, name of container of reminderRecord)
  end tell
end updateItem
on setCompleted(reminderId, completedText)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    set completed of reminderRecord to (completedText is "true")
    return my encodeReminder(reminderRecord, name of container of reminderRecord)
  end tell
end setCompleted
on deleteItem(reminderId)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    set encoded to my encodeReminder(reminderRecord, name of container of reminderRecord)
    delete reminderRecord
  end tell
  return encoded
end deleteItem
on findReminderById(reminderId)
  tell application "Reminders"
    repeat with aList in lists
      repeat with aReminder in reminders of aList
        if id of aReminder is reminderId then return aReminder
      end repeat
    end repeat
  end tell
  error "Reminder not found: " & reminderId
end findReminderById
on applyDueDate(aReminder, dueText)
  tell application "Reminders"
    if dueText is "" then
      try
        set due date of aReminder to missing value
      on error
        -- Some macOS versions fail to set due date to missing value via AppleScript
      end try
    else
      set due date of aReminder to my parseDueDate(dueText)
    end if
  end tell
end applyDueDate
on encodedRowsForList(targetList, listName)
  tell application "Reminders"
    set reminderIds to id of reminders of targetList
    set reminderTitles to name of reminders of targetList
    set reminderBodies to body of reminders of targetList
    set reminderCompleted to completed of reminders of targetList
    set reminderDueDates to due date of reminders of targetList
  end tell
  set rows to {}
  repeat with itemIndex from 1 to count of reminderIds
    set end of rows to my encodeFields(item itemIndex of reminderIds, item itemIndex of reminderTitles, item itemIndex of reminderBodies, item itemIndex of reminderCompleted, item itemIndex of reminderDueDates, listName)
  end repeat
  return rows
end encodedRowsForList
on encodeReminder(aReminder, listName)
  tell application "Reminders"
    return my encodeFields(id of aReminder, name of aReminder, body of aReminder, completed of aReminder, due date of aReminder, listName)
  end tell
end encodeReminder
on encodeFields(itemId, itemTitle, itemBody, itemCompleted, itemDue, listName)
  set delim to character id 31
  return my safeText(itemId) & delim & my safeText(itemTitle) & delim & my safeText(itemBody) & delim & (itemCompleted as text) & delim & my formatDueDate(itemDue) & delim & my safeText(listName)
end encodeFields
on safeText(rawValue)
  if rawValue is missing value then return ""
  set textValue to rawValue as text
  set oldDelims to AppleScript's text item delimiters
  -- Remove only the characters used as separators in our protocol (30 and 31)
  set AppleScript's text item delimiters to {character id 30, character id 31}
  set theItems to text items of textValue
  set AppleScript's text item delimiters to " "
  set textValue to theItems as text
  set AppleScript's text item delimiters to oldDelims
  return textValue
end safeText
on formatDueDate(rawDate)
  if rawDate is missing value then return ""
  return (year of rawDate as text) & "-" & my pad2(my monthNumber(month of rawDate)) & "-" & my pad2(day of rawDate) & "T" & my pad2(hours of rawDate) & ":" & my pad2(minutes of rawDate) & ":" & my pad2(seconds of rawDate)
end formatDueDate
on parseDueDate(dueText)
  if dueText does not contain "-" then return date dueText
  set {yearText, monthText, dayText, hourText, minuteText, secondText} to my splitDueDate(dueText)
  set parsedDate to current date
  set year of parsedDate to (yearText as integer)
  set month of parsedDate to my monthEnum(monthText as integer)
  set day of parsedDate to (dayText as integer)
  set time of parsedDate to ((hourText as integer) * hours) + ((minuteText as integer) * minutes) + (secondText as integer)
  return parsedDate
end parseDueDate
on splitDueDate(dueText)
  set dateText to dueText
  set timeText to "00:00:00"
  if dueText contains "T" then
    set AppleScript's text item delimiters to "T"
    set parts to text items of dueText
    set dateText to item 1 of parts
    set timeText to item 2 of parts
  end if
  set AppleScript's text item delimiters to "-"
  set dateParts to text items of dateText
  set AppleScript's text item delimiters to ":"
  set timeParts to text items of timeText
  set AppleScript's text item delimiters to ""
  return {item 1 of dateParts, item 2 of dateParts, item 3 of dateParts, item 1 of timeParts, item 2 of timeParts, item 3 of timeParts}
end splitDueDate
on monthNumber(monthValue)
  if monthValue is January then return 1
  if monthValue is February then return 2
  if monthValue is March then return 3
  if monthValue is April then return 4
  if monthValue is May then return 5
  if monthValue is June then return 6
  if monthValue is July then return 7
  if monthValue is August then return 8
  if monthValue is September then return 9
  if monthValue is October then return 10
  if monthValue is November then return 11
  return 12
end monthNumber
on monthEnum(monthNumber)
  if monthNumber is 1 then return January
  if monthNumber is 2 then return February
  if monthNumber is 3 then return March
  if monthNumber is 4 then return April
  if monthNumber is 5 then return May
  if monthNumber is 6 then return June
  if monthNumber is 7 then return July
  if monthNumber is 8 then return August
  if monthNumber is 9 then return September
  if monthNumber is 10 then return October
  if monthNumber is 11 then return November
  return December
end monthEnum
on pad2(rawNumber)
  if rawNumber < 10 then return "0" & rawNumber
  return rawNumber as text
end pad2
on joinLines(valuesList)
  set AppleScript's text item delimiters to character id 30
  set joinedText to valuesList as text
  set AppleScript's text item delimiters to ""
  return joinedText
end joinLines
