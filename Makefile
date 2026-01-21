.PHONY: help open build clean run test simulator list-devices install

# Default target
.DEFAULT_GOAL := help

# Configuration
SCHEME ?= Focus
CONFIGURATION ?= Debug
DESTINATION ?= "platform=iOS Simulator,name=iPhone 15"
BUNDLE_ID ?= com.yourcompany.Focus

help: ## Show this help message
	@echo "Focus - iOS Screen Time Limiting App"
	@echo ""
	@echo "Available targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

open: ## Open the project in Xcode (requires .xcodeproj to exist)
	@if [ -d "Focus.xcodeproj" ]; then \
		open Focus.xcodeproj; \
	elif [ -d "Focus.xcworkspace" ]; then \
		open Focus.xcworkspace; \
	else \
		echo "Error: No Xcode project found."; \
		echo "Please create an Xcode project first (see README.md for instructions)"; \
		exit 1; \
	fi

build: ## Build the app
	@if [ -d "Focus.xcodeproj" ]; then \
		xcodebuild -project Focus.xcodeproj \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-sdk iphonesimulator \
			build; \
	elif [ -d "Focus.xcworkspace" ]; then \
		xcodebuild -workspace Focus.xcworkspace \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-sdk iphonesimulator \
			build; \
	else \
		echo "Error: No Xcode project found."; \
		exit 1; \
	fi

clean: ## Clean build artifacts
	@if [ -d "Focus.xcodeproj" ]; then \
		xcodebuild -project Focus.xcodeproj \
			-scheme $(SCHEME) \
			clean; \
	elif [ -d "Focus.xcworkspace" ]; then \
		xcodebuild -workspace Focus.xcworkspace \
			-scheme $(SCHEME) \
			clean; \
	else \
		rm -rf build DerivedData; \
	fi
	@echo "Build artifacts cleaned"

run: ## Build and run the app on simulator
	@if [ -d "Focus.xcodeproj" ]; then \
		xcodebuild -project Focus.xcodeproj \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-destination $(DESTINATION) \
			build; \
		xcrun simctl boot "iPhone 15" 2>/dev/null || true; \
		xcodebuild -project Focus.xcodeproj \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-destination $(DESTINATION) \
			install; \
	elif [ -d "Focus.xcworkspace" ]; then \
		xcodebuild -workspace Focus.xcworkspace \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-destination $(DESTINATION) \
			build; \
		xcrun simctl boot "iPhone 15" 2>/dev/null || true; \
		xcodebuild -workspace Focus.xcworkspace \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-destination $(DESTINATION) \
			install; \
	else \
		echo "Error: No Xcode project found. Run 'make open' to create one in Xcode."; \
		exit 1; \
	fi

test: ## Run tests
	@if [ -d "Focus.xcodeproj" ]; then \
		xcodebuild test \
			-project Focus.xcodeproj \
			-scheme $(SCHEME) \
			-destination $(DESTINATION); \
	elif [ -d "Focus.xcworkspace" ]; then \
		xcodebuild test \
			-workspace Focus.xcworkspace \
			-scheme $(SCHEME) \
			-destination $(DESTINATION); \
	else \
		echo "Error: No Xcode project found."; \
		exit 1; \
	fi

simulator: ## Open iOS Simulator
	@open -a Simulator

list-devices: ## List available simulators and devices
	@echo "Available iOS Simulators:"
	@xcrun simctl list devices available | grep -E "iPhone|iPad" | head -20
	@echo ""
	@echo "Available Physical Devices:"
	@xcrun xctrace list devices 2>/dev/null | grep -v "Simulator" || echo "  (connect a device to see physical devices)"

install: ## Install app on connected device (requires device connected)
	@if [ -d "Focus.xcodeproj" ]; then \
		xcodebuild -project Focus.xcodeproj \
			-scheme $(SCHEME) \
			-configuration $(CONFIGURATION) \
			-sdk iphoneos \
			CODE_SIGN_IDENTITY="" \
			CODE_SIGNING_REQUIRED=NO \
			build; \
		echo "Build completed. Install using Xcode or deploy via command line with device connected."; \
	else \
		echo "Error: No Xcode project found."; \
		exit 1; \
	fi

check: ## Check for common issues
	@echo "Checking project setup..."
	@if [ ! -d "Focus.xcodeproj" ] && [ ! -d "Focus.xcworkspace" ]; then \
		echo "⚠️  No Xcode project found. Create one in Xcode first."; \
	else \
		echo "✓ Xcode project found"; \
	fi
	@if [ ! -d "Focus" ]; then \
		echo "⚠️  Source directory 'Focus' not found"; \
	else \
		echo "✓ Source directory found"; \
	fi
	@which xcodebuild > /dev/null && echo "✓ xcodebuild found" || echo "⚠️  xcodebuild not found (install Xcode)"
	@which xcrun > /dev/null && echo "✓ xcrun found" || echo "⚠️  xcrun not found (install Xcode Command Line Tools)"

lint: ## Run SwiftLint if available
	@if command -v swiftlint > /dev/null; then \
		swiftlint lint --path Focus; \
	else \
		echo "SwiftLint not installed. Install with: brew install swiftlint"; \
	fi

format: ## Format Swift code with SwiftFormat if available
	@if command -v swiftformat > /dev/null; then \
		swiftformat Focus; \
	else \
		echo "SwiftFormat not installed. Install with: brew install swiftformat"; \
	fi

