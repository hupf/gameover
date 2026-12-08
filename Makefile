APP_NAME    := GameOver
BUILD_DIR   := build
APP         := $(BUILD_DIR)/$(APP_NAME).app
INSTALL_DIR := $(HOME)/Applications
CONFIG      ?= release
SWIFT_FLAGS ?=
# Debug builds use their own scratch path, so the release build never picks up
# objects compiled with GAMEOVER_DEBUG.
SCRATCH     ?= .build
SWIFT_BUILD  = swift build -c $(CONFIG) --scratch-path $(SCRATCH) $(SWIFT_FLAGS)

# Versions come from git tags (v1.2.3):
#   VERSION       1.2.3 for a tagged commit, 1.2.3-4-gabc1234(-dirty) in between
#   SHORT_VERSION 1.2.3, the last release (CFBundleShortVersionString)
#   BUILD_NUMBER  number of commits (CFBundleVersion)
VERSION       ?= $(patsubst v%,%,$(shell git describe --tags --match 'v[0-9]*' --always --dirty 2>/dev/null))
SHORT_VERSION ?= $(or $(patsubst v%,%,$(shell git describe --tags --match 'v[0-9]*' --abbrev=0 2>/dev/null)),0.0.0)
BUILD_NUMBER  ?= $(or $(shell git rev-list --count HEAD 2>/dev/null),0)
RELEASE_ZIP   := $(BUILD_DIR)/$(APP_NAME)-$(VERSION).zip
PLIST          = /usr/libexec/PlistBuddy $(APP)/Contents/Info.plist

.PHONY: all app debug run run-debug install release assets clean

all: app

## Build build/GameOver.app
app:
	$(SWIFT_BUILD)
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp "$$($(SWIFT_BUILD) --show-bin-path)/$(APP_NAME)" $(APP)/Contents/MacOS/
	cp Resources/Info.plist $(APP)/Contents/
	$(PLIST) -c "Set :CFBundleShortVersionString $(SHORT_VERSION)"
	$(PLIST) -c "Set :CFBundleVersion $(BUILD_NUMBER)"
	$(PLIST) -c "Add :GameOverVersion string $(VERSION)"
	cp Resources/AppIcon.icns Resources/invader.wav $(APP)/Contents/Resources/
	codesign --force --sign - $(APP)

## Build with minutes counted as seconds and the warning 10 seconds before the end
debug:
	$(MAKE) app CONFIG=debug SCRATCH=.build-debug SWIFT_FLAGS="-Xswiftc -DGAMEOVER_DEBUG"

run: app
	open $(APP)

run-debug: debug
	open $(APP)

## Copy the app to ~/Applications (quits a running instance first)
install: app
	-osascript -e 'quit app "$(APP_NAME)"' 2>/dev/null
	mkdir -p $(INSTALL_DIR)
	rm -rf $(INSTALL_DIR)/$(APP_NAME).app
	cp -R $(APP) $(INSTALL_DIR)/

## Build build/GameOver-<version>.zip (plus a .sha256 checksum) for a GitHub release
release: app
	rm -f $(RELEASE_ZIP) $(RELEASE_ZIP).sha256
	ditto -c -k --keepParent $(APP) $(RELEASE_ZIP)
	cd $(BUILD_DIR) && shasum -a 256 $(notdir $(RELEASE_ZIP)) > $(notdir $(RELEASE_ZIP)).sha256
	@echo "Built $(RELEASE_ZIP)"

## Regenerate Resources/AppIcon.icns, Resources/invader.wav and docs/icon.png
assets:
	mkdir -p $(BUILD_DIR)
	swiftc -O -o $(BUILD_DIR)/make-assets Scripts/MakeAssets/main.swift Sources/GameOver/InvaderPixels.swift
	rm -rf $(BUILD_DIR)/AppIcon.iconset
	$(BUILD_DIR)/make-assets $(BUILD_DIR)/AppIcon.iconset Resources/invader.wav
	iconutil -c icns $(BUILD_DIR)/AppIcon.iconset -o Resources/AppIcon.icns
	mkdir -p docs
	cp $(BUILD_DIR)/AppIcon.iconset/icon_128x128@2x.png docs/icon.png

clean:
	rm -rf .build .build-debug $(BUILD_DIR)
