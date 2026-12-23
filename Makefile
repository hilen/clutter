HL ?= hl
.PHONY: build test mac

build:
	$(HL) --release .

test:
	$(HL) test .

mac: build
	mkdir -p target/Clutter.app/Contents/MacOS target/Clutter.app/Contents/Resources
	install -m 755 target/clutter target/Clutter.app/Contents/MacOS/clutter
	sed "s/@VERSION@/$(VERSION)/g" assets/Info.plist > target/Clutter.app/Contents/Info.plist
	cp assets/icon.icns target/Clutter.app/Contents/Resources/
	codesign --force --sign - target/Clutter.app

VERSION := $(shell awk -F'"' '/^version =/ {print $$2}' hilen.toml)
.PHONY: package-mac package-linux release-manifest

package-mac: mac
	mkdir -p dist
	cp target/Clutter.app/Contents/MacOS/clutter dist/clutter-$(VERSION)-macos-aarch64
	hdiutil create -quiet -ov -format UDZO -volname Clutter -srcfolder target/Clutter.app dist/clutter-$(VERSION)-mac-aarch64.dmg

package-linux:
	bash release/container.sh "$(VERSION)"

release-manifest:
	$(HL) run release -- dist "$(VERSION)"

.PHONY: verify-release
verify-release:
	$(HL) run release -- dist "$(VERSION)" verify

.PHONY: check-linux-package
check-linux-package:
	bash release/check-linux.sh "$(VERSION)"
