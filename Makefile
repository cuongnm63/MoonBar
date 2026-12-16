APP := build/MoonBar.app
# iCloud tags .app folders under ~/Desktop with attributes codesign rejects, so sign before renaming
STAGING := build/staging
VERSION := $(shell plutil -extract CFBundleShortVersionString raw Info.plist)
DMG := build/MoonBar-$(VERSION).dmg

RELEASE_FLAGS := -c release --arch arm64 --arch x86_64

# Swift does not find the Testing macros by itself when only Command Line Tools are installed
TESTING_PLUGINS := $(wildcard /Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing)
ifeq ($(shell xcode-select -p),/Library/Developer/CommandLineTools)
TEST_FLAGS := $(if $(TESTING_PLUGINS),-Xswiftc -plugin-path -Xswiftc $(TESTING_PLUGINS))
endif

.PHONY: app run dmg icon test clean

app:
	swift build $(RELEASE_FLAGS)
	rm -rf $(APP) $(STAGING)
	mkdir -p $(STAGING)/Contents/MacOS $(STAGING)/Contents/Resources
	cp Info.plist $(STAGING)/Contents/
	cp Resources/AppIcon.icns $(STAGING)/Contents/Resources/
	cp "$$(swift build $(RELEASE_FLAGS) --show-bin-path)/MoonBar" $(STAGING)/Contents/MacOS/
	codesign --force --sign - $(STAGING)
	mv $(STAGING) $(APP)

run: app
	open $(APP)

# Assembled in a temporary folder, out of reach of iCloud's attributes
dmg: app
	rm -f $(DMG)
	dir=$$(mktemp -d) && \
		ditto --norsrc --noextattr $(APP) "$$dir/MoonBar.app" && \
		ln -s /Applications "$$dir/Applications" && \
		hdiutil create -volname MoonBar -srcfolder "$$dir" -format UDZO $(DMG); \
		status=$$?; rm -rf "$$dir"; exit $$status

icon:
	rm -rf build/AppIcon.iconset
	swift scripts/make-icon.swift Resources/AppIcon.svg build/AppIcon.iconset
	iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns

test:
	swift test $(TEST_FLAGS) $(if $(FILTER),--filter $(FILTER))

clean:
	rm -rf .build build
