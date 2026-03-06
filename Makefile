# Caelestia Shell Development Makefile

.PHONY: dev clean

# Inicia a shell localmente para teste
dev:
	@mkdir -p /tmp/qs-test/quickshell
	@ln -sf $(shell pwd) /tmp/qs-test/quickshell/local-caelestia
	@echo "------------------------------------------"
	@echo "Starting Caelestia Shell in Dev Mode..."
	@echo "Path: /tmp/qs-test/quickshell/local-caelestia"
	@echo "------------------------------------------"
	@XDG_CONFIG_HOME=/tmp/qs-test quickshell -c local-caelestia

# Limpa os arquivos temporários de teste
clean:
	rm -rf /tmp/qs-test
