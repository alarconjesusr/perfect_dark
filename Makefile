EXE_WIN := build-win/pd.x86_64.exe
EXE_LINUX := build/pd.x86_64
OUTDIR := release
PRODDIR := $(OUTDIR)
JOBS := 4
CMAKE_BUILD := cmake --build build -j$(JOBS)


.PHONY: build-windows build-linux run run-windows clean-win

build-windows:
	@echo "Building Windows (optimized)"
	cmake -S . -B build-win -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE=cmake/mingw-toolchain.cmake
	cmake --build build-win -j$(JOBS)
	mkdir -p $(PRODDIR)
	cp -v $(EXE_WIN) $(PRODDIR)/ || (echo "ERROR: $(EXE_WIN) not found"; exit 1)
	@echo "Copied to $(PRODDIR)"

build-linux:
	@echo "Building Linux (optimized)"
	cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
	$(CMAKE_BUILD)
	mkdir -p $(PRODDIR)
	cp -v $(EXE_LINUX) $(PRODDIR)/ || (echo "ERROR: $(EXE_LINUX) not found"; exit 1)
	@echo "Copied to $(PRODDIR)"

run: run-windows

run-windows: build-windows
	@echo "Running Windows binary $(PRODDIR)/pd.x86_64.exe via Wine if available"
	@if command -v wine >/dev/null 2>&1; then \
		wine $(PRODDIR)/pd.x86_64.exe; \
	else \
		echo "ERROR: 'wine' not found. Install Wine or run the .exe on Windows."; exit 1; \
	fi

clean-win:
	@echo "Cleaning build-win"
	rm -rf build-win
