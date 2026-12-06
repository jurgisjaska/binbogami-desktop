.PHONY: build configure release run rebuild clean help

PROJECT := binbogami_desktop
CMAKE ?= cmake
CMAKE_FLAGS ?=
DEBUG_DIR := cmake-build-debug
RELEASE_DIR := cmake-build-release

build:
	@if [ ! -f "$(DEBUG_DIR)/CMakeCache.txt" ]; then \
		$(CMAKE) -S . -B $(DEBUG_DIR) -DCMAKE_BUILD_TYPE=Debug $(CMAKE_FLAGS); \
	fi
	@$(CMAKE) --build $(DEBUG_DIR)

configure:
	@$(CMAKE) -S . -B $(DEBUG_DIR) -DCMAKE_BUILD_TYPE=Debug $(CMAKE_FLAGS)

release:
	@if [ ! -f "$(RELEASE_DIR)/CMakeCache.txt" ]; then \
		$(CMAKE) -S . -B $(RELEASE_DIR) -DCMAKE_BUILD_TYPE=Release $(CMAKE_FLAGS); \
	fi
	@$(CMAKE) --build $(RELEASE_DIR)

run: build
	@./$(DEBUG_DIR)/$(PROJECT)

rebuild: clean build

clean:
	@rm -rf $(DEBUG_DIR) $(RELEASE_DIR)

help:
	@echo "Available targets:"
	@echo "  make build      Configure (if needed) and build Debug binary in $(DEBUG_DIR)/"
	@echo "  make configure  Force CMake Debug configuration (pass extra args via CMAKE_FLAGS=...)"
	@echo "  make release    Configure (if needed) and build Release binary in $(RELEASE_DIR)/"
	@echo "  make run        Build and run $(DEBUG_DIR)/$(PROJECT)"
	@echo "  make rebuild    Clean build directories and run Debug build"
	@echo "  make clean      Remove $(DEBUG_DIR)/ and $(RELEASE_DIR)/"
