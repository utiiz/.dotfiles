import time
import os
import shutil
from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler

# Paths
DESKTOP_PATH = os.path.expanduser("~/Desktop")
SCREENSHOTS_PATH = os.path.expanduser("~/Pictures/Screenshots")

# Ensure target directory exists
os.makedirs(SCREENSHOTS_PATH, exist_ok=True)

class ScreenshotHandler(FileSystemEventHandler):
    def on_created(self, event):
        if not event.is_directory:
            filename = os.path.basename(event.src_path)
            print(f"Detected new file: {filename}")
            if filename.startswith("Screenshot") and filename.endswith(('.png', '.jpg', '.jpeg')):
                print(f"Processing screenshot: {filename}")
                time.sleep(1)  # Small delay to ensure file is fully written
                dest_path = os.path.join(SCREENSHOTS_PATH, filename)
                shutil.move(event.src_path, dest_path)
                print(f"Moved screenshot: {filename}")

if __name__ == "__main__":
    event_handler = ScreenshotHandler()
    observer = Observer()
    observer.schedule(event_handler, DESKTOP_PATH, recursive=False)
    observer.start()
    print("Monitoring Desktop for new screenshots...")

    try:
        while True:
            time.sleep(10)
    except KeyboardInterrupt:
        observer.stop()
    observer.join()
