.PHONY: setup build run clean

# Requires: Xcode 15+, XcodeGen (brew install xcodegen)

setup:
	xcodegen generate
	open WallLive.xcodeproj

build:
	xcodebuild -project WallLive.xcodeproj -scheme WallLive -configuration Release build

run:
	xcodebuild -project WallLive.xcodeproj -scheme WallLive -configuration Debug build
	open build/Debug/WallLive.app

clean:
	xcodebuild clean -project WallLive.xcodeproj -scheme WallLive
	rm -rf build
