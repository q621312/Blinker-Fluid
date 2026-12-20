TARGET := iphone:clang:latest:14.0
ARCHS := arm64 arm64e
THEOS_PACKAGE_SCHEME := rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := BlinkerScreenAwake
BlinkerScreenAwake_FILES := Tweak.xm
BlinkerScreenAwake_CFLAGS := -fobjc-arc
BlinkerScreenAwake_FRAMEWORKS := UIKit Foundation
BlinkerScreenAwake_LIBRARIES := substrate
BlinkerScreenAwake_INSTALL_PATH := /Library/MobileSubstrate/DynamicLibraries

include $(THEOS_MAKE_PATH)/tweak.mk
