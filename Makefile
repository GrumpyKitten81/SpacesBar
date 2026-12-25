APP = build/SpacesBar.app
BINARY = $(APP)/Contents/MacOS/SpacesBar

$(BINARY): $(wildcard Sources/*.swift) Info.plist Makefile
	mkdir -p $(dir $@)
	cp Info.plist $(APP)/Contents/
	swiftc -O -swift-version 6 -target arm64-apple-macosx15.0 Sources/*.swift -o $@
	codesign --force --sign - $(APP)
