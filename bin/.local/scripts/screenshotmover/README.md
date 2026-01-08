# README.md

## Step 1: Create the `.plist` file

1️⃣ Create a new file in this folder:
```
~/Library/LaunchAgents/
```

For example, name it:
```
com.user.screenshotmover.plist
```

Put the following content inside (adjust the paths!):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" 
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.screenshotmover</string>

    <key>ProgramArguments</key>
    <array>
        <string>/usr/local/bin/python3</string>
        <string>/Users/yourname/path/to/move_screenshots.py</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
```

✅ **Replace:**
- `/usr/local/bin/python3` → with the result of `which python3`
- `/Users/yourname/path/to/move_screenshots.py` → full path to your script

---

## Step 2: Load the launch agent

In Terminal, run:
```bash
launchctl load ~/Library/LaunchAgents/com.user.screenshotmover.plist
```

✅ It will now **auto-run at login**.

To check if it’s running:
```bash
launchctl list | grep screenshotmover
```

To unload it (if needed):
```bash
launchctl unload ~/Library/LaunchAgents/com.user.screenshotmover.plist
```

---

## Bonus Tip

Make sure your script has execute permissions:
```bash
chmod +x /Users/yourname/path/to/move_screenshots.py
```

If you edit the `.plist` later, remember to **unload and reload** it:
```bash
launchctl unload ~/Library/LaunchAgents/com.user.screenshotmover.plist
launchctl load ~/Library/LaunchAgents/com.user.screenshotmover.plist
```
