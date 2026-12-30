.PHONY: macos run-macos ios run-ios screenshot-ios clean

macos:
	./scripts/build_macos.sh

run-macos:
	./scripts/run_macos.sh

ios:
	./scripts/build_ios_sim.sh

run-ios:
	./scripts/run_ios_sim.sh

screenshot-ios:
	./scripts/screenshot_ios.sh

clean:
	./scripts/clean.sh
