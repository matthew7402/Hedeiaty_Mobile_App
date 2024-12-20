
start "" adb shell screenrecord --time-limit=300 /sdcard/test_video.mp4

start "" flutter test apptest.dart

adb pull /sdcard/test_video.mp4 .\test_video.mp4
