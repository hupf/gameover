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

.PHONY: all app debug run run-debug install assets clean

all: app

## Build build/GameOver.app
app:
	$(SWIFT_BUILD)
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp "$$($(SWIFT_BUILD) --show-bin-path)/$(APP_NAME)" $(APP)/Contents/MacOS/
	cp Resources/Info.plist $(APP)/Contents/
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
