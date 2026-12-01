#!/bin/sh
# Xcode Cloud can't click "Trust & Enable" for package macros (swift-dependencies).
defaults write com.apple.dt.Xcode IDESkipMacroFingerprintValidation -bool YES
