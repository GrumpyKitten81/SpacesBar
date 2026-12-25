APP = build/SpacesBar.app
BINARY = $(APP)/Contents/MacOS/SpacesBar

$(BINARY): $(wildcard Sources/*.swift) Info.plist Resources/AppIcon.icns Makefile
	mkdir -p $(dir $@) $(APP)/Contents/Resources
	cp Info.plist $(APP)/Contents/
	cp Resources/AppIcon.icns $(APP)/Contents/Resources/
	swiftc -O -swift-version 6 -target arm64-apple-macosx15.0 Sources/*.swift -o $@
	codesign --force --sign - $(APP)
