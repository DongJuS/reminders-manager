on run argv
  set actionName to item 1 of argv
  if actionName is "lists" then return my listNames()
  if actionName is "items" then return my listItems(item 2 of argv)
  if actionName is "create" then return my createItem(item 2 of argv, item 3 of argv, item 4 of argv, item 5 of argv)
  if actionName is "update" then return my updateItem(item 2 of argv, item 3 of argv, item 4 of argv, item 5 of argv, item 6 of argv, item 7 of argv)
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
on updateItem(reminderId, titleText, notesText, dueText, completedText, targetListName)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    set listName to name of container of reminderRecord
    if titleText is not "__KEEP__" then set name of reminderRecord to titleText
    if notesText is not "__KEEP__" then set body of reminderRecord to notesText
    if dueText is not "__KEEP__" then my applyDueDate(reminderRecord, dueText)
    if completedText is "true" then set completed of reminderRecord to true
    if completedText is "false" then set completed of reminderRecord to false

    if targetListName is not "__KEEP__" and targetListName is not "" then
      move (every reminder whose id is reminderId) to list targetListName
      set listName to targetListName
    end if

    -- Re-fetch by ID to handle any reference shifting (due to moving or completion state change)
    set reminderRecord to (first reminder of list listName whose id is reminderId)
    return my encodeReminder(reminderRecord, listName)
  end tell
end updateItem

on setCompleted(reminderId, completedText)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    set listName to name of container of reminderRecord
    set completed of reminderRecord to (completedText is "true")

    -- Re-fetch by ID because changing completed state can shift indices in the list
    set updatedReminder to (first reminder of list listName whose id is reminderId)
    return my encodeReminder(updatedReminder, listName)
  end tell
end setCompleted
on deleteItem(reminderId)
  set reminderRecord to my findReminderById(reminderId)
  tell application "Reminders"
    set listName to name of container of reminderRecord
    set encoded to my encodeReminder(reminderRecord, listName)
    delete (every reminder of list listName whose id is reminderId)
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
on monthNumber(m)
  set ml to {January, February, March, April, May, June, July, August, September, October, November, December}
  repeat with i from 1 to 12
    if m is item i of ml then return i
  end repeat
end monthNumber
on monthEnum(n)
  return item n of {January, February, March, April, May, June, July, August, September, October, November, December}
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
