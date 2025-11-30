.PHONY: build zip all

ZIP=lambda.zip
LAMBDA_DIR=lambda

# Step 1: Install dependencies
build:
	@echo Installing production dependencies...
	cd $(LAMBDA_DIR) && npm install --production

# Step 2: Zip using PowerShell always (works on all Windows versions)
zip: build
	@echo Creating $(ZIP) ...
	powershell -NoProfile -Command " \
		if (Test-Path '$(ZIP)') { Remove-Item -Force '$(ZIP)' }; \
		Compress-Archive -Path '$(LAMBDA_DIR)\*' -DestinationPath '$(ZIP)' -Force \
	"

all: zip
	@echo Done. Created $(ZIP)
