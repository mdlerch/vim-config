VIMDIR = $(CURDIR)
LINK = ln -s

all: nvim_ marksman_

.PHONY: status
status:
	@echo "=== Vim config symlink status ==="
	@ls -la ~/.config 2>/dev/null | grep "$(CURDIR)" || true

.PHONY: nvim_
nvim_:
	@if [ -L ~/.config/nvim ] && [ "$$(readlink ~/.config/nvim)" = "$(VIMDIR)" ]; then \
	    echo "  ok: ~/.config/nvim"; \
	elif [ -L ~/.config/nvim ]; then \
	    echo "  WARNING: ~/.config/nvim is a symlink pointing elsewhere: $$(readlink ~/.config/nvim)"; \
	elif [ -e ~/.config/nvim ]; then \
	    echo "  WARNING: ~/.config/nvim is a real directory — skipping. Remove manually to link."; \
	else \
	    $(LINK) $(VIMDIR) ~/.config/nvim && echo "  linked: ~/.config/nvim"; \
	fi

# marksman (markdown LSP) reads its user config from the macOS app-support dir
MARKSMAN_DIR = $(HOME)/Library/Application Support/marksman

.PHONY: marksman_
marksman_:
	@mkdir -p "$(MARKSMAN_DIR)"
	@if [ -L "$(MARKSMAN_DIR)/config.toml" ] && [ "$$(readlink "$(MARKSMAN_DIR)/config.toml")" = "$(VIMDIR)/marksman/config.toml" ]; then \
	    echo "  ok: marksman config"; \
	elif [ -e "$(MARKSMAN_DIR)/config.toml" ]; then \
	    echo "  WARNING: $(MARKSMAN_DIR)/config.toml exists and is not our link — skipping."; \
	else \
	    $(LINK) "$(VIMDIR)/marksman/config.toml" "$(MARKSMAN_DIR)/config.toml" && echo "  linked: marksman config"; \
	fi
