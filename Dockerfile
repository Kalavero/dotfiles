FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

ENV HOME=/root
ENV LANG=en_US.UTF-8

# Core tools
RUN apk add --no-cache \
  git curl stow zsh tmux neovim ripgrep fd \
  build-base cmake unzip nodejs npm

# Install starship
RUN curl -sS https://starship.rs/install.sh | sh -s -- -y

# Copy dotfiles into container
COPY . /root/kalavero_dotfiles

WORKDIR /root/kalavero_dotfiles

# Stow all packages from the same registry used by sync.sh
RUN while IFS= read -r package || [ -n "$package" ]; do \
      [ -n "$package" ] || continue; \
      stow -v -t /root "$package"; \
    done < stow-packages.txt

# Install TPM
RUN git clone https://github.com/tmux-plugins/tpm /root/.tmux/plugins/tpm

# Create undo dir for Neovim
RUN mkdir -p /root/.config/nvim/undodir

CMD ["zsh"]
