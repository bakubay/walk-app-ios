# Debugging Background Audio Issues

This document outlines the most common reason for audio failing to play when the app is in the background or the screen is locked, and how to fix it.

## The Problem: Missing Background Mode Capability

iOS is very strict about what apps can do in the background to preserve battery life. If an app wants to perform specific tasks—like playing audio—it must formally declare this capability.

Even though the code in `WorkoutSessionManager.swift` correctly sets up an `AVAudioSession`, the operating system will still suspend the app if the project itself doesn't have the required permission in its configuration.

## The Solution: Add "Required background modes" to Info.plist

You need to edit the `walk/Info.plist` file to include the "audio" background mode.

### Steps to Fix in Xcode:

1.  Open your project in Xcode.
2.  In the Project Navigator, select the `walk` group.
3.  Click on the `Info.plist` file.
4.  In the editor that appears, hover your mouse over any existing key and click the **(+)** button to add a new entry.
5.  From the dropdown list, select **"Required background modes"**.
6.  This will create a new array key. Expand it using the arrow.
7.  Click the **(+)** button on "Item 0".
8.  From the dropdown for "Item 0", select **"App plays audio or streams audio/video using AirPlay"**.

That's it. Save the file, rebuild your app, and the audio alerts should now work reliably when the screen is locked.

### Visual Guide:

Here is what the entry should look like in the `Info.plist` editor:

![Info.plist with background audio mode](https://i.imgur.com/2Y2bF3g.png)
