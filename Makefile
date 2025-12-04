# Makefile for IcelandicMacSpellchecker

XCODE_PROJ := "IcelandicMacSpellchecker.xcodeproj"
BUILD_DIR := "products"

all: clean build_unsigned

build_unsigned:
	@mkdir -p $(BUILD_DIR) 2> /dev/null
	@xattr -w com.apple.xcode.CreatedByBuildSystem true $(BUILD_DIR)
	xcodebuild  -parallelizeTargets \
	            -project "$(XCODE_PROJ)" \
	            -target "IcelandicMacSpellchecker" \
	            -configuration "Release" \
	            CONFIGURATION_BUILD_DIR="$(BUILD_DIR)" \
	            CODE_SIGN_IDENTITY="" \
	            CODE_SIGNING_REQUIRED=NO \
	            CODE_SIGNING_ALLOWED=NO \
	            build

clean:
	@xattr -w com.apple.xcode.CreatedByBuildSystem true $(BUILD_DIR)
	@xcodebuild -project "$(XCODE_PROJ)" clean
	rm -rf $(BUILD_DIR)/* 2> /dev/null

